import Law.Common

/-!
# Varios batch 1959: sub23 transport pass, RCE military contracts, SCUT motorway tolls, energy-price indexation
# coimas, self-employed unemployment protection, ONGPD, Wage Guarantee Fund

## Articles formalized
* DL 203/2009 art. 2 (pass covers higher-education students up to 23 inclusive, scope of transport services),
  art. 3 (discount up to 23; Medicina / Arquitetura up to 24).
* DL 130/2010 art. 2 n.º 4-5 (QNQ level 5 for sargentos, 4 for praças within the maximum contract; RV/RC staff keep
  serving), art. 4 (18-year cap, training time excluded from the initial minimum period, prior RV/RC time counted,
  EMFAR art. 265 exception), art. 5 (maximum admission ages), art. 9 (automatic biennial renewal, 60-day notice or
  indemnity), art. 11 (special promotion conditions), art. 12 (rescission by the military).
* DL 111/2011 art. 4 (50 % / 75 % toll discounts, 20 km area of influence), art. 7 n.º 2-6, 9 (class-1 rule for
  certain light vehicles, class ratio caps 1,75 / 2,25 / 2,5, toll = tariff × length rounded to the hectometre + VAT,
  rounding to 0,05 €, reference tariff 0,06671 €), art. 8 n.º 2 (15-day notice of new tariffs).
* DL 75/2012 art. 4-A (negligence halves the frame, attempt punishable, proceeds 60 % State / 40 % ERSE).
* DL 12/2013 art. 6 (involuntary closure, 40 % turnover test), art. 9 (720 days in 48 months), art. 11 (65 % of R/360,
  30 days per month), art. 11-A (10 % increase), art. 12 (90-day application, prior job-centre registration),
  art. 13 (5-year retention of originals, domestic-violence declaration).
* DL 106/2013 art. 4 (national / regional / local scope), art. 21 (majority of those present, casting vote, secret
  ballot cases).
* DL 59/2015 [anexo] art. 2 (deductions, six-month reference period, top-up, one-year request period and its
  suspension).

## Modelling choices and readings
* Ages are completed years; "até aos 23 anos, inclusive" is `age ≤ 23`. DL 203/2009 art. 3 n.º 2 "até aos 24 anos"
  is read inclusively (`age ≤ 24`); the exclusive reading would make n.º 2 a no-op (`sub23_exclusive_reading_noop`).
* Day-count deadlines are calendar days on day numbers (trigger day excluded); months and years are counted on
  month indices. DL 12/2013 art. 12 says "dias consecutivos" explicitly.
* DL 130/2010 art. 5: when several alíneas apply (e.g. a doctor who is also "mestre"), the most favourable limit is
  taken (`maxAdmissionAge`); the text gives no priority rule. `maxAdmissionAge_bounds` shows it always lies in
  [24, 35].
* DL 130/2010 art. 9 / 12: pay per day of missing notice is an input (`dailyPay`); "remuneração percebida" (art. 9)
  is total pay received, "remuneração base" (art. 12 n.º 3) is base pay only.
* DL 130/2010 art. 12 during the experimental period uses art. 8 n.º 2 (read from the DB): free unilateral rescission.
  The art. 12 n.º 1 indemnity is fixed by despacho: a parameter.
* DL 111/2011 art. 7: tariffs in µ€ per km; length in metres rounded to the nearest hectometre (half up); VAT in
  milli-percent; the final toll rounded to the nearest 5 cents, half up (the text says only "mais próximo"). The
  class table of n.º 1 and the update formula of art. 8 n.º 1 are "ver documento original" (left out).
* DL 75/2012 art. 4-A: the coima frame of Lei 9/2013 (not in this batch) is a parameter; "especialmente atenuada"
  (n.º 3) is left to the general regime.
* DL 12/2013 art. 6 n.º 2: a) and b) are joined by no conjunction. Both readings (cumulative / alternative) are
  encoded and differ (`turnover_readings_differ`).
* DL 12/2013 art. 11: amounts are kept exact as numerators (daily amount = R × 65 % / 360).
* DL 106/2013 art. 21: "maioria de votos dos titulares presentes" is encoded on both readings (majority of votes cast
  vs majority of members present); they differ when there are abstentions (`ongpd_majority_readings_differ`).
* DL 59/2015 art. 2 n.º 5: the art. 3 n.º 1 ceiling is a parameter; only the top-up rule is encoded.

## Findings
1. DL 130/2010 art. 9 n.º 1 vs art. 12 n.º 2-3: a military who leaves at the end of a renewal period without the
   60 days' notice owes «a remuneração percebida correspondente ao período de pré-aviso em falta», while one who,
   after the initial contract, rescinds at the same moment under art. 12 n.º 2 owes only «remuneração base» for the
   same missing days. Since art. 12 n.º 2 allows rescission at any time after the initial contract, the military can
   always choose the cheaper route, so the art. 9 indemnity never binds the military when supplements are paid.
   `rescission_cheaper_than_nonrenewal`, `rescission_strictly_cheaper`. Depends on reading "remuneração percebida" as
   total pay received (base plus supplements), wider than "remuneração base".

## Notes (not findings)
* DL 203/2009 art. 2 n.º 1 says the pass covers students "até aos 23 anos" while art. 3 n.º 2 extends the discount to
  24 for Medicina / Arquitetura; art. 2 does not say "only", so no conflict.
* DL 130/2010 art. 2 n.º 4 promises QNQ level 5 / 4 to sargentos / praças, exactly the levels art. 11 n.º 3 a) / 4 a)
  require for the top promotion (`qualification_offer_matches_promotion`); the top rank is reachable after 10 years
  in every category, within the 18-year cap (`top_rank_years`, `top_rank_within_cap`).
* DL 130/2010 art. 4 n.º 2: "período inicial mínimo de duração do contrato" is not defined in this article.
* DL 106/2013 art. 4: an ONGPD can satisfy both n.º 2 and n.º 3 (no priority stated), and one with fewer than 25
  associates that is neither national nor regional has no scope (`ongpd_scope_overlap`, `ongpd_scope_gap`). The
  latter reads as a minimum for being an ONGPD, not as a gap.
* DL 12/2013 art. 11-A n.º 4 repeats n.º 1 (10 % each); harmless.

## Left out
Competence and procedure (DL 203/2009 art. 3 n.º 3-5; DL 130/2010 art. 2 n.º 1-3, 6; art. 5 n.º 2-3; DL 111/2011
art. 4 n.º 3-5, art. 7 n.º 7-8, 10-11; DL 75/2012 art. 4-A n.º 4; DL 12/2013 art. 12 n.º 2, art. 13 n.º 1-2;
DL 59/2015 art. 2 n.º 3, 7).
-/

namespace Law.Acts.Varios.P1959

open Law

/-! ## DL 203/2009 — passe sub23@superior.tp -/

/-- Source: DL 203/2009 [corpo] art. 2 n.º 2 (vigor 2018-01-01). The pass applies to collective passenger transport
authorised or concessioned by central / regional administration, and to municipal services only if the municipality
adheres. -/
def sub23ServiceCovered (centralOrRegional municipal municipalityAdhered : Bool) : Bool :=
  centralOrRegional || (municipal && municipalityAdhered)

/-- Source: DL 203/2009 [corpo] art. 2 n.º 1 (vigor 2018-01-01). Base scope: higher-education students up to 23 years
inclusive, of any higher-education institution in the country. -/
def sub23BaseEligible (higherEdStudent : Bool) (age : Nat) : Bool :=
  higherEdStudent && age ≤ 23

/-- Source: DL 203/2009 [corpo] art. 3 n.º 1 e 2 (vigor 2018-01-01). Discount on monthly passes: students up to 23
inclusive; those enrolled in Medicina or Arquitetura up to 24 (read inclusively). -/
def sub23DiscountEligible (higherEdStudent medOrArch : Bool) (age : Nat) : Bool :=
  higherEdStudent && (age ≤ 23 || (medOrArch && age ≤ 24))

/-- The exclusive reading of "até aos 24 anos" (until the 24th birthday, i.e. `age < 24`). -/
def sub23DiscountExclusive (higherEdStudent medOrArch : Bool) (age : Nat) : Bool :=
  higherEdStudent && (age ≤ 23 || (medOrArch && age < 24))

/-- On the exclusive reading, n.º 2 adds nobody: eligibility coincides with the base rule. -/
theorem sub23_exclusive_reading_noop (s m : Bool) (age : Nat) :
    sub23DiscountExclusive s m age = sub23BaseEligible s age := by
  unfold sub23DiscountExclusive sub23BaseEligible
  cases s <;> cases m <;> simp <;> omega

/-- On the inclusive reading, exactly 24-year-old Medicina / Arquitetura students are added. -/
theorem sub23_extension_exact (s m : Bool) (age : Nat) :
    sub23DiscountEligible s m age = true ∧ sub23BaseEligible s age = false ↔
      s = true ∧ m = true ∧ age = 24 := by
  unfold sub23DiscountEligible sub23BaseEligible
  cases s <;> cases m <;> simp <;> omega

/-! ## DL 130/2010 — regime de contrato especial (RCE) -/

inductive Category | oficiais | sargentos | pracas
  deriving DecidableEq, Repr

/-- Source: DL 130/2010 [corpo] art. 2 n.º 4 (vigor 2018-10-12). Within the maximum contract duration, sargentos and
praças in RCE must be offered QNQ level 5 and level 4 respectively (none stated for oficiais). -/
def qnqOffered : Category → Option Nat
  | .oficiais => none
  | .sargentos => some 5
  | .pracas => some 4

/-- Source: DL 130/2010 [corpo] art. 2 n.º 5 (vigor 2018-10-12). RV/RC military in the designated functional
situations who do not want, or do not qualify for, RCE keep serving in that class until the end of their RV/RC. -/
def keepsRvRcClass (inDesignatedSituation choosesRce qualifiesRce : Bool) : Bool :=
  inDesignatedSituation && !(choosesRce && qualifiesRce)

/-- 18 years, in months. -/
def rceCapMonths : Nat := 18 * 12

/-- Source: DL 130/2010 [corpo] art. 4 n.º 1, 3 e 4 (vigor 2018-10-12). RCE lasts at most 18 years; total time in the
ranks (prior RV and RC included) may not exceed 18 years, save the special cases of EMFAR art. 265. -/
def rceDurationLawful (rceMonths priorRvRcMonths : Nat) (emfar265Case : Bool) : Bool :=
  rceMonths ≤ rceCapMonths && (emfar265Case || rceMonths + priorRvRcMonths ≤ rceCapMonths)

/-- Source: DL 130/2010 [corpo] art. 4 n.º 2 (vigor 2018-10-12). Training time directly related to the functional
area and indispensable qualifications does not count toward the initial minimum period. -/
def countsTowardInitialMinimum (servedMonths qualifyingTrainingMonths : Nat) : Nat :=
  servedMonths - qualifyingTrainingMonths

/-- Source: DL 130/2010 [corpo] art. 4 n.º 5 (vigor 2018-10-12). The CEM fixes the initial and maximum contract
durations within the 18-year limit of n.º 1. -/
def cemDurationsLawful (initialMonths maxMonths : Nat) : Bool :=
  initialMonths ≤ maxMonths && maxMonths ≤ rceCapMonths

/-- Prior RV/RC time eats into the RCE: without the EMFAR exception, RCE ≤ 18 years − prior time. -/
theorem prior_service_reduces_rce (r p : Nat) (h : rceDurationLawful r p false = true) :
    r ≤ rceCapMonths - p := by
  unfold rceDurationLawful at h; simp at h; omega

/-- Applicant profile for DL 130/2010 art. 5 n.º 1. -/
structure Applicant where
  medUnsupervised : Bool   -- a) mestrado integrado em Medicina, habilitado para medicina não tutelada
  licOrMestre : Bool       -- b) licenciado or mestre
  chaplain : Bool          -- c) capelão indicated by the religious entity
  medSpecialist : Bool     -- d) Medicina with grau de especialista
  reserveOrActive : Bool   -- f) from the reserva de disponibilidade or in efetividade de serviço
  deriving DecidableEq, Repr

/-- Source: DL 130/2010 [corpo] art. 5 n.º 1 (vigor 2018-10-12). Maximum admission age: 30 (a), 27 (b), 34 (c),
34 (d), 24 for the rest (e), 35 (f); when several apply, the most favourable is taken. -/
def maxAdmissionAge (a : Applicant) : Nat :=
  let l := [ (a.medUnsupervised, 30), (a.licOrMestre, 27), (a.chaplain, 34), (a.medSpecialist, 34),
             (a.reserveOrActive, 35) ]
  l.foldl (fun acc p => if p.1 then max acc p.2 else acc) 24

/-- Source: DL 130/2010 [corpo] art. 5 n.º 1 (vigor 2018-10-12). Age condition of admission (completed years). -/
def ageAdmissible (a : Applicant) (age : Nat) : Bool := age ≤ maxAdmissionAge a

/-- Source: DL 130/2010 [corpo] art. 5 n.º 4 (vigor 2018-10-12). Tie-break: an applicant in service or from the
reserva de disponibilidade is preferred over one from the reserva de recrutamento when classifications are equal. -/
def preferred (aInServiceOrReserve bFromRecruitment : Bool) (scoreA scoreB : Nat) : Bool :=
  scoreA > scoreB || (scoreA = scoreB && aInServiceOrReserve && bFromRecruitment)

theorem maxAdmissionAge_bounds (a : Applicant) :
    24 ≤ maxAdmissionAge a ∧ maxAdmissionAge a ≤ 35 := by
  rcases a with ⟨a1, a2, a3, a4, a5⟩
  cases a1 <;> cases a2 <;> cases a3 <;> cases a4 <;> cases a5 <;> decide

/-- Alínea f) dominates every other alínea. -/
theorem reserve_dominates (a : Applicant) (h : a.reserveOrActive = true) : maxAdmissionAge a = 35 := by
  rcases a with ⟨a1, a2, a3, a4, a5⟩
  simp at h; subst h
  cases a1 <;> cases a2 <;> cases a3 <;> cases a4 <;> decide

/-- Required notice for non-renewal or rescission (days). -/
def rceNoticeDays : Nat := 60

/-- Source: DL 130/2010 [corpo] art. 9 n.º 1 (vigor 2018-10-12). Contract end after `k` automatic biennial renewals
(months from the start), capped at the maximum duration defined for the contract. -/
def endAfterRenewals (initialMonths maxMonths k : Nat) : Nat :=
  min maxMonths (initialMonths + 24 * k)

/-- Source: DL 130/2010 [corpo] art. 9 n.º 1 (vigor 2018-10-12). Indemnity owed by the party that does not renew
without 60 days' written notice: the pay received ("remuneração percebida") for the missing notice days. -/
def nonRenewalIndemnity (noticeDays dailyPayReceived : Nat) : Nat :=
  (rceNoticeDays - noticeDays) * dailyPayReceived

/-- Phase of the contract at the moment the military rescinds. -/
inductive RescissionPhase | experimental | beforeInitialEnd | afterInitialEnd
  deriving DecidableEq, Repr

/-- Source: DL 130/2010 [corpo] art. 8 n.º 2 (vigor 2018-10-12). During the experimental period either party may
rescind freely and unilaterally. -/
def experimentalRescissionFree : Bool := true

/-- Source: DL 130/2010 [corpo] art. 12 n.º 1 a 3 (vigor 2018-10-12). Indemnity owed to the State by a military who
rescinds: none in the experimental period (art. 8 n.º 2); the amount fixed by despacho (`despachoAmount`) after the
experimental period and before the end of the initial contract; afterwards, base pay for the missing part of the
60-day notice. -/
def rescissionIndemnity (ph : RescissionPhase) (despachoAmount noticeDays dailyBasePay : Nat) : Nat :=
  match ph with
  | .experimental => if experimentalRescissionFree then 0 else despachoAmount
  | .beforeInitialEnd => despachoAmount
  | .afterInitialEnd => (rceNoticeDays - noticeDays) * dailyBasePay

/-- Source: DL 130/2010 [corpo] art. 12 n.º 4 (vigor 2018-10-12). The rescission takes no effect while the military
is on campaign, in forces outside units, embarked in naval or air units at sea or in flight, or on temporary mission
abroad. -/
def rescissionTakesEffect (campaign outsideUnits embarkedUnderway missionAbroad : Bool) : Bool :=
  !(campaign || outsideUnits || embarkedUnderway || missionAbroad)

/-- Finding 1: after the initial contract, rescinding (art. 12) never costs more than not renewing (art. 9) with the
same missing notice, because base pay ≤ pay received. -/
theorem rescission_cheaper_than_nonrenewal (notice base received d : Nat) (h : base ≤ received) :
    rescissionIndemnity .afterInitialEnd d notice base ≤ nonRenewalIndemnity notice received := by
  unfold rescissionIndemnity nonRenewalIndemnity
  exact Nat.mul_le_mul_left _ h

/-- ... and is strictly cheaper whenever notice is missing and supplements are paid. -/
theorem rescission_strictly_cheaper (notice base received d : Nat) (h : base < received)
    (hn : notice < rceNoticeDays) :
    rescissionIndemnity .afterInitialEnd d notice base < nonRenewalIndemnity notice received := by
  unfold rescissionIndemnity nonRenewalIndemnity
  exact Nat.mul_lt_mul_of_pos_left h (by omega)

/-- Position in the three-step ladder of a category: `c` (lowest promotion) to `a` (top). -/
inductive Step | c | b | a
  deriving DecidableEq, Repr

/-- Source: DL 130/2010 [corpo] art. 11 n.º 2 a 4 (vigor 2018-10-12). Years in the lower rank required: a) 6, b) 3,
c) 1, identical for oficiais, sargentos and praças. -/
def yearsInRank : Category → Step → Nat
  | _, .a => 6
  | _, .b => 3
  | _, .c => 1

/-- Source: DL 130/2010 [corpo] art. 11 n.º 3 a) e 4 a) (vigor 2018-10-12). QNQ level additionally required: level 5
for primeiro-sargento, level 4 for cabo / cabo-de-secção; none otherwise. -/
def qnqRequired : Category → Step → Option Nat
  | .sargentos, .a => some 5
  | .pracas, .a => some 4
  | _, _ => none

/-- Source: DL 130/2010 [corpo] art. 11 n.º 5 e 6 (vigor 2018-10-12). Promotions under alínea a) are by seniority
within the CEM quota; the others by diuturnidade. -/
def bySeniorityWithQuota : Step → Bool
  | .a => true
  | _ => false

/-- Source: DL 130/2010 [corpo] art. 11 n.º 1 a 6 (vigor 2018-10-12). Special promotion condition met (general
conditions of the permanent staff are a separate input). -/
def promotionEligible (cat : Category) (s : Step) (years : Nat) (qnq : Nat) (generalOk withinQuota : Bool) : Bool :=
  generalOk && years ≥ yearsInRank cat s &&
    (match qnqRequired cat s with | some l => qnq ≥ l | none => true) &&
    (!bySeniorityWithQuota s || withinQuota)

theorem qualification_offer_matches_promotion :
    ∀ cat, qnqRequired cat .a = qnqOffered cat := by
  intro cat; cases cat <;> rfl

/-- Cumulative years from the entry rank to the top rank: 10 in every category. -/
theorem top_rank_years (cat : Category) :
    yearsInRank cat .c + yearsInRank cat .b + yearsInRank cat .a = 10 := by
  cases cat <;> rfl

theorem top_rank_within_cap (cat : Category) :
    (yearsInRank cat .c + yearsInRank cat .b + yearsInRank cat .a) * 12 ≤ rceCapMonths := by
  cases cat <;> decide

/-! ## DL 111/2011 — portagens -/

/-- Source: DL 111/2011 [decreto] art. 4 n.º 2 (vigor 2021-01-01). A municipality is in the area of influence when
any part of its NUTS III lies less than 20 km from the motorway sections. -/
def inAreaOfInfluence (minDistanceMetres : Nat) : Bool := minDistanceMetres < 20000

/-- Source: DL 111/2011 [decreto] art. 4 n.º 1 (vigor 2021-01-01). Toll per transaction for a qualifying user
(residence / seat proven, n.º 3-4): 50 % discount, 75 % for electric and non-polluting vehicles. Exact value in
hundredths of a cent. -/
def discountedToll (tollCents : Nat) (qualifies electric : Bool) : Nat :=
  if !qualifies then tollCents * 100
  else if electric then tollCents * 25 else tollCents * 50

theorem electric_pays_half_of_discounted (t : Nat) :
    discountedToll t true true * 2 = discountedToll t true false := by
  unfold discountedToll; simp; omega

/-- Source: DL 111/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Light passenger / mixed vehicles with two axles,
2300 kg < gross weight ≤ 3500 kg, ≥ 5 seats, height over the first axle in [1,10 m, 1,30 m[, without permanent or
engageable 4WD, pay class 1 if enrolled in electronic toll collection and the requirements are proven. -/
def payClass1Special (axles grossKg seats heightCm : Nat) (fourWD electronic proven : Bool) : Bool :=
  axles = 2 && 2300 < grossKg && grossKg ≤ 3500 && seats ≥ 5 && 110 ≤ heightCm && heightCm < 130 &&
    !fourWD && electronic && proven

/-- Source: DL 111/2011 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Tariffs of classes 2, 3, 4 may not exceed 1,75,
2,25 and 2,5 times the class-1 tariff. -/
def classRatiosLawful (t1 t2 t3 t4 : Nat) : Bool :=
  100 * t2 ≤ 175 * t1 && 100 * t3 ≤ 225 * t1 && 100 * t4 ≤ 250 * t1

/-- Source: DL 111/2011 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Reference class-1 tariff, December 2006, excluding
VAT: 0,06671 € per km, in µ€. -/
def referenceTariffMicroEuroPerKm : Nat := 66710

/-- Source: DL 111/2011 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Length rounded to the hectometre (half up). -/
def roundToHm (metres : Nat) : Nat := (metres + 50) / 100

/-- Source: DL 111/2011 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Toll before rounding: tariff (µ€/km) × length in
hm, plus VAT (milli-percent); result in units of 10⁻⁶ € × 10⁻¹ × 10⁻⁵ (exact numerator). -/
def tollExact (tariffMicroPerKm metres vatMilliPct : Nat) : Nat :=
  tariffMicroPerKm * roundToHm metres * (100000 + vatMilliPct)

/-- Source: DL 111/2011 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Toll rounded to the nearest multiple of 0,05 €
(in cents; half up). One cent is 10⁴ µ€ ⇒ 10⁵ · 10⁵ exact units; 5 cents = 5 · 10¹⁰ units. -/
def tollRoundedCents (tariffMicroPerKm metres vatMilliPct : Nat) : Nat :=
  (tollExact tariffMicroPerKm metres vatMilliPct + 25000000000) / 50000000000 * 5

/-- Source: DL 111/2011 [decreto] art. 7 n.º 9 (vigor 1900-01-01). One toll per transaction; transactions forming
one coherent trip are charged as one aggregated toll. -/
def tollsCharged (transactions : Nat) (oneCoherentTrip : Bool) : Nat :=
  if oneCoherentTrip && transactions > 0 then 1 else transactions

/-- The rounded toll is a multiple of 5 cents and within 2,5 cents of the exact amount. -/
theorem toll_rounding_bound (t m v : Nat) :
    tollRoundedCents t m v % 5 = 0 ∧
    tollRoundedCents t m v * 10000000000 ≤ tollExact t m v + 25000000000 ∧
    tollExact t m v < tollRoundedCents t m v * 10000000000 + 25000000000 := by
  unfold tollRoundedCents
  generalize tollExact t m v = x
  omega

/-- Source: DL 111/2011 [decreto] art. 8 n.º 2 (vigor 1900-01-01). EP must communicate new tariffs to the collecting
entities at least 15 days before they take effect (day numbers). -/
def tariffNoticeTimely (communicationDay effectiveDay : Nat) : Bool := communicationDay + 15 ≤ effectiveDay

/-! ## DL 75/2012 -/

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 75/2012 [corpo] art. 4-A n.º 1 a 3 (vigor 1900-01-01). Light energy-sector contraordenação for
indexing free-market prices to the transitional tariff; frame `light` taken from Lei 9/2013 (parameter). Negligence
halves both limits; attempt is punishable (with special mitigation, not encoded). -/
def frame75 (light : Frame) (negligent : Bool) : Frame :=
  if negligent then ⟨light.lo / 2, light.hi / 2⟩ else light

/-- Source: DL 75/2012 [corpo] art. 4-A n.º 5 (vigor 1900-01-01). Proceeds: 60 % State, 40 % ERSE. -/
def proceeds75 (amount : Nat) : Nat × Nat := (amount * 60 / 100, amount - amount * 60 / 100)

theorem proceeds75_total (x : Nat) : (proceeds75 x).1 + (proceeds75 x).2 = x := by
  unfold proceeds75; simp; omega

/-! ## DL 12/2013 — subsídio por cessação de atividade profissional -/

/-- Source: DL 12/2013 [corpo] art. 6 n.º 2 a) (vigor 2018-07-01). Turnover fell by at least 40 % over the two years
before the relevant year (`before` → `after`). -/
def turnoverDrop40 (before after : Nat) : Bool := after * 100 ≤ before * 60

/-- Source: DL 12/2013 [corpo] art. 6 n.º 2 (vigor 2018-07-01). Significant reduction, cumulative reading (a and b). -/
def significantReductionCum (before after : Nat) (negativeResults : Bool) : Bool :=
  turnoverDrop40 before after && negativeResults

/-- Source: DL 12/2013 [corpo] art. 6 n.º 2 (vigor 2018-07-01). Significant reduction, alternative reading (a or b). -/
def significantReductionAlt (before after : Nat) (negativeResults : Bool) : Bool :=
  turnoverDrop40 before after || negativeResults

theorem turnover_readings_differ :
    significantReductionCum 100 50 false = false ∧ significantReductionAlt 100 50 false = true := by decide

/-- Inputs for DL 12/2013 art. 6 n.º 1. -/
structure Closure where
  significantReduction : Bool      -- a) (computed with one reading of n.º 2) …
  vatCessation : Bool              -- … that leads to closure / cessation for VAT purposes
  insolvencyCessationOrClosure : Bool -- b) insolvency judgment with managers' cessation or total closure
  insolvencyCulpable : Bool        -- n.º 3: qualified culpable through managers' wilful / grossly negligent conduct
  supervenientImpossibility : Bool -- c) / n.º 4
  forceMajeure : Bool              -- d)
  establishmentClosed : Bool       -- n.º 5: establishment open to the public closed while receiving
  licenceLostRequired : Bool       -- e) loss of a required licence …
  licenceLossOwnFault : Bool       -- … due to own breach, infraction or offence

/-- Source: DL 12/2013 [corpo] art. 6 n.º 1, 3, 4 e 5 (vigor 2018-07-01). Involuntary closure / cessation. -/
def involuntary (c : Closure) : Bool :=
  (c.significantReduction && c.vatCessation) ||
  (c.insolvencyCessationOrClosure && !c.insolvencyCulpable) ||
  c.supervenientImpossibility ||
  (c.forceMajeure && c.establishmentClosed) ||
  (c.licenceLostRequired && !c.licenceLossOwnFault)

/-- Source: DL 12/2013 [corpo] art. 9 n.º 1 e 2 (vigor 2018-07-01). Qualifying period: 720 days of activity with
registered pay in the 48 months before cessation; days in the employee and self-employed regimes may be added when
necessary. Inputs are days registered in the window. -/
def guaranteePeriodMet (ownDays otherRegimeDays : Nat) : Bool := ownDays + otherRegimeDays ≥ 720

/-- Source: DL 12/2013 [corpo] art. 9 n.º 1 (vigor 2018-07-01). A registration month counts iff it lies in the 48
months immediately before the month of cessation (month indices). -/
def inWindow48 (cessationMonth month : Nat) : Bool := month < cessationMonth && cessationMonth ≤ month + 48

/-- Source: DL 12/2013 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Months whose pay forms R: the 12 calendar months
preceding the 2nd month before the month of cessation (month indices). -/
def inReferenceMonths (cessationMonth month : Nat) : Bool :=
  month + 2 < cessationMonth && cessationMonth ≤ month + 14

/-- Source: DL 12/2013 [corpo] art. 11 n.º 1 e 2 (vigor 1900-01-01). Daily amount = 65 % × R/360; exact numerator
over 360 × 100 000 (R in cents, rate in milli-percent). -/
def dailyBenefitNum (R : Nat) : Nat := R * 65000

/-- Source: DL 12/2013 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Monthly amount = 30 days × daily amount (same
denominator). -/
def monthlyBenefitNum (R : Nat) : Nat := 30 * dailyBenefitNum R

/-- The monthly benefit equals 65 % of the average monthly reference pay R/12. -/
theorem monthly_is_65pct_of_R_over_12 (R : Nat) :
    monthlyBenefitNum R * 12 = (R * 65000) * 360 := by
  unfold monthlyBenefitNum dailyBenefitNum; omega

/-- Benefits listed in DL 12/2013 art. 11-A n.º 1. -/
inductive Benefit | none | desemprego | cessacaoAtividade | cessacaoAtividadeProfissional | socialDesemprego
  deriving DecidableEq, Repr

def listedBenefit : Benefit → Bool
  | .desemprego | .cessacaoAtividade | .cessacaoAtividadeProfissional => true
  | _ => false

/-- Source: DL 12/2013 [corpo] art. 11-A n.º 1 a 3, 5 e 7 (vigor 2021-12-17). The beneficiary (who holds the
subsídio por cessação de atividade profissional) gets the 10 % increase iff applied for and proven, children or
equivalents are dependent, and: the sole parent of a monoparental household; or the spouse / partner holds a listed
benefit; or the spouse is unemployed (registered at the employment service) without benefit; or the spouse moved from
subsídio de desemprego to the subsequent subsídio social de desemprego, or exhausted a listed benefit and stays
unemployed without benefit (n.º 5). -/
def increaseDue (applied dependentChildren monoparental : Bool) (spouse : Benefit)
    (spouseRegisteredUnemployed spouseMovedFromListed : Bool) : Bool :=
  applied && dependentChildren &&
    (monoparental || listedBenefit spouse ||
     (spouse == .none && spouseRegisteredUnemployed) ||
     (spouseMovedFromListed && (spouse == .socialDesemprego || (spouse == .none && spouseRegisteredUnemployed))))

/-- Source: DL 12/2013 [corpo] art. 11-A n.º 1 e 4 (vigor 2021-12-17). Increased daily amount: +10 % (numerator over
the same denominator as `dailyBenefitNum`, scaled by 100). -/
def increasedDailyNum (R : Nat) (due : Bool) : Nat :=
  if due then dailyBenefitNum R * 110 else dailyBenefitNum R * 100

/-- With the increase, the daily amount is 71,5 % of R/360. -/
theorem increased_is_71_5pct (R : Nat) : increasedDailyNum R true = R * 71500 * 100 := by
  unfold increasedDailyNum dailyBenefitNum; simp; omega

/-- Source: DL 12/2013 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Application within 90 consecutive days of the
closure / cessation, preceded by registration for employment at the job centre (day numbers). -/
def applicationTimely (closureDay registrationDay applicationDay : Nat) : Bool :=
  closureDay ≤ applicationDay && applicationDay ≤ closureDay + 90 && registrationDay ≤ applicationDay

/-- Source: DL 12/2013 [corpo] art. 13 n.º 3 (vigor 2023-12-01). Originals of the evidence must be kept for five
years (years after submission). -/
def mustStillKeepOriginals (submissionYear currentYear : Nat) : Bool := currentYear < submissionYear + 5

/-- Source: DL 12/2013 [corpo] art. 13 n.º 1 e 4 (vigor 2023-12-01). The application is complete iff it carries proof
of involuntariness and its date, and, in the situation of art. 7 n.º 3, the domestic-violence status declaration. -/
def applicationComplete (proofInvoluntary art7n3Case dvDeclaration : Bool) : Bool :=
  proofInvoluntary && (!art7n3Case || dvDeclaration)

/-! ## DL 106/2013 — ONGPD -/

structure Ongpd where
  statutesNational : Bool
  acceptsAnyResident : Bool
  districtsWithParticipants : Nat
  continentalDistrictsActive : Nat
  seatInRA : Bool
  associates : Nat
  deriving DecidableEq, Repr

/-- Source: DL 106/2013 [corpo] art. 4 n.º 2 (vigor 1900-01-01). National scope: national statutes, accept residents
anywhere, and participants resident in at least one third of the districts (`totalDistricts` a parameter). -/
def isNational (totalDistricts : Nat) (o : Ongpd) : Bool :=
  o.statutesNational && o.acceptsAnyResident && 3 * o.districtsWithParticipants ≥ totalDistricts

/-- Source: DL 106/2013 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Regional scope: activity in ≥ 3 continental
districts or seat in an autonomous region, and ≥ 150 associates. -/
def isRegional (o : Ongpd) : Bool :=
  (o.continentalDistrictsActive ≥ 3 || o.seatInRA) && o.associates ≥ 150

/-- Source: DL 106/2013 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Local scope: neither national nor regional, with at
least 25 associates. -/
def isLocal (totalDistricts : Nat) (o : Ongpd) : Bool :=
  !isNational totalDistricts o && !isRegional o && o.associates ≥ 25

theorem ongpd_scope_overlap : ∃ o, isNational 18 o = true ∧ isRegional o = true :=
  ⟨⟨true, true, 6, 3, false, 150⟩, by decide⟩

theorem ongpd_scope_gap :
    ∃ o, isNational 18 o = false ∧ isRegional o = false ∧ isLocal 18 o = false :=
  ⟨⟨false, true, 1, 1, false, 24⟩, by decide⟩

/-- Source: DL 106/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Default rule, reading A: majority of the votes cast
by members present; on a tie the chair's casting vote decides. -/
def ongpdPassesVotesCast (yes no : Nat) (chairYes : Bool) : Bool :=
  yes > no || (yes == no && chairYes)

/-- Source: DL 106/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Reading B: majority of the members present
(abstentions count against); on an exact tie the chair's casting vote decides. -/
def ongpdPassesPresent (yes present : Nat) (chairYes : Bool) : Bool :=
  2 * yes > present || (2 * yes == present && chairYes)

theorem ongpd_majority_readings_differ :
    ongpdPassesVotesCast 3 2 false = true ∧ ongpdPassesPresent 3 7 false = false := by decide

/-- Source: DL 106/2013 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Secret ballot is compulsory for elections of the
governing bodies, matters concerning members personally, and other cases set by the statutes. -/
def secretBallotRequired (election personalMatter statutesRequire : Bool) : Bool :=
  election || personalMatter || statutesRequire

/-! ## DL 59/2015 [anexo] — Fundo de Garantia Salarial -/

/-- Source: DL 59/2015 [anexo] art. 2 n.º 2 (vigor 2019-01-01). Amount paid to the worker: covered credits minus the
worker's social-security contributions and IRS withholding (which the Fund pays to the authorities, n.º 3). -/
def netToWorker (credits ssContrib irsWithholding : Nat) : Nat := credits - ssContrib - irsWithholding

/-- Source: DL 59/2015 [anexo] art. 2 n.º 4 (vigor 2019-01-01). A credit is in the reference period iff it fell due
in the six months before the insolvency action / PER / RERE filing (month indices). -/
def inReferencePeriod (filingMonth dueMonth : Nat) : Bool := dueMonth < filingMonth && filingMonth ≤ dueMonth + 6

/-- Source: DL 59/2015 [anexo] art. 2 n.º 5 (vigor 2019-01-01). Top-up: if credits due in the reference period are
below the art. 3 n.º 1 ceiling (parameter), credits due after the period are paid up to the ceiling. -/
def topUp (ceiling inPeriod laterCredits : Nat) : Nat :=
  if inPeriod < ceiling then min laterCredits (ceiling - inPeriod) else 0

theorem topUp_never_exceeds_ceiling (c i l : Nat) (h : i < c) : i + topUp c i l ≤ c := by
  unfold topUp; simp [h]; omega

/-- Source: DL 59/2015 [anexo] art. 2 n.º 8 e 9 (vigor 2019-01-01). Request deadline (day numbers): one year (`yearDays`)
counted from the day after the contract ended, extended by the suspension running from the filing (if within the
period) until 30 days after the decision. -/
def requestDeadline (cessationDay yearDays : Nat) (filingDay decisionDay : Option Nat) : Nat :=
  match filingDay, decisionDay with
  | some f, some d =>
    if f ≤ cessationDay + 1 + yearDays ∧ f ≤ d + 30 then cessationDay + 1 + yearDays + (d + 30 - f)
    else cessationDay + 1 + yearDays
  | _, _ => cessationDay + 1 + yearDays

/-- Source: DL 59/2015 [anexo] art. 2 n.º 8 (vigor 2019-01-01). The Fund pays only if requested within the period. -/
def requestTimely (cessationDay yearDays requestDay : Nat) (filingDay decisionDay : Option Nat) : Bool :=
  requestDay ≤ requestDeadline cessationDay yearDays filingDay decisionDay

theorem suspension_only_extends (c y : Nat) (f d : Option Nat) :
    c + 1 + y ≤ requestDeadline c y f d := by
  unfold requestDeadline
  split <;> (try split) <;> omega

end Law.Acts.Varios.P1959
