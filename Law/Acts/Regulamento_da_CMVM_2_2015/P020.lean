import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento da CMVM 2/2015 (organismos de investimento coletivo), batch 020

Marketing of foreign AIFs, other marketers, record keeping, KIDs, ongoing charges, performance and risk
disclosure, reporting to the CMVM, pension-fund KIDs, suspension of subscriptions/redemptions, transformation
and cisão.

## Articles formalized
art. 54 (authorization to market non-Portuguese AIFs to retail investors), 56 (authorization of other
marketers), 60 (retention of records), 64 (fund-of-funds KID content), 66 (AIF KID: annex, past performance,
prospectus summary), 68 (KID updates), 69 (ongoing charges figure), 71 (performance measures), 72 (mandatory
mentions), 73 (risk frequency and parameters), 74 (synthetic risk and reward indicator), 75 (voting rights
disclosure), 78 (portfolio reporting), 79 (activity reporting), 80 (depositary annual report), 81 (other
reporting), 84 (pension fund KID), 86 (pension fund KID changes), 90 (pension fund advertising), 95 (suspension
of subscriptions and redemptions), 97 (authorization of transformation/cisão), 99 (auditor report), 100
(redemption right), 101 (information to participants).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). "Dias úteis" use `Law.Prazos.addC C.biz` on a calendar `C : Cal`
  (weekends + holidays; `pt` is the national calendar). "N.º dia útil do mês subsequente" is the N-th business
  day after the last day of the month. Months use `Law.Prazos.addMonths`.
* Plain "dias" (art. 54 n.º 7, 56 n.º 4, 86 n.º 6, 90 n.º 2, 95 n.º 6, 97 n.º 2, 99 n.º 2 b)) are counted
  continuously; whether the CPA business-day count (DL 4/2015 art. 87) applies instead is not settled by the
  text; `decisionEnd` takes a `DayCount` switch and `cpa_never_earlier` shows the CPA reading is never earlier.
* Deemed approval (art. 54 n.º 8, 56 n.º 5, 97 n.º 5): no notification by the end of the period means the
  request is granted; a later explicit decision is not modelled.
* Art. 54 n.º 7 / 56 n.º 4: when additional information was requested the full period runs again from its
  receipt; art. 97 n.º 4 instead suspends the 20-day period (the suspended days are added).
* The "> 30 %" fund-of-funds test (art. 64, 69 n.º 3, 84 n.º 3) is strict and computed exactly on cents.
  Art. 75 n.º 2 "sejam detidos 2 %" is read as at least 2 %. Art. 95 n.º 1 "excederem ... 10 %" is strict.
* Art. 69 n.º 3 does not say how the underlying funds' ongoing charges are "included"; the caller supplies the
  amount (in cents) attributed to them. Ratios are in milli-percent (`Rate`), truncated.
* Art. 71: a primary (n.º 1) period is 12 months or a multiple of 12 (n.º 3), or any period over 12 months
  counted from the start of activity (n.º 4). Complementary measures (n.º 2) need ≥ 3 months or year-to-date.
* Art. 74 n.º 4 a): "nos últimos quatro meses a volatilidade em cada período de observação não seja compatível"
  is read as: every observation in the last four months lies outside the band.
* Art. 100 n.º 2: the right "extingue-se cinco dias úteis antes" the effective date: it may be exercised on days
  strictly before the 5th business day counted back from the effective date (`subBiz`); that day is the "data
  limite" of art. 101 n.º 2. Art. 101: information is on time when given at least 30 days before it.
* Judgment facts ("adequados", "condições de segurança e proteção similares", "circunstâncias excecionais",
  "significativas") are `Bool` inputs.

## Theorems
* `art54_deemed_approval_overrides_conditions`: under n.º 8, an AIF whose third country is on the FATF list
  (n.º 5 c) is authorized by CMVM silence. This is the ordinary deemed-approval design, recorded as a note.
* `cpa_never_earlier`; `art97_suspension_vs_restart` (the two "additional information" regimes differ).
* `fof_threshold_shared` (art. 64, 69 n.º 3 and 84 n.º 3 use the same test); `art69_ter_ignores_excluded`;
  `art69_fof_increases_ter`.
* `art71_18_months_only_from_inception`; `art71_calendar_years_never_stale`.
* `art73_T_is_five_years` (the m/T pairs stated in the text are consistent).
* `art74_n9_dominates_n7`, `art74_realEstate_trigger_only_volatility`.
* `art95_manager_vs_cmvm_cutoff` (a pending request of the day before the decision is excluded under a manager
  suspension and caught under a CMVM suspension); `art95_needs_both_exhausted`.
* `art100_101_notice_at_least_35_days` (on-time information comes ≥ 35 calendar days before the effective date).

## Findings
None.

## Notes
* Art. 66 n.º 4 g) i): a fund with 12 months' duration must show 10 calendar years of performance though it may
  have no complete calendar year; harmless (the chart is simply short).
* Art. 66 n.º 4 e) speaks of "organismo de investimento coletivo" inside the AIF KID; drafting slip only.

## Left out
Document lists (art. 54 n.º 1, 56 n.º 2 a)–b), 66 n.º 4, 80 n.ºs 1–3, 84 n.º 2, 97 n.º 1) are a single
`complete` flag; the annex formats (8.2–8.4, 10, 12, 13, 15–18, 20–23) are not in the text; art. 73 n.º 2
volatility formula ("ver documento original") and art. 74 n.ºs 2–3 risk class table and figure are missing from
the DB text (only the selectors around them are encoded); art. 68 n.º 3, 81 n.º 1 d), n.º 2 b)–c), n.º 3 b)–c)
("prazo legalmente definido") point to other provisions.
-/

namespace Law.Acts.Regulamento_da_CMVM_2_2015.P020

open Law Law.Prazos

/-! ## Calendar helpers -/

/-- Last day of month `m` of year `y`. -/
def monthEnd (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Day number of the `n`-th business day of the month following month `m` of year `y`. -/
def nthBizNextMonth (C : Cal) (y m n : Nat) : Nat := addC C.biz (monthEnd y m).toDays n

/-- One step back to the previous day of kind `c` (fuel `f`). -/
def prevAux (c : Nat → Bool) (d : Nat) : Nat → Nat → Nat
  | 0, k => d - k
  | f + 1, k => if c (d - k) then d - k else prevAux c d f (k + 1)

/-- The `k`-th day of kind `c` counted back from `d` (`d` excluded). -/
def subBiz (c : Nat → Bool) (d : Nat) : Nat → Nat
  | 0 => d
  | k + 1 => prevAux c (subBiz c d k) W 1

theorem prevAux_le (c : Nat → Bool) (d : Nat) : ∀ f k, prevAux c d f k ≤ d - k := by
  intro f
  induction f with
  | zero => intro k; simp [prevAux]
  | succ f ih =>
    intro k
    simp only [prevAux]
    split
    · omega
    · have := ih (k + 1); omega

theorem subBiz_le (c : Nat → Bool) (d : Nat) : ∀ k, subBiz c d k ≤ d - k := by
  intro k
  induction k with
  | zero => simp [subBiz]
  | succ k ih =>
    simp only [subBiz]
    have := prevAux_le c (subBiz c d k) W 1
    omega

/-- How a period stated in plain "dias" is counted. -/
inductive DayCount | continuous | cpa
  deriving DecidableEq, Repr

/-- End of a period of `n` "dias" from day `s` under the chosen counting. -/
def periodEnd (C : Cal) (dc : DayCount) (s n : Nat) : Nat :=
  match dc with
  | .continuous => s + n
  | .cpa => cpaEnd C false s n

theorem cpa_never_earlier (C : Cal) (s n : Nat) :
    periodEnd C .continuous s n ≤ periodEnd C .cpa s n := cpa_ge_cont C s n

/-- Result of an authorization request at a given day. -/
inductive Outcome | granted | refused | pending
  deriving DecidableEq, Repr

/-- Deemed approval: an explicit decision notified by `endDay` counts; with none, the request is granted once
`endDay` has passed. -/
def silenceOutcome (notified : Option (Nat × Bool)) (endDay today : Nat) : Outcome :=
  match notified with
  | some (day, ok) => if day ≤ endDay then (if ok then .granted else .refused)
                      else if endDay < today then .granted else .pending
  | none => if endDay < today then .granted else .pending

/-! ## Art. 54 — non-Portuguese AIFs marketed to retail investors -/

structure Art54Request where
  /-- n.º 1 a)–e) and n.º 6 (translation): documents complete. -/
  complete : Bool
  /-- n.º 2: units are complex financial products. -/
  complexProduct : Bool
  kidFiled : Bool
  /-- n.º 3: security and protection similar to Portuguese AIFs (judgment). -/
  similarProtection : Bool
  /-- n.º 5 applies to third-country AIFs. -/
  thirdCountry : Bool
  reciprocity : Bool
  cooperation : Bool
  fatfListed : Bool
  /-- n.º 5 d): depositary established in another third country. -/
  depositaryElsewhere : Bool
  depositaryCooperation : Bool
  depositaryFatfListed : Bool

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 54 n.º 5 (vigor 1900-01-01). Third-country conditions:
reciprocity, cooperation, country not on the FATF list, same for a depositary's other third country. -/
def art54_thirdCountryOk (r : Art54Request) : Bool :=
  r.reciprocity && r.cooperation && !r.fatfListed &&
    (!r.depositaryElsewhere || (r.depositaryCooperation && !r.depositaryFatfListed))

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Substantive grant
condition, with the n.º 2 KID for complex products and n.º 5 for third-country AIFs. -/
def art54_grantable (r : Art54Request) : Bool :=
  r.complete && (!r.complexProduct || r.kidFiled) && r.similarProtection &&
    (!r.thirdCountry || art54_thirdCountryOk r)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 54 n.º 7 (vigor 1900-01-01). 30 days from receipt of the
request or, if additional information was requested, from its receipt. -/
def art54_decisionEnd (C : Cal) (dc : DayCount) (receipt : Nat) (extraInfo : Option Nat) : Nat :=
  periodEnd C dc (extraInfo.getD receipt) 30

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 54 n.º 8 (vigor 1900-01-01). No notification within the
n.º 7 period means the request is granted. -/
def art54_outcome (C : Cal) (dc : DayCount) (receipt : Nat) (extraInfo : Option Nat)
    (notified : Option (Nat × Bool)) (today : Nat) : Outcome :=
  silenceOutcome notified (art54_decisionEnd C dc receipt extraInfo) today

/-- Deemed approval does not look at the n.º 5 conditions: an AIF from a FATF-listed country is authorized by
silence. -/
theorem art54_deemed_approval_overrides_conditions (C : Cal) (dc : DayCount) (r : Art54Request)
    (hfatf : r.fatfListed = true) (h3 : r.thirdCountry = true) (receipt today : Nat)
    (hlate : art54_decisionEnd C dc receipt none < today) :
    art54_grantable r = false ∧ art54_outcome C dc receipt none none today = .granted := by
  refine ⟨?_, ?_⟩
  · simp [art54_grantable, art54_thirdCountryOk, hfatf, h3]
  · simp [art54_outcome, silenceOutcome, hlate]

/-! ## Art. 56 — other marketers -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Authorization depends on
adequate human, material and technical means and specific training (judgment inputs) and a complete file. -/
def art56_grantable (adequateMeans training complete : Bool) : Bool := adequateMeans && training && complete

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 56 n.º 2 c) (vigor 1900-01-01). Number of years of accounts
to file: the last three, if they exist, unless already available at the CMVM. -/
def art56_accountsYears (yearsExisting : Nat) (availableAtCMVM : Bool) : Nat :=
  if availableAtCMVM then 0 else min 3 yearsExisting

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 56 n.ºs 4-5 (vigor 1900-01-01). Decision within 30 days of
the request or of the additional elements; silence means approval. -/
def art56_outcome (C : Cal) (dc : DayCount) (receipt : Nat) (extraInfo : Option Nat)
    (notified : Option (Nat × Bool)) (today : Nat) : Outcome :=
  silenceOutcome notified (periodEnd C dc (extraInfo.getD receipt) 30) today

/-! ## Art. 97 — authorization of transformation or cisão -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 97 n.ºs 2, 4 (vigor 1900-01-01). 20 days from the complete
request, suspended while a request for clarification (n.º 3) is outstanding (`suspended` days). -/
def art97_decisionEnd (C : Cal) (dc : DayCount) (complete suspended : Nat) : Nat :=
  periodEnd C dc complete (20 + suspended)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 97 n.º 5 (vigor 1900-01-01). Without a decision in the
period, the authorization is deemed granted. -/
def art97_outcome (C : Cal) (dc : DayCount) (complete suspended : Nat)
    (notified : Option (Nat × Bool)) (today : Nat) : Outcome :=
  silenceOutcome notified (art97_decisionEnd C dc complete suspended) today

/-- Suspension (art. 97) and restart (art. 54/56) differ: with a request at day `s`, a clarification asked at
`s + a` and answered at `s + a + b`, art. 97 ends at `s + 20 + b`, the restart rule at `s + a + b + 30`. -/
theorem art97_suspension_vs_restart (C : Cal) (s a b : Nat) :
    art97_decisionEnd C .continuous s b + 10 + a = art54_decisionEnd C .continuous s (some (s + a + b)) := by
  simp [art97_decisionEnd, art54_decisionEnd, periodEnd]; omega

/-! ## Art. 60 — retention of records -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 60 a) (vigor 1900-01-01). Records of operations on units of
open individual pension funds are kept for five years from the operation. -/
def art60_operationRetentionEnd (operation : Date) : Date := addMonths operation 60

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 60 b) (vigor 1900-01-01). Client contracts are kept until
five years after the end of the client relationship (the relationship's end is required). -/
def art60_contractRetentionEnd (relationshipEnd : Option Date) : Option Date :=
  relationshipEnd.map (fun e => addMonths e 60)

/-! ## Fund-of-funds threshold (art. 64, 69 n.º 3, 84 n.º 3) -/

/-- More than 30 % of the net asset value (exact, on cents). -/
def over30 (invested nav : Cents) : Bool := decide (nav * 3 < invested * 10)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 64 (vigor 1900-01-01). A KID of an OIC planning to invest
more than 30 % of its NAV in other OICs must describe the selection criteria and the indirect management fees. -/
def art64_extraContent (plannedInOIC nav : Cents) : Bool := over30 plannedInOIC nav

/-! ## Art. 66 — AIF KID -/

inductive PastPerformance | chart10Years | insufficientDataStatement
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Annex of the AIF KID: 8.3 for
real-estate funds, 8.2 otherwise. -/
def art66_annex (realEstate : Bool) : String := if realEstate then "8.3" else "8.2"

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 66 n.º 4 g) (vigor 1900-01-01). Duration of 12 months or
more: chart of the last 10 calendar years; less: statement that data are insufficient. -/
def art66_pastPerformance (durationMonths : Nat) : PastPerformance :=
  if 12 ≤ durationMonths then .chart10Years else .insufficientDataStatement

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 66 n.º 3 (vigor 1900-01-01). A closed AIF whose constitution
requires a public offer prospectus may use the prospectus summary as its KID. -/
def art66_summaryAllowed (closed needsOfferProspectus : Bool) : Bool := closed && needsOfferProspectus

/-! ## Art. 68 — KID updates -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 68 n.º 1 a) (vigor 1900-01-01). Open AIF: update when a
prospectus change touches KID matter while the fund is still marketed. -/
def art68_updateOnChange (openAIF touchesKID marketed : Bool) : Bool := openAIF && touchesKID && marketed

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 68 n.º 1 b) (vigor 1900-01-01). Past returns of year `y`
updated by the 35th business day after 31 December of `y`. -/
def art68_returnsDeadline (C : Cal) (y : Nat) : Nat := addC C.biz (Date.toDays ⟨y, 12, 31⟩) 35

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Constitutive documents (at
least SRRI and ongoing charges) updated by the 10th business day after 30 April of each year. -/
def art68_annualDeadline (C : Cal) (y : Nat) : Nat := addC C.biz (Date.toDays ⟨y, 4, 30⟩) 10

example : art68_annualDeadline ⟨fun _ => false, fun _ => false, fun _ => false⟩ 2027 =
    Date.toDays ⟨2027, 5, 14⟩ := by decide

/-! ## Art. 69 — ongoing charges figure -/

structure CostLines where
  fixedManagement : Cents
  depositary : Cents
  supervision : Cents
  audit : Cents
  otherCurrent : Cents
  /-- n.º 2 a)–d): excluded items. -/
  variableManagement : Cents
  transactionCosts : Cents
  interest : Cents
  derivativesHolding : Cents

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 69 n.ºs 1-3 (vigor 1900-01-01). Ongoing charges over
average NAV (milli-percent); n.º 2 items excluded; underlying funds' charges included above 30 % in OICs. -/
def art69_ter (c : CostLines) (inOIC nav avgNav underlying : Cents) : Rate :=
  let base := c.fixedManagement + c.depositary + c.supervision + c.audit + c.otherCurrent
  let total := base + (if over30 inOIC nav then underlying else 0)
  if avgNav ≤ 0 then 0 else total * 100000 / avgNav

theorem art69_ter_ignores_excluded (c : CostLines) (v t i d : Cents) (inOIC nav avgNav u : Cents) :
    art69_ter { c with variableManagement := v, transactionCosts := t, interest := i, derivativesHolding := d }
      inOIC nav avgNav u = art69_ter c inOIC nav avgNav u := rfl

/-- Including the underlying funds' charges (n.º 3) never lowers the figure. -/
theorem art69_fof_increases_ter (c : CostLines) (inOIC nav avgNav u : Cents) (hu : 0 ≤ u) :
    art69_ter c inOIC nav avgNav 0 ≤ art69_ter c inOIC nav avgNav u := by
  unfold Cents at *
  simp only [art69_ter]
  split
  · exact Int.le_refl _
  · rename_i hn
    have h0 : (0 : Int) < avgNav := Int.lt_of_not_ge hn
    apply Int.ediv_le_ediv h0
    apply Int.mul_le_mul_of_nonneg_right _ (by decide)
    split <;> omega

inductive TerBasis | previousCalendarYear | last12Months | estimate
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 69 n.ºs 4-5 (vigor 1900-01-01). Reference: 31 December of
the previous calendar year; without a full calendar year, the last 12 months; otherwise an estimate. -/
def art69_basis (fullCalendarYear has12Months : Bool) : TerBasis :=
  if fullCalendarYear then .previousCalendarYear else if has12Months then .last12Months else .estimate

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 69 n.º 6 (vigor 1900-01-01). An estimated figure carries
the prescribed statement. -/
def art69_needsEstimateStatement (b : TerBasis) : Bool := b == .estimate

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 69 n.º 7 (vigor 1900-01-01). Ongoing charges information is
sent to the CMVM within the art. 68 n.º 2 deadline. -/
def art69_reportDeadline (C : Cal) (y : Nat) : Nat := art68_annualDeadline C y

/-! ## Art. 71 — performance measures -/

structure PerfMeasure where
  periodMonths : Nat
  annualised : Bool
  /-- n.º 4: period counted from the start of activity. -/
  fromInception : Bool
  /-- n.º 2: year-to-date. -/
  ytd : Bool
  /-- n.º 6: complete calendar years. -/
  calendarYears : Bool
  periodEnd : Date
  disclosure : Date
  /-- n.º 5: ongoing advertising campaign. -/
  ongoingAd : Bool
  /-- n.º 7: number of OICs in the figure. -/
  funds : Nat

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 71 n.ºs 1, 3, 4 (vigor 1900-01-01). Primary measure:
annualised, period of 12 months or a multiple, or over 12 months from inception. -/
def art71_primaryOk (p : PerfMeasure) : Bool :=
  p.annualised && (p.periodMonths == 12 ||
    (12 < p.periodMonths && (p.periodMonths % 12 == 0 || p.fromInception)))

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Complementary measure: with a
primary measure or for funds under 12 months, period ≥ 3 months or year-to-date. -/
def art71_complementaryOk (p : PerfMeasure) (primaryAlsoShown fundUnder12Months : Bool) : Bool :=
  (primaryAlsoShown || fundUnder12Months) && (3 ≤ p.periodMonths || p.ytd)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 71 n.ºs 5-6 (vigor 1900-01-01). The period may not have
ended more than one month (three for ongoing advertising) before disclosure, except complete calendar years. -/
def art71_fresh (p : PerfMeasure) : Bool :=
  p.calendarYears ||
    decide (p.disclosure.toDays ≤ (addMonths p.periodEnd (if p.ongoingAd then 3 else 1)).toDays)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 71 n.º 7 (vigor 1900-01-01). Figures refer to one OIC only;
no averages over several. -/
def art71_singleFund (p : PerfMeasure) : Bool := p.funds == 1

theorem art71_18_months_only_from_inception (p : PerfMeasure) (h : p.periodMonths = 18) :
    art71_primaryOk p = (p.annualised && p.fromInception) := by
  simp [art71_primaryOk, h]

theorem art71_calendar_years_never_stale (p : PerfMeasure) (h : p.calendarYears = true) :
    art71_fresh p = true := by simp [art71_fresh, h]

/-! ## Art. 72 and 90 — mandatory mentions -/

structure Mentions where
  identification : Bool
  pastDataWarning : Bool
  periodDates : Bool
  taxation : Bool
  kidAvailability : Bool
  marketsAndBasis : Bool
  capitalLossWarning : Bool
  fullPeriodWarning : Bool
  riskSameProminence : Bool

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 72 (vigor 1900-01-01). Mentions required when performance is
shown: a)-e) always; f) if units are traded; g) unless capital guaranteed; n.º 2 for annualised periods over a
year; n.º 3 risk level with equal prominence. -/
def art72_compliant (m : Mentions) (traded capitalGuaranteed : Bool) (annualised : Bool)
    (periodMonths : Nat) : Bool :=
  m.identification && m.pastDataWarning && m.periodDates && m.taxation && m.kidAvailability &&
    (!traded || m.marketsAndBasis) && (capitalGuaranteed || m.capitalLossWarning) &&
    (!(annualised && 12 < periodMonths) || m.fullPeriodWarning) && m.riskSameProminence

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 90 n.ºs 1-3 (vigor 1900-01-01). Pension fund adverts:
mention the KID, art. 72 applies, communicated to the CMVM at least five days before. -/
def art90_compliant (m : Mentions) (traded capitalGuaranteed annualised : Bool) (periodMonths : Nat)
    (communicated firstUse : Nat) : Bool :=
  m.kidAvailability && art72_compliant m traded capitalGuaranteed annualised periodMonths &&
    decide (communicated + 5 ≤ firstUse)

/-! ## Art. 73 — risk measurement -/

inductive Freq | weekly | monthly
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Weekly returns, or monthly if
weekly is not possible. -/
def art73_freq (weeklyPossible : Bool) : Freq := if weeklyPossible then .weekly else .monthly

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 73 n.º 2 (vigor 1900-01-01). m: periods per year. -/
def art73_m : Freq → Nat | .weekly => 52 | .monthly => 12

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 73 n.º 2 (vigor 1900-01-01). T for five years as stated. -/
def art73_T5 : Freq → Nat | .weekly => 260 | .monthly => 60

theorem art73_T_is_five_years (f : Freq) : art73_T5 f = 5 * art73_m f := by cases f <;> rfl

/-! ## Art. 74 — synthetic risk and reward indicator -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 6 (vigor 1900-01-01). No adequate history: under
five years of activity, or substantial policy change under five years ago, or (life-cycle) allocation change
under five years ago. Ages in months. -/
def art74_adequateHistory (activityMonths : Nat) (policyChangeAgo allocChangeAgo : Option Nat)
    (lifeCycle : Bool) : Bool :=
  60 ≤ activityMonths &&
    (match policyChangeAgo with | some a => 60 ≤ a | none => true) &&
    (!lifeCycle || match allocChangeAgo with | some a => 60 ≤ a | none => true)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 5 (vigor 1900-01-01). UCITS and securities AIFs
without adequate history use the benchmark or a similar portfolio for the missing period. -/
def art74_usesProxy (securitiesFund adequate : Bool) : Bool := securitiesFund && !adequate

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 7 (vigor 1900-01-01). Predefined risk level: max of
historical and implied volatility if history is adequate, else the implied one. -/
def art74_n7 (adequate : Bool) (historical implied : Nat) : Nat :=
  if adequate then max historical implied else implied

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 9 (vigor 1900-01-01). Flexible policy: max of
historical (if adequate), reference-allocation and (if any) implied volatility. -/
def art74_n9 (adequate : Bool) (historical allocation : Nat) (implied : Option Nat) : Nat :=
  let base := if adequate then max historical allocation else allocation
  match implied with | some i => max base i | none => base

/-- A flexible fund with a predefined level never gets a lower figure under n.º 9 than under n.º 7. -/
theorem art74_n9_dominates_n7 (adequate : Bool) (h a i : Nat) :
    art74_n7 adequate h i ≤ art74_n9 adequate h a (some i) := by
  cases adequate <;> simp [art74_n7, art74_n9] <;> omega

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 8 (vigor 1900-01-01). Real-estate funds: no SRRI if
duration under one year or a substantial policy/allocation change. -/
def art74_realEstateRequired (durationMonths : Nat) (substantialChange : Bool) : Bool :=
  12 ≤ durationMonths && !substantialChange

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 74 n.º 4 (vigor 1900-01-01). KID update when every
observation of the last four months is outside the band, or on a substantial policy/allocation change (not for
real-estate funds). -/
def art74_updateTrigger (lastFourMonthsOutOfBand : List Bool) (substantialChange realEstate : Bool) : Bool :=
  (!lastFourMonthsOutOfBand.isEmpty && lastFourMonthsOutOfBand.all id) || (substantialChange && !realEstate)

theorem art74_realEstate_trigger_only_volatility (obs : List Bool) (s : Bool) :
    art74_updateTrigger obs s true = art74_updateTrigger obs false true := by
  simp [art74_updateTrigger]

/-! ## Art. 75 — voting rights -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Disclosure is mandatory when
the managed OICs together hold at least 2 % of the voting rights of a listed issuer, or on CMVM request. -/
def art75_mandatory (votesHeld totalVotes : Nat) (listed cmvmRequest : Bool) : Bool :=
  (listed && decide (2 * totalVotes ≤ 100 * votesHeld)) || cmvmRequest

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 75 n.º 1 (vigor 1900-01-01). By the third business day after
the exercise of the votes. -/
def art75_deadline (C : Cal) (exercise : Nat) : Nat := addC C.biz exercise 3

/-! ## Art. 78 and 79 — portfolio and activity reporting -/

inductive FundType | ucits | securitiesAIF | nonFinancialAssets | realEstate | other
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 78 n.ºs 1-2 (vigor 2021-07-01). Portfolio annex: 12 for
UCITS, securities AIFs and non-financial-asset funds, 15 for real-estate funds. -/
def art78_annex : FundType → Option Nat
  | .ucits | .securitiesAIF | .nonFinancialAssets => some 12
  | .realEstate => some 15
  | .other => none

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 78 n.ºs 1-2 (vigor 2021-07-01). Monthly, by the 5th
business day of the following month. -/
def art78_deadline (C : Cal) (y m : Nat) : Nat := nthBizNextMonth C y m 5

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 78 n.º 10 (vigor 2021-07-01). Also EU managers of OICs
constituted in Portugal. -/
def art78_applies (euManager fundInPortugal : Bool) : Bool := !euManager || fundInPortugal

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 79 n.ºs 1, 4 (vigor 2021-07-01). Activity report (Annex 13)
for all four fund types, by the 5th business day of the following month. -/
def art79_activityDeadline (C : Cal) (t : FundType) (y m : Nat) : Option Nat :=
  if t == .other then none else some (nthBizNextMonth C y m 5)

/-- A report sent on day `d` at minute `min` (from midnight) is in time for "até às 20 horas" of `dl`. -/
def by20h (d min dl : Nat) : Bool := d < dl || (d == dl && min ≤ 20 * 60)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 79 n.º 3 a)-b) (vigor 2021-07-01). Unit value: open funds
by 20h of the business day after the reference day; closed funds by 20h of the 5th business day after the last
day of the month (or of the authorised period). -/
def art79_unitValueDeadline (C : Cal) (open_ : Bool) (refDay periodEndDay : Nat) : Nat :=
  if open_ then addC C.biz refDay 1 else addC C.biz periodEndDay 5

/-! ## Art. 80 and 81 — other reports -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 80 n.º 4 (vigor 1900-01-01). Depositary annual report for
the year ending 31 December of `y`, sent by 31 March (of `y + 1`). -/
def art80_deadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 81 n.º 1 a)-c) (vigor 2021-07-01). Constitutive documents:
open or public closed OICs by the day after the CMVM notification; others by constitution; amendments on the
effective date. -/
def art81_documentsDeadline (openOrPublicClosed : Bool) (cmvmNotification constitution : Nat) : Nat :=
  if openOrPublicClosed then cmvmNotification + 1 else constitution

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 81 n.º 2 a) (vigor 2021-07-01). Liquidation memos by the
10th business day of each month. -/
def art81_liquidationDeadline (C : Cal) (y m : Nat) : Nat := addC C.biz (Date.toDays ⟨y, m, 1⟩ - 1) 10

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 81 n.º 2 d) (vigor 2021-07-01). Opinions by the 5th business
day after receipt. -/
def art81_opinionDeadline (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 5

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 81 n.º 3 a) (vigor 2021-07-01). Balance sheet and income
statement monthly, within one month of the reference date. -/
def art81_balanceDeadline (ref : Date) : Date := addMonths ref 1

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 81 n.ºs 5-6 (vigor 2021-07-01). Marketers of foreign OICs:
monthly, by the 6th business day of the following month, also when there is nothing to report. -/
def art81_foreignMarketingDeadline (C : Cal) (y m : Nat) : Nat := nthBizNextMonth C y m 6

/-! ## Art. 84 and 86 — pension fund KIDs -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 84 n.º 3 (vigor 1900-01-01). Extra content (policies and
maximum fee rate of underlying funds) when over 30 % of NAV is planned in OIC units. -/
def art84_extraContent (plannedInOIC nav : Cents) : Bool := over30 plannedInOIC nav

/-- Art. 64, 84 n.º 3 and 69 n.º 3 switch on the same test: below it, underlying charges never enter the TER. -/
theorem fof_threshold_shared (c : CostLines) (x n a u : Cents) :
    art84_extraContent x n = art64_extraContent x n ∧
      (art64_extraContent x n = false → art69_ter c x n a u = art69_ter c x n a 0) := by
  refine ⟨rfl, fun h => ?_⟩
  simp only [art64_extraContent] at h
  simp [art69_ter, h]

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 84 n.º 4 (vigor 1900-01-01). Two or more funds marketed
together: a single KID with general and specific parts. -/
def art84_kidCount (fundsMarketedTogether : Nat) : Nat := if 2 ≤ fundsMarketedTogether then 1 else fundsMarketedTogether

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 86 n.ºs 1-2 (vigor 1900-01-01). Update on any change while
marketed; annual update by the art. 68 n.º 2 deadline. -/
def art86_mustUpdate (changed marketed : Bool) : Bool := changed && marketed

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 86 n.º 4 (vigor 1900-01-01). Individual information when the
change is significant (art. 92-94, input) or increases the fees borne by the fund. -/
def art86_individualNotice (significant feeIncrease : Bool) : Bool := significant || feeIncrease

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 86 n.º 6 (vigor 1900-01-01). CMVM notice that a change is
significant within five days of receiving the updated KID. -/
def art86_cmvmNoticeEnd (receipt : Nat) : Nat := receipt + 5

/-! ## Art. 95 — suspension -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 95 n.º 1 (vigor 1900-01-01). The manager may suspend
redemptions when liquid means and borrowing are exhausted and requests over a period of at most five days
exceed 10 % of NAV. -/
def art95_mayManagerSuspend (liquidExhausted borrowingExhausted : Bool) (windowDays : Nat)
    (requested nav : Cents) : Bool :=
  liquidExhausted && borrowingExhausted && decide (windowDays ≤ 5) && decide (nav < requested * 10)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 95 n.º 3 (vigor 1900-01-01). Other exceptional
circumstances: with the depositary's agreement. -/
def art95_otherSuspension (exceptional depositaryAgrees : Bool) : Bool := exceptional && depositaryAgrees

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 95 n.º 2 (vigor 1900-01-01). During a n.º 1 redemption
suspension, a subscription needs the participant's written acknowledgment. -/
def art95_subscriptionAllowed (acknowledged : Bool) : Bool := acknowledged

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 95 n.º 6 (vigor 1900-01-01). The CMVM may set the term within
two days of the communication. -/
def art95_cmvmTermEnd (communication : Nat) : Nat := communication + 2

inductive SuspendedBy | manager | cmvm
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 95 n.ºs 7-8 (vigor 1900-01-01). Manager suspension spares
requests made up to the end of the day before the decision; a CMVM suspension catches every unsatisfied
request. -/
def art95_covered (by_ : SuspendedBy) (requestDay decisionDay : Nat) (satisfied : Bool) : Bool :=
  match by_ with
  | .manager => !satisfied && decide (decisionDay ≤ requestDay)
  | .cmvm => !satisfied

theorem art95_manager_vs_cmvm_cutoff (d : Nat) :
    art95_covered .manager d (d + 1) false = false ∧ art95_covered .cmvm d (d + 1) false = true := by
  simp [art95_covered]

theorem art95_needs_both_exhausted (l b : Bool) (w : Nat) (r n : Cents)
    (h : art95_mayManagerSuspend l b w r n = true) : l = true ∧ b = true := by
  simp [art95_mayManagerSuspend] at h
  exact ⟨h.1.1.1, h.1.1.2⟩

/-! ## Art. 99-101 — transformation and cisão -/

inductive Operation | transformation | cisao
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 99 n.ºs 1, 3 (vigor 1900-01-01). Matters the auditor
validates: a) valuation criteria (both); b) cash payment if applicable and c) exchange ratio (cisão only). -/
def art99_matters (op : Operation) (cashPayment : Bool) : List Char :=
  match op with
  | .transformation => ['a']
  | .cisao => if cashPayment then ['a', 'b', 'c'] else ['a', 'c']

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 99 n.º 2 b) (vigor 1900-01-01). The cisão report goes to the
CMVM at most 5 days after the cisão takes effect. -/
def art99_cmvmDeadline (effect : Nat) : Nat := effect + 5

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 100 n.º 2 (vigor 1900-01-01). The free redemption right ends
five business days before the effective date. -/
def art100_extinction (C : Cal) (effect : Nat) : Nat := subBiz C.biz effect 5

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 100 n.ºs 1-2 (vigor 1900-01-01). Participants of an open OIC
may redeem without the redemption fee from being informed until the right ends. -/
def art100_fee (C : Cal) (openOIC : Bool) (informed effect day : Nat) (normalFee : Cents) : Cents :=
  if openOIC && informed ≤ day && day < art100_extinction C effect then 0 else normalFee

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 101 n.º 2 (vigor 1900-01-01). Information made available at
least 30 days before the deadline for redemption requests. -/
def art101_onTime (C : Cal) (informed effect : Nat) : Bool :=
  decide (informed + 30 ≤ art100_extinction C effect)

theorem art100_101_notice_at_least_35_days (C : Cal) (informed effect : Nat)
    (h : art101_onTime C informed effect = true) : informed + 35 ≤ effect := by
  simp only [art101_onTime, art100_extinction, decide_eq_true_eq] at h
  have := subBiz_le C.biz effect 5
  omega

end Law.Acts.Regulamento_da_CMVM_2_2015.P020
