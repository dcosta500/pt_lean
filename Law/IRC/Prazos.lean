import Law.Common

/-!
# CIRC — declarative and payment deadlines (`Lei 2/2014 [anexo]`)

The first part of `Law.IRC.Regimes`, with the same namespace. That module imports this one.

## Formalized
* Month arithmetic for the rules "até ao último dia do k.º mês seguinte".
* Art. 104 n.º 1 a), n.º 3; art. 104-A n.º 1 a); art. 118 n.os 1, 5, 6; art. 120 n.os 1, 2, 3,
  5 b)–c), 8, 9, 11; art. 121 n.os 2–3; art. 122 n.º 2; art. 123 n.º 3; art. 69 n.º 7 a);
  art. 75 n.º 6. Each docstring gives its vigor date.

## Findings
* Listed under "Deadlines" in the header of `Law.IRC.Regimes`.

## Other properties
* `ppc_calendar`: the payment months of art. 104 n.º 1 a) are July, September and December for a
  calendar year. `lastDay_key_strict` and `lastDay_key_mono`: a later month ends later.

## Triaged out
* Listed in the header of `Law.IRC.Regimes`.
-/

namespace Law.IRC.Regimes
open Law Law.Date

/-! ## Calendar helpers (month arithmetic used by the CIRC deadlines) -/

theorem dim_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Month index `12·y + (m − 1)`. -/
def mIdx (t : Date) : Nat := 12 * t.y + (t.m - 1)

/-- "último dia do k.º mês seguinte" to the month of `t` (k = 0: last day of `t`'s month). -/
def lastDayMonthAfter (t : Date) (k : Nat) : Date :=
  let i := mIdx t + k
  ⟨i / 12, i % 12 + 1, daysInMonth (i / 12) (i % 12 + 1)⟩

/-- Day `dd` of the k-th month after the month of `t`. -/
def dayOfMonthAfter (t : Date) (k dd : Nat) : Date :=
  let i := mIdx t + k
  ⟨i / 12, i % 12 + 1, dd⟩

/-- Same day, `k` months later (unclamped: only used as a comparison threshold, where "31 Feb"
correctly sorts between 28/29 Feb and 1 Mar). -/
def shiftMonths (t : Date) (k : Nat) : Date :=
  let i := mIdx t + k
  ⟨i / 12, i % 12 + 1, t.d⟩

theorem lastDay_key_strict (t : Date) (j k : Nat) (h : j < k) :
    (lastDayMonthAfter t j).key < (lastDayMonthAfter t k).key := by
  have h1 := dim_bounds ((mIdx t + j) / 12) ((mIdx t + j) % 12 + 1)
  have h2 := dim_bounds ((mIdx t + k) / 12) ((mIdx t + k) % 12 + 1)
  simp only [lastDayMonthAfter, key]
  omega

theorem lastDay_key_mono (t : Date) (j k : Nat) (h : j ≤ k) :
    (lastDayMonthAfter t j).key ≤ (lastDayMonthAfter t k).key := by
  rcases Nat.eq_or_lt_of_le h with rfl | h
  · exact Nat.le_refl _
  · exact Nat.le_of_lt (lastDay_key_strict t j k h)

/-- For valid dates, key order implies month-index order. -/
theorem mIdx_le_of_key_le (a b : Date) (ha : 1 ≤ a.m ∧ a.m ≤ 12 ∧ a.d ≤ 31)
    (hb : 1 ≤ b.m ∧ b.m ≤ 12 ∧ b.d ≤ 31) (h : a.key ≤ b.key) : mIdx a ≤ mIdx b := by
  simp only [key] at h; simp only [mIdx]; omega

/-- For a valid date, the last day of any later month is strictly later. -/
theorem key_lt_lastDay (t : Date) (k : Nat) (ht : 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31) (hk : 1 ≤ k) :
    t.key < (lastDayMonthAfter t k).key := by
  have h1 := dim_bounds ((mIdx t + k) / 12) ((mIdx t + k) % 12 + 1)
  simp only [lastDayMonthAfter, mIdx, key]; omega

/-- The month index of `lastDayMonthAfter t k` is `mIdx t + k`. -/
theorem mIdx_lastDay (t : Date) (k : Nat) : mIdx (lastDayMonthAfter t k) = mIdx t + k := by
  simp only [lastDayMonthAfter, mIdx]; omega

/-! ## Arts. 104, 104-A, 118–123 — declarative and payment deadlines -/

/-- Modelo 22 deadline for a period ending on `periodEnd`.
Source: Lei 2/2014 [anexo] art. 120 n.º 2 (vigor 2019-01-01): "a declaração deve ser enviada até ao
último dia do 5.º mês seguinte à data do termo desse período, independentemente de esse dia ser
útil ou não útil". -/
def m22Deadline (periodEnd : Date) : Date := lastDayMonthAfter periodEnd 5

/-- Source: Lei 2/2014 [anexo] art. 120 n.º 1 (vigor 2019-01-01): "deve ser enviada, anualmente, …
até ao último dia do mês de maio" (of the year following the calendar-year period `y`). -/
def m22DeadlineCalendar (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- FINDING (consistency of n.os 1 and 2): the general "5.º mês seguinte" rule applied to a
calendar-year period gives exactly n.º 1's 31 May, for every year. -/
theorem m22_calendar_consistent (y : Nat) :
    m22Deadline ⟨y, 12, 31⟩ = m22DeadlineCalendar y := by
  have h1 : (12 * y + (12 - 1) + 5) / 12 = y + 1 := by omega
  have h2 : (12 * y + (12 - 1) + 5) % 12 + 1 = 5 := by omega
  simp only [m22Deadline, lastDayMonthAfter, mIdx, m22DeadlineCalendar, h1, h2]
  rfl

/-- Source: Lei 2/2014 [anexo] art. 121 n.º 3 (vigor 1900-01-01): IES "até ao 15.º dia do 7.º mês
posterior à data do termo desse período". -/
def iesDeadline (periodEnd : Date) : Date := dayOfMonthAfter periodEnd 7 15

/-- Source: Lei 2/2014 [anexo] art. 121 n.º 2 (vigor 1900-01-01): "até ao dia 15 de julho". -/
def iesDeadlineCalendar (y : Nat) : Date := ⟨y + 1, 7, 15⟩

/-- FINDING (consistency of art. 121 n.os 2 and 3). -/
theorem ies_calendar_consistent (y : Nat) : iesDeadline ⟨y, 12, 31⟩ = iesDeadlineCalendar y := by
  have h1 : (12 * y + (12 - 1) + 7) / 12 = y + 1 := by omega
  have h2 : (12 * y + (12 - 1) + 7) % 12 + 1 = 7 := by omega
  simp only [iesDeadline, dayOfMonthAfter, mIdx, iesDeadlineCalendar, h1, h2]

/-- FINDING (deadline chain): for every period end, the Modelo 22 (art. 120) is due strictly before
the IES (art. 121), so the IES can always reflect the filed return. -/
theorem m22_before_ies (e : Date) : (m22Deadline e).key < (iesDeadline e).key := by
  have h1 := dim_bounds ((mIdx e + 5) / 12) ((mIdx e + 5) % 12 + 1)
  simp only [m22Deadline, iesDeadline, lastDayMonthAfter, dayOfMonthAfter, key]
  omega

/-- Source: Lei 2/2014 [anexo] art. 120 n.º 3 (vigor 2019-01-01): on cessation "deve ser enviada até
ao último dia do terceiro mês seguinte ao da data da cessação". -/
def cessationDeadline (c : Date) : Date := lastDayMonthAfter c 3

/-- Deadline for the period *before* cessation. Source: Lei 2/2014 [anexo] art. 120 n.º 3 (vigor
2019-01-01): "aplicando-se igualmente este prazo ao envio da declaração relativa ao período de
tributação imediatamente anterior, quando ainda não tenham decorrido os prazos mencionados nos
n.os 1 e 2". -/
def priorPeriodDeadline (prevEnd c : Date) : Date :=
  if c.key ≤ (m22Deadline prevEnd).key then cessationDeadline c else m22Deadline prevEnd

/-- FINDING: the cessation rule can *extend* the previous period's deadline: a company whose
2025 return was due on 31 May 2026 and which ceases on 30 April 2026 has until 31 July 2026. -/
theorem cessation_extends_prior :
    priorPeriodDeadline ⟨2025, 12, 31⟩ ⟨2026, 4, 30⟩ = ⟨2026, 7, 31⟩ ∧
    m22Deadline ⟨2025, 12, 31⟩ = ⟨2026, 5, 31⟩ := by decide

/-- FINDING: … but by at most three months: the prior-period deadline under cessation is never later
than the last day of the 3rd month after the normal deadline (valid cessation dates). -/
theorem cessation_extension_bounded (prevEnd c : Date) (hc : 1 ≤ c.m ∧ c.m ≤ 12 ∧ c.d ≤ 31) :
    (priorPeriodDeadline prevEnd c).key ≤ (lastDayMonthAfter (m22Deadline prevEnd) 3).key := by
  unfold priorPeriodDeadline
  split
  · rename_i h
    have hv : 1 ≤ (m22Deadline prevEnd).m ∧ (m22Deadline prevEnd).m ≤ 12 ∧
        (m22Deadline prevEnd).d ≤ 31 := by
      have := dim_bounds ((mIdx prevEnd + 5) / 12) ((mIdx prevEnd + 5) % 12 + 1)
      simp only [m22Deadline, lastDayMonthAfter]; omega
    have hm := mIdx_le_of_key_le c _ hc hv h
    have h1 := dim_bounds ((mIdx c + 3) / 12) ((mIdx c + 3) % 12 + 1)
    have h2 := dim_bounds ((mIdx (m22Deadline prevEnd) + 3) / 12)
      ((mIdx (m22Deadline prevEnd) + 3) % 12 + 1)
    rcases Nat.eq_or_lt_of_le hm with he | hl
    · simp only [cessationDeadline, lastDayMonthAfter, he]; exact Nat.le_refl _
    · simp only [cessationDeadline, lastDayMonthAfter, key]; omega
  · have hv : 1 ≤ (m22Deadline prevEnd).m ∧ (m22Deadline prevEnd).m ≤ 12 ∧
        (m22Deadline prevEnd).d ≤ 31 := by
      have := dim_bounds ((mIdx prevEnd + 5) / 12) ((mIdx prevEnd + 5) % 12 + 1)
      simp only [m22Deadline, lastDayMonthAfter]; omega
    exact Nat.le_of_lt (key_lt_lastDay _ 3 hv (by omega))

/-- FINDING (the other direction): the same rule can also *shorten* the previous period's deadline.
A calendar-year company that ceases on 15 January 2026 must file its 2025 return by 30 April 2026,
one month before the normal 31 May 2026. -/
theorem cessation_shortens_prior :
    priorPeriodDeadline ⟨2025, 12, 31⟩ ⟨2026, 1, 15⟩ = ⟨2026, 4, 30⟩ ∧
    (priorPeriodDeadline ⟨2025, 12, 31⟩ ⟨2026, 1, 15⟩).key < (m22Deadline ⟨2025, 12, 31⟩).key := by
  decide

/-- Source: Lei 2/2014 [anexo] art. 120 n.º 11 a)–b) (vigor 2019-01-01): on dissolution, "a) Até
ao último dia do 5.º mês seguinte ao da dissolução … b) Até ao último dia do 5.º mês seguinte à data
do termo do período de tributação". -/
def dissolutionDeadlines (diss periodEnd : Date) : Date × Date :=
  (lastDayMonthAfter diss 5, lastDayMonthAfter periodEnd 5)

/-- FINDING: the two dissolution returns of n.º 11 are due in the order of the periods they cover
(the dissolution lies within the period). -/
theorem dissolution_order (diss e : Date) (hd : 1 ≤ diss.m ∧ diss.m ≤ 12 ∧ diss.d ≤ 31)
    (he : 1 ≤ e.m ∧ e.m ≤ 12 ∧ e.d ≤ 31) (h : diss.key ≤ e.key) :
    (dissolutionDeadlines diss e).1.key ≤ (dissolutionDeadlines diss e).2.key := by
  have hm := mIdx_le_of_key_le _ _ hd he h
  have h1 := dim_bounds ((mIdx diss + 5) / 12) ((mIdx diss + 5) % 12 + 1)
  have h2 := dim_bounds ((mIdx e + 5) / 12) ((mIdx e + 5) % 12 + 1)
  rcases Nat.eq_or_lt_of_le hm with hq | hl
  · simp only [dissolutionDeadlines, lastDayMonthAfter, hq]; exact Nat.le_refl _
  · simp only [dissolutionDeadlines, lastDayMonthAfter, key]; omega

/-- Refund deadline. Source: Lei 2/2014 [anexo] art. 104 n.º 3 (vigor 1900-01-01): "O reembolso é
efetuado, quando a declaração periódica de rendimentos for enviada no prazo legal …, até ao fim do
3.º mês seguinte ao do seu envio." -/
def refundDeadline (sent : Date) : Date := lastDayMonthAfter sent 3

/-- FINDING (deadline chain 120 → 104 n.º 3): a timely return is refunded at the latest by the last
day of the 8th month after the end of the period (31 August for calendar-year companies). -/
theorem refund_by_8th_month (e sent : Date) (hs : 1 ≤ sent.m ∧ sent.m ≤ 12 ∧ sent.d ≤ 31)
    (hon : sent.key ≤ (m22Deadline e).key) :
    (refundDeadline sent).key ≤ (lastDayMonthAfter e 8).key := by
  have hv : 1 ≤ (m22Deadline e).m ∧ (m22Deadline e).m ≤ 12 ∧ (m22Deadline e).d ≤ 31 := by
    have := dim_bounds ((mIdx e + 5) / 12) ((mIdx e + 5) % 12 + 1)
    simp only [m22Deadline, lastDayMonthAfter]; omega
  have hm := mIdx_le_of_key_le _ _ hs hv hon
  rw [show m22Deadline e = lastDayMonthAfter e 5 from rfl, mIdx_lastDay] at hm
  have h1 := dim_bounds ((mIdx sent + 3) / 12) ((mIdx sent + 3) % 12 + 1)
  have h2 := dim_bounds ((mIdx e + 8) / 12) ((mIdx e + 8) % 12 + 1)
  rcases Nat.eq_or_lt_of_le hm with hq | hl
  · simp only [refundDeadline, lastDayMonthAfter]
    rw [show mIdx sent + 3 = mIdx e + 8 by omega]; exact Nat.le_refl _
  · simp only [refundDeadline, lastDayMonthAfter, key]; omega

theorem refund_calendar_example : (lastDayMonthAfter ⟨2026, 12, 31⟩ 8) = ⟨2027, 8, 31⟩ := by decide

/-- Source: Lei 2/2014 [anexo] art. 122 n.º 2 (vigor 1900-01-01): a self-assessment against the
taxpayer "pode ser corrigida por meio de declaração de substituição a apresentar no prazo de um ano
a contar do termo do prazo legal". (The legal deadline is a month-end, so one year later is the
same month-end.) -/
def substitutionDeadline (periodEnd : Date) : Date := lastDayMonthAfter (m22Deadline periodEnd) 12

/-- FINDING: for calendar-year companies the art. 122 n.º 2 window closes on 31 May of the second
following year. -/
theorem substitution_calendar (y : Nat) : substitutionDeadline ⟨y, 12, 31⟩ = ⟨y + 2, 5, 31⟩ := by
  have h1 : (12 * y + (12 - 1) + 5) / 12 = y + 1 := by omega
  have h2 : (12 * y + (12 - 1) + 5) % 12 + 1 = 5 := by omega
  have h3 : (12 * (y + 1) + (5 - 1) + 12) / 12 = y + 2 := by omega
  have h4 : (12 * (y + 1) + (5 - 1) + 12) % 12 + 1 = 5 := by omega
  simp only [substitutionDeadline, m22Deadline, lastDayMonthAfter, mIdx, h1, h2]
  simp only [h3, h4]; rfl

/-- Month indices (relative to the first month of the period, 0-based) of the three payments on
account. Source: Lei 2/2014 [anexo] art. 104 n.º 1 a) (vigor 1900-01-01): "com vencimento em julho,
setembro e 15 de dezembro do próprio ano … ou, nos casos dos n.os 2 e 3 do artigo 8.º, no 7.º mês,
no 9.º mês e no dia 15 do 12.º mês do respetivo período de tributação"; the additional payments of
art. 104-A n.º 1 a) (vigor 1900-01-01) follow "as regras estabelecidas na alínea a) do n.º 1 do
artigo 104.º". -/
def ppcMonths (periodStart : Date) : List Nat :=
  [mIdx periodStart + 6, mIdx periodStart + 8, mIdx periodStart + 11]

/-- FINDING: the non-calendar rule reproduces July / September / December for calendar years. -/
theorem ppc_calendar (y : Nat) : ppcMonths ⟨y, 1, 1⟩ = [12 * y + 6, 12 * y + 8, 12 * y + 11] := by
  simp [ppcMonths, mIdx]

/-- Source: Lei 2/2014 [anexo] art. 69 n.º 7 a) (vigor 2023-01-01): RETGS option "até ao fim do 3.º
mês do período de tributação em que se pretende iniciar a aplicação" (also c) renúncia). -/
def retgsOptionDeadline (periodStart : Date) : Date := lastDayMonthAfter periodStart 2

/-- FINDING (chain 69 n.º 7 → 104 n.º 1 a) → 120): for every period, the RETGS option deadline
falls before the month of the first payment on account, every payment month lies inside the
12-month period, and the Modelo 22 of the period is due after the last payment. -/
theorem retgs_ppc_m22_chain (s : Date) :
    ∀ i ∈ ppcMonths s, mIdx (retgsOptionDeadline s) < i ∧ mIdx s ≤ i ∧ i ≤ mIdx s + 11 ∧
      i < mIdx (m22Deadline (lastDayMonthAfter s 11)) := by
  intro i hi
  simp only [ppcMonths, List.mem_cons, List.not_mem_nil, or_false] at hi
  simp only [retgsOptionDeadline, m22Deadline, mIdx_lastDay]
  omega

/-- Registration and change deadlines in days (`Nat` day numbers, i.e. `Date.toDays`).
Source: Lei 2/2014 [anexo] art. 118 n.º 1 (vigor 2015-01-05): "no prazo de 90 dias a partir da data
de inscrição no Registo Nacional de Pessoas Coletivas …, ou, caso o sujeito passivo esteja sujeito a
registo comercial, no prazo de 15 dias a partir da data de apresentação a registo"; n.º 5 a) 15 dias
(IVA activity), b) 30 dias; n.º 6 cessation "no prazo de 30 dias". -/
def inscriptionDays (commercialRegistry : Bool) : Nat := if commercialRegistry then 15 else 90
def changeDays (vatActivity : Bool) : Nat := if vatActivity then 15 else 30
def cessationDeclDays : Nat := 30

/-- Source: Lei 2/2014 [anexo] art. 123 n.º 3 (vigor 2019-02-16): "Não são permitidos atrasos na
execução da contabilidade superiores a 90 dias, contados do último dia do mês a que as operações
respeitam." Latest day (day number) on which an operation dated `t` must be booked. -/
def bookingLimit (t : Date) : Nat := (lastDayMonthAfter t 0).toDays + 90

/-- FINDING: measured from the operation date itself, the art. 123 n.º 3 tolerance is not 90 days
but between 90 and 120 days (up to 30 extra days for an operation on the 1st of a 31-day month). -/
theorem booking_delay_bounds (t : Date) (hv : 1 ≤ t.m ∧ t.m ≤ 12 ∧ 1 ≤ t.d ∧
    t.d ≤ daysInMonth t.y t.m) :
    90 ≤ bookingLimit t - t.toDays ∧ bookingLimit t - t.toDays ≤ 120 := by
  have hb := dim_bounds t.y t.m
  have hy : (12 * t.y + (t.m - 1) + 0) / 12 = t.y := by omega
  have hm : (12 * t.y + (t.m - 1) + 0) % 12 + 1 = t.m := by omega
  simp only [bookingLimit, lastDayMonthAfter, mIdx, hy, hm, toDays]
  split <;> omega

theorem booking_delay_120 : bookingLimit ⟨2026, 1, 1⟩ - (Date.toDays ⟨2026, 1, 1⟩) = 120 := by
  decide

/-- Source: Lei 2/2014 [anexo] art. 120 n.º 5 b)–c) (vigor 2019-01-01) "até ao 30.º dia posterior
à data da transmissão"; n.os 8–9 "no prazo de 60 dias a contar da data de verificação do facto";
art. 75 n.º 6 (vigor 2023-01-01) "no prazo de 90 dias após o pedido do registo da fusão". -/
def nonResidentGainDays : Nat := 30
def correctionDays : Nat := 60
def groupLossRequestDays : Nat := 90

end Law.IRC.Regimes
