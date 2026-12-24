import Law.Common

/-!
# Regulamento da CMVM 7/2003 — CMVM fees (taxas, tarifas e outros montantes), batch 007

## Articles formalized
All `[corpo]`: 2, 5, 6, 9-A, 12, 12-B, 14, 15, 17.
Taken from outside the batch, read from the DB: art. 1 n.º 1 b) (internalizadores sistemáticos), only
as one of the cases that art. 2 n.º 4 names for the 250 € averbamento fee.

## Modelling choices and readings
* Units: money in cents, rates in milli-percent (`Law.Common`); 0,1 ‰ = `10`, 0,15 ‰ = `15`,
0,05 ‰ = `5`, 2 % = `2000`. Fees that mix a fixed amount with a per-mille part are kept exact in
units of 10⁻⁵ cent (`fine`); the statute gives no rounding rule.

* «não podendo a coleta ser superior a …» (art. 5 n.º 2, art. 6 n.º 1 a) and b)): the cap either
  bounds the whole amount (fixed part + per-mille part, `CapReading.total`) or only the per-mille
  increment (`CapReading.increment`). Both are encoded; `capReadings_gap` shows they differ by at
  most the fixed part and only once the uncapped amount exceeds the cap.
* Art. 2 n.º 1 k) and n.º 2: registration of collective-investment management activities is
  modelled as a sequence of requests (`kRun`); each request pays according to what the requester
  already holds. «Salvo quando o requerente seja sociedade de investimento … autogerida» gives a flat
  2 500 € (`kSelfManagedFee`); n.º 2 add-ons are not combined with it.
* Art. 6 n.º 1 i) «campanhas publicitárias com até 4 peças, no valor de (euro) 1 000, a que
  acrescem (euro) 150 por cada peça e ou renovação do pedido de aprovação»: reading A (1 000 €
  covers up to 4 pieces, 150 € per further piece and per renewal) and reading B (150 € per every
  piece on top of 1 000 €) are both encoded.
* Art. 12-B «realizado dois dias úteis após o prazo»: read as at least two working days late.
* Business days (art. 17 n.º 2 a)) skip Saturdays, Sundays and a holiday calendar given as a
  parameter. The 15-day (n.º 2 b)) and 8-day (n.º 5) periods are counted as calendar days.
* Judgment left as inputs: art. 5 n.º 3 exemption, art. 9-A n.º 3 concrete amount, the CMVM's
  divergent deadline in art. 15 n.º 1, the qualification of the offer under CVM art. 189 n.º 1 a).

## Notes (not findings)
* Art. 12 n.º 1: the DB text carries a stray «c) Euro 750, quando tenham outros valores mobiliários
  admitidos …» after alínea e), a remnant of an older version. Because n.º 2 charges only the highest
  applicable fee and alínea e) (1 500 €) covers the same issuers, the stray line never changes the fee
  (`stray_line_harmless`).
* Art. 2 n.º 2 does not cover subalínea viii) (fundos de titularização de créditos) of n.º 1 k); a
  requester adding it always pays the full 2 500 €.
* Art. 2 n.º 2: the total for a set of k) activities does not depend on the order in which they are
  requested (`kRun_closed`, `kRun_order_AB`): 7 500 + 1 000 equals 2 500 + 6 000.
* Art. 6 n.º 1: for every issue value and under either cap reading, a prospectus in separate
  documents (registration document + securities note) never costs more than a single-document
  prospectus (`separate_le_single_equity`, `separate_le_single_debt`); for equity the caps are
  100 000 € vs 5 000 € + 50 000 €. Recorded as a design feature, not a finding.
* Art. 6 n.º 1 b) iii)/iv) count the per-mille on «valor da emissão», a) on «emissão e ou venda».
* Art. 15 information deadline (day 8 of the next month) always falls before the art. 17 n.º 1 b)
  monthly payment deadline (`info_before_monthly_payment`).

## Findings
None.

## Left out
Art. 14 n.ºs 1, 2, 6, 7 (liquidation procedure; majoração set by another portaria);
art. 14 n.º 3 beyond the plain sum; art. 9-A n.º 3 criteria (judgment).
-/

namespace Law.Acts.Regulamento_da_CMVM_7_2003.P007

open Law

/-- Euros to cents. -/
def eur (e : Int) : Cents := e * 100

/-- Cents to exact units of 10⁻⁵ cent (the unit of `Cents × Rate`). -/
def fine (c : Cents) : Int := c * 100000

/-- How a «não podendo a coleta ser superior a» cap is applied. -/
inductive CapReading
  | total      -- cap bounds fixed part + per-mille part
  | increment  -- cap bounds only the per-mille part
  deriving DecidableEq, Repr

/-- Fixed amount plus `rate` of `value`, capped; result in 10⁻⁵ cent. -/
def cappedFee (r : CapReading) (base value : Cents) (rate : Rate) (cap : Cents) : Int :=
  match r with
  | .total => min (fine base + value * rate) (fine cap)
  | .increment => fine base + min (value * rate) (fine cap)

/-- The two cap readings agree until the uncapped total reaches the cap, and differ by at most
the fixed part. -/
theorem capReadings_gap (base value : Cents) (rate : Rate) (cap : Cents)
    (hb : 0 ≤ base) :
    cappedFee .total base value rate cap ≤ cappedFee .increment base value rate cap ∧
    cappedFee .increment base value rate cap - cappedFee .total base value rate cap ≤ fine base ∧
    (fine base + value * rate ≤ fine cap →
      cappedFee .total base value rate cap = cappedFee .increment base value rate cap) := by
  unfold Cents Rate at *
  simp only [cappedFee, fine, Int.min_def]
  refine ⟨?_, ?_, ?_⟩ <;> (try intro) <;> (repeat' split) <;> omega

/-! ## Art. 2 — registration of markets, systems, activities, services and rules -/

/-- Investment services of art. 2 n.º 1 i) (1 500 €) and j) (1 000 €). -/
inductive InvService
  | receptionTransmission | execution | portfolioManagement | dealingOwnAccount | custody   -- i)
  | underwriting | creditGranting | advice | offerAssistance | research | fxSafes       -- j)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 1 i) j) (vigor 2018-06-28). Fee per investment service registered: 1 500 € for the services in i), 1 000 € for those in j). -/
def invServiceFee : InvService → Cents
  | .receptionTransmission | .execution | .portfolioManagement | .dealingOwnAccount | .custody =>
      eur 1500
  | _ => eur 1000

/-- Registrable items of art. 2 n.º 1 a)–j), l). -/
inductive Registrable
  | regulatedMarketMtfOtf   -- a)
  | smeGrowthOrOrganised    -- b)
  | centralSecuritiesSystem -- c)
  | settlementSystem        -- d)
  | clearingHouse           -- e)
  | ccp                     -- f)
  | ctp                     -- g)
  | armApa                  -- h)
  | service (s : InvService) -- i), j)
  | depositary              -- l)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 1 (vigor 2018-06-28). Initial-registration fee per item, due whether registration is granted or refused (k) is `kRun`). -/
def registrationFee : Registrable → Cents
  | .regulatedMarketMtfOtf => eur 7500
  | .smeGrowthOrOrganised => eur 2500
  | .centralSecuritiesSystem => eur 7500
  | .settlementSystem => eur 7500
  | .clearingHouse => eur 5000
  | .ccp => eur 7500
  | .ctp => eur 7500
  | .armApa => eur 2500
  | .service s => invServiceFee s
  | .depositary => eur 2500

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 1 (vigor 2018-06-28). «de cada»: a request covering several items pays the sum of the per-item fees. -/
def registrationRequestFee (items : List Registrable) : Cents :=
  (items.map registrationFee).foldr (· + ·) 0

/-- Collective-investment management activities of art. 2 n.º 1 k): `a` = subalíneas i)–iv)
(7 500 €), `b` = v)–vii) (2 500 €), `viii` = fundos de titularização (2 500 €). -/
inductive KAct
  | a
  | b
  | viii
  deriving DecidableEq, Repr

/-- What the requester already holds or has requested among k) i)–iv) and v)–vii). -/
structure KState where
  hasA : Bool
  hasB : Bool
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 2 (vigor 2018-06-28). Fee for one more k) activity given the current state: a) 1 000 € if the requester holds i)–iv); b) i) 1 000 € for a v)–vii) activity if it holds v)–vii); b) ii) 6 000 € for the first i)–iv) activity added to v)–vii), 1 000 € for each further one; otherwise the n.º 1 k) fee (7 500 € / 2 500 €); viii) always 2 500 €. -/
def kStep (s : KState) : KAct → Cents × KState
  | .a => (if s.hasA then eur 1000 else if s.hasB then eur 6000 else eur 7500, { s with hasA := true })
  | .b => (if s.hasA || s.hasB then eur 1000 else eur 2500, { s with hasB := true })
  | .viii => (eur 2500, s)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 1 k) (vigor 2018-06-28). Total paid for a sequence of k) activity registrations by a financial intermediary, starting from state `s`. -/
def kRun : KState → List KAct → Cents
  | _, [] => 0
  | s, x :: xs => (kStep s x).1 + kRun (kStep s x).2 xs

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 1 k) (vigor 2018-06-28). The k) fees apply only «quando o requerente seja intermediário financeiro»; a self-managed SIM/SII pays 2 500 €. -/
def kSelfManagedFee (financialIntermediary selfManagedSimSii : Bool) : Option Cents :=
  if !financialIntermediary then none
  else if selfManagedSimSii then some (eur 2500) else none

def cntA : List KAct → Nat
  | [] => 0
  | .a :: xs => cntA xs + 1
  | _ :: xs => cntA xs

def cntB : List KAct → Nat
  | [] => 0
  | .b :: xs => cntB xs + 1
  | _ :: xs => cntB xs

def cntV : List KAct → Nat
  | [] => 0
  | .viii :: xs => cntV xs + 1
  | _ :: xs => cntV xs

/-- Closed form of the k) total, depending only on the counts (so not on the order). -/
def kClosed (s : KState) (na nb nv : Nat) : Int :=
  250000 * (nv : Int) +
  (if s.hasA then 100000 * ((na : Int) + nb)
   else if s.hasB then (if na > 0 then 600000 + 100000 * ((na : Int) + nb - 1) else 100000 * (nb : Int))
   else if na > 0 then 750000 + 100000 * ((na : Int) + nb - 1)
   else if nb > 0 then 250000 + 100000 * ((nb : Int) - 1) else 0)

/-- The art. 2 n.º 2 add-on scheme is order-independent: the total depends only on how many
activities of each group are registered. -/
theorem kRun_closed (xs : List KAct) (s : KState) :
    kRun s xs = kClosed s (cntA xs) (cntB xs) (cntV xs) := by
  induction xs generalizing s with
  | nil => cases s with | mk ha hb => cases ha <;> cases hb <;> simp [kRun, kClosed, cntA, cntB, cntV]
  | cons x xs ih =>
    cases s with
    | mk ha hb =>
      cases x <;> cases ha <;> cases hb <;>
        simp only [kRun, kStep, ih, kClosed, cntA, cntB, cntV, eur] <;> simp <;> unfold Cents at * <;> (repeat' split) <;> omega

theorem kRun_order_AB :
    kRun ⟨false, false⟩ [.a, .b] = kRun ⟨false, false⟩ [.b, .a] := by decide

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 3 (vigor 2018-06-28). Fee for the initial alphanumeric code of a securitisation company, by issue amount (cents): ≤ 100 M€ → 5 000 €; ≤ 750 M€ → 10 000 €; above → 20 000 €. -/
def securitisationCodeFee (issue : Cents) : Cents :=
  if issue ≤ eur 100000000 then eur 5000
  else if issue ≤ eur 750000000 then eur 10000
  else eur 20000

theorem securitisationCodeFee_mono (x y : Cents) (h : x ≤ y) :
    securitisationCodeFee x ≤ securitisationCodeFee y := by
  unfold Cents at *; simp only [securitisationCodeFee, eur]; (repeat' split) <;> (try unfold Cents at *) <;> omega

/-- One cent above 100 M€ doubles the fee. -/
theorem securitisationCode_cliff :
    securitisationCodeFee (eur 100000000 + 1) = 2 * securitisationCodeFee (eur 100000000) := by decide

/-- Registers whose rule-averbamentos art. 2 n.º 4 charges. -/
inductive RuleRegister
  | systematicInternaliser  -- art. 1 n.º 1 b)
  | art2item (r : Registrable)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 2 n.º 4 (vigor 2018-06-28). 250 € per averbamento to the register of rules for art. 1 n.º 1 b) and art. 2 n.º 1 a)–f). -/
def ruleAverbamentoFee : RuleRegister → Option Cents
  | .systematicInternaliser => some (eur 250)
  | .art2item .regulatedMarketMtfOtf | .art2item .smeGrowthOrOrganised
  | .art2item .centralSecuritiesSystem | .art2item .settlementSystem
  | .art2item .clearingHouse | .art2item .ccp => some (eur 250)
  | _ => none

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 1 n.º 1 b) (vigor 2018-06-28). Initial registration of a systematic internaliser: 2 500 € (read from the DB; used only to name the art. 2 n.º 4 case). -/
def systematicInternaliserFee : Cents := eur 2500

/-! ## Art. 5 — takeover bids, squeeze-out and sell-out -/

/-- Procedures of art. 5 n.º 1. -/
inductive Art5Proc
  | takeoverBid   -- a)
  | squeezeOut    -- f)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 5 n.º 1 a) f) (vigor 2018-06-28). Fee for examining the documents: takeover bid 10 000 €, squeeze-out (aquisição potestativa) 7 500 €. -/
def art5BaseFee : Art5Proc → Cents
  | .takeoverBid => eur 10000
  | .squeezeOut => eur 7500

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 5 n.º 2 (vigor 2018-06-28). Takeover-bid fee once registration is granted, in 10⁻⁵ cent: 10 000 € plus 0,1 ‰ of the operation (cap 100 000 €) for a voluntary bid outside CVM art. 189 n.º 1 a) or a bid on debt-like securities, otherwise 0,15 ‰ (cap 150 000 €). n.º 3: CMVM may exempt a recovery operation. -/
def takeoverFee (r : CapReading) (granted voluntary art189_1a_applies debtLike : Bool)
    (cmvmExemptsRecovery : Bool) (operation : Cents) : Int :=
  if cmvmExemptsRecovery then 0
  else if !granted then fine (eur 10000)
  else if (voluntary && !art189_1a_applies) || debtLike then
    cappedFee r (eur 10000) operation 10 (eur 100000)
  else cappedFee r (eur 10000) operation 15 (eur 150000)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 5 n.º 4 (vigor 2018-06-28). Sell-out (alienação potestativa) verification fee: 500 € if the requester holds less than 2 % of the share capital, 1 500 € otherwise. -/
def sellOutFee (stake : Rate) : Cents :=
  if stake < 2000 then eur 500 else eur 1500

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 5 n.º 5 (vigor 2018-06-28). The n.º 1 and n.º 4 amounts are paid with the request and never refunded, even if the request is withdrawn. -/
def art5Refund (_withdrawn : Bool) : Cents := 0

/-! ## Art. 6 — prospectuses, information documents, advertising -/

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 6 n.º 1 a) (vigor 2018-06-28). Single-document prospectus, in 10⁻⁵ cent: equity 10 000 € + 0,15 ‰ (cap 100 000 €); other securities 2 500 € + 0,05 ‰ (cap 50 000 €). -/
def singleProspectusFee (r : CapReading) (equity : Bool) (value : Cents) : Int :=
  if equity then cappedFee r (eur 10000) value 15 (eur 100000)
  else cappedFee r (eur 2500) value 5 (eur 50000)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 6 n.º 1 b) (vigor 2018-06-28). Prospectus in separate documents, in 10⁻⁵ cent: registration document (equity 5 000 €, other 2 000 €) plus securities note (equity 1 500 € + 0,1 ‰, cap 50 000 €; other 500 € + 0,05 ‰, cap 25 000 €). -/
def separateProspectusFee (r : CapReading) (equity : Bool) (value : Cents) : Int :=
  if equity then fine (eur 5000) + cappedFee r (eur 1500) value 10 (eur 50000)
  else fine (eur 2000) + cappedFee r (eur 500) value 5 (eur 25000)

theorem separate_le_single_equity (r : CapReading) (v : Cents) (hv : 0 ≤ v) :
    separateProspectusFee r true v < singleProspectusFee r true v := by
  unfold Cents at *
  cases r <;> simp only [separateProspectusFee, singleProspectusFee, cappedFee, fine, eur, Int.min_def] <;>
    simp <;> (repeat' split) <;> omega

theorem separate_le_single_debt (r : CapReading) (v : Cents) (hv : 0 ≤ v) :
    separateProspectusFee r false v ≤ singleProspectusFee r false v := by
  unfold Cents at *
  cases r <;> simp only [separateProspectusFee, singleProspectusFee, cappedFee, fine, eur, Int.min_def] <;>
    (repeat' split) <;> omega

/-- Other documents of art. 6 n.º 1 c)–h). -/
inductive Art6Doc
  | baseProspectus | preliminaryProspectus | supplement | equivalentDocument
  | commercialPaperNote | priipKid (update : Bool)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 6 n.º 1 c)–h) (vigor 2018-06-28). Fixed fees: base prospectus 5 000 €, preliminary prospectus 2 000 €, supplement 1 500 €, CVM art. 134 n.º 2 a) equivalent document 5 000 €, commercial-paper note 1 000 €, PRIIP KID 1 000 € except its updates. -/
def art6DocFee : Art6Doc → Cents
  | .baseProspectus => eur 5000
  | .preliminaryProspectus => eur 2000
  | .supplement => eur 1500
  | .equivalentDocument => eur 5000
  | .commercialPaperNote => eur 1000
  | .priipKid upd => if upd then 0 else eur 1000

/-- Readings of art. 6 n.º 1 i). -/
inductive AdReading
  | firstFourIncluded  -- A: 1 000 € covers up to 4 pieces
  | everyPiece         -- B: 150 € for every piece on top of 1 000 €
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 6 n.º 1 i) (vigor 2018-06-28). Advertising campaign: 1 000 € plus 150 € per piece and/or renewal of the approval request, under reading A or B. -/
def adCampaignFee (r : AdReading) (pieces renewals : Nat) : Cents :=
  match r with
  | .firstFourIncluded => eur 1000 + eur 150 * (((pieces - 4 : Nat) : Int) + (renewals : Int))
  | .everyPiece => eur 1000 + eur 150 * ((pieces : Int) + (renewals : Int))

theorem adReadings_gap (p n : Nat) :
    adCampaignFee .everyPiece p n - adCampaignFee .firstFourIncluded p n = eur 150 * ((min p 4 : Nat) : Int) := by
  unfold Cents at *; simp only [adCampaignFee, eur]; omega

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 6 n.º 2 (vigor 2018-06-28). The fixed amounts of n.º 1 are paid with the request and not refunded if it is withdrawn. -/
def art6Refund (_withdrawn : Bool) : Cents := 0

/-! ## Art. 9-A — written answers, opinions and clarifications -/

/-- The n.º 4 exemptions. -/
structure Art9AExemptions where
  genericOpinion : Bool       -- a) published as parecer genérico (CVM art. 370)
  circular : Bool             -- b) disclosed in ofício circular or similar
  legalRight : Bool           -- c) requester has a legal right to the information
  retailInvestorSupport : Bool -- d) investor-support functions
  noCompetence : Bool         -- e) answer is that CMVM lacks competence

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 9-A n.º 1 n.º 4 (vigor 2018-06-28). Amount due: 0 if any n.º 4 exemption applies, otherwise the amount the CMVM sets (n.º 3 criteria, judgment), which must not exceed 25 000 €. -/
def art9AFee (ex : Art9AExemptions) (cmvmAmount : Cents) : Option Cents :=
  if ex.genericOpinion || ex.circular || ex.legalRight || ex.retailInvestorSupport || ex.noCompetence
  then some 0
  else if 0 ≤ cmvmAmount ∧ cmvmAmount ≤ eur 25000 then some cmvmAmount else none

/-! ## Art. 12 — quarterly fee for supervising issuer information -/

/-- An issuer's situation for art. 12. -/
structure Issuer where
  equityCap : Option Cents  -- market capitalisation if it has shares admitted
  hasDebt : Bool
  hasOther : Bool
  securitisationOrVC : Bool -- n.º 3

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The fees that apply: shares by market cap (≤ 1 000 M€ → 1 500 €; ≤ 5 000 M€ → 3 000 €; above → 4 500 €), debt 1 000 €, other securities 1 500 €. -/
def art12Applicable (i : Issuer) : List Cents :=
  (match i.equityCap with
   | none => []
   | some c => [if c ≤ eur 1000000000 then eur 1500
                else if c ≤ eur 5000000000 then eur 3000 else eur 4500]) ++
  (if i.hasDebt then [eur 1000] else []) ++
  (if i.hasOther then [eur 1500] else [])

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 12 n.º 2 n.º 3 (vigor 1900-01-01). Quarterly fee: only the highest applicable one; none for securitisation and venture-capital companies. -/
def art12Fee (i : Issuer) : Cents :=
  if i.securitisationOrVC then 0 else (art12Applicable i).foldr max 0

/-- The fee list with the stray «c) Euro 750» line (DB text) added for other securities. -/
def art12ApplicableStray (i : Issuer) : List Cents :=
  art12Applicable i ++ (if i.hasOther then [eur 750] else [])

theorem stray_line_harmless (i : Issuer) :
    (if i.securitisationOrVC then 0 else (art12ApplicableStray i).foldr max 0) = art12Fee i := by
  cases i with
  | mk cap d o sv =>
    cases sv
    · cases o <;> cases cap <;> cases d <;>
        simp [art12Fee, art12ApplicableStray, art12Applicable, eur] <;> unfold Cents at * <;> simp only [Int.max_def] <;> (repeat' split) <;> omega
    · simp [art12Fee]

/-! ## Art. 12-B — re-dissemination -/

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 12-B n.º 1 n.º 2 (vigor 1900-01-01). 100 € per report/disclosure replacing earlier content made at least two working days after the deadline; replacements of other information it entails under the same duty (`induced`) are covered by the single 100 €. -/
def redisseminationFee (workingDaysLate : Nat) (_induced : Nat) : Cents :=
  if 2 ≤ workingDaysLate then eur 100 else 0

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 12-B n.º 1 (vigor 1900-01-01). Total over several independent replacements, each with its lateness and induced replacements. -/
def redisseminationTotal (events : List (Nat × Nat)) : Cents :=
  (events.map fun e => redisseminationFee e.1 e.2).foldr (· + ·) 0

/-! ## Art. 14 — liquidation -/

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 14 n.º 3 (vigor 2019-01-01). Base of the Portaria 913-I/2003 art. 3 monthly fee: sum of the amounts the intermediary declares under norms 1.1 and 2.1 of Instrução 2/2011 for the month. -/
def monthlyBase (declared : List Cents) : Cents := declared.foldr (· + ·) 0

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 14 n.º 5 (vigor 2019-01-01). Market capitalisation on the first trading day of the quarter: quantity admitted × closing price, or × nominal value if there is no price. -/
def quarterCap (quantity : Nat) (closing : Option Cents) (nominal : Cents) : Cents :=
  quantity * (closing.getD nominal)

/-- Kinds of liquidation act for art. 14 n.º 8. -/
inductive LiqKind
  | ordinary   -- tax, tariff, other amount, compensatory interest, refund, indemnity interest
  | art10      -- a) amounts of art. 10
  | lateInterest -- b) juros de mora
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 14 n.º 8 (vigor 2019-01-01). No liquidation (even additional) or refund when the amount is below 5 €, except art. 10 amounts and late-payment interest. -/
def liquidationTakesPlace (k : LiqKind) (amount : Cents) : Bool :=
  match k with
  | .ordinary => decide (eur 5 ≤ amount)
  | .art10 | .lateInterest => true

/-! ## Art. 15 and 17 — deadlines -/

def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 15 n.º 1 (vigor 2017-01-01). Information for liquidation is due by day 8 of the month after the reference period ends (period ending in month `m` of year `y`), unless law or the CMVM fixes otherwise. -/
def infoDeadline (y m : Nat) (override : Option Date) : Date :=
  match override with
  | some d => d
  | none => let p := nextMonth y m; ⟨p.1, p.2, 8⟩

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 1 a) (vigor 2018-06-28). Annual amounts: end of January; the Portaria 913-I/2003 art. 5.º-A obligation: end of June. -/
def annualDeadline (y : Nat) (portaria5A : Bool) : Date :=
  if portaria5A then ⟨y, 6, 30⟩ else ⟨y, 1, 31⟩

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 1 b) (vigor 2018-06-28). Monthly amounts: end of the following month. -/
def monthlyDeadline (y m : Nat) : Date := let p := nextMonth y m; endOfMonth p.1 p.2

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 1 c) (vigor 2018-06-28). Quarterly amounts (quarter `q` ∈ 1..4): end of the first month of that quarter. -/
def quarterlyDeadline (y q : Nat) : Date := endOfMonth y (3 * (q - 1) + 1)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 1 d) (vigor 2018-06-28). Half-yearly amounts (semester `s` ∈ 1,2): end of the month after the semester; for Portaria 913-I/2003 art. 4 n.º 5 and art. 4.º-A n.º 1 b) c): end of the 5th month after it. -/
def semesterDeadline (y s : Nat) (portariaException : Bool) : Date :=
  let k := if portariaException then 5 else 1
  let mm := 6 * s + k   -- month index counted from January of `y`
  if mm ≤ 12 then endOfMonth y mm else endOfMonth (y + 1) (mm - 12)

/-- The quarterly fee falls due before the last month of the quarter it relates to begins (paid in advance). -/
theorem quarterly_in_advance (y q : Nat) (h1 : 1 ≤ q) (h4 : q ≤ 4) :
    (quarterlyDeadline y q).key < (⟨y, 3 * q, 1⟩ : Date).key := by
  simp only [quarterlyDeadline, endOfMonth, Date.key]
  have : Date.daysInMonth y (3 * (q - 1) + 1) ≤ 31 := by
    simp only [Date.daysInMonth]; split <;> (try split) <;> omega
  omega

theorem daysInMonth_ge (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  simp only [Date.daysInMonth]; split <;> (try split) <;> omega

/-- The art. 15 information (which art. 14 n.º 2 treats as the debtor's declaration) is due before
the art. 17 monthly payment deadline. -/
theorem info_before_monthly_payment (y m : Nat) :
    (infoDeadline y m none).key < (monthlyDeadline y m).key := by
  have := daysInMonth_ge (nextMonth y m).1 (nextMonth y m).2
  simp only [infoDeadline, monthlyDeadline, endOfMonth, Date.key]
  omega

/-- Weekday test with a holiday calendar. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool :=
  t.weekday < 5 && !holiday t

/-- Next business day after `t` (searches at most `fuel` days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | k + 1 => let u := t.addDays 1; if isBusinessDay holiday u then u else nextBusinessDay holiday u k

def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n) 60

def later (a b : Date) : Date := if a.key ≤ b.key then b else a
def earlier (a b : Date) : Date := if a.key ≤ b.key then a else b

/-- How the decision on a request was notified. -/
inductive Decision
  | express (receipt : Date)
  | tacit (formed : Date)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 3 (vigor 2018-06-28). For tacit grant or refusal the date the tacit act forms counts as the receipt of the notification. -/
def notificationDate : Decision → Date
  | .express r => r
  | .tacit f => f

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 2 a) b) (vigor 2018-06-28). Other amounts of arts. 1 to 12-B: 5 working days after receipt of the decision, or 15 days after the issue date of the liquidation note if that ends later. -/
def requestFeeDeadline (holiday : Date → Bool) (d : Decision) (noteIssued : Date) : Date :=
  later (addBusinessDays holiday (notificationDate d) 5) (noteIssued.addDays 15)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 2 c) (vigor 2018-06-28). The art. 5 n.º 5 and art. 6 n.º 2 amounts are due on the date of the request. -/
def upfrontDeadline (requestDate : Date) : Date := requestDate

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 4 (vigor 2018-06-28). Art. 10 amounts: paid on collection of the certificates or copies if that happens before the n.º 2 deadline. -/
def art10Deadline (holiday : Date → Bool) (d : Decision) (noteIssued collection : Date) : Date :=
  earlier collection (requestFeeDeadline holiday d noteIssued)

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 5 (vigor 2018-06-28). Second copies and corrective or additional liquidation notes: payment within 8 days of their (proven) receipt. -/
def secondNoteDeadline (receipt : Date) : Date := receipt.addDays 8

/-- Payments listed in art. 17 n.º 6. -/
inductive Art17Payment
  | art1n4 | portaria5A | portaria6A | portaria6B | portaria6F | other
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 7/2003 [corpo] art. 17 n.º 6 (vigor 2018-06-28). Payments under art. 1 n.º 4 and Portaria 913-I/2003 arts. 5.º-A, 6.º-A, 6.º-B, 6.º-F are definitive: no refund even if the basis ceases during the period. -/
def refundableOnCessation : Art17Payment → Bool
  | .other => true
  | _ => false

/-- n.º 2: the deadline is never earlier than either limb. -/
theorem requestFeeDeadline_ge (h : Date → Bool) (d : Decision) (n : Date) :
    (addBusinessDays h (notificationDate d) 5).key ≤ (requestFeeDeadline h d n).key ∧
    (n.addDays 15).key ≤ (requestFeeDeadline h d n).key := by
  simp only [requestFeeDeadline, later]; split <;> omega

end Law.Acts.Regulamento_da_CMVM_7_2003.P007
