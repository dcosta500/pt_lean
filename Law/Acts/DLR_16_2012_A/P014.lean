import Law.Common
import Law.Prazos.Counting

/-!
# DLR 16/2012/A — Azores social-support regime, batch 014

## Articles formalized
* [anexo] art. 109 (transitional deadline for registration in the SIADS): entities already constituted or already
  operating in the social-support sector have 120 days, counted from the date the SIADS starts operating, to
  register in it.

## Modelling choices and readings
* The start date of the SIADS is not fixed by the article; it is an input (`siadsStart`).
* Counting: the article says only «120 dias […] contados a partir da data de início de
  funcionamento» and the act has no general rule on periods (art. 78 sends only the declarations of
  consent it governs to the «prazos previstos no Código do Procedimento Administrativo»). The rule
  is therefore an argument (`Contagem`), with two readings:
  - `civil`: Código Civil art. 296 applies art. 279 to the periods set by law «na falta de
    disposição especial em contrário». The days are continuous and an end on a Sunday or holiday
    passes to the first working day (`ccEnd`);
  - `administrativa`: the registration is an act before the regional administration, so the CPA
    applies (art. 72 of the Code of 1991, now art. 87 of that of 2015). The period «suspende-se nos
    sábados, domingos e feriados» and an end on a day when the service is closed passes to the next
    working day (`cpaEnd`).
  In both, the start day is not counted. `C : Cal` is any calendar of holidays and closed days.
* Scope: "já constituídas ou que já operem" is read as a disjunction, judged at the SIADS start date; both facts
  are `Bool` inputs. Entities that are neither fall outside this transitional rule (the general registration
  rules elsewhere in the act apply; not modelled here).
* Compliance is decided on day numbers (`Law.Date.toDays`) so that it is exact and monotone.

## Findings
None. Note: `dia_166_em_tempo_na_administrativa` and `dia_121_fora_na_civil` show that the two
readings end at least 46 days apart when day 120 is neither a Sunday nor a holiday.

## Left out
Consequences of missing the deadline (not stated in this article).
-/

namespace Law.Acts.DLR_16_2012_A.P014

open Law
open Law.Prazos (Cal ccEnd cpaEnd ccOpen ccEnd_ge cpa_ge_cont cpa_weekend_floor roll_self)

/-- The rule for counting the 120 days, on which the act is silent. -/
inductive Contagem
  /-- continuous days, Código Civil art. 279 -/
  | civil
  /-- working days, CPA art. 87 (art. 72 of the Code of 1991) -/
  | administrativa
  deriving DecidableEq, Repr

/-- Last day (day number) of a period of `n` days counted from day `s`. -/
def fimPrazo (C : Cal) : Contagem → Nat → Nat → Nat
  | .civil, s, n => ccEnd C s n
  | .administrativa, s, n => cpaEnd C false s n

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Length of the transitional registration period, in days. -/
def registrationPeriodDays : Nat := 120

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Entities covered: already constituted or already
operating in the social-support sector (at the SIADS start). -/
def covered (alreadyConstituted alreadyOperating : Bool) : Bool :=
  alreadyConstituted || alreadyOperating

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01), with DL 47344/1966 [anexo] arts. 279
and 296 (`civil`) or DL 4/2015 [anexo] art. 87 (`administrativa`). Last day (day number) of the
120-day registration period, counted from the SIADS start date (start day excluded). -/
def deadline (C : Cal) (regra : Contagem) (siadsStart : Date) : Nat :=
  fimPrazo C regra siadsStart.toDays registrationPeriodDays

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01), with DL 47344/1966 [anexo] arts. 279
and 296 (`civil`) or DL 4/2015 [anexo] art. 87 (`administrativa`). Whether a covered entity's
registration on `registeredOn` is within the transitional period; `none` for the other entities.

Registration before the SIADS operates is impossible, so it must fall on or after the start date and
no later than the end of the period. -/
def registeredInTime (C : Cal) (regra : Contagem) (alreadyConstituted alreadyOperating : Bool)
    (siadsStart registeredOn : Date) : Option Bool :=
  if covered alreadyConstituted alreadyOperating then
    some (decide (siadsStart.toDays ≤ registeredOn.toDays ∧
      registeredOn.toDays ≤ deadline C regra siadsStart))
  else none

/-- The rule does not apply to an entity that is neither constituted nor operating. -/
theorem not_covered_none (C : Cal) (regra : Contagem) (s r : Date) :
    registeredInTime C regra false false s r = none := rfl

/-- Under either rule the period lasts at least 120 days. -/
theorem deadline_ge (C : Cal) (regra : Contagem) (s : Date) :
    s.toDays + 120 ≤ deadline C regra s := by
  cases regra
  · exact ccEnd_ge C s.toDays 120
  · exact cpa_ge_cont C s.toDays 120

/-- Up to day 120 after the start a covered entity is in time under either rule. -/
theorem ate_dia_120_em_tempo (C : Cal) (regra : Contagem) (c o : Bool) (h : covered c o = true)
    (s r : Date) (h1 : s.toDays ≤ r.toDays) (h2 : r.toDays ≤ s.toDays + 120) :
    registeredInTime C regra c o s r = some true := by
  have := deadline_ge C regra s
  simp only [registeredInTime, h, if_true, Option.some.injEq, decide_eq_true_eq]
  omega

/-- Registering on the day the SIADS opens is always in time for a covered entity. -/
theorem start_day_ok (C : Cal) (regra : Contagem) (c o : Bool) (h : covered c o = true) (s : Date) :
    registeredInTime C regra c o s s = some true :=
  ate_dia_120_em_tempo C regra c o h s s (by omega) (by omega)

/-- Compliance is monotone: a covered entity that registered in time would also have been in time registering
earlier (but not before the start). -/
theorem earlier_still_ok (C : Cal) (regra : Contagem) (c o : Bool) (s r r' : Date)
    (h : registeredInTime C regra c o s r = some true)
    (h1 : s.toDays ≤ r'.toDays) (h2 : r'.toDays ≤ r.toDays) :
    registeredInTime C regra c o s r' = some true := by
  unfold registeredInTime at *
  split at h <;> simp_all
  omega

/-- Under the civil rule day 121 after the start is late, if day 120 is not a Sunday or holiday. -/
theorem dia_121_fora_na_civil (C : Cal) (c o : Bool) (h : covered c o = true) (s r : Date)
    (haberto : ccOpen C (s.toDays + 120) = true) (hr : r.toDays = s.toDays + 121) :
    registeredInTime C .civil c o s r = some false := by
  have hfim : deadline C .civil s = s.toDays + 120 := roll_self _ _ haberto
  simp only [registeredInTime, h, if_true, Option.some.injEq, decide_eq_false_iff_not]
  omega

/-- Under the administrative rule day 166 is still in time, whatever the holidays: 120 working days
cross at least 23 weekends. -/
theorem dia_166_em_tempo_na_administrativa (C : Cal) (c o : Bool) (h : covered c o = true)
    (s r : Date) (hr : r.toDays = s.toDays + 166) :
    registeredInTime C .administrativa c o s r = some true := by
  have hfim : s.toDays + 120 + 2 * ((120 - 1) / 5) ≤ deadline C .administrativa s :=
    cpa_weekend_floor C s.toDays 120 (by decide)
  simp only [registeredInTime, h, if_true, Option.some.injEq, decide_eq_true_eq]
  omega

end Law.Acts.DLR_16_2012_A.P014
