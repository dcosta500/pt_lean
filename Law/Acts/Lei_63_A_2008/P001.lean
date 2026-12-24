import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 63-A/2008 (public recapitalisation of credit institutions) — batch 001

## Articles formalized (`Lei 63-A/2008 [corpo]`)
4, 6, 8-B, 8-C, 8-H, 8-K, 10, 11, 12, 13, 15-C, 15-E, 16-A, 16-C, 16-D, 18, 24, 25-B.
Art. 21 (revision clause) is triaged, see `results/triage/Lei_63_A_2008_001.jsonl`.

## Modelling choices and readings
* Money is in cents (`Law.Cents`), a percentage of assets is a `Law.Rate` in milli-percent (0,01 % = 10, 0,025 % = 25),
  compared with the amount scaled by 100 000.
* Days are `Date.toDays` numbers. "Dias úteis" are counted with `Law.Prazos.Cal.biz` (`addC`), the
  calendar a parameter. Periods in months use `Law.Prazos.addMonths`.
* The periods in «dias» of the procedure before the BdP (art. 8-B n.os 1, 7 and 9) belong to an
  administrative procedure: working days of the national calendar (Código do Procedimento
  Administrativo, art. 87). Other reading: consecutive days with the end passed, because arts. 8-K,
  12, 13 and 15-E say «dias úteis» and art. 8-B only «dias».
* The meeting of art. 16-A n.º 3 is a company act: five calendar days, the end passed from a Sunday
  or holiday (Código Civil, art. 279 e)). The five years of art. 24 n.º 1 end in the same way, and
  the conversion «nessa data» is on the passed date; other reading: on the anniversary itself.
* They do not pass: the 15 days of art. 6 (a cap on the length of the period the company sets), the
  six months of art. 8-B n.º 3 (they classify the measure) and the look-backs and notices of arts.
  8-C n.º 3, 8-H n.º 3 and 10 n.º 1.
* A business-day period that is suspended ("suspende-se"): the days already used before the suspension are subtracted
  and the rest runs again from the day the suspension ends (`suspendedBizDeadline`).
* Art. 8-B n.º 8 says the BdP's ten days are "interrompe-se" (interrupted) when it asks for more information, while
  8-K n.º 4, 12 n.º 4 and 15-E n.º 4 say "suspende-se". The main reading for 8-B n.º 8 is interruption = the ten days
  start again when the information arrives (`approvalDeadline`); the other reading, suspension, is `approvalDeadlineSusp`
  and `interrupt_vs_suspend_working_days` shows exactly when they differ.
* Art. 12 n.º 2 and 15-E n.º 2 (BdP's ten business days) and art. 13 n.º 4 (ten business days for the decision) do not
  say what starts the period: read as the receipt of the plan (12, 15-E) and the notification of the EU approval (13 n.º 1).
  Art. 24 n.º 1 does not say from when the five years run (art. 8 does not either): the start is a parameter.
* "Interesses", "complexidade", "adequado", "exceção" and similar judgments are `Bool` inputs. Art. 4 n.º 9's threshold is
  fixed by a portaria not in the text, so it is an `Option` parameter (`none` = not yet fixed).
* Art. 8-B n.º 6 d): the cumulative cap counts all the acquisitions of the kind in the restructuring period, this one
  included; the 0,01 % test uses the assets of "últimas demonstrações financeiras aprovadas" and the 0,025 % test the
  assets of "nesse momento" (two parameters).
* Art. 8-B n.º 6: the listed acts "consideram-se medidas de saída de fundos"; each "salvo" clause is read as taking the act
  out of that set. n.º 5 then obliges the institution to prevent the acts that are in it, unless they are needed to meet
  earlier legal or contractual obligations.
* Art. 4 n.º 4 and n.º 11 taken literally: a capital increase of an SA may be made only by special shares (n.º 4) but may
  also "consistir na emissão de ações ordinárias" with State underwriting (n.º 11). They are consistent if n.º 4 is about
  the shares the State itself takes up and n.º 11 about shares placed with shareholders or the public; the definitions
  encode each paragraph on its own terms and `art4_n4_n11_literal_tension` shows the literal overlap (not a finding).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.
* Art. 18 n.º 3: the two dates are for an act, and pass from a Sunday or holiday to the next working
  day (Código Civil, art. 279 e), `passaFim`). The quarterly rhythm of n.º 2 is not such a period.

## Findings
Wrong cross-references. In f) and in art. 16-D n.º 6 the finding depends on reading the target as
the evidently meant provision; in e) it does not, because the alínea itself describes the conduct.
* `art25B_e_cites_power_not_duty`: art. 25-B n.º 1 e) punishes "a violação do dever de praticar todos os atos necessários
  [...] determinadas nos termos [...] do n.º 5 do artigo 16.º-C"; the duty is in n.º 6 of art. 16-C (n.º 5 is the Minister's
  powers, addressed to the Minister). Only the reference is wrong: e) describes the conduct in the
  words of n.º 6, which are also those of art. 8-E n.º 4, the other paragraph that it cites.
* `art25B_f_cites_liability_not_cooperation`: art. 25-B n.º 1 f) punishes the breach of "dever de prestação de informações ou
  de colaboração nos termos do disposto no n.º 7 do artigo 16.º-D"; that duty is n.º 6; n.º 7 limits liability.
* `art16D_n6_cites_no_assembly_rule`: art. 16-D n.º 6 binds those who "tenham cessado funções nos termos do disposto nos n.os 2
  e 5"; cessation is in n.º 3 (and n.º 5 for top management); n.º 2 says no shareholders' resolution is needed.
In f) and in art. 16-D n.º 6 the offence/duty still exists under the evident reading; the point is
that the written reference does not reach it, which matters for a coima (strict construction of
contraordenações).

## Left out
Art. 4 n.º 12 intermediary and the commission of n.º 11 (set by the Minister); art. 8-B n.º 4 (burden sharing is a
duty to adopt, encoded as a flag only), n.º 9's application "com as necessárias adaptações"; art. 8-C n.º 4 (BdP defines
scope); art. 8-H n.º 5, 6 and 8 (cross-references to the RGICSF); the CMVM information duties (13 n.º 7, 16-D n.º 10)
are flags; art. 16-C n.º 4, 5, 7 and 16-D n.º 13 (cross-references to RGICSF); art. 18 n.º 1 content of the BdP's
monitoring; art. 24 n.º 2's terms "constantes do despacho".
-/

namespace Law.Acts.Lei_63_A_2008.P001

open Law Law.Prazos

/-! ## Shared helpers -/

/-- Number of business days (`C.biz`) in the interval `(s, e]` (zero if `e ≤ s`). -/
def bizCount (C : Cal) (s e : Nat) : Nat :=
  ((List.range (e - s)).filter (fun i => C.biz (s + 1 + i))).length

/-- Run a business-day period of `rem` days from `start`, stopping at each suspension `(a, b)` (suspended on day `a`,
running again from day `b`). -/
def bizGo (C : Cal) : Nat → Nat → List (Nat × Nat) → Nat
  | start, rem, [] => addC C.biz start rem
  | start, rem, (a, b) :: t => bizGo C b (rem - bizCount C start a) t

/-- A period of `total` business days starting on `received`, suspended by the given `(from, resume)` pairs, in order. -/
def suspendedBizDeadline (C : Cal) (received total : Nat) (susp : List (Nat × Nat)) : Nat :=
  bizGo C received total susp

/-- Length of a period of "X dias úteis, prorrogável por igual período": doubled when the extension is granted. -/
def extendedLength (base : Nat) (extended : Bool) : Nat := if extended then 2 * base else base

/-! ## Art. 4 — Modos de capitalização -/

/-- Class of the shares of the institution. -/
inductive ShareClass | ordinary | special
  deriving DecidableEq, Repr

/-- The three ways of capitalisation of art. 4 n.º 2 (the revoked d) is gone). -/
inductive CapMode | acquireOwnShares | capitalIncrease | otherInstruments
  deriving DecidableEq, Repr

/-- What the State acquires under art. 4 n.º 2 a). -/
inductive Acquired | shares | otherCapitalSecurities
  deriving DecidableEq, Repr

/-- The instruments art. 4 n.º 3 to 6 and n.º 8 to 10 speak about: shares, or the capital titles of art. 3 n.º 3 and 5. -/
inductive Instrument | shares | capitalTitlesArt3
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 1 and n.º 2 (vigor 2014-01-17). Capitalisation may use a), b) always and c) only
instruments that are eligible for own funds (`eligible`). -/
def modeAllowed : CapMode → Bool → Bool
  | .otherInstruments, eligible => eligible
  | _, _ => true

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 2 a) (vigor 2014-01-17). Acquisition of own shares held by the institution, or of
other capital titles when the institution is not an SA. -/
def acquiredInstrumentOk (isSA : Bool) (a : Acquired) : Bool :=
  if isSA then decide (a = .shares) else decide (a = .otherCapitalSecurities)

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 3 (vigor 2014-01-17). Own shares acquired in a capitalisation become special
shares automatically, whatever class they were. -/
def classAfterOwnSharesAcquisition (_before : ShareClass) : ShareClass := .special

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 4 (vigor 2014-01-17). A capital increase under n.º 2 b) of an institution that is an
SA may be made only by issuing special shares (no restriction stated for other forms). -/
def increaseClassOk (isSA : Bool) (c : ShareClass) : Bool := !isSA || decide (c = .special)

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 5 (vigor 2014-01-17). Creating the special shares needs no express statutory
provision: valid whether or not the statutes provide for them. -/
def specialSharesCreationValid (_statutesProvideExpressly : Bool) : Bool := true

/-- Regime of a share: the ordinary one, plus a priority dividend (art. 4-A) for special shares. -/
inductive Regime | ordinary | ordinaryWithPriorityDividend
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 6 (vigor 2014-01-17). Special shares follow the ordinary shares' regime except for
the priority dividend. -/
def regimeOf : ShareClass → Regime
  | .ordinary => .ordinary
  | .special => .ordinaryWithPriorityDividend

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 7 (vigor 2014-01-17). N.º 3 to 6 apply also to the capital titles of art. 3 n.º 3
and 5. -/
def n3to6Applies (_ : Instrument) : Bool := true

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 10 (vigor 2014-01-17). N.º 8 applies also to the capital titles of art. 3 n.º 3
and 5. -/
def n8Applies (_ : Instrument) : Bool := true

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 8 and n.º 9 (vigor 2014-01-17). Votes the State may cast with a holding of `holding`
votes acquired under n.º 2 a) or b): all of them on the restricted matters (contract changes, merger, split, transformation,
dissolution, or any matter needing a qualified majority); otherwise only the part above the threshold fixed by portaria
(none while it is not fixed); all of them when art. 16-A n.º 1 a) applies (`regained`). -/
def stateVotableVotes (holding : Nat) (threshold : Option Nat) (restrictedMatter regained : Bool) : Nat :=
  if regained || restrictedMatter then holding
  else match threshold with
    | none => 0
    | some t => holding - t

theorem votes_le_holding (h : Nat) (t : Option Nat) (r g : Bool) : stateVotableVotes h t r g ≤ h := by
  unfold stateVotableVotes; split <;> (try split) <;> omega

theorem votes_mono (h h' : Nat) (t : Option Nat) (r g : Bool) (hh : h ≤ h') :
    stateVotableVotes h t r g ≤ stateVotableVotes h' t r g := by
  unfold stateVotableVotes
  cases hc : (g || r) <;> cases t <;> simp <;> omega

/-- Below the threshold the State has no vote on an ordinary matter and above it exactly the excess: no jump. -/
theorem votes_ordinary_matter (h t : Nat) :
    stateVotableVotes h (some t) false false = h - t := by
  simp [stateVotableVotes]

/-- While the portaria fixing the threshold does not exist (`none`), the State votes on nothing but the restricted matters:
n.º 9 is inert. -/
theorem votes_without_threshold (h : Nat) : stateVotableVotes h none false false = 0 := by
  simp [stateVotableVotes]

/-- Source: Lei 63-A/2008 [corpo] art. 4 n.º 11 and n.º 12 (vigor 2014-01-17). The State may underwrite or guarantee the
placement of an issue of ordinary shares made as a capital increase (n.º 2 b)), to shareholders, the public or both; the
authorisation of n.º 12 covers only "os termos referidos" in n.º 11. -/
def stateMayUnderwrite (mode : CapMode) (issued : ShareClass) : Bool :=
  decide (mode = .capitalIncrease) && decide (issued = .ordinary)

/-- Literal overlap of n.º 4 and n.º 11: for an SA an issue of ordinary shares in a capital increase is rejected by n.º 4 and
contemplated by n.º 11 (reconcilable if n.º 4 is about the shares taken up by the State). -/
theorem art4_n4_n11_literal_tension :
    increaseClassOk true .ordinary = false ∧ stateMayUnderwrite .capitalIncrease .ordinary = true := by decide

/-! ## Art. 6 — Direito de preferência na subscrição -/

/-- How the holder was told of the capital increase: notice in a newspaper, e-mail, or registered letter to the holders of
registered shares. -/
inductive NoticeChannel | newspaperAd | email | registeredLetter
  deriving DecidableEq, Repr

/-- The notice that starts the period of the right of first refusal: the channel and the day of publication / sending /
dispatch. -/
structure PreferenceNotice where
  channel : NoticeChannel
  day : Nat

/-- Source: Lei 63-A/2008 [corpo] art. 6 (vigor 2012-01-12). The period to exercise the preference in a capital increase under
this law runs from the notice (publication, sending of the e-mail or dispatch of the letter) and may not exceed 15 days
(the Código das Sociedades Comerciais' limitation or suppression of the right is untouched). -/
def preferencePeriodOk (n : PreferenceNotice) (lastDay : Nat) : Bool :=
  decide (n.day ≤ lastDay) && decide (lastDay ≤ n.day + 15)

/-! ## Art. 8-B — Plano de reforço de capitais -/

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 1 (vigor 2015-03-31). The plan is due within 10 days of the notification of
art. 8-A n.º 2 (the notification day, art. 7 n.º 2, is a parameter). -/
def planDueDay (notified : Nat) : Nat := addC calendario.biz notified 10

/-- Ten working days from Friday, 2 October 2026, end on the 19th. -/
example : planDueDay (⟨2026, 10, 2⟩ : Date).toDays = (⟨2026, 10, 19⟩ : Date).toDays := by
  decide +kernel

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 1 (vigor 2015-03-31). The plan is filed in time when filed no later than the
due day. -/
def planFiledOnTime (notified filed : Nat) : Bool := decide (filed ≤ planDueDay notified)

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 2 (vigor 2015-03-31). The plan must identify at least capital-strengthening
measures (a), potential burden-sharing measures for shareholders and subordinated creditors (b), and measures to stop funds
leaving (c). -/
def planContentOk (capitalMeasures burdenSharing outflowMeasures : Bool) : Bool :=
  capitalMeasures && burdenSharing && outflowMeasures

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 3 (vigor 2015-03-31). Measures that cannot be implemented within six months of
presenting the plan are exceptional and must come with adequate guarantees and a reasoned statement on the effect on own
funds. -/
def exceptionalMeasureOk (presented implemented : Date) (guarantees reasonedStatement : Bool) : Bool :=
  if (addMonths presented 6).toDays < implemented.toDays then guarantees && reasonedStatement else true

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 4 (vigor 2015-03-31). Burden-sharing measures are always adopted within a
capitalisation with public investment, voluntary or under the following section. -/
def burdenSharingRequired (capitalisationWithPublicInvestment : Bool) : Bool := capitalisationWithPublicInvestment

/-- The acts n.º 6 lists as possible outflows of funds, with the data its exceptions depend on. -/
inductive OutflowAct
  /-- a) dividends or discretionary interest. -/
  | dividendOrInterest
  /-- b) acquisition of own shares. -/
  | ownSharesPurchase (bdpPriorAuthorisation : Bool)
  /-- c) repurchase, exchange or early redemption of own-funds-eligible instruments. -/
  | repurchase (price marketPrice : Cents) (eliminatesShortfall nearMarketConditions bdpPriorAuthorisation : Bool)
  /-- d) acquisition of holdings or businesses. -/
  | acquisitionOfHoldings (price cumulative assetsApproved assetsNow : Cents)
      (creditRecovery bdpExceptionalAuthorisation : Bool)
  /-- e) aggressive commercial practices. -/
  | aggressivePractice

/-- 0,01 % in milli-percent, the single-acquisition ceiling of 8-B n.º 6 d). -/
def singleAcquisitionRate : Rate := 10
/-- 0,025 % in milli-percent, the cumulative ceiling of 8-B n.º 6 d). -/
def cumulativeAcquisitionRate : Rate := 25

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 6 (vigor 2015-03-31). Whether an act is an outflow-of-funds measure: a) always;
b) unless the BdP authorised beforehand; c) unless it alone or with others removes the shortfall, is near market conditions
(price at most 10 % above market) and the BdP authorised beforehand; d) unless it is ordinary credit recovery, or costs
less than 0,01 % of the last approved assets and the cumulative total stays within 0,025 % of the present assets, or the BdP
exceptionally authorised it; e) always. -/
def isOutflowMeasure : OutflowAct → Bool
  | .dividendOrInterest => true
  | .ownSharesPurchase auth => !auth
  | .repurchase price market elim near auth =>
      !(elim && near && decide (price * 100 ≤ market * 110) && auth)
  | .acquisitionOfHoldings price cum assetsApproved assetsNow recovery auth =>
      !(recovery || (decide (price * 100000 < assetsApproved * singleAcquisitionRate) &&
          decide (cum * 100000 ≤ assetsNow * cumulativeAcquisitionRate)) || auth)
  | .aggressivePractice => true

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 5 (vigor 2015-03-31). From the moment the shortfall is identified the
institution must take all measures to prevent the outflow-of-funds measures of n.º 6, unless the outflow is needed to meet
earlier legal or contractual obligations. -/
def mustPreventOutflow (act : OutflowAct) (priorObligation : Bool) : Bool := isOutflowMeasure act && !priorObligation

/-- A repurchase that escapes the outflow prohibition is never priced more than 10 % above the market. -/
theorem repurchase_exception_price_cap (p m : Cents) (e n a : Bool)
    (h : isOutflowMeasure (.repurchase p m e n a) = false) : p * 100 ≤ m * 110 := by
  simp [isOutflowMeasure] at h
  exact h.1.2

/-- The single-acquisition test alone is not enough: with assets of 10⁹ cents, an acquisition of 99 999 cents (just under
0,01 %) is allowed while the cumulative total is 250 000 (0,025 %) and a measure once it reaches 250 001. -/
theorem acquisition_cumulative_cap_binds :
    isOutflowMeasure (.acquisitionOfHoldings 99999 250000 1000000000 1000000000 false false) = false ∧
    isOutflowMeasure (.acquisitionOfHoldings 99999 250001 1000000000 1000000000 false false) = true := by decide

/-- Without credit recovery or an exceptional authorisation, escaping the prohibition needs both caps: the price under 0,01 %
of the approved assets and the running total within 0,025 % of the present assets. -/
theorem acquisition_exception_needs_both_caps (p c a1 a2 : Cents)
    (h : isOutflowMeasure (.acquisitionOfHoldings p c a1 a2 false false) = false) :
    p * 100000 < a1 * 10 ∧ c * 100000 ≤ a2 * 25 := by
  simpa [isOutflowMeasure, singleAcquisitionRate, cumulativeAcquisitionRate] using h

/-- The day on which the BdP's approval period ends: ten working days from the presentation; each
request for further information from the institution (a pair `(requested, supplied)`) interrupts
it, so ten working days run again from the last supply. -/
def approvalDeadline (presented : Nat) (requests : List (Nat × Nat)) : Nat :=
  addC calendario.biz (requests.foldl (fun _ r => r.2) presented) 10

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 7 and n.º 8 (vigor 2015-03-31). BdP must decide on the plan within 10 days of
its presentation (interrupted by each request for additional information, so the 10 days restart with the supply of it);
the decision day is `approvalDeadline`. -/
def approvalInTime (presented : Nat) (requests : List (Nat × Nat)) (decided : Nat) : Bool :=
  decide (decided ≤ approvalDeadline presented requests)

/-- Other reading of n.º 8: "interrompe-se" as suspension; the days between each request and its
supply do not count. -/
def approvalDeadlineSusp (presented : Nat) (requests : List (Nat × Nat)) : Nat :=
  suspendedBizDeadline calendario presented 10 requests

/-- With a single request the readings differ by the working days already used: restart gives ten
working days from the supply, suspension only those left. They coincide when no working day passed
before the request, and restart is later otherwise. -/
theorem interrupt_vs_suspend_working_days (p q s : Nat) :
    approvalDeadlineSusp p [(q, s)] ≤ approvalDeadline p [(q, s)] ∧
    (approvalDeadlineSusp p [(q, s)] = approvalDeadline p [(q, s)] ↔
      bizCount calendario p q = 0) := by
  have hs : approvalDeadlineSusp p [(q, s)] =
      addC calendario.biz s (10 - bizCount calendario p q) := rfl
  have hd : approvalDeadline p [(q, s)] = addC calendario.biz s 10 := rfl
  rw [hs, hd]
  refine ⟨addC_mono_k _ _ (by omega), fun h => ?_, fun h => by rw [h]⟩
  by_cases hc : bizCount calendario p q = 0
  · exact hc
  · exact absurd h (Nat.ne_of_lt (addC_strict _ _ (by omega)))

/-- Source: Lei 63-A/2008 [corpo] art. 8-B n.º 9 (vigor 2015-03-31). An institution that filed the plan of art. 141 n.º 1 d)
RGICSF need not file this plan but must add the missing n.º 2 elements within 10 days of the notification; the day by which
the duty is met is the tenth working day after it. -/
def complementDueDay (hasRgicsfPlan : Bool) (notified : Nat) : Option Nat :=
  if hasRgicsfPlan then some (addC calendario.biz notified 10) else none

/-- From Friday, 2 October 2026: the 19th, not the 12th. -/
example : let d := (⟨2026, 10, 2⟩ : Date).toDays
    let fim := (⟨2026, 10, 19⟩ : Date).toDays
    approvalDeadline d [] = fim ∧ approvalDeadlineSusp d [] = fim ∧
    complementDueDay true d = some fim := by
  decide +kernel

/-! ## Art. 8-C — Revisão da qualidade dos ativos -/

/-- Source: Lei 63-A/2008 [corpo] art. 8-C n.º 1 (vigor 1900-01-01). The asset analysis and the forward-looking own-funds
assessment are presented with the capital plan and by business segment: every segment of the institution must be covered. -/
def analysisCoversSegments (segments covered : List Nat) : Bool := segments.all (fun s => covered.contains s)

/-- Source: Lei 63-A/2008 [corpo] art. 8-C n.º 2 (vigor 1900-01-01). The deep asset analysis is done by an independent entity
accepted by the BdP and which, in the last three years, was not the auditor (legal certification or audit report) of the
institution or of a company in a control or group relationship with it. -/
def analystOk (acceptedByBdP wasAuditorOfInstitutionOrGroupInLast3Years : Bool) : Bool :=
  acceptedByBdP && !wasAuditorOfInstitutionOrGroupInLast3Years

/-- Source: Lei 63-A/2008 [corpo] art. 8-C n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The BdP may fully or partly exempt the institution from a
new analysis if one was concluded in the three months before the plan is presented by an entity
meeting n.º 2 (the BdP's decision to exempt is a further, free, choice). -/
def mayExemptNewAnalysis (concluded presented : Date) (previousAnalystOk : Bool) : Bool :=
  decide ((mesesAntes presented 3).toDays ≤ concluded.toDays) &&
    decide (concluded.toDays ≤ presented.toDays) && previousAnalystOk

/-- Plan presented on 31 May: an analysis concluded on 28 February counts, one of the 27th does
not. -/
example :
    mayExemptNewAnalysis ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ true = true ∧
    mayExemptNewAnalysis ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ true = false := by decide

/-! ## Art. 8-H — Avaliação -/

/-- The two purposes of the valuation of n.º 2. -/
structure ValuationPurposes where
  /-- a) all losses recognised in the accounts. -/
  recogniseLosses : Bool
  /-- b) support the proposal on the size of the capital reduction, dilution, write-down or conversion. -/
  supportMeasure : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 8-H n.º 2 and n.º 3 (vigor 2015-03-31). The valuation has both purposes, but only
purpose b) when a stress test, asset quality review or equivalent that found the shortfall was done in the 90 days before the
burden-sharing measures are applied (`testDay ≤ applyDay` and at most 90 days earlier). -/
def valuationPurposes (testDay applyDay : Nat) (testFoundShortfall : Bool) : ValuationPurposes :=
  if testFoundShortfall && decide (testDay ≤ applyDay) && decide (applyDay - testDay ≤ 90) then ⟨false, true⟩
  else ⟨true, true⟩

/-- Source: Lei 63-A/2008 [corpo] art. 8-H n.º 4 (vigor 2015-03-31). The valuation must not assume extraordinary public
financial support, emergency liquidity from the BdP, or liquidity on non-conventional terms of guarantees, tenor or rate. -/
def valuationAssumptionsOk (assumesPublicSupport assumesEmergencyLiquidity assumesNonConventionalLiquidity : Bool) : Bool :=
  !assumesPublicSupport && !assumesEmergencyLiquidity && !assumesNonConventionalLiquidity

/-- How the valuation is made. -/
inductive ValuationKind | independent | provisional
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 8-H n.º 1 and n.º 7 (vigor 2015-03-31). The valuation is by an independent entity
designated by the BdP at the institution's expense; if urgency makes it impossible to do it, or to include the n.º 6
elements, the BdP makes a provisional valuation. -/
def valuationKind (urgent independentPossible elementsPossible : Bool) : ValuationKind :=
  if urgent && (!independentPossible || !elementsPossible) then .provisional else .independent

/-- Source: Lei 63-A/2008 [corpo] art. 8-H n.º 7 (vigor 2015-03-31). A provisional valuation must include a justified line for
possible additional losses (the sensitivity analysis is only "sempre que possível"). -/
def provisionalValuationOk (hasJustifiedAdditionalLossLine : Bool) : Bool := hasJustifiedAdditionalLossLine

/-- Without urgency the independent valuation is always the kind, even when it is not possible (the text gives no fallback). -/
theorem no_provisional_without_urgency (a b : Bool) : valuationKind false a b = .independent := by
  simp [valuationKind]

/-! ## Art. 8-K — Plano de reestruturação -/

/-- Source: Lei 63-A/2008 [corpo] art. 8-K n.º 1 (vigor 2015-03-31). A restructuring plan must be submitted to the Minister of
Finance and the BdP when, after the capital measures and the analyses, a residual shortfall remains that the institution
wants to cover with public investment. -/
def restructuringPlanRequired (residualShortfall wantsPublicInvestment : Bool) : Bool :=
  residualShortfall && wantsPublicInvestment

/-- Source: Lei 63-A/2008 [corpo] art. 8-K n.º 2 (vigor 2015-03-31). The Minister may forward the plan to the European
authorities only after the BdP's reasoned opinion. -/
def mayForwardPlan (bdpOpinionGiven : Bool) : Bool := bdpOpinionGiven

/-- Source: Lei 63-A/2008 [corpo] art. 8-K n.º 3, n.º 4 and n.º 5 (vigor 2015-03-31). The BdP sends its opinion within 10
business days of receiving the plan, suspended while it asks for information or changes; the minister may extend the
period by an equal period (20 business days) when complexity justifies it. Last day for the opinion. -/
def opinionDeadline (C : Cal) (received : Nat) (extended : Bool) (susp : List (Nat × Nat)) : Nat :=
  suspendedBizDeadline C received (extendedLength 10 extended) susp

/-- Source: Lei 63-A/2008 [corpo] art. 8-K n.º 4 (vigor 2015-03-31). The BdP may demand changes or additional measures only
in agreement with the Minister, and only if necessary. -/
def bdpMayDemandChange (necessary agreedWithMinister : Bool) : Bool := necessary && agreedWithMinister

/-- Source: Lei 63-A/2008 [corpo] art. 8-K n.º 5 (vigor 2015-03-31). The period is extended (to twice its length) when the
minister so decides and the complexity of the operation justifies it. -/
def extensionGranted (ministerDecides complexityJustifies : Bool) : Bool := ministerDecides && complexityJustifies

/-! ## Art. 10 — Forma e âmbito das deliberações da sociedade -/

/-- Source: Lei 63-A/2008 [corpo] art. 10 n.º 1 (vigor 2015-03-31). The general meeting is called specifically for the purpose
at least 14 days ahead, by notice in a national daily or e-mail to all shareholders, allowing electronic voting. -/
def assemblyCallOk (noticeDay meetingDay : Nat) (specificPurpose publishedOrEmailedToAll electronicVoteAllowed : Bool) : Bool :=
  decide (noticeDay + 14 ≤ meetingDay) && specificPurpose && publishedOrEmailedToAll && electronicVoteAllowed

/-- How "maioria simples dos votos presentes" is read. -/
inductive MajorityReading
  /-- more votes for than against (abstentions do not count). -/
  | forExceedsAgainst
  /-- more than half of all votes present, abstentions counting as present. -/
  | forExceedsHalfPresent
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 10 n.º 2 (vigor 2015-03-31). The meeting resolves by simple majority of the votes
present, with no constitutive quorum (whatever the attendance, even `present = 0` votes against `0`). -/
def resolutionCarries (r : MajorityReading) (forVotes againstVotes present : Nat) : Bool :=
  match r with
  | .forExceedsAgainst => decide (againstVotes < forVotes)
  | .forExceedsHalfPresent => decide (present < 2 * forVotes)

/-- Source: Lei 63-A/2008 [corpo] art. 10 n.º 3 (vigor 2015-03-31). The same applies to the meeting that amends the statutes
to admit public investment, with no other prior formality or resolution, whatever the law or the statutes say, except
art. 34 RGICSF: the formalities still required are exactly those of art. 34 (when it applies). -/
def extraFormalitiesRequired (art34Rgicsf : Bool) : Bool := art34Rgicsf

/-- The two readings of "maioria simples dos votos presentes" differ when abstentions are present: 40 for, 30 against and
60 abstaining out of 130 present passes on the first reading and fails on the second. -/
theorem majority_readings_differ :
    resolutionCarries .forExceedsAgainst 40 30 130 = true ∧ resolutionCarries .forExceedsHalfPresent 40 30 130 = false := by decide

/-- With no abstentions (`present = for + against`) the readings agree. -/
theorem majority_readings_agree (f a : Nat) :
    resolutionCarries .forExceedsAgainst f a (f + a) = resolutionCarries .forExceedsHalfPresent f a (f + a) := by
  simp [resolutionCarries]
  omega

/-! ## Art. 11 — Impugnação das deliberações sociais -/

/-- Source: Lei 63-A/2008 [corpo] art. 11 n.º 1 (vigor 2015-03-31). For resolutions on the matters of the section it is presumed
that suspension causes more damage than execution. Whether the presumption holds, for a resolution `covered` by the section. -/
def suspensionDamagePresumedGreater (covered : Bool) : Bool := covered

/-- Source: Lei 63-A/2008 [corpo] art. 11 n.º 1 (vigor 2015-03-31). The balancing test of art. 381 n.º 3 CPC (refusal if the
damage of suspension exceeds that of the resolution) does not apply to those resolutions; it applies to the others. -/
def cpc381n3Applies (covered : Bool) : Bool := !covered

/-- Source: Lei 63-A/2008 [corpo] art. 11 n.º 2 (vigor 2015-03-31). Suspension of resolutions adopted to strengthen own funds
may be requested only by shareholders holding, alone or together, at least 5 % of the share capital. `holdings` are the
shares of the requesting shareholders. -/
def mayRequestSuspension (holdings : List Nat) (capital : Nat) : Bool :=
  decide (5 * capital ≤ 100 * holdings.sum)

/-- Joining more shareholders never loses the right. -/
theorem suspension_request_mono (h : List Nat) (x capital : Nat)
    (hh : mayRequestSuspension h capital = true) : mayRequestSuspension (x :: h) capital = true := by
  simp [mayRequestSuspension, List.sum_cons] at *
  omega

/-! ## Art. 12 and art. 15-E — plano de recapitalização -/

/-- The items the recapitalisation plan of art. 12 n.º 1 must contain (a to g). -/
structure RecapPlan where
  respectsStateAidRules : Bool
  coreTier1Objectives : Bool
  patrimonialAndPrudentialInfo : Bool
  strategicProgramme : Bool
  governanceAdjustments : Bool
  costReductionAndSmeFinancing : Bool
  stressTestMeasures : Bool
  divestmentTerms : Bool

/-- Source: Lei 63-A/2008 [corpo] art. 12 n.º 1 (vigor 2015-03-31). The plan respects the EU State-aid rules and contains all
of a) core tier 1 objectives, b) up-to-date information, c) strategic programme, d) governance and risk adjustments, e)
structural-cost reduction and more SME financing in tradable sectors, f) stress-test measures, g) divestment terms. -/
def recapPlanComplete (p : RecapPlan) : Bool :=
  p.respectsStateAidRules && p.coreTier1Objectives && p.patrimonialAndPrudentialInfo && p.strategicProgramme &&
    p.governanceAdjustments && p.costReductionAndSmeFinancing && p.stressTestMeasures && p.divestmentTerms

/-- Source: Lei 63-A/2008 [corpo] art. 12 n.º 2, n.º 4 and n.º 5 (vigor 2015-03-31). The BdP sends its reasoned proposal to the
Minister within 10 business days of receiving the plan; suspended while it requests information or changes; extendable by an
equal period when complexity justifies it. Last day for the proposal. -/
def recapProposalDeadline (C : Cal) (received : Nat) (extended : Bool) (susp : List (Nat × Nat)) : Nat :=
  suspendedBizDeadline C received (extendedLength 10 extended) susp

/-- Source: Lei 63-A/2008 [corpo] art. 12 n.º 3 (vigor 2015-03-31). The proposal must address at least the institution's
patrimonial situation, the public investment needed and the divestment terms (`covered` for each). -/
def recapProposalContentOk (patrimonial amount divestment : Bool) : Bool := patrimonial && amount && divestment

/-- Source: Lei 63-A/2008 [corpo] art. 15-E n.º 1 (vigor 2015-03-31). As art. 12 n.º 1, but a) is only "objetivos de reforço de
fundos próprios" (not core tier 1 specifically) and e) asks for more SME financing only "sendo caso disso" (`smeRelevant`);
`p.costReductionAndSmeFinancing` is the cost reduction and, when relevant, the SME financing. -/
def recapPlanCompleteArt15E (p : RecapPlan) (smeRelevant smeFinancingIncluded : Bool) : Bool :=
  p.respectsStateAidRules && p.coreTier1Objectives && p.patrimonialAndPrudentialInfo && p.strategicProgramme &&
    p.governanceAdjustments && p.costReductionAndSmeFinancing && (!smeRelevant || smeFinancingIncluded) &&
    p.stressTestMeasures && p.divestmentTerms

/-- Source: Lei 63-A/2008 [corpo] art. 15-E n.º 2, n.º 4 and n.º 5 (vigor 2015-03-31). BdP's proposal within 10 business days of
receiving the plan, suspended while it asks for information or changes, extendable by an equal period. Last day. -/
def recapProposalDeadline15E (C : Cal) (received : Nat) (extended : Bool) (susp : List (Nat × Nat)) : Nat :=
  suspendedBizDeadline C received (extendedLength 10 extended) susp

/-- Source: Lei 63-A/2008 [corpo] art. 15-E n.º 3 (vigor 2015-03-31). The proposal addresses also the viability of the
institution, its capacity to repay and remunerate the investment, and the structural targets (besides the three of art. 12
n.º 3). -/
def recapProposalContentOk15E (patrimonial viability amount repayment structuralTargets divestment : Bool) : Bool :=
  patrimonial && viability && amount && repayment && structuralTargets && divestment

/-- A concrete case, with Mon–Fri business days only (day 0 of `toDays` is not important, `bizW`-style weekdays): the
suspension moves the last day, see `suspension_moves_deadline`. -/
def weekdays : Cal := ⟨fun _ => false, fun _ => false, fun _ => false⟩

/-- Without suspensions the deadline is that of a plain business-day count. -/
theorem no_suspension_plain (C : Cal) (s n : Nat) : suspendedBizDeadline C s n [] = addC C.biz s n := rfl

/-- An information request that stops the clock for several business days postpones the last day: with plain weekdays,
a plan received on day 7 (a Monday in this calendar's day numbering) and a request on day 10 answered on day 24 give a later
last day than the same plan with no request. -/
theorem suspension_moves_deadline :
    suspendedBizDeadline weekdays 7 10 [] < suspendedBizDeadline weekdays 7 10 [(10, 24)] := by decide

/-! ## Art. 13 — Decisão -/

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The Minister decides on the capitalisation, by despacho and
on the BdP's proposal, after the EU authorities notify approval of the restructuring plan; the despacho fixes its terms and
the structural targets. -/
def mayDecideCapitalisation (euApprovalNotified bdpProposal : Bool) : Bool := euApprovalNotified && bdpProposal

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 2 and n.º 3 (vigor 1900-01-01). The decision weighs the contribution to
financing the economy and the need for own funds (not decidable) and must also fix the divestment terms: it is complete
only if it states terms and conditions, structural targets and divestment terms. -/
def despachoComplete (terms structuralTargets divestmentTerms : Bool) : Bool := terms && structuralTargets && divestmentTerms

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 4 and n.º 6 (vigor 1900-01-01). The decision is taken within 10 business days of
the notification of the EU approval (n.º 1), extendable by an equal period when complexity justifies it; the period is
suspended during the prior consultation of the institution (n.º 6). Last day. -/
def decisionDeadline (C : Cal) (notified : Nat) (extended : Bool) (consultation : List (Nat × Nat)) : Nat :=
  suspendedBizDeadline C notified (extendedLength 10 extended) consultation

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 5 (vigor 1900-01-01). The despacho may be modified in case of serious or
systematic breach of the institution's obligations or abnormal change of the circumstances it was based on (art. 16-A is
unaffected). -/
def despachoMayBeModified (seriousOrSystematicBreach abnormalChange : Bool) : Bool := seriousOrSystematicBreach || abnormalChange

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 6 (vigor 1900-01-01). The decision must be preceded by consultation of the
institution, without notification formalities. -/
def decisionValid (consultedInstitution : Bool) : Bool := consultedInstitution

/-- Source: Lei 63-A/2008 [corpo] art. 13 n.º 7 (vigor 1900-01-01). For institutions that carry on financial intermediation
the Minister must keep the CMVM informed of the measures taken. -/
def mustInformCmvm (doesFinancialIntermediation : Bool) : Bool := doesFinancialIntermediation

/-! ## Art. 15-C — Investimento público em instituições de menor dimensão -/

/-- Source: Lei 63-A/2008 [corpo] art. 15-C n.º 1 (vigor 2015-03-31). Institutions with total balance sheet of at most
€ 100 000 000 (10 000 000 000 cents) need no restructuring plan to get public investment. -/
def smallInstitution (totalBalance : Cents) : Bool := decide (totalBalance ≤ 10000000000)

/-- Source: Lei 63-A/2008 [corpo] art. 15-C n.º 1 (vigor 2015-03-31). With art. 8-K n.º 1: a restructuring plan is required
only when there is a residual shortfall to be covered with public investment and the institution is not small. -/
def restructuringPlanRequiredFor (totalBalance : Cents) (residualShortfall wantsPublicInvestment : Bool) : Bool :=
  restructuringPlanRequired residualShortfall wantsPublicInvestment && !smallInstitution totalBalance

/-- Source: Lei 63-A/2008 [corpo] art. 15-C n.º 2 (vigor 2015-03-31). In such a capitalisation burden-sharing measures may
precede it (permission, available only for small institutions). -/
def burdenSharingMayPrecede (totalBalance : Cents) : Bool := smallInstitution totalBalance

/-- Cliff at € 100 000 000: exactly that balance is exempt, one cent more is not. -/
theorem small_institution_cliff :
    restructuringPlanRequiredFor 10000000000 true true = false ∧
    restructuringPlanRequiredFor 10000000001 true true = true := by decide

/-! ## Art. 16-A — Reforço dos poderes do Estado -/

/-- The State's powers of art. 16-A n.º 1. -/
inductive StatePower
  | fullVoting | appointBoard | freeDisposal | endShareholdersOption | dividendsToDivestment
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 16-A n.º 1 (vigor 2015-03-31). On a materially relevant breach of the terms qualified as
structural targets, the State may a) vote with all its shares, b) appoint or reinforce its board members (executive too), c)
sell freely its holding despite the shareholders' preference, d) end the shareholders' call option of art. 24 n.º 2, and e)
have dividends of other shareholders allocated to divestment. -/
def statePowers (materialBreachOfStructuralTargets : Bool) : List StatePower :=
  if materialBreachOfStructuralTargets then
    [.fullVoting, .appointBoard, .freeDisposal, .endShareholdersOption, .dividendsToDivestment]
  else []

/-- Source: Lei 63-A/2008 [corpo] art. 16-A n.º 1 e) (vigor 2015-03-31). The distributable dividends of shareholders who
acquired outside this regime or through burden sharing are allocated to divestment, without prejudice to the minimum own
funds: the amount allocated is the part of the distributable amount that keeps own funds at or above the minimum
(reading: own funds are measured after the distribution). -/
def dividendsToDivestmentAmount (distributable ownFunds minimumOwnFunds : Cents) : Cents :=
  min distributable (max 0 (ownFunds - minimumOwnFunds))

theorem dividend_allocation_bounds (d o m : Int) (hd : 0 ≤ d) :
    0 ≤ dividendsToDivestmentAmount d o m ∧ dividendsToDivestmentAmount d o m ≤ d ∧
    dividendsToDivestmentAmount d o m ≤ max 0 (o - m) := by
  simp only [dividendsToDivestmentAmount, Cents]; omega

/-- Source: Lei 63-A/2008 [corpo] art. 16-A n.º 3 (vigor 2015-03-31). The chair of the general meeting calls an extraordinary
meeting within five days of the nomination; last day, given the nomination day. -/
def extraordinaryMeetingDeadline (nominationDay : Nat) : Nat :=
  roll (ccOpen calendario) (nominationDay + 5)

/-- Five days from 10 November 2026 end on Sunday the 15th. -/
example : extraordinaryMeetingDeadline (⟨2026, 11, 10⟩ : Date).toDays =
    (⟨2026, 11, 16⟩ : Date).toDays := by
  decide +kernel

/-- Source: Lei 63-A/2008 [corpo] art. 16-A n.º 4 (vigor 2015-03-31). For Caixa Central do Crédito Agrícola Mútuo and caixas
agrícolas outside SICAM only the powers of b) and e) apply (with n.º 2 and 3). -/
def statePowersCcam (materialBreachOfStructuralTargets : Bool) : List StatePower :=
  (statePowers materialBreachOfStructuralTargets).filter (fun p => p = .appointBoard || p = .dividendsToDivestment)

/-- Source: Lei 63-A/2008 [corpo] art. 16-A n.º 2 (vigor 2015-03-31). Appointed members start at once; the right of appointment
respects the statutory limits on the composition of the bodies, replacing serving members if needed: the number of
serving members that must go is the excess over the statutory maximum. -/
def membersToReplace (serving appointed statutoryMax : Nat) : Nat := serving + appointed - statutoryMax

/-- Powers on breach: exactly five when there is a breach and none otherwise, and CCAM keeps two of them. -/
theorem powers_counts : (statePowers true).length = 5 ∧ (statePowers false).length = 0 ∧
    (statePowersCcam true).length = 2 := by decide

/-! ## Art. 16-C — Medidas de repartição de encargos -/

/-- Source: Lei 63-A/2008 [corpo] art. 16-C n.º 1 (vigor 2022-12-10). Burden sharing before a mandatory capitalisation must be
at least 8 % of total liabilities including own funds. -/
def bailInAmountOk (bailedIn totalLiabilitiesInclOwnFunds : Cents) : Bool :=
  decide (8 * totalLiabilitiesInclOwnFunds ≤ 100 * bailedIn)

/-- Source: Lei 63-A/2008 [corpo] art. 16-C n.º 1 (vigor 2022-12-10). The least amount (rounded up to the cent) that satisfies 8 %. -/
def minimumBailIn (totalLiabilitiesInclOwnFunds : Cents) : Cents := (8 * totalLiabilitiesInclOwnFunds + 99) / 100

theorem minimumBailIn_exact (total x : Cents) (h : 0 ≤ total) :
    bailInAmountOk x total = true ↔ minimumBailIn total ≤ x := by
  simp only [bailInAmountOk, minimumBailIn, Cents, decide_eq_true_eq]
  omega

/-- Source: Lei 63-A/2008 [corpo] art. 16-C n.º 2 and n.º 3 (vigor 2022-12-10). No holder may bear a greater loss than in
liquidation after revocation of the authorisation, except for State-held instruments from an earlier public-investment
capitalisation that are eligible for own funds. -/
def lossAssumedOk (lossAssumed lossInLiquidation : Cents) (stateInstrumentFromEarlierCapitalisation : Bool) : Bool :=
  stateInstrumentFromEarlierCapitalisation || decide (lossAssumed ≤ lossInLiquidation)

/-- Source: Lei 63-A/2008 [corpo] art. 16-C n.º 6 (vigor 2022-12-10). The institution must do all acts needed to apply and
carry out the burden-sharing measures: addressed to the institution. -/
def isDutyOfInstitution (_ : Unit) : Bool := true

/-- Who the provisions are addressed to. -/
inductive Party | minister | institution | boardAndOfficers | bdp
  deriving DecidableEq, Repr

/-- Addressee of art. 16-C n.º 5 (powers: the Minister) and n.º 6 (duty: the institution). -/
def art16C_addressee : Nat → Option Party
  | 5 => some .minister
  | 6 => some .institution
  | _ => none

/-! ## Art. 16-D — Decisão (capitalização obrigatória) -/

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 1 and n.º 2 (vigor 2015-03-31). The Minister decides by despacho, which must
fix the divestment period; no general meeting resolution or other procedure is needed. -/
def mandatoryDespachoOk (fixesDivestmentPeriod : Bool) : Bool := fixesDivestmentPeriod

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 3 (vigor 2015-03-31). On the mandatory capitalisation the members of the
management and supervisory bodies and the auditor cease functions, unless keeping them (all or some) is judged necessary to
achieve art. 145.º-C RGICSF. -/
def officerCeases (maintenanceNecessary : Bool) : Bool := !maintenanceNecessary

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 4 (vigor 2015-03-31). The new members, auditor, are named by the Minister for a
term of at most one year (`months ≤ 12`), extendable only in exceptional situations and by equal periods (an extension is no
longer than the term it extends). -/
def appointmentTermOk (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 4 (vigor 2015-03-31). An extension of the term is valid only for exceptional
situations and for no more than the period it extends. -/
def extensionOk (initialMonths extensionMonths : Nat) (exceptional : Bool) : Bool :=
  exceptional && decide (extensionMonths ≤ initialMonths)

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 5 (vigor 2015-03-31). Top management posts may be eliminated, changed or their
holders replaced, on the BdP's proposal (art. 16-B n.º 3), unless keeping them is judged necessary. -/
def topManagementMayBeReplaced (bdpProposed maintenanceNecessary : Bool) : Bool := bdpProposed && !maintenanceNecessary

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 7 (vigor 2015-03-31). Designated administrators, supervisors and top managers
answer to the shareholders and creditors only for damage from unlawful acts or omissions done with intent or gross fault. -/
def liableToShareholdersAndCreditors (unlawful intent grossFault : Bool) : Bool := unlawful && (intent || grossFault)

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 8 (vigor 2015-03-31). Cessation under n.º 3 gives no right to indemnity under
the contract or the general law. -/
def indemnityDueOnCessation (_contractProvides : Bool) : Bool := false

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 9 (vigor 2015-03-31). The decision acts at once and gives the State the powers
of art. 16-A n.º 1 a), c), d) and e) (not b)). -/
def mandatoryDecisionPowers : List StatePower :=
  [.fullVoting, .freeDisposal, .endShareholdersOption, .dividendsToDivestment]

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 11 (vigor 2015-03-31). The shareholders' call option of art. 24 n.º 2 and the
prospectus exemption of n.º 3 do not apply to the mandatory capitalisation. -/
def art24OptionAppliesToMandatory : Bool := false

/-- Source: Lei 63-A/2008 [corpo] art. 16-D n.º 12 (vigor 2015-03-31). In injunctions to suspend the decision, it is presumed
(rebuttable) that suspension seriously harms the public interest. -/
def suspensionPresumedGraveHarm : Bool := true

/-- The mandatory decision does not give the State the appointment power of 16-A n.º 1 b). -/
theorem mandatory_powers_without_board : StatePower.appointBoard ∉ mandatoryDecisionPowers := by decide

/-- What a paragraph of art. 16-D says (only the ones relevant to the cross-references). -/
inductive Nature | noAssemblyResolution | cessation | informationDuty | liability | other
  deriving DecidableEq, Repr

/-- The nature of the paragraphs of art. 16-D. -/
def art16D_nature : Nat → Nature
  | 2 => .noAssemblyResolution
  | 3 => .cessation
  | 5 => .cessation
  | 6 => .informationDuty
  | 7 => .liability
  | _ => .other

/-! ## Art. 18 — Acompanhamento e fiscalização -/

/-- Source: Lei 63-A/2008 [corpo] art. 18 n.º 2 (vigor 2015-03-31). Execution of the measures is evaluated at most a quarter
apart: the next evaluation falls no later than three months after the previous one. -/
def evaluationOnTime (previous next : Date) : Bool := decide (next.toDays ≤ (addMonths previous 3).toDays)

/-- Source: Lei 63-A/2008 [corpo] art. 18 n.º 3 (vigor 2015-03-31). The Minister informs the Assembleia da República twice a
year, by 30 June and 31 December, of the capitalisations and their execution. -/
def reportDueDates (year : Nat) : List Date := [passaFim ⟨year, 6, 30⟩, passaFim ⟨year, 12, 31⟩]

/-- 30 June 2024 is a Sunday. -/
example : reportDueDates 2024 = [⟨2024, 7, 1⟩, ⟨2024, 12, 31⟩] := by decide +kernel

/-- Source: Lei 63-A/2008 [corpo] art. 18 n.º 3 (vigor 2015-03-31). A report is in time when made on or before the next due
date of that year (reading: each half-year ends on its date). -/
def reportInTime (year : Nat) (half : Nat) (reportDay : Date) : Bool :=
  match (reportDueDates year)[half]? with
  | some d => decide (reportDay.toDays ≤ d.toDays)
  | none => false

/-! ## Art. 24 — Prazo de desinvestimento público -/

/-- Source: Lei 63-A/2008 [corpo] art. 24 n.º 1 (vigor 2015-03-31). Public divestment must happen within five years (from `start`,
which the text does not fix); at that date the special shares and the instruments of the capitalisation convert into ordinary
shares. The last day. -/
def divestmentDeadline (start : Date) : Date := passaFim (addMonths start 60)

/-- Five years from 15 November 2021 end on Sunday, 15 November 2026. -/
example : divestmentDeadline ⟨2021, 11, 15⟩ = ⟨2026, 11, 16⟩ := by decide +kernel

/-- Source: Lei 63-A/2008 [corpo] art. 24 n.º 1 (vigor 2015-03-31). Class of the State's shares on a day: ordinary from the
deadline on (conversion "nessa data"), whatever they were before. -/
def stateShareClassOn (start day : Date) (before : ShareClass) : ShareClass :=
  if (divestmentDeadline start).toDays ≤ day.toDays then .ordinary else before

/-- Source: Lei 63-A/2008 [corpo] art. 24 n.º 2 (vigor 2015-03-31). The shareholders at the date of the investment have a call
option on the State's shares while the divestment period runs and as long as the State has not sold them, when the State is in
the capital; it ceases when art. 16-A n.º 1 d) is used, and does not exist in the mandatory capitalisation (art. 16-D n.º 11). -/
def optionAvailable (stateInCapital stillWithinPeriod stateAlreadySold optionEnded16A mandatory : Bool) : Bool :=
  stateInCapital && stillWithinPeriod && !stateAlreadySold && !optionEnded16A && !mandatory

/-- Source: Lei 63-A/2008 [corpo] art. 24 n.º 2 (vigor 2015-03-31). A shareholder may buy the State's shares in proportion to its
share of the capital on the date of the investment: `stateShares * held / capital` (rounded down to whole shares). -/
def optionEntitlement (stateShares held capitalAtInvestment : Nat) : Nat := stateShares * held / capitalAtInvestment

/-- Source: Lei 63-A/2008 [corpo] art. 24 n.º 3 (vigor 2015-03-31). A sale by exercise of the call option needs no prospectus. -/
def prospectusExempt (viaCallOption : Bool) : Bool := viaCallOption

/-- Two shareholders never between them have the right to more shares than the State holds, provided their holdings do not
exceed the capital. -/
theorem entitlements_within_state_shares (S a b T : Nat) (hT : 0 < T) (h : a + b ≤ T) :
    optionEntitlement S a T + optionEntitlement S b T ≤ S := by
  unfold optionEntitlement
  have h1 : S * a / T * T ≤ S * a := Nat.div_mul_le_self _ _
  have h2 : S * b / T * T ≤ S * b := Nat.div_mul_le_self _ _
  have h3 : S * (a + b) ≤ S * T := Nat.mul_le_mul_left S h
  have h4 : (S * a / T + S * b / T) * T ≤ S * T := by
    rw [Nat.add_mul, Nat.mul_add] at *; omega
  exact Nat.le_of_mul_le_mul_right h4 hT

/-! ## Art. 25-B — Regime sancionatório -/

/-- The infractions of art. 25-B n.º 1 a) to f). -/
inductive Infraction
  | lateOrDefectivePlan | planNotComplied | outflowDutyBreached | assetAnalysisNotPresented
  | burdenSharingActsOmitted | informationDutyBreached
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 25-B n.º 1 (vigor 2015-03-31). Coima frame in cents: € 10 000 to € 5 000 000 for a legal
person, € 4 000 to € 2 000 000 for a natural person; the same for all six infractions. -/
def coimaFrame (_ : Infraction) (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (1000000, 500000000) else (400000, 200000000)

/-- Source: Lei 63-A/2008 [corpo] art. 25-B n.º 1 (vigor 2015-03-31). Whether a coima is within the frame. -/
def coimaInFrame (i : Infraction) (legalPerson : Bool) (amount : Cents) : Bool :=
  decide ((coimaFrame i legalPerson).1 ≤ amount) && decide (amount ≤ (coimaFrame i legalPerson).2)

/-- Source: Lei 63-A/2008 [corpo] art. 25-B n.º 2 (vigor 2015-03-31). The Banco de Portugal is competent for the
proceedings and sanctions. -/
inductive Authority | bancoDePortugal
  deriving DecidableEq, Repr

/-- Source: Lei 63-A/2008 [corpo] art. 25-B n.º 2 (vigor 2015-03-31). Competent authority for the contraordenação process. -/
def competentAuthority (_ : Infraction) : Authority := .bancoDePortugal

/-- The natural person's frame is neither inside nor above the legal person's: both its bounds are lower. -/
theorem frames_ordered (i : Infraction) :
    (coimaFrame i false).1 < (coimaFrame i true).1 ∧ (coimaFrame i false).2 < (coimaFrame i true).2 ∧
    (coimaFrame i true).1 ≤ (coimaFrame i true).2 ∧ (coimaFrame i false).1 ≤ (coimaFrame i false).2 := by
  simp [coimaFrame]

/-- Which provision of the text an infraction cites for the duty it punishes (art, n.º) and the evident one. -/
def art25B_e_literalCitation : Nat × Nat := (16, 5)
/-- Evident target of art. 25-B n.º 1 e), second limb. -/
def art25B_e_evidentTarget : Nat × Nat := (16, 6)

/-- Art. 25-B n.º 1 e) punishes the breach of a duty "nos termos do n.º 5 do artigo 16.º-C"; that paragraph is the Minister's
power, not a duty of the institution, while n.º 6 is the institution's duty. -/
theorem art25B_e_cites_power_not_duty :
    art16C_addressee art25B_e_literalCitation.2 = some .minister ∧
    art16C_addressee art25B_e_evidentTarget.2 = some .institution := by decide

/-- Art. 25-B n.º 1 f) punishes the breach of the duty of providing information "nos termos do n.º 7 do artigo 16.º-D":
n.º 7 is the limitation of liability, the duty is in n.º 6. -/
theorem art25B_f_cites_liability_not_cooperation :
    art16D_nature 7 = .liability ∧ art16D_nature 6 = .informationDuty := by decide

/-- Art. 16-D n.º 6 refers to those who ceased functions "nos termos do disposto nos n.os 2 e 5": n.º 2 says that no
resolution of the general meeting is needed; the cessation of administrators is in n.º 3. -/
theorem art16D_n6_cites_no_assembly_rule :
    art16D_nature 2 ≠ .cessation ∧ art16D_nature 3 = .cessation ∧ art16D_nature 5 = .cessation := by decide

end Law.Acts.Lei_63_A_2008.P001
