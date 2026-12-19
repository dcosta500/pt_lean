import Law.Common
import Law.Prazos.Counting
import Law.IRS.Rates

/-!
# Varios — batch 1827

Articles formalized:
* DL 171/2015 [corpo] arts. 30, 37 (criminal-records system: retention of certificate-issue data;
  elimination of cancelled information and destruction of documents).
* DL 144/2017 [decreto] arts. 2, 3, 14, 18 (technical roadside inspections of commercial vehicles:
  scope, definitions of vehicle / motor vehicle, retention of detailed-inspection results for at least
  36 months, biennial reporting to the Commission).
* Lei 93/1999 [corpo] arts. 16, 20, 23 (witness protection: conditions for anonymity, ad hoc security
  measures and their quarterly review, Comissão de Programas Especiais de Segurança vote rule).
* DLR 3/2001/M [corpo] arts. 2, 2-A, 4 (Madeira IRS: general rate table, solidarity surcharge above
  250 000 €, 30 % reduction of liberatory and withholding rates).
* DL 202/1996 [decreto] arts. 2, 3, 4, 5 (disability-assessment medical boards JMAI: composition,
  oncology dispensation, 60-day exam deadline, revision never lowers the degree, interim validity of
  AMIM, 30-day appeal and the reassessment panel).
* DL 211/1998 [corpo] arts. 3, 6, 7, 9, 14, 15 (mutual-guarantee companies: promoter holding cap,
  potestative acquisition, minimum 20 beneficiaries, technical provision and legal reserve, share
  transfer matrix, acquisition of own shares).
* DL 175/2012 [corpo] arts. 8, 11 (IHRU: participants' meeting, intermediate management pay).

Triaged: none.

## Modelling choices and readings
* Month/year periods use `Law.Prazos.addMonths` (same day k months later, clamped); "N dias" periods use
  `Date.addDays` (calendar days; the statute does not say otherwise). "há mais de três anos" and
  "por um período superior a 18 meses" are strict.
* Money in cents, rates in milli-percent (`Law.Common`); `Cents × Rate` products are kept exact in units
  of 10⁻⁵ cent (no rounding rule in the text).
* DLR 3/2001/M art. 2 reuses `Law.IRS.Schedule`/`Row`/`largestFit`; the mainland table `Law.IRS.art68`
  was re-read from the DB this session (Lei 82-E/2014 [anexo] art. 68, vigor 2026-11-05).
* DLR 3/2001/M art. 2-A: the n.º 1 table is "ver documento original"; only the n.º 2 rule (income above
  250 000 €) and the n.º 3 couple rule are encoded; between 80 000 € and 250 000 € the result is `none`.
  N.º 3 is read as: surcharge of a married couple = 2 × surcharge of half the joint income.
* DLR 3/2001/M art. 4: the regional rate is 70 % of the mainland rate, exact in milli-percent
  (`7 * r / 10`, rounding down only for rates not divisible by 10 milli-percent).
* Judgment facts ("ponderosas razões de segurança", "grave perigo", "contributo probatório de relevo",
  "relevante interesse económico", junta declarations) are `Bool` inputs.
* Lei 93/1999 art. 16 a): penalties in years; "máximo igual ou superior a 8 anos" is `≥ 8`; the
  administração danosa limb further needs damage strictly above 10 000 UC (UC is a unit, not converted).
* DL 202/1996 art. 4 n.º 12: "for o indicado no n.º 5 do artigo 3.º" read as average time ≤ 60 days.
* DL 211/1998 art. 3 n.º 5: "não … superior a 50 %" read as ≤; the 75 % cap applies while the date is
  before the third anniversary of constitution.

## Theorems
* `nonHolder_code_extends` (DL 171/2015 art. 30 n.º 2).
* `art2_light_goods_out`, `tractor_speed_subsumes` (DL 144/2017 art. 2).
* `report_first_biennium`, `report_biennia_contiguous` (DL 144/2017 art. 18 n.ºs 1/3 agree).
* `anonymity_listed_any_penalty`, `admDanosa_needs_both` (Lei 93/1999 art. 16 a)).
* `review_quarterly` (Lei 93/1999 art. 20 n.º 4); `full_commission_never_ties` (art. 23: the casting vote
  matters only when someone abstains or is absent).
* `madeira_colB_consistent`, `madeira_is_70pct_of_mainland`, `madeira_mono`, `madeira_avg_defined`,
  `madeira_avg_not_monotone`, `surcharge_top_continuous`, `surcharge_couple_le`,
  `art4_reduction_matches_table` (DLR 3/2001/M).
* `revision_never_lowers`, `contracting_lapsed_at_snapshot` (DL 202/1996).
* `promoter_cap_drops`, `provision_zero_at_cap`, `promoter_to_new_promoter_unregulated` (DL 211/1998).
* `pay_ordered` (DL 175/2012 art. 11).

## Findings
None.

## Notes (not findings)
* DLR 3/2001/M art. 2: every column-A rate is exactly 70 % of the mainland CIRS art. 68 rate, the limits
  coincide, and column B is the correctly rounded average of column A at every limit. Unlike the mainland
  art. 68 n.º 2 (threshold 8 059 €), the Madeira n.º 2 uses 8 342 €, so its two-part method is defined for
  every income above the first limit. As in the mainland, rounding column B makes the two-part method
  drop by about 1,4 cent at 17 838 € (`madeira_avg_not_monotone`): a rounding artefact.
* DLR 3/2001/M art. 2-A n.º 1 says "Sem prejuízo do disposto no artigo 68º" without naming the code; read
  as CIRS art. 68. Its table is missing from the DB (data gap for the 80 000–250 000 € band).
* DL 202/1996 art. 2 n.º 12: the exceptional contracting regime of n.º 9 lapsed on 2024-12-31 unless
  extended (no extension is in the batch); art. 3 n.º 7 still refers to those doctors. Art. 3 n.ºs 1 and 2
  repeat the same document requirement; art. 3 n.º 6 says "ULS, I. P." instead of "E. P. E.". Art. 4
  n.º 7 has lost its number in the DB text ("- Sem prejuízo …").
* DL 202/1996 art. 4 n.ºs 7–9: n.º 9 alone already keeps the earlier degree whenever the new one is lower,
  so n.º 7's "mais favorável" declaration only matters when the new degree is not lower.
* DL 211/1998 art. 14: n.ºs 1–3 do not cover a transfer from a promoter to a *new* promoter; general
  company law governs it. Art. 9 n.º 4 lets the Banco de Portugal raise only the two n.º 1 percentages,
  not the n.º 3 legal-reserve fraction.
* DL 175/2012 art. 8: n.ºs 1–3 run together in the DB text (artefact). DL 144/2017 art. 3 j) lacks its
  final punctuation (artefact).

## Left out
* DL 144/2017 art. 3 definitions other than o), p); art. 14 n.ºs 1–2 (data fields, report model in a
  Portaria annex); art. 18 n.º 2 (report contents).
* Lei 93/1999 art. 20 n.º 1 a)–f) catalogue (named only), n.º 5 (which police force), art. 23 n.ºs 1–2.
* DL 171/2015 art. 30 n.º 3 (list of fields); DL 202/1996 art. 4 n.ºs 1–4, 6 (assessment method).
-/

namespace Law.Acts.Varios.P1827
open Law Law.Prazos Law.IRS

/-! ## DL 171/2015 art. 30 — retention of certificate-issue data -/

/-- Source: DL 171/2015 [corpo] art. 30 n.º 2 (vigor 2019-09-17). Start of the 6-month retention ceiling
for non-holders: end of validity of the access code, or the issue date when there is no code. -/
def nonHolderRetentionStart (issue : Date) (codeEnd : Option Date) : Date := codeEnd.getD issue

/-- Source: DL 171/2015 [corpo] art. 30 n.ºs 1, 2, 4, 5 (vigor 2019-09-17). May the issue data still be
kept on `now`? Holders: while their record is kept (n.º 1). Non-holders: at most 6 months from the
start above (n.º 2). For repeated identical certificates under one access code only the first issue's
data is kept (n.º 4). Non-nominative accounting data is always kept (n.º 5). -/
def mayKeepIssueData (nonNominative isHolder recordKept repeatIdentical : Bool)
    (issue : Date) (codeEnd : Option Date) (now : Date) : Bool :=
  nonNominative ||
  (!repeatIdentical &&
    (if isHolder then recordKept
     else decide (now ≤ addMonths (nonHolderRetentionStart issue codeEnd) 6)))

/-- An access code expiring after the issue never shortens the non-holder retention window. -/
theorem nonHolder_code_extends (issue e : Date) (h : issue ≤ e) :
    nonHolderRetentionStart issue none ≤ nonHolderRetentionStart issue (some e) := h

/-! ## DL 171/2015 art. 37 — elimination and destruction -/

/-- Source: DL 171/2015 [corpo] art. 37 n.ºs 1–2 (vigor 2019-09-17). Cancelled information that may not
be kept on file must be securely eliminated, unless it is a representative historical sample or must be
preserved for its technical-scientific or sociological value. -/
def mustEliminateCancelled (mayBeKeptOnFile historicalSample preserveValue : Bool) : Bool :=
  !mayBeKeptOnFile && !historicalSample && !preserveValue

inductive DocKind
  | accessOrCertificate   -- n.º 3
  | evidenceOfRecord      -- n.º 4
  | other                 -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 171/2015 [corpo] art. 37 n.ºs 3–5 (vigor 2019-09-17). May a document be destroyed on
`now`? Access-code/certificate paperwork: after the code's validity or the certificate's validity ends
(n.º 3). Evidence of changes to the record: kept while the record is kept, destroyed after it is
eliminated (n.º 4). Other documents: three years after receipt (n.º 5). -/
def mayDestroy : DocKind → (validityEnd received : Date) → (recordEliminated : Bool) → Date → Bool
  | .accessOrCertificate, validityEnd, _, _, now => decide (validityEnd < now)
  | .evidenceOfRecord, _, _, elim, _ => elim
  | .other, _, received, _, now => decide (addMonths received 36 ≤ now)

/-! ## DL 144/2017 arts. 2, 3, 14, 18 — roadside inspections -/

inductive VCat
  | M2 | M3 | N2 | N3 | O3 | O4 | T1b | T2b | T3b | T41b | T42b | T43b | other
  deriving DecidableEq, Repr

structure Vehicle where
  cat : VCat
  designSpeed : Nat          -- km/h
  maxMassKg : Nat
  seatsBesidesDriver : Nat
  mainlyCommercialRoadGoods : Bool  -- tractors: used mainly on public roads for commercial goods haulage

def VCat.isTractor : VCat → Bool
  | .T1b | .T2b | .T3b | .T41b | .T42b | .T43b => true
  | _ => false

/-- Source: DL 144/2017 [decreto] art. 2 n.º 1 (vigor 2022-11-14). Vehicles within the chapter: design
speed above 25 km/h and one of a) M2/M3 with more than 8 seats besides the driver, b) N2/N3 above 3,5 t,
c) O3/O4 above 3,5 t, d) listed T-category tractors used mainly for commercial road haulage with design
speed above 40 km/h. -/
def inScope (v : Vehicle) : Bool :=
  decide (25 < v.designSpeed) &&
  match v.cat with
  | .M2 | .M3 => decide (8 < v.seatsBesidesDriver)
  | .N2 | .N3 | .O3 | .O4 => decide (3500 < v.maxMassKg)
  | .other => false
  | _ => v.mainlyCommercialRoadGoods && decide (40 < v.designSpeed)

/-- Art. 2 n.º 2: light goods vehicles (≤ 3,5 t) are never within n.º 1, whatever their category. -/
theorem art2_light_goods_out (v : Vehicle) (h : v.maxMassKg ≤ 3500) (hc : v.cat ∈ [.N2, .N3, .O3, .O4]) :
    inScope v = false := by
  rcases v with ⟨c, s, m, n, b⟩
  simp only at h
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl <;> simp [inScope] <;> omega

/-- For tractors the chapeau's 25 km/h limit is subsumed by d)'s 40 km/h. -/
theorem tractor_speed_subsumes (v : Vehicle) (ht : v.cat.isTractor = true) :
    inScope v = (v.mainlyCommercialRoadGoods && decide (40 < v.designSpeed)) := by
  rcases v with ⟨c, s, m, n, b⟩
  cases c <;> simp [VCat.isTractor] at ht <;>
    by_cases h : 40 < s <;> simp [inScope, h] <;> omega

/-- Source: DL 144/2017 [decreto] art. 3 o), p) (vigor 1900-01-01). A motor vehicle is wheeled,
self-propelled with design speed above 25 km/h; a "veículo" is a motor vehicle not running on rails, or
its trailer. -/
def isMotorVehicle (wheeled selfPropelled : Bool) (designSpeed : Nat) : Bool :=
  wheeled && selfPropelled && decide (25 < designSpeed)

/-- Source: DL 144/2017 [decreto] art. 3 o) (vigor 1900-01-01). -/
def isVehicle (motor onRails isTrailerOfMotor : Bool) : Bool :=
  (motor && !onRails) || isTrailerOfMotor

/-- Source: DL 144/2017 [decreto] art. 14 n.º 3 (vigor 2022-11-14). IMT keeps detailed-inspection results
for at least 36 months: deletion is allowed only from 36 months after the inspection (and if
data-protection law permits). -/
def mayDeleteDetailedResult (inspection now : Date) (dataProtectionAllows : Bool) : Bool :=
  dataProtectionAllows && decide (addMonths inspection 36 ≤ now)

/-- Source: DL 144/2017 [decreto] art. 18 n.º 1 (vigor 2022-11-14). Years in which IMT must report:
2021 and every two years thereafter; deadline 31 March of that year. -/
def reportYear (y : Nat) : Bool := decide (2021 ≤ y) && (y - 2021) % 2 == 0

/-- Source: DL 144/2017 [decreto] art. 18 n.º 1 (vigor 2022-11-14). Deadline of the report due in `y`. -/
def reportDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: DL 144/2017 [decreto] art. 18 n.ºs 1, 3 (vigor 2022-11-14). Biennium covered by the report
due in `y`: "o biénio anterior", i.e. calendar years y−2 and y−1. -/
def reportBiennium (y : Nat) : Nat × Nat := (y - 2, y - 1)

/-- N.º 3 ("biénio que se inicia em 1 de janeiro de 2019") agrees with n.º 1 (first report by 2021). -/
theorem report_first_biennium :
    reportYear 2021 = true ∧ reportBiennium 2021 = (2019, 2020) ∧
    ∀ y, y < 2021 → reportYear y = false := by
  refine ⟨by decide, rfl, fun y h => ?_⟩
  simp [reportYear]; omega

/-- Successive reports cover contiguous, non-overlapping biennia. -/
theorem report_biennia_contiguous (y : Nat) (h : reportYear y = true) :
    reportYear (y + 2) = true ∧ (reportBiennium (y + 2)).1 = (reportBiennium y).2 + 1 := by
  simp [reportYear, reportBiennium] at *; omega

/-! ## Lei 93/1999 — witness protection -/

inductive Crime
  | traficoPessoas | associacaoCriminosa | terrorismo  -- unconditional (terror covers all four limbs)
  | vida | integridadeFisica | liberdade | liberdadeSexual | corrupcao | burlaQualificada
  | administracaoDanosa | cometidoPorMembroAssociacao
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 93/1999 [corpo] art. 16 a) (vigor 2023-02-15). Crimes for which anonymity is possible:
trafficking, criminal association, terrorism always; the listed others only if punishable with a
maximum of at least 8 years' imprisonment, and administração danosa only with damage above 10 000 UC. -/
def crimeQualifies (c : Crime) (maxPenaltyYears damageUC : Nat) : Bool :=
  match c with
  | .traficoPessoas | .associacaoCriminosa | .terrorismo => true
  | .other => false
  | .administracaoDanosa => decide (8 ≤ maxPenaltyYears) && decide (10000 < damageUC)
  | _ => decide (8 ≤ maxPenaltyYears)

/-- Source: Lei 93/1999 [corpo] art. 16 (vigor 2023-02-15). Non-disclosure of a witness's identity: the
four conditions a)–d) are cumulative. -/
def anonymityAllowed (c : Crime) (maxPenaltyYears damageUC : Nat)
    (gravePerigo credibilityDoubted relevantContribution : Bool) : Bool :=
  crimeQualifies c maxPenaltyYears damageUC && gravePerigo && !credibilityDoubted && relevantContribution

theorem anonymity_listed_any_penalty (p d : Nat) :
    crimeQualifies .traficoPessoas p d = true ∧ crimeQualifies .terrorismo p d = true := ⟨rfl, rfl⟩

/-- Administração danosa needs both the 8-year maximum and damage above 10 000 UC. -/
theorem admDanosa_needs_both :
    crimeQualifies .administracaoDanosa 8 10000 = false ∧
    crimeQualifies .administracaoDanosa 7 1000000 = false ∧
    crimeQualifies .administracaoDanosa 8 10001 = true := by decide

inductive Phase | inquerito | later
  deriving DecidableEq, Repr

inductive Authority | ministerioPublico | juiz
  deriving DecidableEq, Repr

inductive Initiative | oficiosa | testemunha | policia | mpRequest
  deriving DecidableEq, Repr

/-- Source: Lei 93/1999 [corpo] art. 20 n.ºs 1–2 (vigor 2008-07-09). Who may order an ad hoc security
measure on which initiative: during the inquiry the MP, ex officio, on the witness's request or on a
police proposal; afterwards the presiding judge, on the MP's request. Only for crimes tried by a
collective court or jury and when weighty security reasons justify it. -/
def measureOrderer (ponderosasRazoes coletivoOuJuri : Bool) (ph : Phase) (i : Initiative) :
    Option Authority :=
  if !(ponderosasRazoes && coletivoOuJuri) then none else
  match ph, i with
  | .inquerito, .oficiosa | .inquerito, .testemunha | .inquerito, .policia => some .ministerioPublico
  | .later, .mpRequest => some .juiz
  | _, _ => none

/-- Source: Lei 93/1999 [corpo] art. 20 n.º 4 (vigor 2008-07-09). Date of the k-th mandatory review
("de três em três meses") of a measure ordered on `start`. -/
def reviewDate (start : Date) (k : Nat) : Date := addMonths start (3 * k)

theorem review_quarterly (start : Date) (k : Nat) : reviewDate start (k + 1) = addMonths start (3 * k + 3) := by
  simp [reviewDate, Nat.mul_succ]

/-- Source: Lei 93/1999 [corpo] art. 20 n.ºs 6–7 (vigor 2008-07-09). The responsible police force may
propose other measures when protection is expected to last more than three months; wilful breach of the
behaviour rules suspends the measures. -/
def policeMayProposeOther (expectedMonths : Nat) : Bool := decide (3 < expectedMonths)

/-- Source: Lei 93/1999 [corpo] art. 20 n.º 7 (vigor 2008-07-09). -/
def measuresSuspended (breachOfRules wilful : Bool) : Bool := breachOfRules && wilful

/-- Source: Lei 93/1999 [corpo] art. 23 n.ºs 2–4 (vigor 1900-01-01). The Commission has 5 members
(president, secretary, judge, prosecutor, MAI representative), 3-year renewable terms; decisions by
simple majority, the president having a casting vote. -/
def commissionMembers : Nat := 5
/-- Source: Lei 93/1999 [corpo] art. 23 n.º 3 (vigor 1900-01-01). -/
def commissionDecides (favor against : Nat) (presidentFavor : Bool) : Bool :=
  decide (favor > against) || (decide (favor = against) && presidentFavor)

/-- With all five members voting for or against, a tie is impossible: the casting vote matters only
when a member abstains or is absent. -/
theorem full_commission_never_ties (f a : Nat) (h : f + a = commissionMembers) (pf : Bool) :
    commissionDecides f a pf = decide (f > a) := by
  unfold commissionDecides commissionMembers at *
  have : f ≠ a := by omega
  simp [this]

/-! ## DLR 3/2001/M — Madeira IRS -/

/-- Column A, limits in cents, rates in milli-percent.
Source: DLR 3/2001/M [corpo] art. 2 n.º 1 (vigor 2026-11-06). Regional IRS table replacing CIRS art. 68. -/
def madeira : Schedule :=
  ⟨[(834200, 8540), (1258700, 10640), (1783800, 14490), (2308900, 16520),
    (2939700, 21420), (4309000, 24220), (4656600, 30170), (8663400, 31220)], 33600⟩

/-- Source: DLR 3/2001/M [corpo] art. 2 n.º 1 columns A and B (vigor 2026-11-06). Rows: limit, column-B
average rate, column-A rate of the next bracket. -/
def madeiraRows : List Row :=
  [⟨834200, 8540, 10640⟩, ⟨1258700, 9248, 14490⟩, ⟨1783800, 10791, 16520⟩,
   ⟨2308900, 12094, 21420⟩, ⟨2939700, 14095, 24220⟩, ⟨4309000, 17313, 30170⟩,
   ⟨4656600, 18272, 31220⟩, ⟨8663400, 24261, 33600⟩]

/-- Source: DLR 3/2001/M [corpo] art. 2 n.º 2 (vigor 2026-11-06). Two-part method above 8 342 €: limit of
the largest bracket that fits at its column-B rate, excess at the next column-A rate. Units 10⁻⁵ cent. -/
def madeiraAvgTax (x : Int) : Int :=
  if 834200 < x then
    match largestFit madeiraRows x with
    | some r => r.avg * r.lim + r.next * (x - r.lim)
    | none => 8540 * x
  else 8540 * x

/-- Column B is column A's average at each limit, correctly rounded to 0,001 %. -/
theorem madeira_colB_consistent :
    madeiraRows.all (fun r => decide (2 * (r.avg * r.lim - madeira.tax r.lim) ≤ r.lim ∧
      -(r.lim) ≤ 2 * (r.avg * r.lim - madeira.tax r.lim))) = true := by decide

/-- Every Madeira marginal rate is exactly 70 % of the mainland CIRS art. 68 rate, on the same limits:
regional tax = 70 % of mainland tax for every income. -/
theorem madeira_is_70pct_of_mainland (x : Int) : 10 * madeira.tax x = 7 * art68.tax x := by
  simp only [Schedule.tax, taxFrom, madeira, art68]; omega

theorem madeira_mono {x y : Int} (h : x ≤ y) : madeira.tax x ≤ madeira.tax y :=
  madeira.tax_mono (by simp [Sorted, madeira]) (by simp [RatesUp, madeira]) h

/-- With the 8 342 € threshold the two-part method always finds a bracket (no gap). -/
theorem madeira_avg_defined (x : Int) (h : 834200 < x) : (largestFit madeiraRows x).isSome = true := by
  have : (834200 : Int) ≤ x := by omega
  simp [largestFit, madeiraRows, this]

/-- Rounding of column B: the two-part tax drops when income crosses 17 838 €. -/
theorem madeira_avg_not_monotone : madeiraAvgTax 1783801 < madeiraAvgTax 1783799 := by decide

/-- Source: DLR 3/2001/M [corpo] art. 2-A n.º 2 (vigor 2013-01-01). Solidarity surcharge (10⁻⁵ cent):
0 up to 80 000 €; above 250 000 €, 2,5 % on 170 000 € and 5 % on the excess; between, the n.º 1 table
is missing from the DB (`none`). -/
def surchargeSingle (x : Int) : Option Int :=
  if x ≤ 8000000 then some 0
  else if 25000000 < x then some (2500 * 17000000 + 5000 * (x - 25000000))
  else none

/-- Source: DLR 3/2001/M [corpo] art. 2-A n.º 3 (vigor 2013-01-01). Married couples: the surcharge of half
the income, times two. -/
def surchargeCouple (x : Int) : Option Int := (surchargeSingle (x / 2)).map (2 * ·)

/-- Just above 250 000 € the n.º 2 formula is 2,5 % of the full 170 000 € band: no jump beyond 5 %. -/
theorem surcharge_top_continuous (x : Int) (h : 25000000 < x) :
    surchargeSingle x = some (2500 * (25000000 - 8000000) + 5000 * (x - 25000000)) := by
  simp [surchargeSingle, h, show ¬ x ≤ 8000000 by omega]

/-- For even joint incomes above 500 000 €, splitting never raises the surcharge (n.º 3). -/
theorem surcharge_couple_le (x : Int) (h : 50000000 < x) (he : x % 2 = 0) :
    ∃ c s, surchargeCouple x = some c ∧ surchargeSingle x = some s ∧ c ≤ s := by
  have h2 : 25000000 < x / 2 := by omega
  have h1 : 25000000 < x := by omega
  refine ⟨2 * (2500 * 17000000 + 5000 * (x / 2 - 25000000)), 2500 * 17000000 + 5000 * (x - 25000000),
    by simp [surchargeCouple, surchargeSingle, h2, show ¬ x / 2 ≤ 8000000 by omega],
    by simp [surchargeSingle, h1, show ¬ x ≤ 8000000 by omega], ?_⟩
  omega

/-- Source: Lei 82-E/2014 [anexo] art. 71 n.ºs 1, 4, 17 (vigor 2025-01-01). Mainland liberatory rates
28 %, 25 %, 35 % (milli-percent). -/
def mainlandLib28 : Rate := 28000
/-- Source: Lei 82-E/2014 [anexo] art. 71 n.º 4 (vigor 2025-01-01). -/
def mainlandLib25 : Rate := 25000

/-- Source: DLR 3/2001/M [corpo] art. 4 n.ºs 1–2 (vigor 2025-07-03). Regional liberatory (art. 71 CIRS,
except n.º 17) and art. 101 n.º 1 b) withholding rates: 30 % reduction. `excludedN17` = the rate is one
of CIRS art. 71 n.º 17 (no reduction). -/
def madeiraLiberatory (mainland : Rate) (excludedN17 : Bool) : Rate :=
  if excludedN17 then mainland else 7 * mainland / 10

/-- The 30 % reduction of art. 4 is the same factor the art. 2 table applies to the mainland table:
28 % → 19,6 %, 25 % → 17,5 %. -/
theorem art4_reduction_matches_table :
    madeiraLiberatory mainlandLib28 false = 19600 ∧ madeiraLiberatory mainlandLib25 false = 17500 ∧
    madeiraLiberatory 35000 true = 35000 := by decide

/-! ## DL 202/1996 — disability assessment boards (JMAI) -/

/-- Source: DL 202/1996 [decreto] art. 2 n.º 6 (vigor 2024-01-18). JMAI: president, two full and two
substitute members, all medical specialists. -/
def jmaiValid (president fullMembers substitutes : Nat) (allSpecialists : Bool) : Bool :=
  allSpecialists && president == 1 && fullMembers == 2 && substitutes == 2

/-- Source: DL 202/1996 [decreto] art. 2 n.º 10 (vigor 2024-01-18). Oncology dispensation: a newly
diagnosed cancer patient seeking the 60 % minimum degree within five years of diagnosis needs no JMAI;
the AMIM is issued by a specialist of the diagnosing unit other than the treating doctor. -/
def oncologyDispensation (diagnosis now : Date) (degreeSought : Nat) : Bool :=
  decide (degreeSought = 60) && decide (now ≤ addMonths diagnosis 60)

/-- Source: DL 202/1996 [decreto] art. 2 n.º 10 (vigor 2024-01-18). -/
def oncologyIssuerOk (specialistAtDiagnosingUnit isTreatingDoctor : Bool) : Bool :=
  specialistAtDiagnosingUnit && !isTreatingDoctor

/-- Source: DL 202/1996 [decreto] art. 2 n.ºs 9, 12 (vigor 2024-01-18). Exceptional hiring of specialists
by service contract, with ministerial authorisation, until 31 December 2024 unless extended. -/
def contractingAllowed (now : Date) (authorised : Bool) (extendedUntil : Option Date) : Bool :=
  authorised && decide (now ≤ extendedUntil.getD ⟨2024, 12, 31⟩)

theorem contracting_lapsed_at_snapshot (a : Bool) : contractingAllowed snapshot a none = false := by
  cases a <;> decide

/-- Source: DL 202/1996 [decreto] art. 3 n.º 5 (vigor 2024-01-18). The exam takes place within 60 days of
filing the request. -/
def examDeadline (filing : Date) : Date := filing.addDays 60

/-- Source: DL 202/1996 [decreto] art. 3 n.ºs 3–4 (vigor 2024-01-18). Home assessment on a specific
request when mobility is limited, where possible; failing a home visit, clinical information from the
treating doctor. -/
def homeAssessment (mobilityLimited requested possible : Bool) : Bool :=
  mobilityLimited && requested && possible

/-- Source: DL 202/1996 [decreto] art. 4 n.º 5 (vigor 2024-01-18). Additional exams: report within 30 days
of the president's request. -/
def extraExamDeadline (request : Date) : Date := request.addDays 30

/-- Source: DL 202/1996 [decreto] art. 4 n.ºs 7–9 (vigor 2024-01-18). Degree after revision: a lower new
degree is never applied (n.º 9); the earlier degree is also kept when the board declares it more
favourable (n.ºs 7–8). -/
def revisedDegree (old new : Nat) (boardDeclaresOldMoreFavourable : Bool) : Nat :=
  if new < old then old else if boardDeclaresOldMoreFavourable then old else new

theorem revision_never_lowers (old new : Nat) (b : Bool) : old ≤ revisedDegree old new b := by
  unfold revisedDegree; split
  · omega
  · split <;> omega

/-- Source: DL 202/1996 [decreto] art. 4 n.ºs 10–12 (vigor 2024-01-18). An expiring AMIM stays valid for
benefits if the renewal request was filed by its expiry, until the JMAI is held or the person misses it
without justification; the regime ends once the national average time to a JMAI is the 60 days of
art. 3 n.º 5. -/
def amimStillValid (expiry requestFiled : Date) (jmaiHeld unjustifiedAbsence : Bool)
    (nationalAvgDays : Nat) : Bool :=
  decide (requestFiled ≤ expiry) && !jmaiHeld && !unjustifiedAbsence && decide (60 < nationalAvgDays)

/-- Source: DL 202/1996 [decreto] art. 5 n.º 1 (vigor 2024-01-18). Necessary hierarchical appeal within
30 days. -/
def appealDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: DL 202/1996 [decreto] art. 5 n.º 2 (vigor 2024-01-18). Reassessment board: president and two
members, none of whom took part in the earlier assessment; at most one indicated by the appellant. -/
def reassessmentPanelOk (panel previous : List Nat) (appointedByAppellant : Nat) : Bool :=
  panel.length == 3 && panel.all (fun m => !previous.contains m) && decide (appointedByAppellant ≤ 1)

/-! ## DL 211/1998 — sociedades de garantia mútua -/

/-- Source: DL 211/1998 [corpo] art. 3 n.º 5 (vigor 2007-09-08). Promoter holding cap: 75 % during the
first three years from constitution, 50 % afterwards. -/
def promoterCap (constitution now : Date) : Rate :=
  if now < addMonths constitution 36 then 75000 else 50000

/-- Source: DL 211/1998 [corpo] art. 3 n.ºs 5–6 (vigor 2007-09-08). Promoters' joint holding of capital
and of votes within the cap; shares pledged to the partner company do not count as votes. -/
def promoterHoldingOk (constitution now : Date) (promoterCapital totalCapital promoterVotes pledged
    totalVotes : Nat) : Bool :=
  let cap := (promoterCap constitution now).toNat
  decide (promoterCapital * 100000 ≤ cap * totalCapital) &&
  decide ((promoterVotes - pledged) * 100000 ≤ cap * totalVotes)

/-- Source: DL 211/1998 [corpo] art. 3 n.ºs 2, 4 (vigor 2007-09-08). Operations only for beneficiaries,
never for promoters; beneficiaries are SMEs, their representative bodies, or other legal persons with
activities qualified as of relevant economic interest. -/
def mayServe (isPromoter isSMEorRepresentative otherQualified : Bool) : Bool :=
  !isPromoter && (isSMEorRepresentative || otherQualified)

theorem promoter_cap_drops (c : Date) :
    promoterCap c (addMonths c 36) = 50000 := by
  unfold promoterCap
  rw [if_neg (show ¬ addMonths c 36 < addMonths c 36 from Nat.lt_irrefl _)]

/-- Source: DL 211/1998 [corpo] art. 6 n.ºs 1, 3, 8 (vigor 2022-01-13). Potestative acquisition of a
beneficiary's shares at issue value: unless the statutes say otherwise, when the beneficiary has had no
operation in force for more than three years, after three months' written notice, and without
breaching prudential rules. -/
def mayAcquireBeneficiaryShares (statutesExclude : Bool) (noOperationSince noticeGiven now : Date)
    (prudentialOk : Bool) : Bool :=
  !statutesExclude && decide (addMonths noOperationSince 36 < now) &&
  decide (addMonths noticeGiven 3 ≤ now) && prudentialOk

/-- Source: DL 211/1998 [corpo] art. 6 n.ºs 4–5 (vigor 2022-01-13). A beneficiary holding at least 5 % of
the capital may ask to convert to promoter, if the statutes admit promoters, within one month of the
notice. -/
def mayRequestConversion (holdingShare : Rate) (statutesAdmitPromoters : Bool) (notice request : Date) :
    Bool :=
  decide (5000 ≤ holdingShare) && statutesAdmitPromoters && decide (request ≤ addMonths notice 1)

/-- Source: DL 211/1998 [corpo] art. 6 n.º 6 (vigor 2022-01-13). Consent or refusal within 30 days. -/
def consentDeadline (request : Date) : Date := request.addDays 30

/-- Source: DL 211/1998 [corpo] art. 7 n.º 1 (vigor 1900-01-01). At least 20 beneficiaries at
constitution. -/
def mayConstitute (beneficiaries : Nat) : Bool := decide (20 ≤ beneficiaries)

/-- Source: DL 211/1998 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Extra revocation grounds: fewer than 20
beneficiaries for more than 18 months; general conditions not approved within 180 days of constitution
(`approvalDay` = days after constitution, `none` = not yet). -/
def revocable (monthsBelow20 : Nat) (approvalDay : Option Nat) (daysSinceConstitution : Nat) : Bool :=
  decide (18 < monthsBelow20) ||
  (match approvalDay with
   | some d => decide (180 < d)
   | none => decide (180 < daysSinceConstitution))

/-- Source: DL 211/1998 [corpo] art. 9 n.ºs 1, 4 (vigor 2022-01-13). Minimum yearly allocation to the
technical provision fund (10⁻⁵ cent): `pct` (≥ 10 %, BdP may raise) of pre-tax results, until the fund
reaches `capPct` (≥ 10 %) of the guarantee portfolio. -/
def minProvision (pct capPct : Rate) (preTax portfolio fund : Cents) : Int :=
  max 0 (min (pct * preTax) (capPct * portfolio - 100000 * fund))

/-- Source: DL 211/1998 [corpo] art. 9 n.º 3 (vigor 2022-01-13). Minimum legal-reserve allocation: 10 % of
net profit, until the reserve equals issued capital. -/
def minLegalReserve (netProfit capital reserve : Cents) : Int :=
  max 0 (min (10000 * netProfit) (100000 * (capital - reserve)))

theorem provision_zero_at_cap (pct capPct : Rate) (r p f : Cents)
    (h : capPct * p ≤ 100000 * f) : minProvision pct capPct r p f = 0 := by
  unfold minProvision; unfold Cents Rate at *; omega

inductive Holder | beneficiary | promoter
  deriving DecidableEq, Repr
inductive Transferee | existingBeneficiary | existingPromoter | newBeneficiary | newPromoter
  deriving DecidableEq, Repr
inductive Regime | free | consent | forbidden
  deriving DecidableEq, Repr

/-- Source: DL 211/1998 [corpo] art. 14 n.ºs 1–3, 8 (vigor 2022-01-13). Share transfers (and pledges or
usufruct): free among beneficiaries, among promoters and promoter→beneficiary; to a new beneficiary
subject to consent; beneficiary→(new) promoter forbidden. `none`: not regulated by the article. -/
def transferRegime : Holder → Transferee → Option Regime
  | .beneficiary, .existingBeneficiary => some .free
  | .promoter, .existingPromoter => some .free
  | .promoter, .existingBeneficiary => some .free
  | _, .newBeneficiary => some .consent
  | .beneficiary, .existingPromoter => some .forbidden
  | .beneficiary, .newPromoter => some .forbidden
  | .promoter, .newPromoter => none

theorem promoter_to_new_promoter_unregulated :
    ∀ h t, transferRegime h t = none ↔ (h = .promoter ∧ t = .newPromoter) := by
  intro h t; cases h <;> cases t <;> simp [transferRegime]

/-- Source: DL 211/1998 [corpo] art. 14 n.ºs 5–7 (vigor 2022-01-13). Consent may be refused only if the
transferee fails a statutory beneficiary requirement; on refusal the company must buy (or have bought)
the shares at issue value within 90 days. -/
def refusalLawful (transfereeFailsRequirement : Bool) : Bool := transfereeFailsRequirement
/-- Source: DL 211/1998 [corpo] art. 14 n.º 6 (vigor 2022-01-13). -/
def buyBackDeadline (refusal : Date) : Date := refusal.addDays 90

/-- Source: DL 211/1998 [corpo] art. 15 n.ºs 1–2 (vigor 2022-01-13). Acquisition of own shares from a
beneficiary takes effect at the end of the financial year, if three years have passed since the
beneficiary acquired them and no prudential limit is breached. -/
def ownShareAcquisitionEffective (sharesAcquired fyEnd : Date) (prudentialOk : Bool) : Bool :=
  decide (addMonths sharesAcquired 36 ≤ fyEnd) && prudentialOk

/-- Source: DL 211/1998 [corpo] art. 15 n.º 4 (vigor 2022-01-13). No dividends while a request is
pending for lack of funds. -/
def mayDistributeDividends (pendingRequest : Bool) : Bool := !pendingRequest

/-- Source: DL 211/1998 [corpo] art. 15 n.º 3 (vigor 2022-01-13). Distributable assets for own-share
purchases: CSC art. 317 n.º 4 assets plus the technical provision fund. -/
def distributableForOwnShares (cscDistributable provisionFund : Cents) : Cents :=
  cscDistributable + provisionFund

/-! ## DL 175/2012 — IHRU -/

/-- Source: DL 175/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Ordinary meeting in the first four
months of the year. -/
def ordinaryMeetingOk (year : Nat) (meeting : Date) : Bool :=
  meeting.y == year && decide (meeting.m ≤ 4)

/-- Source: DL 175/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Extraordinary meeting on request of
the board, the sole auditor, or a participant holding at least 2,5 % of the participation titles. -/
def mayRequestExtraordinary (isBoard isAuditor : Bool) (held total : Nat) : Bool :=
  isBoard || isAuditor || decide (total ≤ 40 * held)

inductive IhruPost | diretor | coordenador | chefeEquipa
  deriving DecidableEq, Repr

/-- Source: DL 175/2012 [corpo] art. 11 n.ºs 3–4 (vigor 2020-11-02). Base pay and representation
expenses as a percentage of a board member's (vogal): director 75 %, coordinator 60 %, local team head
50 %. -/
def ihruPct : IhruPost → Rate
  | .diretor => 75000
  | .coordenador => 60000
  | .chefeEquipa => 50000

/-- Source: DL 175/2012 [corpo] art. 11 n.ºs 3–4 (vigor 2020-11-02). Pay (10⁻⁵ cent). -/
def ihruPay (p : IhruPost) (vogalBase : Cents) : Int := ihruPct p * vogalBase

/-- Pay follows grade (1.º > 2.º > 3.º grau) for any positive vogal pay. -/
theorem pay_ordered (v : Cents) (h : 0 < v) :
    ihruPay .chefeEquipa v < ihruPay .coordenador v ∧ ihruPay .coordenador v < ihruPay .diretor v := by
  simp only [ihruPay, ihruPct]; unfold Cents at h; omega

end Law.Acts.Varios.P1827
