import Law.Common

/-!
# Varios batch 1944: CTT postal orders, notarial fees, certidão permanente, Fundo de Salvaguarda,
# vineyard harvest insurance support, Évora local access contest, security-equipment registry, SINAVE

## Articles formalized
* Portaria 536/1995 art. 9 (expiry of postal orders: one year, 90-day extension for pending proceedings, refund).
* Portaria 385/2004 anexo arts. 10, 12, 13 (maximum notarial fees: table, averbamentos, 80 % for acts revoked or not
  executed for reasons imputable to the parties plus 10 € per described good, study and preparation per act).
* Portaria 1513/2008 art. 5 (certidão permanente: six months, renewable for equal periods before the end).
* Portaria 1387/2009 arts. 4 (31 March deadline of the annual management report, n.º 1 n), o)), 6 (31 January
  deadline of the financial statements), 16 (breach: suspension, resumption, resolution and 60-day restitution,
  cessation of supports and bar on new applications).
* Portaria 42/2012 arts. 2 (group contract with at least 9 producers; fallback expected production = mean of the
  last 5 years without the highest and lowest), 4 (covered risks: >30 % of the average production, ≤30 % of the
  expected production, pests >20 %; insolação, tornado, tromba-d'água thresholds), 5 (30 % deductible for
  catastrophe cover, pest-indemnity conditions, single subsidised insurance per parcel, end at harvest),
  6 (support rates 75/80 % and 50 %), 7 (payment conditions, preferred date 30 September, priority by date of the
  complete file).
* Portaria 202/2012 anexo arts. 5 (eligibility: two listed entrance exams ≥ 9,5), 10 (application documents,
  3-day ID check), 14 (selection thresholds), 15 (nota = 0,5 Es + 0,5 P, rounded to tenths), 21 (15-day complaint,
  30-day decision, extra vacancies instead of displacement).
* Portaria 272/2013 arts. 3 (registry valid 5 years, renewable), 9 (documents; 50 h qualification/training and 50 h
  update training in the last 3 years for renewal), 12 (10 working days to notify changes), 14 (3-year transitional
  accreditation with 3 years of experience), 15 (entry into force 30 days after publication).
* Portaria 248/2013 anexo art. 4 n.º 3 (operations log kept for two years).

## Modelling choices and readings
* Periods in years/months end on the same calendar day (`addYearsD`, `addMonthsD`, clamped to the month's last day);
  "decorrido o prazo" means the instrument is still alive on that day and expired from the next day.
* Day counts whose counting convention the article leaves to the CPA (art. 21 of Portaria 202/2012) or to working
  days (art. 12 of Portaria 272/2013) are taken as the caller's count of elapsed days; the article fixes the bound.
* Money in cents; Portaria 385/2004 art. 12 n.º 2 «(euro) 24, 37» is the DB spacing of 24,37 €.
  The 80 % cap of art. 12 n.º 3 is compared exactly (`5 * fee ≤ 4 * actMax + ...`).
* Portaria 42/2012: productions are in kg (Nat); percentage thresholds are compared by cross-multiplication. Art. 4
  a)'s "three of the five previous years, excluding the highest and lowest" is the same olympic mean as art. 2 d).
  Art. 6: a policy is "exclusively" catastrophe cover when it covers a) and neither b) nor pests; a policy that
  covers b) or pests gets 50 %. The annex cap on the eligible premium is a parameter (the annex is not in the batch).
* Portaria 202/2012: classifications in tenths of the 0–20 scale (9,5 = 95). Art. 15 does not say how ties at
  the hundredth are rounded; half-up is used (`nota = (Es + P + 1) / 2` in tenths).
* Portaria 536/1995 art. 9 n.º 2 «só caducam findo o prazo de 90 dias»: encoded literally (expiry = end of the
  proceedings + 90 days, even if earlier than the anniversary); the extension-only reading is `valeExpiryMax`;
  `vale_readings_differ` gives the case where they differ (a decision in the first months).

## Findings
None.

## Notes (not findings)
* Portaria 42/2012 art. 4 a) measures catastrophe losses against the average production, b) against the expected
  production, so with different bases a loss can satisfy both or neither (`risk_overlap`, `risk_gap`); when the
  expected production is the art. 2 d) fallback they partition (`risk_partition_on_fallback`). The categories only
  define insurable risks, so no rule conflicts.
* Portaria 42/2012 art. 6: adding cover to a catastrophe-only policy drops the rate from 75/80 % to 50 %, so the
  support can fall although the premium rises (`support_cliff`). Policy choice, recorded only.
* Portaria 385/2004 art. 12 n.º 3–4: with enough described goods the cap for an unexecuted act exceeds the cap of
  the act itself (`unexecuted_can_exceed_full`); art. 13 n.º 3 still speaks of «emolumento» and «números
  anteriores» though n.º 2 is revoked. Harmless.
* Portaria 1387/2009 art. 16: n.º 1–2 make suspension discretionary and resumption possible, while n.º 5 makes the
  breach cease the supports; read as cumulative (n.º 5 for the regulation's own obligations).
* Portaria 272/2013 art. 14 counts the 3-year window from publication (2013-08-20) although the portaria enters into
  force on 2013-09-19 (art. 15), so the window is about 11 months shorter than 3 years of vigência; it closed on
  2016-08-20 (`transitional_window_closed`).
* Portaria 42/2012 art. 7 n.º 4 gives no tie-break for files completed on the same day.

## Left out
Portaria 1387/2009 art. 4 competences other than the n), o) deadlines (organisational) and r) (quarterly report);
Portaria 42/2012 art. 2 entity types (input `representativeEntity`), art. 4 n.º 2 a)–c), e) (qualitative
definitions), art. 5 n.º 1, 6, 7, 9 (insurer authorisation, content of the receipt, solidary liability: inputs);
Portaria 202/2012 art. 15 n.º 3 (other contests' formulas), art. 21 n.º 1, 3–5 (procedure); Portaria 272/2013
art. 3 n.º 1–3, 5 (registry content); Portaria 248/2013 art. 4 n.º 1–2 (organisational).
-/

namespace Law.Acts.Varios.P1944

open Law

/-! ## Date helpers (local) -/

/-- Add `k` months, same day, clamped to the last day of the target month. -/
def addMonthsD (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years (same day; 29 February clamped to 28 in a common year). -/
def addYearsD (t : Date) (k : Nat) : Date := addMonthsD t (12 * k)

/-! ## Portaria 536/1995 art. 9 — postal orders -/

/-- A judicial or CTT proceeding about a vale. -/
structure Proceeding where
  /-- Date on which an interested party informed CTT of the pending proceeding. -/
  communicatedOn : Date
  /-- Date of res judicata of the court decision or of notification of the final CTT decision, if any. -/
  endedOn : Option Date
  deriving Repr

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Last day of validity: one year from issue. -/
def valeBaseLastDay (issue : Date) : Date := addYearsD issue 1

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The extension applies only if the pending proceeding was communicated to CTT before the one-year period ended. -/
def extensionApplies (issue : Date) (p : Proceeding) : Bool :=
  decide (p.communicatedOn ≤ valeBaseLastDay issue)

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 1, 2 (vigor 1900-01-01). Last day of validity (literal reading of n.º 2): end of proceedings + 90 days; `none` while the proceeding is still open. -/
def valeLastDay (issue : Date) (p : Option Proceeding) : Option Date :=
  match p with
  | some pr =>
    if extensionApplies issue pr then pr.endedOn.map (·.addDays 90) else some (valeBaseLastDay issue)
  | none => some (valeBaseLastDay issue)

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Alternative reading: n.º 2 only postpones, never anticipates, the expiry. -/
def valeLastDayMax (issue : Date) (p : Option Proceeding) : Option Date :=
  (valeLastDay issue p).map fun d => if d < valeBaseLastDay issue then valeBaseLastDay issue else d

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 1, 3 (vigor 1900-01-01). Expired on `t`, hence the sender may claim the refund of the amount. -/
def valeExpired (issue : Date) (p : Option Proceeding) (t : Date) : Bool :=
  match valeLastDay issue p with
  | some d => decide (d < t)
  | none => false

/-- Source: Portaria 536/1995 [decreto] art. 9 n.º 3, 4 (vigor 1900-01-01). Refund: only after expiry, by the sender, on the CTT form. -/
def refundAdmissible (issue : Date) (p : Option Proceeding) (t : Date) (bySender onCttForm : Bool) : Bool :=
  valeExpired issue p t && bySender && onCttForm

/-- A late communication (after the year) gives no extension. -/
theorem late_communication_no_extension (issue : Date) (pr : Proceeding)
    (h : valeBaseLastDay issue < pr.communicatedOn) :
    valeLastDay issue (some pr) = some (valeBaseLastDay issue) := by
  have : extensionApplies issue pr = false := by
    simp only [extensionApplies, decide_eq_false_iff_not]
    show ¬ (pr.communicatedOn.key ≤ (valeBaseLastDay issue).key)
    have h' : (valeBaseLastDay issue).key < pr.communicatedOn.key := h
    omega
  simp [valeLastDay, this]

/-- The two readings of n.º 2 differ: a proceeding decided early. -/
theorem vale_readings_differ :
    let pr : Proceeding := ⟨⟨2024, 2, 1⟩, some ⟨2024, 3, 1⟩⟩
    valeLastDay ⟨2024, 1, 10⟩ (some pr) = some ⟨2024, 5, 30⟩ ∧
    valeLastDayMax ⟨2024, 1, 10⟩ (some pr) = some ⟨2025, 1, 10⟩ := by decide

/-! ## Portaria 385/2004 anexo — notarial fees -/

/-- Acts in the art. 10 table (n.os 1, 2, 8 revoked). -/
inductive NotarialAct
  | procuracao (extraParties : Nat)  -- n.º 3: additional mandantes or mandatários beyond one of each
  | testamento                       -- n.º 4 a)
  | revogacaoTestamento              -- n.º 4 b)
  | outroAvulso                      -- n.º 5
  | protesto                         -- n.º 6
  | certidao (pages : Nat)           -- n.º 7
  deriving Repr

/-- Source: Portaria 385/2004 [anexo] art. 10 (vigor 2008-07-21). Maximum fee, in cents, of each act in the table. -/
def maxFee : NotarialAct → Cents
  | .procuracao k => 3109 + 1000 * k
  | .testamento => 11345
  | .revogacaoTestamento => 7563
  | .outroAvulso => 3109
  | .protesto => 756
  | .certidao p => 1681 + 210 * ((p - 4 : Nat) : Int)

/-- Source: Portaria 385/2004 [anexo] art. 10 (vigor 2008-07-21). A fee charged is lawful when it does not exceed the maximum. -/
def feeLawful (a : NotarialAct) (fee : Cents) : Bool := decide (fee ≤ maxFee a)

/-- Source: Portaria 385/2004 [anexo] art. 12 n.º 1 (vigor 2008-07-21). Maximum per averbamento: 20,25 €. -/
def maxAverbamento : Cents := 2025

/-- Source: Portaria 385/2004 [anexo] art. 12 n.º 2 (vigor 2008-07-21). Maximum per entry in the book of art. 7 n.º 1 f) CN: 24,37 €. -/
def maxRegistoLivro : Cents := 2437

/-- Source: Portaria 385/2004 [anexo] art. 12 n.º 3, 4 (vigor 2008-07-21). Revocation/rectification, or act prepared and not executed, for reasons imputable to the parties: fee up to 80 % of the act's maximum plus up to 10 € per described good. Without imputability the provision does not authorise any fee (`false`). -/
def reducedFeeLawful (imputableToParties : Bool) (actMax fee : Cents) (goods : Nat) : Bool :=
  imputableToParties && decide (5 * fee ≤ 4 * actMax + 5 * (1000 * (goods : Int)))

/-- Source: Portaria 385/2004 [anexo] art. 13 n.º 1, 3 (vigor 2008-07-21). Study and preparation: up to 10,25 € for each act cumulated in the same deed. -/
def maxAssessoria (acts : Nat) : Cents := 1025 * acts

/-- The certidão fee never decreases with pages, and is flat up to 4 pages. -/
theorem certidao_monotone (p q : Nat) (h : p ≤ q) :
    maxFee (.certidao p) ≤ maxFee (.certidao q) := by
  show 1681 + 210 * ((p - 4 : Nat) : Int) ≤ 1681 + 210 * ((q - 4 : Nat) : Int)
  omega

theorem certidao_flat_to_4 (p : Nat) (h : p ≤ 4) : maxFee (.certidao p) = 1681 := by
  show 1681 + 210 * ((p - 4 : Nat) : Int) = 1681
  omega

/-- Revoking a will is capped below making one (n.º 4). -/
theorem revocation_below_will : maxFee .revogacaoTestamento < maxFee .testamento := by decide

/-- The art. 12 n.º 3–4 cap for an unexecuted procuração exceeds the full procuração fee once 1 good is described. -/
theorem unexecuted_can_exceed_full :
    reducedFeeLawful true (maxFee (.procuracao 0)) 3200 1 = true ∧ feeLawful (.procuracao 0) 3200 = false := by
  decide

/-! ## Portaria 1513/2008 art. 5 — certidão permanente -/

/-- Source: Portaria 1513/2008 [corpo] art. 5 n.º 1 (vigor 2012-10-01). Last day of availability after `renewals` renewals, each for an equal 6-month period. -/
def certidaoLastDay (start : Date) (renewals : Nat) : Date := addMonthsD start (6 * (renewals + 1))

/-- Source: Portaria 1513/2008 [corpo] art. 5 n.º 2 (vigor 2012-10-01). A renewal requested on `t` is admissible only up to the end of the current period. -/
def renewalAdmissible (start : Date) (renewals : Nat) (t : Date) : Bool :=
  decide (t ≤ certidaoLastDay start renewals)

/-- Source: Portaria 1513/2008 [corpo] art. 5 n.º 1 (vigor 2012-10-01). Available on `t`. -/
def certidaoAvailable (start : Date) (renewals : Nat) (t : Date) : Bool :=
  decide (start ≤ t) && decide (t ≤ certidaoLastDay start renewals)

/-- Once the period lapses the certidão cannot be renewed. -/
theorem renewal_after_lapse (start t : Date) (n : Nat) (h : certidaoLastDay start n < t) :
    renewalAdmissible start n t = false := by
  have h' : (certidaoLastDay start n).key < t.key := h
  simp only [renewalAdmissible, decide_eq_false_iff_not]
  show ¬ t.key ≤ (certidaoLastDay start n).key
  omega

example : certidaoLastDay ⟨2024, 8, 31⟩ 0 = ⟨2025, 2, 28⟩ := by decide

/-! ## Portaria 1387/2009 — Fundo de Salvaguarda -/

/-- Source: Portaria 1387/2009 [corpo] art. 4 n.º 1 n), o) (vigor 2022-01-11). The management report and accounts for year `y` go to the culture minister (and a copy to the finance minister) by 31 March of `y + 1`. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 1387/2009 [corpo] art. 6 n.º 2 (vigor 2022-01-11). DGPC prepares the financial statements of year `y` by 31 January of `y + 1`. -/
def statementsDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: Portaria 1387/2009 [corpo] art. 4 n.º 1 n), o) (vigor 2022-01-11). Report submitted in time. -/
def reportOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ reportDeadline y)

/-- The statements are due two months before the report that integrates them, every year. -/
theorem statements_before_report (y : Nat) : statementsDeadline y < reportDeadline y := by
  show (statementsDeadline y).key < (reportDeadline y).key
  simp [statementsDeadline, reportDeadline, Date.key]

/-- State of a financing contract under art. 16. -/
structure ContractState where
  inBreach : Bool
  resolved : Bool
  deriving Repr

/-- Source: Portaria 1387/2009 [corpo] art. 16 n.º 1, 2 (vigor 1900-01-01). The committee may suspend payments only while in breach, and may resume them (discretion `resumeDecided`) once the breach is cured. -/
def paymentsFlow (s : ContractState) (suspendDecided resumeDecided wasSuspended : Bool) : Bool :=
  !s.resolved && !(s.inBreach && suspendDecided) && (!wasSuspended || (!s.inBreach && resumeDecided))

/-- Source: Portaria 1387/2009 [corpo] art. 16 n.º 4 (vigor 1900-01-01). After resolution the contributions received are restituted within 60 days of the notification. -/
def restitutionDeadline (notified : Date) : Date := notified.addDays 60

/-- Source: Portaria 1387/2009 [corpo] art. 16 n.º 5 (vigor 1900-01-01). A beneficiary in breach loses its supports and may not apply to new ones until it complies. -/
def mayApplyNewSupport (inBreach : Bool) : Bool := !inBreach

theorem resolved_no_payments (s : ContractState) (a b c : Bool) (h : s.resolved = true) :
    paymentsFlow s a b c = false := by simp [paymentsFlow, h]

/-! ## Portaria 42/2012 — vineyard harvest insurance -/

/-- Source: Portaria 42/2012 [decreto] art. 2 b) (vigor 2014-01-01). Group contract: a representative entity (organisation, cooperative, CVR, processor/trader) acting for at least 9 producers. -/
def isGroupContract (representativeEntity : Bool) (producers : Nat) : Bool :=
  representativeEntity && decide (9 ≤ producers)

/-- Sum of five yearly productions without the highest and the lowest. -/
def olympicSum (a b c d e : Nat) : Nat :=
  let l := [a, b, c, d, e]
  l.foldl (· + ·) 0 - l.foldl max 0 - l.foldl min a

/-- Source: Portaria 42/2012 [decreto] art. 2 d) (vigor 2014-01-01). Expected production; when it cannot be estimated, the mean of the last 5 years without the highest and lowest (kg, truncated). -/
def expectedProduction (estimate : Option Nat) (a b c d e : Nat) : Nat :=
  estimate.getD (olympicSum a b c d e / 3)

/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). Catastrophe-equivalent event: destroys more than 30 % of the average production (3 of 5 previous years, extremes excluded): `loss > 0,3 · S/3 ⇔ 10·loss > S`. -/
def isCatastrophic (loss : Nat) (a b c d e : Nat) : Bool := decide (olympicSum a b c d e < 10 * loss)

/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 1 b) (vigor 1900-01-01). Non-catastrophe adverse event: destroys at most 30 % of the expected production. -/
def isNonCatastrophic (loss expected : Nat) : Bool := decide (10 * loss ≤ 3 * expected)

/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 1 c) (vigor 1900-01-01). Pests and diseases: adverse climate, not technically controllable, average county losses above 20 % of expected production, attested by the ministry. -/
def isPestRisk (adverseClimate uncontrollable attested : Bool) (countyLoss expected : Nat) : Bool :=
  adverseClimate && uncontrollable && attested && decide (expected < 5 * countyLoss)

/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 2 d), f), g) (vigor 1900-01-01). Quantitative risk definitions: insolação (losses > 20 % of expected production), tornado (instantaneous wind > 80 km/h or trees destroyed within 5 km), tromba-d'água (≥ 10 mm in ten minutes, on site). -/
def insolacao (loss expected : Nat) : Bool := decide (expected < 5 * loss)
/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 2 f) (vigor 1900-01-01). Tornado definition. -/
def tornado (windKmh : Nat) (treesDownWithin5km : Bool) : Bool := decide (80 < windKmh) || treesDownWithin5km
/-- Source: Portaria 42/2012 [decreto] art. 4 n.º 2 g) (vigor 1900-01-01). Tromba-d'água: rain in tenths of mm over ten minutes. -/
def trombaDagua (rainTenthsMmIn10min : Nat) (onSite : Bool) : Bool := decide (100 ≤ rainTenthsMmIn10min) && onSite

/-- With the art. 2 d) fallback (and S divisible by 3) the two climatic categories partition the losses. -/
theorem risk_partition_on_fallback (loss a b c d e : Nat) (h : olympicSum a b c d e % 3 = 0) :
    isCatastrophic loss a b c d e = !isNonCatastrophic loss (expectedProduction none a b c d e) := by
  simp only [isCatastrophic, isNonCatastrophic, expectedProduction, Option.getD]
  by_cases h1 : olympicSum a b c d e < 10 * loss <;>
    by_cases h2 : 10 * loss ≤ 3 * (olympicSum a b c d e / 3) <;> simp [h1, h2] <;> omega

/-- Different bases: a loss in both categories. -/
theorem risk_overlap : isCatastrophic 35 100 100 100 100 100 = true ∧ isNonCatastrophic 35 200 = true := by decide

/-- Different bases: a loss in neither category. -/
theorem risk_gap : isCatastrophic 35 200 200 200 200 200 = false ∧ isNonCatastrophic 35 100 = false := by decide

/-- Source: Portaria 42/2012 [decreto] art. 5 n.º 2 (vigor 2014-01-01). With catastrophe cover, losses below 30 % of the insured value are not indemnifiable. -/
def indemnifiable (catastropheCover : Bool) (lossValue insuredValue : Cents) : Bool :=
  !(catastropheCover && decide (10 * lossValue < 3 * insuredValue))

/-- Source: Portaria 42/2012 [decreto] art. 5 n.º 3, 4 (vigor 2014-01-01). Pest losses are indemnified only with correct phytosanitary records and the SNAA recommendations followed, unless impossible (persistent rain making treatments ineffective, or waterlogged soil), attested by the ministry. -/
def pestIndemnifiable (recordsKept recommendationsFollowed persistentRainIneffective waterlogged attested : Bool) : Bool :=
  recordsKept && (recommendationsFollowed || persistentRainIneffective || waterlogged) && attested

/-- Source: Portaria 42/2012 [decreto] art. 5 n.º 5 (vigor 2014-01-01). A subsidised harvest insurance excludes any other state- or EU-supported insurance on the same parcel in the same campaign. -/
def secondInsuranceAllowed (alreadySupportedSameParcelCampaign : Bool) : Bool := !alreadySupportedSameParcelCampaign

/-- Source: Portaria 42/2012 [decreto] art. 5 n.º 8 (vigor 2014-01-01). The contract ends at the latest when the harvest is completed. -/
def contractEnd (policyEnd harvestCompleted : Date) : Date :=
  if harvestCompleted < policyEnd then harvestCompleted else policyEnd

/-- Kind of contract under art. 2 b), c). -/
inductive ContractKind | individual | group
  deriving DecidableEq, Repr

/-- Source: Portaria 42/2012 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Support rate (milli-percent): catastrophe-only cover 75 % (individual) / 80 % (group); cover of non-catastrophe events or pests 50 %. -/
def supportRate (k : ContractKind) (catastrophe nonCatastrophic pests : Bool) : Rate :=
  if nonCatastrophic || pests then 50000
  else if catastrophe then (match k with | .individual => 75000 | .group => 80000)
  else 0

/-- Source: Portaria 42/2012 [decreto] art. 6 n.º 1, 2 (vigor 1900-01-01). Support = rate × eligible premium (net of taxes, capped by the annex amount `annexCap`), exact in 10⁻⁵ cent. -/
def support (k : ContractKind) (cat nonCat pests : Bool) (premiumNet annexCap : Cents) : Int :=
  scaled (min premiumNet annexCap) (supportRate k cat nonCat pests)

theorem group_rate_ge_individual (c n p : Bool) :
    supportRate .individual c n p ≤ supportRate .group c n p := by
  cases c <;> cases n <;> cases p <;> decide

/-- Adding non-catastrophe cover can lower the support although the premium rises. -/
theorem support_cliff :
    support .individual true true false 1200 100000 < support .individual true false false 1000 100000 := by
  decide

/-- Source: Portaria 42/2012 [decreto] art. 7 n.º 1 (vigor 2014-01-01). Support payable through the insurer once the application has prior financial framing and all requirements are met; preferably by 30 September of the contract year. -/
def supportPayable (financialFraming requirementsMet : Bool) : Bool := financialFraming && requirementsMet

/-- Source: Portaria 42/2012 [decreto] art. 7 n.º 1 (vigor 2014-01-01). Preferred payment date. -/
def preferredPaymentDate (contractYear : Nat) : Date := ⟨contractYear, 9, 30⟩

/-- Source: Portaria 42/2012 [decreto] art. 7 n.º 4 (vigor 2014-01-01). Priority: an earlier complete file at IFAP goes first. -/
def hasPriority (completeA completeB : Date) : Bool := decide (completeA < completeB)

/-! ## Portaria 202/2012 anexo — Évora local contest -/

/-- Entrance exams accepted by art. 5 b). -/
inductive Exam | portugues | historia | histCulturaArtes | ingles | matematica | macs | other
  deriving DecidableEq, Repr

def Exam.listed : Exam → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 202/2012 [anexo] art. 5 (vigor 2025-04-10). Eligible: secondary course (or equivalent) and two of the listed exams with at least 9,5 (95 tenths). -/
def eligible (secondary : Bool) (exams : List (Exam × Nat)) : Bool :=
  secondary && decide (2 ≤ ((exams.filter fun e => e.1.listed && decide (95 ≤ e.2)).map (·.1)).eraseDups.length)

/-- Source: Portaria 202/2012 [anexo] art. 10 n.º 1 (vigor 2025-04-10). File for the aptitude test: form, secondary certificate or attendance of its last year, two exams done or enrolment in them. -/
def aptitudeFileComplete (form secondaryCert lastYearAttendance examsDone examsEnrolled : Bool) : Bool :=
  form && (secondaryCert || lastYearAttendance) && (examsDone || examsEnrolled)

/-- Source: Portaria 202/2012 [anexo] art. 10 n.º 2 (vigor 2025-04-10). File for the local contest: form, secondary certificate, at least two exams done. -/
def contestFileComplete (form secondaryCert examsDone : Bool) : Bool := form && secondaryCert && examsDone

/-- Source: Portaria 202/2012 [anexo] art. 10 n.º 3 (vigor 2025-04-10). Identity document presented in person at most three days after submission. -/
def idPresentedInTime (submitted presented : Date) : Bool := decide (presented ≤ submitted.addDays 3)

/-- The aptitude-test file is strictly easier than the contest file. -/
theorem contest_file_implies_aptitude (f s e : Bool) (h : contestFileComplete f s e = true) :
    aptitudeFileComplete f s false e false = true := by
  cases f <;> cases s <;> cases e <;> simp_all [contestFileComplete, aptitudeFileComplete]

/-- Source: Portaria 202/2012 [anexo] art. 15 n.º 1, 2 (vigor 2025-04-10). Nota de candidatura (tenths, 0–200) = 0,5 Es + 0,5 P, rounded to tenths (half-up assumed). -/
def notaCandidatura (es p : Nat) : Nat := (es + p + 1) / 2

/-- Source: Portaria 202/2012 [anexo] art. 14 (vigor 2025-04-10). Selected: aptitude test ≥ 9,5 and nota ≥ the annual minimum fixed by the University. -/
def selected (es p annualMinimum : Nat) : Bool :=
  decide (95 ≤ p) && decide (annualMinimum ≤ notaCandidatura es p)

theorem nota_between (es p : Nat) :
    min es p ≤ notaCandidatura es p ∧ notaCandidatura es p ≤ max es p := by
  simp only [notaCandidatura]; omega

theorem nota_monotone (es es' p : Nat) (h : es ≤ es') : notaCandidatura es p ≤ notaCandidatura es' p := by
  simp only [notaCandidatura]; omega

/-- Source: Portaria 202/2012 [anexo] art. 21 n.º 2 (vigor 2025-04-10). Complaint within 15 days of the notification of results. -/
def complaintInTime (daysSinceNotification : Nat) : Bool := decide (daysSinceNotification ≤ 15)

/-- Source: Portaria 202/2012 [anexo] art. 21 n.º 4 (vigor 2025-04-10). The rector decides within 30 days of the submission. -/
def decisionInTime (daysSinceComplaint : Nat) : Bool := decide (daysSinceComplaint ≤ 30)

/-- Source: Portaria 202/2012 [anexo] art. 21 n.º 6 (vigor 2025-04-10). Upheld complaints add placements without removing anyone; additional vacancies open as needed. -/
def additionalVacancies (vacancies placed upheld : Nat) : Nat := placed + upheld - vacancies

theorem vacancies_suffice (v placed up : Nat) :
    placed + up ≤ v + additionalVacancies v placed up := by
  simp only [additionalVacancies]; omega

/-! ## Portaria 272/2013 — security equipment registry -/

/-- Source: Portaria 272/2013 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Registry valid for five years from issue, renewable for equal periods. -/
def registryLastDay (issue : Date) (renewals : Nat) : Date := addYearsD issue (5 * (renewals + 1))

/-- Source: Portaria 272/2013 [corpo] art. 9 n.º 2 d) (vigor 2015-04-14). Technical manager qualified: Order of Engineers / Technical Engineers, or at least 50 hours of training at a certified entity. -/
def managerQualified (orderQualification : Bool) (certifiedTrainingHours : Nat) : Bool :=
  orderQualification || decide (50 ≤ certifiedTrainingHours)

/-- Source: Portaria 272/2013 [corpo] art. 9 n.º 3 (vigor 2015-04-14). On renewal: update training of at least 50 hours, attended in the last three years, at a certified entity. -/
def renewalTrainingOk (hours : Nat) (attendedOn renewalRequest : Date) : Bool :=
  decide (50 ≤ hours) && decide (addYearsD attendedOn 3 ≥ renewalRequest)

/-- Source: Portaria 272/2013 [corpo] art. 9 n.º 1 (vigor 2015-04-14). Entity documents: a), b), d) when premises are not owned, e), f) and g) when applicable, h). -/
def entityFileComplete (commercialCert possessionTitle landRegistry ownsPremises noDebts
    insurance insuranceRequired habilitation habilitationRequired feePaid : Bool) : Bool :=
  commercialCert && possessionTitle && (ownsPremises || landRegistry) && noDebts &&
  (!insuranceRequired || insurance) && (!habilitationRequired || habilitation) && feePaid

/-- Source: Portaria 272/2013 [corpo] art. 12 (vigor 1900-01-01). Changes notified to the PSP within 10 working days. -/
def changeNotifiedInTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-- Publication date of Portaria 272/2013 (DR 159/2013 of 2013-08-20, as shown in the DB header). -/
def pub272 : Date := ⟨2013, 8, 20⟩

/-- Source: Portaria 272/2013 [corpo] art. 15 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce272 : Date := pub272.addDays 30

/-- Source: Portaria 272/2013 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Transitional accreditation: requested within three years of publication, by a person with minimum compulsory schooling and at least three years of experience in the art. 6 n.º 1 activities. -/
def transitionalAccreditation (requested : Date) (minSchooling : Bool) (experienceYears : Nat) : Bool :=
  decide (requested ≤ addYearsD pub272 3) && minSchooling && decide (3 ≤ experienceYears)

theorem entry_into_force_date : entryIntoForce272 = ⟨2013, 9, 19⟩ := by decide +kernel

/-- The transitional window closed on 2016-08-20, before the DB snapshot. -/
theorem transitional_window_closed (s : Bool) (e : Nat) :
    transitionalAccreditation snapshot s e = false := by
  have h : decide (snapshot ≤ addYearsD pub272 3) = false := by decide +kernel
  simp [transitionalAccreditation, h]

/-! ## Portaria 248/2013 anexo art. 4 — SINAVE log -/

/-- Source: Portaria 248/2013 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Every user operation is logged and the record kept for two years: still required on `t`. -/
def logMustBeKept (operation t : Date) : Bool := decide (t ≤ addYearsD operation 2)

end Law.Acts.Varios.P1944
