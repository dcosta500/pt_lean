import Law.Common

/-!
# DL 16/2017 — Águas do Douro e Paiva (Parte II) and SIMDOURO (Parte III): companies, concessions, tariffs

Articles formalized (all [decreto]): 4, 8, 10, 12, 16-A, 20, 21, 23, 26, 27, 29 (Parte II, Águas do
Douro e Paiva, S. A., water supply, 30-year concession); 32, 36, 38, 40, 41, 43, 48, 49, 51, 54, 57
(Parte III, SIMDOURO, sanitation, 50-year concession); 59, 61 (Parte V).

Locally defined facts from outside the batch (read from the DB in this session, each with its own
`Source:` line): art. 62 n.º 1 (entry into force 10 days after publication 2017-02-01), art. 7 n.º 1
and art. 35 n.º 1 (share capital of each company).

Modelling choices and readings:
* Money in cents, rates in milli-percent (`Law.Common`). "três pontos percentuais" = `3000`.
* The concessions start producing effects on 2017-01-01 (art. 61 n.º 1: contract effects "reportados a
  1 de janeiro de 2017").
* "por um prazo de 30 [50] anos contado da data de início" + "caduca no último dia do ano civil
  correspondente ao termo" (arts. 10 n.os 1, 3; 38 n.os 1, 2). Two readings of the term day:
  `lastDayOfPeriod` (the period ends 2046-12-31 / 2066-12-31) and `anniversary` (term on 2047-01-01 /
  2067-01-01, so caducity a whole year later). The tariff structure of art. 12 n.º 1 b) (quinquennial
  subperiods from 2024, "com exceção do último que é trienal") fits only the first reading
  (`art12_last_subperiod_triennial_iff`), so it is the one used for every "termo da concessão" deadline
  (arts. 21, 23, 26, 49, 51, 54). Likewise, under the first reading the SIMDOURO concession is exactly ten
  quinquennial periods (`simdouro_ten_periods`). Not a finding: art. 12 settles the reading.
* "Termo da concessão" in arts. 21, 23, 26 etc. is taken as the caducity date (31 Dec of the term year).
  "N anos antes do termo" subtracts N from the year (dates are 31 Dec, so no leap-day issue).
* Art. 29 / 57: "quinto dia posterior à data da entrada em vigor ... ou para o primeiro dia útil
  subsequente" read as: the 5th day if it is a business day, else the next business day. Business day =
  Monday–Friday and not a holiday; holidays are an input predicate. With entry into force on 2017-02-11,
  the meeting is on Thursday 2017-02-16 unless that day is a holiday (`art29_meeting_date`).
* Art. 61 n.º 1 "prazo máximo de um mês" = same day of the next month (2017-03-11); no end-of-month
  clamping is needed for this date.
* Desvios de recuperação de gastos (art. 41): sign convention results − entitlement (positive =
  superavitary); n.º 3 excludes the inefficiency (actual − efficient costs) by adding it back to results.
* Judgment calls (force majeure, "razões ponderosas", regulator's demonstration, concedente's approval,
  contract exceptions) are `Bool` inputs. CTA amounts (anexo III), shareholder tables (anexos I, IV, VI) and
  Fundo Ambiental amounts (anexo VII) are "ver documento original" in the DB: amounts are parameters.

Notes (not findings):
* Art. 12 n.os 11–13 and art. 59 n.os 5–7 state the same CTA invoicing regime twice (quarterly invoice by
  Águas do Norte, payment within 30 days); harmless duplication.
* Art. 40 n.º 6 (results-based remuneration from the 3rd quinquennial period, 2027) starts exactly when
  art. 41 n.º 1 c) stops generating desvios (end of the 2nd period, 2026): no gap, no overlap
  (`simdouro_desvios_then_results`).
* Art. 43 n.º 2 keeps the art. 40 n.º 1 tariffs in force under the tariff regulation, consistent with art. 40
  n.º 8 which preserves n.os 1, 2 and 4 (`art43_keeps_art40_n1`).
* The remuneration rate "OT 10 anos + 3 p.p." could be below zero only if the OT yield fell below −3 %;
  nothing in the text floors it (`margin_nonneg_if`).
* Art. 26 / 54 n.º 4: the 60-day answer period always closes at least 60 days before the term
  (`art26_answer_before_term`).
* The DB `vigor` of most fragments is the placeholder 1900-01-01; arts. 10, 12, 20, 27 carry 2025-06-08.

Left out: art. 4 n.º 1 / 32 n.º 1 / n.º 4 (constitution by scission, governing law), art. 20/48 n.os 4–7
(competence), art. 21/49 n.º 3, art. 12 n.º 4 / 40 n.º 4 (tariff aims, open-textured), art. 59 n.os 2, 4.
-/

namespace Law.Acts.DL_16_2017.P013

open Law

/-! ## Common dates -/

/-- Source: DL 16/2017 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Entry into force 10 days after publication (DR 2017-02-01). -/
def entryIntoForce : Date := (⟨2017, 2, 1⟩ : Date).addDays 10

theorem entryIntoForce_eq : entryIntoForce = ⟨2017, 2, 11⟩ := by decide +kernel

/-- Source: DL 16/2017 [decreto] art. 61 n.º 1 (vigor 1900-01-01). The concession contracts must be granted within one month of entry into force, with effects reported to 2017-01-01. -/
def concessionEffectsStart : Date := ⟨2017, 1, 1⟩

/-- Same day of the following month (no clamping; only used on day 11). -/
def oneMonthAfter (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, t.d⟩ else ⟨t.y, t.m + 1, t.d⟩

/-- Source: DL 16/2017 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Deadline to grant the concession contracts of arts. 11 and 39. -/
def contractDeadline : Date := oneMonthAfter entryIntoForce

theorem contractDeadline_eq : contractDeadline = ⟨2017, 3, 11⟩ := by decide +kernel

/-- Source: DL 16/2017 [decreto] art. 61 n.º 1 (vigor 1900-01-01). A contract granted on `d` is timely iff on or before the one-month deadline. -/
def contractTimely (d : Date) : Bool := decide (d ≤ contractDeadline)

/-! ## Concession term (arts. 10, 38) -/

inductive TermReading | lastDayOfPeriod | anniversary
  deriving DecidableEq, Repr

/-- Calendar year in which a concession of `years` years starting on 1 January of `startYear` reaches its term. -/
def termYear (r : TermReading) (startYear years : Nat) : Nat :=
  match r with
  | .lastDayOfPeriod => startYear + years - 1
  | .anniversary => startYear + years

/-- Source: DL 16/2017 [decreto] art. 10 n.º 1 (vigor 2025-06-08). Águas do Douro e Paiva concession: 30 years from the start of effects. -/
def adpYears : Nat := 30

/-- Source: DL 16/2017 [decreto] art. 10 n.º 3 (vigor 2025-06-08). The contract lapses on the last day of the civil year of the term. -/
def adpCaducity (r : TermReading) : Date := ⟨termYear r concessionEffectsStart.y adpYears, 12, 31⟩

/-- Source: DL 16/2017 [decreto] art. 38 n.º 1 (vigor 1900-01-01). SIMDOURO concession: 50 years from the start of effects. -/
def simYears : Nat := 50

/-- Source: DL 16/2017 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The contract lapses on the last day of the civil year of the term. -/
def simCaducity (r : TermReading) : Date := ⟨termYear r concessionEffectsStart.y simYears, 12, 31⟩

/-- Source: DL 16/2017 [decreto] art. 10 n.º 4 (vigor 2025-06-08). Exclusivity: only the concessionaire may carry out the conceded activities in the system area, except in contract cases or an authorised alternative system (n.º 5). -/
def mayOperateInArea (isConcessionaire contractException alternativeAuthorized : Bool) : Bool :=
  isConcessionaire || contractException || alternativeAuthorized

/-- Source: DL 16/2017 [decreto] art. 10 n.º 5 (vigor 2025-06-08). An alternative water system may be kept only with the concedente's authorisation, on weighty technical/economic grounds, for small delimited areas, and only while those grounds persist. -/
def alternativeAllowed (concedenteAuthorizes weightyGrounds smallDelimitedArea groundsPersist : Bool) : Bool :=
  concedenteAuthorizes && weightyGrounds && smallDelimitedArea && groundsPersist

/-- Source: DL 16/2017 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Exclusivity of the SIMDOURO concession, save contract cases and n.º 4. -/
def simMayOperateInArea (isConcessionaire contractException alternativeAuthorized : Bool) : Bool :=
  isConcessionaire || contractException || alternativeAuthorized

/-- Source: DL 16/2017 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Alternative effluent systems: same four cumulative conditions; immediate deactivation once grounds cease. -/
def simAlternativeAllowed (concedenteAuthorizes weightyGrounds smallDelimitedArea groundsPersist : Bool) : Bool :=
  concedenteAuthorizes && weightyGrounds && smallDelimitedArea && groundsPersist

/-- Once the justifying grounds cease, a third party may no longer operate (unless a contract exception covers it). -/
theorem alternative_must_stop (a b c : Bool) :
    mayOperateInArea false false (alternativeAllowed a b c false) = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-! ## Tariff periods, Águas do Douro e Paiva (art. 12) -/

/-- Source: DL 16/2017 [decreto] art. 12 n.º 1 a) (vigor 2025-06-08). First tariff period: from 2017-01-01, seven years (2017–2023). -/
def firstPeriodStartYear : Nat := 2017
def firstPeriodYears : Nat := 7

/-- Source: DL 16/2017 [decreto] art. 12 n.º 2 (vigor 2025-06-08). First subperiod of the second period: 2024-01-01 to 2028-12-31. -/
def firstSubperiodStart : Date := ⟨2024, 1, 1⟩
def firstSubperiodEnd : Date := ⟨2028, 12, 31⟩

inductive TariffPeriod
  | first
  | second (subperiod : Nat)  -- 1-based
  | outside
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 12 n.º 1 b) (vigor 2025-06-08). Tariff period of a year: first period, or a quinquennial subperiod of the second period running to the end of the contract. -/
def tariffPeriod (r : TermReading) (y : Nat) : TariffPeriod :=
  if y < firstPeriodStartYear then .outside
  else if y < firstPeriodStartYear + firstPeriodYears then .first
  else if y ≤ (adpCaducity r).y then .second ((y - 2024) / 5 + 1)
  else .outside

/-- Years in the second tariff period, from 2024 to the caducity year. -/
def secondPeriodYears (r : TermReading) : Nat := (adpCaducity r).y + 1 - 2024

/-- Art. 12 n.º 1 a) and n.º 2 agree: the 7-year first period ends exactly where the first subperiod starts. -/
theorem art12_periods_contiguous :
    firstPeriodStartYear + firstPeriodYears = firstSubperiodStart.y ∧
    firstSubperiodEnd.y - firstSubperiodStart.y + 1 = 5 := by decide

/-- The second period can be cut into quinquennial subperiods followed by a final triennial one iff the
concession ends under the `lastDayOfPeriod` reading (23 = 4·5 + 3; under `anniversary` it is 24 years,
which is never 5k + 3). -/
theorem art12_last_subperiod_triennial_iff (r : TermReading) :
    (∃ k, secondPeriodYears r = 5 * k + 3) ↔ r = .lastDayOfPeriod := by
  cases r
  · exact ⟨fun _ => rfl, fun _ => ⟨4, by decide⟩⟩
  · constructor
    · rintro ⟨k, hk⟩
      have : secondPeriodYears .anniversary = 24 := by decide
      omega
    · intro h; cases h

/-- Under the consistent reading the Águas do Douro e Paiva contract lapses on 2046-12-31. -/
theorem adpCaducity_eq : adpCaducity .lastDayOfPeriod = ⟨2046, 12, 31⟩ := by decide

/-- Source: DL 16/2017 [decreto] art. 12 n.º 7 (vigor 2025-06-08). Tariff revisions: ordinary every five years (n.º 2), extraordinary per contract; annual updates (n.º 3) are separate. -/
inductive TariffChange | annualUpdate | ordinaryQuinquennial | extraordinary
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 12 n.º 3 (vigor 2025-06-08). Annual update by the HICP forecast (or other legal factor), on the company's proposal, decided by the concedente or the regulator: updated tariff ×10⁵. -/
def adpAnnualUpdateScaled (tariff : Cents) (factor : Rate) (companyProposed decidedByConcedenteOrRegulator : Bool) : Option Int :=
  if companyProposed && decidedByConcedenteOrRegulator then some (tariff * 100000 + tariff * factor) else none

/-- Source: DL 16/2017 [decreto] art. 12 n.º 5 (vigor 2025-06-08). Annual equity remuneration margin: (paid-up A+B capital + legal reserve) × (10-year OT average yield + 3 p.p.), ×10⁵. -/
def adpMarginScaled (capitalAB legalReserve : Cents) (otYield : Rate) : Int :=
  (capitalAB + legalReserve) * (otYield + 3000)

/-- Source: DL 16/2017 [decreto] art. 12 n.º 6 (vigor 2025-06-08). Results-based remuneration applies from the end of the subperiod in which cost-recovery deviations arise. -/
def adpResultsBased (y deviationSubperiodEndYear : Nat) : Bool := decide (deviationSubperiodEndYear < y)

/-- Source: DL 16/2017 [decreto] art. 12 n.º 9 (vigor 2025-06-08). Price charged to a municipal user: tariff plus CTA (anexo III amount, a parameter). -/
def priceWithCTA (tariff cta : Cents) : Cents := tariff + cta

/-- Source: DL 16/2017 [decreto] art. 12 n.º 10 (vigor 2025-06-08). CTA cannot be paid separately from the tariff: a payment is accepted only if it covers both. -/
def paymentAccepted (paid tariff cta : Cents) : Bool := decide (priceWithCTA tariff cta ≤ paid)

/-- Quarter (1–4) of a date. -/
def quarter (t : Date) : Nat := (t.m - 1) / 3 + 1

/-- Previous (year, quarter). -/
def prevQuarter (y q : Nat) : Nat × Nat := if q ≤ 1 then (y - 1, 4) else (y, q - 1)

/-- Source: DL 16/2017 [decreto] art. 12 n.º 12 (vigor 2025-06-08). An invoice issued on `inv` covers the CTA collected in the previous quarter. -/
def ctaCovered (inv collected : Date) : Bool :=
  prevQuarter inv.y (quarter inv) == (collected.y, quarter collected)

/-- Source: DL 16/2017 [decreto] art. 12 n.º 13 (vigor 2025-06-08). The CTA invoice must be paid within 30 days. -/
def ctaPaymentDue (inv : Date) : Date := inv.addDays 30

/-! ## Art. 4 / 8 — Águas do Douro e Paiva capital -/

/-- Source: DL 16/2017 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Accounting and tax effects of the scission reported to 2017-01-01. -/
def adpAccountingEffects : Date := ⟨2017, 1, 1⟩

/-- Source: DL 16/2017 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Initial equity ×10⁵: equity of the extinct company at extinction plus shareholder remuneration to 2016-12-31, each year = (A+B capital + legal reserve) × (OT yield + 3 p.p.). -/
def adpInitialEquityScaled (extinctEquity : Cents) (years : List (Cents × Cents × Rate)) : Int :=
  extinctEquity * 100000 + (years.map fun (c, r, ot) => adpMarginScaled c r ot).foldl (· + ·) 0

/-- Source: DL 16/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Share capital of Águas do Douro e Paiva: € 20 902 500,00. -/
def adpCapital : Cents := 2090250000

/-- Source: DL 16/2017 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Initial capital: 20 902 500 category A shares of € 1,00. -/
def adpSharesA : Nat := 20902500
def nominal : Cents := 100

theorem adp_shares_match_capital : (adpSharesA : Int) * nominal = adpCapital := by decide

/-- Source: DL 16/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Category A shares must always be at least 51 % of voting capital. -/
def adpCategoryAOk (votingA votingTotal : Nat) : Bool := decide (51 * votingTotal ≤ 100 * votingA)

/-- Kinds of holders for category A shares. -/
inductive Holder
  | publicEntity                -- ente público, Lei 71/88 art. 1 n.º 2 e)
  | userMunicipality
  | intermunicipalWithUsers     -- intermunicipal entity in which user municipalities participate
  | other
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Who may hold category A shares. -/
def adpMayHoldA : Holder → Bool
  | .other => false
  | _ => true

/-- Source: DL 16/2017 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Dividend weight of a shareholder accrues only from the date its capital was paid up in the extinct company. -/
def dividendAccrues (paidUp d : Date) : Bool := decide (paidUp ≤ d)

/-- Adding category B voting shares may break the 51 % floor: with A = 100, at most 96 B shares are admissible. -/
theorem adp_51_bound (b : Nat) : adpCategoryAOk 100 (100 + b) = true ↔ b ≤ 96 := by
  simp [adpCategoryAOk]; omega

/-! ## Art. 16-A — supply contracts with new municipal users -/

inductive NewMunicipality
  | mangualde | nelas | oliveiraDeFrades | penalvaDoCastelo | saoPedroDoSul | satao | valeDeCambra | viseu | vouzela
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 16-A (vigor 1900-01-01). Supply contract with each of the nine listed municipalities: within 60 days of the municipal approval of the draft. -/
def supplyContractDeadline (_m : NewMunicipality) (draftApproved : Date) : Date := draftApproved.addDays 60

/-! ## Art. 20 / 48 — unforeseen investments -/

/-- Source: DL 16/2017 [decreto] art. 20 n.º 1 (vigor 2025-06-08). Unforeseen investment: not in the current tariff project and estimated value above € 250 000,00. -/
def adpUnforeseen (inTariffProject : Bool) (value : Cents) : Bool := !inTariffProject && decide (25000000 < value)

/-- Source: DL 16/2017 [decreto] art. 20 n.º 2 (vigor 2025-06-08). Prior authorisation is required for unforeseen investments, but never for force-majeure investments. -/
def adpNeedsAuthorization (inTariffProject forceMajeure : Bool) (value : Cents) : Bool :=
  !forceMajeure && adpUnforeseen inTariffProject value

/-- Source: DL 16/2017 [decreto] art. 20 n.º 3 (vigor 2025-06-08). Immediate communication to the concedente is due for the investments of n.os 1 and 2. -/
def adpMustCommunicate (inTariffProject forceMajeure : Bool) (value : Cents) : Bool :=
  forceMajeure || adpUnforeseen inTariffProject value

/-- Source: DL 16/2017 [decreto] art. 48 n.º 1 (vigor 1900-01-01). SIMDOURO: unforeseen investment above € 50 000,00. -/
def simUnforeseen (inTariffProject : Bool) (value : Cents) : Bool := !inTariffProject && decide (5000000 < value)

/-- Source: DL 16/2017 [decreto] art. 48 n.º 2 (vigor 1900-01-01). No prior authorisation for force-majeure investments. -/
def simNeedsAuthorization (inTariffProject forceMajeure : Bool) (value : Cents) : Bool :=
  !forceMajeure && simUnforeseen inTariffProject value

/-- Source: DL 16/2017 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Immediate communication duty for those investments. -/
def simMustCommunicate (inTariffProject forceMajeure : Bool) (value : Cents) : Bool :=
  forceMajeure || simUnforeseen inTariffProject value

/-- The thresholds are strict: an investment of exactly € 250 000 (resp. € 50 000) needs no authorisation. -/
theorem thresholds_strict :
    adpNeedsAuthorization false false 25000000 = false ∧ simNeedsAuthorization false false 5000000 = false := by
  decide

/-- Every investment that needs authorisation also triggers the communication duty. -/
theorem authorization_implies_communication (t f : Bool) (v : Cents) :
    adpNeedsAuthorization t f v = true → adpMustCommunicate t f v = true := by
  cases f <;> simp [adpNeedsAuthorization, adpMustCommunicate]

/-! ## Information duties, caução, end of concession (arts. 21, 23, 26, 49, 51, 54) -/

def minusYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 16/2017 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Inventory sent five years after entry into force and three years before the term. -/
def adpInventoryDates (r : TermReading) : Date × Date :=
  (plusYears entryIntoForce 5, minusYears (adpCaducity r) 3)

/-- Source: DL 16/2017 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Technical report by 30 June of the last year of the concession. -/
def adpTechReportDeadline (r : TermReading) : Date := ⟨(adpCaducity r).y, 6, 30⟩

/-- Source: DL 16/2017 [decreto] art. 23 (vigor 1900-01-01). Operation guarantee (caução) by two years before the term. -/
def adpCaucaoDeadline (r : TermReading) : Date := minusYears (adpCaducity r) 2

/-- Source: DL 16/2017 [decreto] art. 49 n.º 1 (vigor 1900-01-01). SIMDOURO inventory: five years after entry into force and three years before the term. -/
def simInventoryDates (r : TermReading) : Date × Date :=
  (plusYears entryIntoForce 5, minusYears (simCaducity r) 3)

/-- Source: DL 16/2017 [decreto] art. 49 n.º 2 (vigor 1900-01-01). SIMDOURO technical report by 30 June of the last year. -/
def simTechReportDeadline (r : TermReading) : Date := ⟨(simCaducity r).y, 6, 30⟩

/-- Source: DL 16/2017 [decreto] art. 51 (vigor 1900-01-01). SIMDOURO caução by two years before the term. -/
def simCaucaoDeadline (r : TermReading) : Date := minusYears (simCaducity r) 2

theorem adp_deadlines :
    adpInventoryDates .lastDayOfPeriod = (⟨2022, 2, 11⟩, ⟨2043, 12, 31⟩) ∧
    adpTechReportDeadline .lastDayOfPeriod = ⟨2046, 6, 30⟩ ∧
    adpCaucaoDeadline .lastDayOfPeriod = ⟨2044, 12, 31⟩ := by decide +kernel

/-- Source: DL 16/2017 [decreto] art. 26 n.º 4 (vigor 1900-01-01). The company must notify the transferee during the last year and at least 120 days before the term. -/
def notificationTimely (term notice : Date) : Bool :=
  decide (notice.y = term.y) && decide (notice.toDays + 120 ≤ term.toDays)

/-- Source: DL 16/2017 [decreto] art. 26 n.º 4 (vigor 1900-01-01). The transferee has 60 days from notice to exercise its refusal right. -/
def refusalDeadline (notice : Date) : Date := notice.addDays 60

/-- Source: DL 16/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). The transferee may refuse continuity of any legal relation except labour relations. -/
def mayRefuse (isLabour : Bool) : Bool := !isLabour

/-- Source: DL 16/2017 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Staff taken over: up to the headcount of the last approved tariff project. -/
def staffTakenOver (staff cap : Nat) : Nat := min staff cap

/-- Source: DL 16/2017 [decreto] art. 54 n.º 4 (vigor 1900-01-01). SIMDOURO: same notice window (last year, ≥ 120 days before term) and 60-day answer period. -/
def simNotificationTimely (term notice : Date) : Bool := notificationTimely term notice

/-- Source: DL 16/2017 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Refusal right except for labour relations; n.º 5 staff within the last tariff-project headcount. -/
def simMayRefuse (isLabour : Bool) : Bool := !isLabour

/-- A timely notice always leaves the 60-day answer period closing at least 60 days before the term. -/
theorem art26_answer_before_term (term notice : Date) (h : notificationTimely term notice = true) :
    notice.toDays + 60 + 60 ≤ term.toDays := by
  simp [notificationTimely] at h; omega

/-! ## Art. 27 — regulation -/

/-- Source: DL 16/2017 [decreto] art. 27 n.º 1 (vigor 2025-06-08). The draft regulation must be submitted for opinion by 2025-07-31. -/
def regulationSubmissionDeadline : Date := ⟨2025, 7, 31⟩

inductive Regulation | newADP | oldSulGrandePorto
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 27 n.º 2 (vigor 2025-06-08). Until the new regulation enters into force, the regulation of the former sul do Grande Porto system applies. -/
def applicableRegulation (newInForce : Option Date) (d : Date) : Regulation :=
  match newInForce with
  | some t => if t ≤ d then .newADP else .oldSulGrandePorto
  | none => .oldSulGrandePorto

/-! ## Art. 29 / 57 — first general meeting -/

/-- First business day (Mon–Fri, not a holiday) on or after `t`, searching `fuel` days. -/
def firstBusinessDayFrom (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, n + 1 => if t.weekday < 5 && !holiday t then t else firstBusinessDayFrom holiday (t.addDays 1) n

/-- Source: DL 16/2017 [decreto] art. 29 (vigor 1900-01-01). Águas do Douro e Paiva general meeting: 5th day after entry into force, or the next business day, at 15h. -/
def adpMeeting (holiday : Date → Bool) : Date × Nat := (firstBusinessDayFrom holiday (entryIntoForce.addDays 5) 10, 15)

/-- Source: DL 16/2017 [decreto] art. 57 (vigor 1900-01-01). SIMDOURO general meeting: same day rule, at 16h. -/
def simMeeting (holiday : Date → Bool) : Date × Nat := (firstBusinessDayFrom holiday (entryIntoForce.addDays 5) 10, 16)

/-- The 5th day after entry into force is Thursday 2017-02-16, so the meeting is held that day unless it is a holiday. -/
theorem art29_meeting_date (holiday : Date → Bool) (h : holiday ⟨2017, 2, 16⟩ = false) :
    adpMeeting holiday = (⟨2017, 2, 16⟩, 15) := by
  have e : entryIntoForce.addDays 5 = ⟨2017, 2, 16⟩ := by decide +kernel
  have w : (⟨2017, 2, 16⟩ : Date).weekday = 3 := by decide
  simp [adpMeeting, e, firstBusinessDayFrom, w, h]

/-! ## Art. 32 / 36 — SIMDOURO capital -/

/-- Source: DL 16/2017 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Accounting and tax effects reported to 2017-01-01. -/
def simAccountingEffects : Date := ⟨2017, 1, 1⟩

/-- Source: DL 16/2017 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Initial equity: extinct company's equity plus the cost-recovery deviations a) (to 2015-06-30) and b) (2015-06-30 to 2016-12-31). -/
def simInitialEquity (extinctEquity desvioA desvioB : Cents) : Cents := extinctEquity + desvioA + desvioB

/-- Source: DL 16/2017 [decreto] art. 35 n.º 1 (vigor 1900-01-01). SIMDOURO share capital: € 20 046 075,00. -/
def simCapital : Cents := 2004607500

/-- Source: DL 16/2017 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Initial capital: 20 046 075 category A shares of € 1,00. -/
def simSharesA : Nat := 20046075

theorem sim_shares_match_capital : (simSharesA : Int) * nominal = simCapital := by decide

/-- Source: DL 16/2017 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Category A ≥ 51 % of voting capital. -/
def simCategoryAOk (votingA votingTotal : Nat) : Bool := decide (51 * votingTotal ≤ 100 * votingA)

/-- Source: DL 16/2017 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Eligible holders of category A shares (n.º 4: dividends weighted by paid-up date, as `dividendAccrues`). -/
def simMayHoldA : Holder → Bool := adpMayHoldA

/-! ## Art. 40 / 41 / 43 — SIMDOURO tariffs and deviations -/

/-- Source: DL 16/2017 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Quinquennial periods from 2017-01-01: period index of a year (1-based). -/
def simPeriod (y : Nat) : Nat := (y - 2017) / 5 + 1

/-- Source: DL 16/2017 [decreto] art. 40 n.º 5 (vigor 1900-01-01). Equity remuneration margin ×10⁵: (A+B capital + legal reserve) × (OT yield + 3 p.p.). -/
def simMarginScaled (capitalAB legalReserve : Cents) (otYield : Rate) : Int :=
  (capitalAB + legalReserve) * (otYield + 3000)

/-- Source: DL 16/2017 [decreto] art. 40 n.º 6 (vigor 1900-01-01). From the third quinquennial period on, remuneration depends on results. -/
def simResultsBased (y : Nat) : Bool := decide (3 ≤ simPeriod y) && decide (2017 ≤ y)

/-- Source: DL 16/2017 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Annual update by the company per HICP forecast: updated tariff ×10⁵. -/
def simAnnualUpdateScaled (tariff : Cents) (hicp : Rate) : Int := tariff * 100000 + tariff * hicp

/-- Source: DL 16/2017 [decreto] art. 40 n.º 8 (vigor 1900-01-01). Once the tariff regulation is in force, only n.os 1, 2 and 4 of art. 40 remain. -/
def art40RuleInForce (n : Nat) (regulationInForce : Bool) : Bool :=
  !regulationInForce || n = 1 || n = 2 || n = 4

/-- Source: DL 16/2017 [decreto] art. 41 n.º 1 c) (vigor 1900-01-01). Annual deviations are generated up to the end of the 2nd quinquennial period. -/
def simDeviationYear (y : Nat) : Bool := decide (2017 ≤ y) && decide (simPeriod y ≤ 2)

/-- Source: DL 16/2017 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Deviation of a year: net results minus entitlement, with the inefficiency (actual − efficient costs) not incorporated. -/
def simDeviation (netResults entitlement actualCosts efficientCosts : Cents) : Cents :=
  (netResults + (actualCosts - efficientCosts)) - entitlement

/-- Source: DL 16/2017 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Deviations must be recovered or reflected in tariffs by the end of the 5th quinquennial period (2041-12-31). -/
def simRecoveryDeadline : Date := ⟨2017 + 5 * 5 - 1, 12, 31⟩

/-- Source: DL 16/2017 [decreto] art. 41 n.º 1 a) (vigor 1900-01-01). Deviation a)/b): results minus contractual capital remuneration (same formula as art. 32 n.º 3 a), b)). -/
def legacyDeviation (netResults entitlement : Cents) : Cents := netResults - entitlement

/-- Source: DL 16/2017 [decreto] art. 43 n.º 1 b) (vigor 1900-01-01). Convergence period to regulated tariffs: at most five years. -/
def convergenceOk (years : Nat) : Bool := decide (years ≤ 5)

/-- Source: DL 16/2017 [decreto] art. 43 n.º 1 c) (vigor 1900-01-01). Deferred allowed revenue is recovered in the next regulatory period, or exceptionally in the next two. -/
def recoveryPeriodOk (deferredIn recoveredIn : Nat) (exceptional : Bool) : Bool :=
  decide (deferredIn < recoveredIn) && decide (recoveredIn ≤ deferredIn + (if exceptional then 2 else 1))

inductive TariffSource | contract | regulation
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Under the tariff regulation, the art. 40 n.º 1 tariffs still apply unless the regulator shows the regulation is more favourable to users and the concedente approves. -/
def tariffSource (regulatorShowsMoreFavourable concedenteApproves : Bool) : TariffSource :=
  if regulatorShowsMoreFavourable && concedenteApproves then .regulation else .contract

theorem simdouro_desvios_then_results (y : Nat) (h : 2017 ≤ y) :
    simDeviationYear y = !simResultsBased y := by
  unfold simDeviationYear simResultsBased
  by_cases hp : simPeriod y ≤ 2
  · have : ¬ 3 ≤ simPeriod y := by omega
    simp [hp, h, this]
  · have : 3 ≤ simPeriod y := by omega
    simp [hp, h, this]

theorem simdouro_periods :
    simPeriod 2026 = 2 ∧ simPeriod 2027 = 3 ∧ simPeriod 2041 = 5 ∧ simRecoveryDeadline = ⟨2041, 12, 31⟩ := by
  decide

/-- Under `lastDayOfPeriod` the SIMDOURO concession (2017–2066) is exactly ten quinquennial periods. -/
theorem simdouro_ten_periods :
    (simCaducity .lastDayOfPeriod).y + 1 - 2017 = 5 * 10 ∧ simPeriod (simCaducity .lastDayOfPeriod).y = 10 ∧
    simPeriod (simCaducity .anniversary).y = 11 := by decide

theorem art43_keeps_art40_n1 (a b : Bool) : art40RuleInForce 1 a = true ∧
    (tariffSource a b = .regulation → a = true ∧ b = true) := by
  cases a <;> cases b <;> simp [art40RuleInForce, tariffSource]

/-- The margin is non-negative when the OT yield is at least −3 % and the base is non-negative. -/
theorem margin_nonneg_if (c r : Cents) (ot : Rate) (hb : 0 ≤ c + r) (ho : -3000 ≤ ot) :
    0 ≤ simMarginScaled c r ot := by
  unfold simMarginScaled; unfold Rate Cents at *; exact Int.mul_nonneg hb (by omega)

/-! ## Art. 59 — Águas do Norte -/

/-- Source: DL 16/2017 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Reduced capital € 111 061 732,00 = € 99 448 895,50 paid up + € 11 612 836,50 outstanding. -/
def anCapital : Cents := 11106173200
def anPaidUp : Cents := 9944889550
def anOutstanding : Cents := 1161283650

/-- Source: DL 16/2017 [decreto] art. 59 n.º 3 (vigor 1900-01-01). New capital: 97 812 177 category A and 13 249 555 category C shares of € 1,00. -/
def anSharesA : Nat := 97812177
def anSharesC : Nat := 13249555

theorem art59_capital_consistent :
    anPaidUp + anOutstanding = anCapital ∧ ((anSharesA + anSharesC : Nat) : Int) * nominal = anCapital := by decide

/-- Source: DL 16/2017 [decreto] art. 59 n.º 7 (vigor 1900-01-01). CTA invoice from Águas do Norte to Águas do Douro e Paiva (quarterly, n.º 6) payable within 30 days. -/
def anCtaPaymentDue (inv : Date) : Date := inv.addDays 30

/-- Source: DL 16/2017 [decreto] art. 59 n.º 8 (vigor 1900-01-01). Fundo Ambiental extraordinary revenue for year `y` transferred by 31 March of that year. -/
def fundoAmbientalDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Both CTA regimes (art. 12 n.º 13, art. 59 n.º 7) give the same payment deadline. -/
theorem cta_regimes_agree (inv : Date) : ctaPaymentDue inv = anCtaPaymentDue inv := rfl

/-! ## Art. 61 — transition -/

/-- Source: DL 16/2017 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Operational transition of at most 90 days from the contract, ending earlier on the companies' communication of readiness. -/
def transitionEnd (contract : Date) (readiness : Option Date) : Nat :=
  match readiness with
  | some r => min (contract.toDays + 90) (max r.toDays contract.toDays)
  | none => contract.toDays + 90

/-- Source: DL 16/2017 [decreto] art. 61 n.º 4 (vigor 1900-01-01). Reimbursement to Águas do Norte: costs actually incurred within the transition period. -/
def transitionReimbursement (contract : Date) (readiness : Option Date) (costs : List (Date × Cents)) : Cents :=
  (costs.filter fun (d, _) => decide (contract.toDays ≤ d.toDays) && decide (d.toDays < transitionEnd contract readiness)).foldl
    (fun acc (_, c) => acc + c) 0

theorem transition_at_most_90 (c : Date) (r : Option Date) : transitionEnd c r ≤ c.toDays + 90 := by
  cases r with
  | none => simp [transitionEnd]
  | some _ => exact Nat.min_le_left _ _

end Law.Acts.DL_16_2017.P013
