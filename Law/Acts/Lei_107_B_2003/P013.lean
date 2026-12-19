import Law.Common

/-!
# Lei 107-B/2003 (Orçamento do Estado para 2004): cativações, property sales, budget transfers, NHS payments,
# retentions, local finance, social-security financing, interior regime, directive authorizations, fuel VAT margin
# regime, ISP surcharge, IMV update, liabilities, EU-fund advances, guarantees, chapter-60 balances, borrowing

## Articles formalized
* 2: captive shares (20 % LPM; 20 % / 15 % current / capital of chapter 50; 10 % of the rest except a)-c);
  10 % of SFA acquisitions and variable allowances), redistribution, authorizations, release by Finance.
* 3: prior Finance authorization, auction preference, direct sale only after a deserted auction or a case of the
  despacho normativo (or to SAGESTAMO subsidiaries), DGP valuation as reference, n.º 5 exclusions, Defence split
  (at most 25 % to State revenue), Justice proceeds to IGFPJ, half-yearly report within 30 days.
* 6: the 20 budget-transfer authorizations as a table of limits.
* 8: transfer to the Azores of at most 20 000 000 €.
* 9: credit assignments with sub-legal moratory interest (joint despacho), Treasury advances, IGIF loan ≤ 600 M€.
* 10: retention of transfers (listed creditors, debts vencidos e exigíveis; 5 % cap for regions; municipalities
  only under Lei 42/98 art. 8).
* 11: municipal share in State taxes, FFF amount, 2 % rate for 2004.
* 12: extension of the Lei 159/99 deadline to 31-12-2004 and the 2004 authorization window.
* 14: 2 500 000 € for metropolitan areas / intermunicipal communities, quarterly processing dates, eligibility date.
* 18: 0,2 % retention of the three municipal funds, one tenth to DGAL, the rest to CCDR or to the AM/CIM.
* 20: municipal debt-service ceiling (max of 1/8 of the funds and 10 % of prior-year investment), bar on new loans,
  exceptions (n.º 6, 7), aggregate net-debt freeze.
* 24: 50 % State-budget financing of social complements.
* 27: up to 2 p.p. of employee contributions to the FEFSS; 2004 debt recovery, balances and asset sales to FEFSS.
* 31: interior regime kept until the end of 2004; conditions for the special IRC rates (> 75 % payroll).
* 32 n.º 2 a): withholding ceilings of the Directive 2003/49/CE authorization (10 % / 5 % / exempt after 8 years).
* 34: VAT on fuel resellers on the effective margin (CIVA arts. 68.º-A to 68.º-G), the 15-day declaration.
* 38 n.º 5, 6: ISP surcharge (0,05 €/l gasoline, 0,25 €/l diesel), revenue to the fund capped at 30 M€/year.
* 41: 2 % update of the IMV tables.
* 52, 53 (with art. 62): asset acquisition / liability assumption and settlements with their sub-ceilings.
* 54: EU-fund advance ceilings (800 M€ / 250 M€, compensation, 160 M€ FSE), regularization by end of 2005.
* 57: State guarantee ceilings for 2004 (1 600 M€ net, EU deliberations excluded, 200 M€ credit insurance,
  10 M€ for public legal persons).
* 58: use of chapter-60 balances until 15-2-2005.
* 61 (with art. 62, 63 n.º 1 a)): net direct borrowing ceiling of 11 104 220 760 €.

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentage caps compared exactly by cross-multiplication (`scaled`).
* Entry into force: art. 72, 1-1-2004. Deadlines with a trigger are counted in calendar days, trigger day excluded.
* 2 n.º 3 and 4: SFA acquisition lines are not "referidas nos números anteriores" (n.º 1-2), so literally both
  n.º 3 and n.º 4 could reach them. We read n.º 4 as the SFA counterpart of n.º 3 (one 10 % captivity, not 20 %).
* 3 n.º 7: "até 25 %" is a ceiling on the State-revenue share; the remainder (≥ 75 %) goes to the listed Defence
  purposes. N.º 5 excludes only n.º 1-4; n.º 6-9 still apply to the excluded assets.
* 6: "até (ao limite de/valor de/montante)" is ≤; "no montante de" (item 18) and "a verba de" (item 20) are exact.
  Item 2 is both 0,4 % of each programme's execution and an overall cap of 1 050 000 €.
* 10 n.º 2: the annual transfer under Lei 13/98 art. 30 is a parameter (not read). 10 n.º 3 (Lei 42/98 art. 8) and
  20 n.º 7 (Lei 42/98 art. 25, DL 258/79) are Boolean inputs.
* 14 n.º 3: the three proportional criteria have no weights in the text; we encode one proportional share per
  criterion and leave their combination as a parameter. N.º 2: the first processing is at the start of Q2, so the
  processing dates are 15-4, 15-7 and 15-10-2004.
* 20 n.º 6 exempts EU co-funded loans from n.º 2 and 3 but not from n.º 1: `n1_binds_exempt_loans` shows that a
  municipality already over the n.º 1 ceiling can then only take a loan carrying no 2004 debt service. Read as
  intended (deferred-service loans), not a finding. N.º 3 rations the 2002 amortizations, corrected by the 2003 ones
  under n.º 9: not a stale reference.
* 24: the 50 % applies to the charge of the complements, when the minimum pension exceeds the social pension.
* 34: CIVA art. 68.º-B gives no rule for a negative margin; we floor the taxable value at 0 and say so (the text
  is silent; no carry-forward is encoded).
* 38 n.º 5: the DB gives 0,05 €/l (gasoline) and 0,25 €/l (diesel); taken as written. N.º 2-3 intervals are tables
  missing from the DB ("ver tabela no documento original") and are not encoded.
* 41: the text does not say how updated values are rounded; exact values are kept.
* 57 n.º 4 reads "(euro) 10000000 euros" (unit repeated): drafting slip, no effect.
* 32 n.º 1 b) says "nos termos do número anterior" for alínea a): drafting slip, no effect.

## Comparison with the 2002 Budget (Lei 109-B/2001, read in this session)
* `lpm_captive_2004_vs_2002`: LPM captivity rose from 8 % to 20 % (2,5 times).
* `euAdvances_2004_vs_2002`: EU-advance ceilings fell from 900 / 300 / 240 M€ to 800 / 250 / 160 M€, and the
  regularization deadline moved from the end of 2003 to the end of 2005.

## Findings
None.

## Left out
2 n.º 5-7 beyond the despacho flags (discretionary), 3 n.º 2 procedure of the Despacho Normativo 27-A/2001, 6
items' purposes, 11 per-municipality/parish amounts (mapas XIX, XX not in the text), 12 n.º 2 content of the
authorizations, 32 n.º 1 (direction of the authorization without a decidable rule) and n.º 2 b)-g), 34 n.º 3
(revocations), 38 n.º 1-4 (tables missing), 53 a)-g), j) beyond their dates.
-/

namespace Law.Acts.Lei_107_B_2003.P013

open Law

/-- Source: Lei 107-B/2003 [decreto] art. 72 (vigor 1900-01-01). Entry into force: 1 January 2004. -/
def entryIntoForce : Date := ⟨2004, 1, 1⟩

/-- `part` is at most `r` milli-percent of `whole` (exact). -/
def withinPct (part whole : Cents) (r : Rate) : Bool := decide (part * 100000 ≤ scaled whole r)

/-! ## Article 2 — cativações -/

/-- Budget lines distinguished by art. 2. -/
inductive Line
  | lpm                 -- Lei de Programação Militar (n.º 1)
  | cap50Current        -- chapter 50, current expenditure (n.º 2)
  | cap50Capital        -- chapter 50, capital expenditure (n.º 2)
  | fixedPay            -- n.º 3 a) remunerações certas e permanentes
  | interest            -- n.º 3 b) juros e outros encargos
  | exemptTransfer      -- n.º 3 c) transfers to SNS, higher education, social action, regions, local, SS
  | other               -- other appropriations (n.º 3)
  | sfaPurchases        -- SFA acquisitions of goods and services and variable allowances (n.º 4)
  | sfaOther            -- other SFA appropriations
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 2 n.º 1-4 (vigor 1900-01-01). Captive share (milli-percent) of each line:
20 % LPM, 20 % / 15 % chapter 50 current / capital, 10 % of the rest except the n.º 3 a)-c) exceptions, 10 % of the
SFA acquisitions and variable allowances (n.º 4 read as the SFA counterpart of n.º 3, not cumulative). -/
def captiveRate : Line → Rate
  | .lpm => 20000
  | .cap50Current => 20000
  | .cap50Capital => 15000
  | .fixedPay | .interest | .exemptTransfer => 0
  | .other => 10000
  | .sfaPurchases => 10000
  | .sfaOther => 0

/-- Source: Lei 107-B/2003 [decreto] art. 2 n.º 1-4 e 7 (vigor 1900-01-01). Amount usable (units of 10⁻⁵ cent):
total minus the captive part plus what the Minister of Finance releases (at most the captive part). -/
def usable (l : Line) (total released : Cents) : Int :=
  total * 100000 - scaled total (captiveRate l) + max 0 (min released (scaled total (captiveRate l)))

theorem usable_le_total (l : Line) (t r : Int) (ht : 0 ≤ t) : usable l t r ≤ t * 100000 := by
  cases l <;> simp only [usable, scaled, captiveRate] <;> omega

/-- Source: Lei 107-B/2003 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Redistribution of captive amounts is
lawful only within the same ministry, between bodies of the same kind (integrated services, or SFA), by despacho
of the minister. -/
def redistributionOk (sameMinistry sameKind ministerDespacho : Bool) : Bool :=
  sameMinistry && sameKind && ministerDespacho

/-- Source: Lei 107-B/2003 [decreto] art. 2 n.º 6 (vigor 1900-01-01). A budget change of a body in mapa VII that
increases expenditure needs authorization of both the supervising minister and the Minister of Finance. -/
def budgetChangeOk (increasesExpenditure tutelaAuth financeAuth : Bool) : Bool :=
  !increasesExpenditure || (tutelaAuth && financeAuth)

/-- Source: Lei 109-B/2001 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 2002 Budget: captive share of the LPM, 8 %. -/
def lpmCaptive2002 : Rate := 8000

theorem lpm_captive_2004_vs_2002 : captiveRate .lpm * 2 = lpmCaptive2002 * 5 := by decide

/-! ## Article 3 — sale and encumbrance of State property -/

/-- Source: Lei 107-B/2003 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Assets excluded from n.º 1-4. -/
inductive Excluded | ssPropertyArt27 | igfcssToFEFSS | securitization | fgfjAssets
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 3 n.º 1-6 (vigor 1900-01-01). Whether a sale is lawful: excluded assets
(n.º 5) are outside n.º 1-4; sales to SAGESTAMO subsidiaries go by direct award without the n.º 2-3 formalities
(n.º 6); otherwise prior Finance authorization (n.º 1), the DGP valuation as reference (n.º 4), and direct award
only by authorizing despacho after a deserted auction or in another case of the despacho normativo (n.º 3). -/
def saleLawful (excluded : Option Excluded) (toSagestamoSubsidiary financeAuthorized dgpValuationUsed directAward
    auctionDeserted otherDespachoCase : Bool) : Bool :=
  excluded.isSome ||
    (financeAuthorized && dgpValuationUsed &&
      (toSagestamoSubsidiary || !directAward || auctionDeserted || otherDespachoCase))

/-- Source: Lei 107-B/2003 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Split of Defence property proceeds: at most
25 % is State revenue, the rest goes to the FAC, the military pension fund, infrastructure and equipment. -/
def defenceSplitOk (proceeds stateRevenue : Cents) : Bool :=
  decide (0 ≤ stateRevenue) && withinPct stateRevenue proceeds 25000

theorem defence_remainder_ge_75 (p s : Int) (h : defenceSplitOk p s = true) :
    (p - s) * 100000 ≥ p * 75000 := by
  simp only [defenceSplitOk, withinPct, scaled, Bool.and_eq_true, decide_eq_true_eq] at h; (simp only [Cents] at *; omega)

/-- Source: Lei 107-B/2003 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Share of Justice property proceeds that is
revenue of the IGFPJ (integrated in the FGFJ capital): all of it. -/
def justiceShareToIGFPJ : Rate := 100000

/-- Source: Lei 107-B/2003 [decreto] art. 3 n.º 9 (vigor 1900-01-01). Deadline of the half-yearly report to the
Assembleia: 30 days after the end of half-year `h` (1 or 2) of year `y`. -/
def reportDeadline (y h : Nat) : Date :=
  let hEnd : Date := if h = 1 then ⟨y, 6, 30⟩ else ⟨y, 12, 31⟩
  hEnd.addDays 30

example : reportDeadline 2004 1 = ⟨2004, 7, 30⟩ := by decide +kernel
example : reportDeadline 2004 2 = ⟨2005, 1, 30⟩ := by decide +kernel

/-! ## Article 6 — budget transfers authorized for 2004 -/

/-- Kind of amount limit attached to an authorization. -/
inductive Limit
  | exact (c : Cents)
  | upTo (c : Cents)
  | pctCapped (r : Rate) (cap : Cents)   -- item 2: 0,4 % of execution, up to the cap
  | pctOfAvailable (r : Rate)            -- item 5: 10 % of the amount available in 2004
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 6 (vigor 2004-12-31). Amount limit of each of the 20 authorizations
(euros in cents). -/
def limit6 : Nat → Limit
  | 2 => .pctCapped 400 105000000
  | 5 => .pctOfAvailable 10000
  | 8 => .none
  | 14 => .upTo 300549900
  | 15 => .upTo 74819700
  | 16 => .upTo 185000000
  | 18 => .exact 650000000
  | 19 => .upTo 40000000000
  | 20 => .exact 100000000
  | _ => .none

/-- Source: Lei 107-B/2003 [decreto] art. 6 (vigor 2004-12-31). Whether a transfer of `amount` under item `n`
(1-20) respects its limit; `base` is the programme execution value (item 2) or the 2004 amount available under
Lei Orgânica 1/2003 (item 5). -/
def transferOk (n : Nat) (amount base : Cents) : Bool :=
  decide (1 ≤ n ∧ n ≤ 20) && decide (0 ≤ amount) &&
  match limit6 n with
  | .exact c => decide (amount = c)
  | .upTo c => decide (amount ≤ c)
  | .pctCapped r cap => withinPct amount base r && decide (amount ≤ cap)
  | .pctOfAvailable r => withinPct amount base r
  | .none => true

/-- Item 2: from 262 500 000 € of programme execution the 1 050 000 € cap binds; nothing above it is ever allowed. -/
theorem item2_cap_binds (base : Int) (h : base ≥ 26250000000) :
    transferOk 2 105000000 base = true ∧ transferOk 2 105000001 base = false := by
  simp only [transferOk, limit6, withinPct, scaled, Bool.and_eq_true, decide_eq_true_eq, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  (simp only [Cents] at *; omega)

/-! ## Article 8 — Azores earthquake reconstruction -/

/-- Source: Lei 107-B/2003 [decreto] art. 8 (vigor 1900-01-01). Transfer to the Azores Regional Government from the
INH Programa Realojamento: at most 20 000 000 €, for the reconstruction on Faial and Pico. -/
def azoresTransferOk (amount : Cents) (forFaialPicoReconstruction : Bool) : Bool :=
  forFaialPicoReconstruction && decide (0 ≤ amount ∧ amount ≤ 2000000000)

/-! ## Article 9 — NHS payments -/

/-- Source: Lei 107-B/2003 [decreto] art. 9 n.º 1 e 2 (vigor 1900-01-01). A credit assignment on NHS debts may stipulate
moratory interest below the legal rate only by joint despacho of the Ministers of Finance and Health. -/
def assignmentOk (moratoryRate legalRate : Rate) (jointDespacho : Bool) : Bool :=
  decide (moratoryRate ≥ legalRate) || jointDespacho

/-- Source: Lei 107-B/2003 [decreto] art. 9 n.º 3 e 4 (vigor 1900-01-01). IGIF loan: only when the pressupostos of
Lei 91/2001 arts. 22 n.º 3 and 23 n.º 3 are met, up to 600 000 000 €, to regularize the Treasury advances by the end
of the budget year. -/
def igifLoanOk (amount : Cents) (pressupostos toRegularizeAdvances : Bool) : Bool :=
  pressupostos && toRegularizeAdvances && decide (0 ≤ amount ∧ amount ≤ 60000000000)

/-! ## Article 10 — retention of transfers -/

/-- Recipient of the transfer. -/
inductive Recipient | autonomousBody | region | municipality
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Creditors whose debts justify retention. -/
inductive Creditor | cga | adse | sns | socialSecurity | treasury | taxes | euFunds | otherCreditor
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 10 n.º 1-3 (vigor 1900-01-01). Whether retaining `amount` is lawful: the
debt must be due and enforceable and owed to a listed creditor; for regions at most 5 % of the annual transfer of
Lei 13/98 art. 30 (`annualTransfer`, parameter); for municipalities only as Lei 42/98 art. 8 allows. -/
def retentionOk (r : Recipient) (c : Creditor) (vencido exigivel : Bool) (amount annualTransfer : Cents)
    (lei42art8Allows : Bool) : Bool :=
  vencido && exigivel && c != .otherCreditor && decide (0 ≤ amount) &&
  match r with
  | .autonomousBody => true
  | .region => withinPct amount annualTransfer 5000
  | .municipality => lei42art8Allows

/-! ## Article 11 — local share in State taxes -/

/-- Source: Lei 107-B/2003 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Global municipal share in State taxes. -/
def municipalShare : Cents := 225100166700

/-- Source: Lei 107-B/2003 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Global Fundo de Financiamento das Freguesias. -/
def fff : Cents := 18450833300

/-- Source: Lei 107-B/2003 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Rate of Lei 42/98 arts. 14.º-A n.º 1 and 15
n.º 4 in 2004: 2 %. -/
def rate2004 : Rate := 2000

/-- Source: Lei 107-B/2003 [decreto] art. 11 n.º 1 e 2 (vigor 1900-01-01). Per-entity amounts (mapas XIX, XX) must
add up to the global amounts. -/
def mapsConsistent (municipalities parishes : List Cents) : Bool :=
  decide (municipalities.foldl (· + ·) 0 = municipalShare) && decide (parishes.foldl (· + ·) 0 = fff)

/-! ## Article 12 — transfer of competences to municipalities -/

/-- Source: Lei 107-B/2003 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Extended deadline of Lei 159/99 art. 4 n.º 1. -/
def competenceDeadline : Date := ⟨2004, 12, 31⟩

/-- Source: Lei 107-B/2003 [decreto] art. 12 n.º 2 e 3 (vigor 1900-01-01). The legislative authorization and the
funding transfers are usable during 2004 (the transfers only for competences transferred under n.º 2 a)). -/
def usableUnderArt12 (d : Date) (forCompetenceTransferredUnder2a : Bool) : Bool :=
  decide (d.y = 2004) && forCompetenceTransferredUnder2a

/-! ## Article 14 — metropolitan areas and intermunicipal communities -/

/-- Source: Lei 107-B/2003 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Appropriation for AM/CIM activities. -/
def amCimAppropriation : Cents := 250000000

/-- Source: Lei 107-B/2003 [decreto] art. 14 n.º 1 e 3 a) (vigor 1900-01-01). Entities counted: existing (or created)
by 31-3-2004. -/
def eligibleEntity (createdOn : Date) : Bool := decide (createdOn ≤ (⟨2004, 3, 31⟩ : Date))

/-- Source: Lei 107-B/2003 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Processing deadline for quarter `q` (2-4):
the 15th of the first month of the quarter; no processing for Q1 (the first one is at the start of Q2). -/
def processingDate (q : Nat) : Option Date :=
  if 2 ≤ q ∧ q ≤ 4 then some ⟨2004, 3 * (q - 1) + 1, 15⟩ else none

example : processingDate 2 = some ⟨2004, 4, 15⟩ := by decide
example : processingDate 4 = some ⟨2004, 10, 15⟩ := by decide

/-- Source: Lei 107-B/2003 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Directly proportional share under one
criterion: an entity with value `x` out of a total `X` (b: associated municipalities, c: their share in State
taxes; a: x = 1, X = number of entities on 31-3-2004) gets `share` of `pool` exactly when share · X = pool · x. -/
def proportionalShareOk (share pool x X : Int) : Bool := decide (share * X = pool * x)

/-! ## Article 18 — retention of municipal funds -/

/-- Source: Lei 107-B/2003 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Retention: 0,2 % of FBM + FGM + FCM of each
mainland municipality (units of 10⁻⁵ cent). -/
def retention18 (fbm fgm fcm : Cents) : Int := scaled (fbm + fgm + fcm) 200

/-- Destination of the remainder of the retention. -/
inductive Dest18 | ccdr | amCim
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 18 n.º 1 e 2 (vigor 1900-01-01). Split of the retention: one tenth is DGAL
own revenue; the rest goes to the CCDR, or to the AM/CIM when the municipality belongs to one. -/
def split18 (fbm fgm fcm : Cents) (inAmCim : Bool) : Int × Int × Dest18 :=
  let r := retention18 fbm fgm fcm
  (r / 10, r - r / 10, if inAmCim then .amCim else .ccdr)

/-! ## Article 20 — municipal borrowing in 2004 -/

/-- Source: Lei 107-B/2003 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Ceiling on 2004 debt service (amortization and
interest of medium/long-term loans, including municipal companies and associations), in units of 1/40 cent: the
larger of 1/8 of FBM + FGM + FCM and 10 % of the prior year's investment expenditure. -/
def serviceCeiling40 (funds investPrev : Cents) : Int := max (5 * funds) (4 * investPrev)

/-- Source: Lei 107-B/2003 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The debt service respects the ceiling. -/
def withinCeiling (service funds investPrev : Cents) : Bool :=
  decide (40 * service ≤ serviceCeiling40 funds investPrev)

theorem ceiling_is_max (s f i : Int) :
    withinCeiling s f i = true ↔ (8 * s ≤ f ∨ 10 * s ≤ i) := by
  simp only [withinCeiling, serviceCeiling40, decide_eq_true_eq]; (simp only [Cents] at *; omega)

/-- Kind of new medium/long-term loan. -/
inductive LoanKind | ordinary | euCofunded | financialRecovery
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 20 n.º 1-3, 6 e 7 (vigor 1900-01-01). Whether a new loan is allowed, given
the debt service before (`service`) and added in 2004 by the loan (`newService`): municipalities already over the
ceiling may not borrow (n.º 2) and others only within their share of the rationed 2002 amortizations (n.º 3); EU
co-funded loans are exempt from n.º 2-3 with joint despacho (n.º 6); recovery loans (Lei 42/98 art. 25) are
outside the rationing if they do not raise net debt and the study was sent to DGO (n.º 7). N.º 1 always binds. -/
def newLoanOk (k : LoanKind) (service newService funds investPrev amount rationShare : Cents)
    (jointDespacho noNetDebtIncrease studySent : Bool) : Bool :=
  withinCeiling (service + newService) funds investPrev &&
  match k with
  | .ordinary => withinCeiling service funds investPrev && decide (amount ≤ rationShare)
  | .euCofunded => jointDespacho
  | .financialRecovery => withinCeiling service funds investPrev && noNetDebtIncrease && studySent

/-- N.º 6 lifts n.º 2, but n.º 1 still binds: a municipality already over the ceiling can take an exempt loan only
if it carries no debt service in 2004. -/
theorem n1_binds_exempt_loans (s ns f i a q : Int) (d n st : Bool) (hover : withinCeiling s f i = false)
    (hns : 0 < ns) : newLoanOk .euCofunded s ns f i a q d n st = false := by
  simp only [newLoanOk, withinCeiling, serviceCeiling40, Bool.and_eq_false_iff, decide_eq_false_iff_not] at *
  (simp only [Cents] at *; omega)

/-- Source: Lei 107-B/2003 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Share of the rationed amortizations (2002,
corrected under n.º 9 by 2003) for one municipality, proportional to its FGM + FCM + FBM, in units of 1/total cent;
municipalities caught by n.º 2 get nothing. -/
def rationShare (pool funds : Cents) (overCeiling : Bool) : Int := if overCeiling then 0 else pool * funds

/-- Source: Lei 107-B/2003 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Aggregate net municipal debt (SEC95) on
31-12-2004 may not exceed that of 31-12-2003. -/
def aggregateDebtOk (debt2003 debt2004 : Cents) : Bool := decide (debt2004 ≤ debt2003)

/-! ## Article 24 — social complements -/

/-- Source: Lei 107-B/2003 [decreto] art. 24 (vigor 1900-01-01). State-budget share of the charge of social
complements securing minimum pensions (Lei 32/2002 art. 59) when it exceeds the social pension: 50 % (units of
half cents); the rest is financed as the family-protection subsystem. -/
def stateShare24 (charge : Cents) (exceedsSocialPension : Bool) : Int :=
  if exceedsSocialPension then charge else 0

/-! ## Article 27 — transfers for capitalization -/

/-- Source: Lei 107-B/2003 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Part of the employee contribution rate
allocated to the FEFSS: up to 2 percentage points. -/
def fefssAllocationOk (pp : Rate) : Bool := decide (0 ≤ pp ∧ pp ≤ 2000)

/-- Revenue sources considered by art. 27 n.º 2-3. -/
inductive Revenue27 | extraordinaryRecovery (year : Nat) | previdencialBalance | assetSale | other
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 27 n.º 2 e 3 (vigor 1900-01-01). Whether a revenue goes to the FEFSS:
2004 extraordinary debt recovery, annual balances of the previdencial subsystem and asset-sale revenue. -/
def toFEFSS : Revenue27 → Bool
  | .extraordinaryRecovery y => y == 2004
  | .previdencialBalance | .assetSale => true
  | .other => false

/-! ## Article 31 — interior regime -/

/-- Source: Lei 107-B/2003 [decreto] art. 31 n.º 1 (vigor 1900-01-01). The Lei 171/99 regime stays in force until the
end of 2004. -/
def interiorRegimeInForce (d : Date) : Bool := decide (d ≤ (⟨2004, 12, 31⟩ : Date))

/-- Source: Lei 107-B/2003 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Necessary conditions for the special IRC
rates: seat or management in the area, more than 75 % of the payroll there, and simplified-regime profit. -/
def specialIrcEligible (seatInArea : Bool) (payrollInArea totalPayroll : Cents) (simplified : Bool) : Bool :=
  seatInArea && decide (payrollInArea * 100 > totalPayroll * 75) && simplified

theorem exactly_75_fails (s : Bool) (t : Int) (sim : Bool) :
    specialIrcEligible s (3 * t) (4 * t) sim = false := by
  simp only [specialIrcEligible, Bool.and_eq_false_iff, decide_eq_false_iff_not]; (simp only [Cents] at *; omega)

/-! ## Article 32 — Directive 2003/49/CE authorization -/

/-- Source: Lei 107-B/2003 [decreto] art. 32 n.º 2 a) (vigor 1900-01-01). Ceiling on the withholding rate on
interest and royalties to associated EU companies, by year `k` (1-based) since the directive's application date:
10 % in years 1-4, 5 % in years 5-8, exempt afterwards. -/
def withholdingCeiling (k : Nat) : Rate :=
  if k ≤ 4 then 10000 else if k ≤ 8 then 5000 else 0

theorem withholdingCeiling_antitone (a b : Nat) (h : a ≤ b) :
    withholdingCeiling b ≤ withholdingCeiling a := by
  unfold withholdingCeiling
  by_cases h1 : b ≤ 4 <;> by_cases h2 : b ≤ 8 <;> by_cases h3 : a ≤ 4 <;> by_cases h4 : a ≤ 8 <;>
    simp only [h1, h2, h3, h4, if_true, if_false] <;> (simp only [Rate] at *; omega)

/-! ## Article 34 — VAT on fuel resellers (CIVA arts. 68.º-A to 68.º-G) -/

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Taxable value of the period (CIVA art. 68.º-B
n.º 1 e 3): sales of gasoline, diesel and petróleo carburante minus their acquisition value, both VAT excluded,
leaving out deliveries on behalf of the distributor; floored at 0 (the text is silent on a negative margin). -/
def taxableMargin (sales onBehalfOfDistributor acquisitions : Cents) : Cents :=
  max 0 (sales - onBehalfOfDistributor - acquisitions)

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). VAT due by the reseller (CIVA art. 68.º-A and
68.º-B n.º 2): the rate applied to the margin (units of 10⁻⁵ cent). -/
def resellerVat (sales onBehalf acquisitions : Cents) (rate : Rate) : Int :=
  scaled (taxableMargin sales onBehalf acquisitions) rate

/-- Input VAT borne by a reseller. -/
inductive InputKind | fuelPurchase | investmentOrSelling
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Deductibility (CIVA art. 68.º-C): VAT on
domestic, intra-EU or imported fuel is not deductible; on investments and selling expenses, general rules. -/
def deductible : InputKind → Bool
  | .fuelPurchase => false
  | .investmentOrSelling => true

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). A buyer's deduction (CIVA art. 68.º-D): only
on a legal invoice (plate number may replace buyer data except the NIF), and never on deliveries for the
distributor's account ("IVA - Não confere direito à dedução"). -/
def buyerMayDeduct (generalRight legalInvoice hasNif onBehalfOfDistributor : Bool) : Bool :=
  generalRight && legalInvoice && hasNif && !onBehalfOfDistributor

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Resellers under the regime cannot use the art.
53 exemption or the art. 60 small-retailer regime (CIVA art. 68.º-G). -/
def mayUseArt53or60 (underFuelRegime : Bool) : Bool := !underFuelRegime

/-- Source: Lei 107-B/2003 [decreto] art. 34 n.º 2 e 4 (vigor 1900-01-01). Resellers previously under art. 53 or 60
file a declaration within 15 days from the regime's entry into force (1-1-2004), effective at that date. -/
def declarationDeadline : Date := entryIntoForce.addDays 15

example : declarationDeadline = ⟨2004, 1, 16⟩ := by decide +kernel

theorem margin_no_negative_tax (s o a : Int) (r : Int) (hr : 0 ≤ r) : 0 ≤ resellerVat s o a r := by
  simp only [resellerVat, scaled, taxableMargin]
  exact Int.mul_nonneg (Int.le_max_left _ _) hr

/-! ## Article 38 — ISP surcharge -/

/-- Fuel subject to the surcharge. -/
inductive Fuel | gasoline | roadDiesel
  deriving DecidableEq, Repr

/-- Source: Lei 107-B/2003 [decreto] art. 38 n.º 5 (vigor 1900-01-01). Surcharge per litre (cents): 0,05 € on
gasoline, 0,25 € on road diesel (coloured and marked included), as given in the DB. -/
def surcharge : Fuel → Cents
  | .gasoline => 5
  | .roadDiesel => 25

/-- Source: Lei 107-B/2003 [decreto] art. 38 n.º 5 (vigor 1900-01-01). Annual surcharge revenue that is own revenue
of the Lei 33/96 art. 18 fund: the surcharge collected, capped at 30 000 000 €. -/
def fundRevenue (litresGasoline litresDiesel : Int) : Cents :=
  min (surcharge .gasoline * litresGasoline + surcharge .roadDiesel * litresDiesel) 3000000000

/-- Source: Lei 107-B/2003 [decreto] art. 38 n.º 6 (vigor 1900-01-01). The surcharge is part of the unit rate fixed
under n.º 1-2, so a rate is admissible only if it is at least the surcharge. -/
def rateIncludesSurcharge (f : Fuel) (unitRate : Cents) : Bool := decide (surcharge f ≤ unitRate)

theorem fundRevenue_le_cap (g d : Int) : fundRevenue g d ≤ 3000000000 := by
  simp only [fundRevenue]; exact Int.min_le_right _ _

/-! ## Article 41 — IMV update -/

/-- Source: Lei 107-B/2003 [decreto] art. 41 (vigor 1900-01-01). Updated IMV value (tables I-IV): old value + 2 %,
exact (units of 10⁻⁵ cent; rounding not stated). -/
def imvUpdated (old : Cents) : Int := old * 100000 + scaled old 2000

/-! ## Articles 52, 53 and 62 — liabilities -/

/-- Source: Lei 107-B/2003 [decreto] art. 62 (vigor 1900-01-01). Additional net direct borrowing for the operations
of arts. 52 and 53: up to 600 000 000 €. -/
def art62Limit : Cents := 60000000000

/-- Source: Lei 107-B/2003 [decreto] art. 53 (vigor 1900-01-01). Sub-ceilings of art. 53: h) 1 250 000 €,
i) 100 000 000 €, l) 25 000 000 €; other items have no amount limit. -/
def limit53 : Char → Option Cents
  | 'h' => some 125000000
  | 'i' => some 10000000000
  | 'l' => some 2500000000
  | _ => none

/-- Source: Lei 107-B/2003 [decreto] art. 53 (vigor 1900-01-01). Whether a settlement under item `c` is within its
sub-ceiling; for f) the liability must have been contracted by 31-12-2002, for a) the body extinct or to be
extinct in 2004 (`extinctBy`). -/
def settlementOk (c : Char) (amount : Cents) (contractedOn extinctBy : Date) : Bool :=
  decide (0 ≤ amount) &&
  (match limit53 c with | some l => decide (amount ≤ l) | none => true) &&
  (if c = 'f' then decide (contractedOn ≤ (⟨2002, 12, 31⟩ : Date)) else true) &&
  (if c = 'a' then decide (extinctBy.y ≤ 2004) else true)

/-- Source: Lei 107-B/2003 [decreto] art. 52 (vigor 1900-01-01). Acquisition of credits / assumption of liabilities
of public companies and Armed Forces factories: allowed (by the Minister of Finance or delegate) within the art. 62
limit, counted together with the financing of art. 53. -/
def art52Ok (art52Total art53Financed : Cents) : Bool :=
  decide (0 ≤ art52Total ∧ art52Total + art53Financed ≤ art62Limit)

theorem art53_subceilings_fit : (125000000 + 10000000000 + 2500000000 : Int) ≤ art62Limit := by decide

/-! ## Article 54 — EU-fund advances -/

/-- Source: Lei 107-B/2003 [decreto] art. 54 n.º 2 (vigor 1900-01-01). Ceilings at each moment: a) FEDER, community
initiatives and Cohesion Fund 800 000 000 €; b) FEOGA-Orientação and IFOP 250 000 000 €. -/
def advCeilingA : Cents := 80000000000
/-- Source: Lei 107-B/2003 [decreto] art. 54 n.º 2 b) (vigor 1900-01-01). FEOGA-Orientação / IFOP ceiling. -/
def advCeilingB : Cents := 25000000000

/-- Source: Lei 107-B/2003 [decreto] art. 54 n.º 2-4 (vigor 1900-01-01). Outstanding advances (prior years included,
n.º 4) respect the ceilings; with the compensation authorization (n.º 3) only their sum is bound. -/
def advancesOk (a b : Cents) (compensationAuthorized : Bool) : Bool :=
  if compensationAuthorized then decide (a + b ≤ advCeilingA + advCeilingB)
  else decide (a ≤ advCeilingA ∧ b ≤ advCeilingB)

theorem compensation_widens (a b : Int) (h : advancesOk a b false = true) : advancesOk a b true = true := by
  simp [advancesOk] at *; (simp only [Cents] at *; omega)

/-- Source: Lei 107-B/2003 [decreto] art. 54 n.º 6 (vigor 1900-01-01). FSE advances borne by the social-security
budget: up to 160 000 000 €. -/
def fseCeiling : Cents := 16000000000

/-- Source: Lei 107-B/2003 [decreto] art. 54 n.º 1 (vigor 1900-01-01). QCA II/III Treasury operations must be
regularized by the end of the 2005 budget year. -/
def regularizationDeadline : Date := ⟨2005, 12, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 61 n.º 1, 3 e 6 (vigor 1900-01-01). 2002 Budget: ceilings 900 M€ / 300 M€,
FSE 240 M€, regularization by the end of 2003. -/
def euAdvances2002 : Cents × Cents × Cents × Nat := (90000000000, 30000000000, 24000000000, 2003)

theorem euAdvances_2004_vs_2002 :
    advCeilingA < euAdvances2002.1 ∧ advCeilingB < euAdvances2002.2.1 ∧ fseCeiling < euAdvances2002.2.2.1 ∧
    regularizationDeadline.y = euAdvances2002.2.2.2 + 2 := by decide

/-! ## Article 57 — guarantees -/

/-- Source: Lei 107-B/2003 [decreto] art. 57 n.º 1-4 (vigor 1900-01-01). 2004 guarantee ceilings: State net annual
flows 1 600 000 000 € excluding operations from EU deliberations; credit/investment insurance 200 000 000 €;
other public legal persons 10 000 000 € net. -/
def guaranteesOk (stateNetNonEU creditInsurance publicPersonsNet : Cents) : Bool :=
  decide (stateNetNonEU ≤ 160000000000) && decide (creditInsurance ≤ 20000000000) &&
  decide (publicPersonsNet ≤ 1000000000)

/-! ## Article 58 — chapter 60 balances -/

/-- Source: Lei 107-B/2003 [decreto] art. 58 n.º 1 e 2 (vigor 1900-01-01). A 2004 chapter-60 balance (current
transfers, subsidies, financial assets, other current expenditure) may pay an expense payable by 15-2-2005 if the
obligation arose by 31-12-2004 and its amount was then known or estimable. -/
def balanceUseOk (eligibleHeading : Bool) (obligationOn paymentOn : Date) (amountKnownOrEstimable : Bool) : Bool :=
  eligibleHeading && decide (obligationOn ≤ (⟨2004, 12, 31⟩ : Date)) &&
  decide (paymentOn ≤ (⟨2005, 2, 15⟩ : Date)) && amountKnownOrEstimable

/-! ## Article 61 — borrowing -/

/-- Source: Lei 107-B/2003 [decreto] art. 61 (vigor 2004-12-31). Ceiling on the increase of global direct net
borrowing to finance the 2004 budget (SFA included): 11 104 220 760 €. -/
def netBorrowingCeiling : Cents := 1110422076000

/-- Source: Lei 107-B/2003 [decreto] art. 63 n.º 1 a) (vigor 1900-01-01). The issuance ceiling adds the net
borrowing limits of arts. 61 and 62 (plus amortizations and other debt reductions, here `reductions`). -/
def issuanceCeiling (reductions : Cents) : Cents := netBorrowingCeiling + art62Limit + reductions

theorem combined_net_limit : netBorrowingCeiling + art62Limit = 1170422076000 := by decide

end Law.Acts.Lei_107_B_2003.P013
