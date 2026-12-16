import Law.Common

/-!
# Varios batch 1851: DL 282/2009 (Cooperativa António Sérgio), DL 8/2010 (mental-health continuing care),
# DL 30-B/2022 (Apoiar Indústrias Intensivas em Gás), DL 102/2023 (ULS), Lei 10/90 (tourism law: regulation),
# Lei 64/2017 (electromagnetic fields at work), Lei 121/2019 (Ordem dos Assistentes Sociais)

All text read from `data/dre.sqlite3` (via `tools/batches.py show` / `tools/show_article.py`).

## Articles formalized
* DL 282/2009 [corpo] art. 10 (State exit only by RCM, notice to the AG at least 180 days ahead), art. 12 (at
  least 25 % of net surpluses to mandatory reserves; further mandatory reserves by AG decision), art. 17
  (INSCOOP head acts until the Cooperative's organs are elected; extinction effective 10 days after entry into
  force = 2009-10-18).
* DL 8/2010 [corpo] art. 22 (five mandatory items of the individual care file; personal data only processed by
  health professionals or other staff bound by secrecy; access portaria within 90 days), art. 24 c) and d)
  (staff chart and internal rules at least 30 days before they apply; 90 days' notice of cessation, without
  prejudice to the time needed to rehouse residents), art. 31 (pilots within 12 months), art. 32 (regulation
  within 90 days), art. 33 (despacho 407/98 survives until reconversion; reconversion within 24 months).
* DL 30-B/2022 [corpo] art. 3 (eligibility conditions; gas costs ≥ 2 % of production value; price increase vs
  200 % of the 2021 average), art. 4 (40 % of units × (price − 2021 average), cap 500 000 €, advance ≤ 200 000 €,
  eligible period within 2022-02-01 .. 2023-12-31), art. 4-A (30 % of units × (price − 2 × average), 70 % unit cap
  after 2022-09-01, art. 4 units excluded, cap 2 000 000 €), art. 4-B (energy-intensive + negative EBITDA + cost
  ≥ 50 % of the loss; 50 %, capped at 80 % of the loss and 5 000 000 €), art. 5 (10-day decision deadline,
  suspended for clarifications, never after 2024-03-31; 15-day acceptance else caducity; first-come funding up to
  the budget), art. 7 (prohibitions from submission to 60 working days after the final payment request).
* DL 102/2023 [decreto] art. 9 (n.º 4 tracks for ACES workers, n.º 6 10-day window from publication, n.º 8 list
  within 30 days of entry into force), art. 10 (internal regulation within 120 days), art. 18 (which service
  commissions cease; executive committee until 2023-12-31; 60-day despacho; health-delegate coordinators:
  cessation iff several ACES merge, seniority order function > category > career, then designation).
* Lei 10/1990 [corpo] art. 32 (regulations within two years of publication; provisions needing them apply only
  once published).
* Lei 64/2017 [decreto] art. 2 a) (EMF: frequencies up to 300 GHz inclusive), art. 6 (waiver of the specific
  assessment n.º 2-3, update triggers n.º 5-6, very serious offence n.º 7).
* Lei 121/2019 [decreto] art. 3 (who the Ordem covers; transitional route until 2024-12-31 for > 10 years of
  practice on 2019-01-01), art. 4 (five-member installing committee, appointed within 60 days of entry into force,
  mandate at most one year unless extended with elections set), art. 5 e)-f) (elections convened ≥ 30 days before
  the end of the mandate; first council meeting within 15 days of results / appeal rulings).

Triaged: DL 48-A/2024 art. 1 (object clause only; reference-only).

## Modelling choices and readings
* Money in cents, rates in milli-percent. Support amounts are kept exact in units of 10⁻⁵ cent (`Cents × Rate`);
  caps are scaled by 100 000 to compare. Gas quantities are integers (MWh or any unit the aviso fixes), prices
  in cents per unit.
* "N dias" = calendar days after the trigger (`addDays`); "N meses / anos" = calendar months (`addMonths`, day
  clamped). "dias úteis" skip weekends and a caller-supplied holiday predicate.
* Entry into force: DL 282/2009 day after publication (art. 19, 2009-10-08); DL 102/2023 day after publication
  (art. 21, 2023-11-08), effects 2024-01-01 (art. 20); Lei 121/2019 30 days after publication (art. 9,
  2019-10-25). DL 8/2010 has no entry-into-force article in the DB: a parameter.
* DL 30-B/2022 arts. 4, 4-A, 4-B: the eligible cost is a sum over months; a month whose price is below the
  reference contributes 0 (reading: "variação"/"diferença" is an increase; the text does not net negative months).
* Art. 4-A n.º 7 / 4-B n.º 10: the 70 % cap is applied month by month against the homologous 2021 month (reading);
  n.º 8 / n.º 11 units already counted under art. 4 are removed first.
* Art. 4-B n.º 2 "aumento do custo elegível" is read as the n.º 5 eligible cost; loss = −EBITDA when negative.
* Art. 4-C (outside the batch, read from the DB) is encoded locally: 4 + 4-A ≤ 2 M€, 4 + 4-B ≤ 5 M€, 4-A and 4-B
  not cumulable.
* Art. 5 n.º 3 "considerando o momento da entrada … até ao limite orçamental": applications are funded in order
  of entry until the first that no longer fits (reading; an alternative skips it and continues).
* DL 8/2010 art. 33 n.º 4 gives no trigger for the 24 months: read as from entry into force.
* Lei 64/2017 art. 6 n.º 6 "periodicidade mínima de um ano" is read as "at least once a year".
* Lei 121/2019 art. 3 n.º 2: the holders of the two extinct degrees are covered without a practice condition
  (the text adds none); "há mais de 10 anos" is strict.

## Findings
None.

## Notes (not findings)
* DL 30-B/2022 art. 3 n.º 1 h) / n.º 2 require a declaration of the price increase over 200 % of the 2021
  average for every modality, while art. 4 n.º 3 pays on the increase over 100 %; h) is only a declaration
  (no threshold), so a firm with a negative h) figure can still get art. 4 support
  (`art4_positive_with_negative_art3_increase`). For the same month, the 4-A base never exceeds the art. 4 base
  (`cost4A_month_le_cost4`).
* Art. 4-C n.º 1 binds: arts. 4 and 4-A caps alone would allow 2,5 M€ (`art4C_cap_binds`). Art. 4-B n.º 12 omits
  "por empresa", but 4-C n.º 2 caps per firm anyway.
* Art. 4-B: an eligible firm always gets at least 25 % of its operating loss, up to the 5 M€ cap
  (`art4B_floor_quarter_loss`); the 80 % cap binds exactly when the cost exceeds 160 % of the loss
  (`art4B_loss_cap_binds_iff`).
* DL 102/2023 art. 9 n.º 2 refers to "números anteriores" with only n.º 1 before it; n.º 4 b) applies
  n.os 2, 3 and 5 to 7 but not n.º 8 (notification of the list), unlike c) (`track_b_omits_list_notification`).
  Read as drafting slips; the list of n.º 7 still includes those workers.
* DL 102/2023 art. 18 n.º 3: the executive committee's mandate ends the day before the ULS take effect
  (`exec_committee_ends_day_before_effects`).
* Lei 10/1990 art. 32: missing the two-year deadline has no stated consequence; entry into force follows
  publication only (`late_regulation_still_triggers`).

## Left out
* DL 282/2009 art. 12 n.º 2 content of additional reserves (AG decision, an input); the Código Cooperativo arts.
  96-97 reserves. DL 8/2010 art. 22 n.os 1, 3, 4, 6 (information-system design). Lei 64/2017 art. 6 n.º 1 list of
  factors (judgment) and the coima amounts for a "muito grave" offence (Labour Code, not read).
-/

namespace Law.Acts.Varios.P1851

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- A working day: Monday to Friday and not a holiday (holidays supplied by the caller). -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- The first working day strictly after `t` (searching at most a year ahead). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Date := go 366 (t.addDays 1)
where
  go : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if isWorkingDay holiday d then d else go n (d.addDays 1)

/-- The `k`-th working day after `t` (the day of `t` not counted). -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay holiday (addWorkingDays holiday t k)

/-! ## DL 282/2009 -/

/-- Publication of DL 282/2009 (DB header: DR n.º 194/2009, 2009-10-07). -/
def dl282Publication : Date := ⟨2009, 10, 7⟩

/-- Source: DL 282/2009 [corpo] art. 19 (vigor 1900-01-01). Entry into force the day after publication. -/
def dl282EntryIntoForce : Date := dl282Publication.addDays 1

/-- Source: DL 282/2009 [corpo] art. 10 (vigor 1900-01-01). The State's exit from the public-interest cooperative is valid only if decided by Council of Ministers resolution and communicated to the general assembly at least 180 days before it takes effect. -/
def stateExitValid (byCouncilResolution : Bool) (communicatedToAG effective : Date) : Bool :=
  byCouncilResolution && decide (communicatedToAG.addDays 180 ≤ effective)

/-- Source: DL 282/2009 [corpo] art. 12 n.º 1 (vigor 2017-04-05). At least 25 % of the year's net surplus goes to mandatory reserves (nothing when there is no surplus). -/
def reservesCompliant (netSurplus allocated : Cents) : Bool :=
  decide (25 * max netSurplus 0 ≤ 100 * allocated)

/-- Source: DL 282/2009 [corpo] art. 12 n.º 2 (vigor 2017-04-05). Other reserves count as mandatory only if the general assembly so decided; mandatory total = art. 12 n.º 1 allocation plus those. -/
def mandatoryReserves (n1Allocation extra : Cents) (agDecided : Bool) : Cents :=
  n1Allocation + (if agDecided then extra else 0)

/-- Source: DL 282/2009 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The INSCOOP head represents the State in running the Cooperative until its organs are elected. -/
def inscoopHeadInCharge (organsElected : Bool) : Bool := !organsElected

/-- Source: DL 282/2009 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The extinction of INSCOOP (art. 1) takes effect 10 days after entry into force. -/
def inscoopExtinctionEffective : Date := dl282EntryIntoForce.addDays 10

example : inscoopExtinctionEffective = ⟨2009, 10, 18⟩ := by decide +kernel

theorem reserves_quarter_suffices (s : Cents) (h : 0 ≤ s) : reservesCompliant s ((s + 3) / 4) = true := by
  unfold reservesCompliant Cents at *
  simp only [decide_eq_true_eq]
  omega

/-! ## DL 8/2010 -/

/-- Contents of the individual continuing-care file. -/
structure CareFile where
  admission : Bool
  discharge : Bool
  needsDiagnosis : Bool
  interventionPlan : Bool
  weeklyAssessment : Bool

/-- Source: DL 8/2010 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The individual file must contain admission, discharge information, needs diagnosis, individual plan and weekly assessment record. -/
def careFileComplete (f : CareFile) : Bool :=
  f.admission && f.discharge && f.needsDiagnosis && f.interventionPlan && f.weeklyAssessment

/-- Source: DL 8/2010 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Personal (incl. clinical) data of the file may only be processed by health professionals or other staff bound by professional secrecy. -/
def mayProcessCareData (healthProfessional otherBoundBySecrecy : Bool) : Bool :=
  healthProfessional || otherBoundBySecrecy

/-- Source: DL 8/2010 [corpo] art. 22 n.º 6 (vigor 1900-01-01). The access portaria is due within 90 days (of entry into force, a parameter). -/
def accessPortariaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DL 8/2010 [corpo] art. 24 c) (vigor 1900-01-01). Staff chart and internal regulation sent to the coordinating team at least 30 days before the regulation applies. -/
def internalRulesInTime (sent appliesFrom : Date) : Bool := decide (sent.addDays 30 ≤ appliesFrom)

/-- Source: DL 8/2010 [corpo] art. 24 d) (vigor 1900-01-01). Units may cease only after at least 90 days' notice and, in any case, once residents have been referred and placed. -/
def mayCease (notified cessation : Date) (residentsPlaced : Bool) : Bool :=
  decide (notified.addDays 90 ≤ cessation) && residentsPlaced

/-- Source: DL 8/2010 [corpo] art. 31 (vigor 1900-01-01). Pilot experiences are created within 12 months of entry into force. -/
def pilotInTime (entryIntoForce created : Date) : Bool := decide (created ≤ addMonths entryIntoForce 12)

/-- Source: DL 8/2010 [corpo] art. 32 (vigor 1900-01-01). Regulation due within 90 days after entry into force. -/
def dl8RegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DL 8/2010 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Despacho conjunto 407/98 still governs an existing mental-health response until it is reconverted. -/
def despacho407Applies (existingMentalHealthResponse reconverted : Bool) : Bool :=
  existingMentalHealthResponse && !reconverted

/-- Source: DL 8/2010 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Reconversion must be concluded within 24 months (read: from entry into force). -/
def reconversionDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 24

/-! ## DL 30-B/2022 -/

/-- Applicant data for art. 3. -/
structure GasApplicant where
  constituted : Date
  mainlandIndustrialEstablishment : Bool
  organisedAccounts : Bool
  taxAndSocialSecurityRegular : Bool
  equity2021 : Cents
  sectorInPortaria : Bool
  manufacturing : Bool
  energyIntensiveDeclared : Bool
  gasCost2021 : Cents
  productionValue2021 : Cents
  unitsDeclarationG : Bool
  priceIncreaseDeclarationH : Bool

/-- Source: DL 30-B/2022 [corpo] art. 3 n.º 1 f) ii) (vigor 1900-01-01). Natural-gas purchase costs at least 2 % of production value in 2021. -/
def gasIntensive (gasCost productionValue : Cents) : Bool := decide (2 * productionValue ≤ 100 * gasCost)

/-- Source: DL 30-B/2022 [corpo] art. 3 n.º 1 (vigor 1900-01-01). All eligibility conditions a) to h): constituted by 2021-01-01, mainland establishment, organised accounts, regular tax and contributions, positive equity on 2021-12-31, activity f) i) or ii), declarations g) and h). -/
def art3Eligible (a : GasApplicant) : Bool :=
  decide (a.constituted ≤ ⟨2021, 1, 1⟩) && a.mainlandIndustrialEstablishment && a.organisedAccounts
    && a.taxAndSocialSecurityRegular && decide (0 < a.equity2021)
    && (a.sectorInPortaria
        || (a.manufacturing && a.energyIntensiveDeclared && gasIntensive a.gasCost2021 a.productionValue2021))
    && a.unitsDeclarationG && a.priceIncreaseDeclarationH

/-- Source: DL 30-B/2022 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Price increase (per MWh): month price minus 200 % of the 2021 average price. -/
def art3PriceIncrease (monthPrice avg2021 : Int) : Int := monthPrice - 2 * avg2021

/-- One month of the eligible period. -/
structure GasMonth where
  units : Int          -- units bought from external suppliers as final consumer
  price : Int          -- net unit price paid that month (discounts in, non-consumption costs out)
  afterSept2022 : Bool -- consumption after 2022-09-01
  units2021 : Int      -- units bought in the homologous 2021 month
  unitsArt4 : Int      -- units already counted under art. 4

/-- Source: DL 30-B/2022 [corpo] art. 4 n.º 3 (vigor 2023-01-28). Month contribution: units × (price − 2021 average), an increase only. -/
def cost4Month (avg : Int) (m : GasMonth) : Int := m.units * max (m.price - avg) 0

/-- Source: DL 30-B/2022 [corpo] art. 4 n.º 3 (vigor 2023-01-28). Eligible cost of art. 4: sum of month contributions. -/
def cost4 (avg : Int) (ms : List GasMonth) : Int := (ms.map (cost4Month avg)).foldr (· + ·) 0

/-- Source: DL 30-B/2022 [corpo] art. 4 n.º 2 (vigor 2023-01-28). Support = 40 % of the eligible cost, capped (n.º 6) at 500 000 € per firm; units of 10⁻⁵ cent. -/
def support4 (cost : Cents) : Int := min (scaled (max cost 0) 40000) (50000000 * 100000)

/-- Source: DL 30-B/2022 [corpo] art. 4 n.º 7 (vigor 2023-01-28). Advance on estimates at most 200 000 € per firm. -/
def advanceOk (advance : Cents) : Bool := decide (advance ≤ 20000000)

/-- Source: DL 30-B/2022 [corpo] art. 4 n.º 5 (vigor 2023-01-28). The eligible period set by the aviso must lie within 2022-02-01 .. 2023-12-31 (same in art. 4-A n.º 5 and 4-B n.º 8). -/
def eligiblePeriodOk (start stop : Date) : Bool :=
  decide (⟨2022, 2, 1⟩ ≤ start) && decide (start ≤ stop) && decide (stop ≤ (⟨2023, 12, 31⟩ : Date))

/-- Source: DL 30-B/2022 [corpo] art. 4-A n.º 7 (vigor 2023-01-28). Units counted: art. 4 units removed (n.º 8); after 2022-09-01 at most 70 % of the homologous 2021 units. -/
def countedUnits (m : GasMonth) : Int :=
  let u := max (m.units - m.unitsArt4) 0
  if m.afterSept2022 then min u (m.units2021 * 70 / 100) else u

/-- Source: DL 30-B/2022 [corpo] art. 4-A n.º 3 (vigor 2023-01-28). Month contribution: counted units × (price − 200 % of the 2021 average), an increase only. Also art. 4-B n.º 5. -/
def cost2xMonth (avg : Int) (m : GasMonth) : Int := countedUnits m * max (m.price - 2 * avg) 0

/-- Source: DL 30-B/2022 [corpo] art. 4-A n.º 3 (vigor 2023-01-28). Eligible cost of 4-A (same formula for 4-B n.º 5, n.º 10, n.º 11). -/
def cost2x (avg : Int) (ms : List GasMonth) : Int := (ms.map (cost2xMonth avg)).foldr (· + ·) 0

/-- Source: DL 30-B/2022 [corpo] art. 4-A n.º 2 (vigor 2023-01-28). Support = 30 % of the eligible cost, capped (n.º 9) at 2 000 000 € per firm; units of 10⁻⁵ cent. -/
def support4A (cost : Cents) : Int := min (scaled (max cost 0) 30000) (200000000 * 100000)

/-- Source: DL 30-B/2022 [corpo] art. 4-B n.º 2 (vigor 2023-01-28). Eligible for 4-B: art. 3 met, energy-intensive firm, negative EBITDA over the eligible period (n.º 7), and eligible cost at least 50 % of the operating loss. -/
def art4BEligible (art3 energyIntensive : Bool) (ebitda cost : Cents) : Bool :=
  art3 && energyIntensive && decide (ebitda < 0) && decide (50 * (-ebitda) ≤ 100 * cost)

/-- Source: DL 30-B/2022 [corpo] art. 4-B n.º 3 (vigor 2023-01-28). Support = 50 % of the eligible cost, not above 80 % of the loss (n.º 4) nor 5 000 000 € (n.º 12); units of 10⁻⁵ cent. -/
def support4B (ebitda cost : Cents) : Int :=
  min (min (scaled (max cost 0) 50000) (scaled (max (-ebitda) 0) 80000)) (500000000 * 100000)

/-- Source: DL 30-B/2022 [corpo] art. 4-C (vigor 2023-01-28). Combined caps per firm: art. 4 + 4-A ≤ 2 M€, art. 4 + 4-B ≤ 5 M€, and 4-A and 4-B not cumulable (amounts in cents). -/
def combinedOk (a b c : Cents) : Bool :=
  decide (a + b ≤ 200000000) && decide (a + c ≤ 500000000) && (b == 0 || c == 0)

theorem cost4A_month_le_cost4 (avg : Int) (m : GasMonth) (havg : 0 ≤ avg) (hu : 0 ≤ m.units)
    (h4 : 0 ≤ m.unitsArt4) :
    cost2xMonth avg m ≤ cost4Month avg m := by
  unfold cost2xMonth cost4Month countedUnits
  have hd : max (m.price - 2 * avg) 0 ≤ max (m.price - avg) 0 := by omega
  have hd0 : 0 ≤ max (m.price - 2 * avg) 0 := by omega
  have hc : (if m.afterSept2022 then min (max (m.units - m.unitsArt4) 0) (m.units2021 * 70 / 100)
      else max (m.units - m.unitsArt4) 0) ≤ m.units := by split <;> omega
  have hu' : 0 ≤ m.units := hu
  calc _ ≤ m.units * max (m.price - 2 * avg) 0 := Int.mul_le_mul_of_nonneg_right hc hd0
    _ ≤ m.units * max (m.price - avg) 0 := Int.mul_le_mul_of_nonneg_left hd hu'

theorem art4_positive_with_negative_art3_increase :
    let m : GasMonth := ⟨100, 150, false, 100, 0⟩
    art3PriceIncrease m.price 100 < 0 ∧ 0 < support4 (cost4 100 [m]) := by decide

theorem art4C_cap_binds :
    support4 (2000000000) + support4A (100000000000) = 250000000 * 100000 ∧
    combinedOk 50000000 200000000 0 = false := by decide

theorem art4B_floor_quarter_loss (ebitda cost : Cents) (h : art4BEligible true true ebitda cost = true) :
    min ((-ebitda) * 25000) (500000000 * 100000) ≤ support4B ebitda cost := by
  unfold art4BEligible at h
  unfold support4B scaled Cents at *
  simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  have hc : 0 ≤ cost := by omega
  rw [Int.max_eq_left hc, Int.max_eq_left (by omega)]
  have e1 : (-ebitda) * 25000 ≤ cost * 50000 := by omega
  have e2 : (-ebitda) * 25000 ≤ (-ebitda) * 80000 := by omega
  omega

theorem art4B_loss_cap_binds_iff (ebitda cost : Cents) (he : ebitda < 0) (hc : 0 ≤ cost) :
    scaled (max (-ebitda) 0) 80000 < scaled (max cost 0) 50000 ↔ 160 * (-ebitda) < 100 * cost := by
  unfold scaled Cents at *
  rw [Int.max_eq_left hc, Int.max_eq_left (by omega)]
  omega

/-- Source: DL 30-B/2022 [corpo] art. 5 n.º 4 (vigor 2023-01-28). Decision due 10 days after submission, extended by days suspended awaiting clarifications (n.º 5), never after 2024-03-31. -/
def decisionDeadline (submitted : Date) (suspendedDays : Nat) : Date :=
  dmin (submitted.addDays (10 + suspendedDays)) ⟨2024, 3, 31⟩

/-- Source: DL 30-B/2022 [corpo] art. 5 n.º 7 (vigor 2023-01-28). The approval stands only if the acceptance term is confirmed within 15 days of notification; otherwise it lapses. -/
def approvalStands (notified : Date) (confirmed : Option Date) : Bool :=
  match confirmed with
  | some c => decide (notified ≤ c) && decide (c ≤ notified.addDays 15)
  | none => false

/-- Source: DL 30-B/2022 [corpo] art. 5 n.º 3 (vigor 2023-01-28). Eligible applications (amounts in order of entry) funded first-come until the aviso budget is exhausted; returns how many are funded. -/
def fundedCount (budget : Cents) : List Cents → Nat
  | [] => 0
  | a :: rest => if a ≤ budget then fundedCount (budget - a) rest + 1 else 0

theorem decision_never_after_march_2024 (s : Date) (k : Nat) : decisionDeadline s k ≤ ⟨2024, 3, 31⟩ := by
  unfold decisionDeadline dmin
  split
  · assumption
  · show (Date.key _ ≤ Date.key _); exact Nat.le_refl _

/-- Conduct restricted by art. 7. -/
inductive GasConduct
  | profitDistribution
  | collectiveDismissal
  | jobExtinctionDismissal
  | inadaptationDismissal
  | startDismissalProcedure
  | ceaseActivity
  | other
  deriving DecidableEq, Repr

/-- Source: DL 30-B/2022 [corpo] art. 7 (vigor 1900-01-01). Conduct a)-c) is forbidden from submission of the application until 60 working days after the final payment request. -/
def art7Breach (holiday : Date → Bool) (submitted finalPaymentRequest act : Date) (c : GasConduct) : Bool :=
  c != .other && decide (submitted ≤ act)
    && decide (act ≤ addWorkingDays holiday finalPaymentRequest 60)

/-! ## DL 102/2023 -/

/-- Publication of DL 102/2023 (DB header: DR n.º 215/2023, 2023-11-07). -/
def dl102Publication : Date := ⟨2023, 11, 7⟩

/-- Source: DL 102/2023 [decreto] art. 21 (vigor 1900-01-01). Entry into force the day after publication. -/
def dl102EntryIntoForce : Date := dl102Publication.addDays 1

/-- Source: DL 102/2023 [decreto] art. 20 (vigor 1900-01-01). Effects from 2024-01-01 (save arts. 16, 17 and art. 18 n.os 3-4). -/
def dl102Effects : Date := ⟨2024, 1, 1⟩

/-- Source: DL 102/2023 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Paragraphs of art. 9 applying to an ACES / health-centre worker: a) operational assistant in an ACES already transferred to the municipality stays in the municipal staff map (none apply); b) other operational assistants: n.os 2, 3, 5-7; c) other careers: n.os 2, 3, 5-8. -/
def art9ParagraphsApplying (operationalAssistant acesTransferredToMunicipality : Bool) : List Nat :=
  if operationalAssistant then
    if acesTransferredToMunicipality then [] else [2, 3, 5, 6, 7]
  else [2, 3, 5, 6, 7, 8]

/-- Source: DL 102/2023 [decreto] art. 9 n.º 4 a) (vigor 1900-01-01). The worker stays in the municipal staff map while working at the ULS. -/
def staysInMunicipalMap (operationalAssistant acesTransferredToMunicipality : Bool) : Bool :=
  operationalAssistant && acesTransferredToMunicipality

/-- Source: DL 102/2023 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Preference of locality declared within 10 days of publication. -/
def preferenceDeadline : Date := dl102Publication.addDays 10

/-- Source: DL 102/2023 [decreto] art. 9 n.º 8 (vigor 1900-01-01). Nominative list notified and published within 30 days of entry into force. -/
def nominativeListDeadline : Date := dl102EntryIntoForce.addDays 30

/-- Source: DL 102/2023 [decreto] art. 10 n.º 1 (vigor 1900-01-01). ULS internal regulation submitted for homologation within 120 days of entry into force. -/
def internalRegulationDeadline : Date := dl102EntryIntoForce.addDays 120

example : preferenceDeadline = ⟨2023, 11, 17⟩ := by decide +kernel
example : nominativeListDeadline = ⟨2023, 12, 8⟩ := by decide +kernel
example : internalRegulationDeadline = ⟨2024, 3, 7⟩ := by decide +kernel

theorem track_b_omits_list_notification :
    8 ∉ art9ParagraphsApplying true false ∧ 8 ∈ art9ParagraphsApplying false false := by decide

/-- Who holds a service commission (art. 18 n.º 1). -/
inductive CommissionHolder
  | extinctServiceBoardMember
  | acesExecutiveDirector
  | otherManager
  deriving DecidableEq, Repr

/-- Source: DL 102/2023 [decreto] art. 18 n.º 1 (vigor 2024-10-01). The restructuring ends a service commission only for board members of extinct services and ACES executive directors (on the effects date), or by reasoned decision to reorient management. -/
def commissionCeases (h : CommissionHolder) (reasonedReorientation : Bool) : Bool :=
  h != .otherManager || reasonedReorientation

/-- Source: DL 102/2023 [decreto] art. 18 n.º 3 (vigor 2024-10-01). The executive committee of each ULS sits from entry into force until 2023-12-31. -/
def execCommitteeActive (t : Date) : Bool :=
  decide (dl102EntryIntoForce ≤ t) && decide (t ≤ (⟨2023, 12, 31⟩ : Date))

/-- Source: DL 102/2023 [decreto] art. 18 n.º 7 (vigor 2024-10-01). Despacho on the DE-SNS advisory council within 60 days of entry into force. -/
def advisoryCouncilDeadline : Date := dl102EntryIntoForce.addDays 60

theorem exec_committee_ends_day_before_effects :
    execCommitteeActive ⟨2023, 12, 31⟩ = true ∧ execCommitteeActive dl102Effects = false ∧
    (⟨2023, 12, 31⟩ : Date).addDays 1 = dl102Effects := by decide +kernel

/-- Seniority of a health-delegate coordinator, in days: in the function, in the category, in the career. -/
structure Seniority where
  function : Nat
  category : Nat
  career : Nat
  deriving DecidableEq, Repr

/-- Lexicographic seniority order of art. 18 n.º 9 ("sucessivamente"). -/
def outranks (a b : Seniority) : Bool :=
  a.function > b.function
    || (a.function == b.function && (a.category > b.category
        || (a.category == b.category && a.career > b.career)))

/-- Source: DL 102/2023 [decreto] art. 18 n.º 8 (vigor 2024-10-01). A coordinator's commission ceases only if more than one ACES is merged into the ULS. -/
def coordinatorCommissionCeases (acesMerged : Nat) : Bool := decide (1 < acesMerged)

/-- Source: DL 102/2023 [decreto] art. 18 n.º 9 (vigor 2024-10-01). Candidate `c` stays as coordinator if no other outranks it and, where one ties on all three seniorities, `c` is the one designated by the regional delegate. -/
def staysAsCoordinator (c : Seniority) (others : List Seniority) (designated : Bool) : Bool :=
  others.all (fun o => !outranks o c) && (designated || others.all (fun o => o != c))

theorem outranks_asymm (a b : Seniority) : outranks a b = true → outranks b a = false := by
  intro h
  simp only [outranks, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  simp only [outranks, Bool.or_eq_false_iff, Bool.and_eq_false_iff, beq_eq_false_iff_ne,
    decide_eq_false_iff_not, ne_eq]
  omega

/-! ## Lei 10/1990 -/

/-- Publication of Lei 10/90 (DB header: DR n.º 64/1990, 1990-03-17). -/
def lei10Publication : Date := ⟨1990, 3, 17⟩

/-- Source: Lei 10/1990 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Implementing diplomas due within two years of publication. -/
def lei10RegulationDeadline : Date := addMonths lei10Publication 24

/-- Source: Lei 10/1990 [corpo] art. 32 n.º 2 (vigor 1900-01-01). A provision that needs an implementing diploma applies only from that diploma's publication. -/
def lei10ProvisionInForce (needsDiploma : Bool) (diplomaPublished : Option Date) (t : Date) : Bool :=
  if needsDiploma then
    match diplomaPublished with
    | some p => decide (p ≤ t)
    | none => false
  else true

theorem late_regulation_still_triggers :
    lei10RegulationDeadline = ⟨1992, 3, 17⟩ ∧
    lei10ProvisionInForce true (some ⟨1995, 1, 1⟩) ⟨1995, 1, 1⟩ = true := by decide

/-! ## Lei 64/2017 -/

/-- Source: Lei 64/2017 [decreto] art. 2 a) (vigor 1900-01-01). Electromagnetic fields: static or time-varying fields with frequencies up to 300 GHz (inclusive), in Hz. -/
def isEMF (frequencyHz : Nat) : Bool := decide (frequencyHz ≤ 300000000000)

/-- Source: Lei 64/2017 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The n.º 2 conditions are deemed met if public-use equipment is used as intended, conforms to stricter product law, and no other equipment is used. -/
def publicEquipmentPresumption (usedAsIntended conformsStricter noOtherEquipment : Bool) : Bool :=
  usedAsIntended && conformsStricter && noOtherEquipment

/-- Source: Lei 64/2017 [decreto] art. 6 n.º 2 (vigor 1900-01-01). No specific assessment of exposure in workplaces open to the public if public-exposure compliance is shown, those limits are respected for workers and there is no risk (or the n.º 3 presumption applies). -/
def specificAssessmentWaived (publicCompliance respectedForWorkers noRisk : Bool)
    (usedAsIntended conformsStricter noOtherEquipment : Bool) : Bool :=
  (publicCompliance && respectedForWorkers && noRisk)
    || publicEquipmentPresumption usedAsIntended conformsStricter noOtherEquipment

/-- Source: Lei 64/2017 [decreto] art. 6 n.º 5 (vigor 1900-01-01). The assessment must be updated on significant change or when health surveillance shows the need; and (n.º 6) at least yearly where exposure limit values are reached or exceeded. -/
def assessmentUpdateDue (lastAssessment today : Date) (significantChange surveillanceNeed vleReached : Bool) :
    Bool :=
  significantChange || surveillanceNeed || (vleReached && decide (addMonths lastAssessment 12 ≤ today))

/-- Offence grades. -/
inductive OffenceGrade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 64/2017 [decreto] art. 6 n.º 7 (vigor 1900-01-01). Any breach of art. 6 is a very serious offence. -/
def art6OffenceGrade : OffenceGrade := .muitoGrave

/-! ## Lei 121/2019 -/

/-- Publication of Lei 121/2019 (DB header: DR n.º 184/2019, 2019-09-25). -/
def lei121Publication : Date := ⟨2019, 9, 25⟩

/-- Source: Lei 121/2019 [decreto] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei121EntryIntoForce : Date := lei121Publication.addDays 30

/-- Applicant for inscription. -/
structure SocialWorker where
  socialWorkDegreeRecognised : Bool
  practisesAsSocialWorker : Bool
  extinctDegreeHolder : Bool      -- Política Social (ISCSP) or Trabalho Social (UTAD)
  practiceStart : Option Date
  adequateTraining : Bool
  requestDate : Date

/-- Source: Lei 121/2019 [decreto] art. 3 (vigor 2024-03-01). Covered: recognised licenciatura in Serviço Social and practice as assistente social (n.º 1); holders of the two extinct degrees (n.º 2); or, requesting by 2024-12-31, those practising for more than 10 years on 2019-01-01 with adequate training (n.º 3). -/
def coveredByOrdem (w : SocialWorker) : Bool :=
  (w.socialWorkDegreeRecognised && w.practisesAsSocialWorker) || w.extinctDegreeHolder
    || (decide (w.requestDate ≤ (⟨2024, 12, 31⟩ : Date)) && w.adequateTraining
        && match w.practiceStart with
           | some s => decide (addMonths s 120 < (⟨2019, 1, 1⟩ : Date))
           | none => false)

theorem transitional_route_closed (w : SocialWorker) (hd : ¬ w.socialWorkDegreeRecognised = true ∨
    ¬ w.practisesAsSocialWorker = true) (he : w.extinctDegreeHolder = false)
    (hr : (⟨2024, 12, 31⟩ : Date) < w.requestDate) : coveredByOrdem w = false := by
  unfold coveredByOrdem
  have : decide (w.requestDate ≤ (⟨2024, 12, 31⟩ : Date)) = false := by
    simp only [decide_eq_false_iff_not]
    show ¬ (Date.key _ ≤ Date.key _)
    exact Nat.not_le_of_lt hr
  rw [this, he]
  cases h1 : w.socialWorkDegreeRecognised <;> cases h2 : w.practisesAsSocialWorker <;> simp_all

/-- Source: Lei 121/2019 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The installing committee has five members, the president included. -/
def committeeSizeOk (members : Nat) : Bool := members == 5

/-- Source: Lei 121/2019 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Appointment within 60 days after entry into force. -/
def committeeAppointmentDeadline : Date := lei121EntryIntoForce.addDays 60

example : committeeAppointmentDeadline = ⟨2019, 12, 24⟩ := by decide +kernel

/-- Source: Lei 121/2019 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The committee's mandate runs from appointment for at most one year, ends at the investiture of the national organs, and may be extended by the minister together with setting the election date (n.º 6). -/
def committeeActive (appointed t : Date) (investiture : Option Date) (extendedWithElectionDate : Bool) : Bool :=
  decide (appointed ≤ t)
    && (match investiture with | some i => decide (t < i) | none => true)
    && (decide (t < addMonths appointed 12) || extendedWithElectionDate)

/-- Source: Lei 121/2019 [decreto] art. 5 n.º 1 e) (vigor 1900-01-01). First elections convened at least 30 days before the end of the committee's mandate. -/
def electionsConvenedInTime (convened mandateEnd : Date) : Bool := decide (convened.addDays 30 ≤ mandateEnd)

/-- Source: Lei 121/2019 [decreto] art. 5 n.º 1 f) (vigor 1900-01-01). First general-council meeting within 15 days after the results, or after the appeal rulings if there are appeals. -/
def firstMeetingInTime (results : Date) (appealsDecided : Option Date) (meeting : Date) : Bool :=
  let base := appealsDecided.getD results
  decide (base ≤ meeting) && decide (meeting ≤ base.addDays 15)

end Law.Acts.Varios.P1851
