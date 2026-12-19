import Law.Common

/-!
# Varios batch 1909: Portarias 202/2011, 311-D/2011, 58/2015, 25/2017, 173-A/2018, 202/2019

## Articles formalized
* Portaria 202/2011 art. 9: quarterly split of the fees for "inexistência de conta ou saldo" / "desbloqueio de
  saldos" (25 % banks, 50 % IGFEJ, 25 % Câmara dos Solicitadores), the per-bank formula `(VC x 25 %) x ID/TID`,
  and the payment date (last business day of the third month of the quarter).
* Portaria 311-D/2011 arts. 2, 3, 6, 7, 8 (with the capitation rule of art. 4, read from the DB): economic
  insufficiency for exemption from taxas moderadoras (monthly income <= 1,5 IAS), the income components (including
  5 % of the VPT of non-permanent-home property), the authorisation requirement, the 30 September caducity, the
  24-month ban, the AT communication, and the 2012 transitional presumption.
* Portaria 58/2015 arts. 4, 9, 17, 18, 20, 21: 5-year silvo-environmental commitments (+ up to 3 years), riparian
  gallery eligibility (0,1 ha, 25 m, 5-12 m), alteration within 15 business days, extinction without restitution,
  total restitution (eligibility breach / 2 consecutive years without payment request), transition of 2011 commitments.
* Portaria 25/2017 arts. 2, 6, 9, 13, 16, 17: definitions with thresholds (povoamento florestal, sistema
  agroflorestal densities, área agrupada, entidade gestora 10 years), the 10-year and 5-year premiums, who receives
  which premium, the payment exclusion and its first-annuity exception, force majeure, total restitution
  (3 consecutive years without payment request).
* Portaria 173-A/2018 arts. 5, 6, 7, 8, 10: CCDR opinion (15 business days), loan request by 30 Nov 2018 and DGAL
  forwarding (5 business days), loan terms (20 years, 2-year grace, sovereign cost + 15 bp, semiannual), FAM
  deadlines (5 business days each), credit line of 10 000 000 EUR and the rateio trigger.
* Portaria 202/2019 art. 2: scope and duration (until 31 Dec 2022) of the PET deposit incentive system.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Common`). Divisions floor (the texts do not say how to round).
* Business-day deadlines take the number of business days already elapsed as an input (holidays are outside the
  texts); the 202/2011 payment date takes a business-day calendar as a parameter.
* Judgment facts ("parte significativa", "devidamente justificado e aceite", "bom estado de conservação",
  "não previsível") are `Bool` inputs. "Nomeadamente"/"designadamente" lists are open: an extra `Bool` input
  `otherForceMajeure` carries the unlisted cases.
* 311-D/2011 art. 2 n.º 2 + art. 4: "capitação correspondente ao número de sujeitos passivos" is read as dividing the
  household's monthly income by the number of sujeitos passivos (1 or 2). Dependants do not enter the divisor, so a
  single parent with children is tested like a single person (`dependants_do_not_count`); this is the text's choice,
  not an inconsistency.
* 311-D/2011 art. 7 n.º 3 ("excede ou não ... uma vez e meia o IAS") agrees with art. 2 n.º 1 ("igual ou inferior"):
  `art7_agrees_art2` shows equality counts as insufficiency in both.
* 311-D/2011 art. 6 n.º 5: "24 meses" is computed as the same day two years later (29 Feb maps to 29 Feb of a
  non-leap year, which the `Date` order still places correctly between 28 Feb and 1 Mar).
* 58/2015 art. 4 n.º 3 is read as: commitment years are calendar years starting in the candidacy year.
* 25/2017 art. 2 k): "nem seja inferior a 80 árvores por ha, no caso de ... pinheiro manso, e 150 árvores por ha, no
  caso das restantes espécies" is read as a lower bound of 150 for the other species (upper bound 250 for all).
* 173-A/2018 art. 7: the 2-year "período de carência" is read as grace on capital only, so capital is repaid in
  `2 x (duration - 2)` semiannual instalments (at most 36); interest is paid semiannually from the start. 15 basis
  points = 150 milli-percent.
* 173-A/2018 art. 10 n.º 2: the rateio criteria are the FAM's; only the trigger (requests above the cap) and the
  constraint that approved loans fit under the cap are encoded.

## Notes (not findings)
* 58/2015 art. 18 n.º 2 b) uses incapacity "superior a três meses", 25/2017 art. 16 n.º 2 b) "superior a seis meses";
  58/2015 art. 18 n.º 3 allows a late force-majeure communication if justified and accepted, 25/2017 art. 16 n.º 3
  does not; 58/2015 art. 20 n.º 2 b) restitutes after 2 consecutive years without a payment request, 25/2017 art. 17
  n.º 2 b) after 3. Different regimes (different PDR 2020 operations); compared in `incapacity_four_months`,
  `late_communication_differs`, `two_missed_years_differ`.
* 58/2015 art. 21 n.º 2 states the consequence only of the missing PU 2015 payment request; the consequence of a
  reduction above 10 % is left implicit (the regime simply does not apply). Encoded as non-application.
* 25/2017 art. 13 n.º 2 refers to "n.º 6 do artigo anterior" (art. 12, not in this batch): a `Bool` input.
* 202/2011 art. 9 n.º 2 d) is revoked; the remaining shares still exhaust 100 % (`shares_exhaust`), so nothing is
  left unallocated.
* 311-D/2011 art. 8 is a spent 2012 transitional rule; encoded anyway with its dates.

## Findings
None.

## Left out
Procedural content without decidable conditions: the request form (311-D/2011 art. 6 n.º 1), where complaints go
(art. 7 n.º 5), ICNF identification in iSIP (58/2015 art. 9 n.º 2, kept as a `Bool`), IFAP payment calendar
(25/2017 art. 13 n.º 1), remissions to EU regulations and to the separate penalties diploma (58/2015 art. 20 n.º 1, 3,
4; 25/2017 art. 17 n.º 1, 3-5), pure-text definitions of 25/2017 art. 2 (b, d-i, l, m), geographic criteria of
202/2019 art. 2 n.º 3 (kept as a `Bool`).
-/

namespace Law.Acts.Varios.P1909

open Law

theorem add_div_le' (a b n : Nat) : a / n + b / n ≤ (a + b) / n := by
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; simp
  · apply (Nat.le_div_iff_mul_le h).2
    have h1 := Nat.div_mul_le_self a n
    have h2 := Nat.div_mul_le_self b n
    rw [Nat.add_mul]; omega

/-- Lexicographic order of (month, day) within a year. -/
def mdLe (m1 d1 m2 d2 : Nat) : Bool := m1 < m2 || (m1 == m2 && d1 ≤ d2)

/-! ## Portaria 202/2011 art. 9 -/

/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 2 a) (vigor 2013-09-01). Share of deposit-taking institutions: 25 %. -/
def shareBanks : Rate := 25000
/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 2 b) (vigor 2013-09-01). Share of IGFEJ, I. P.: 50 %. -/
def shareIGFEJ : Rate := 50000
/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 2 c) (vigor 2013-09-01). Share of the Câmara dos Solicitadores: 25 %. -/
def shareCamara : Rate := 25000

/-- After the revocation of n.º 2 d) the three remaining shares still exhaust the quarter's collection. -/
theorem shares_exhaust : shareBanks + shareIGFEJ + shareCamara = 100000 := by decide

/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 3 (vigor 2013-09-01). Amount due to one institution:
`(VC x 25 %) x ID/TID` (VC cents collected in the quarter, ID its informations/unblockings, TID the quarter's total);
nothing when TID = 0. Floored to the cent. -/
def bankPayment (vc id tid : Nat) : Nat :=
  if tid = 0 then 0 else vc * 25 * id / (100 * tid)

/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 2 a) (vigor 2013-09-01). The banks' pool of the quarter, floored. -/
def bankPool (vc : Nat) : Nat := vc * 25 / 100

/-- An institution with all the quarter's operations receives the whole bank pool. -/
theorem sole_bank_gets_pool (vc tid : Nat) (h : 0 < tid) : bankPayment vc tid tid = bankPool vc := by
  unfold bankPayment bankPool
  rw [if_neg (by omega), Nat.mul_comm 100 tid]
  rw [← Nat.div_div_eq_div_mul, Nat.mul_div_cancel _ h]

/-- Two institutions sharing the quarter's operations never receive more than the bank pool (floors only lose). -/
theorem two_banks_within_pool (vc a b : Nat) (h : 0 < a + b) :
    bankPayment vc a (a + b) + bankPayment vc b (a + b) ≤ bankPool vc := by
  have := add_div_le' (vc * 25 * a) (vc * 25 * b) (100 * (a + b))
  have e : vc * 25 * a + vc * 25 * b = vc * 25 * (a + b) := by rw [Nat.mul_add]
  rw [e] at this
  have := sole_bank_gets_pool vc (a + b) h
  unfold bankPayment at *
  rw [if_neg (by omega)] at *
  rw [if_neg (by omega)]
  omega

/-- Source: Portaria 202/2011 [corpo] art. 9 n.º 1 (vigor 2013-09-01). Payment day: the last business day of the
third month of the quarter `q` (1-4) of year `y`, given a business-day calendar; `none` if the month has none. -/
def paymentDay (isBusinessDay : Date → Bool) (y q : Nat) : Option Date :=
  let m := 3 * q
  let days := (List.range (Date.daysInMonth y m)).reverse.map (fun i => (⟨y, m, i + 1⟩ : Date))
  days.find? isBusinessDay

/-- With weekends only as non-business days, the first-quarter payment of 2024 falls on Friday 29 March. -/
example : paymentDay (fun t => decide (t.weekday < 5)) 2024 1 = some ⟨2024, 3, 29⟩ := by decide

/-! ## Portaria 311-D/2011 arts. 2, 3, 4, 6, 7, 8 -/

/-- Source: Portaria 311-D/2011 [corpo] art. 3 n.º 2 (vigor 2015-09-18). Annual gross income components (cents). -/
structure IncomeComponents where
  dependentWork : Nat        -- a) gross
  businessProfit : Nat       -- b) profits
  capital : Nat              -- c) gross, englobados or not
  rentalNet : Nat            -- d) net rents
  vptOtherProperty : Nat     -- d) VPT at 31 Dec of property other than the permanent home
  capitalGains : Nat         -- e) gross
  pensions : Nat             -- f) gross
  continuedBenefits : Nat    -- g) continued social benefits, already net of the excluded family/disability/eventual ones
  housingSupport : Nat       -- h) regular housing support

/-- Source: Portaria 311-D/2011 [corpo] art. 3 n.º 2 d) (vigor 2015-09-18). Annual income: sum of the components,
plus 5 % of the VPT of property other than the permanent home (floored). -/
def annualIncome (c : IncomeComponents) : Nat :=
  c.dependentWork + c.businessProfit + c.capital + c.rentalNet + c.vptOtherProperty * 5 / 100 +
  c.capitalGains + c.pensions + c.continuedBenefits + c.housingSupport

/-- Source: Portaria 311-D/2011 [corpo] art. 4 (vigor 1900-01-01). Capitation: divisor is the number of sujeitos
passivos directing the household (art. 13 CIRS), i.e. 1 or 2. -/
def capitationDivisor (sujeitosPassivos : Nat) : Nat := max 1 sujeitosPassivos

/-- Source: Portaria 311-D/2011 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Average monthly income: annual income / 12,
then by the capitation rule. -/
def monthlyIncome (annual sujeitosPassivos : Nat) : Nat := annual / 12 / capitationDivisor sujeitosPassivos

/-- Source: Portaria 311-D/2011 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Insufficiency: monthly income <= 1,5 IAS;
n.º 5: impossible to assess for reasons imputable to the user means no recognition. -/
def insufficient (ias annual sujeitosPassivos : Nat) (assessable imputableToUser : Bool) : Bool :=
  if !assessable && imputableToUser then false
  else decide (2 * monthlyIncome annual sujeitosPassivos ≤ 3 * ias)

/-- Source: Portaria 311-D/2011 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Incomes are assessed on 30 September of
year `y`, with reference to the previous civil year. -/
def assessment (y : Nat) : Date × Nat := (⟨y, 9, 30⟩, y - 1)

/-- Source: Portaria 311-D/2011 [corpo] art. 7 n.º 3 (vigor 2015-09-18). AT tells the Ministry whether the monthly
income exceeds 1,5 IAS; n.º 4: if it cannot be assessed, AT says the user must go to the tax office (`none`). -/
def atCommunication (ias : Nat) (monthly : Option Nat) : Option Bool :=
  monthly.map (fun m => decide (2 * m > 3 * ias))

/-- Art. 7 n.º 3 and art. 2 n.º 1 agree, including at exactly 1,5 IAS. -/
theorem art7_agrees_art2 (ias annual sp : Nat) :
    atCommunication ias (some (monthlyIncome annual sp)) = some (!insufficient ias annual sp true false) := by
  simp only [atCommunication, insufficient, Option.map_some]
  by_cases h : 2 * monthlyIncome annual sp ≤ 3 * ias <;> simp [h] <;> omega

/-- Only sujeitos passivos divide the income: dependants do not change the test. -/
theorem dependants_do_not_count (ias annual : Nat) :
    insufficient ias annual 1 true false = decide (2 * (annual / 12) ≤ 3 * ias) := by
  simp [insufficient, monthlyIncome, capitationDivisor]

/-- A couple of two sujeitos passivos with the same combined income passes whenever a single person would. -/
theorem couple_test_weaker (ias annual : Nat) (h : insufficient ias annual 1 true false = true) :
    insufficient ias annual 2 true false = true := by
  simp [insufficient, monthlyIncome, capitationDivisor] at *
  have : annual / 12 / 2 ≤ annual / 12 := Nat.div_le_self _ _
  omega

/-- Source: Portaria 311-D/2011 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The procedure proceeds only with the user's
free, express and unequivocal authorisation for AT. -/
def procedureProceeds (authorisation : Bool) : Bool := authorisation

/-- Source: Portaria 311-D/2011 [corpo] art. 6 n.º 3 (vigor 1900-01-01). A recognition granted on `g` lapses on the
next 30 September (renewed automatically after the art. 7 verification). -/
def lapseDate (g : Date) : Date :=
  if mdLe g.m g.d 9 30 then ⟨g.y, 9, 30⟩ else ⟨g.y + 1, 9, 30⟩

/-- The lapse date always coincides with an art. 2 n.º 4 assessment date, so renewal uses fresh data. -/
theorem lapse_is_assessment (g : Date) : ∃ y, lapseDate g = (assessment y).1 := by
  unfold lapseDate assessment
  split
  · exact ⟨g.y, rfl⟩
  · exact ⟨g.y + 1, rfl⟩

/-- Source: Portaria 311-D/2011 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Valid at `t` (without renewal). -/
def recognitionValid (g t : Date) : Bool := decide (g ≤ t) && decide (t ≤ lapseDate g)

/-- Source: Portaria 311-D/2011 [corpo] art. 6 n.º 4 (vigor 1900-01-01). A new request is due when the request data
change or do not match the tax return. -/
def newRequestDue (dataChanged mismatchWithTaxReturn : Bool) : Bool := dataChanged || mismatchWithTaxReturn

/-- Source: Portaria 311-D/2011 [corpo] art. 6 n.º 5 (vigor 1900-01-01). After undue benefits imputable to the user,
exemption cannot be granted for 24 months from the Ministry's knowledge `k`. -/
def exemptionBarred (k t : Date) : Bool := decide (k ≤ t) && decide (t < (⟨k.y + 2, k.m, k.d⟩ : Date))

/-- Source: Portaria 311-D/2011 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Notification deadline for users registered
as exempt in the RNU on 31 Dec 2011. -/
def transitionNotificationDeadline : Date := ⟨2012, 2, 29⟩

/-- Source: Portaria 311-D/2011 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Presumed exempt at `t` (until 15 Apr 2012)
if registered exempt on 31 Dec 2011 and the request was filed on `r` between 29 Feb and 31 Mar 2012. -/
def presumedExempt (registered2011 : Bool) (r t : Date) : Bool :=
  registered2011 && decide ((⟨2012, 2, 29⟩ : Date) ≤ r) && decide (r ≤ (⟨2012, 3, 31⟩ : Date)) &&
  decide (t ≤ (⟨2012, 4, 15⟩ : Date))

/-- Source: Portaria 311-D/2011 [corpo] art. 8 n.º 4 (vigor 1900-01-01). If insufficiency is not recognised, fees are
owed for care received from 1 Jan 2012 (n.º 3: the presumption is kept only on recognition under art. 6). -/
def feesOwed (recognised : Bool) (careDate : Date) : Bool :=
  !recognised && decide ((⟨2012, 1, 1⟩ : Date) ≤ careDate)

/-- The request window opens on the very day of the notification deadline (a valid date: 2012 is a leap year), so a
user notified on the last day can still file on time. -/
theorem window_opens_at_deadline :
    transitionNotificationDeadline.valid = true ∧
    presumedExempt true transitionNotificationDeadline ⟨2012, 3, 1⟩ = true := by decide

/-! ## Portaria 58/2015 -/

/-- Source: Portaria 58/2015 [decreto] art. 4 n.º 1 (vigor 2022-01-22). Commitment period of five years, n.º 2:
extendable by `ext` years (at most three) on request and managing-authority decision; n.º 3: from 1 January of the
candidacy year. Returns whether calendar year `z` is covered, `none` if the extension is not admissible. -/
def commitmentYear (candidacyYear ext z : Nat) (requested decided : Bool) : Option Bool :=
  if ext = 0 then some (decide (candidacyYear ≤ z ∧ z < candidacyYear + 5))
  else if ext ≤ 3 && requested && decided then some (decide (candidacyYear ≤ z ∧ z < candidacyYear + 5 + ext))
  else none

/-- The longest admissible commitment covers eight calendar years. -/
theorem max_eight_years (c ext z : Nat) (requested decided : Bool)
    (h : commitmentYear c ext z requested decided = some true) : c ≤ z ∧ z < c + 8 := by
  unfold commitmentYear at h
  split at h
  · simp at h; omega
  · split at h
    · rename_i h2; simp at h h2; omega
    · simp at h

/-- Source: Portaria 58/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Riparian gallery eligibility: person of
art. 8, good conservation, area >= 0,1 ha (1000 m²), length >= 25 m, width 5-12 m from the bank; n.º 2: identified
by ICNF in iSIP. Areas in m², lengths in m. -/
def riparianEligible (art8Person goodState identifiedICNF : Bool) (areaM2 lengthM widthM : Nat) : Bool :=
  art8Person && goodState && identifiedICNF && decide (1000 ≤ areaM2) && decide (25 ≤ lengthM) &&
  decide (5 ≤ widthM) && decide (widthM ≤ 12)

/-- The area threshold binds on its own: a gallery of minimum length and maximum width (25 x 12 = 300 m²) fails. -/
theorem area_threshold_binds : riparianEligible true true true (25 * 12) 25 12 = false := by decide

/-- Force-majeure-like events for alteration and extinction (58/2015 arts. 17-18). -/
inductive Event58 where
  | consolidationPart      -- emparcelamento / intervenção fundiária of part of the holding
  | expropriation          -- of part / of a significant part
  | catastrophe            -- affecting a significant part of the forest area
  | phytosanitary
  deriving DecidableEq, Repr

/-- Source: Portaria 58/2015 [decreto] art. 17 n.º 3 (vigor 2016-01-19). The candidacy may be altered without
restitution within 15 business days of the event, for a)-c); expropriation only if not foreseeable when the
commitment was made; catastrophe only if it affects a significant part of the forest area. -/
def alterationAllowed (e : Event58) (foreseeable significantPart : Bool) (bdElapsed : Nat) : Bool :=
  decide (bdElapsed ≤ 15) &&
  match e with
  | .consolidationPart => true
  | .expropriation => !foreseeable
  | .catastrophe => significantPart
  | .phytosanitary => true

/-- Force-majeure inputs of 58/2015 art. 18 n.º 2. -/
structure ForceMajeure58 where
  death : Bool := false
  incapacityMonths : Nat := 0
  familyMemberDeathOrIncapacity : Bool := false   -- c), with incapacity > 3 months, significant work, family holding
  unforeseenExpropriationSignificant : Bool := false
  catastropheSignificant : Bool := false
  phytosanitary : Bool := false
  otherForceMajeure : Bool := false               -- "nomeadamente": open list

/-- Source: Portaria 58/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Force majeure: listed cases (incapacity
"superior a três meses") or other cases. -/
def forceMajeure58 (f : ForceMajeure58) : Bool :=
  f.death || decide (f.incapacityMonths > 3) || f.familyMemberDeathOrIncapacity ||
  f.unforeseenExpropriationSignificant || f.catastropheSignificant || f.phytosanitary || f.otherForceMajeure

/-- Source: Portaria 58/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Commitments end without restitution on
integral consolidation when art. 17 n.º 3 alteration is not possible, or (n.º 2) on force majeure, or (n.º 5) when
the beneficiary refuses the adaptation after a change of mandatory rules (art. 48 Reg. 1305/2013). -/
def extinguishedWithoutRestitution (integralConsolidation alterationPossible : Bool) (f : ForceMajeure58)
    (refusesAdaptation : Bool) : Bool :=
  (integralConsolidation && !alterationPossible) || forceMajeure58 f || refusesAdaptation

/-- Source: Portaria 58/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Communication to IFAP in writing within
15 business days of the event, or later if duly justified and accepted by IFAP. -/
def communicationTimely58 (bdElapsed : Nat) (justifiedAndAccepted : Bool) : Bool :=
  decide (bdElapsed ≤ 15) || justifiedAndAccepted

/-- Source: Portaria 58/2015 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Full payment of the year of the event is kept
if the payment request for that year was filed. -/
def keepsYearPayment58 (forceMajeureOrConsolidation paymentRequested : Bool) : Bool :=
  forceMajeureOrConsolidation && paymentRequested

/-- Longest run of consecutive years without a payment request (`false` = not filed). -/
def maxMissRun : List Bool → Nat
  | l => (l.foldl (fun (acc : Nat × Nat) b => if b then (acc.1, 0) else (max acc.1 (acc.2 + 1), acc.2 + 1)) (0, 0)).1

/-- Source: Portaria 58/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Total restitution and extinction on breach
of any eligibility criterion, or no payment request in two consecutive years. -/
def totalRestitution58 (eligibilityBreach : Bool) (filed : List Bool) : Bool :=
  eligibilityBreach || decide (maxMissRun filed ≥ 2)

/-- Source: Portaria 58/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). This portaria governs 2011 commitments under
Portaria 232-A/2008 until their term if the supported forest area shrinks by at most 10 % and the payment request is
filed in the PU of 2015; n.º 2: without that request the commitments cease without restitution. -/
inductive Transition2011 where
  | governedByNewRegime
  | ceasesWithoutRestitution
  | notCovered          -- reduction above 10 %: the article gives no regime
  deriving DecidableEq, Repr

/-- Source: Portaria 58/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Transition outcome for a 2011 commitment. -/
def transition2011 (originalArea lostArea : Nat) (requestPU2015 : Bool) : Transition2011 :=
  if !requestPU2015 then .ceasesWithoutRestitution
  else if lostArea * 10 ≤ originalArea then .governedByNewRegime
  else .notCovered

/-! ## Portaria 25/2017 -/

/-- Source: Portaria 25/2017 [decreto] art. 2 j) (vigor 1900-01-01). Povoamento florestal: cover >= 10 %, mature
height > 5 m, area >= 0,5 ha (5000 m²), mean width >= 20 m. Cover in percent, heights in dm, area m², width m. -/
def povoamento (coverPct matureHeightDm areaM2 meanWidthM : Nat) : Bool :=
  decide (10 ≤ coverPct) && decide (matureHeightDm > 50) && decide (5000 ≤ areaM2) && decide (20 ≤ meanWidthM)

/-- Source: Portaria 25/2017 [decreto] art. 2 k) (vigor 1900-01-01). Sistema agroflorestal: trees per ha at most 250,
and at least 80 for pure/mixed stands of broadleaves and stone pine, at least 150 for other species. -/
def agroforestal (broadleafOrStonePine : Bool) (treesPerHa : Nat) : Bool :=
  decide (treesPerHa ≤ 250) && decide ((if broadleafOrStonePine then 80 else 150) ≤ treesPerHa)

/-- Every density admissible for other species is admissible for broadleaves / stone pine. -/
theorem agroforestal_other_stricter (n : Nat) (h : agroforestal false n = true) : agroforestal true n = true := by
  simp [agroforestal] at *; omega

/-- Source: Portaria 25/2017 [decreto] art. 2 a) (vigor 1900-01-01). Área agrupada: at least two holders under common
forest management. -/
def areaAgrupada (holders : Nat) (commonManagement : Bool) : Bool := decide (2 ≤ holders) && commonManagement

/-- Source: Portaria 25/2017 [decreto] art. 2 c) (vigor 1900-01-01). Entidade gestora de área agrupada: legal person
managing for at least 10 years. -/
def entidadeGestora (legalPerson : Bool) (managementYears : Nat) : Bool := legalPerson && decide (10 ≤ managementYears)

/-- Premiums of 25/2017. -/
inductive Premium where
  | maintenance
  | incomeLoss
  deriving DecidableEq, Repr

/-- Who receives a premium under art. 6 n.º 2. -/
inductive Recipient where
  | beneficiary
  | otherContractParty
  | nobody
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Afforestation (8.1.1): annual maintenance
premium for 10 years; annual income-loss premium for 10 years only on agricultural land. n.º 2: when the beneficiary
on agricultural land is a managing entity of an área agrupada or ZIF, it gets the maintenance premium and the other
party to the forest-management contract the income-loss premium. n.º 3: no premiums on land held by public
administration or the public business sector. `year` counts from 1. -/
def afforestationRecipient (p : Premium) (year : Nat) (agriculturalLand managingEntity publicLand : Bool) :
    Recipient :=
  if publicLand || year = 0 || year > 10 then .nobody
  else match p with
    | .maintenance => .beneficiary
    | .incomeLoss =>
      if !agriculturalLand then .nobody
      else if managingEntity then .otherContractParty else .beneficiary

/-- A managing entity never receives the income-loss premium itself. -/
theorem managing_entity_no_income_loss (y : Nat) (agr pub : Bool) :
    afforestationRecipient .incomeLoss y agr true pub ≠ .beneficiary := by
  unfold afforestationRecipient; cases agr <;> split <;> simp_all

/-- Source: Portaria 25/2017 [decreto] art. 9 (vigor 1900-01-01). Agroforestry systems (8.1.2): annual maintenance
premium for five years. -/
def agroforestryPremiumYear (year : Nat) : Bool := decide (1 ≤ year ∧ year ≤ 5)

/-- Source: Portaria 25/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A year's premium is paid only if the payment
request was filed (and, n.º 1, validated; n.º 2, in the case of art. 12 n.º 6, the alteration approved); n.º 4: except
the first income-loss annuity when deferral of all annuities by one year was accepted on justified request. -/
def premiumPaid (p : Premium) (annuity : Nat) (filed validated art12n6Case alterationApproved deferralAccepted : Bool) :
    Bool :=
  let excused := p == .incomeLoss && annuity == 1 && deferralAccepted
  (filed && validated || excused) && (!art12n6Case || alterationApproved)

/-- Source: Portaria 25/2017 [decreto] art. 13 n.º 4 (vigor 1900-01-01). With accepted deferral, income-loss annuity
`k` is paid in the year after the one it would otherwise fall in. -/
def incomeLossPaymentYear (firstYear k : Nat) (deferralAccepted : Bool) : Nat :=
  firstYear + (k - 1) + (if deferralAccepted then 1 else 0)

/-- Force-majeure inputs of 25/2017 art. 16 n.º 2. -/
structure ForceMajeure25 where
  death : Bool := false
  incapacityMonths : Nat := 0
  unforeseenExpropriationSignificant : Bool := false
  integralConsolidationNoAlteration : Bool := false
  catastropheDensitiesUnattainable : Bool := false
  gameDamageNotImputable : Bool := false
  otherForceMajeure : Bool := false   -- "designadamente": open list

/-- Source: Portaria 25/2017 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Force majeure: listed cases (incapacity
"superior a seis meses") or others; n.º 1: the right to premiums lapses without restitution of amounts paid. -/
def forceMajeure25 (f : ForceMajeure25) : Bool :=
  f.death || decide (f.incapacityMonths > 6) || f.unforeseenExpropriationSignificant ||
  f.integralConsolidationNoAlteration || f.catastropheDensitiesUnattainable || f.gameDamageNotImputable ||
  f.otherForceMajeure

/-- Source: Portaria 25/2017 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Communication within 15 business days, no
extension. -/
def communicationTimely25 (bdElapsed : Nat) : Bool := decide (bdElapsed ≤ 15)

/-- Source: Portaria 25/2017 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Full payment of the year of the event is kept
if the payment request was filed. -/
def keepsYearPayment25 (f : ForceMajeure25) (paymentRequested : Bool) : Bool := forceMajeure25 f && paymentRequested

/-- Source: Portaria 25/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Total restitution and extinction on breach of
the art. 5 n.º 1 commitment, or no payment request in three consecutive years. -/
def totalRestitution25 (art5Breach : Bool) (filed : List Bool) : Bool :=
  art5Breach || decide (maxMissRun filed ≥ 3)

/-- Four months of incapacity: listed force majeure in 58/2015, not listed in 25/2017. -/
theorem incapacity_four_months :
    forceMajeure58 { incapacityMonths := 4 } = true ∧ forceMajeure25 { incapacityMonths := 4 } = false := by decide

/-- A justified late communication (20 business days) is admissible under 58/2015 but not under 25/2017. -/
theorem late_communication_differs : communicationTimely58 20 true = true ∧ communicationTimely25 20 = false := by
  decide

/-- Two consecutive missed requests: total restitution under 58/2015, under 25/2017 only the two years' premiums
are lost (art. 13 n.º 3). -/
theorem two_missed_years_differ :
    totalRestitution58 false [true, false, false, true] = true ∧
    totalRestitution25 false [true, false, false, true] = false ∧
    premiumPaid .maintenance 2 false true false false false = false := by decide

/-! ## Portaria 173-A/2018 -/

/-- Source: Portaria 173-A/2018 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The CCDR communicates its opinion within
15 business days of receiving the request. -/
def ccdrOnTime (bdElapsed : Nat) : Bool := decide (bdElapsed ≤ 15)

/-- Source: Portaria 173-A/2018 [corpo] art. 6 n.º 1 (vigor 2018-09-04). Loan request to DGAL admissible if filed by
30 Nov 2018, after a favourable CCDR opinion, accompanied by it. -/
def loanRequestAdmissible (filed : Date) (favourableOpinion opinionAttached : Bool) : Bool :=
  decide (filed ≤ (⟨2018, 11, 30⟩ : Date)) && favourableOpinion && opinionAttached

/-- Source: Portaria 173-A/2018 [corpo] art. 6 n.º 2 (vigor 2018-09-04). DGAL forwards the request to the FAM within
5 business days. -/
def dgalOnTime (bdElapsed : Nat) : Bool := decide (bdElapsed ≤ 5)

/-- Source: Portaria 173-A/2018 [corpo] art. 7 n.º 1 (vigor 2018-09-04). Loan terms: at most 20 years, 2-year grace
period; n.º 3: capital and interest repaid semiannually in arrears. -/
def loanTermsValid (durationYears graceYears : Nat) : Bool := decide (durationYears ≤ 20) && graceYears == 2

/-- Source: Portaria 173-A/2018 [corpo] art. 7 n.º 3 (vigor 2018-09-04). Number of semiannual capital instalments
(grace read as capital-only). -/
def capitalInstalments (durationYears : Nat) : Nat := 2 * (durationYears - 2)

theorem at_most_36_instalments (d : Nat) (h : loanTermsValid d 2 = true) : capitalInstalments d ≤ 36 := by
  simp [loanTermsValid, capitalInstalments] at *; omega

/-- Source: Portaria 173-A/2018 [corpo] art. 7 n.º 2 (vigor 2018-09-04). Loan rate: Republic's funding cost for an
equivalent term (fixed by DGTF at first disbursement) plus 15 basis points (150 milli-percent). -/
def loanRate (sovereignCost : Rate) : Rate := sovereignCost + 150

/-- Source: Portaria 173-A/2018 [corpo] art. 7 n.º 4 (vigor 2018-09-04). The loan does not count for art. 52 n.º 3 of
Lei 73/2013 (the debt measure there is computed without it). -/
def relevantDebt (otherDebt _loan : Nat) : Nat := otherDebt

/-- Source: Portaria 173-A/2018 [corpo] art. 8 (vigor 2018-09-04). FAM deadlines: deliberation and draft contract
within 5 business days of the DGAL documents (n.º 1); contract within 5 business days of the municipal assembly's
authorisation (n.º 2); disbursement within 5 business days of the Tribunal de Contas visa (n.º 3). -/
def famOnTime (bdDeliberation bdContract bdDisbursement : Nat) : Bool :=
  decide (bdDeliberation ≤ 5) && decide (bdContract ≤ 5) && decide (bdDisbursement ≤ 5)

/-- From DGAL receipt to disbursement, the deadlines on DGAL and FAM total at most 20 business days (excluding the
time taken by the assembly and the Tribunal de Contas, which have no deadline here). -/
theorem administrative_days_bound (g a b c : Nat) (h1 : dgalOnTime g = true) (h2 : famOnTime a b c = true) :
    g + a + b + c ≤ 20 := by
  simp [dgalOnTime, famOnTime] at *; omega

/-- Source: Portaria 173-A/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). FAM credit line with DGTF: up to
10 000 000 EUR (cents). -/
def creditLineCap : Nat := 1000000000

/-- Source: Portaria 173-A/2018 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Rateio is needed when total requests exceed
the credit line; approved amounts must then fit under it and never exceed each request. -/
def rateioNeeded (requests : List Nat) : Bool := decide (requests.sum > creditLineCap)

/-- Source: Portaria 173-A/2018 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Admissible allocation: per-municipality not
above its request, total within the cap. -/
def allocationAdmissible (requests approved : List Nat) : Bool :=
  requests.length == approved.length && (List.zip approved requests).all (fun p => decide (p.1 ≤ p.2)) &&
  decide (approved.sum ≤ creditLineCap)

/-- Source: Portaria 173-A/2018 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Rateio criteria published by 30 Jun 2018. -/
def criteriaPublishedOnTime (published : Date) : Bool := decide (published ≤ (⟨2018, 6, 30⟩ : Date))

/-! ## Portaria 202/2019 art. 2 -/

/-- Source: Portaria 202/2019 [decreto] art. 2 n.º 1 (vigor 2022-06-30). The incentive system must operate until
31 Dec 2022. -/
def systemMustOperate (t : Date) : Bool := decide (t ≤ (⟨2022, 12, 31⟩ : Date))

/-- Source: Portaria 202/2019 [decreto] art. 2 n.º 2 (vigor 2022-06-30). Scope: beverages for the final consumer on the
national market in non-reusable PET packaging of 0,1 to 2 litres inclusive (in ml), except dairy drinks; n.º 3:
mainland Portugal. -/
def inScope (finalConsumer nonReusable pet dairy mainland : Bool) (capacityMl : Nat) : Bool :=
  finalConsumer && nonReusable && pet && !dairy && mainland && decide (100 ≤ capacityMl) && decide (capacityMl ≤ 2000)

/-- Both capacity limits are inclusive. -/
example : inScope true true true false true 100 = true ∧ inScope true true true false true 2000 = true ∧
    inScope true true true false true 2001 = false := by decide

end Law.Acts.Varios.P1909
