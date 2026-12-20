import Law.Common

/-!
# DL 176/1996: fixed book price regime, articles 1, 4, 4-A, 6, 9, 14, 18, 18-C (batch 007)

## Articles formalized
* 1 (definições): the dated definitions (livro de bibliófilo, esgotado e descatalogado, usado: "desde que tenham
  decorrido 24 meses"), reeditado vs republicado, retalhista.
* 4: retail price band 90 %–100 % of the fixed price, released below for books first edited/imported more than
  24 months ago; supplementary agreed services added on top (n.º 3); publisher acting as retailer (n.º 4).
* 4-A: prohibited promotions (immediate discount > 10 %, multiproduct promotions, deferred credit > 10 %),
  ban on non-pecuniary gifts with its two exceptions, and the two safe harbours of n.º 4.
* 6: minimum price for books distributed outside retail less than nine months after the first edition.
* 9: price changes take effect only if communicated at least 15 days in advance; retailer must apply them.
* 14: book fairs / markets (80 %–100 %), the 25-day annual cap (per entity, per establishment for multi-site
  retailers promoting a mercado, unlimited for fairs of representative bodies), the 90 % floor for non-sedentary
  sellers, and the 48-hour notice to IGAC.
* 18: which provisions are contraordenações económicas leves and under which number.
* 18-C: sanção pecuniária compulsória (daily 200 €–12 500 €, at most 30 days, cumulative caps 3 750 € / 40 000 €).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). "24 meses" after date `e` is the date `e` with the year
  plus 2 (`plus24m`); "nove meses" uses `addMonths`. Day-of-month overflow (e.g. 31 + 9 months) is kept as an
  ordering key only, which is all the comparisons need.
* "há mais de 24 meses" is `t > plus24m e`, "há menos de 24 meses" is `t < plus24m e`, "decorrido 24 meses"
  is `t ≥ plus24m e`.
* 4-A n.º 1 opens "Para efeitos do disposto no artigo anterior": we read al. a) and c) as applying only to books
  still inside the art. 4 n.º 1 band (not edited/imported more than 24 months ago); al. b) says so itself.
* 4-A n.º 1 b) ii)–iv) are modelled through their common test: the lowest effective price at which a new book
  can be obtained under the promotion (`multiproduct`). Al. b) i) is modelled literally on the bundle.
* Judgment facts (editorial offer under art. 2 n.º 2, regularity of trade, quality of a bibliophile edition,
  advertising mention, non-sedentary seller) are `Bool` inputs.
* 14 n.º 6: the 48 hours are counted on an hour clock given by the caller.
* 18: the RJCE (DL 9/2021) amounts are not restated; only the classification is encoded.

## Notes (not findings)
* Boundary day at exactly 24 months: 4 n.º 2 and 4-A n.º 1 b) use "há mais de 24 meses", 4-A n.º 2 and 14 n.º 1
  use "há menos de 24 meses", art. 1 h), i), l) use "decorrido 24 meses". On the single day `t = plus24m e`
  a book is neither released (art. 4 n.º 2) nor covered by the fair regime (art. 14 n.º 1), so at a fair it
  may be sold at 80 % the day before and only at 90 % that day (`fair_boundary_day`); the gift ban of 4-A n.º 2
  also does not apply that day (`gap_at_24_months`). A one-day drafting slip.
* 4 n.º 4 changes nothing: a publisher acting as retailer is a retalhista (art. 1 p)) and gets the same band
  (`publisher_same_as_retailer`).
* 4-A n.º 4 a) (free old book + discount ≤ 10 %) can fall literally inside 4-A n.º 1 b) i) (when the free
  book is worth enough); the express "não são proibidas" of n.º 4 resolves it as lex specialis
  (`safeHarbourA_inside_bundle_ban`), so the safe harbour is not dead.
* 6 protects only the first nine months; a correspondence seller who sells regularly is in any case a retalhista
  under art. 1 p) ("venda à distância") and bound by art. 4 until 24 months.

## Findings
* `singular_daily_ceiling_exceeds_cap`, `singular_cap_binds_by_day19`,
  `readings_differ_fixed_vs_increasing`: depends on the reading. Art. 18-C n.º 3 lets the daily
  amount go from «200 (euro) e 12 500 (euro)», for natural and legal persons alike. N.º 4 says that
  the amounts «podem ser variáveis para cada dia de incumprimento no sentido crescente, não podendo
  ultrapassar, cumulativamente», 30 days and «3 750 (euro), para as pessoas singulares».
  - n.º 4 limits only the increasing amounts: a fixed daily amount has no cap and no maximum period,
    so the milder fixed amount can cost more than any increasing schedule (60 days at 200 € are
    12 000 €);
  - n.º 4 limits every sanction, and the cap only cuts the total: a natural person reaches it on the
    first day with any daily amount above 3 750 €, and by day 19 even at the minimum. N.ºs 3 and 4
    can both be applied. No defect.

## Left out
* Art. 14 n.º 7 (IGAC keeps a list) and 18 n.º 5–6 (accessory sanctions, publicity: judgment) have no computable
  content beyond what is encoded.
-/

namespace Law.Acts.DL_176_1996.P007

open Law

/-! ## Dates -/

/-- Add `k` calendar months to a date (day kept as is; used only as an ordering key). -/
def addMonths (e : Date) (k : Nat) : Date :=
  let total := e.y * 12 + (e.m - 1) + k
  ⟨total / 12, total % 12 + 1, e.d⟩

/-- The date 24 months after `e`. -/
def plus24m (e : Date) : Date := ⟨e.y + 2, e.m, e.d⟩

/-- Source: DL 176/1996 [decreto] art. 4 n.º 2 (vigor 2022-02-07). "editados pela primeira vez ou importados há mais de 24 meses". -/
def olderThan24 (edition t : Date) : Bool := decide (plus24m edition < t)

/-- Source: DL 176/1996 [decreto] art. 4-A n.º 2 (vigor 2022-02-07). "editado ou importado há menos de 24 meses". -/
def youngerThan24 (edition t : Date) : Bool := decide (t < plus24m edition)

/-- Source: DL 176/1996 [decreto] art. 1 h) (vigor 2022-02-07). "desde que tenham decorrido 24 meses sobre a data de edição ou importação". -/
def elapsed24 (edition t : Date) : Bool := decide (plus24m edition ≤ t)

/-! ## Art. 1 — definitions -/

/-- Source: DL 176/1996 [decreto] art. 1 h) (vigor 2022-02-07). Livro de bibliófilo: limited, numbered, high quality, 24 months elapsed. -/
def isBibliophile (limitedEdition numbered highQuality : Bool) (edition t : Date) : Bool :=
  limitedEdition && numbered && highQuality && elapsed24 edition t

/-- Source: DL 176/1996 [decreto] art. 1 i) (vigor 2022-02-07). Livro esgotado e descatalogado. -/
def isOutOfPrint (availableInNetwork inLastCatalogue delistingNotifiedInWriting : Bool) (edition t : Date) : Bool :=
  !availableInNetwork && (!inLastCatalogue || delistingNotifiedInWriting) && elapsed24 edition t

/-- Source: DL 176/1996 [decreto] art. 1 l) (vigor 2022-02-07). Livro usado: already handled, 24 months elapsed. -/
def isUsed (handled : Bool) (edition t : Date) : Bool := handled && elapsed24 edition t

/-- Source: DL 176/1996 [decreto] art. 1 j) (vigor 2022-02-07). Reeditado: changed and subject to new legal deposit. -/
def isReedited (hasChanges requiresLegalDeposit : Bool) : Bool := hasChanges && requiresLegalDeposit

/-- Source: DL 176/1996 [decreto] art. 1 k) (vigor 2022-02-07). Republicado: published again without requiring a new ISBN. -/
def isRepublished (publishedAgain requiresNewISBN : Bool) : Bool := publishedAgain && !requiresNewISBN

/-- Source: DL 176/1996 [decreto] art. 1 p) (vigor 2022-02-07). Retalhista: regular retail sale to the public, whatever the channel, seat or main activity. -/
def isRetailer (regularRetailSales : Bool) : Bool := regularRetailSales

/-! ## Art. 4 — retail price band -/

/-- `s ≥ r` milli-percent of `p`. -/
def atLeastPct (s p : Cents) (r : Rate) : Bool := decide (scaled p r ≤ s * 100000)

/-- Source: DL 176/1996 [decreto] art. 4 n.º 1 (vigor 2022-02-07). Price between 90 % and 100 % of the fixed price. -/
def inBand90 (fixedPrice salePrice : Cents) : Bool :=
  atLeastPct salePrice fixedPrice 90000 && decide (salePrice ≤ fixedPrice)

/-- Source: DL 176/1996 [decreto] art. 4 n.º 1 (vigor 2022-02-07). Retail price allowed; n.º 2 lifts the lower bound (only) after 24 months; n.º 4 publisher-as-retailer same rule. -/
def art4Allowed (_sellerIsPublisher : Bool) (fixedPrice salePrice : Cents) (edition t : Date) : Bool :=
  decide (salePrice ≤ fixedPrice) &&
    (olderThan24 edition t || atLeastPct salePrice fixedPrice 90000)

/-- Source: DL 176/1996 [decreto] art. 4 n.º 3 (vigor 2022-02-07). Amount charged: effective book price plus agreed supplementary services (e.g. delivery). -/
def amountCharged (effectivePrice agreedServices : Cents) : Cents := effectivePrice + agreedServices

theorem publisher_same_as_retailer (p s : Cents) (e t : Date) :
    art4Allowed true p s e t = art4Allowed false p s e t := rfl

/-! ## Art. 4-A — promotions -/

/-- A promotion on books. `isNew` = not edited/imported more than 24 months ago. -/
inductive Promo where
  /-- 4-A n.º 1 a): immediate discount `d` on a book of fixed price `p`. -/
  | immediateDiscount (p d : Cents) (isNew : Bool)
  /-- 4-A n.º 1 b) i): bundle of books `(fixedPrice, isNew)` sold for one global price. -/
  | bundle (items : List (Cents × Bool)) (globalPrice : Cents)
  /-- 4-A n.º 1 b) ii)–iv): lowest effective price at which a new book of fixed price `p` can be obtained. -/
  | multiproduct (p lowestEffective : Cents)
  /-- 4-A n.º 1 c): credit/voucher/loyalty value `c` granted on buying a book of fixed price `p`. -/
  | deferredCredit (p c : Cents) (isNew : Bool)
  /-- 4-A n.º 2: non-pecuniary gift of value `v` with a book of price `p`, younger than 24 months or not. -/
  | gift (p v : Cents) (younger24 editorialOffer promoMaterial : Bool)

def sumPrices : List (Cents × Bool) → Cents
  | [] => 0
  | (p, _) :: xs => p + sumPrices xs

/-- Source: DL 176/1996 [decreto] art. 4-A n.º 1 (vigor 2022-02-07). Prohibited promotions (n.º 1 a)–c) and n.º 2 with its exceptions a) and b)). -/
def prohibited : Promo → Bool
  | .immediateDiscount p d isNew => isNew && decide (scaled p 10000 < d * 100000)
  | .bundle items g => items.any (fun x => x.2) && decide (g * 100000 < scaled (sumPrices items) 90000)
  | .multiproduct p eff => decide (eff * 100000 < scaled p 90000)
  | .deferredCredit p c isNew => isNew && decide (scaled p 10000 < c * 100000)
  | .gift p v younger editorial promoMat =>
      younger && !editorial && !(promoMat && decide (v * 100000 ≤ scaled p 10000))

/-- Source: DL 176/1996 [decreto] art. 4-A n.º 4 a) (vigor 2022-02-07). Safe harbour: free old book on buying a young one, plus discount ≤ 10 %. -/
def safeHarbourA (pNew discount : Cents) (giftIsOld boughtIsYoung : Bool) : Bool :=
  giftIsOld && boughtIsYoung && decide (discount * 100000 ≤ scaled pNew 10000)

/-- Source: DL 176/1996 [decreto] art. 4-A n.º 4 b) (vigor 2022-02-07). Safe harbour: free delivery of a young book plus discount ≤ 10 %. -/
def safeHarbourB (pNew discount : Cents) (boughtIsYoung : Bool) : Bool :=
  boughtIsYoung && decide (discount * 100000 ≤ scaled pNew 10000)

/-- "Pague um e leve dois" where the free book can be a new one: always prohibited (n.º 1 b) ii)). -/
theorem pay_one_take_two_new_prohibited (p : Cents) (hp : 0 < p) :
    prohibited (.multiproduct p 0) = true := by
  simp [prohibited, scaled]; unfold Cents at *; omega

/-- The 4-A n.º 4 a) safe harbour can fall literally inside the bundle ban of 4-A n.º 1 b) i) (new book 20 €
at 10 % off with a free 10 € old book: 18 € for 30 € of fixed prices): n.º 4 operates as an exception. -/
theorem safeHarbourA_inside_bundle_ban :
    safeHarbourA 2000 200 true true = true ∧
      prohibited (.bundle [(2000, true), (1000, false)] 1800) = true := by
  decide

/-- 4-A n.º 1 a) agrees with the art. 4 n.º 1 band: a discount is allowed iff the resulting price is ≥ 90 %. -/
theorem discount_matches_band (p d : Cents) :
    prohibited (.immediateDiscount p d true) = !atLeastPct (p - d) p 90000 := by
  simp only [prohibited, atLeastPct, scaled, Bool.true_and]
  by_cases h : p * 10000 < d * 100000
  · have : ¬ (p * 90000 ≤ (p - d) * 100000) := by unfold Cents at *; rw [Int.sub_mul]; omega
    simp [h, this]
  · have : p * 90000 ≤ (p - d) * 100000 := by unfold Cents at *; rw [Int.sub_mul]; omega
    simp [h, this]

/-! ## Art. 6 — sale outside retail -/

/-- Source: DL 176/1996 [decreto] art. 6 (vigor 1900-01-01). Book distributed by correspondence/subscription/non-retail less than nine months after first edition: price not below the art. 4 n.º 1 floor (90 %). -/
def art6Allowed (fixedPrice price : Cents) (firstEdition publication : Date) : Bool :=
  !decide (publication < addMonths firstEdition 9) || atLeastPct price fixedPrice 90000

/-! ## Art. 9 — price changes -/

/-- Source: DL 176/1996 [decreto] art. 9 n.º 1 (vigor 2015-10-16). A price change binds all retailers only if communicated to the sales network at least 15 days before its effective date. -/
def changeValid (communicated effective : Date) : Bool :=
  decide (communicated.addDays 15 ≤ effective)

/-- Source: DL 176/1996 [decreto] art. 9 n.º 2 (vigor 2015-10-16). Price the retailer must practise on date `t`. -/
def priceToApply (oldPrice newPrice : Cents) (communicated effective t : Date) : Cents :=
  if changeValid communicated effective && decide (effective ≤ t) then newPrice else oldPrice

/-- "sob pena de não produzirem quaisquer efeitos": a late communication never changes the price. -/
theorem late_change_no_effect (o n : Cents) (c e t : Date) (h : changeValid c e = false) :
    priceToApply o n c e t = o := by
  simp [priceToApply, h]

/-! ## Art. 14 — fairs and markets -/

/-- Kind of seller / initiative for art. 14. -/
structure FairSale where
  fixedPrice : Cents
  salePrice : Cents
  edition : Date
  date : Date
  /-- within a feira/festa/mercado do livro held in a predetermined period -/
  duringInitiative : Bool
  /-- cumulative days in the year for the counting unit (entity, or establishment under n.º 3), this one included -/
  cumulativeDays : Nat
  /-- fair promoted by bodies representing publishers and booksellers (n.º 5) -/
  representativeFair : Bool
  /-- advertising carries the mention of n.º 2 b) -/
  mentionInAds : Bool
  /-- non-sedentary or occasional retail (n.º 4) -/
  nonSedentary : Bool
  /-- hour of the IGAC communication and hour of start (n.º 6) -/
  commHour : Nat
  startHour : Nat

/-- Source: DL 176/1996 [decreto] art. 14 n.º 3 (vigor 2022-02-07). The 25-day count runs per establishment when a multi-site retailer promotes a mercado do livro, otherwise per entity. -/
def countPerEstablishment (isMercado retailerWithSeveralSites : Bool) : Bool :=
  isMercado && retailerWithSeveralSites

/-- Source: DL 176/1996 [decreto] art. 14 n.º 2 (vigor 2022-02-07). Conditions of the initiative: ≤ 25 cumulative days per year (unless n.º 5) and the advertising mention; n.º 6 notice ≥ 48 h. -/
def initiativeOk (f : FairSale) : Bool :=
  f.duringInitiative && (f.representativeFair || decide (f.cumulativeDays ≤ 25)) && f.mentionInAds &&
    decide (f.commHour + 48 ≤ f.startHour)

/-- Source: DL 176/1996 [decreto] art. 14 n.º 1 (vigor 2022-02-07). Sale price allowed for a book younger than 24 months: 80 %–100 % at a compliant initiative, 90 %–100 % for non-sedentary sellers (n.º 4) or otherwise (art. 4). -/
def fairAllowed (f : FairSale) : Bool :=
  if youngerThan24 f.edition f.date && initiativeOk f && !f.nonSedentary then
    atLeastPct f.salePrice f.fixedPrice 80000 && decide (f.salePrice ≤ f.fixedPrice)
  else art4Allowed false f.fixedPrice f.salePrice f.edition f.date

/-- Note: on the single day exactly 24 months after edition, an 85 % fair price is not allowed, though it
was the day before (art. 14 n.º 1) and is again the day after (art. 4 n.º 2). -/
theorem fair_boundary_day :
    let f : FairSale := ⟨10000, 8500, ⟨2024, 3, 10⟩, ⟨2026, 3, 9⟩, true, 10, false, true, false, 0, 48⟩
    fairAllowed f = true ∧ fairAllowed { f with date := ⟨2026, 3, 10⟩ } = false ∧
      fairAllowed { f with date := ⟨2026, 3, 11⟩ } = true := by
  decide +kernel

/-- Note: the day exactly 24 months after edition is neither "há mais" nor "há menos de 24 meses". -/
theorem gap_at_24_months (e : Date) :
    olderThan24 e (plus24m e) = false ∧ youngerThan24 e (plus24m e) = false ∧
      elapsed24 e (plus24m e) = true := by
  exact ⟨decide_eq_false (Nat.lt_irrefl (plus24m e).key), decide_eq_false (Nat.lt_irrefl (plus24m e).key),
    decide_eq_true (Nat.le_refl (plus24m e).key)⟩

/-! ## Art. 18 — contraordenações -/

/-- Provisions of the act referred to in art. 18. -/
inductive Provision where
  | art2 | art3 | art4 | art4A | art5n2 | art6 | art7n2 | art8n1 | art8n2 | art9
  | art10n1 | art10n2 | art10n3 | art11 | art13n1 | art13n2
  | art14n1 | art14n2 | art14n3 | art14n4 | art14n5 | art14n6 | art14n7 | art15n2
  deriving DecidableEq, Repr

/-- Severity class under the RJCE. -/
inductive Severity where | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 176/1996 [decreto] art. 18 n.º 1 (vigor 2022-02-07). Number of art. 18 under which a violation falls (n.º 3: "até ao limite legal aplicável"); `none` = not a contraordenação under art. 18. -/
def art18Number : Provision → Option Nat
  | .art2 | .art4 | .art4A | .art5n2 | .art8n1 | .art8n2 | .art11 | .art13n2
  | .art14n1 | .art14n2 | .art14n3 | .art14n4 | .art14n6 | .art15n2 => some 1
  | .art10n1 | .art10n2 | .art10n3 => some 2
  | .art3 | .art6 | .art7n2 | .art9 | .art13n1 => some 3
  | .art14n5 | .art14n7 => none

/-- Source: DL 176/1996 [decreto] art. 18 n.º 1 (vigor 2022-02-07). Every listed violation is a contraordenação económica leve; negligence punishable (n.º 4). -/
def art18Severity (p : Provision) : Option Severity := (art18Number p).map (fun _ => .leve)

/-! ## Art. 18-C — sanção pecuniária compulsória -/

/-- Source: DL 176/1996 [decreto] art. 18-C n.º 3 (vigor 2015-10-16). Daily amount between 200 € and 12 500 €. -/
def dailyOk (d : Cents) : Bool := decide (20000 ≤ d) && decide (d ≤ 1250000)

/-- Source: DL 176/1996 [decreto] art. 18-C n.º 4 a) (vigor 2015-10-16). Maximum period of 30 days. -/
def maxDays : Nat := 30

/-- Source: DL 176/1996 [decreto] art. 18-C n.º 4 b) (vigor 2015-10-16). Cumulative cap: 3 750 € natural persons, 40 000 € legal persons. -/
def cumulativeCap (naturalPerson : Bool) : Cents := if naturalPerson then 375000 else 4000000

def sumList : List Cents → Cents
  | [] => 0
  | x :: xs => x + sumList xs

/-- Source: DL 176/1996 [decreto] art. 18-C n.º 2 (vigor 2015-10-16). Amount due for the daily amounts of each day of non-compliance after the deadline, reading the n.º 4 limits as applying to every sanction. -/
def dueCapped (naturalPerson : Bool) (daily : List Cents) : Cents :=
  min (sumList (daily.take maxDays)) (cumulativeCap naturalPerson)

/-- Source: DL 176/1996 [decreto] art. 18-C n.º 4 (vigor 2015-10-16). Other literal reading: the limits bind only amounts "variáveis ... no sentido crescente"; a fixed amount is uncapped. -/
def dueVariableOnly (naturalPerson : Bool) (daily : List Cents) (increasing : Bool) : Cents :=
  if increasing then dueCapped naturalPerson daily else sumList daily

/-- Effect of the cap if n.º 4 limits every sanction: a single day at any daily amount above 3 750 €
already exceeds the cumulative cap of a natural person, which cuts the total. The two numbers are
not irreconcilable. -/
theorem singular_daily_ceiling_exceeds_cap :
    dailyOk 1250000 = true ∧ 1250000 > cumulativeCap true ∧
      ∀ d, dailyOk d = true → d > cumulativeCap true → dueCapped true [d] < d := by
  refine ⟨by decide, by decide, ?_⟩
  intro d _ h
  simp [dueCapped, sumList, maxDays, cumulativeCap] at *
  unfold Cents at *; omega

theorem sumList_lower (n : Nat) (l : List Cents) (hl : l.length = n)
    (h : ∀ x ∈ l, 20000 ≤ x) : 20000 * (n : Int) ≤ sumList l := by
  induction l generalizing n with
  | nil => simp at hl; subst hl; simp [sumList]
  | cons x xs ih =>
    simp at hl
    have hx := h x (by simp)
    have := ih (n - 1) (by omega) (fun y hy => h y (by simp [hy]))
    simp [sumList]
    have : ((n - 1 : Nat) : Int) = (n : Int) - 1 := by omega
    unfold Cents at *; omega

/-- Effect of the cap if n.º 4 limits every sanction: for a natural person, 19 days at lawful daily
amounts already exceed it, so any schedule of 19 to 30 lawful days yields exactly the cap and the
last days add nothing. -/
theorem singular_cap_binds_by_day19 (daily : List Cents) (hlen : 19 ≤ daily.length) (hlen' : daily.length ≤ 30)
    (hok : ∀ d ∈ daily, dailyOk d = true) :
    sumList daily > cumulativeCap true ∧ dueCapped true daily = cumulativeCap true := by
  have hlow : ∀ x ∈ daily, 20000 ≤ x := by
    intro x hx; have := hok x hx; simp [dailyOk] at this; exact this.1
  have hs := sumList_lower daily.length daily rfl hlow
  have htake : daily.take maxDays = daily := List.take_of_length_le (by simp [maxDays]; omega)
  have h19 : (19 : Int) ≤ (daily.length : Int) := by omega
  constructor
  · simp [cumulativeCap]; unfold Cents at *; omega
  · simp [dueCapped, htake, cumulativeCap]; unfold Cents at *; omega

/-- Legal persons: at the daily ceiling the 40 000 € cap is reached on day 4, far inside the 30 days. -/
theorem collective_cap_at_ceiling :
    dueCapped false [1250000, 1250000, 1250000] < cumulativeCap false ∧
      dueCapped false [1250000, 1250000, 1250000, 1250000] = cumulativeCap false := by
  decide

/-- Finding that depends on the reading: if n.º 4 limits only increasing schedules, 60 days at the
fixed minimum of 200 € cost a natural person 12 000 €, more than three times what any increasing
schedule can reach. No defect if n.º 4 limits every sanction. -/
theorem readings_differ_fixed_vs_increasing :
    dueVariableOnly true (List.replicate 60 20000) false = 1200000 ∧
      ∀ l : List Cents, dueVariableOnly true l true ≤ cumulativeCap true := by
  refine ⟨by decide, ?_⟩
  intro l; simp only [dueVariableOnly, dueCapped, if_true]; exact Int.min_le_right _ _

end Law.Acts.DL_176_1996.P007
