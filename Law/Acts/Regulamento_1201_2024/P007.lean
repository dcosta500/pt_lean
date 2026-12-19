import Law.Common

/-!
# Regulamento 1201/2024 — Odemira municipal building-plot sales regulation, batch 007

Regulamento n.º 1201/2024 (DR II série n.º 204/2024, 2024-10-21): sale of municipal plots for housing by
concurso por classificação (art. 3 n.º 1 a)), hasta pública (b)) or carta fechada (c)).

## Articles formalized ([corpo])
4 (age eligibility for the price reduction), 7 (weighted classification formula CF), 9 (provisional / definitive
list timeline), 10 (tax and price payment, deed within 90 days), 11 (licensing and construction deadlines),
13 (hasta pública: 20 % at once, 80 % before the deed, forfeiture, re-bidding), 16 (carta fechada: 20 % caução,
80 % before the deed), 18 (grounds of desistência), 19 (10-year inalienability, exceptions, cessation),
21 (resolution and reversion, 15 working days' prior notice).

## Modelling choices and readings
* Periods are given as counts measured by the caller from the trigger the article names (working days, calendar
  days or months as the text says); the working-day calendar itself is not modelled.
* Art. 9 n.º 3 and art. 10 n.º 3 / 13 n.º 7 / 16 n.º 4 say only "dias"; kept as a plain day count.
* Art. 4 n.º 2: "média de idades … igual ou inferior a 35" encoded exactly as `a + b ≤ 70` (whole years).
  The size of the reduction lies in another regulation (Regulamento de Taxas, Preços e Outras Receitas) and is
  not modelled; only the eligibility condition is.
* Art. 7: the criterion scores C1–C6 are inputs (their points table is missing, see below); CF is kept exact,
  scaled by 100 (`cfTimes100`).
* Art. 13 / 16: amounts in cents, the 20 % / 80 % shares kept exact with `Law.scaled` (10⁻⁵ cent).
* Art. 18 d) "não se apresente ou não apresente justificação aceitável para o incumprimento": main reading =
  absence counts unless justified (`desistenciaD`); the literal disjunctive reading (absence alone, even if
  justified) is `desistenciaDLiteral`; `art18d_readings_differ` gives the case where they part.
* Art. 19: "10 anos, contados da data da aquisição" = same calendar day ten years later (a 29 February start in
  a non-leap target year is not normalised). Judgment calls (Câmara acceptance, "justificação aceitável",
  "devidamente fundamentadas") are Bool inputs.

## Notes (not findings)
* Art. 7 n.º 3 ends with "em que: |": the points table for C1–C6 is not in the DB text; the weighting formula of
  n.º 2 is formalized, the scale of each criterion is not.
* Art. 13 n.º 6 and art. 16 n.º 3 say "após serem oficiados para o cumprimento do ponto 1", but the ofício for
  IS/IMT is in n.º 5 / n.º 2 respectively (copied from art. 10 n.º 2, where "ponto 1" is right). Drafting slip;
  the 30 working days are read as running from the IS/IMT ofício.
* Art. 21 n.º 1 a) speaks of "prazos de início e termino da construção, previstos nos n.os 1 e 2 do artigo 11.º";
  art. 11 n.º 2 is a deadline for submitting the licensing request, not for starting works. Read literally, missing
  the 8 (or 12) month licensing deadline is a ground for resolution (`resolution_on_licensing_miss_alone`);
  this matches the evident intent, so it is a note only.
* Art. 19 n.º 5 d) (cessation by lapse of the term) adds nothing to n.º 1 (`art19_cessation_d_redundant`).
* Art. 19 applies only to plots sold under art. 3 n.º 1 a) (concurso por classificação); plots sold by hasta
  pública or carta fechada carry no inalienability under this article (`art19_only_concurso`).
* Art. 4 n.º 2: in a couple, one spouse may be up to 40 years old; the 40-year cap only bites when the other
  spouse is under 30 (`couple_cap_binds_only_below_30`).

## Findings
None.

## Left out
Content of the Câmara deliberations (art. 4 n.º 1 base value), publicity duties (art. 9 n.º 2 edital, art. 19
n.º 6, art. 21 n.º 4 registration clauses), art. 21 n.º 3 (registry cancellation procedure), the amounts of IS / IMT.
-/

namespace Law.Acts.Regulamento_1201_2024.P007

open Law

/-! ## Art. 4 — reduction for young applicants -/

/-- An applicant for the art. 4 n.º 2 reduction: a single person or a married couple (ages in whole years). -/
inductive Applicant where
  | single (age : Nat)
  | couple (a b : Nat)
  deriving Repr, DecidableEq

/-- Source: Regulamento 1201/2024 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Eligibility for the price reduction:
young person ≤ 35, or couple with average age ≤ 35 and neither spouse over 40. -/
def youngReductionEligible : Applicant → Bool
  | .single age => decide (age ≤ 35)
  | .couple a b => decide (a + b ≤ 70) && decide (a ≤ 40) && decide (b ≤ 40)

/-- The 40-year cap on each spouse only excludes couples in which the other spouse is under 30: with an average
age ≤ 35, a spouse over 40 forces the other below 30. -/
theorem couple_cap_binds_only_below_30 (a b : Nat) (havg : a + b ≤ 70) (hold : a > 40) : b < 30 := by
  omega

/-- A 40-year-old married to a 30-year-old is eligible, while a single 36-year-old is not. -/
theorem couple_admits_older_member :
    youngReductionEligible (.couple 40 30) = true ∧ youngReductionEligible (.single 36) = false := by
  decide

/-! ## Art. 7 — classification formula -/

/-- Scores of a candidate in the six criteria (scale fixed by the missing points table). -/
structure Scores where
  c1 : Nat  -- naturalidade
  c2 : Nat  -- permanência no concelho
  c3 : Nat  -- tipo de ocupação habitacional
  c4 : Nat  -- composição do agregado
  c5 : Nat  -- rendimento do agregado
  c6 : Nat  -- idade / média de idades
  deriving Repr, DecidableEq

/-- Source: Regulamento 1201/2024 [corpo] art. 7 n.º 2 (vigor 1900-01-01). CF × 100 =
5·C1 + 20·C2 + 20·C3 + 20·C4 + 15·C5 + 20·C6 (weights in percent). -/
def cfTimes100 (s : Scores) : Nat :=
  5 * s.c1 + 20 * s.c2 + 20 * s.c3 + 20 * s.c4 + 15 * s.c5 + 20 * s.c6

/-- The weights add up to 100 %: a candidate with the same score `k` in every criterion gets CF = k. -/
theorem cf_weights_sum_100 (k : Nat) : cfTimes100 ⟨k, k, k, k, k, k⟩ = 100 * k := by
  simp only [cfTimes100]; omega

/-- CF never exceeds the highest criterion score. -/
theorem cf_bounded (s : Scores) (m : Nat) (h1 : s.c1 ≤ m) (h2 : s.c2 ≤ m) (h3 : s.c3 ≤ m) (h4 : s.c4 ≤ m)
    (h5 : s.c5 ≤ m) (h6 : s.c6 ≤ m) : cfTimes100 s ≤ 100 * m := by
  unfold cfTimes100; omega

/-- CF is monotone in every criterion. -/
theorem cf_monotone (s t : Scores) (h1 : s.c1 ≤ t.c1) (h2 : s.c2 ≤ t.c2) (h3 : s.c3 ≤ t.c3)
    (h4 : s.c4 ≤ t.c4) (h5 : s.c5 ≤ t.c5) (h6 : s.c6 ≤ t.c6) : cfTimes100 s ≤ cfTimes100 t := by
  unfold cfTimes100; omega

/-! ## Art. 9 — result of the concurso -/

/-- Measured periods of the art. 9 procedure. -/
structure Art9Timeline where
  bdCloseToProvisional : Nat   -- working days from closing of the concurso to the provisional list
  bdIntoDisplayOfClaim : Nat   -- working day of the 10-day display on which a claim was filed (1 = first)
  daysAnalysisOfClaims : Nat   -- days taken by the housing services to analyse the claims

/-- Source: Regulamento 1201/2024 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Provisional list within 30 working
days of the closing of the concurso. -/
def provisionalListTimely (t : Art9Timeline) : Bool := decide (t.bdCloseToProvisional ≤ 30)

/-- Source: Regulamento 1201/2024 [corpo] art. 9 n.º 2 (vigor 1900-01-01). A claim is in time if filed during the
10 working days of display of the edital. -/
def claimInTime (t : Art9Timeline) : Bool :=
  decide (1 ≤ t.bdIntoDisplayOfClaim) && decide (t.bdIntoDisplayOfClaim ≤ 10)

/-- Source: Regulamento 1201/2024 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Claims analysed within 15 days before
the Câmara approves the definitive list. -/
def claimsAnalysedTimely (t : Art9Timeline) : Bool := decide (t.daysAnalysisOfClaims ≤ 15)

/-! ## Art. 10 — payment and deed (concurso) -/

/-- Measured periods of the art. 10 procedure, all from the posting of the definitive list (edital) unless noted. -/
structure Art10Timeline where
  bdEditalToTaxLetter : Nat   -- working days from the edital to the IS/IMT ofício
  bdTaxLetterToPayment : Nat  -- working days from the ofício to payment of IS/IMT
  dayPricePaid : Nat          -- calendar day (from the edital) on which the full price was paid
  dayDeed : Nat               -- calendar day (from the edital) of the deed

/-- Source: Regulamento 1201/2024 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The services send the IS/IMT ofício
within 15 working days of the edital with the definitive list. -/
def art10TaxLetterTimely (t : Art10Timeline) : Bool := decide (t.bdEditalToTaxLetter ≤ 15)

/-- Source: Regulamento 1201/2024 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The candidate pays IS/IMT within 30
working days of the ofício (failure is desistência under art. 18 c)). -/
def art10TaxPaidTimely (t : Art10Timeline) : Bool := decide (t.bdTaxLetterToPayment ≤ 30)

/-- Source: Regulamento 1201/2024 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Full price paid by the day before the
deed, and the deed signed within 90 days of the edital. -/
def art10PriceAndDeedTimely (t : Art10Timeline) : Bool :=
  decide (t.dayPricePaid < t.dayDeed) && decide (t.dayDeed ≤ 90)

/-- Candidate side of art. 10: taxes and price paid in time. -/
def art10CandidateCompliant (t : Art10Timeline) : Bool :=
  art10TaxPaidTimely t && decide (t.dayPricePaid < t.dayDeed)

/-! ## Art. 11 — licensing and construction deadlines -/

/-- Source: Regulamento 1201/2024 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Licensing request due 8 months after
the deed; extendable once, by 4 months, on a reasoned request granted by the councillor for licensing. -/
def licensingDeadlineMonths (reasonedRequest extensionGranted : Bool) : Nat :=
  if reasonedRequest && extensionGranted then 8 + 4 else 8

/-- Source: Regulamento 1201/2024 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Works executed within 36 months of
the deed. -/
def constructionDeadlineMonths : Nat := 36

/-- Source: Regulamento 1201/2024 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Art. 11 deadlines met, given the
months from the deed to the licensing submission and to completion of works. -/
def art11Met (monthsToLicensingRequest monthsToWorksDone : Nat) (reasonedRequest extensionGranted : Bool) : Bool :=
  decide (monthsToLicensingRequest ≤ licensingDeadlineMonths reasonedRequest extensionGranted) &&
  decide (monthsToWorksDone ≤ constructionDeadlineMonths)

/-- Even extended, the licensing deadline leaves at least 24 months for the works. -/
theorem licensing_leaves_24_months (r g : Bool) :
    licensingDeadlineMonths r g + 24 ≤ constructionDeadlineMonths := by
  cases r <;> cases g <;> decide

/-- No extension without a reasoned request, however the decision is recorded. -/
theorem no_extension_without_request (g : Bool) : licensingDeadlineMonths false g = 8 := by
  cases g <;> rfl

/-! ## Art. 13 — hasta pública -/

/-- Source: Regulamento 1201/2024 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Immediate payment of 20 % of the
winning bid (exact, units of 10⁻⁵ cent). -/
def hastaImmediateShare (bid : Cents) : Int := scaled bid 20000

/-- Source: Regulamento 1201/2024 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Remaining 80 % due by the day before
the deed (exact, units of 10⁻⁵ cent). -/
def hastaRemainingShare (bid : Cents) : Int := scaled bid 80000

/-- The two instalments add up exactly to the bid. -/
theorem hasta_shares_sum (bid : Cents) :
    hastaImmediateShare bid + hastaRemainingShare bid = scaled bid 100000 := by
  unfold hastaImmediateShare hastaRemainingShare scaled; unfold Cents at *; omega

/-- Outcome of a lot at the hasta pública. -/
inductive HastaOutcome where
  | adjudicated              -- both payments made: the plot goes to the bidder
  | rebidFromPreviousBid     -- 20 % not paid at once: bidding resumes from the previous bid, bidder excluded
  | withdrawnForfeits20      -- 80 % not paid by the day before the deed: desistente, 20 % lost to the Município
  deriving Repr, DecidableEq

/-- Source: Regulamento 1201/2024 [corpo] art. 13 n.os 2-4 (vigor 1900-01-01). Effect of the two payments:
adjudication only after the 20 %; failing it, re-bidding without the defaulter; failing the 80 %, forfeiture of
the 20 %. -/
def hastaOutcome (paid20AtOnce paid80BeforeDeed : Bool) : HastaOutcome :=
  if !paid20AtOnce then .rebidFromPreviousBid
  else if paid80BeforeDeed then .adjudicated
  else .withdrawnForfeits20

/-- Amount kept by the Município on each outcome (10⁻⁵ cent): only the forfeiture case keeps money without a sale. -/
def hastaForfeited (bid : Cents) : HastaOutcome → Int
  | .withdrawnForfeits20 => hastaImmediateShare bid
  | _ => 0

/-- Measured periods of the art. 13 procedure. -/
structure Art13Timeline where
  bdAuctionToTaxLetter : Nat   -- working days from the hasta pública to the IS/IMT ofício
  bdTaxLetterToPayment : Nat   -- working days from that ofício to payment
  dayDeed : Nat                -- calendar days from the arrematação to the deed

/-- Source: Regulamento 1201/2024 [corpo] art. 13 n.os 5-7 (vigor 1900-01-01). IS/IMT ofício within 15 working
days of the auction, payment within 30 working days of it, deed within 90 days of the arrematação. -/
def art13TimelineMet (t : Art13Timeline) : Bool :=
  decide (t.bdAuctionToTaxLetter ≤ 15) && decide (t.bdTaxLetterToPayment ≤ 30) && decide (t.dayDeed ≤ 90)

/-! ## Art. 16 — carta fechada -/

/-- Source: Regulamento 1201/2024 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Caução of 20 % of the total price
paid by the highest bidder after the final list (exact, units of 10⁻⁵ cent). -/
def cartaCaucao (price : Cents) : Int := scaled price 20000

/-- Source: Regulamento 1201/2024 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Remaining 80 % paid by the day before
the deed (exact, units of 10⁻⁵ cent). -/
def cartaRemaining (price : Cents) : Int := scaled price 80000

/-- Measured periods of the art. 16 procedure. -/
structure Art16Timeline where
  bdCaucaoToTaxLetter : Nat    -- working days from payment of the caução to the IS/IMT ofício
  bdTaxLetterToPayment : Nat   -- working days from that ofício to payment
  dayRemainderPaid : Nat       -- calendar day (from the edital) the 80 % was paid
  dayDeed : Nat                -- calendar day (from the edital) of the deed

/-- Source: Regulamento 1201/2024 [corpo] art. 16 n.os 2-4 (vigor 1900-01-01). IS/IMT ofício within 15 working
days of the caução, payment within 30 working days, 80 % by the day before the deed, deed within 90 days of
the edital. -/
def art16TimelineMet (t : Art16Timeline) : Bool :=
  decide (t.bdCaucaoToTaxLetter ≤ 15) && decide (t.bdTaxLetterToPayment ≤ 30) &&
  decide (t.dayRemainderPaid < t.dayDeed) && decide (t.dayDeed ≤ 90)

/-- Hasta pública and carta fechada use the same 20 / 80 split. -/
theorem carta_matches_hasta (p : Cents) :
    cartaCaucao p = hastaImmediateShare p ∧ cartaRemaining p = hastaRemainingShare p := ⟨rfl, rfl⟩

/-! ## Art. 18 — desistência -/

/-- Facts relevant to art. 18. -/
structure Art18Facts where
  expressWithdrawal : Bool          -- a) express, unequivocal declaration
  askedForDocs : Bool               -- b) notified to clarify or produce documents
  bdWithoutAnswer : Nat             -- b) working days elapsed since that notification without answer
  missedPaymentDeadline : Bool      -- c) payment outside the fixed periods
  calledToDeed : Bool               -- d) duly called to the deed
  absentFromDeed : Bool             -- d) did not appear
  acceptableJustification : Bool    -- d) justification accepted as "aceitável"
  docsForDeedMissing : Bool         -- d) did not deliver the documents needed for the deed

/-- Source: Regulamento 1201/2024 [corpo] art. 18 d) (vigor 1900-01-01). Main reading: called to the deed and
absent without acceptable justification, or documents not delivered. -/
def desistenciaD (f : Art18Facts) : Bool :=
  f.calledToDeed && ((f.absentFromDeed && !f.acceptableJustification) || f.docsForDeedMissing)

/-- Source: Regulamento 1201/2024 [corpo] art. 18 d) (vigor 1900-01-01). Literal disjunctive reading: absence, or
no acceptable justification, or documents not delivered. -/
def desistenciaDLiteral (f : Art18Facts) : Bool :=
  f.calledToDeed && (f.absentFromDeed || !f.acceptableJustification || f.docsForDeedMissing)

/-- Source: Regulamento 1201/2024 [corpo] art. 18 (vigor 1900-01-01). Grounds a)-d) of desistência (d) on the
main reading); b) after 10 working days without answer. -/
def desistencia (f : Art18Facts) : Bool :=
  f.expressWithdrawal || (f.askedForDocs && decide (f.bdWithoutAnswer > 10)) ||
  f.missedPaymentDeadline || desistenciaD f

/-- The two readings of d) part when the candidate is called, is absent and gives an accepted justification:
desistência only on the literal reading. -/
theorem art18d_readings_differ :
    desistenciaD ⟨false, false, 0, false, true, true, true, false⟩ = false ∧
    desistenciaDLiteral ⟨false, false, 0, false, true, true, true, false⟩ = true := by decide

/-- The main reading is never stricter than the literal one. -/
theorem art18d_main_implies_literal (f : Art18Facts) :
    desistenciaD f = true → desistenciaDLiteral f = true := by
  cases f with
  | mk a b c d e g h i => cases e <;> cases g <;> cases h <;> cases i <;> simp [desistenciaD, desistenciaDLiteral]

/-! ## Art. 19 — inalienability -/

/-- Sale modality of art. 3 n.º 1. -/
inductive Modality where
  | concurso | hasta | cartaFechada
  deriving Repr, DecidableEq

/-- Grounds of cessation of art. 19 n.º 5 a)-c). -/
structure CessationFacts where
  deathOrPermanentInvalidity : Bool  -- a)
  taxEnforcementSale : Bool          -- b)
  judicialSaleForLotLoan : Bool      -- c) judicial enforcement of a debt incurred to buy the lot
  lotGivenAsSecurity : Bool          -- c) the lot was given as security for that credit
  otherLegalRegime : Bool            -- "salvo se outro regime decorrer de legislação aplicável"

/-- Ten years after a date (same calendar day). -/
def plusTenYears (d : Date) : Date := ⟨d.y + 10, d.m, d.d⟩

/-- Source: Regulamento 1201/2024 [corpo] art. 19 n.º 5 (vigor 1900-01-01). The ónus ceases on a)-c), or d) when
the 10-year term has run, unless another legal regime applies. -/
def onusCeased (c : CessationFacts) (acquired transfer : Date) : Bool :=
  !c.otherLegalRegime &&
  (c.deathOrPermanentInvalidity || c.taxEnforcementSale ||
   (c.judicialSaleForLotLoan && c.lotGivenAsSecurity) || decide (plusTenYears acquired ≤ transfer))

/-- Source: Regulamento 1201/2024 [corpo] art. 19 n.os 1-2 (vigor 1900-01-01). A transfer of a plot (or what is
built on it) is permitted: always for plots not sold by concurso; otherwise after 10 years from acquisition, on a
cessation ground, or within the household / first-degree family with Câmara acceptance. -/
def transferPermitted (m : Modality) (acquired transfer : Date) (c : CessationFacts)
    (familyTransfer camaraAccepts : Bool) : Bool :=
  m != .concurso || decide (plusTenYears acquired ≤ transfer) || onusCeased c acquired transfer ||
  (familyTransfer && camaraAccepts)

/-- Source: Regulamento 1201/2024 [corpo] art. 19 n.º 3 (vigor 1900-01-01). An early family transfer obliges
reimbursement of the financial or other benefits granted. -/
def mustReimburseBenefits (m : Modality) (acquired transfer : Date) (familyTransfer camaraAccepts : Bool) : Bool :=
  m == .concurso && decide (transfer < plusTenYears acquired) && familyTransfer && camaraAccepts

/-- Source: Regulamento 1201/2024 [corpo] art. 19 n.º 4 (vigor 1900-01-01). A mortgage to a credit institution to
buy or build on the plot is pre-authorised, and prevails over reversion. -/
def mortgagePermitted (toCreditInstitution forAcquisitionOrConstruction : Bool) : Bool :=
  toCreditInstitution && forAcquisitionOrConstruction

/-- Ground d) of n.º 5 is dead: after 10 years the transfer is already free under n.º 1. -/
theorem art19_cessation_d_redundant (m : Modality) (a t : Date) (c : CessationFacts) (f k : Bool)
    (h : plusTenYears a ≤ t) : transferPermitted m a t c f k = true := by
  simp [transferPermitted, h]

/-- Only plots sold by concurso por classificação are subject to the reserve. -/
theorem art19_only_concurso (m : Modality) (a t : Date) (c : CessationFacts) (f k : Bool)
    (h : m ≠ .concurso) : transferPermitted m a t c f k = true := by
  cases m <;> simp_all [transferPermitted]

/-! ## Art. 21 — resolution and reversion -/

/-- Source: Regulamento 1201/2024 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Grounds for resolution with reversion
and no compensation: art. 11 deadlines missed without an exception approved by the Câmara, or use of the plot for
other purposes. -/
def resolutionGround (monthsToLicensingRequest monthsToWorksDone : Nat) (reasonedRequest extensionGranted : Bool)
    (exceptionApproved otherUse : Bool) : Bool :=
  (!art11Met monthsToLicensingRequest monthsToWorksDone reasonedRequest extensionGranted && !exceptionApproved) ||
  otherUse

/-- Source: Regulamento 1201/2024 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Resolution is communicated by
registered letter with at least 15 working days' notice for the prior hearing. -/
def resolutionNoticeValid (registeredWithReceipt : Bool) (bdNotice : Nat) : Bool :=
  registeredWithReceipt && decide (15 ≤ bdNotice)

/-- Through the cross-reference to art. 11 n.º 2, missing the licensing deadline alone (9 months, no extension)
is a ground for resolution even when the works are completed well within 36 months. -/
theorem resolution_on_licensing_miss_alone :
    resolutionGround 9 20 false false false false = true := by decide

/-- An approved exception neutralises the deadline ground but never the change-of-use ground. -/
theorem exception_does_not_cover_other_use (l w : Nat) (r g : Bool) :
    resolutionGround l w r g true true = true ∧ resolutionGround l w r g true false = false := by
  simp [resolutionGround]

end Law.Acts.Regulamento_1201_2024.P007
