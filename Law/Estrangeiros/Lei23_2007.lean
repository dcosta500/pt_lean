import Law.Common
import Law.Prazos.Counting

/-!
# Lei de Estrangeiros (Lei 23/2007) — durations, renewal chains, entry bans, crime and coima frames

## What is formalized (source: `Lei 23/2007 [corpo]`, the consolidated base text in
`data/dre.sqlite3`, vigor dates per article in each docstring; general-part rules re-stated from
`DL 48/1995 [corpo]` (Código Penal) and `DL 433/1982 [corpo]` (RGCO))

* Visas and stays: transit (50 n.º 2), short stay (51 n.º 2, 67 n.º 2), seasonal work
  (51-A n.ºs 1/3, 56 n.ºs 3–4, 71-A n.º 1), job-seeking visa (57-A n.ºs 1 c)/3),
  residence visa (58 n.ºs 2/4), extension limits (72 n.ºs 1/4/5), AR decision deadlines (82 n.ºs 5–6),
  renewal-receipt effect (78 n.º 7).
* Residence permits as *renewal chains* (initial validity, renewal period, overall cap):
  temporary AR (75 n.º 1), students (91 n.º 2, 92 n.º 2), researchers
  (91-B n.º 6), volunteers (94 n.º 2), investment (90-A n.º 2), blue card
  (121-E n.º 1), ICT (124-B n.º 7, 124-C n.º 1 f), 124-E n.º 7), family of a permanent resident
  (107 n.º 2); renewal filing deadline (78 n.º 1, 121-E n.º 2); permanent AR (80 n.º 1 a));
  EU long-term status (126 n.ºs 1 a)/3/4, 121-I n.ºs 2–3/5, 129 n.ºs 4–6, 130 n.º 2, 131 n.º 1 c)/e));
  absence-based cancellation (85 n.º 2); family reunification waiting periods and deadlines
  (98 n.ºs 1–3, 105, 107 n.ºs 3/5).
* Blue card salary threshold (121-B n.º 1 a)) vs. highly-qualified residence visa (61-A n.ºs 1 a)/2).
* Mobility windows "até N dias em qualquer período de M dias" (51 n.º 2, 121-L n.º 1, 124-E n.º 1,
  91-C n.º 1) as a rolling-window predicate; 91-A n.º 1 (360 days).
* Removal: leave-the-country periods (138 n.º 1, 160 n.º 1), detention (146 n.º 3, 160 n.º 3 a)),
  entry bans (144 n.ºs 1/4, 139 n.º 3, 167, 138 n.º 7), archiving (149 n.º 4), accessory expulsion
  (151 n.ºs 1/2/4/5), expulsion limits (135 n.º 2 a)).
* Crimes 183–187 (15 numbers): prison frames, alternative fines, attempt clauses, legal-person fines
  (183 n.º 5, 184 n.º 5, 185-A n.º 7 with CP 90-B n.ºs 2–3), measured against CP arts. 23 n.º 1,
  41 n.ºs 1–3, 47 n.º 1, 90-B; conviction thresholds 77 n.º 1 g), 78 n.º 2 d), 80 n.º 1 b).
* Coimas 192–204 and 208: overstay tiers (192), carrier fines (194–196), employer tiers (198-A),
  lodging-report tiers (203), negligence / voluntary payment (203 n.º 2, 204), RGCO art. 17 limits,
  the automatic update rule (208).

Units: money in cents; prison in months; permit lengths in months or years as stated; day-based
deadlines in days. Where day and month/year units mix, the month length `mo` and year length `yr`
(in days) are parameters and theorems hold for every admissible value.

Counting: the periods to decide of art. 82 n.ºs 5 and 6 are steps of a procedure, so they are
working days, `cpaEnd C false` (CPA, DL 4/2015, arts. 2 n.º 5 and 87 b), c) and f)), as in the
modules of `Law/Acts/Lei_23_2007`. The stay of the residence visa (58 n.º 2) and the effect of the
receipt (78 n.º 7) are durations: continuous days, and their end never moves. The other reading
counts art. 82 in continuous days too, because only arts. 14 and 16 say «dias úteis».

## FINDINGS (all proved below)
* `seasonal_90_gap` (∀ d): a seasonal job of exactly 90 days is the only duration that gets the
  51-A visa ("igual ou inferior a 90 dias", n.º 1) but is *not* covered by its work authorisation
  ("durante período inferior a 90 dias", n.º 3) nor by the art. 56 visa ("superior a 90 dias").
* `blueCard_literal_not_mono`, `blueCard_readings_differ_iff`, `blueCard_capped_mono`: art. 121-E
  n.º 1 ("validade inicial de dois anos … salvo se … contrato … inferior, caso em que é válido por esse
  período, acrescido de três meses") is non-monotone in the contract length: a 22- or 23-month contract
  yields a 25/26-month card, a 24-month contract only 24. The literal and the "capped at two years"
  readings differ exactly for contracts of 22 and 23 months.
* `temp_two_filings_before_permanent` (∀ yr > 30), `student_one_filing_before_permanent`: with the
  75 n.º 1 chain (2 + 3 years) the 5-year threshold of 80 n.º 1 a) coincides exactly with the expiry
  of the first renewed title, so the holder must file a *second* renewal request (78 n.º 1: 30 days
  before expiry) before ever becoming eligible; the 3-year student chain needs one filing.
  `reunification_never_before_first_deadline` (∀ yr > 30): the 98 n.º 1 two-year wait is likewise met
  only at the expiry of the first temporary title, after its renewal deadline.
* `renewals_to_5y` / `ict_never_5y` / `volunteer_never_5y`: renewals needed to reach 5 years of
  holding: temporary AR, blue card, HE student, family of permanent: 1; researcher, investment: 2;
  secondary student: 4; ICT (cap 3 years, 124-B n.º 7 / 124-C n.º 1 f)) and volunteers (94 n.º 2,
  non-renewable): never.
* `lt_vs_permanent_students` (∀ months): 126 n.º 3 counts study periods at one half, 80 n.º 1 a)
  counts all temporary AR time: LT eligibility implies permanent-AR eligibility, and a former student
  with exactly 60 months of AR (any positive share of study) is never LT-eligible (`ex_student_gap`: 36 months of HE study + 24 others gives national permanent AR but not EU
  long-term status, which needs 42 more months instead of 24).
  `blueCard_absence_more_lenient` (∀ absence lists): every absence pattern tolerated by 126 n.º 4 is
  tolerated by 121-I n.º 3.
* `absence_85_vs_126_incomparable`: the temporary-AR cancellation rule (85 n.º 2 a), per validity
  period) and the long-term clock (126 n.º 4, over 5 years) are incomparable: two 7-month totals in
  the 2 + 3 year titles never trigger cancellation but break the LTR clock (14 > 10 months); 5 + 3
  months in one title triggers cancellation while keeping the clock. `clock126_only_total_cancels`
  (∀ lists): under a 126-compliant pattern only the "oito meses interpolados" branch of 85 can fire.
* `permanent_vs_ltr_incomparable`: permanent AR (85 n.º 2 b): 24 months away from Portugal) and EU
  long-term status (131 n.º 1 c): 12 months outside the EU; e): 6 years away from Portugal) protect
  against different absences: 25 months in another Member State cancels the former only; 13 months
  outside the EU loses the latter only.
* `visa61A_weaker_than_blueCard`, `visa61A_gap_iff` (∀ salary, average wage, IAS, IAS reading):
  every blue-card salary (121-B n.º 1 a)) qualifies for the 61-A visa, and the 61-A visa admits a
  salary refused for the blue card iff the IAS branch is below 1,5 × average wage — the same
  "highly-qualified" visa route can lead to a refused blue card. Same for the 1,2× / 2 × IAS variant
  (`visa61A_weaker_n2`). Student AR time is assumed to count as "autorização de residência
  temporária" for 80 n.º 1 a).
* `continuous_stay_violates` (∀ presence function, cap < window): a continuous stay of cap + 1 days
  breaches "até cap dias em qualquer período de window dias"; hence 91 continuous days breach 51 n.º 2,
  121-L n.º 1, 124-E n.º 1, 181 days breach 91-C n.º 1.
* `leave_periods_meet` (∀): every period fixed under 160 n.º 1 (10–20 days, removal) is ≤ every period
  under 138 n.º 1 (20–30 days, refusal/cancellation); they share only the value 20.
  `detention_total` (∀ mo ≥ 30): 146 n.º 3 (180 + 180) plus 160 n.º 3 a) (180) = 540 days ≤ 18 months.
* `expulsion_exec_mono`, `expulsion_exec_cliff`, `early_exec_lost` (∀ sentences): 151 n.º 4 execution
  time is monotone in the sentence but jumps by 10 months 20 days between 5 years and 5 years + 1 month
  (half → two thirds), and the 151 n.º 5 early option (one third) disappears, doubling the earliest
  execution point (20 → 40 months 20 days).
* `cp41_all`, `fine_over_cp47`: all 15 frames lie within CP 41 n.º 1; 185-A n.ºs 2 and 3 set
  alternative fines of 480 days, above the CP 47 n.º 1 "em regra" maximum of 360.
* `attempt_needed`, `attempt_redundant`, `attempt_none`: the "a tentativa é punível" clauses of 183,
  184, 185 and 186 are needed only for 183 n.º 1 (max exactly 3 years); for the other 8 covered
  catalogue entries CP 23 n.º 1 already applies (184 n.º 2 "incorre na mesma pena" shares the 184 n.º 1
  entry and is not listed separately). Attempts of 185-A n.ºs 1–3 and 187 are not punishable.
* `lp_inversion_183`, `lp_inversion_185`, `lp_alt_beats_prison_iff` (∀): for legal persons
  (CP 90-B n.ºs 2–3 + doubling of 185-A n.º 7) "prisão até 2 anos ou multa até 480 dias" (185-A n.º 2)
  yields a fine ceiling of 960 days, above 183 n.º 1 (prison up to 3 years: 720) and 185 n.º 1
  (1–5 years, no doubling clause: 600), although for individuals those frames dominate 185-A n.º 2.
* `resident_expulsion_unreachable` (∀ sentence): a resident convicted only under 185-A n.º 1 (max
  1 year) can never meet 151 n.º 2 ("pena superior a 1 ano"); `art187_extends_151`: 187 n.º 2 allows
  the accessory expulsion of a resident sentenced to ≤ 1 year, outside 151 n.º 2.
  (`accExp187` is a constant, so this is definitional.) `lifts_135_iff`: 135 n.º 2 a) (≥ 5 years)
  can be met only by the 10 numbers with max ≥ 5 years (necessary condition; the Framework-Decision
  offence list of 135 n.º 2 a) is not modelled).
* `grant_vs_renewal_asymmetry` (∀ frame, sentence): 77 n.º 1 g) looks at the abstract frame
  ("punível com pena … superior a um ano"), 78 n.º 2 d) at the sentence: any conviction under a frame
  with max > 1 year and a sentence ≤ 1 year bars a first grant but not a renewal (all 183–187 numbers
  but 185-A n.º 1).
* `overstay_mono`, `overstay_contiguous` (∀ days): 192 n.º 1 tiers are monotone and contiguous (each
  tier's maximum is the next tier's minimum). `employer_mono` (∀): 198-A tiers are monotone but
  overlap (`employer_overlap`).
* `lodging_gap_iff` (∀ n ≥ 1): 203 n.º 1 covers 1–10, 11–50 and "mais de 51": exactly 51 omitted
  records fall in no tier; the "51 or more" reading closes the gap (`lodging_ge51_total`).
* `negl_readings`, `negl_rgco_ok` (∀): for 203 n.º 2 the special-only reading (¼) and the cumulative
  reading with 204 n.º 2 (⅛) differ for every positive maximum; both respect RGCO 17 n.º 4.
* `update_capped_incoherent` (∀ growth ≥ 0): if 208's "sem prejuízo dos limites máximos previstos no
  regime geral" capped updated amounts at RGCO 17 n.º 2, the updated maximum of 202 n.º 3 would fall
  below its own un-updated minimum (and 198-A d) below its base maximum); only the "special law
  prevails" reading is coherent. `over_rgco_individual` lists the 5 provisions whose individual
  maxima already exceed RGCO 17 n.º 1. `update_mono` (∀): the 208 update with rounding up to the euro
  is monotone in the amount and in the growth rate.

## Other results
* `residence_visa_decision_overrun` (∀ calendar, day of entry and filing day, with the hypothesis
  that the four months have at most 123 days, as they do for every valid date): the AR decision
  deadline (82 n.º 5: 90 working days, or 120) always falls after the 4-month stay of the residence
  visa (58 n.º 2), even for a request filed on the day of entry. Not a finding: art. 72 n.º 2 lets
  the stay be extended beyond the limits of n.º 1 «na pendência de pedido de autorização de
  residência».
* `receipt_ends_before_decision_period` (∀ calendar and filing day): the 60 days of the renewal
  receipt (78 n.º 7) always end before the 60 working days of the decision (82 n.º 6). Not a
  finding: the receipt is «renovável», and in `receipt_renewed_once_2026` one renewal is enough.

## Deliberately left out
* Qualitative conditions (77 n.º 1, 52, 101, 116, 121-B n.º 1 b)–g), 124-B n.º 1 b) "três a 12 meses"
  — a band fixed by the host company, not a rule), procedural rights, data-protection, Schengen
  Information System articles (6–44, 73-A, 212), the triagem subsection (40-G–40-N).
* Article 3 definitions; the investment thresholds of 3 n.º 1 d) (partly revoked).
* Fees (209–210), the content of portarias (means of subsistence, IAS and average wage values —
  parameters), the Return Directive's 18-month ceiling (not in the DB; `detention_total` is stated
  against 18 months only as arithmetic).
* Calendar-exact counting, but for art. 82 (months of 28–31 days are handled by the `mo` / `yr`
  parameters).
-/

namespace Law.Estrangeiros

open Law.Prazos (Cal cpaEnd addMonths cpa_weekend_floor pt)

/-! ## 1. Visas, stays, extensions -/

/-- Transit duration cap (days). Source: Lei 23/2007 [corpo] art. 50 n.º 2 (vigor 1900-01-01)
"não podendo a duração de cada trânsito exceder cinco dias." -/
def transitMaxDays : Nat := 5

/-- Short-stay visa: "não podendo a duração … exceder 90 dias em cada 180 dias".
Source: Lei 23/2007 [corpo] art. 51 n.º 2 (vigor 1900-01-01). -/
def shortStayCap : Nat × Nat := (90, 180)

/-- Border-issued short-stay visa: "a sua validade não deve ultrapassar 15 dias".
Source: Lei 23/2007 [corpo] art. 67 n.º 2 (vigor 2012-10-08). -/
def borderVisaMaxDays : Nat := 15

/-- 51-A seasonal short-stay visa is granted for "trabalho sazonal por período igual ou inferior a
90 dias". Source: Lei 23/2007 [corpo] art. 51-A n.º 1 (vigor 2026-09-11). -/
def seasonalShortGrant (d : Nat) : Bool := d ≤ 90

/-- "autoriza o seu titular a exercer atividade laboral sazonal durante período inferior a 90 dias".
Source: Lei 23/2007 [corpo] art. 51-A n.º 3 (vigor 2026-09-11). -/
def seasonalShortWork (d : Nat) : Bool := d < 90

/-- Art. 56 temporary-stay seasonal visa: "trabalho sazonal por período superior a 90 dias".
Source: Lei 23/2007 [corpo] art. 56 n.º 1 (vigor 2017-11-26). -/
def seasonalTempGrant (d : Nat) : Bool := d > 90

/-- **Finding.** Exactly 90 days is the unique seasonal duration granted a 51-A visa whose work
authorisation does not cover it and which art. 56 does not cover either. -/
theorem seasonal_90_gap (d : Nat) :
    (seasonalShortGrant d && !seasonalShortWork d && !seasonalTempGrant d) = true ↔ d = 90 := by
  simp [seasonalShortGrant, seasonalShortWork, seasonalTempGrant]; omega

/-- Every seasonal duration is covered by some visa (no gap at the visa level). -/
theorem seasonal_visa_total (d : Nat) : (seasonalShortGrant d || seasonalTempGrant d) = true := by
  simp [seasonalShortGrant, seasonalTempGrant]; omega

/-- Seasonal stays: "não podendo ser superior a 9 meses num período de 12 meses"; extensions "até ao
limite de 9 meses num qualquer período de 12 meses".
Source: Lei 23/2007 [corpo] art. 56 n.ºs 3–4 (vigor 2017-11-26); art. 71-A n.º 1 (vigor 2026-09-11). -/
def seasonalCapMonths : Nat × Nat := (9, 12)

/-- Seasonal extension: the new end can be at most 9 months. Valid if `v + ext ≤ 9`. -/
def seasonalExtOk (v ext : Nat) : Bool := v + ext ≤ seasonalCapMonths.1

/-- A 51-A visa (≤ 90 days, i.e. ≤ 3 months) can always be extended to the full 9 months, and the
largest admissible extension decreases as the initial validity grows. -/
theorem seasonal_ext (v : Nat) (h : v ≤ 9) : seasonalExtOk v (9 - v) = true ∧
    ∀ e, seasonalExtOk v e = true → e ≤ 9 - v := by
  refine ⟨?_, fun e he => ?_⟩
  · simp [seasonalExtOk, seasonalCapMonths]; omega
  · simp [seasonalExtOk, seasonalCapMonths] at he; omega

/-- Job-seeking visa: "concedido para um período de 120 dias, prorrogável por mais 60 dias".
Source: Lei 23/2007 [corpo] art. 57-A n.º 1 c) (vigor 2025-10-23). -/
def jobSeekDays : Nat × Nat := (120, 60)

/-- Extension limits by visa type (days; `yr` = days in a year for "até um ano").
Source: Lei 23/2007 [corpo] art. 72 n.º 1 a)–e) (vigor 2023-10-29)
"a) Até cinco dias, se … visto de trânsito; b) Até 60 dias, se … visto especial ou … visto para
procura de trabalho; c) Até 90 dias, se … visto de residência; d) Até 90 dias, prorrogáveis por um
igual período, se … visto de curta duração ou … sem exigência de visto; e) Até um ano, se … visto de
estada temporária." -/
inductive VisaKind | transit | special | jobSeek | residence | shortStay | tempStay
  deriving DecidableEq, Repr

/-- Total extension available (both rounds for 72 n.º 1 d)). -/
def extLimit (yr : Nat) : VisaKind → Nat
  | .transit => 5 | .special => 60 | .jobSeek => 60 | .residence => 90
  | .shortStay => 90 + 90 | .tempStay => yr

/-- 72 n.º 1 b) and 57-A n.º 1 c) agree on the job-seeking visa (60 days), and 72 n.º 1 a) equals the
transit cap of 50 n.º 2: the two pairs of provisions are consistent. -/
theorem ext_consistent (yr : Nat) :
    extLimit yr .jobSeek = jobSeekDays.2 ∧ extLimit yr .transit = transitMaxDays := by
  simp [extLimit, jobSeekDays, transitMaxDays]

/-- Ordering of extension limits for any year length ≥ 365. -/
theorem ext_order (yr : Nat) (h : 365 ≤ yr) :
    extLimit yr .transit < extLimit yr .special ∧ extLimit yr .special = extLimit yr .jobSeek ∧
    extLimit yr .jobSeek < extLimit yr .residence ∧ extLimit yr .residence < extLimit yr .shortStay ∧
    extLimit yr .shortStay < extLimit yr .tempStay := by
  simp [extLimit]; omega

/-- Late extension requests: "não são deferidos os pedidos … apresentados decorridos 30 dias após o
termo do período de permanência autorizado". Source: Lei 23/2007 [corpo] art. 72 n.º 5
(vigor 2023-10-29); DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01).

`late` = days after the end of the authorised stay, counted with the end of the 30 days already
moved. This is a duty of the person outside a procedure: if the 30th day is a Sunday or a holiday,
the end is the next working day, and a request made after the 30th day and up to that working day is
given as `late = 30`. The exception of the same number, "salvo quando ocorram circunstâncias
excepcionais", is not modelled: `false` holds only without them. -/
def extAdmissible (late : Nat) : Bool := late ≤ 30

/-- Residence visa: "habilita o seu titular a nele permanecer por um período de quatro meses".
Source: Lei 23/2007 [corpo] art. 58 n.º 2 (vigor 1900-01-01). -/
def residenceVisaMonths : Nat := 4

/-- AR decision deadline, in working days: "decidido no prazo de 90 dias".
Source: Lei 23/2007 [corpo] art. 82 n.º 5 (vigor 2026-09-11); DL 4/2015 [anexo] art. 87 c) (vigor
1900-01-01). -/
def arDecision : Nat := 90

/-- With the extension: "o qual pode ser prorrogado por 30 dias", also working days.
Source: Lei 23/2007 [corpo] art. 82 n.º 5 (vigor 2026-09-11). -/
def arDecisionMax : Nat := arDecision + 30

/-- Renewal, in working days: "deve ser decidido no prazo de 60 dias". Source: Lei 23/2007 [corpo]
art. 82 n.º 6 (vigor 2026-09-11); DL 4/2015 [anexo] art. 87 c) (vigor 1900-01-01). -/
def renewalDecision : Nat := 60

/-- Renewal receipt, in continuous days (a duration): "produz os mesmos efeitos do título de
residência durante um prazo de 60 dias, renovável". Source: Lei 23/2007 [corpo] art. 78 n.º 7 (vigor
2026-09-11). -/
def receiptDays : Nat := 60

/-- With an application lodged on day `k` of the residence visa, the decision deadline, extended or
not, falls after the 4-month stay, whatever `k`. `h` holds for every date: four calendar months have
at most 123 days. -/
theorem residence_visa_decision_overrun (C : Cal) (entry : Date) (k : Nat)
    (h : (addMonths entry residenceVisaMonths).toDays ≤ entry.toDays + 123) :
    (addMonths entry residenceVisaMonths).toDays < cpaEnd C false (entry.toDays + k) arDecision ∧
    (addMonths entry residenceVisaMonths).toDays <
      cpaEnd C false (entry.toDays + k) arDecisionMax := by
  have h1 := cpa_weekend_floor C (entry.toDays + k) arDecision (by decide)
  have h2 := cpa_weekend_floor C (entry.toDays + k) arDecisionMax (by decide)
  simp only [arDecisionMax, arDecision] at h1 h2 ⊢
  omega

/-- The receipt, counted from the filing, ends before the last day to decide the renewal: a decision
may be on time and come after the receipt, if it is not renewed (78 n.º 7). -/
theorem receipt_ends_before_decision_period (C : Cal) (filed : Nat) :
    filed + receiptDays < cpaEnd C false filed renewalDecision := by
  have h := cpa_weekend_floor C filed renewalDecision (by decide)
  simp only [renewalDecision, receiptDays] at h ⊢
  omega

/-- Filed on 2 March 2026: the 60 working days end on 27 May, 86 days later. The receipt ends on 1
May, and one renewal covers the rest. -/
theorem receipt_renewed_once_2026 :
    let filed := Date.toDays ⟨2026, 3, 2⟩
    cpaEnd pt false filed renewalDecision = Date.toDays ⟨2026, 5, 27⟩ ∧
    filed + receiptDays = Date.toDays ⟨2026, 5, 1⟩ ∧
    cpaEnd pt false filed renewalDecision ≤ filed + 2 * receiptDays := by decide +kernel

/-! ## 2. Residence permits as renewal chains -/

/-- A permit chain in months: initial validity, renewal period, optional cap on total stay. -/
structure Chain where
  init : Nat
  renew : Nat
  cap : Option Nat
  deriving DecidableEq, Repr

/-- End of the `k`-th title (k = 0: initial title), in months. -/
def Chain.endAt (c : Chain) (k : Nat) : Nat := c.init + c.renew * k

/-- Title `k` is legally issuable (within the cap). -/
def Chain.ok (c : Chain) (k : Nat) : Bool :=
  (c.renew > 0 || k == 0) && match c.cap with | none => true | some t => c.endAt k ≤ t

/-- Least `k ≤ 10` whose title reaches `m` months of holding, if any. -/
def Chain.renewalsTo (c : Chain) (m : Nat) : Option Nat :=
  (List.range 11).find? fun k => c.ok k && decide (m ≤ c.endAt k)

/-- Temporary AR: "válida pelo período de dois anos … renovável por períodos sucessivos de três anos".
Source: Lei 23/2007 [corpo] art. 75 n.º 1 (vigor 2025-10-23). -/
def tempAR : Chain := ⟨24, 36, none⟩
/-- Family member of a permanent resident: "válida por dois anos, renovável por períodos sucessivos de
três anos". Source: Lei 23/2007 [corpo] art. 107 n.º 2 (vigor 2022-08-26). -/
def familyOfPermanent : Chain := ⟨24, 36, none⟩
/-- Blue card: "validade inicial de dois anos, renovável por períodos sucessivos de três anos".
Source: Lei 23/2007 [corpo] art. 121-E n.º 1 (vigor 2023-10-29). -/
def blueCard : Chain := ⟨24, 36, none⟩
/-- HE students: "válida por três anos, renovável por iguais períodos".
Source: Lei 23/2007 [corpo] art. 91 n.º 2 (vigor 2026-09-11). -/
def heStudent : Chain := ⟨36, 36, none⟩
/-- Researchers: "válida por dois anos, renovável por iguais períodos".
Source: Lei 23/2007 [corpo] art. 91-B n.º 6 (vigor 2023-10-29). -/
def researcher : Chain := ⟨24, 24, none⟩
/-- Investment: "É renovada … por períodos de dois anos" (initial: 75 n.º 1, two years).
Source: Lei 23/2007 [corpo] art. 90-A n.º 2 (vigor 2022-08-26); art. 75 n.º 1 (vigor 2025-10-23). -/
def investment : Chain := ⟨24, 24, none⟩
/-- Secondary students: "não pode exceder um ano, renovável por iguais períodos".
Source: Lei 23/2007 [corpo] art. 92 n.º 2 (vigor 2026-09-11). -/
def secondaryStudent : Chain := ⟨12, 12, none⟩
/-- Volunteers: "válida por um ano … não podendo ser renovada".
Source: Lei 23/2007 [corpo] art. 94 n.º 2 (vigor 2017-11-26). -/
def volunteer : Chain := ⟨12, 0, some 12⟩
/-- ICT managers/specialists: "validade de um ano … renovada por iguais períodos, até ao limite de três
anos". Source: Lei 23/2007 [corpo] art. 124-B n.º 7 (vigor 2023-10-29); art. 124-C n.º 1 f)
(vigor 1900-01-01); art. 124-E n.º 7 (vigor 2023-10-29). -/
def ictManager : Chain := ⟨12, 12, some 36⟩
/-- ICT trainees: limit "de um ano". Same sources. -/
def ictTrainee : Chain := ⟨12, 12, some 12⟩

/-- Permanent AR: "titulares de autorização de residência temporária há pelo menos cinco anos".
Source: Lei 23/2007 [corpo] art. 80 n.º 1 a) (vigor 2012-10-08). -/
def permanentMonths : Nat := 60

/-- **Finding.** Renewals needed to reach 5 years of holding. -/
theorem renewals_to_5y :
    tempAR.renewalsTo 60 = some 1 ∧ blueCard.renewalsTo 60 = some 1 ∧
    heStudent.renewalsTo 60 = some 1 ∧ familyOfPermanent.renewalsTo 60 = some 1 ∧
    researcher.renewalsTo 60 = some 2 ∧ investment.renewalsTo 60 = some 2 ∧
    secondaryStudent.renewalsTo 60 = some 4 := by decide

/-- **Finding.** No ICT chain reaches 5 years (∀ k). -/
theorem ict_never_5y (k : Nat) :
    ¬ (ictManager.ok k = true ∧ 60 ≤ ictManager.endAt k) ∧
    ¬ (ictTrainee.ok k = true ∧ 60 ≤ ictTrainee.endAt k) := by
  simp [Chain.ok, Chain.endAt, ictManager, ictTrainee]; omega

/-- **Finding.** Volunteers never reach 5 years (∀ k). -/
theorem volunteer_never_5y (k : Nat) : ¬ (volunteer.ok k = true ∧ 60 ≤ volunteer.endAt k) := by
  simp [Chain.ok, Chain.endAt, volunteer]

/-- For uncapped chains with positive renewal, every holding time is reachable (∀ m). -/
theorem uncapped_reaches (c : Chain) (hc : c.cap = none) (hr : 0 < c.renew) (m : Nat) :
    ∃ k, c.ok k = true ∧ m ≤ c.endAt k := by
  refine ⟨m, ?_, ?_⟩
  · simp [Chain.ok, hc]; omega
  · simp only [Chain.endAt]
    have : m ≤ c.renew * m := Nat.le_mul_of_pos_left m hr
    omega

/-- Renewal filing deadline: "deve ser solicitada … até 30 dias antes de expirar a sua validade".
Source: Lei 23/2007 [corpo] art. 78 n.º 1 (vigor 2026-09-11); art. 121-E n.º 2 (vigor 2023-10-29).
Day (from first issue) by which the renewal of the title ending at `endYears` must be filed. -/
def renewDeadline (yr endYears : Nat) : Nat := endYears * yr - 30

/-- **Finding.** On the 2 + 3 chain both renewal deadlines (2 y − 30 d, 5 y − 30 d) precede the 5-year
eligibility of 80 n.º 1 a), the third (8 y − 30 d) does not: two filings are unavoidable. -/
theorem temp_two_filings_before_permanent (yr : Nat) (h : 30 < yr) :
    tempAR.endAt 0 = 2 * 12 ∧ tempAR.endAt 1 = permanentMonths ∧ tempAR.endAt 2 = 8 * 12 ∧
    renewDeadline yr 2 < 5 * yr ∧ renewDeadline yr 5 < 5 * yr ∧ ¬ renewDeadline yr 8 < 5 * yr := by
  simp [renewDeadline, tempAR, Chain.endAt, permanentMonths]; omega

/-- The 3 + 3 student chain needs only one filing before 5 years. -/
theorem student_one_filing_before_permanent (yr : Nat) (h : 30 ≤ yr) :
    heStudent.endAt 0 = 3 * 12 ∧ heStudent.endAt 1 = 6 * 12 ∧
    renewDeadline yr 3 < 5 * yr ∧ ¬ renewDeadline yr 6 < 5 * yr := by
  simp [renewDeadline, heStudent, Chain.endAt]; omega

/-- Family reunification: "titular de autorização de residência válida há pelo menos dois anos";
15 months for a spouse with 18 months' prior cohabitation; no wait for n.º 3 cases.
Source: Lei 23/2007 [corpo] art. 98 n.ºs 1–3 (vigor 2025-10-23). Months of AR required. -/
def reunifWait (spouse18 exempt : Bool) : Nat :=
  if exempt then 0 else if spouse18 then 15 else 24

/-- **Finding.** On a first temporary title (2 years) the general 98 n.º 1 wait is met only at the
title's expiry, i.e. strictly after its renewal deadline, for every year length. -/
theorem reunification_never_before_first_deadline (yr : Nat) (h : 30 < yr) :
    reunifWait false false = tempAR.init ∧ renewDeadline yr 2 < 2 * yr := by
  simp [reunifWait, tempAR, renewDeadline]; omega

/-- Reunification decision: 9 months, extendable by an equal period "com exceção dos casos previstos
nos n.os 1 e 2 do artigo 98.º". Counted date to date, and only the end moves to a working day.
Source: Lei 23/2007 [corpo] art. 105 n.ºs 1–2 (vigor 2025-10-23); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01); DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def reunifDecisionMax (exempt : Bool) : Nat := if exempt then 9 + 9 else 9

/-- Worst-case months from first AR to decision: exempt cases (with extension) are still faster than
the 98 n.º 2 spouse case, itself faster than the general case. -/
theorem reunif_worst_order :
    reunifWait false true + reunifDecisionMax true < reunifWait true false + reunifDecisionMax false ∧
    reunifWait true false + reunifDecisionMax false < reunifWait false false + reunifDecisionMax false
    := by decide

/-- Autonomous AR for family members: after two years (107 n.º 3); immediately for a spouse married
"há mais de cinco anos" (107 n.º 5). Source: Lei 23/2007 [corpo] art. 107 n.ºs 3, 5 (vigor
2022-08-26). `months` since first AR, `marriageMonths` at first AR. -/
def autonomous (months marriageMonths : Nat) : Bool := marriageMonths > 60 || months ≥ 24

/-- (The 107 n.º 3 branch "independentemente do referido prazo, sempre que o titular … tenha filhos
menores residentes em Portugal" and the 107 n.º 4 exceptional cases are not modelled.)
Autonomy is monotone in elapsed time and in marriage length. -/
theorem autonomous_mono (m m' a a' : Nat) (h1 : m ≤ m') (h2 : a ≤ a') :
    autonomous m a = true → autonomous m' a' = true := by
  simp [autonomous]; omega

/-! ### Blue card validity (121-E n.º 1) and salary thresholds -/

/-- Literal reading of 121-E n.º 1: 24 months unless the contract is shorter, then contract + 3. -/
def blueCardValidity (contract : Nat) : Nat := if contract < 24 then contract + 3 else 24

/-- Capped reading: contract + 3, never above two years. -/
def blueCardValidityCapped (contract : Nat) : Nat := min (contract + 3) 24

/-- **Finding.** The literal reading is not monotone: 23-month contract → 26 months, 24 → 24. -/
theorem blueCard_literal_not_mono :
    blueCardValidity 23 = 26 ∧ blueCardValidity 24 = 24 ∧
    ¬ (∀ a b, a ≤ b → blueCardValidity a ≤ blueCardValidity b) := by
  refine ⟨by decide, by decide, fun h => ?_⟩
  have := h 23 24 (by decide); simp [blueCardValidity] at this

theorem blueCard_capped_mono (a b : Nat) (h : a ≤ b) :
    blueCardValidityCapped a ≤ blueCardValidityCapped b := by
  simp [blueCardValidityCapped]; omega

/-- **Finding.** The readings differ exactly for 22- and 23-month contracts. -/
theorem blueCard_readings_differ_iff (c : Nat) :
    blueCardValidity c ≠ blueCardValidityCapped c ↔ (c = 22 ∨ c = 23) := by
  simp [blueCardValidity, blueCardValidityCapped]; split <;> omega

/-- Blue card salary test: "remuneração anual de pelo menos 1,5 vezes o salário anual bruto médio
nacional". Source: Lei 23/2007 [corpo] art. 121-B n.º 1 a) (vigor 2023-10-29). Amounts in cents. -/
def blueOk (r s : Int) : Bool := 2 * r ≥ 3 * s

/-- 61-A visa salary test: "1,5 vezes o salário anual bruto médio nacional ou três vezes o valor do
IAS". Source: Lei 23/2007 [corpo] art. 61-A n.º 1 a) (vigor 2023-10-29). `k` = number of IAS units per
year under the chosen reading (1 if IAS is taken as an annual figure as written, 12 or 14 if the
"três vezes o IAS" is read as a monthly wage). -/
def visa61AOk (r s i k : Int) : Bool := 2 * r ≥ 3 * s || r ≥ 3 * k * i

theorem visa61A_weaker_than_blueCard (r s i k : Int) : blueOk r s = true → visa61AOk r s i k = true := by
  simp [blueOk, visa61AOk]; omega

/-- **Finding.** Some salary passes the 61-A visa but fails the blue card iff the IAS branch is
below 1,5 × the average wage (any reading `k`). -/
theorem visa61A_gap_iff (s i k : Int) :
    (∃ r, visa61AOk r s i k = true ∧ blueOk r s = false) ↔ 2 * (3 * k * i) < 3 * s := by
  constructor
  · rintro ⟨r, h1, h2⟩
    simp [visa61AOk, blueOk] at h1 h2; omega
  · intro h; exact ⟨3 * k * i, by simp [visa61AOk, blueOk]; omega⟩

/-- 61-A n.º 2 variant: "1,2 vezes o salário bruto médio nacional, ou duas vezes o valor do IAS";
121-B n.º 1 a) second limb: "1,2 vezes". Source: Lei 23/2007 [corpo] art. 61-A n.º 2 (vigor
2023-10-29); art. 121-B n.º 1 a) (vigor 2023-10-29). -/
def blueOkN2 (r s : Int) : Bool := 5 * r ≥ 6 * s
def visa61AOkN2 (r s i k : Int) : Bool := 5 * r ≥ 6 * s || r ≥ 2 * k * i

theorem visa61A_weaker_n2 (s i k : Int) :
    (∀ r, blueOkN2 r s = true → visa61AOkN2 r s i k = true) ∧
    ((∃ r, visa61AOkN2 r s i k = true ∧ blueOkN2 r s = false) ↔ 5 * (2 * k * i) < 6 * s) := by
  refine ⟨fun r => by simp [blueOkN2, visa61AOkN2]; omega, ⟨?_, ?_⟩⟩
  · rintro ⟨r, h1, h2⟩
    simp [visa61AOkN2, blueOkN2] at h1 h2; omega
  · intro h; exact ⟨2 * k * i, by simp [visa61AOkN2, blueOkN2]; omega⟩

/-! ### Long-term status vs permanent AR -/

/-- Months credited towards 126 n.º 1 a), in half-months: study periods "tomado em conta, em metade".
Source: Lei 23/2007 [corpo] art. 126 n.ºs 1 a), 3 (vigor 2012-10-08). -/
def ltCreditHalf (study other : Nat) : Nat := study + 2 * other

def ltEligible (study other : Nat) : Bool := ltCreditHalf study other ≥ 2 * 60

/-- Permanent AR counts all temporary AR time (80 n.º 1 a)). -/
def permEligible (study other : Nat) : Bool := study + other ≥ permanentMonths

/-- **Finding.** EU long-term eligibility implies permanent-AR eligibility, never conversely for a
former student short of the doubled credit. -/
theorem lt_vs_permanent_students (s o : Nat) :
    (ltEligible s o = true → permEligible s o = true) ∧
    (0 < s → s + o = 60 → ltEligible s o = false) := by
  simp [ltEligible, permEligible, ltCreditHalf, permanentMonths]; omega

theorem ex_student_gap :
    permEligible 36 24 = true ∧ ltEligible 36 24 = false ∧ ltEligible 36 42 = true ∧
    ltEligible 36 41 = false := by decide

/-- Absences that do not interrupt the 126 n.º 1 a) clock: each "inferiores a 6 meses consecutivos"
and in total not exceeding "10 meses". Source: Lei 23/2007 [corpo] art. 126 n.º 4 (vigor 2012-10-08). -/
def clock126 (abs : List Nat) : Bool := abs.all (· < 6) && decide (abs.sum ≤ 10)

/-- Blue-card version: "inferiores a 12 meses consecutivos e não excedam, na totalidade, 18 meses".
Source: Lei 23/2007 [corpo] art. 121-I n.º 3 (vigor 2023-10-29). -/
def clock121I (abs : List Nat) : Bool := abs.all (· < 12) && decide (abs.sum ≤ 18)

theorem blueCard_absence_more_lenient (abs : List Nat) :
    clock126 abs = true → clock121I abs = true := by
  simp only [clock126, clock121I, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
  rintro ⟨h1, h2⟩
  exact ⟨fun x hx => by have := h1 x hx; omega, by omega⟩

/-- Temporary-AR cancellation for absence: "seis meses consecutivos ou oito meses interpolados, no
período total de validade da autorização". Source: Lei 23/2007 [corpo] art. 85 n.º 2 a) (vigor
2026-09-11). Absences within one validity period. -/
def cancel85a (abs : List Nat) : Bool := abs.any (· ≥ 6) || decide (abs.sum ≥ 8)

/-- **Finding.** 85 n.º 2 a) (per title) and 126 n.º 4 (over 5 years) are incomparable on the 2 + 3
chain. -/
theorem absence_85_vs_126_incomparable :
    (cancel85a [5, 2] = false ∧ cancel85a [5, 2] = false ∧ clock126 ([5, 2] ++ [5, 2]) = false) ∧
    (cancel85a [5, 3] = true ∧ clock126 ([5, 3] ++ []) = true) := by decide

/-- Under a 126-compliant pattern, only the interpolated-total branch of 85 n.º 2 a) can fire. -/
theorem clock126_only_total_cancels (abs : List Nat) (h : clock126 abs = true) :
    cancel85a abs = decide (abs.sum ≥ 8) := by
  simp only [clock126, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  have : abs.any (· ≥ 6) = false := by
    simp only [List.any_eq_false, decide_eq_true_eq]
    intro x hx; have := h.1 x hx; omega
  simp [cancel85a, this]

/-- An absence profile: longest consecutive absence from Portugal, and longest consecutive absence
from the EU (months). -/
structure Away where
  fromPT : Nat
  fromEU : Nat
  deriving DecidableEq, Repr

/-- Permanent AR cancellable: "24 meses seguidos". Source: Lei 23/2007 [corpo] art. 85 n.º 2 b)
(vigor 2026-09-11) (the "30 meses interpolados" branch is not needed here). -/
def cancelPermanent (a : Away) : Bool := a.fromPT ≥ 24

/-- Long-term status lost: "Ausência do território da União Europeia por um período de 12 meses
consecutivos" or "do território nacional por um período de seis anos consecutivos".
Source: Lei 23/2007 [corpo] art. 131 n.º 1 c), e) (vigor 2023-10-29). -/
def loseLT (a : Away) : Bool := a.fromEU ≥ 12 || a.fromPT ≥ 72

/-- Ex-blue-card holders: "alargado para 24 meses consecutivos".
Source: Lei 23/2007 [corpo] art. 121-I n.º 5 (vigor 2023-10-29). -/
def loseLTBlue (a : Away) : Bool := a.fromEU ≥ 24 || a.fromPT ≥ 72

/-- **Finding.** Incomparable protections (absence from the EU implies absence from PT). -/
theorem permanent_vs_ltr_incomparable :
    (cancelPermanent ⟨25, 0⟩ = true ∧ loseLT ⟨25, 0⟩ = false) ∧
    (cancelPermanent ⟨13, 13⟩ = false ∧ loseLT ⟨13, 13⟩ = true) := by decide

theorem loseLTBlue_weaker (a : Away) : loseLTBlue a = true → loseLT a = true := by
  simp [loseLTBlue, loseLT]; omega

/-- Long-term status decision: 6 months, + 3 in exceptional cases, silence after 9 months =
deferimento. Likewise 117 n.ºs 4, 5, 7 (3 + 3, silence at 6). Counted date to date, and only the end
moves. Source: Lei 23/2007 [corpo] art. 129 n.ºs 4–6 (vigor 2023-10-29); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def ltDecision : Nat × Nat × Nat := (6, 3, 9)
def ltOtherMSDecision : Nat × Nat × Nat := (3, 3, 6)

/-- Tacit approval never pre-empts a lawfully extended decision period (in both procedures). -/
theorem tacit_coherent (d : Nat) :
    (d ≤ ltDecision.1 + ltDecision.2.1 → d ≤ ltDecision.2.2) ∧
    (d ≤ ltOtherMSDecision.1 + ltOtherMSDecision.2.1 → d ≤ ltOtherMSDecision.2.2) := by
  simp only [ltDecision, ltOtherMSDecision]; omega

/-! ## 3. Mobility windows "até N dias em qualquer período de M dias" -/

/-- Number of days present in `[s, s+n)`. -/
def cnt (f : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => cnt f s n + (if f (s + n) then 1 else 0)

/-- Rolling-window compliance up to day `h`. -/
def windowOk (cap win : Nat) (f : Nat → Bool) (h : Nat) : Prop := ∀ s ≤ h, cnt f s win ≤ cap

theorem cnt_mono (f : Nat → Bool) (s : Nat) : ∀ m n, m ≤ n → cnt f s m ≤ cnt f s n := by
  intro m n h
  induction n with
  | zero => have : m = 0 := by omega
            subst this; simp
  | succ n ih =>
    rcases Nat.lt_or_ge m (n + 1) with h' | h'
    · have := ih (by omega); simp only [cnt]; split <;> omega
    · have : m = n + 1 := by omega
      subst this; exact Nat.le_refl _

theorem cnt_full (f : Nat → Bool) (s : Nat) : ∀ n, (∀ d, s ≤ d → d < s + n → f d = true) → cnt f s n = n := by
  intro n
  induction n with
  | zero => intro _; rfl
  | succ n ih =>
    intro h
    have h1 := ih (fun d h1 h2 => h d h1 (by omega))
    have h2 := h (s + n) (by omega) (by omega)
    simp [cnt, h1, h2]

/-- **Finding.** A continuous presence of `cap + 1` days starting at `a ≤ h` breaches the rolling cap. -/
theorem continuous_stay_violates (cap win a h : Nat) (f : Nat → Bool) (hw : cap < win) (ha : a ≤ h)
    (hf : ∀ d, a ≤ d → d < a + (cap + 1) → f d = true) : ¬ windowOk cap win f h := by
  intro hok
  have h1 := hok a ha
  have h2 := cnt_mono f a (cap + 1) win (by omega)
  have h3 := cnt_full f a (cap + 1) hf
  omega

/-- Short-term mobility caps. Source: Lei 23/2007 [corpo] art. 121-L n.º 1 (vigor 1900-01-01) and
art. 124-E n.º 1 (vigor 2023-10-29) "até 90 dias em qualquer período de 180 dias"; art. 91-C n.º 1
(vigor 2023-10-29) "180 dias por cada período de 360 dias"; art. 91-A n.º 1 (vigor 2023-10-29)
"período máximo de 360 dias". -/
def blueMobility : Nat × Nat := (90, 180)
def ictMobility : Nat × Nat := (90, 180)
def researcherMobility : Nat × Nat := (180, 360)
def studentMobilityMax : Nat := 360

/-- Application deadlines for long-term mobility, counted back from the end of short-term
mobility: researchers "30 dias antes do termo do prazo de 180 dias" (91-C n.º 3), ICT "até 20 dias
antes de terminar a mobilidade de curto prazo" (124-E n.º 3). Latest filing day. -/
def researcherFileBy : Nat := researcherMobility.1 - 30
def ictFileBy : Nat := ictMobility.1 - 20

theorem mobility_instances (f : Nat → Bool) (a h : Nat) (ha : a ≤ h) :
    ((∀ d, a ≤ d → d < a + 91 → f d = true) →
      ¬ windowOk shortStayCap.1 shortStayCap.2 f h ∧ ¬ windowOk blueMobility.1 blueMobility.2 f h ∧
      ¬ windowOk ictMobility.1 ictMobility.2 f h) ∧
    ((∀ d, a ≤ d → d < a + 181 → f d = true) →
      ¬ windowOk researcherMobility.1 researcherMobility.2 f h) := by
  refine ⟨fun hf => ⟨?_, ?_, ?_⟩, fun hf => ?_⟩ <;>
    exact continuous_stay_violates _ _ a h f (by decide) ha hf

/-! ## 4. Removal: leaving periods, detention, entry bans, accessory expulsion -/

/-- "deve abandonar o território nacional no prazo que lhe for fixado, entre 20 e 30 dias".
Source: Lei 23/2007 [corpo] art. 138 n.º 1 (vigor 2026-09-11). -/
def leaveAfterRefusal (d : Nat) : Bool := 20 ≤ d && d ≤ 30
/-- "no prazo que lhe for fixado, entre 10 e 20 dias". Source: Lei 23/2007 [corpo] art. 160 n.º 1
(vigor 2026-09-11). -/
def leaveAfterRemoval (d : Nat) : Bool := 10 ≤ d && d ≤ 20

/-- **Finding.** Removal periods never exceed refusal periods; they share only the value 20. -/
theorem leave_periods_meet (a b : Nat) :
    (leaveAfterRefusal a = true → leaveAfterRemoval b = true → b ≤ a) ∧
    (leaveAfterRefusal a = true ∧ leaveAfterRemoval a = true ↔ a = 20) := by
  simp [leaveAfterRefusal, leaveAfterRemoval]; omega

/-- Detention before the removal decision: "limite de 180 dias, prorrogáveis por igual período".
Source: Lei 23/2007 [corpo] art. 146 n.º 3 (vigor 2026-09-11). After the decision: "por período não
superior a 180 dias". Source: art. 160 n.º 3 a) (vigor 2026-09-11). -/
def detentionPre : Nat := 180 + 180
def detentionPost : Nat := 180

/-- Cumulative detention, compared with 18 months of at least 30 days (arithmetic only). -/
theorem detention_total (mo : Nat) (h : 30 ≤ mo) :
    detentionPre + detentionPost = 540 ∧ detentionPre + detentionPost ≤ 18 * mo := by
  simp [detentionPre, detentionPost]; omega

/-- Entry bans (months): after removal "até cinco anos" unless grave threat (144 n.º 1); after
voluntary return "até três anos" (144 n.º 4); readmission "três anos" (167); assisted return: 3 years
(139 n.º 3); SIS return alert after the duty to leave: 1 year (138 n.º 7).
Source: Lei 23/2007 [corpo] art. 144 n.ºs 1, 4 (vigor 2026-09-11); art. 167 (vigor 2022-08-26);
art. 139 n.º 3 (vigor 2026-09-11); art. 138 n.º 7 (vigor 2026-09-11). -/
def banRemovalMax (threat : Bool) : Option Nat := if threat then none else some 60
def banVoluntaryMax : Nat := 36
def banReadmission : Nat := 36
def returnAidBar : Nat := 36
def sisReturnAlert : Nat := 12

/-- Archiving: "decorra o dobro do tempo concretamente determinado para a interdição".
Source: Lei 23/2007 [corpo] art. 149 n.º 4 (vigor 2026-09-11). -/
def archiveAfter (ban : Nat) : Nat := 2 * ban

/-- Ban ordering, and archiving never precedes the end of the ban and never exceeds 10 years when
no threat is found (∀ lawful ban). -/
theorem ban_order (ban : Nat) (h : ban ≤ 60) :
    sisReturnAlert < banVoluntaryMax ∧ banVoluntaryMax = banReadmission ∧
    banReadmission = returnAidBar ∧ banVoluntaryMax < 60 ∧
    ban ≤ archiveAfter ban ∧ archiveAfter ban ≤ 120 := by
  simp [sisReturnAlert, banVoluntaryMax, banReadmission, returnAidBar, archiveAfter]; omega

/-- Accessory expulsion execution, in sixths of a month: "Metade da pena, nos casos de condenação
em pena igual ou inferior a cinco anos" / "Dois terços da pena … superior a cinco anos"; early
execution "logo que cumprido um terço da pena" only for sentences ≤ 5 years.
Source: Lei 23/2007 [corpo] art. 151 n.ºs 4–5 (vigor 2015-06-24). `p` in months. -/
def expulsionExec (p : Nat) : Nat := if p ≤ 60 then 3 * p else 4 * p
def expulsionEarly (p : Nat) : Option Nat := if p ≤ 60 then some (2 * p) else none

/-- Earliest possible execution point (sixths of a month). -/
def earliestExec (p : Nat) : Nat := match expulsionEarly p with | some e => e | none => expulsionExec p

theorem expulsion_exec_mono (p q : Nat) (h : p ≤ q) : expulsionExec p ≤ expulsionExec q := by
  simp [expulsionExec]; split <;> split <;> omega

/-- **Finding.** One more month beyond 5 years moves execution from 30 months to 40 months 4/6:
a jump of 64 sixths (10 months 20 days at 30-day months). -/
theorem expulsion_exec_cliff : expulsionExec 61 - expulsionExec 60 = 64 := by decide

/-- **Finding.** The earliest execution point doubles across the 5-year line (20 → 40 ⅔ months)
and is monotone elsewhere. -/
theorem early_exec_lost :
    earliestExec 60 = 120 ∧ earliestExec 61 = 244 ∧
    ∀ p q, p ≤ q → earliestExec p ≤ earliestExec q := by
  refine ⟨by decide, by decide, fun p q h => ?_⟩
  unfold earliestExec expulsionEarly expulsionExec
  by_cases hp : p ≤ 60 <;> by_cases hq : q ≤ 60 <;> simp [hp, hq] <;> omega

/-! ## 5. Crimes 183–187 against the CP general part -/

/-- CP limits re-stated. Source: DL 48/1995 [corpo] art. 41 n.ºs 1–3 (vigor 2007-09-15)
"A pena de prisão tem, em regra, a duração mínima de 1 mês e a duração máxima de 20 anos."
"O limite máximo da pena de prisão é de 25 anos nos casos previstos na lei." Months. -/
def cpMin : Nat := 1
def cpMax : Nat := 240
def cpAbsMax : Nat := 300
/-- Source: DL 48/1995 [corpo] art. 47 n.º 1 (vigor 2007-09-15) "em regra, o limite mínimo de
10 dias e o máximo de 360". -/
def cpFineMin : Nat := 10
def cpFineMax : Nat := 360
/-- Source: DL 48/1995 [corpo] art. 23 n.º 1 (vigor 1900-01-01) "a tentativa só é punível se ao crime
consumado respectivo corresponder pena superior a 3 anos de prisão". -/
def attemptDefault (maxM : Nat) : Bool := maxM > 36

/-- A crime frame: prison months, optional alternative fine maximum (days), explicit attempt clause,
legal-person doubling clause. -/
structure Frame where
  lo : Nat
  hi : Nat
  fineMax : Option Nat
  attempt : Bool
  lpDouble : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 23/2007 [corpo] art. 183 n.ºs 1–5 (vigor 2012-10-08): "prisão até 3 anos"; "de um
a cinco anos"; "de 2 a 8 anos"; "A tentativa é punível"; legal persons: "multa, cujos limites mínimo e
máximo são elevados ao dobro". -/
def f183_1 : Frame := ⟨1, 36, none, true, true⟩
def f183_2 : Frame := ⟨12, 60, none, true, true⟩
def f183_3 : Frame := ⟨24, 96, none, true, true⟩
/-- Source: Lei 23/2007 [corpo] art. 184 n.ºs 1–5 (vigor 2012-10-08): "de um a seis anos" (n.ºs 1–2),
"de dois a oito anos" (n.º 3), attempt and doubling clauses. -/
def f184_1 : Frame := ⟨12, 72, none, true, true⟩
def f184_3 : Frame := ⟨24, 96, none, true, true⟩
/-- Source: Lei 23/2007 [corpo] art. 185 n.ºs 1–3 (vigor 2012-10-08): "de um a cinco anos";
"de forma reiterada … de dois a seis anos"; attempt clause; no doubling clause. -/
def f185_1 : Frame := ⟨12, 60, none, true, false⟩
def f185_2 : Frame := ⟨24, 72, none, true, false⟩
/-- Source: Lei 23/2007 [corpo] art. 185-A n.ºs 1–5, 7 (vigor 2012-10-08): "prisão até um ano ou …
multa até 240 dias"; "até dois anos ou pena de multa até 480 dias" (n.ºs 2, 3); "de um a cinco anos";
"de dois a seis anos"; legal persons: limits "elevados ao dobro". No attempt clause. -/
def f185A_1 : Frame := ⟨1, 12, some 240, false, true⟩
def f185A_2 : Frame := ⟨1, 24, some 480, false, true⟩
def f185A_3 : Frame := ⟨1, 24, some 480, false, true⟩
def f185A_4 : Frame := ⟨12, 60, none, false, true⟩
def f185A_5 : Frame := ⟨24, 72, none, false, true⟩
/-- Source: Lei 23/2007 [corpo] art. 186 n.ºs 1–3 (vigor 2012-10-08): "de um a cinco anos";
"de dois a seis anos"; attempt clause. -/
def f186_1 : Frame := ⟨12, 60, none, true, false⟩
def f186_2 : Frame := ⟨24, 72, none, true, false⟩
/-- Source: Lei 23/2007 [corpo] art. 187 n.º 1 (vigor 1900-01-01): "prisão até 2 anos ou multa até
100 dias". -/
def f187_1 : Frame := ⟨1, 24, some 100, false, false⟩

def catalogue : List (String × Frame) :=
  [("183.1", f183_1), ("183.2", f183_2), ("183.3", f183_3), ("184.1", f184_1), ("184.3", f184_3),
   ("185.1", f185_1), ("185.2", f185_2), ("185-A.1", f185A_1), ("185-A.2", f185A_2),
   ("185-A.3", f185A_3), ("185-A.4", f185A_4), ("185-A.5", f185A_5), ("186.1", f186_1),
   ("186.2", f186_2), ("187.1", f187_1)]

/-- All frames lie within CP 41 n.º 1 (min ≥ 1 month, max ≤ 20 years, min ≤ max). -/
theorem cp41_all : catalogue.all (fun p => cpMin ≤ p.2.lo && p.2.lo ≤ p.2.hi && p.2.hi ≤ cpMax) := by
  decide

/-- **Finding.** Alternative fines above the CP 47 n.º 1 "em regra" maximum. -/
theorem fine_over_cp47 :
    (catalogue.filter (fun p => match p.2.fineMax with | some y => y > cpFineMax | none => false)).map
      Prod.fst = ["185-A.2", "185-A.3"] := by decide

/-- **Finding.** Attempt clauses needed (CP 23 n.º 1 would not apply). -/
theorem attempt_needed :
    (catalogue.filter (fun p => p.2.attempt && !attemptDefault p.2.hi)).map Prod.fst = ["183.1"] := by
  decide

theorem attempt_redundant :
    (catalogue.filter (fun p => p.2.attempt && attemptDefault p.2.hi)).map Prod.fst =
      ["183.2", "183.3", "184.1", "184.3", "185.1", "185.2", "186.1", "186.2"] := by decide

/-- Attempt not punishable at all. -/
theorem attempt_none :
    (catalogue.filter (fun p => !p.2.attempt && !attemptDefault p.2.hi)).map Prod.fst =
      ["185-A.1", "185-A.2", "185-A.3", "187.1"] := by decide

/-- Dominance for individuals (prison limits; prison-only is more severe than an alternative fine). -/
def dominates (q b : Frame) : Bool :=
  b.lo ≤ q.lo && b.hi ≤ q.hi &&
    (match q.fineMax, b.fineMax with
     | none, _ => true | some _, none => false | some x, some y => y ≤ x)

/-- Qualified numbers dominate their base numbers. -/
theorem qualified_dominate :
    dominates f183_2 f183_1 && dominates f183_3 f183_2 && dominates f184_3 f184_1 &&
    dominates f185_2 f185_1 && dominates f185A_2 f185A_1 && dominates f185A_4 f185A_2 &&
    dominates f185A_4 f185A_3 && dominates f185A_5 f185A_4 && dominates f186_2 f186_1 = true := by
  decide

/-- Legal-person fine limits (days): "Um mês de prisão corresponde … a 10 dias de multa"; where the
individual penalty is "exclusiva ou alternativamente em multa … os mesmos dias de multa"; doubled
where the Lei 23/2007 article says so.
Source: DL 48/1995 [corpo] art. 90-B n.ºs 2–3 (vigor 2022-03-21); Lei 23/2007 [corpo] art. 183 n.º 5,
184 n.º 5, 185-A n.º 7 (vigor 2012-10-08). -/
def lpFine (f : Frame) : Nat × Nat :=
  let base : Nat × Nat := match f.fineMax with
    | some y => (cpFineMin, y)
    | none => (10 * f.lo, 10 * f.hi)
  if f.lpDouble then (2 * base.1, 2 * base.2) else base

/-- **Finding.** 185-A n.º 2 vs 183 n.º 1: individual frame dominated, legal-person ceiling higher. -/
theorem lp_inversion_183 :
    dominates f183_1 f185A_2 = true ∧ (lpFine f185A_2).2 = 960 ∧ (lpFine f183_1).2 = 720 := by
  decide

/-- **Finding.** 185-A n.º 2 vs 185 n.º 1 (no doubling clause in 185). -/
theorem lp_inversion_185 :
    dominates f185_1 f185A_2 = true ∧ (lpFine f185A_2).2 > (lpFine f185_1).2 := by decide

/-- General law: with doubling, an alternative-fine frame (fine max `y`) beats a prison-only frame
(prison max `b` months) for legal persons iff `y > 10·b`. -/
theorem lp_alt_beats_prison_iff (y b lo1 hi1 lo2 : Nat) (a1 a2 : Bool) :
    (lpFine ⟨lo1, hi1, some y, a1, true⟩).2 > (lpFine ⟨lo2, b, none, a2, true⟩).2 ↔ y > 10 * b := by
  simp [lpFine]

/-- Accessory expulsion of residents: "condenado por crime doloso em pena superior a 1 ano".
Source: Lei 23/2007 [corpo] art. 151 n.º 2 (vigor 2015-06-24). Non-residents: "superior a 6 meses"
(n.º 1). Sentence in months. -/
def accExpResident (s : Nat) : Bool := s > 12
def accExpNonResident (s : Nat) : Bool := s > 6

/-- **Finding.** No lawful sentence under a frame with max ≤ 12 months (185-A n.º 1) meets 151 n.º 2. -/
theorem resident_expulsion_unreachable (f : Frame) (s : Nat) (hf : f.hi ≤ 12) (hs : s ≤ f.hi) :
    accExpResident s = false := by
  simp [accExpResident]; omega

theorem resident_unreachable_list :
    (catalogue.filter (fun p => p.2.hi ≤ 12)).map Prod.fst = ["185-A.1"] := by decide

/-- 187 n.º 2: "o tribunal pode decretar acessoriamente … a expulsão" — no sentence threshold.
Modelled as a constant: `art187_extends_151` is therefore a definitional observation (187 n.º 2
states no threshold), and whether the 187 offender can be a *resident* in the sense of 151 n.º 2 is not
examined.
Source: Lei 23/2007 [corpo] art. 187 n.º 2 (vigor 1900-01-01). -/
def accExp187 (_s : Nat) : Bool := true

theorem art187_extends_151 (s : Nat) (h : s ≤ 12) :
    accExp187 s = true ∧ accExpResident s = false := by simp [accExp187, accExpResident]; omega

/-- Expulsion limits lifted for "pena de prisão igual ou superior a 5 anos".
Source: Lei 23/2007 [corpo] art. 135 n.º 2 a) (vigor 2026-09-11). -/
def lifts135 (s : Nat) : Bool := s ≥ 60

/-- Necessary condition only: 135 n.º 2 a) also requires the offence to be listed in art. 2 n.º 2 of
Framework Decision 2002/584/JAI, which is not modelled; the list gives the numbers whose frame
*permits* a sentence ≥ 5 years. -/
theorem lifts_135_iff :
    (catalogue.filter (fun p => lifts135 p.2.hi)).map Prod.fst =
      ["183.2", "183.3", "184.1", "184.3", "185.1", "185.2", "185-A.4", "185-A.5", "186.1",
       "186.2"] := by decide

/-- First grant: "Ausência de condenação por crime que em Portugal seja punível com pena privativa de
liberdade de duração superior a um ano". Source: Lei 23/2007 [corpo] art. 77 n.º 1 g) (vigor
2023-10-07). Renewal: "Não tenham sido condenados em pena ou penas que … ultrapassem um ano de
prisão". Source: art. 78 n.º 2 d) (vigor 2026-09-11) (same wording in 80 n.º 1 b)). -/
def grantBarred (f : Frame) : Bool := f.hi > 12
def renewalBarred (sentence : Nat) : Bool := sentence > 12

/-- **Finding.** Asymmetry between grant and renewal. -/
theorem grant_vs_renewal_asymmetry (f : Frame) (s : Nat) (hf : f.hi > 12) (hs : s ≤ 12) :
    grantBarred f = true ∧ renewalBarred s = false := by
  simp [grantBarred, renewalBarred]; omega

theorem grant_barred_list :
    (catalogue.filter (fun p => !grantBarred p.2)).map Prod.fst = ["185-A.1"] := by decide

/-! ## 6. Coimas -/

/-- Euros to cents. -/
def eur (x : Nat) : Nat := 100 * x

/-- Overstay tiers. Source: Lei 23/2007 [corpo] art. 192 n.º 1 a)–d) (vigor 2022-08-26)
"a) De (euro) 80 a (euro) 160, se o período de permanência não exceder 30 dias; b) De (euro) 160 a
(euro) 320, se … superior a 30 dias mas não exceder 90 dias; c) De (euro) 320 a (euro) 500, se …
superior a 90 dias mas não exceder 180 dias; d) De (euro) 500 a (euro) 700, se … superior a 180
dias." -/
def overstay (d : Nat) : Nat × Nat :=
  if d ≤ 30 then (eur 80, eur 160) else if d ≤ 90 then (eur 160, eur 320)
  else if d ≤ 180 then (eur 320, eur 500) else (eur 500, eur 700)

theorem overstay_mono (a b : Nat) (h : a ≤ b) :
    (overstay a).1 ≤ (overstay b).1 ∧ (overstay a).2 ≤ (overstay b).2 := by
  simp only [overstay, eur]; split <;> split <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> simp <;> omega

/-- **Finding.** Contiguity: at every tier boundary the maximum of the lower tier equals the minimum
of the upper tier. -/
theorem overstay_contiguous :
    ∀ d ∈ [30, 90, 180], (overstay d).2 = (overstay (d + 1)).1 := by decide

/-- Employer tiers. Source: Lei 23/2007 [corpo] art. 198-A n.º 1 a)–d) (vigor 2023-10-29)
"a) De (euro) 2000 a (euro) 10 000, se utilizar a atividade de 1 a 4 cidadãos; b) De (euro) 4000 a
(euro) 15 000, … de 5 a 10 …; c) De (euro) 6000 a (euro) 30 000, … de 11 a 50 …; d) De (euro) 10 000
a (euro) 90 000, … de mais de 50 cidadãos." -/
def employer (n : Nat) : Nat × Nat :=
  if n ≤ 4 then (eur 2000, eur 10000) else if n ≤ 10 then (eur 4000, eur 15000)
  else if n ≤ 50 then (eur 6000, eur 30000) else (eur 10000, eur 90000)

theorem employer_mono (a b : Nat) (h : a ≤ b) :
    (employer a).1 ≤ (employer b).1 ∧ (employer a).2 ≤ (employer b).2 := by
  simp only [employer, eur]; split <;> split <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> simp <;> omega

/-- Overlapping tiers: at each boundary the lower tier's maximum exceeds the upper tier's minimum. -/
theorem employer_overlap : ∀ n ∈ [4, 10, 50], (employer n).2 > (employer (n + 1)).1 := by decide

/-- Lodging-report tiers (literal). Source: Lei 23/2007 [corpo] art. 203 n.º 1 a)–c) (vigor
1900-01-01) "a) De (euro) 100 a (euro) 500, de 1 a 10 boletins …; b) De (euro) 200 a (euro) 900,
de 11 a 50 …; c) De (euro) 400 a (euro) 2000, … referente a mais de 51 cidadãos." -/
def lodging (n : Nat) : Option (Nat × Nat) :=
  if 1 ≤ n ∧ n ≤ 10 then some (eur 100, eur 500)
  else if 11 ≤ n ∧ n ≤ 50 then some (eur 200, eur 900)
  else if n > 51 then some (eur 400, eur 2000) else none

/-- Alternative reading of c): "51 or more". -/
def lodgingGe51 (n : Nat) : Option (Nat × Nat) :=
  if n = 51 then some (eur 400, eur 2000) else lodging n

/-- **Finding.** Under the literal text exactly 51 omitted records fall in no tier. -/
theorem lodging_gap_iff (n : Nat) (h : 1 ≤ n) : lodging n = none ↔ n = 51 := by
  simp only [lodging]; split <;> (try split) <;> (try split) <;> simp <;> omega

theorem lodging_ge51_total (n : Nat) (h : 1 ≤ n) : lodgingGe51 n ≠ none := by
  simp only [lodgingGe51, lodging]; split <;> (try split) <;> (try split) <;> (try split) <;> simp <;> omega

/-- Negligence and voluntary payment: "os montantes mínimos e máximos da coima são reduzidos para
metade" (204 n.ºs 2–3); late lodging report by negligence "reduzido para um quarto" (203 n.º 2).
Source: Lei 23/2007 [corpo] art. 204 n.ºs 2–3, art. 203 n.º 2 (vigor 1900-01-01). Values in units of
1/8 cent to stay exact. -/
def neglSpecialOnly (x : Nat) : Nat := 2 * x       -- x/4 in eighths
def neglCumulative (x : Nat) : Nat := x             -- x/8 in eighths
def halfEighths (x : Nat) : Nat := 4 * x            -- x/2 in eighths

/-- **Finding.** The two readings of 203 n.º 2 differ for every positive amount and both respect
RGCO 17 n.º 4 (negligence at most half). -/
theorem negl_readings (x : Nat) (h : 0 < x) : neglSpecialOnly x ≠ neglCumulative x := by
  simp [neglSpecialOnly, neglCumulative]; omega

theorem negl_rgco_ok (x : Nat) :
    neglSpecialOnly x ≤ halfEighths x ∧ neglCumulative x ≤ halfEighths x := by
  simp [neglSpecialOnly, neglCumulative, halfEighths]; omega

/-- RGCO caps. Source: DL 433/1982 [corpo] art. 17 n.ºs 1–2 (vigor 2002-01-01) "Se o contrário não
resultar de lei, o montante mínimo da coima aplicável às pessoas singulares é de (euro) 3,74 e o
máximo de (euro) 3740,98." / "… o montante máximo da coima aplicável às pessoas colectivas é de
(euro) 44891,81." Cents. -/
def rgcoIndMax : Nat := 374098
def rgcoLPMax : Nat := 4489181

/-- Maxima applicable to individuals (cents). Sources: Lei 23/2007 [corpo] arts. 192 n.º 1 d)
(vigor 2022-08-26), 193 n.º 2 (vigor 2023-10-29), 194 (vigor 1900-01-01), 195, 196 (vigor
2012-10-08), 198 n.º 1 (vigor 2012-10-08), 198-A n.º 1 d) (vigor 2023-10-29), 201, 203 n.º 1 c)
(vigor 1900-01-01), 202 n.º 3 (vigor 2012-10-08) "De (euro) 50 000 a (euro) 100 000". -/
def indMaxima : List (String × Nat) :=
  [("192.1d", eur 700), ("193.2", eur 1000), ("194", eur 5000), ("195", eur 5000), ("196", eur 5000),
   ("198.1", eur 1200), ("198-A.1d", eur 90000), ("201", eur 300), ("202.3", eur 100000),
   ("203.1c", eur 2000)]

theorem over_rgco_individual :
    (indMaxima.filter (fun p => p.2 > rgcoIndMax)).map Prod.fst =
      ["194", "195", "196", "198-A.1d", "202.3"] := by decide

/-- 208 update: amounts × (1 + p) rounded "para a unidade de euro imediatamente superior". `x` cents
(whole euros), `p` milli-percent. Source: Lei 23/2007 [corpo] art. 208 (vigor 1900-01-01). -/
def update (x p : Nat) : Nat := (x * (100000 + p) + 10000000 - 1) / 10000000 * 100

theorem update_mono (x y p q : Nat) (h1 : x ≤ y) (h2 : p ≤ q) : update x p ≤ update y q := by
  unfold update
  apply Nat.mul_le_mul_right
  apply Nat.div_le_div_right
  have : x * (100000 + p) ≤ y * (100000 + q) := Nat.mul_le_mul h1 (by omega)
  omega

theorem update_ge (x p : Nat) : x ≤ update x p := by
  unfold update
  have h1 : x * 100000 ≤ x * (100000 + p) := Nat.mul_le_mul_left x (by omega)
  have h2 := Nat.div_add_mod (x * (100000 + p) + 10000000 - 1) 10000000
  have h3 := Nat.mod_lt (x * (100000 + p) + 10000000 - 1) (show 10000000 > 0 by decide)
  omega

/-- Reading R1 of 208: the updated amount is capped at the RGCO legal-person maximum. -/
def updateCapped (x p : Nat) : Nat := min (update x p) rgcoLPMax

/-- **Finding.** Under R1 the updated maximum of 202 n.º 3 falls below its own base minimum
(50 000 €), and 198-A d)'s maximum falls below its base value, for every growth rate. -/
theorem update_capped_incoherent (p : Nat) :
    updateCapped (eur 100000) p < eur 50000 ∧ updateCapped (eur 90000) p < eur 90000 := by
  simp [updateCapped, rgcoLPMax, eur]; omega

end Law.Estrangeiros
