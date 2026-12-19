import Law.Common

/-!
# Varios batch 1885 — FRSS (DL 165-A/2013), DL 84-F/2022 pay update, DL 31-B/2026 «Kristin»
# moratorium, Azores public-health authorities (DRR 11/2001/A), assorted deadlines

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 50/2013 [decreto] art. 12`: SICAD study due "Até 1 de janeiro de 2015" (`studyOnTime`).
* `DL 165-A/2013 [corpo]` (Fundo de Reestruturação do Sector Solidário, FRSS):
  - art. 6: contribution = percentage × value of the cooperation agreements with the ISS; the
    percentage is set by portaria, except a 0,00 % update needs none (`contribution`, `portariaNeeded`);
  - art. 8: operating expenses ≤ 3 % of the fund's net assets per year (`expensesWithinCap`);
  - art. 11: composition of the management board (`boardSize`, `isParitary`), voto de qualidade
    (`boardDecision`), three-year term of the n.º 2 d) members;
  - art. 13: fiscal único: three-year renewable mandates, remuneration cap (`fiscalPayOk`);
  - art. 15: internal regulation approved within 15 days of the regulating portaria's entry into force;
  - art. 16 n.º 3: who bears technical-support charges during the exceptional 4-year extension;
  - art. 18: regulating portaria within 30 days of the DL's entry into force (art. 19: "no dia
    seguinte ao da sua publicação"; publication 2013-12-23 from the DB header).
* `DL 120/2015 [corpo] art. 17`: CPSS representatives designated within 10 days of publication
  (2015-06-30, DB header).
* `DL 109/2019 [decreto] art. 4` (any lawful means of notifying ASAE until 2020-06-30) and art. 6
  (entry into force 60 days after publication, 2019-08-14).
* `DL 84-F/2022 [decreto]` art. 3 (TRU levels), art. 4 (base-pay update bands), art. 5 (supplements
  + 2 %), art. 11 (assistente operacional step-ups by seniority, 2023–2026). BRAP = 761,58 € taken
  from art. 2 (read from the DB, defined locally).
* `DL 94/2024 [corpo] art. 8`: nominative list notified within 20 days of entry into force (art. 20:
  "no dia seguinte da sua publicação"; publication 2024-11-28).
* `DL 31-B/2026 [corpo]` (vigor 2026-05-22, as amended by DL 98/2026): art. 2 eligibility, art. 4
  moratorium scope and duration, art. 5 adhesion procedure and deadlines.
* `DRR 11/2001/A [corpo]` arts. 6, 7 (annual report/plan calendar), 9, 9-A (service commissions).

## Modelling choices
* Money in cents; percentage updates kept exact by working in hundredths of a cent (`x * 102` is
  102 % of `x` cents in units of 1/100 cent) — the statute does not say how 2 % is rounded.
* "Entre A e B" read inclusively (both ends) unless said otherwise; the strict reading is also
  encoded for DL 84-F/2022 art. 11 and the two readings are compared.
* Day periods: `addDays start n` (start day excluded, CC art. 279 b)). "12 meses contados a partir de
  29 de abril de 2026" ends on the corresponding day 2027-04-29 (CC art. 279 c) reading). Business
  days (DL 31-B/2026 art. 5) are a count supplied as input, since the holiday calendar is outside the
  text.
* Judgment calls ("situação regularizada", insolvency, storm causation, "perfil, currículo") are
  named `Bool` inputs.
* DL 84-F/2022 art. 11: seniority is measured as years in the category at 2022-12-31 (`s`), assuming
  uninterrupted service, so it is `s+2` at 2024-12-31 and `s+3` at 2025-12-31.
* DRR 11/2001/A art. 9-A: "três ou mais anos de exercício de funções de delegado de saúde" read as a
  requirement for both groups of doctors; "preferencialmente" qualifies only the career.

## Theorems
* FRSS: `board_size_by_reading`, `board_not_paritary_literal` (finding below), `cap_tie_president`.
* DL 84-F/2022: `art4_monotone` (no cliff at 709,47/709,48 nor at 2612,03/2612,04; the BRAP is
  exactly 709,48 + 52,11 − 0,01), `art4_floor_gain` (every worker gains at least 52,11 €),
  `art4_bands_partition`; `art3_low_levels_increasing`, `art3_no_inversion_41_42`;
  `art11_inclusive_coverage` (inclusive reading: everyone with ≥ 12 years at end-2022 gets one or two
  steps, never more), `art11_strict_gaps` (strict reading leaves 20 and 21 years with no step).
* DL 31-B/2026: `n2_no_turnover_test`, `iv_admits_financial_sector` (note), deadline arithmetic
  `adhesion_deadline_value`, `adhesion_closes_before_amendment` (finding below).
* DRR 11/2001/A: `calendar_ordered` (each delegate deadline precedes the coordinator's).

## Findings
1. `DL 165-A/2013 [corpo] art. 11 n.º 1/n.º 2 d)`: «composição paritária, composto por um presidente,
   um vice-presidente e seis vogais» vs «Um representante de cada uma das entidades representativas
   das instituições sociais, previstas no n.º 3 do artigo 13.º do Decreto-Lei n.º 120/2015». Since DL
   143/2017, DL 120/2015 art. 13 n.º 3 lists five non-government members (e) CNIS, f) União das
   Misericórdias, g) União das Mutualidades, h) Santa Casa da Misericórdia de Lisboa, i) CONFECOOP).
   Art. 11 was re-worded in 2019 (DL 84/2019) and still says 8 members: with n.º 2 a)–c) (4 public
   members) plus 5 representatives the board has 9 members, 4 public vs 5 social — neither 8 nor
   paritary (`board_size_by_reading`, `board_not_paritary_literal`). Depends on reading every
   non-government member of CPSS as an "entidade representativa"; if SCML (an institution, not a
   representative body) is excluded, it is 8 and paritary.
2. `DL 31-B/2026 [corpo] art. 5 n.º 1` (wording given by DL 98/2026): «no prazo de 90 dias contados a
   partir da entrada em vigor do presente decreto-lei». DL 31-B/2026 entered into force 2026-02-06
   (art. 13), so the window closes 2026-05-07 (`adhesion_deadline_value`), before DL 98/2026 itself
   entered into force (2026-05-22) although DL 98/2026 art. 4 n.º 2 makes it apply to «pedidos de
   adesão ... praticados após» 2026-04-29 and the new art. 2 conditions are assessed at 2026-04-29
   (`adhesion_closes_before_amendment`). Read literally, the amended moratorium (12 months from
   2026-04-29) could only be joined in a window that had already closed when it was published.
   Depends on reading "presente decreto-lei" in the re-enacted n.º 1 as DL 31-B/2026, not DL 98/2026.

## Notes (not findings)
* DL 31-B/2026 art. 2 n.º 2: the second condition has lost its "b)" label in the DB text; read as a
  second cumulative alínea. Art. 2 n.º 1 b) «ou naquela data estejam já em execução» read as a further
  exclusion ("nem").
* The financial-sector exclusion of art. 2 n.º 1 a) i) (defined in n.º 3 "para efeitos do n.º 1")
  is not repeated in iv): a financial entity holding affected heritage meets a) through iv)
  (`iv_admits_financial_sector`). Possibly intended; noted only.
* DL 165-A/2013 art. 16 n.º 3 vs art. 8 n.º 1: outside the 4-year extension the same support costs are
  fund operating expenses (capped at 3 %); during it they are borne by the supported entities.
* Spent deadlines (DL 50/2013 art. 12, DL 165-A/2013 arts. 15, 18, DL 120/2015 art. 17, DL 109/2019
  art. 4, DL 94/2024 art. 8) are encoded anyway: they are rules with a trigger.
* DL 84-F/2022 art. 3 c) uses the level amounts resulting from DL 109-A/2021 (not in this batch): a
  parameter `oldTRU`. Levels 1–4 are not revised by art. 3 (`none`).

## Left out
* DRR 26/2024/M art. 11 (triaged: organisational).
-/

namespace Law.Acts.Varios.P1885

open Law

/-! ## DL 50/2013 art. 12 -/

/-- Source: DL 50/2013 [decreto] art. 12 (vigor 1900-01-01). SICAD's study is due "Até 1 de janeiro de 2015". -/
def studyDeadline : Date := ⟨2015, 1, 1⟩

/-- Source: DL 50/2013 [decreto] art. 12 (vigor 1900-01-01). The study is on time iff presented by the deadline. -/
def studyOnTime (presented : Date) : Bool := decide (presented ≤ studyDeadline)

/-! ## DL 165-A/2013 — FRSS -/

/-- Source: DL 165-A/2013 [corpo] art. 6 n.º 1 (vigor 2019-06-29). Contribution (in 10⁻⁵ cent) of a participating
entity: percentage (milli-percent, set by portaria, n.º 3) of the value of its cooperation agreements with the ISS (n.º 2). -/
def contribution (agreements : Cents) (pct : Rate) : Int := scaled agreements pct

/-- Source: DL 165-A/2013 [corpo] art. 6 n.º 4 (vigor 2019-06-29). A portaria is needed to fix the percentage unless
the agreed update is 0,00 %. -/
def portariaNeeded (update : Rate) : Bool := update != 0

/-- Source: DL 165-A/2013 [corpo] art. 8 n.º 2 (vigor 2019-06-29). Operating expenses in a year may not exceed 3 % of
the fund's net assets. -/
def expensesWithinCap (expenses netAssets : Cents) : Bool := decide (expenses * 100 ≤ netAssets * 3)

/-- Source: DL 165-A/2013 [corpo] art. 16 n.º 3 (vigor 2019-06-29). Technical-support charges for monitoring the
restructuring plans during the exceptional four-year extension are borne by the supported entities; otherwise they are
FRSS operating expenses (art. 8 n.º 1). -/
def supportChargesOnSupported (inExceptionalExtension : Bool) : Bool := inExceptionalExtension

/-- Source: DL 165-A/2013 [corpo] art. 16 n.º 3 (vigor 2019-06-29). Length of the exceptional extension, in years. -/
def exceptionalExtensionYears : Nat := 4

/-- Readings of "entidades representativas das instituições sociais, previstas no n.º 3 do artigo 13.º do DL 120/2015". -/
inductive RepReading
  /-- every non-government member of CPSS (art. 13 n.º 3 e)–i)): 5 bodies -/
  | allNonGovernment
  /-- only representative bodies (excluding SCML, art. 13 n.º 3 h)): 4 bodies -/
  | excludingSCML
  deriving DecidableEq, Repr

/-- Source: DL 120/2015 [corpo] art. 13 n.º 3 (vigor 2017-11-30). Number of non-government members of CPSS
(e) CNIS, f) UMP, g) União das Mutualidades, h) SCML, i) CONFECOOP), by reading. -/
def cpssSocialMembers : RepReading → Nat
  | .allNonGovernment => 5
  | .excludingSCML => 4

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 2 (vigor 2019-06-29). Public members: a) one IGFSS (chairs), b) two ISS
(one is vice-president), c) one DGSS; e) and f) are revoked. -/
def boardPublicMembers : Nat := 1 + 2 + 1

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 2 (vigor 2019-06-29). Social members: d) one per representative entity of
DL 120/2015 art. 13 n.º 3. -/
def boardSocialMembers (r : RepReading) : Nat := cpssSocialMembers r

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 2 (vigor 2019-06-29). Board size as composed by n.º 2. -/
def boardSize (r : RepReading) : Nat := boardPublicMembers + boardSocialMembers r

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 1 (vigor 2019-06-29). Size required by n.º 1: president, vice-president
and six vogais, "de composição paritária". -/
def boardSizeRequired : Nat := 1 + 1 + 6

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 1 (vigor 2019-06-29). Paritary: equal public and social members. -/
def isParitary (r : RepReading) : Bool := boardPublicMembers == boardSocialMembers r

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 7 (vigor 2019-06-29). Board vote: majority of votes cast, the president
having the casting vote on a tie. -/
def boardDecision (yes no : Nat) (presidentYes : Bool) : Bool :=
  if yes = no then presidentYes else decide (yes > no)

/-- Source: DL 165-A/2013 [corpo] art. 11 n.º 6 (vigor 2019-06-29). Term (years) of the n.º 2 d) members. -/
def socialMemberTermYears : Nat := 3

/-- Source: DL 165-A/2013 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Fiscal único and suplente: three-year mandates,
renewable for equal periods; total length after `renewals` renewals. -/
def fiscalMandateYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Source: DL 165-A/2013 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The fiscal único must be a revisor oficial de
contas, designated by the board, which must also designate a suplente. -/
def fiscalDesignationOk (isROC suplenteDesignated : Bool) : Bool := isROC && suplenteDesignated

/-- Source: DL 165-A/2013 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Pay may not exceed that of the fiscal único of
common-regime public institutes (a parameter). -/
def fiscalPayOk (pay cap : Cents) : Bool := decide (pay ≤ cap)

/-- Source: DL 165-A/2013 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The board approves the internal regulation within 15
days of the entry into force of the regulating portaria. -/
def regulationDeadline (portariaInForce : Date) : Date := portariaInForce.addDays 15

/-- Source: DL 165-A/2013 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Regulating portaria within 30 days of the DL's
entry into force (2013-12-24: art. 19, day after publication on 2013-12-23). -/
def portariaDeadline : Date := (Date.addDays ⟨2013, 12, 24⟩ 30)

theorem portariaDeadline_value : portariaDeadline = ⟨2014, 1, 23⟩ := by decide

/-! ## DL 120/2015 art. 17 and DL 109/2019 arts. 4, 6 -/

/-- Source: DL 120/2015 [corpo] art. 17 (vigor 1900-01-01). CPSS representatives designated within 10 days of
publication (2015-06-30). -/
def cpssDesignationDeadline : Date := Date.addDays ⟨2015, 6, 30⟩ 10

theorem cpssDesignationDeadline_value : cpssDesignationDeadline = ⟨2015, 7, 10⟩ := by decide

/-- Source: DL 109/2019 [decreto] art. 4 (vigor 1900-01-01). Notification to ASAE by any legally admissible means is
valid until 2020-06-30; afterwards only the means required by DL 70/2007 arts. 10 n.º 5 and 13 n.º 1. -/
def notificationValid (on : Date) (legallyAdmissible usesRequiredMeans : Bool) : Bool :=
  usesRequiredMeans || (legallyAdmissible && decide (on ≤ ⟨2020, 6, 30⟩))

/-- Source: DL 109/2019 [decreto] art. 6 (vigor 1900-01-01). Entry into force 60 days after publication (2019-08-14). -/
def dl109EntryIntoForce : Date := Date.addDays ⟨2019, 8, 14⟩ 60

theorem dl109EntryIntoForce_value : dl109EntryIntoForce = ⟨2019, 10, 13⟩ := by decide

/-! ## DL 84-F/2022 -/

/-- Source: DL 84-F/2022 [decreto] art. 2 (vigor 1900-01-01). BRAP fixed at 761,58 €. -/
def brap : Cents := 76158

/-- Source: DL 84-F/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Upper end (inclusive) of the BRAP band. -/
def band1Top : Cents := 70947
/-- Source: DL 84-F/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Lower end (inclusive) of the 2 % band. -/
def band3Bottom : Cents := 261204
/-- Source: DL 84-F/2022 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Flat increase of 52,11 €. -/
def flatIncrease : Cents := 5211

/-- Source: DL 84-F/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Updated monthly base pay, in hundredths of a cent:
≤ 709,47 → BRAP (n.º 2); 709,48–2612,03 → + 52,11 (n.º 3); ≥ 2612,04 → + 2 % (n.º 4). -/
def updatedPay (x : Cents) : Int :=
  if x ≤ band1Top then brap * 100
  else if x < band3Bottom then (x + flatIncrease) * 100
  else x * 102

/-- Source: DL 84-F/2022 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Pay set as a percentage of a reference value follows
the update of that reference value (result in 10⁻⁵ cent). -/
def updatedPctPay (reference : Cents) (pct : Rate) : Int := scaled (updatedPay reference) pct

/-- Source: DL 84-F/2022 [decreto] art. 5 (vigor 1900-01-01). Supplements indexed to the annual pay update or the TRU
levels rise 2 % (hundredths of a cent). -/
def updatedSupplement (x : Cents) : Int := x * 102

theorem art4_bands_partition (x : Int) :
    (x ≤ 70947) ∨ (70948 ≤ x ∧ x ≤ 261203) ∨ (261204 ≤ x) := by omega

theorem art4_monotone (x y : Int) (h : x ≤ y) : updatedPay x ≤ updatedPay y := by
  unfold updatedPay band1Top band3Bottom flatIncrease brap
  unfold Cents at *
  repeat' split
  all_goals omega

theorem art4_floor_gain (x : Int) (h : 0 ≤ x) : (x + flatIncrease) * 100 ≤ updatedPay x := by
  unfold updatedPay band1Top band3Bottom flatIncrease brap
  unfold Cents at *
  repeat' split
  all_goals omega

/-- The BRAP is exactly one cent below the lowest updated pay of the flat band: no overlap and no gap. -/
theorem brap_meets_flat_band : brap + 1 = band1Top + 1 + flatIncrease := by decide

/-- Source: DL 84-F/2022 [decreto] art. 3 (vigor 1900-01-01). New TRU amount of `level`, in hundredths of a cent, given
the amounts after DL 109-A/2021 (`oldTRU`, cents): 5 → BRAP; 6, 7, 8 → 809,13, 861,23, 899,77; 9–41 → old amount of the
next level; > 41 → + 2 %; levels 1–4 are not revised (`none`). -/
def newTRU (oldTRU : Nat → Cents) (level : Nat) : Option Int :=
  if level = 5 then some (brap * 100)
  else if level = 6 then some (80913 * 100)
  else if level = 7 then some (86123 * 100)
  else if level = 8 then some (89977 * 100)
  else if 9 ≤ level ∧ level ≤ 41 then some (oldTRU (level + 1) * 100)
  else if level > 41 then some (oldTRU level * 102)
  else none

theorem art3_low_levels_increasing (o : Nat → Cents) :
    newTRU o 5 < newTRU o 6 ∧ newTRU o 6 < newTRU o 7 ∧ newTRU o 7 < newTRU o 8 := by
  simp [newTRU, brap]

/-- Level 41 takes the old level-42 amount and level 42 is raised 2 %: no inversion as long as amounts are positive. -/
theorem art3_no_inversion_41_42 (o : Nat → Int) (h : 0 < o 42) :
    ∃ a b, newTRU o 41 = some a ∧ newTRU o 42 = some b ∧ a < b := by
  refine ⟨o 42 * 100, o 42 * 102, by simp [newTRU], by simp [newTRU], by omega⟩

/-- Source: DL 84-F/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Step-ups of an assistente operacional with `s`
years in the category at 2022-12-31 (so `s+2` at 2024-12-31, `s+3` at 2025-12-31), inclusive reading of "entre":
a) 2023 and b) 2024: ≥ 30 at 2022-12-31; c) 2025: 23–31 at 2024-12-31; d) 2026: 15–23 or 30–32 at 2025-12-31.
Each counts from 1 January of its year (n.º 2). -/
def stepUps (s : Nat) : Nat :=
  (if 30 ≤ s then 1 else 0) + (if 30 ≤ s then 1 else 0)
  + (if 23 ≤ s + 2 ∧ s + 2 ≤ 31 then 1 else 0)
  + (if (15 ≤ s + 3 ∧ s + 3 ≤ 23) ∨ (30 ≤ s + 3 ∧ s + 3 ≤ 32) then 1 else 0)

/-- Source: DL 84-F/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Same, strict reading of "entre A e B" (A < n < B). -/
def stepUpsStrict (s : Nat) : Nat :=
  (if 30 ≤ s then 1 else 0) + (if 30 ≤ s then 1 else 0)
  + (if 23 < s + 2 ∧ s + 2 < 31 then 1 else 0)
  + (if (15 < s + 3 ∧ s + 3 < 23) ∨ (30 < s + 3 ∧ s + 3 < 32) then 1 else 0)

theorem art11_inclusive_coverage (s : Nat) :
    (s < 12 → stepUps s = 0) ∧ (12 ≤ s → 1 ≤ stepUps s ∧ stepUps s ≤ 2) := by
  unfold stepUps
  repeat' split
  all_goals omega

theorem art11_strict_gaps : stepUpsStrict 20 = 0 ∧ stepUpsStrict 21 = 0 ∧ stepUps 20 = 1 ∧ stepUps 21 = 1 := by
  decide

/-! ## DL 94/2024 art. 8 -/

/-- Source: DL 94/2024 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The nominative list is notified and published within 20
days of entry into force (2024-11-29, art. 20: day after publication on 2024-11-28). -/
def nominativeListDeadline : Date := Date.addDays ⟨2024, 11, 29⟩ 20

theorem nominativeListDeadline_value : nominativeListDeadline = ⟨2024, 12, 19⟩ := by decide

/-! ## DL 31-B/2026 — «Kristin» moratorium -/

/-- Entity types of art. 2 n.º 1 a). -/
inductive EntityKind
  | legalPersonOrSoleTrader  -- i)
  | socialEconomy            -- ii)
  | farmForestHolder         -- iii)
  | heritageHolder           -- iv)
  deriving DecidableEq, Repr

/-- Inputs to DL 31-B/2026 art. 2 n.º 1. -/
structure Applicant where
  inCoveredMunicipality : Bool  -- seat/activity in the municipalities of RCM 15-B/2026, 15-C/2026, Despacho 2389-A/2026
  kind : EntityKind
  financialSector : Bool        -- n.º 3 list
  mutualistArt136 : Bool        -- meets CAM art. 136
  holdsAffectedProductiveAssets : Bool  -- iii)
  heritageAffected : Bool       -- iv)
  arrearsDays : Nat             -- days in arrears at 2026-04-29
  arrearsMaterial : Bool        -- materiality criterion of BdP Aviso 2/2019 / Reg. 2018/1845
  insolventOrSuspended : Bool
  underExecution : Bool
  taxSocialSecRegular : Bool    -- c)
  usedOriginalMeasures : Bool   -- d)
  turnoverNow : Cents           -- Q1 2026 monthly average
  turnoverBase : Cents          -- homologous period, or monthly average Oct–Dec 2025
  accountantDeclaration : Bool
  deriving Repr

/-- Source: DL 31-B/2026 [corpo] art. 2 n.º 1 a) (vigor 2026-05-22). Entity-type condition; the financial-sector
exclusion (n.º 3) is attached only to i), the art. 136 CAM exclusion only to ii). -/
def kindOk (a : Applicant) : Bool :=
  match a.kind with
  | .legalPersonOrSoleTrader => !a.financialSector
  | .socialEconomy => !a.mutualistArt136
  | .farmForestHolder => a.holdsAffectedProductiveAssets
  | .heritageHolder => a.heritageAffected

/-- Source: DL 31-B/2026 [corpo] art. 2 n.º 1 b) (vigor 2026-05-22). No arrears over 90 days at 2026-04-29 (or below the
materiality threshold), not insolvent or in suspension of payments, not under execution. -/
def creditOk (a : Applicant) : Bool :=
  (decide (a.arrearsDays ≤ 90) || !a.arrearsMaterial) && !a.insolventOrSuspended && !a.underExecution

/-- Source: DL 31-B/2026 [corpo] art. 2 n.º 1 e) (vigor 2026-05-22). Q1 2026 turnover drop of at least 20 % against the
base, certified by an accountant. -/
def turnoverDropOk (a : Applicant) : Bool :=
  decide (a.turnoverNow * 5 ≤ a.turnoverBase * 4) && a.accountantDeclaration

/-- Source: DL 31-B/2026 [corpo] art. 2 n.º 1 (vigor 2026-05-22). Eligible entity: location and cumulatively a)–e). -/
def eligibleEntity (a : Applicant) : Bool :=
  a.inCoveredMunicipality && kindOk a && creditOk a && a.taxSocialSecRegular && a.usedOriginalMeasures
    && turnoverDropOk a

/-- Source: DL 31-B/2026 [corpo] art. 2 n.º 2 (vigor 2026-05-22). Natural person, own permanent home credit: b), c), d)
of n.º 1, property in a covered municipality, and lay-off or unemployment from 2026-01-28 caused by the storm at an
employer based in those municipalities. -/
def eligibleHousehold (a : Applicant) (propertyCovered layoffOrUnemployedByStorm : Bool) : Bool :=
  creditOk a && a.taxSocialSecRegular && a.usedOriginalMeasures && propertyCovered && layoffOrUnemployedByStorm

theorem n2_no_turnover_test (a : Applicant) (p l : Bool) (h : eligibleHousehold a p l = true) :
    eligibleHousehold { a with turnoverNow := a.turnoverBase } p l = true := h

theorem iv_admits_financial_sector (a : Applicant) (hk : a.kind = .heritageHolder) (hh : a.heritageAffected = true) :
    kindOk { a with financialSector := true } = true := by
  simp [kindOk, hk, hh]

/-- Source: DL 31-B/2026 [corpo] art. 4 n.º 1 (vigor 2026-05-22). Covered exposures: contracted up to 2026-01-28. -/
def exposureCovered (contracted : Date) : Bool := decide (contracted ≤ ⟨2026, 1, 28⟩)

/-- Source: DL 31-B/2026 [corpo] art. 4 n.º 2 (vigor 2026-05-22). The moratorium runs 12 months from 2026-04-29 whatever
the adhesion date. -/
def moratoriumStart : Date := ⟨2026, 4, 29⟩
/-- Source: DL 31-B/2026 [corpo] art. 4 n.º 2 (vigor 2026-05-22). End of the 12 months (corresponding day). -/
def moratoriumEnd : Date := ⟨2027, 4, 29⟩

/-- Source: DL 31-B/2026 [corpo] art. 4 n.º 2 (vigor 2026-05-22). Whether a date falls in the moratorium. -/
def inMoratorium (t : Date) : Bool := decide (moratoriumStart ≤ t ∧ t ≤ moratoriumEnd)

/-- Source: DL 31-B/2026 [corpo] art. 13 (vigor 1900-01-01). Entry into force: day after publication (2026-02-05). -/
def dl31bInForce : Date := ⟨2026, 2, 6⟩

/-- Source: DL 31-B/2026 [corpo] art. 5 n.º 1 (vigor 2026-05-22). Adhesion declaration within 90 days of the DL's entry
into force ("presente decreto-lei" read as DL 31-B/2026). -/
def adhesionDeadline : Date := dl31bInForce.addDays 90

theorem adhesion_deadline_value : adhesionDeadline = ⟨2026, 5, 7⟩ := by
  unfold adhesionDeadline dl31bInForce; decide

/-- Source: DL 98/2026 [decreto] art. 4 n.º 1 (vigor 2026-05-21). DL 98/2026, which gave art. 5 its wording, enters into force the day after publication (2026-05-21). -/
def dl98InForce : Date := ⟨2026, 5, 22⟩

theorem adhesion_closes_before_amendment :
    adhesionDeadline < dl98InForce ∧ moratoriumStart < adhesionDeadline := by
  rw [adhesion_deadline_value]; decide

/-- Source: DL 31-B/2026 [corpo] art. 5 n.º 3 (vigor 2026-05-22). Outcome of an adhesion: the institution must apply the
measures within 5 business days of receiving declaration and documents (not counting days suspended under n.º 4), unless
the entity is ineligible, which it must say within 5 business days (n.º 5); without a reply in time, the measures apply
by force of law (n.º 6). -/
def adhesionOutcome (eligible : Bool) (businessDaysToReply : Nat) (suspendedDays : Nat) (institutionRefused : Bool) : Bool :=
  let late := businessDaysToReply - suspendedDays > 5
  if late then eligible else eligible && !institutionRefused

/-- Source: DL 31-B/2026 [corpo] art. 5 n.º 1 (vigor 2026-05-22). A declaration is timely if sent by the deadline and
signed by all borrowers (and by the legal representatives, for companies and social-economy entities). -/
def declarationValid (sent : Date) (allBorrowersSigned representativesSigned isOrganisation : Bool) : Bool :=
  decide (sent ≤ adhesionDeadline) && allBorrowersSigned && (!isOrganisation || representativesSigned)

/-- Source: DL 31-B/2026 [corpo] art. 5 n.º 7 (vigor 2026-05-22). Fees or charges for access to the moratorium are
forbidden. -/
def maxAccessFee : Cents := 0

/-- Source: DL 31-B/2026 [corpo] art. 5 n.º 8 (vigor 2026-05-22). Proposals to prevent default are due at least 5
business days before the cessation; `businessDaysBefore` is supplied. -/
def preventionProposalTimely (businessDaysBefore : Nat) : Bool := decide (5 ≤ businessDaysBefore)

/-! ## DRR 11/2001/A — public-health authorities, Azores -/

/-- Source: DRR 11/2001/A [corpo] art. 7 a) (vigor 2010-04-07). Municipal epidemiological report to the coordinator by
15 February. -/
def delegateReportDue (y : Nat) : Date := ⟨y, 2, 15⟩
/-- Source: DRR 11/2001/A [corpo] art. 6 b) (vigor 2010-04-07). Regional epidemiological report by 15 March. -/
def coordinatorReportDue (y : Nat) : Date := ⟨y, 3, 15⟩
/-- Source: DRR 11/2001/A [corpo] art. 7 b) (vigor 2010-04-07). Municipal activity plan for next year proposed by 30
October. -/
def delegatePlanDue (y : Nat) : Date := ⟨y, 10, 30⟩
/-- Source: DRR 11/2001/A [corpo] art. 6 c) (vigor 2010-04-07). Coordinator's opinion on the municipal plans by 30
November. -/
def coordinatorOpinionDue (y : Nat) : Date := ⟨y, 11, 30⟩

theorem calendar_ordered (y : Nat) :
    delegateReportDue y < coordinatorReportDue y ∧ delegatePlanDue y < coordinatorOpinionDue y := by
  refine ⟨?_, ?_⟩
  · show y * 10000 + 2 * 100 + 15 < y * 10000 + 3 * 100 + 15
    omega
  · show y * 10000 + 10 * 100 + 30 < y * 10000 + 11 * 100 + 30
    omega

/-- Source: DRR 11/2001/A [corpo] art. 9 n.º 1 (vigor 2010-04-07). Delegado de saúde concelhio: a doctor of the
public-health career, or of another career chosen for profile/CV/experience. -/
def delegateEligible (physician publicHealthCareer suitableProfile : Bool) : Bool :=
  physician && (publicHealthCareer || suitableProfile)

/-- Source: DRR 11/2001/A [corpo] art. 9-A n.º 1 (vigor 2010-04-07). Coordinator: a doctor with three or more years as
delegado de saúde; the public-health career is only preferred. -/
def coordinatorEligible (physician : Bool) (yearsAsDelegate : Nat) : Bool :=
  physician && decide (3 ≤ yearsAsDelegate)

/-- Source: DRR 11/2001/A [corpo] art. 9 n.º 2 (vigor 2010-04-07). Commission of service: three years, renewable for
equal periods; end of the term starting at `start` after `renewals` renewals. -/
def commissionEnd (start : Date) (renewals : Nat) : Date := ⟨start.y + 3 * (renewals + 1), start.m, start.d⟩

/-- Source: DRR 11/2001/A [corpo] art. 9 n.º 4 (vigor 2010-04-07). Renewal proposal by the director regional at least 90
days before the term ends. -/
def renewalProposalTimely (proposal termEnd : Date) : Bool := decide (proposal.addDays 90 ≤ termEnd)

/-- Source: DRR 11/2001/A [corpo] art. 9 n.º 5 (vigor 2010-04-07). After non-renewal, current management lasts at most
90 days. -/
def caretakerAllowed (daysSinceVacancy : Nat) : Bool := decide (daysSinceVacancy ≤ 90)

/-- Source: DRR 11/2001/A [corpo] art. 9-A n.º 2 (vigor 2010-04-07). Coordinator's commission: same three-year
renewable term. -/
def coordinatorCommissionEnd (start : Date) (renewals : Nat) : Date := commissionEnd start renewals

/-- Source: DRR 11/2001/A [corpo] art. 9-A n.º 4 (vigor 2010-04-07). Same 90-day renewal-proposal rule and 90-day
caretaker limit (n.º 5) as art. 9. -/
def coordinatorRenewalTimely (proposal termEnd : Date) : Bool := renewalProposalTimely proposal termEnd

/-! ## FRSS board theorems -/

theorem board_size_by_reading :
    boardSize .allNonGovernment = 9 ∧ boardSize .excludingSCML = boardSizeRequired := by decide

theorem board_not_paritary_literal :
    isParitary .allNonGovernment = false ∧ boardSize .allNonGovernment ≠ boardSizeRequired ∧
    isParitary .excludingSCML = true := by decide

/-- On a tie the president decides; otherwise the majority. -/
theorem cap_tie_president (n : Nat) (p : Bool) : boardDecision n n p = p := by
  simp [boardDecision]

end Law.Acts.Varios.P1885
