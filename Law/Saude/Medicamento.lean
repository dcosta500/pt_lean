import Law.Common

/-!
# Estatuto do Medicamento (DL 176/2006) — authorisation deadlines, validity and renewal, the
# sunset clause, periodic safety reports, parallel import, other procedural chains, coimas

## What is formalized (all text read from `data/dre.sqlite3`, act `DL 176/2006`, ctx `decreto`)
The consolidated base text is used (one row per article, latest vigor); the republication annex of
`DL 20/2013` is *not* used, and the articles revoked by DL 128/2013 (32–36, 38, 39, 46, 53), by
DL 182/2009 (82) and art. 163 (DB `state = 4`) are not formalized as rules.
* **Marketing-authorisation (AIM) procedure**: art. 16 n.ºs 1, 3 (10-day check, tacit validity),
  15.º-A n.º 2 (publicity within 5 days), 23 n.ºs 1–2 (210 days, suspension), 196 n.ºs 1–2
  (consecutive days, CC art. 279, suspensions); art. 19 n.ºs 1, 3, 7 (generics: 8 / 10 / 11 years,
  +1 year non-cumulative).
* **Validity and renewal**: arts. 27 n.ºs 1–2 (5 years; indefinite after first renewal), 28 n.ºs 2, 6
  (renewal at least 9 months before expiry, lapse otherwise), 24 n.º 4 (conditional authorisation:
  annual re-assessment requested 90 days before the term), 203 n.º 5 + 205 (transitional exemption from
  the 9-month rule for authorisations expiring within 180 days of entry into force).
  Calendar arithmetic follows CC art. 279 c) (month/year periods end on the corresponding day, or the
  last day of the month if none), as art. 196 n.º 1 commands.
* **Sunset clause**: art. 77 n.ºs 4–7 (3 consecutive years of non-marketing ⇒ caducidade; 90 dias
  úteis of escoamento and 10 dias úteis to contest, both from publication; accepted allegation ⇒ no
  lapse for 3 years); art. 78 n.º 2 (2 months' notice of cessation).
* **Periodic safety reports (PSUR)**: art. 173 n.º 3 (generics, well-established use, homeopathic,
  traditional herbal: only on condition / request), 173.º-A n.ºs 1–2 (semestral until marketing;
  after marketing semestral 2 years, annual 2 years, then triennial).
* **Parallel import**: arts. 83 n.º 1 (45 days), 84 n.ºs 1, 3, 6, 7, 8, 14 (suspensions, double-fee
  refund), 88 (validity 5 years or until the reference product's renewal), 89 n.ºs 1, 2, 4 (renewal ≥ 60
  days before term; tacit renewal).
* **Other chains**: art. 57 n.º 1 / 58 n.ºs 1–2 (manufacturing authorisation 90 days; alteration 30 days
  with extension "no total" ≤ 90), arts. 96 n.º 3, 97 n.º 2, 98 n.º 1 (wholesale: 10 dias úteis, 30, 30),
  99 (start within 12 months, one extension), 100 n.º 3 (export notice 5–20 days; prohibition within
  3 dias úteis), 162 n.ºs 2–3 (free samples ≤ 4 per year, only in the 2 years after marketing),
  177 n.ºs 1–3 (inspection report 60 / 10 / 90 days).
* **Coimas and sanctions**: art. 181 n.ºs 2–4 (frames 2 000 € – min(15 % VN, 180 000 €) and
  2 000 € – min(10 % VN, 120 000 €); negligence halves), 181.º-A (accessory sanctions ≤ 2 years),
  181.º-B n.ºs 1, 4 (turnover; first exercise), 182 n.ºs 2, 4, 183 n.º 1 (subsidiary RGCO), 184
  (40 % / 60 % split). General part re-stated locally: RGCO (`DL 433/1982 [corpo]`) arts. 17 n.º 4,
  18 n.º 2, 21 n.º 2.

Units: days and months are `Nat` (day numbers as in `Law.Date.toDays`); money in cents (`Int`);
coima limits are compared in units of 10⁻⁵ cent (`Law.scaled`, 1 % = 1000).  *Dias úteis* are
modelled as Monday–Friday (weekday convention of `Law.Date.weekday`), without public holidays.

## FINDINGS
* `renewal_cutoff_eq_51_months`, `renewal_cutoff_feb29`: the art. 28 n.º 2 cutoff ("nove meses antes
  do termo" of the 5-year validity) is the day 51 months after the grant for every grant day ≤ 28, but
  not for a 29 February grant: CC 279 c) clamps the expiry to 28 Feb and counting back 9 months gives
  the 28th, one day earlier than "51 months after grant".
* `sunset_before_renewal_cutoff`: for every grant date, the art. 77 n.º 4 lapse of a never-marketed
  product (36 months) falls strictly before the art. 28 n.º 2 renewal cutoff — absent an accepted n.º 7
  allegation or an n.º 8 exception (not modelled here), the renewal rule never operates for a product
  never marketed.  (Arithmetically this is just 36 < 51 months.)
* `transitional_gap`, `transitional_gap_boundary`: art. 203 n.º 5 exempts only authorisations
  expiring ≤ 180 days after entry into force (2006-08-31, art. 205). For every valid expiry date in
  (2007-02-27, 2007-05-31) — 92 days — the 9-month cutoff of art. 28 n.º 2 lies *before* the DL entered
  into force, so compliance *under this DL* was impossible (whether a filing made earlier under the
  previous regime counts is not modelled); from 2007-05-31 on, the cutoff is ≥ the entry date.
* `conditional_art28_cutoff`: if art. 28 n.º 2 applied to the 1-year conditional authorisation of
  art. 24 n.º 4, the request would be due within 3 months of each grant (vs. 90 days before its term
  under art. 24 n.º 4): only the lex-specialis reading leaves art. 24 n.º 4's 90-day rule any role.
* `one_month_resets_sunset`, `sunset_cliff_month35`: a single month of effective marketing (no
  minimum quantity in art. 77 n.º 4) removes any lapse for the following 36 months: a product sold
  only in month 35 lapses first at month 72 instead of 36. `allegation_buys_exactly_3y`: for a product
  that remains unmarketed, an accepted art. 77 n.º 6/7 allegation postpones the lapse exactly to p + 36.
  The "exactly" is a modelling choice built into `lapsesAfter` (immediate re-lapse at p + 36 if still
  unmarketed, no fresh 3-year count); the theorem only unfolds that definition.
* `escoamento_span`, `contest_span`, `escoamento_after_contest_112`: without holidays, the 90 dias
  úteis of escoamento last 124–126 calendar days and the 10 dias úteis to contest 12–14; the escoamento
  always continues *exactly* 112 calendar days after the contest deadline.
* `export_prohibition_fits`, `export_prohibition_tight`: art. 100 n.º 3's 3 dias úteis for INFARMED to
  prohibit an export always end within the 5-day minimum notice (ignoring holidays) — with no slack
  when the notice is given on a Wednesday, Thursday or Friday.
* `wholesale_chain_bounds`: arts. 96 n.º 3 + 97 n.º 2 + 98 n.º 1 give a worst-case decision 72–74
  calendar days after filing (no correction period, no holidays).
* `psur_next_due`, `psur_gap_mono`, `psur_count_10y`: the art. 173.º-A n.º 2 b) schedule is
  well-formed (the next report is exactly `gap k` months later, nothing in between) with non-decreasing
  gaps 6 → 12 → 36 (a tripling at month 48); 8 reports in the first 10 years of marketing.
  `psur_premarket_before_lapse`: a never-marketed product files exactly 6 semestral reports up to its
  art. 77 lapse, the 6th due in the very month of lapse.
* `psur_minimum_reading_kills_173n3`, `psur_readings_differ`: reading art. 173.º-A n.º 2 as an
  unconditional minimum for products authorised only in Portugal makes art. 173 n.º 3's exemption
  inoperative for every such product; the readings differ exactly on PT-only exempt-type products with
  no condition and no request.  Both statements are immediate from the Boolean definitions of the two
  readings (they record the readings, not a non-obvious consequence).
* `pi_literal_window_zero`, `pi_literal_too_short_iff`, `pi_expiry_window`: art. 89 n.º 4 deems a
  parallel-import renewal granted if INFARMED does not decide "até ao termo do prazo previsto no n.º 2"
  — literally the filing deadline (60 days before expiry). Under that reading INFARMED's window is
  (expiry − 60) − filing: zero for a last-day filing, and shorter than the 10 + 10 days of art. 84
  n.ºs 1 and 6 iff filing is less than 80 days before expiry. Reading the term as the expiry date gives
  ≥ 60 days, more than the 45 of art. 83 n.º 1.
* `pi_refund_bound`: without an art. 84 n.º 8 request abroad, and assuming the applicant delivers the
  n.º 1 elements within the 30 days (the n.º 3 suspension lasts until actual delivery, so late delivery
  extends it), the double-fee refund of n.º 14 is triggered at the latest 45 + 30 + 10 = 85 days after
  filing.
* `alt58_total_reading_coherent`, `alt58_additional_reading_exceeds`: only the reading of art. 58
  n.º 2 where 90 days is the *total* keeps an alteration of a manufacturing authorisation within the
  90 days of art. 57 n.º 1 for the authorisation itself; reading 90 as the extension alone allows
  up to 120 days.
* `insp177_end_reading_feasible`, `insp177_start_reading_iff`: counting art. 177 n.º 3's 90 days from
  the end of the inspection, n.ºs 1–2 (60 + 10 days) always fit; counting from its start, they fit
  in the worst case iff the inspection lasted ≤ 20 days.
* `samples_anniversary_max8`, `samples_calendar_cap`: art. 162 caps free samples of a prescription
  medicine per professional at 8 if "em cada ano" means years from the start of marketing, but at 12
  if it means calendar years.  At month granularity (window = 24 whole months) the 12 case is exactly a
  start outside January; at day granularity (`samples_calendar_cap_day`, window `[D, D + 24 months)`)
  it is every start except **1 January** (a start on 15 January already touches a third year).
* `coima_n2_empty_iff`, `coima_n3_empty_iff`: the art. 181 frames are empty (minimum 2 000 € above the
  maximum) iff the turnover is below 13 333,34 € (n.º 2) / 20 000 € (n.º 3) — e.g. a technical
  director (n.º 3 a)) with no sales or services of his own. `coima_floor_reading_*`: the reading that
  floors the maximum at the minimum is always coherent (by construction) and agrees with the literal
  frame whenever that frame is non-empty.
* `coima_caps_switch_same_turnover`: both the 15 %/180 000 € and 10 %/120 000 € caps switch at the same
  turnover, 1 200 000 €. `coima_n3_two_thirds_n2`: the n.º 3 maximum is exactly 2/3 of the n.º 2
  maximum for every turnover.
* `coima_neg_matches_rgco17n4`: n.º 4's halving of the maximum coincides with the RGCO art. 17 n.º 4
  negligence maximum (half of the dolo maximum) for every turnover — an arithmetic identity (both are
  "half the maximum"), recorded as a consistency check; the two rules differ only in that n.º 4 also
  halves the minimum. `coima_neg_empty_iff_dolo_empty`: halving both limits preserves emptiness.
* `first_exercise_cliff`: under art. 181.º-B n.º 4 a first-year agent faces the flat 180 000 €
  maximum, strictly above the maximum of every agent below 1 200 000 € turnover in later years.
* `coima_rgco18_cap`: with RGCO art. 18 n.º 2 elevation the n.º 2 coima never exceeds 240 000 €.
* `accessory_all_capped_by_rgco`, `art182n4_uncapped`: every accessory sanction of 181.º-A / 182 n.º 2
  respects RGCO art. 21 n.º 2's 2 years (trivial: all are 24 months); the 182 n.º 4 interdiction has no
  own limit.  `effectiveCap` *assumes* it is capped through 183 n.º 1 + RGCO 21 n.º 2, although it is not
  literally one of RGCO 21 n.º 1 b)–g) — a modelling choice, not a proved fact.
* `split184_exact_iff`: the 40 % / 60 % split of art. 184 is exact in cents iff the coima is a multiple
  of 5 cents.
* `art181_dangling_refs`: art. 181 n.º 2 g) (as amended by Lei 51/2014, in force 2014-08-26) still
  punishes breaches of arts. 32 and 39 n.º 1, revoked by DL 128/2013 a year earlier.

## Left out
Public holidays in dias úteis (all business-day results are for Monday–Friday only; a holiday can
lengthen the spans, e.g. break `export_prohibition_fits`); the variation regime of the revoked arts.
33–36 (now EU Reg. 1234/2008); the substantive content of the dossiers (art. 15, Anexo I);
pharmacovigilance procedure steps without numeric content (174–175-H); fees (art. 193, by portaria);
art. 100's two n.º 5 (garbled duplicate; only noted).
-/

namespace Law.Saude.Medicamento

open Law

-- `escoamento_span` and `biz80_from_biz` count 90 and 80 business days with `decide`; without the
-- option: maximum recursion depth reached.
set_option maxRecDepth 8000

/-! ## Calendar helpers (CC art. 279 c), applied through art. 196 n.º 1) -/

/-- Add `k` months: CC 279 c) — the period ends on the corresponding day, or on the last day of the
month if it has no such day.
Source: DL 176/2006 [decreto] art. 196 n.º 1 (vigor 1900-01-01) "obedecendo o seu cômputo ao disposto
no artigo 279.º do Código Civil". -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, min t.d (Date.daysInMonth (i / 12) (i % 12 + 1))⟩

/-- Count `k` months backwards ("… meses antes do termo"), same clamping rule.
Source: DL 176/2006 [decreto] art. 196 n.º 1 (vigor 1900-01-01). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) - k
  ⟨i / 12, i % 12 + 1, min t.d (Date.daysInMonth (i / 12) (i % 12 + 1))⟩

theorem dim_ge28 (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem dim_le31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- For days ≤ 28 (no clamping), "b months before the end of an a-month period" is "a − b months
after the start". -/
theorem sub_add_months (g : Date) (hd : g.d ≤ 28) (a b : Nat) (hab : b ≤ a) :
    subMonths (addMonths g a) b = addMonths g (a - b) := by
  have h1 := dim_ge28 ((g.y * 12 + (g.m - 1) + a) / 12) ((g.y * 12 + (g.m - 1) + a) % 12 + 1)
  simp only [addMonths, subMonths, Nat.min_eq_left (Nat.le_trans hd h1)]
  have e : (g.y * 12 + (g.m - 1) + a) / 12 * 12 + ((g.y * 12 + (g.m - 1) + a) % 12 + 1 - 1) - b
      = g.y * 12 + (g.m - 1) + (a - b) := by omega
  rw [e]

/-! ## Validity and renewal of the AIM (arts. 27, 28, 24 n.º 4, 203 n.º 5) -/

/-- "a autorização de introdução no mercado é válida por cinco anos" (60 months).
Source: DL 176/2006 [decreto] art. 27 n.º 1 (vigor 2013-02-15). -/
def validityMonths : Nat := 60

/-- "O pedido de renovação é apresentado, pelo menos, nove meses antes do termo da validade".
Source: DL 176/2006 [decreto] art. 28 n.º 2 (vigor 2013-02-15). -/
def renewalAdvanceMonths : Nat := 9

/-- Expiry of the initial AIM granted on `g`.
Source: DL 176/2006 [decreto] art. 27 n.º 1 (vigor 2013-02-15). -/
def aimExpiry (g : Date) : Date := addMonths g validityMonths

/-- Last day to file the renewal; failing it, the AIM lapses at its term (art. 28 n.º 6).
Source: DL 176/2006 [decreto] art. 28 n.ºs 2, 6 (vigor 2013-02-15). -/
def renewalCutoff (g : Date) : Date := subMonths (aimExpiry g) renewalAdvanceMonths

/-- "Após a primeira renovação, a autorização é válida por tempo indeterminado, salvo se o INFARMED
… exigir a renovação por um período adicional de cinco anos": number of renewals needed given the
number `x` of extra 5-year periods imposed for pharmacovigilance reasons.
Source: DL 176/2006 [decreto] art. 27 n.º 2 (vigor 2013-02-15). -/
def renewalsNeeded (x : Nat) : Nat := 1 + x

theorem renewal_cutoff_eq_51_months (g : Date) (hd : g.d ≤ 28) :
    renewalCutoff g = addMonths g 51 := by
  simp only [renewalCutoff, aimExpiry, validityMonths, renewalAdvanceMonths]
  exact sub_add_months g hd 60 9 (by decide)

theorem renewal_cutoff_feb29 :
    renewalCutoff ⟨2020, 2, 29⟩ = ⟨2024, 5, 28⟩ ∧ addMonths ⟨2020, 2, 29⟩ 51 = ⟨2024, 5, 29⟩ := by
  decide

/-- "A não comercialização efetiva do medicamento durante três anos consecutivos … implica a
caducidade": 36 months.
Source: DL 176/2006 [decreto] art. 77 n.º 4 (vigor 2013-09-06). -/
def sunsetMonths : Nat := 36

/-- For *every* grant date (including 29–31), the sunset lapse of a never-marketed product
(grant + 36 months) is strictly before the renewal cutoff. -/
theorem sunset_before_renewal_cutoff (g : Date) :
    (addMonths g sunsetMonths).key < (renewalCutoff g).key := by
  simp only [renewalCutoff, aimExpiry, validityMonths, renewalAdvanceMonths, sunsetMonths,
    addMonths, subMonths, Date.key]
  have := dim_le31 ((g.y * 12 + (g.m - 1) + 36) / 12) ((g.y * 12 + (g.m - 1) + 36) % 12 + 1)
  have hmin : min g.d (Date.daysInMonth ((g.y * 12 + (g.m - 1) + 36) / 12)
      ((g.y * 12 + (g.m - 1) + 36) % 12 + 1)) ≤ 31 := Nat.le_trans (Nat.min_le_right _ _) this
  omega

/-- Conditional authorisation: "anualmente reavaliada, devendo o titular requerer a sua reavaliação …
até 90 dias antes do termo da autorização, sob pena de caducidade".
Source: DL 176/2006 [decreto] art. 24 n.º 4 (vigor 2013-02-15). -/
def conditionalAdvanceDays : Nat := 90

/-- If art. 28 n.º 2 governed the yearly term of a conditional AIM, the cutoff would be 3 months
after each (re)grant. -/
theorem conditional_art28_cutoff (g : Date) (hd : g.d ≤ 28) :
    subMonths (addMonths g 12) renewalAdvanceMonths = addMonths g 3 := by
  simpa [renewalAdvanceMonths] using sub_add_months g hd 12 9 (by decide)

example : (Date.addDays ⟨2025, 1, 15⟩ (365 - conditionalAdvanceDays)) = ⟨2025, 10, 17⟩ := by decide

/-- "O presente decreto-lei entra em vigor no dia seguinte ao da sua publicação" (published
2006-08-30).  Source: DL 176/2006 [decreto] art. 205 n.º 1 (vigor 1900-01-01). -/
def entryIntoForce : Date := ⟨2006, 8, 31⟩

/-- "A antecedência prevista no n.º 2 do artigo 28.º não é aplicável aos pedidos de renovação … cuja
validade cesse até 180 dias após a entrada em vigor".
Source: DL 176/2006 [decreto] art. 203 n.º 5 (vigor 1900-01-01). -/
def transitionalDays : Nat := 180

example : Date.addDays ⟨2006, 8, 31⟩ 180 = ⟨2007, 2, 27⟩ := by decide

/-- Every valid expiry date after the 180-day exemption and before 2007-05-31 had its art. 28 n.º 2
cutoff before the entry into force of the DL. -/
theorem transitional_gap (e : Date) (hv : e.valid = true)
    (hlo : (Date.addDays entryIntoForce transitionalDays).key < e.key) (hhi : e.key < 20070531) :
    (subMonths e renewalAdvanceMonths).key < entryIntoForce.key := by
  have hk : (Date.addDays ⟨2006, 8, 31⟩ 180).key = 20070227 := by decide
  simp only [entryIntoForce, transitionalDays] at hlo
  rw [hk] at hlo
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  have h5 := dim_le31 e.y e.m
  simp only [Date.key] at hlo hhi
  simp only [subMonths, renewalAdvanceMonths, entryIntoForce, Date.key]
  have hm : min e.d (Date.daysInMonth ((e.y * 12 + (e.m - 1) - 9) / 12)
      ((e.y * 12 + (e.m - 1) - 9) % 12 + 1)) ≤ e.d := Nat.min_le_left _ _
  omega

theorem transitional_gap_boundary :
    subMonths ⟨2007, 5, 31⟩ renewalAdvanceMonths = entryIntoForce ∧
    subMonths ⟨2007, 2, 28⟩ renewalAdvanceMonths = ⟨2006, 5, 28⟩ ∧
    Date.addDays ⟨2007, 2, 28⟩ 92 = ⟨2007, 5, 31⟩ := by decide

/-! ## AIM procedure and generics (arts. 15.º-A, 16, 19, 23, 196) -/

/-- "O INFARMED verifica, no prazo de dez dias, a regularidade da apresentação do requerimento";
n.º 3: silence ⇒ "o pedido é considerado válido".
Source: DL 176/2006 [decreto] art. 16 n.ºs 1, 3 (vigor 2013-02-15). -/
def checkDays : Nat := 10

/-- "no prazo de cinco dias após o decurso do prazo previsto no n.º 1 do artigo 16.º".
Source: DL 176/2006 [decreto] art. 15-A n.º 2 (vigor 1900-01-01). -/
def genericPublicityDays : Nat := 5

/-- "O INFARMED decide … no prazo de duzentos e dez dias, contados da data da recepção de um
requerimento válido".  Source: DL 176/2006 [decreto] art. 23 n.º 1 (vigor 1900-01-01). -/
def aimDecisionDays : Nat := 210

/-- Decision deadline (day number) for a request received on day `s`, with total suspension `susp`
(art. 23 n.º 2, art. 196 n.º 2).  Reading R: the 210 days run from receipt (the request *was* valid
when received); reading V: from the moment it is held valid (end of the 10-day check, art. 16 n.º 3).
Source: DL 176/2006 [decreto] art. 23 n.ºs 1–2 (vigor 1900-01-01); art. 196 n.º 2 (vigor 1900-01-01). -/
def aimDeadlineR (s susp : Nat) : Nat := s + aimDecisionDays + susp
/-- Source: DL 176/2006 [decreto] art. 16 n.º 3 (vigor 2013-02-15); art. 23 n.º 1 (vigor 1900-01-01). -/
def aimDeadlineV (s susp : Nat) : Nat := s + checkDays + aimDecisionDays + susp

/-- Generic publicity (15.º-A) always precedes the decision deadline under both readings, by at
least 195 days. -/
theorem generic_publicity_first (s susp : Nat) :
    s + checkDays + genericPublicityDays + 195 ≤ aimDeadlineR s susp ∧
    aimDeadlineR s susp ≤ aimDeadlineV s susp := by
  simp only [aimDeadlineR, aimDeadlineV, checkDays, genericPublicityDays, aimDecisionDays]; omega

/-- Generic market entry (years after the reference product's first authorisation): 10, or 11 if a
significant new indication was authorised "nos primeiros oito dos dez anos".
Source: DL 176/2006 [decreto] art. 19 n.º 3 a)–b) (vigor 1900-01-01). -/
def genericEntryYear (newIndicationYear : Option Nat) : Nat :=
  match newIndicationYear with
  | some y => if y < 8 then 11 else 10
  | none => 10

/-- A generic may file (dispensed from trials) from year 8.
Source: DL 176/2006 [decreto] art. 19 n.º 1 (vigor 1900-01-01). -/
def genericFilingYear : Nat := 8

/-- Market entry is always 2 or 3 years after the earliest filing; the worst-case procedure
(10-day check + 210 days + suspensions `susp`) ends no later than entry whenever `susp ≤ 510`, for any
2-year window of at least 730 days. -/
theorem generic_procedure_fits (ni : Option Nat) (W susp : Nat) (hW : 730 ≤ W) (hs : susp ≤ 510) :
    genericFilingYear + 2 ≤ genericEntryYear ni ∧ genericEntryYear ni ≤ genericFilingYear + 3 ∧
    aimDeadlineV 0 susp ≤ W := by
  refine ⟨?_, ?_, ?_⟩
  · unfold genericEntryYear genericFilingYear; split <;> (try split) <;> omega
  · unfold genericEntryYear genericFilingYear; split <;> (try split) <;> omega
  · simp only [aimDeadlineV, checkDays, aimDecisionDays]; omega

/-! ## Sunset clause (art. 77 n.ºs 4–7) -/

/-- `h i = true` iff the medicine was effectively marketed in month `i` (months from the grant).
Lapse at month `n`: the 36 preceding months were all without effective marketing.
Source: DL 176/2006 [decreto] art. 77 n.º 4 (vigor 2013-09-06). -/
def lapses (h : Nat → Bool) (n : Nat) : Prop :=
  sunsetMonths ≤ n ∧ ∀ i, n - sunsetMonths ≤ i → i < n → h i = false

/-- "Se o INFARMED, I.P., considerar procedente a alegação, a autorização, ou registo, não caduca
durante três anos": with an allegation accepted at month `p`.
Source: DL 176/2006 [decreto] art. 77 n.º 7 (vigor 2013-09-06). -/
-- Modelling choice: after the 3 protected years the product lapses at once if the 36-month
-- non-marketing condition still holds (no fresh count from `p`).
def lapsesAfter (h : Nat → Bool) (p n : Nat) : Prop :=
  lapses h n ∧ ¬ (p ≤ n ∧ n < p + sunsetMonths)

theorem one_month_resets_sunset (h : Nat → Bool) (j n : Nat) (hj : h j = true) (h1 : j < n)
    (h2 : n ≤ j + 36) : ¬ lapses h n := by
  intro ⟨_, hall⟩
  have := hall j (by simp only [sunsetMonths]; omega) h1
  simp_all

theorem never_marketed_lapse_iff (n : Nat) : lapses (fun _ => false) n ↔ 36 ≤ n := by
  simp [lapses, sunsetMonths]

theorem sunset_cliff_month35 :
    (∀ n, n < 72 → ¬ lapses (fun i => i == 35) n) ∧ lapses (fun i => i == 35) 72 := by
  constructor
  · intro n hn hl
    by_cases h : 36 ≤ n
    · exact one_month_resets_sunset _ 35 n (by decide) (by omega) (by omega) hl
    · exact h hl.1
  · refine ⟨by decide, ?_⟩
    intro i hi _
    simp only [sunsetMonths] at hi
    simp only [beq_eq_false_iff_ne, ne_eq]; omega

theorem allegation_buys_exactly_3y (p : Nat) (hp : 36 ≤ p) (n : Nat) :
    lapsesAfter (fun _ => false) p n ↔ (36 ≤ n ∧ n < p) ∨ p + 36 ≤ n := by
  simp only [lapsesAfter, never_marketed_lapse_iff, sunsetMonths]; omega

/-! ### Dias úteis (Monday–Friday, no holidays) -/

/-- Next business day after day number `n` (weekday of day `n` is `(n + 2) % 7`, 0 = Monday, as in
`Law.Date.weekday`). -/
def nextBiz (n : Nat) : Nat :=
  if (n + 3) % 7 < 5 then n + 1 else if (n + 3) % 7 = 5 then n + 3 else n + 2

/-- The `k`-th business day after day `n`. -/
def addBiz (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => nextBiz (addBiz n k)

theorem nextBiz_shift (n q : Nat) : nextBiz (n + 7 * q) = nextBiz n + 7 * q := by
  unfold nextBiz
  have : (n + 7 * q + 3) % 7 = (n + 3) % 7 := by omega
  rw [this]; split <;> (try split) <;> omega

theorem addBiz_shift (n q k : Nat) : addBiz (n + 7 * q) k = addBiz n k + 7 * q := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [addBiz, ih, nextBiz_shift]

theorem addBiz_add (n a b : Nat) : addBiz n (a + b) = addBiz (addBiz n a) b := by
  induction b with
  | zero => rfl
  | succ b ih => show nextBiz (addBiz n (a + b)) = nextBiz (addBiz (addBiz n a) b); rw [ih]

theorem nextBiz_gt (n : Nat) : n < nextBiz n := by
  unfold nextBiz; split <;> (try split) <;> omega

theorem addBiz_biz (n k : Nat) : (addBiz n (k + 1) + 2) % 7 < 5 := by
  simp only [addBiz]; unfold nextBiz; split <;> (try split) <;> omega

/-- Reduce a statement about every start day to the 7 residues. -/
theorem addBiz_residue (n k : Nat) : addBiz n k = addBiz (n % 7) k + 7 * (n / 7) := by
  conv => lhs; rw [show n = n % 7 + 7 * (n / 7) by omega]
  exact addBiz_shift _ _ _

/-- "o medicamento entra em regime de escoamento pelo prazo de 90 dias úteis".
Source: DL 176/2006 [decreto] art. 77 n.º 5 (vigor 2013-09-06). -/
def escoamentoBiz : Nat := 90
/-- "O titular … dispõe do prazo de 10 dias úteis, a contar da publicação … para alegar e provar
factos que obstem à caducidade".  Source: DL 176/2006 [decreto] art. 77 n.º 6 (vigor 2013-09-06). -/
def contestBiz : Nat := 10

theorem escoamento_span (n : Nat) :
    n + 124 ≤ addBiz n escoamentoBiz ∧ addBiz n escoamentoBiz ≤ n + 126 := by
  rw [addBiz_residue]
  have : ∀ r, r < 7 → r + 124 ≤ addBiz r 90 ∧ addBiz r 90 ≤ r + 126 := by decide
  have := this (n % 7) (Nat.mod_lt _ (by omega))
  simp only [escoamentoBiz]; omega

theorem contest_span (n : Nat) :
    n + 12 ≤ addBiz n contestBiz ∧ addBiz n contestBiz ≤ n + 14 := by
  rw [addBiz_residue]
  have : ∀ r, r < 7 → r + 12 ≤ addBiz r 10 ∧ addBiz r 10 ≤ r + 14 := by decide
  have := this (n % 7) (Nat.mod_lt _ (by omega))
  simp only [contestBiz]; omega

/-- From a business day, 80 business days are exactly 112 calendar days. -/
theorem biz80_from_biz (m : Nat) (hm : (m + 2) % 7 < 5) : addBiz m 80 = m + 112 := by
  rw [addBiz_residue]
  have : ∀ r, r < 7 → (r + 2) % 7 < 5 → addBiz r 80 = r + 112 := by decide
  have := this (m % 7) (Nat.mod_lt _ (by omega)) (by omega)
  omega

theorem escoamento_after_contest_112 (n : Nat) :
    addBiz n escoamentoBiz = addBiz n contestBiz + 112 := by
  simp only [escoamentoBiz, contestBiz]
  rw [show (90 : Nat) = 10 + 80 from rfl, addBiz_add]
  exact biz80_from_biz _ (addBiz_biz n 9)

/-- "com a antecedência mínima de dois meses … da data de suspensão ou cessação da comercialização".
Source: DL 176/2006 [decreto] art. 78 n.º 2 (vigor 2013-09-06). -/
def cessationNoticeMonths : Nat := 2

/-! ## Periodic safety reports (arts. 173, 173.º-A) -/

/-- Report due `k` months after the start of effective marketing: "semestralmente, durante os
primeiros dois anos …, anualmente nos dois anos seguintes e, decorridos estes, trienalmente".
Source: DL 176/2006 [decreto] art. 173-A n.º 2 b) (vigor 2013-02-15). -/
abbrev psurMkt (k : Nat) : Prop :=
  0 < k ∧ ((k ≤ 24 ∧ k % 6 = 0) ∨ (24 < k ∧ k ≤ 48 ∧ k % 12 = 0) ∨ (48 < k ∧ (k - 48) % 36 = 0))

/-- "Enquanto o medicamento não estiver efetivamente comercializado, semestralmente, a contar da
autorização". Source: DL 176/2006 [decreto] art. 173-A n.º 2 a) (vigor 2013-02-15). -/
abbrev psurPre (k : Nat) : Prop := 0 < k ∧ k % 6 = 0

/-- Interval to the next report. -/
def psurGap (k : Nat) : Nat := if k < 24 then 6 else if k < 48 then 12 else 36

theorem psur_next_due (k : Nat) (hk : psurMkt k ∨ k = 0) :
    psurMkt (k + psurGap k) ∧ ∀ j, k < j → j < k + psurGap k → ¬ psurMkt j := by
  refine ⟨?_, fun j h1 h2 => ?_⟩ <;> unfold psurGap at * <;> split at * <;> (try split at *) <;> omega

theorem psur_gap_mono (k k' : Nat) (h : k ≤ k') : psurGap k ≤ psurGap k' := by
  unfold psurGap; split <;> split <;> (try split) <;> (try split) <;> omega

theorem psur_count_10y :
    ((List.range 121).filter (fun k => decide (psurMkt k))) = [6, 12, 18, 24, 36, 48, 84, 120] := by
  decide

theorem psur_premarket_before_lapse :
    ((List.range (sunsetMonths + 1)).filter (fun k => decide (psurPre k))) = [6, 12, 18, 24, 30, 36] := by
  decide

/-- Product categories of art. 173 n.º 3 (generic 19 n.º 1, well-established use 20, homeopathic
137 n.º 1, traditional herbal 141 n.º 1). -/
structure Product where
  exemptType : Bool   -- one of the four categories of 173 n.º 3
  ptOnly : Bool       -- authorised only in Portugal (173-A n.º 2)
  condition : Bool    -- PSURs are a condition under art. 24 n.ºs 2 or 5 (173 n.º 3 a))
  requested : Bool    -- INFARMED requested them (173 n.º 3 b))

/-- Special reading: 173 n.º 3 limits the duty for the exempt categories.
Source: DL 176/2006 [decreto] art. 173 n.ºs 1, 3 (vigor 2013-02-15). -/
def psurDutySpecial (p : Product) : Bool := !p.exemptType || p.condition || p.requested

/-- Minimum reading: 173-A n.º 2 ("no mínimo") binds every PT-only product regardless of 173 n.º 3.
Source: DL 176/2006 [decreto] art. 173-A n.º 2 (vigor 2013-02-15). -/
def psurDutyMinimum (p : Product) : Bool := p.ptOnly || psurDutySpecial p

theorem psur_minimum_reading_kills_173n3 (p : Product) (h : p.ptOnly = true) :
    psurDutyMinimum p = psurDutyMinimum { p with exemptType := false } := by
  simp [psurDutyMinimum, h]

theorem psur_readings_differ (p : Product) :
    psurDutyMinimum p ≠ psurDutySpecial p ↔
      p.ptOnly = true ∧ p.exemptType = true ∧ p.condition = false ∧ p.requested = false := by
  cases p with
  | mk e o c r => cases e <;> cases o <;> cases c <;> cases r <;> decide

/-! ## Parallel import (arts. 83, 84, 88, 89) -/

/-- "a conceder pelo INFARMED no prazo de 45 dias, contados da apresentação de requerimento".
Source: DL 176/2006 [decreto] art. 83 n.º 1 (vigor 1900-01-01). -/
def piDecisionDays : Nat := 45
/-- n.º 1: 10 days to check; may ask for elements "no prazo de 30 dias".
Source: DL 176/2006 [decreto] art. 84 n.º 1 (vigor 1900-01-01). -/
def piCheckDays : Nat := 10
/-- Source: DL 176/2006 [decreto] art. 84 n.º 1 (vigor 1900-01-01). -/
def piElementsDays : Nat := 30
/-- "pode, no prazo de 10 dias contados da notificação, pronunciar-se".
Source: DL 176/2006 [decreto] art. 84 n.º 6 (vigor 1900-01-01). -/
def piHolderDays : Nat := 10
/-- "com a antecedência mínima de sessenta dias sobre o termo de vigência".
Source: DL 176/2006 [decreto] art. 89 n.º 2 (vigor 1900-01-01). -/
def piRenewalAdvance : Nat := 60

/-- Day on which the double-fee refund of n.º 14 is triggered: 45 days plus the suspensions of
n.º 3 (elements, `s3`), n.º 7 (holder's answer, `s7`) and n.º 8 (request abroad, `s8`).
Source: DL 176/2006 [decreto] art. 84 n.ºs 3, 7, 8, 14 (vigor 1900-01-01). -/
def piRefundDay (f s3 s7 s8 : Nat) : Nat := f + piDecisionDays + s3 + s7 + s8

/-- Assumes timely delivery of the n.º 1 elements (`s3 ≤ 30`); n.º 3 suspends until actual delivery. -/
theorem pi_refund_bound (f s3 s7 : Nat) (h3 : s3 ≤ piElementsDays) (h7 : s7 ≤ piHolderDays) :
    piRefundDay f s3 s7 0 ≤ f + 85 := by
  simp only [piRefundDay, piDecisionDays, piElementsDays, piHolderDays] at *; omega

/-- "válida durante cinco anos ou, caso o medicamento considerado deva ser objecto de renovação, até à
data da renovação deste" (months from grant; `refRenewal` = month of the reference's renewal).
Source: DL 176/2006 [decreto] art. 88 (vigor 1900-01-01). -/
def piValidityEnd (refRenewal : Option Nat) : Nat :=
  match refRenewal with
  | some r => min 60 r
  | none => 60

theorem pi_validity_le_5y (r : Option Nat) : piValidityEnd r ≤ 60 := by
  unfold piValidityEnd; split <;> omega

/-- Days INFARMED has before tacit renewal (89 n.º 4), for filing day `f` and expiry day `e`.
Literal reading L: "até ao termo do prazo previsto no n.º 2" = the filing deadline e − 60.
Reading E: the term of the authorisation, e.
Source: DL 176/2006 [decreto] art. 89 n.ºs 2, 4 (vigor 1900-01-01). -/
def piWindowL (f e : Nat) : Nat := (e - piRenewalAdvance) - f
/-- Source: DL 176/2006 [decreto] art. 89 n.º 4 (vigor 1900-01-01). -/
def piWindowE (f e : Nat) : Nat := e - f

theorem pi_literal_window_zero (e : Nat) : piWindowL (e - piRenewalAdvance) e = 0 := by
  simp [piWindowL]

theorem pi_literal_too_short_iff (f e : Nat) (hf : f + piRenewalAdvance ≤ e) :
    piWindowL f e < piCheckDays + piHolderDays ↔ e < f + 80 := by
  simp only [piWindowL, piRenewalAdvance, piCheckDays, piHolderDays] at *; omega

theorem pi_expiry_window (f e : Nat) (hf : f + piRenewalAdvance ≤ e) :
    piDecisionDays < piWindowE f e ∧ piWindowL f e + piRenewalAdvance = piWindowE f e := by
  simp only [piWindowE, piWindowL, piRenewalAdvance, piDecisionDays] at *; omega

/-! ## Manufacturing, wholesale, export, samples, inspections -/

/-- "adoptada no prazo máximo de 90 dias". Source: DL 176/2006 [decreto] art. 57 n.º 1 (vigor 2013-09-06). -/
def mfgDecisionDays : Nat := 90
/-- Source: DL 176/2006 [decreto] art. 58 n.º 1 (vigor 1900-01-01) "no prazo máximo de 30 dias". -/
def mfgAltDays : Nat := 30

/-- Maximum alteration time under the two readings of "prorrogação por um período que, no total, não
pode exceder os 90 dias": T (the whole period ≤ 90) and A (the extension ≤ 90).
Source: DL 176/2006 [decreto] art. 58 n.º 2 (vigor 1900-01-01). -/
def altMaxTotal : Nat := max mfgAltDays 90
/-- Source: DL 176/2006 [decreto] art. 58 n.º 2 (vigor 1900-01-01). -/
def altMaxAdditional : Nat := mfgAltDays + 90

theorem alt58_total_reading_coherent : ∀ ext, mfgAltDays + ext ≤ altMaxTotal → mfgAltDays + ext ≤ mfgDecisionDays := by
  intro ext h; simp only [altMaxTotal, mfgAltDays, mfgDecisionDays] at *; omega

theorem alt58_additional_reading_exceeds : ∃ ext, mfgAltDays + ext ≤ altMaxAdditional ∧ mfgDecisionDays < mfgAltDays + ext :=
  ⟨90, by decide, by decide⟩

/-- Wholesale: 10 dias úteis check (96 n.º 3), vistoria within 30 days (97 n.º 2), decision 30 days
after it (98 n.º 1) — worst-case decision day for filing day `n`.
Source: DL 176/2006 [decreto] art. 96 n.º 3, art. 97 n.º 2, art. 98 n.º 1 (vigor 2019-08-17). -/
def wholesaleDecisionDay (n : Nat) : Nat := addBiz n 10 + 30 + 30

theorem wholesale_chain_bounds (n : Nat) :
    n + 72 ≤ wholesaleDecisionDay n ∧ wholesaleDecisionDay n ≤ n + 74 := by
  have := contest_span n
  simp only [contestBiz] at this
  simp only [wholesaleDecisionDay]; omega

/-- "a atividade … caduca … O titular não inicie a actividade no prazo de doze meses"; n.º 2: "uma
única prorrogação, por igual período".
Source: DL 176/2006 [decreto] art. 99 n.ºs 1 a), 2 (vigor 1900-01-01). -/
def wholesaleStartMonths (extended : Bool) : Nat := if extended then 24 else 12

/-- Export notice "com antecedência não inferior a cinco dias nem superior a 20 dias"; INFARMED may
prohibit "no prazo de três dias úteis".
Source: DL 176/2006 [decreto] art. 100 n.º 3 (vigor 2019-08-17). -/
def exportNoticeMin : Nat := 5
/-- Source: DL 176/2006 [decreto] art. 100 n.º 3 (vigor 2019-08-17). -/
def exportProhibBiz : Nat := 3

theorem export_prohibition_fits (n : Nat) : addBiz n exportProhibBiz ≤ n + exportNoticeMin := by
  rw [addBiz_residue]
  have : ∀ r, r < 7 → addBiz r 3 ≤ r + 5 := by decide
  have := this (n % 7) (Nat.mod_lt _ (by omega))
  simp only [exportProhibBiz, exportNoticeMin]; omega

/-- Tight exactly for notices given on Wednesday, Thursday or Friday (weekday 2, 3, 4). -/
theorem export_prohibition_tight (n : Nat) :
    addBiz n exportProhibBiz = n + exportNoticeMin ↔ (n + 2) % 7 = 2 ∨ (n + 2) % 7 = 3 ∨ (n + 2) % 7 = 4 := by
  rw [addBiz_residue]
  have : ∀ r, r < 7 → (addBiz r 3 = r + 5 ↔ (r + 2) % 7 = 2 ∨ (r + 2) % 7 = 3 ∨ (r + 2) % 7 = 4) := by
    decide
  have h := this (n % 7) (Nat.mod_lt _ (by omega))
  simp only [exportProhibBiz, exportNoticeMin]
  have e : (n % 7 + 2) % 7 = (n + 2) % 7 := by omega
  rw [e] at h
  constructor
  · intro h1; exact h.1 (by omega)
  · intro h1; have := h.2 h1; omega

/-- 2026-12-09 is a Wednesday: 3 dias úteis later is Monday 2026-12-14, the 5th day. -/
example : Date.ofDays (addBiz (Date.toDays ⟨2026, 12, 9⟩) 3) = ⟨2026, 12, 14⟩ := by decide

/-- Samples per professional and year: "não pode ser, em cada ano, superior a 4 unidades".
Source: DL 176/2006 [decreto] art. 162 n.º 2 (vigor 2017-02-05). -/
def samplesPerYear : Nat := 4
/-- "só podem ser cedidas durante os dois anos subsequentes à data de início da respectiva
comercialização efectiva" (24 months).  Source: DL 176/2006 [decreto] art. 162 n.º 3 (vigor 2017-02-05). -/
def samplesWindowMonths : Nat := 24

/-- Sum of the first `N` values. -/
def sumUpTo (a : Nat → Nat) : Nat → Nat
  | 0 => 0
  | N + 1 => sumUpTo a N + a N

/-- Anniversary reading: years counted from the start of marketing; only years 0 and 1 are inside the
window. -/
theorem samples_anniversary_max8 (a : Nat → Nat) (hcap : ∀ y, a y ≤ samplesPerYear)
    (hwin : ∀ y, 2 ≤ y → a y = 0) (N : Nat) : sumUpTo a N ≤ 8 := by
  have key : ∀ N, sumUpTo a N ≤ 4 * min N 2 := by
    intro N
    induction N with
    | zero => simp [sumUpTo]
    | succ N ih =>
      simp only [sumUpTo]
      have := hcap N
      simp only [samplesPerYear] at this
      by_cases h : 2 ≤ N
      · rw [hwin N h]; omega
      · omega
  have := key N; omega

/-- Calendar reading at **month granularity**: number of calendar years touched by the window taken as
the 24 whole months starting with global month `s` (month index `y * 12 + (m - 1)`), times 4.  This
ignores the start day; see `samples_calendar_cap_day` for the day-level version. -/
def samplesCalendarCap (s : Nat) : Nat := samplesPerYear * ((s + samplesWindowMonths - 1) / 12 - s / 12 + 1)

theorem samples_calendar_cap (s : Nat) :
    (samplesCalendarCap s = 12 ↔ s % 12 ≠ 0) ∧ (samplesCalendarCap s = 8 ↔ s % 12 = 0) := by
  simp only [samplesCalendarCap, samplesPerYear, samplesWindowMonths]; omega

/-- Day-level calendar reading: the window is `[D, E)` with `E = D + 24 months` (CC 279 c)), the start
day counted.  Calendar year of the last day of the window (the day before `E`). -/
def samplesLastDayYear (D : Date) : Nat :=
  let E := addMonths D samplesWindowMonths
  if E.m = 1 ∧ E.d = 1 then E.y - 1 else E.y

/-- At day granularity the calendar reading gives 8 only for a start on **1 January**; a start on any
other day (including 2–31 January) lets the window touch a third calendar year, cap 12.  (The
month-level `samples_calendar_cap` treats the window as 24 whole months.) -/
theorem samples_calendar_cap_day (D : Date) (hv : D.valid = true) :
    samplesPerYear * (samplesLastDayYear D - D.y + 1) = (if D.m = 1 ∧ D.d = 1 then 8 else 12) := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, _⟩ := hv
  have h28 := dim_ge28 ((D.y * 12 + (D.m - 1) + 24) / 12) ((D.y * 12 + (D.m - 1) + 24) % 12 + 1)
  have e1 : (D.y * 12 + (D.m - 1) + 24) / 12 = D.y + 2 := by omega
  have e2 : (D.y * 12 + (D.m - 1) + 24) % 12 + 1 = D.m := by omega
  rw [e1, e2] at h28
  simp only [samplesLastDayYear, addMonths, samplesWindowMonths, samplesPerYear, e1, e2]
  have hM : min D.d (Date.daysInMonth (D.y + 2) D.m) = 1 ↔ D.d = 1 := by omega
  generalize min D.d (Date.daysInMonth (D.y + 2) D.m) = M at hM ⊢
  by_cases hm : D.m = 1 <;> by_cases hd : D.d = 1 <;> simp [hm, hd, hM] <;> omega

example : samplesLastDayYear ⟨2020, 1, 15⟩ = 2022 ∧ samplesLastDayYear ⟨2020, 1, 1⟩ = 2021 := by decide

/-- Inspection report: drafted "até 60 dias após o termo da inspeção" (n.º 1), 10 days for comments
(n.º 2), approval "até ao termo do prazo de 90 dias, a contar da data da realização da inspeção"
(n.º 3).  Worst-case approval need (days after inspection start) for an inspection of `L` days.
Source: DL 176/2006 [decreto] art. 177 n.ºs 1–3 (vigor 2013-09-06). -/
def inspNeed (L : Nat) : Nat := L + 60 + 10

theorem insp177_end_reading_feasible (L : Nat) : inspNeed L ≤ L + 90 := by
  simp [inspNeed]

theorem insp177_start_reading_iff (L : Nat) : inspNeed L ≤ 90 ↔ L ≤ 20 := by
  simp only [inspNeed]; omega

/-! ## Coimas (arts. 181–184) and the RGCO general part -/

/-- Minimum of both frames: "(euro) 2 000" (cents).
Source: DL 176/2006 [decreto] art. 181 n.ºs 2, 3 (vigor 2014-08-26). -/
def coimaMin : Int := 200000
/-- "15 % do volume de negócios do responsável ou (euro) 180 000, consoante o que for inferior".
Source: DL 176/2006 [decreto] art. 181 n.º 2 (vigor 2014-08-26). -/
def rateN2 : Int := 15000
/-- Source: DL 176/2006 [decreto] art. 181 n.º 2 (vigor 2014-08-26). -/
def capN2 : Int := 18000000
/-- "10 % do volume de negócios do responsável ou (euro) 120 000, consoante o que for inferior".
Source: DL 176/2006 [decreto] art. 181 n.º 3 (vigor 2014-08-26). -/
def rateN3 : Int := 10000
/-- Source: DL 176/2006 [decreto] art. 181 n.º 3 (vigor 2014-08-26). -/
def capN3 : Int := 12000000

/-- Maxima in 10⁻⁵ cent for turnover `vn` (cents, 181.º-B n.º 1).
Source: DL 176/2006 [decreto] art. 181 n.º 2 (vigor 2014-08-26). -/
def maxN2 (vn : Int) : Int := min (vn * rateN2) (capN2 * 100000)
/-- Source: DL 176/2006 [decreto] art. 181 n.º 3 (vigor 2014-08-26). -/
def maxN3 (vn : Int) : Int := min (vn * rateN3) (capN3 * 100000)
/-- Minimum in 10⁻⁵ cent. -/
def minU : Int := coimaMin * 100000

/-- "A negligência e a tentativa são puníveis, sendo os montantes mínimos e máximos da coima
reduzidos a metade" — doubled values compared with the dolo ones (exact, no rounding).
Source: DL 176/2006 [decreto] art. 181 n.º 4 (vigor 2014-08-26). -/
def negMaxN2x2 (vn : Int) : Int := min (vn * (rateN2 / 2) * 2) (capN2 / 2 * 2 * 100000)

/-- "infração … praticada no primeiro exercício de atividade, são apenas considerados os limites
máximos e mínimos da coima": flat maximum.
Source: DL 176/2006 [decreto] art. 181-B n.º 4 (vigor 2014-08-26). -/
def maxN2FirstYear : Int := capN2 * 100000

theorem coima_n2_empty_iff (vn : Int) : maxN2 vn < minU ↔ vn < 1333334 := by
  simp only [maxN2, minU, coimaMin, rateN2, capN2]; omega

theorem coima_n3_empty_iff (vn : Int) : maxN3 vn < minU ↔ vn < 2000000 := by
  simp only [maxN3, minU, coimaMin, rateN3, capN3]; omega

theorem coima_caps_switch_same_turnover (vn : Int) :
    (maxN2 vn = vn * rateN2 ↔ vn ≤ 120000000) ∧ (maxN3 vn = vn * rateN3 ↔ vn ≤ 120000000) := by
  simp only [maxN2, maxN3, rateN2, rateN3, capN2, capN3]; omega

theorem coima_n3_two_thirds_n2 (vn : Int) : 3 * maxN3 vn = 2 * maxN2 vn := by
  simp only [maxN2, maxN3, rateN2, rateN3, capN2, capN3]; omega

/-- Reading F: the maximum is floored at the minimum (the frame is never empty). -/
def maxN2Floor (vn : Int) : Int := max minU (maxN2 vn)

theorem coima_floor_reading_coherent (vn : Int) : minU ≤ maxN2Floor vn := by
  simp only [maxN2Floor]; omega

theorem coima_floor_reading_agrees (vn : Int) (h : 1333334 ≤ vn) : maxN2Floor vn = maxN2 vn := by
  have : ¬ maxN2 vn < minU := fun h' => by have := (coima_n2_empty_iff vn).1 h'; omega
  simp only [maxN2Floor]; omega

/-- RGCO art. 17 n.º 4: if the law does not distinguish dolo and negligence as to the maximum, the
negligent act "só pode ser sancionado até metade daquele montante".
Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). -/
def rgco17n4Allows (maxDolo c : Int) : Prop := 2 * c ≤ maxDolo

theorem coima_neg_matches_rgco17n4 (vn : Int) : negMaxN2x2 vn = maxN2 vn := by
  simp only [negMaxN2x2, maxN2, rateN2, capN2]; omega

theorem coima_neg_empty_iff_dolo_empty (vn : Int) :
    negMaxN2x2 vn < minU ↔ maxN2 vn < minU := by
  rw [coima_neg_matches_rgco17n4]

theorem first_exercise_cliff (vn : Int) (h : vn < 120000000) : maxN2 vn < maxN2FirstYear := by
  simp only [maxN2, maxN2FirstYear, rateN2, capN2]; omega

/-- RGCO art. 18 n.º 2: if the economic benefit `b` exceeds the maximum, the coima may rise up to `b`,
"não devendo todavia a elevação exceder um terço do limite máximo legalmente estabelecido".
Source: DL 433/1982 [corpo] art. 18 n.º 2 (vigor 1995-10-01). -/
def rgco18Max (mx b : Int) : Int := if b > mx then min b (mx + mx / 3) else mx

theorem coima_rgco18_cap (vn b : Int) (hvn : 0 ≤ vn) : rgco18Max (maxN2 vn) b ≤ 24000000 * 100000 := by
  simp only [rgco18Max, maxN2, rateN2, capN2]
  split <;> omega

/-- Accessory sanctions and their maximum duration in months (`none` = no limit stated).
Source: DL 176/2006 [decreto] art. 181-A b)–d) (vigor 2013-02-15) "até ao máximo de dois anos";
art. 182 n.º 2 (vigor 1900-01-01) "por período que não pode exceder dois anos"; art. 182 n.º 4
(vigor 1900-01-01) (no limit). -/
inductive Accessory | interdicao | concursos | suspensaoTitulos | suspensaoPublicidade | acessoSNS
  deriving DecidableEq, Repr

/-- Source: DL 176/2006 [decreto] art. 181-A (vigor 2013-02-15); art. 182 n.ºs 2, 4 (vigor 1900-01-01). -/
def accessoryCap : Accessory → Option Nat
  | .interdicao => some 24
  | .concursos => some 24
  | .suspensaoTitulos => some 24
  | .suspensaoPublicidade => some 24
  | .acessoSNS => none

/-- RGCO art. 21 n.º 2: sanctions b)–g) "têm a duração máxima de dois anos", applicable through
art. 183 n.º 1 of the DL.  Source: DL 433/1982 [corpo] art. 21 n.º 2 (vigor 1995-10-01);
DL 176/2006 [decreto] art. 183 n.º 1 (vigor 2014-08-26). -/
def rgco21Cap : Nat := 24

/-- Effective cap with subsidiary RGCO.  Modelling choice: the uncapped 182 n.º 4 interdiction is
assumed to fall under RGCO art. 21 n.º 2 via art. 183 n.º 1, although it is not literally listed in
RGCO art. 21 n.º 1 b)–g). -/
def effectiveCap (s : Accessory) : Nat :=
  match accessoryCap s with
  | some c => min c rgco21Cap
  | none => rgco21Cap

theorem accessory_all_capped_by_rgco (s : Accessory) (d : Nat) :
    (∀ c, accessoryCap s = some c → d ≤ c → d ≤ rgco21Cap) ∧ effectiveCap s = rgco21Cap := by
  cases s <;> simp [accessoryCap, effectiveCap, rgco21Cap] <;> omega

theorem art182n4_uncapped : accessoryCap .acessoSNS = none ∧
    ∀ s, s ≠ .acessoSNS → accessoryCap s = some rgco21Cap := by
  refine ⟨rfl, ?_⟩
  intro s hs; cases s <;> simp_all [accessoryCap, rgco21Cap]

/-- "constitui receita própria do INFARMED e do Estado, na proporção de 40% e 60%".
Source: DL 176/2006 [decreto] art. 184 (vigor 1900-01-01). -/
def shareInfarmed : Int := 40
/-- Source: DL 176/2006 [decreto] art. 184 (vigor 1900-01-01). -/
def shareEstado : Int := 60

theorem split184_exact_iff (x : Int) :
    (x * shareInfarmed % 100 = 0 ∧ x * shareEstado % 100 = 0) ↔ x % 5 = 0 := by
  simp only [shareInfarmed, shareEstado]; omega

/-- Articles referenced in art. 181 n.º 2 (all alíneas), and the articles revoked (DB `state = 4`,
ctx `decreto`).  Source: DL 176/2006 [decreto] art. 181 n.º 2 (vigor 2014-08-26); arts. 32, 39
"Revogado pelo Artigo 11.º do Decreto-Lei n.º 128/2013 … em vigor a partir de 2013-09-06". -/
def refs181 : List String :=
  ["6", "9", "29", "31", "32", "37", "39", "59", "60", "62", "63", "64", "65", "66", "67", "68", "69",
   "70", "71", "72", "72-A", "78", "79", "85", "93", "94", "100", "101-A", "101-B", "105-A", "106",
   "150", "152", "153", "154", "155", "156", "157", "158", "159", "160", "161", "162", "164", "169",
   "170", "170-B", "171", "172", "173", "173-A", "173-E", "175-C", "175-E", "175-F", "175-G", "175-H",
   "179"]
/-- Source: DL 176/2006 [decreto] arts. 32–36, 38, 39, 46, 53 (revoked by DL 128/2013), 82 (DL
182/2009), 163 (DB `state = 4`). -/
def revokedArts : List String := ["32", "33", "34", "35", "36", "38", "39", "46", "53", "82", "163"]

theorem art181_dangling_refs : refs181.filter (fun a => revokedArts.contains a) = ["32", "39"] := by
  decide

end Law.Saude.Medicamento
