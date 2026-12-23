import Law.Common

/-!
# DL 235/1992 (domestic service contract), arts. 5, 6, 8, 13, 14, 15, 28, 31, 32, 33, 38

## Articles formalized
* art. 5 (when a term may be attached; default duration; nullity of the term);
* art. 6 (two renewals; conversion into an open-ended contract after 15 days);
* art. 8 n.º 3 (at least 24 h to leave the lodging when the contract ends in the trial period);
* art. 13 (40-hour weekly ceiling; only effective work counts for lodged workers; averaging by agreement);
* art. 14 (daily breaks; 11 consecutive hours of night rest for lodged workers and its exceptions);
* art. 15 (weekly rest day; extra half/full day by agreement; Sunday as the default day);
* art. 28 (caducidade: compensation for n.º 1 d), 3 days to leave the lodging, notice 7/15/30 days);
* art. 31 (indemnity for a dismissal whose just cause is declared insubsistent; up to double on dolo);
* art. 32 (worker's rescission with just cause; indemnity except for a) and f));
* art. 33 (worker's rescission with notice: 2 weeks per year or fraction, max 6; indemnity for missing notice);
* art. 38 (entry into force 60 days after publication on 1992-10-24, publication date as shown by the DB header).

## Modelling choices and readings
* Seniority "por cada ano completo de serviço ou fração" is `completeYears + (1 if a fraction remains)`
  (`yearsOrFraction`). Art. 28 n.º 3 "por cada três anos de serviço" counts only completed three-year blocks.
* Money is cents; monthly pay `monthlyPay` is an input. Art. 33 n.º 2 is computed in days of notice
  with a daily pay input (the statute does not say how the daily value is derived).
* Art. 31 n.º 2 "agravado até ao dobro": the court picks a value between the base and twice the base;
  `art31_withinBounds` checks a chosen value. "Retribuições vincendas" (fixed term) is an input amount.
* Judgments ("natureza transitória", "motivos graves", "motivos sérios e não regulares", the CT limits for
  averaging and for minors) are named `Bool` inputs.
* Art. 28 n.º 5 durations are `(months, extraDays)`; "exactly six months" is `(6, 0)`.
* Art. 38: read as in force on the day that is 60 days after publication (`addDays pub 60` = 1992-12-23).
  If the 60 days must fully elapse before entry into force, the date is the following day; both are proved.

## Notes (not findings)
* Art. 6: after the second renewal, a worker who stays on for 1 to 15 days past its term is in neither
  n.º 1 (no third renewal) nor n.º 2 (conversion needs more than 15 days); `art6_gap_after_last_renewal`.
* Art. 28 n.º 3 gives compensation only in case d); case c) (employer's economic insufficiency) has none.
* Art. 28 n.º 4 (3 days to leave the lodging) only covers expiry of a fixed-term contract; art. 8 n.º 3 gives
  at least 24 h in the trial period.
* Art. 32 n.º 2 excludes a) and f) from the indemnity.

## Findings
* Art. 28 n.º 5 a) and b) (depends on the reading): «até 6 meses» and «de 6 meses a 2 anos», read to
  the letter, both cover a contract that lasted exactly six months, and only that one
  (`art28_notice_overlap_six_months`, `art28_bands_exhaustive`, `art28_overlap_only_at_six_months`).
  A notice of 7 days then meets a) and breaches b). In the other reading they are two minimum
  periods, the 15 days apply, and a notice of 15 days meets both. Art. 345 n.º 1 of the Código do
  Trabalho (Lei 7/2009) has the same overlap: «até seis meses, de seis meses a dois anos».
* Art. 5 n.º 2 and art. 6 n.º 1: an agreed fixed term is allowed only if «a sua duração, incluindo
  as renovações, não seja superior a um ano», yet art. 6 n.º 1 says that the fixed-term contract
  «pode ser objecto de duas renovações» and is renewed when the worker stays on. A 6-month contract
  renewed twice lasts 18 months, and conversion (art. 6 n.º 2) only comes 15 days after the last
  renewal (`art5_art6_automatic_renewal_breaches_cap`). This act does not write the consequence of
  a renewal above the cap (art. 5 n.º 4 voids the term only for lack of justification or of
  writing). It does not follow that there is none: art. 37-A applies the Código do Trabalho «em
  tudo o que não esteja previsto no presente regime». Its art. 149 n.º 3 subjects the renewal «à
  verificação da sua admissibilidade», and art. 147 n.º 2 converts into an open-ended contract the
  one renewed against art. 149 (a)) or «em que seja excedido o prazo de duração» (b)). The period
  that b) points to is that of art. 148, two years, so how b) applies to the one-year cap was not
  checked.

## Left out
* Art. 13 n.º 3 and art. 14 n.º 3 refer to Código do Trabalho limits (inputs only).
-/

namespace Law.Acts.DL_235_1992.P007

open Law

/-! ## Art. 5 — fixed-term contract -/

inductive TermKind | certo | incerto
  deriving DecidableEq, Repr

/-- Source: DL 235/1992 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A term (certo or incerto) is allowed when the
work is transitory/temporary (judgment input). -/
def art5_justifiedTerm (transitoryWork : Bool) : Bool := transitoryWork

/-- Source: DL 235/1992 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Agreed fixed term without justification:
only certo, total duration with renewals at most one year (12 months). -/
def art5_agreedTermAllowed (kind : TermKind) (totalMonthsWithRenewals : Nat) : Bool :=
  kind == .certo && totalMonthsWithRenewals ≤ 12

/-- Source: DL 235/1992 [corpo] art. 5 n.º 3 (vigor 1900-01-01). In the n.º 1 case without a written period,
the contract lasts while the determining reason persists (it is treated as a term incerto). -/
def art5_defaultKind (writtenPeriod : Bool) (stipulated : TermKind) : TermKind :=
  if writtenPeriod then stipulated else .incerto

/-- Source: DL 235/1992 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The term clause is valid iff either the
n.º 1 justification holds, or it is an n.º 2 agreed term (within the cap) reduced to writing. -/
def art5_termValid (transitoryWork : Bool) (kind : TermKind) (totalMonths : Nat) (written : Bool) : Bool :=
  art5_justifiedTerm transitoryWork || (art5_agreedTermAllowed kind totalMonths && written)

/-! ## Art. 6 — renewal and conversion -/

/-- Contract status after the worker stays on beyond the current term. -/
inductive Art6Status | renewed | convertedOpenEnded | unregulated
  deriving DecidableEq, Repr

/-- Source: DL 235/1992 [corpo] art. 6 n.º 1 (vigor 1900-01-01). At most two renewals; staying on past the
term renews the contract. -/
def art6_maxRenewals : Nat := 2

/-- Source: DL 235/1992 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Status of a fixed-term (certo) contract when
the worker stays `daysPast` days beyond the current term, `renewalsDone` renewals having occurred: renewed
while fewer than two renewals; after the last one, converted once more than 15 days have elapsed. -/
def art6_status (renewalsDone daysPast : Nat) : Art6Status :=
  if daysPast = 0 then .unregulated
  else if renewalsDone < art6_maxRenewals then .renewed
  else if 15 < daysPast then .convertedOpenEnded
  else .unregulated

/-- Source: DL 235/1992 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Term incerto: staying on more than 15 days
after the justifying event converts the contract into an open-ended one. -/
def art6_incertoConverts (daysAfterEvent : Nat) : Bool := 15 < daysAfterEvent

/-- Note: 1–15 days after the term of the second renewal, neither renewal nor conversion applies. -/
theorem art6_gap_after_last_renewal (d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 15) :
    art6_status 2 d = .unregulated := by
  unfold art6_status art6_maxRenewals
  have : d ≠ 0 := by omega
  have : ¬ 15 < d := by omega
  simp [*]

/-- Total duration (months) of an initial term of `m` months after `r` automatic renewals of equal length. -/
def durationAfterRenewals (m r : Nat) : Nat := m * (r + 1)

/-- **Finding.** A lawful 6-month agreed term (art. 5 n.º 2), renewed automatically twice under
art. 6 n.º 1, reaches 18 months, above the one-year cap, with no conversion yet under art. 6 n.º 2.
This act does not write the consequence. The Código do Trabalho applies through art. 37-A, but how
its art. 147 n.º 2 b) applies to the one-year cap was not checked (see the header); it is not
modelled.
-/
theorem art5_art6_automatic_renewal_breaches_cap :
    art5_agreedTermAllowed .certo 6 = true ∧
    art6_status 0 1 = .renewed ∧ art6_status 1 1 = .renewed ∧
    art5_agreedTermAllowed .certo (durationAfterRenewals 6 2) = false ∧
    art6_status 2 15 = .unregulated := by decide

/-- Any agreed term longer than 4 months breaches the cap after two automatic renewals. -/
theorem art5_art6_breach_general (m : Nat) (h : 4 < m) :
    art5_agreedTermAllowed .certo m = (m ≤ 12) ∧
    art5_agreedTermAllowed .certo (durationAfterRenewals m 2) = false := by
  unfold art5_agreedTermAllowed durationAfterRenewals
  constructor
  · simp
  · have : ¬ m * (2 + 1) ≤ 12 := by omega
    simp [this]

/-! ## Arts. 8 n.º 3 and 28 n.º 4 — leaving the lodging -/

/-- Source: DL 235/1992 [corpo] art. 8 n.º 3 (vigor 2023-05-01). Termination during the trial period:
lodged worker gets not less than 24 hours to leave the lodging. -/
def art8_lodgingPeriodOk (lodged : Bool) (hoursGranted : Nat) : Bool :=
  !lodged || 24 ≤ hoursGranted

/-- Source: DL 235/1992 [corpo] art. 28 n.º 4 (vigor 2023-05-01). Expiry of a fixed-term contract with a
lodged worker: three days (72 h) to leave the lodging. -/
def art28_lodgingHours : Nat := 3 * 24

theorem art28_lodging_triple_trial (h : Nat) (hh : art28_lodgingHours ≤ h) :
    art8_lodgingPeriodOk true h = true := by
  unfold art8_lodgingPeriodOk art28_lodgingHours at *
  simp; omega

/-! ## Art. 13 — working time -/

/-- Source: DL 235/1992 [corpo] art. 13 n.º 1 (vigor 2023-05-01). Weekly ceiling of normal working time. -/
def art13_weeklyCap : Nat := 40

/-- Source: DL 235/1992 [corpo] art. 13 n.º 2 (vigor 2023-05-01). For lodged workers only effective work
time counts towards the ceiling. -/
def art13_countedHours (lodged : Bool) (presenceHours effectiveHours : Nat) : Nat :=
  if lodged then effectiveHours else presenceHours

/-- Source: DL 235/1992 [corpo] art. 13 n.º 3 (vigor 2023-05-01). Compliance: counted hours ≤ 40 in the week,
or, with the worker's agreement to averaging, the average ≤ 40 within the CT limits (input). -/
def art13_compliant (lodged : Bool) (presence effective avgCounted : Nat)
    (averagingAgreed withinCTLimits : Bool) : Bool :=
  if averagingAgreed then avgCounted ≤ art13_weeklyCap && withinCTLimits
  else art13_countedHours lodged presence effective ≤ art13_weeklyCap

/-- A lodged worker present far more than 40 hours complies if effective work is within 40. -/
theorem art13_lodged_presence_irrelevant (p e : Nat) (h : e ≤ 40) :
    art13_compliant true p e 0 false false = true := by
  simp [art13_compliant, art13_countedHours, art13_weeklyCap]; omega

/-! ## Art. 14 — breaks and night rest -/

/-- Source: DL 235/1992 [corpo] art. 14 n.º 2 (vigor 2023-05-01). Night rest of a lodged worker: at least 11
consecutive hours, not interrupted unless for grave/unforeseen/force-majeure reasons or the worker was hired
to assist the sick or children up to three; the CT rules on minors prevail (input `minorRulesOk`). -/
def art14_nightRestOk (lodged isMinor minorRulesOk : Bool) (consecutiveHours : Nat) (interrupted graveReason
    hiredForCareOfSickOrUnder3 : Bool) : Bool :=
  if isMinor then minorRulesOk
  else !lodged || (11 ≤ consecutiveHours &&
    (!interrupted || graveReason || hiredForCareOfSickOrUnder3))

/-- Source: DL 235/1992 [corpo] art. 14 n.º 1 (vigor 2023-05-01). Daily right to meal and rest breaks
(organised by agreement or by the employer within CT limits, n.º 3). -/
def art14_dailyBreaksOk (breaksGranted organisedByAgreementOrWithinCT : Bool) : Bool :=
  breaksGranted && organisedByAgreementOrWithinCT

/-! ## Art. 15 — weekly rest -/

/-- Source: DL 235/1992 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Full-time non-lodged and lodged workers
are entitled to one paid weekly rest day. -/
def art15_entitled (lodged fullTime : Bool) : Bool := lodged || fullTime

/-- Source: DL 235/1992 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Rest days (in half-days) per week:
2 for the weekly day, plus 0, 1 or 2 by agreement. -/
def art15_restHalfDays (lodged fullTime : Bool) (agreedExtraHalfDays : Nat) : Nat :=
  if art15_entitled lodged fullTime then 2 + min agreedExtraHalfDays 2 else 0

/-- Source: DL 235/1992 [corpo] art. 15 n.º 3 (vigor 1900-01-01). The weekly rest day is Sunday (weekday 6)
unless serious, non-regular reasons of the household justify another day. -/
def art15_dayOk (weekday : Nat) (seriousNonRegularReasons : Bool) : Bool :=
  weekday == 6 || seriousNonRegularReasons

/-- A part-time non-lodged worker has no statutory weekly rest day under art. 15. -/
theorem art15_parttime_not_covered (x : Nat) : art15_restHalfDays false false x = 0 := rfl

/-! ## Art. 28 — caducidade -/

inductive Art28Ground | economicInsufficiency | familyChange
  deriving DecidableEq, Repr

/-- Source: DL 235/1992 [corpo] art. 28 n.º 3 (vigor 2023-05-01). Compensation on caducidade: under n.º 1 d)
one month's pay per completed three years of service, at most five months; nothing under c). -/
def art28_compensation (g : Art28Ground) (monthlyPay : Cents) (completeYears : Nat) : Cents :=
  match g with
  | .familyChange => monthlyPay * (min (completeYears / 3) 5 : Nat)
  | .economicInsufficiency => 0

/-- The cap of five months is reached at 15 years; beyond, seniority adds nothing. -/
theorem art28_cap_from_15_years (p : Cents) (y : Nat) (h : 15 ≤ y) :
    art28_compensation .familyChange p y = 5 * p := by
  have : min (y / 3) 5 = 5 := by omega
  simp [art28_compensation, this, Int.mul_comm]

/-- Fewer than three years of service give no compensation even under d). -/
theorem art28_nothing_under_3_years (p : Cents) (y : Nat) (h : y < 3) :
    art28_compensation .familyChange p y = 0 := by
  have : min (y / 3) 5 = 0 := by omega
  simp [art28_compensation, this]

/-- Source: DL 235/1992 [corpo] art. 28 n.º 5 a) (vigor 2023-05-01). Contract lasted up to 6 months. -/
def art28_bandA (months extraDays : Nat) : Bool := months < 6 || (months == 6 && extraDays == 0)

/-- Source: DL 235/1992 [corpo] art. 28 n.º 5 b) (vigor 2023-05-01). Contract lasted from 6 months to 2 years. -/
def art28_bandB (months extraDays : Nat) : Bool :=
  6 ≤ months && (months < 24 || (months == 24 && extraDays == 0))

/-- Source: DL 235/1992 [corpo] art. 28 n.º 5 c) (vigor 2023-05-01). Contract lasted more than 2 years. -/
def art28_bandC (months extraDays : Nat) : Bool := !(months < 24 || (months == 24 && extraDays == 0))

/-- Source: DL 235/1992 [corpo] art. 28 n.º 5 (vigor 2023-05-01). Minimum notice (days) for caducidade under
n.º 1 c)/d), reading that gives the lower band priority at exactly 6 months. -/
def art28_noticeLow (months extraDays : Nat) : Nat :=
  if art28_bandA months extraDays then 7 else if art28_bandB months extraDays then 15 else 30

/-- Source: DL 235/1992 [corpo] art. 28 n.º 5 (vigor 2023-05-01). Same, reading that gives the higher band
priority (more favourable to the worker). -/
def art28_noticeHigh (months extraDays : Nat) : Nat :=
  if art28_bandC months extraDays then 30 else if art28_bandB months extraDays then 15 else 7

/-- Every duration falls in some band. -/
theorem art28_bands_exhaustive (m d : Nat) :
    art28_bandA m d || art28_bandB m d || art28_bandC m d = true := by
  unfold art28_bandA art28_bandB art28_bandC
  by_cases h1 : m < 6 <;> by_cases h2 : m < 24 <;> by_cases h3 : m = 6 <;> by_cases h4 : m = 24 <;>
    simp_all <;> omega

/-- **Finding, depends on the reading.** Exactly six months is in both a) and b). To the letter, 7
days meet a) and breach b); read as two minimum periods, the 15 days apply and meet both. -/
theorem art28_notice_overlap_six_months :
    art28_bandA 6 0 = true ∧ art28_bandB 6 0 = true ∧
    art28_noticeLow 6 0 = 7 ∧ art28_noticeHigh 6 0 = 15 := by decide

/-- The overlap is the only one: elsewhere the two readings agree. -/
theorem art28_overlap_only_at_six_months (m d : Nat) (h : ¬ (m = 6 ∧ d = 0)) :
    art28_noticeLow m d = art28_noticeHigh m d := by
  unfold art28_noticeLow art28_noticeHigh art28_bandA art28_bandB art28_bandC
  repeat' split
  all_goals (simp_all; try omega)

/-! ## Arts. 31, 32, 33 — dismissal and rescission -/

/-- Years of service counting a started year as a whole one ("ano completo de serviço ou fração"). -/
def yearsOrFraction (completeYears : Nat) (fraction : Bool) : Nat :=
  completeYears + (if fraction then 1 else 0)

inductive ContractKind | openEnded | termoIncerto | termoCerto
  deriving DecidableEq, Repr

/-- Source: DL 235/1992 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Base indemnity when a dismissal for just
cause is declared insubsistent and there is no agreement on reinstatement: one month per year or fraction up to
the dismissal (open-ended or termo incerto), or the outstanding pay (termo certo). -/
def art31_base (k : ContractKind) (monthlyPay : Cents) (completeYears : Nat) (fraction : Bool)
    (outstandingPay : Cents) : Cents :=
  match k with
  | .termoCerto => outstandingPay
  | _ => monthlyPay * (yearsOrFraction completeYears fraction : Nat)

/-- Source: DL 235/1992 [corpo] art. 31 n.º 2 (vigor 1900-01-01). With proven dolo the award may be raised up
to double the base; without dolo it is the base. -/
def art31_withinBounds (dolo : Bool) (base award : Cents) : Bool :=
  if dolo then base ≤ award && award ≤ 2 * base else award == base

/-- Source: DL 235/1992 [corpo] art. 32 n.º 1 (vigor 2023-05-01). Grounds a)–i) for the worker's rescission
with just cause. -/
inductive Art32Ground | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DL 235/1992 [corpo] art. 32 n.º 2 (vigor 2023-05-01). Indemnity of one month per year or fraction,
for grounds b)–e) and g)–i); none for a) and f). -/
def art32_indemnity (ground : Art32Ground) (monthlyPay : Cents) (completeYears : Nat) (fraction : Bool) :
    Cents :=
  match ground with
  | .a | .f => 0
  | _ => monthlyPay * (yearsOrFraction completeYears fraction : Nat)

/-- Even a few days of service give one month under art. 31 (open-ended) and art. 32 (indemnified grounds). -/
theorem art31_32_minimum_one_month (p : Cents) :
    art31_base .openEnded p 0 true 0 = p ∧ art32_indemnity .b p 0 true = p := by
  simp [art31_base, art32_indemnity, yearsOrFraction]

/-- After 15 years, rescission with just cause (art. 32) pays at least three times the capped art. 28 n.º 3
compensation for family change. -/
theorem art32_vs_art28 (p : Cents) (hp : 0 ≤ p) (y : Nat) (h : 15 ≤ y) :
    3 * art28_compensation .familyChange p y ≤ art32_indemnity .c p y false := by
  rw [art28_cap_from_15_years p y h]
  have hy : art32_indemnity .c p y false = p * (y : Int) := by
    simp [art32_indemnity, yearsOrFraction]
  rw [hy]
  have : (15 : Int) ≤ (y : Int) := by omega
  have := Int.mul_le_mul_of_nonneg_left this hp
  unfold Cents at *
  omega

/-- Source: DL 235/1992 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Worker's notice: two weeks per year of service
or fraction, never more than six weeks are required (in days). -/
def art33_noticeDays (completeYears : Nat) (fraction : Bool) : Nat :=
  min (2 * yearsOrFraction completeYears fraction) 6 * 7

/-- Source: DL 235/1992 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Indemnity owed by the worker: pay for the
missing notice days (may be offset against pay credits, n.º 3). -/
def art33_indemnity (completeYears : Nat) (fraction : Bool) (daysGiven : Nat) (dailyPay : Cents) : Cents :=
  dailyPay * ((art33_noticeDays completeYears fraction - daysGiven : Nat) : Int)

/-- The six-week ceiling is reached from three years (or two years and a fraction). -/
theorem art33_cap (y : Nat) (f : Bool) (h : 3 ≤ yearsOrFraction y f) : art33_noticeDays y f = 42 := by
  unfold art33_noticeDays; omega

/-- Full notice means nothing is owed. -/
theorem art33_full_notice (y : Nat) (f : Bool) (p : Cents) :
    art33_indemnity y f (art33_noticeDays y f) p = 0 := by
  simp [art33_indemnity]

/-! ## Art. 38 — entry into force -/

/-- Source: DL 235/1992 [corpo] art. 38 (vigor 1900-01-01). Publication date (DR n.º 246/1992, 1992-10-24). -/
def art38_publication : Date := ⟨1992, 10, 24⟩

/-- Source: DL 235/1992 [corpo] art. 38 (vigor 1900-01-01). The act enters into force 60 days after publication. -/
def art38_entryIntoForce : Date := art38_publication.addDays 60

theorem art38_date : art38_entryIntoForce = ⟨1992, 12, 23⟩ := by decide +kernel

/-- Under the stricter reading (60 full days elapsed), the act applies from the next day. -/
theorem art38_date_strict : art38_publication.addDays 61 = ⟨1992, 12, 24⟩ := by decide +kernel

end Law.Acts.DL_235_1992.P007
