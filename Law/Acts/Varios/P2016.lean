import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Varios 2016: PROF regulations (Alentejo, Centro Interior, Centro Litoral), Estatuto da Agricultura
# Familiar, electronic prescription transition, waste-to-energy tariff, COVID-19 rapid tests, Mosaico agroflorestal

## Articles formalized
* Portaria 54/2019 (PROF Alentejo), 55/2019 (PROF Centro Interior), 56/2019 (PROF Centro Litoral), Anexo:
  - art. 3 (definitions): the measurable ones — «áreas contíguas» (gap ≤ 2 m), «manchas contínuas demasiado
    extensas» (≥ 350 ha, continuous or contiguous), «povoamentos florestais» (cover ≥ 10 %, height > 5 m at
    maturity, area ≥ 0,5 ha, minimum width);
  - art. 37 / 29 / 37 (explorations subject to a PGF: public and community ones; private ones from 25 ha in the
    two Centro regions and from 100 ha in Alentejo; exclusion when bound by the PGF of a ZIF);
  - art. 43 / 35 / 43 (maximum 20-year validity from publication, 2019-02-11);
  - art. 45 / 37 / 45 (unrevised PGFs keep effect for at most three years after the PROF approval).
* Portaria 390/2019 art. 3: exemption of "inadaptados" prescribers; 30-day deadlines for the Ordens and SPMS;
  annual re-verification.
* Portaria 73/2019 art. 4 (decision in 20 business days), art. 5 (renewal every 3 years from issue; reissue
  within 10 business days), art. 8 (communication of changes within 10 business days).
* Portaria 244/2020 art. 2 (tariff = MIBEL price + bonus × yearly coefficient, halved on PERSU non-compliance;
  validity) and art. 3 (annual ERSE computation; Fundo Ambiental pays up to the budget by 31 December of the
  following year, the remainder is borne by the SEN).
* Portaria 138-B/2021 art. 4 (100 % of the maximum price, at most 4 tests per calendar month and user,
  exclusions, authorised sites) and art. 9 (in force 1 July – 30 September 2021, unless extended).
* Portaria 331/2021 art. 8 (no payment request in PU 2022 ends the action 7.9 commitments without repayment;
  commitments started in 2022 last one year).

## Modelling choices and readings
* Areas are in ares (1 ha = 100 a), lengths in centimetres, so every threshold is an exact natural number.
* Day counts are `Date.toDays` numbers counted with `Law.Prazos.addC`; "dias úteis" use `Cal.biz`. Portaria
  390/2019 art. 3 says "30 dias" unqualified: `periodEnd` has a flag for business days (CPA reading) vs continuous
  days; `businessReading_ge` shows the business reading never ends earlier.
* Periods in years (20-year PROF validity, 3-year PGF transition, 3-year renewal) use `Law.Prazos.addMonths`
  (CC 279 c)). The PROF approval date is not in the text: it is a parameter. The 20 and the three
  years are lengths of validity or effect and do not pass from a Sunday or holiday.
* PROF art. 37 n.º 3 (ZIF exclusion) is read as applying to every exploration, n.º 1 included, since it names
  "as explorações florestais e agroflorestais" without restriction.
* Portaria 244/2020 art. 2 n.º 1: "bonificação correspondente à diferença entre este e a tarifa" is encoded as the
  signed difference (Anexo II tariff − market price); `negative_bonus_when_market_above` shows that if the market
  price exceeds the Anexo II tariff the signed reading lowers the tariff below market. The Anexo II tariff and the
  market price are inputs. Coefficients are `Rate` (milli-percent, 1 = 100000).
* Portaria 138-B/2021 art. 4: days since vaccination / since the positive TAAN are inputs; "há pelo menos 14 dias"
  is `14 ≤ d`, "há mais de 11 dias e menos de 180 dias" is `11 < d < 180`.
* Portaria 244/2020 art. 3 n.º 4: a last day on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`).
* The same for the deadlines for an act: Portaria 390/2019 art. 3 n.ºs 2-3 (the two periods of 30
  days) and Portaria 73/2019 art. 5 (the three-year "prazo de renovação"; other reading: a validity
  of the title, which would not pass). The yearly check of Portaria 390/2019 is a periodicity and
  does not pass.

## Findings
None.

## Notes (not findings)
* DB artefact, Portaria 244/2020 art. 2: the consolidated text in the DB mixes the original 2020 wording with the
  Portaria 40/2024 amendment. Portaria 308-C/2020 [decreto] art. 1 (read in the DB) had set a) 1 em 2020 e em 2021,
  b) 0,75 em 2022, c) 0,50 em 2023, d) 0,25 em 2024, n.º 3 "a partir de 1 de janeiro de 2021", a new n.º 4 (yearly
  check of the PERSU targets) and n.º 5 (tariff until 31-12-2024); Portaria 40/2024 [decreto] art. 2 kept a)-c),
  n.ºs 3-4 ("[...]") and replaced d) and n.º 5, adding n.º 6. The DB text instead shows the original a) 1 em 2020,
  b) 0,75 em 2021, c) 0,50 em 2022, an original n.º 4 "vigora até 31 de dezembro de 2023" next to the new n.º 5
  "até 30 de junho de 2024", and no coefficient for 2023. Both tables are encoded (`coefDB`, `coefAmended`);
  `coef_db_vs_amended` and `db_text_no_coef_2023` show where they differ, and `validity_conflict_db` shows the
  apparent n.º 4 / n.º 5 conflict for the first half of 2024. These are not findings: the amending acts resolve them.
* Portaria 55/2019 art. 3 v) requires a width "não inferior a 2 metros" for a povoamento, where the sibling
  Portarias 54/2019 and 56/2019 (same day, same wording otherwise) say 20 metres (`povoamento_width_differs`).
  Likely a slip; the definition is only used incidentally in art. 12 of that regulation, so it is a note.
* Portaria 56/2019 art. 3 x) and 55/2019 art. 3 x) differ in wording ("areias no Litoral marítimo" / "areias");
  no measurable rule.
* Portaria 390/2019 art. 3 n.ºs 4-5 (training modules, communication) carry no decidable condition.

## Left out
Purely descriptive definitions in art. 3 (functions, models, normas), the indicators articles (triaged), the
content of the Documento Estratégico, the contract between the CUR and producers (art. 3 n.ºs 5-6, procedural),
the TRAg reporting to SINAVElab (art. 4 n.º 5).
-/

namespace Law.Acts.Varios.P2016

open Law Law.Prazos

/-! ## PROF regulations: definitions -/

/-- The three regional forest management programmes in this batch. -/
inductive Prof
  | alentejo        -- Portaria 54/2019
  | centroInterior  -- Portaria 55/2019
  | centroLitoral   -- Portaria 56/2019
  deriving DecidableEq, Repr

/-- «Áreas contíguas»: confining areas, or areas separated by roads, paths or watercourses of width ≤ 2 m
(gap given in cm; 0 = confining).
Source: Portaria 54/2019 [anexo] art. 3 a) (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 3 a) (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 3 a) (vigor 1900-01-01). -/
def contiguous (gapCm : Nat) : Bool := decide (gapCm ≤ 200)

/-- «Manchas contínuas demasiado extensas de eucalipto e ou pinheiro-bravo»: patches of those species, each
separated from the next by a gap (cm) that keeps them contiguous, with total area ≥ 350 ha (35000 a).
`patches` are the areas in ares, `gaps` the separations between consecutive patches.
Source: Portaria 54/2019 [anexo] art. 3 p) (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 3 p) (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 3 p) (vigor 1900-01-01). -/
def excessiveStand (patches gaps : List Nat) : Bool :=
  gaps.all contiguous && decide (35000 ≤ patches.foldr (· + ·) 0)

/-- Separations of 2 m keep two 175 ha patches one excessive stand; 2,01 m splits them. -/
theorem excessiveStand_gap_cliff :
    excessiveStand [17500, 17500] [200] = true ∧ excessiveStand [17500, 17500] [201] = false := by decide

/-- Minimum width (cm) of a «povoamento florestal»: 20 m in Alentejo and Centro Litoral, 2 m in Centro Interior.
Source: Portaria 54/2019 [anexo] art. 3 v) (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 3 v) (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 3 v) (vigor 1900-01-01). -/
def minWidthCm : Prof → Nat
  | .alentejo => 2000
  | .centroInterior => 200
  | .centroLitoral => 2000

/-- A stand of forest trees, as measured. -/
structure Stand where
  coverPct : Nat        -- tree cover, %
  heightCmMature : Nat  -- height at maturity, cm
  areaAres : Nat
  widthCm : Nat
  deriving Repr

/-- «Povoamentos florestais»: cover ≥ 10 %, height > 5 m (at maturity), area ≥ 0,5 ha, width ≥ the regional
minimum. Recent plantations count (height is at maturity).
Source: Portaria 54/2019 [anexo] art. 3 v) (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 3 v) (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 3 v) (vigor 1900-01-01). -/
def povoamento (p : Prof) (s : Stand) : Bool :=
  decide (10 ≤ s.coverPct) && decide (500 < s.heightCmMature) && decide (50 ≤ s.areaAres) &&
    decide (minWidthCm p ≤ s.widthCm)

/-- Note (not a finding): every povoamento of Alentejo / Centro Litoral is one in Centro Interior, but a strip
10 m wide qualifies only in Centro Interior. -/
theorem povoamento_width_differs :
    (∀ s, povoamento .centroLitoral s = true → povoamento .centroInterior s = true) ∧
    (∀ s, povoamento .alentejo s = povoamento .centroLitoral s) ∧
    povoamento .centroInterior ⟨30, 1500, 100, 1000⟩ = true ∧
    povoamento .centroLitoral ⟨30, 1500, 100, 1000⟩ = false := by
  refine ⟨fun s h => ?_, fun s => rfl, by decide, by decide⟩
  simp [povoamento, minWidthCm] at *
  omega

/-! ## PROF regulations: explorations subject to a PGF -/

structure Exploracao where
  publicOrCommunity : Bool   -- public or community, as defined in art. 5 of the Lei de Bases
  areaAres : Nat
  boundByZifPgf : Bool       -- bound by the PGF of a ZIF covering the exploration
  deriving Repr

/-- Area (ares) from which a private exploration must have a PGF: 100 ha in Alentejo, 25 ha in the Centro regions.
Source: Portaria 54/2019 [anexo] art. 37 n.º 2 (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 29 n.º 2 (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 37 n.º 2 (vigor 1900-01-01). -/
def pgfThresholdAres : Prof → Nat
  | .alentejo => 10000
  | .centroInterior => 2500
  | .centroLitoral => 2500

/-- Subject to a PGF: public/community explorations, or private ones at or above the threshold, unless bound by
the PGF of a ZIF covering the area (n.º 3, read as applying to all).
Source: Portaria 54/2019 [anexo] art. 37 n.ºs 1-3 (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 29 n.ºs 1-3 (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 37 n.ºs 1-3 (vigor 1900-01-01). -/
def subjectToPgf (p : Prof) (e : Exploracao) : Bool :=
  !e.boundByZifPgf && (e.publicOrCommunity || decide (pgfThresholdAres p ≤ e.areaAres))

/-- Alentejo is the least demanding: anything subject there is subject in the Centro regions; private
explorations of 25 ha up to (excluding) 100 ha are subject only in the Centro regions. -/
theorem alentejo_threshold_gap :
    (∀ e p, subjectToPgf .alentejo e = true → subjectToPgf p e = true) ∧
    (∀ e, e.publicOrCommunity = false → e.boundByZifPgf = false → 2500 ≤ e.areaAres → e.areaAres < 10000 →
      subjectToPgf .alentejo e = false ∧ subjectToPgf .centroInterior e = true ∧
      subjectToPgf .centroLitoral e = true) := by
  refine ⟨fun e p h => ?_, fun e h1 h2 h3 h4 => ?_⟩
  · rcases e with ⟨pc, ar, z⟩
    cases p <;> cases pc <;> cases z <;> simp [subjectToPgf, pgfThresholdAres] at * <;> omega
  · simp [subjectToPgf, pgfThresholdAres, h1, h2]; omega

/-- The obligation is monotone in area. -/
theorem subjectToPgf_mono_area (p : Prof) (e : Exploracao) (a : Nat) (h : e.areaAres ≤ a)
    (hs : subjectToPgf p e = true) : subjectToPgf p { e with areaAres := a } = true := by
  simp [subjectToPgf] at *
  rcases hs with ⟨hz, hs⟩
  refine ⟨hz, ?_⟩
  rcases hs with hs | hs
  · exact Or.inl hs
  · exact Or.inr (Nat.le_trans hs h)

/-! ## PROF regulations: validity and transition of PGFs -/

/-- Publication date of the three Portarias (Diário da República n.º 29/2019, 2019-02-11). -/
def profPublication : Date := ⟨2019, 2, 11⟩

/-- Maximum validity: 20 years counted from publication. The PROF may be replaced earlier (`replaced`).
Source: Portaria 54/2019 [anexo] art. 43 (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 35 (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 43 (vigor 1900-01-01). -/
def profMaxEnd : Date := addMonths profPublication (20 * 12)

def profInForce (replaced : Bool) (t : Date) : Bool :=
  !replaced && decide (profPublication ≤ t) && decide (t ≤ profMaxEnd)

example : profMaxEnd = ⟨2039, 2, 11⟩ := by decide

/-- An existing PGF must take the PROF on board at its first amendment or revision; an unrevised PGF keeps
effect for at most three years after the PROF approval (`approval` is a parameter).
Source: Portaria 54/2019 [anexo] art. 45 n.ºs 1-2 (vigor 1900-01-01).
Source: Portaria 55/2019 [anexo] art. 37 n.ºs 1-2 (vigor 1900-01-01).
Source: Portaria 56/2019 [anexo] art. 45 n.ºs 1-2 (vigor 1900-01-01). -/
def unrevisedPgfEnd (approval : Date) : Date := addMonths approval 36

def pgfHasEffect (approval : Date) (revisedSinceApproval : Bool) (t : Date) : Bool :=
  revisedSinceApproval || decide (t ≤ unrevisedPgfEnd approval)

/-- The revision must follow the PROF orientations (n.º 1). -/
def revisionCompliant (followsProf : Bool) : Bool := followsProf

/-- If approval coincides with publication, the transition ends on 2022-02-11. -/
example : unrevisedPgfEnd profPublication = ⟨2022, 2, 11⟩ := by decide

/-! ## Portaria 390/2019 art. 3: inadaptados prescribers -/

/-- End of a period of `n` days after day `s`: business days (`Cal.biz`) or continuous days. -/
def periodEnd (C : Cal) (business : Bool) (s n : Nat) : Nat :=
  if business then addC C.biz s n else s + n

theorem businessReading_ge (C : Cal) (s n : Nat) : periodEnd C false s n ≤ periodEnd C true s n := by
  unfold periodEnd
  have h := addC_sub C.biz (fun _ => true) (fun _ _ => rfl) s n
  rw [addC_all] at h
  simpa using h

/-- The amendment does not apply to prescribers both referenced by their Ordem and confirmed by SPMS as unadapted.
Source: Portaria 390/2019 [corpo] art. 3 n.º 1 (vigor 2022-07-13). -/
def amendmentApplies (referencedByOrdem confirmedBySpms : Bool) : Bool :=
  !(referencedByOrdem && confirmedBySpms)

/-- Publication of Portaria 390/2019 (Diário da República n.º 208/2019, 2019-10-29). -/
def p390Publication : Nat := Date.toDays ⟨2019, 10, 29⟩

/-- The Ordem dos Médicos and Ordem dos Médicos Dentistas report the unadapted prescribers within 30 days of
publication; SPMS notifies eligibility within 30 days of receipt, and re-verifies eligibility yearly.
Source: Portaria 390/2019 [corpo] art. 3 n.ºs 2-3 (vigor 2022-07-13). -/
def ordensDeadline (C : Cal) (business : Bool) : Nat :=
  roll (ccOpen C) (periodEnd C business p390Publication 30)

def spmsNotificationDeadline (C : Cal) (business : Bool) (receipt : Nat) : Nat :=
  roll (ccOpen C) (periodEnd C business receipt 30)

/-- Thirty days from 16 October 2026 end on Sunday, 15 November. -/
example : spmsNotificationDeadline calendario false (Date.toDays ⟨2026, 10, 16⟩) =
    Date.toDays ⟨2026, 11, 16⟩ := by
  decide +kernel

def nextVerification (lastVerification : Date) : Date := addMonths lastVerification 12

/-- Continuous reading, national calendar: if the Ordens use their whole period, SPMS has until the
60th day after publication. -/
theorem notification_chain_sixty_days :
    spmsNotificationDeadline calendario false (ordensDeadline calendario false) =
      p390Publication + 60 := by
  decide +kernel

/-! ## Portaria 73/2019: Estatuto da Agricultura Familiar -/

/-- DGADR decides within 20 business days after submission of the application.
Source: Portaria 73/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). -/
def decisionDeadline (C : Cal) (submission : Nat) : Nat := addC C.biz submission 20

/-- 20 business days are always at least 26 calendar days, for every holiday calendar. -/
theorem decision_at_least_26_days (C : Cal) (s : Nat) : s + 26 ≤ decisionDeadline C s := by
  have h1 := (bizW_bounds s 20 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) s 20
  unfold decisionDeadline; omega

/-- The title is renewed every 3 years, counted from its issue date; the renewed title is issued within 10
business days of the renewal request.
Source: Portaria 73/2019 [corpo] art. 5 n.ºs 1-3 (vigor 2021-11-10). -/
def renewalDue (issue : Date) : Date := passaFim (addMonths issue 36)

def renewalIssueDeadline (C : Cal) (request : Nat) : Nat := addC C.biz request 10

/-- Three years from 29 February 2024 end on 28 February 2027, a Sunday. -/
example : renewalDue ⟨2024, 2, 29⟩ = ⟨2027, 3, 1⟩ := by decide +kernel

/-- The holder must communicate any change of the DL 64/2018 art. 5 requirements within 10 business days.
Source: Portaria 73/2019 [corpo] art. 8 a) (vigor 1900-01-01). -/
def changeCommunicationDeadline (C : Cal) (change : Nat) : Nat := addC C.biz change 10

/-! ## Portaria 244/2020: tariff for waste-to-energy plants -/

/-- Coefficient applied to the bonus in a given year and semester (1 or 2), as consolidated in the DB.
Source: Portaria 244/2020 [corpo] art. 2 n.º 2 (vigor 2024-02-06). -/
def coefDB (year sem : Nat) : Option Rate :=
  if year = 2020 then some 100000
  else if year = 2021 then some 75000
  else if year = 2022 then some 50000
  else if year = 2024 ∧ sem = 1 then some 25000
  else none

/-- Coefficient per the amending acts: a)-c) as set by Portaria 308-C/2020, d) as replaced by Portaria 40/2024.
Source: Portaria 308-C/2020 [decreto] art. 1 (vigor 2020-12-30) a) 1 em 2020 e em 2021, b) 0,75 em 2022, c) 0,50 em 2023.
Source: Portaria 40/2024 [decreto] art. 2 (vigor 2024-02-05) d) 0,25 no primeiro semestre de 2024. -/
def coefAmended (year sem : Nat) : Option Rate :=
  if year = 2020 ∨ year = 2021 then some 100000
  else if year = 2022 then some 75000
  else if year = 2023 then some 50000
  else if year = 2024 ∧ sem = 1 then some 25000
  else none

/-- DB artefact: the two tables disagree in 2021, 2022 and 2023. -/
theorem coef_db_vs_amended :
    coefDB 2021 1 = some 75000 ∧ coefAmended 2021 1 = some 100000 ∧
    coefDB 2022 1 = some 50000 ∧ coefAmended 2022 1 = some 75000 ∧
    coefDB 2023 1 = none ∧ coefAmended 2023 1 = some 50000 ∧
    (∀ s, coefDB 2024 s = coefAmended 2024 s) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, fun s => ?_⟩
  simp [coefDB, coefAmended]

theorem db_text_no_coef_2023 (s : Nat) : coefDB 2023 s = none := by simp [coefDB]

/-- Both tables are non-increasing over time. -/
theorem coef_nonincreasing :
    (∀ y₁ ∈ [2020, 2021, 2022, 2023], ∀ y₂ ∈ [2020, 2021, 2022, 2023, 2024], y₁ ≤ y₂ →
      (coefAmended y₂ 1).getD 0 ≤ (coefAmended y₁ 1).getD 0) ∧
    (∀ y₁ ∈ [2020, 2021, 2022], ∀ y₂ ∈ [2020, 2021, 2022, 2024], y₁ ≤ y₂ →
      (coefDB y₂ 1).getD 0 ≤ (coefDB y₁ 1).getD 0) := by decide

/-- Halving on PERSU non-compliance (n.º 3): applied to the coefficient.
Source: Portaria 244/2020 [corpo] art. 2 n.º 3 (vigor 2024-02-06). -/
def effectiveCoef (c : Rate) (persuNonCompliant : Bool) : Rate := if persuNonCompliant then c / 2 else c

/-- Tariff ×100000: market price plus coefficient × (Anexo II tariff − market price) (signed reading).
Source: Portaria 244/2020 [corpo] art. 2 n.º 1 (vigor 2024-02-06). -/
def tariffScaled (market annexII : Int) (c : Rate) : Int := market * 100000 + c * (annexII - market)

/-- Validity end dates as in the DB text: n.º 4 "até 31 de dezembro de 2023", n.º 5 "até 30 de junho de 2024";
after the latter the contract with the CUR lapses (n.º 6).
Source: Portaria 244/2020 [corpo] art. 2 n.ºs 4-6 (vigor 2024-02-06). -/
def validUntilN4 : Date := ⟨2023, 12, 31⟩
def validUntilN5 : Date := ⟨2024, 6, 30⟩

def tariffApplies (useN4 : Bool) (t : Date) : Bool :=
  decide (t ≤ (if useN4 then validUntilN4 else validUntilN5))

/-- DB artefact: n.º 4 and n.º 5 disagree on the first half of 2024, where n.º 2 d) gives a coefficient. -/
theorem validity_conflict_db :
    tariffApplies true ⟨2024, 3, 1⟩ = false ∧ tariffApplies false ⟨2024, 3, 1⟩ = true ∧
    coefDB 2024 1 = some 25000 := by decide

/-- With coefficient in [0, 1] and market ≤ Anexo II tariff, the tariff lies between them. -/
theorem tariff_between (m a c : Int) (h0 : 0 ≤ c) (h1 : c ≤ 100000) (hma : m ≤ a) :
    m * 100000 ≤ tariffScaled m a c ∧ tariffScaled m a c ≤ a * 100000 := by
  have hd : 0 ≤ a - m := by omega
  have hp : 0 ≤ c * (a - m) := Int.mul_nonneg h0 hd
  have hq : c * (a - m) ≤ 100000 * (a - m) := Int.mul_le_mul_of_nonneg_right h1 hd
  unfold tariffScaled; constructor <;> omega

/-- With coefficient 1 (2020; 2021 per the amending act) the tariff is exactly the Anexo II tariff. -/
theorem tariff_full_coef (m a : Int) : tariffScaled m a 100000 = a * 100000 := by
  unfold tariffScaled; omega

/-- Signed reading: when the market price exceeds the Anexo II tariff, the "bonus" is negative. -/
theorem negative_bonus_when_market_above (m a c : Int) (hc : 0 < c) (h : a < m) :
    tariffScaled m a c < m * 100000 := by
  have : c * (a - m) < 0 := Int.mul_neg_of_pos_of_neg hc (by omega)
  unfold tariffScaled; omega

/-- Non-compliance halves the bonus exactly for every coefficient in either table. -/
theorem halving_exact :
    ∀ y ∈ [2020, 2021, 2022, 2023, 2024],
      2 * effectiveCoef ((coefAmended y 1).getD 0) true = (coefAmended y 1).getD 0 := by
  decide

/-- Fundo Ambiental pays the ERSE-computed amount up to the year's budget allocation; the remainder is borne by the
SEN; the transfer is due by 31 December of the year after the one the values refer to.
Source: Portaria 244/2020 [corpo] art. 3 n.ºs 3-4 (vigor 1900-01-01). -/
def fundoShare (value budget : Cents) : Cents := min value budget
def senShare (value budget : Cents) : Cents := value - fundoShare value budget
def transferDeadline (year : Nat) : Date := passaFim ⟨year + 1, 12, 31⟩

/-- 31 December 2023 is a Sunday. -/
example : transferDeadline 2022 = ⟨2024, 1, 2⟩ := by decide +kernel

theorem shares_split (v b : Cents) :
    fundoShare v b + senShare v b = v ∧ fundoShare v b ≤ b ∧ 0 ≤ senShare v b := by
  unfold senShare fundoShare Cents at *
  simp only [Int.min_def]; split <;> omega

/-! ## Portaria 138-B/2021: rapid antigen tests (TRAg) -/

structure Utente where
  ageYears : Nat
  vaccinationCertComplete : Bool
  daysSinceCompleteVaccination : Nat
  recoveryCert : Bool
  daysSincePositiveTaan : Nat
  deriving Repr

/-- The regime does not apply to: complete vaccination ≥ 14 days ago; recovery certificate with a positive TAAN
more than 11 and less than 180 days ago; under 12 years.
Source: Portaria 138-B/2021 [corpo] art. 4 n.º 3 (vigor 1900-01-01). -/
def excluded (u : Utente) : Bool :=
  (u.vaccinationCertComplete && decide (14 ≤ u.daysSinceCompleteVaccination)) ||
  (u.recoveryCert && decide (11 < u.daysSincePositiveTaan) && decide (u.daysSincePositiveTaan < 180)) ||
  decide (u.ageYears < 12)

/-- In force from 1 July to 30 September 2021, unless extended (`extendedTo`).
Source: Portaria 138-B/2021 [corpo] art. 9 (vigor 2021-09-01). -/
def trAgInForce (extendedTo : Option Date) (t : Date) : Bool :=
  decide ((⟨2021, 7, 1⟩ : Date) ≤ t) && decide (t ≤ extendedTo.getD ⟨2021, 9, 30⟩)

/-- State co-payment (in cents) for the `k`-th test (1-based) of the user in a calendar month: 100 % of the
maximum price, for at most 4 tests per month, done at an ERS-authorised pharmacy or laboratory, while in force.
Source: Portaria 138-B/2021 [corpo] art. 4 n.ºs 1-4 (vigor 1900-01-01). -/
def coPayment (maxPrice : Cents) (u : Utente) (k : Nat) (authorisedSite inForce : Bool) : Cents :=
  if !excluded u && authorisedSite && inForce && decide (1 ≤ k) && decide (k ≤ 4) then maxPrice else 0

/-- Never more than four paid tests per month: the total over any number of tests is ≤ 4 × max price. -/
theorem monthly_cap (p : Cents) (hp : 0 ≤ p) (u : Utente) (a f : Bool) (n : Nat) :
    ((List.range n).map (fun i => coPayment p u (i + 1) a f)).foldr (· + ·) 0 ≤ 4 * p := by
  have key : ∀ n, ((List.range n).map (fun i => coPayment p u (i + 1) a f)).foldr (· + ·) 0
      = (min n 4 : Nat) * (if !excluded u && a && f then p else 0) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [List.range_succ, List.map_append, List.foldr_append]
      simp only [List.map_cons, List.map_nil, List.foldr_cons, List.foldr_nil, Int.add_zero]
      have hfold : ∀ (l : List Int) (x : Int), l.foldr (· + ·) x = l.foldr (· + ·) 0 + x := by
        intro l x; induction l with
        | nil => simp
        | cons y l ihl => simp [List.foldr_cons, ihl]; omega
      rw [hfold, ih]
      unfold coPayment
      by_cases h : (!excluded u && a && f) = true
      · simp only [h]
        by_cases hn : n + 1 ≤ 4
        · simp [hn, Int.add_mul]; rw [Nat.min_eq_left (by omega)]
        · simp [hn]; rw [Nat.min_eq_right (by omega), Nat.min_eq_right (by omega)]
      · simp [h]
  rw [key]
  split
  · have : ((min n 4 : Nat) : Int) ≤ 4 := by omega
    exact Int.mul_le_mul_of_nonneg_right this hp
  · unfold Cents at *; simp; omega

/-- Cliffs: vaccinated 13 days ago is covered, 14 days not; a positive TAAN exactly 11 days ago or 180 days ago
does not exclude. -/
theorem exclusion_cliffs :
    excluded ⟨30, true, 13, false, 0⟩ = false ∧ excluded ⟨30, true, 14, false, 0⟩ = true ∧
    excluded ⟨30, false, 0, true, 11⟩ = false ∧ excluded ⟨30, false, 0, true, 12⟩ = true ∧
    excluded ⟨30, false, 0, true, 179⟩ = true ∧ excluded ⟨30, false, 0, true, 180⟩ = false := by decide

/-! ## Portaria 331/2021 art. 8: Mosaico agroflorestal (action 7.9) -/

/-- Without a payment request in the 2022 PU the action 7.9 commitments cease, with no repayment of aid received.
Source: Portaria 331/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). -/
def commitmentsContinue (paymentRequestInPU2022 : Bool) : Bool := paymentRequestInPU2022

def repaymentDue (_paymentRequestInPU2022 : Bool) : Bool := false

/-- Commitments started in 2022 last one year; other start years keep their general duration (parameter).
Source: Portaria 331/2021 [corpo] art. 8 n.º 2 (vigor 1900-01-01). -/
def commitmentYears (startYear generalYears : Nat) : Nat := if startYear = 2022 then 1 else generalYears

end Law.Acts.Varios.P2016
