import Law.Common

/-!
# Decreto-Lei n.º 27/2025 (carreira especial de oficial de justiça), batch 007

## Articles formalized
Art. 5 (eligibility for the comissões de serviço of COJ inspector, COJ secretário de inspeção and
formador-coordenador), art. 6 (duty to stay after hours: grounds, one-hour rule, outside-secretaria purposes,
LTFP overtime kept), art. 12 (availability supplement: who is entitled, 24 h/month and 2 h/day limits, the
excess as overtime), art. 23 (2025/2026/2027+ phasing of the supplement), art. 15 (pay of substitutes), art. 17
(repositioning in the new tables, the € 28 bump, the transitional levels 13/15, the dated moves of n.os 7-9),
art. 25-A (extraordinary transfer movement: ranking, year limits, three-year commitment, sunset of the special
ranking), art. 26 (first filling of chefia posts, automatic renewal and the 60-day opposition window, new vacancy),
art. 27 and 27-A (one-year deadlines), art. 31 (entry into force 30 days after publication).

## Outside-batch facts (all read from the DB in this session)
Art. 9 n.os 1-2 (levels 48 and 46), anexo III (escrivão levels 35..58, técnico de justiça levels 18..42), anexo IV
(transitional levels 13, 15), art. 16 (list published 2025-06-30) and art. 30 n.º 1 (transition the day after),
publication date 2025-03-20 (DB header of the act). The TRU amount of each level is a parameter `tru`.

## Modelling choices and readings
* Art. 5 n.º 3: «se integrarem a categoria de escrivão ou forem técnicos de justiça de reconhecida competência e um
  mínimo de cinco anos» is ambiguous on whether the five years bind escrivães too. `formadorEligibleWide` (only
  técnicos need five years) and `formadorEligibleNarrow` (both need them); `formador_readings_differ` gives the case.
* Art. 6 n.º 1 a): «em virtude de não ter sido possível iniciá-lo em momento anterior» is attached to the act
  expected to start soon only. Art. 6 n.º 1 b): «pelo menos uma hora antes» is `start + 60 ≤ closing` in minutes.
  The magistrate's despacho, necessity, excessiveness, strict indispensability are Bool inputs.
* Art. 12: hours are minutes. Daily excess over 120 min is overtime; within the daily cap, minutes past the monthly
  1440 are overtime (n.º 5). The supplement is a flat amount independent of the minutes actually worked (n.º 1
  «até 24 horas»). The text does not say the amount's periodicity; we only model the amount.
  Art. 12 n.º 4 («não dá direito a qualquer outra compensação para além do suplemento») is read as concerning
  entitled workers only; for the excluded secretários (n.º 2) the text is silent (they receive representation
  expenses under art. 9, and art. 30 n.º 3 treats «despesas de representação ou suplemento de disponibilidade» as
  alternatives). Note, not a finding.
* Art. 12 n.º 3 / art. 23: 2025 € 120, 2026 € 180 (whatever the 2026 reference increase), from 2027 € 180 updated each
  year by the reference increase `r y` (milli-percent), compounded; the statute does not say how to round, we
  truncate (Int division).
* Art. 15 n.º 3 / art. 17 n.º 3: «nível remuneratório imediatamente superior» (art. 15) is the first level whose TRU
  amount is strictly above the base pay; «nível remuneratório superior, mais próximo do montante» (art. 17) is read as
  the first table level whose amount is ≥ base + SRP×12/14 (compared exactly, ×14). The «acréscimo» of art. 17 n.º 4 is
  read against that same amount (base + SRP×12/14); the bump is applied once and, at the top of a table, has nowhere to
  go (the worker stays). If the amount exceeds the top of the table, the result is `none` (text silent).
* Art. 17 n.º 5 is read by prepending anexo IV's levels 13 and 15 to the técnico de justiça table of anexo III, so a
  worker whose first level ≥ the amount is 13 or 15 gets a transitional position. Its «montante referido no número
  anterior» really points to n.º 3 (n.º 4 has only the € 28 acréscimo): drafting slip, note.
* Art. 17 n.º 7: a) i) (13 → 15) and a) ii) (15 → 18) both on 2026-01-01 are read as simultaneous (`levelAt`); a
  sequential reading would carry a 13-worker straight to 18 and leave b) dead (`levelAtSequential`,
  `art17_7_readings_differ`). b)'s garbled «desde que tenham na data de conclusão com sucesso o período experimental»
  is read like a) ii) together with n.º 8 (the move happens at the later of the date and successful probation).
  Under the simultaneous reading the order of workers is preserved at every date (`art17_order_preserved`).
* Art. 26 n.º 4 «nos 60 dias anteriores à data da renovação» is read as a window [renewal − 60, renewal); an opposition
  sent earlier is ineffective (`art26_early_opposition_ineffective`). Art. 26 n.º 4 refers to «as comissões de
  serviço a que se refere o número anterior» although n.º 3 speaks of designação: harmless slip.
* Art. 27/27-A: «um ano a contar da entrada em vigor» ends on the same calendar date one year later.
* Art. 25-A n.º 3 says «Estatuto dos Funcionários da Justiça» (elsewhere «de Justiça»): slip, note.
* Several articles carry vigor 2026-09-14 or 1900-01-01 in the DB while the act is from 2025: DB artefacts.

## Findings
None.

## Left out
Art. 26 n.º 7 (authorisation by need of service: judgment), the appointing authorities (organisational parts of
art. 5 and 26 n.º 3), art. 15 n.º 1 (substitutes keep their placement until the art. 27 procedures conclude: an event, not computed).
-/

namespace Law.Acts.DL_27_2025.P007
open Law

/-! ## Outside-batch constants -/

/-- Source: DL 27/2025 [anexo3] art. Anexo III (vigor 1900-01-01). TRU levels of the escrivão positions 1.ª-10.ª. -/
def escrivaoLevels : List Nat := [35, 38, 41, 44, 47, 50, 52, 54, 56, 58]

/-- Source: DL 27/2025 [anexo3] art. Anexo III (vigor 1900-01-01). TRU levels of the técnico de justiça positions
1.ª-11.ª. -/
def tecnicoLevels : List Nat := [18, 21, 24, 27, 30, 32, 34, 36, 38, 40, 42]

/-- Source: DL 27/2025 [anexo4] art. Anexo IV (vigor 1900-01-01). Transitional técnico de justiça levels. -/
def transitionalLevels : List Nat := [13, 15]

/-- Source: DL 27/2025 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Level of the secretário de tribunal superior. -/
def levelSecretarioTS : Nat := 48

/-- Source: DL 27/2025 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Level of the secretário de justiça. -/
def levelSecretarioJ : Nat := 46

/-- Source: DL 27/2025 [decreto] art. 16 (vigor 1900-01-01). Date the transition list is published. -/
def listDate : Date := ⟨2025, 6, 30⟩

/-- Source: DL 27/2025 [decreto] art. 30 n.º 1 (vigor 2025-06-30). Transition takes effect the day after the art. 16
date. -/
def transitionDate : Date := listDate.addDays 1

theorem transitionDate_eq : transitionDate = ⟨2025, 7, 1⟩ := by decide +kernel

/-- Later of two dates. -/
def dmax (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ## Art. 5 — eligibility for comissões de serviço -/

structure Officer where
  isOficialJustica : Bool
  /-- exerce ou exerceu funções de secretário de justiça -/
  wasSecretarioJustica : Bool
  muitoBom : Bool
  /-- years of effective service in the secretarias -/
  yearsInSecretarias : Nat
  isEscrivao : Bool
  isTecnicoJustica : Bool
  recognisedCompetence : Bool

/-- Source: DL 27/2025 [decreto] art. 5 n.º 1 (vigor 1900-01-01). COJ inspector: oficial de justiça who is or was
secretário de justiça, rated Muito bom, on COJ proposal. -/
def inspectorEligible (o : Officer) (cojProposal : Bool) : Bool :=
  o.isOficialJustica && o.wasSecretarioJustica && o.muitoBom && cojProposal

/-- Source: DL 27/2025 [decreto] art. 5 n.º 2 (vigor 1900-01-01). COJ secretário de inspeção: same procedure, ≥ 5 years
of effective service in the secretarias and Muito bom. -/
def secretarioInspecaoEligible (o : Officer) (cojProposal : Bool) : Bool :=
  o.isOficialJustica && decide (5 ≤ o.yearsInSecretarias) && o.muitoBom && cojProposal

/-- Source: DL 27/2025 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Formador-coordenador, reading where only técnicos
need five years. -/
def formadorEligibleWide (o : Officer) : Bool :=
  o.isOficialJustica &&
    (o.isEscrivao || (o.isTecnicoJustica && o.recognisedCompetence && decide (5 ≤ o.yearsInSecretarias)))

/-- Source: DL 27/2025 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Formador-coordenador, reading where everyone needs
five years. -/
def formadorEligibleNarrow (o : Officer) : Bool :=
  o.isOficialJustica && (o.isEscrivao || (o.isTecnicoJustica && o.recognisedCompetence)) &&
    decide (5 ≤ o.yearsInSecretarias)

/-- The narrow reading implies the wide one; they differ exactly for an escrivão with under five years who does not
also qualify as a técnico with five years (which is impossible under fewer than five years). -/
theorem formador_readings_differ (o : Officer) :
    (formadorEligibleNarrow o = true → formadorEligibleWide o = true) ∧
    (formadorEligibleWide o ≠ formadorEligibleNarrow o ↔
      (o.isOficialJustica = true ∧ o.isEscrivao = true ∧ o.yearsInSecretarias < 5)) := by
  cases o with
  | mk a b c y e t r =>
    simp only [formadorEligibleWide, formadorEligibleNarrow]
    by_cases hy : 5 ≤ y
    · have : ¬ y < 5 := by omega
      cases a <;> cases e <;> cases t <;> cases r <;> simp [hy, this]
    · have : y < 5 := by omega
      cases a <;> cases e <;> cases t <;> cases r <;> simp [hy, this]

/-- Muito bom is necessary for both COJ posts. -/
theorem coj_requires_muitoBom (o : Officer) (p : Bool) (h : o.muitoBom = false) :
    inspectorEligible o p = false ∧ secretarioInspecaoEligible o p = false := by
  simp [inspectorEligible, secretarioInspecaoEligible, h]

/-! ## Art. 6 — dever de disponibilidade -/

/-- Source: DL 27/2025 [decreto] art. 6 n.º 1 a) (vigor 2026-09-14). Urgent act already started, or expected to start
soon because it could not be started earlier. -/
def urgentGround (urgent started imminent couldNotStartEarlier : Bool) : Bool :=
  urgent && (started || (imminent && couldNotStartEarlier))

/-- Source: DL 27/2025 [decreto] art. 6 n.º 1 b) (vigor 2026-09-14). Excessive inconvenience to participants in an act
in progress that started at least one hour (60 min) before closing; times in minutes of the day. -/
def inconvenienceGround (excessive inProgress : Bool) (startMin closingMin : Nat) : Bool :=
  excessive && inProgress && decide (startMin + 60 ≤ closingMin)

/-- Source: DL 27/2025 [decreto] art. 6 n.º 1 (vigor 2026-09-14). Officials of the secretarias must stay after hours
on a reasoned order of the magistrate when needed for ground a) or b). -/
def dutyInSecretaria (reasonedMagistrateOrder : Bool) (groundA groundB : Bool) : Bool :=
  reasonedMagistrateOrder && (groundA || groundB)

inductive OutsidePurpose
  | inspecao | formacao | apoioInvestigacao | gestaoTribunais
  deriving DecidableEq, Repr

/-- Source: DL 27/2025 [decreto] art. 6 n.º 2 (vigor 2026-09-14). Officials working outside the secretarias: reasoned
order of the hierarchical superior, strictly indispensable, for one of the four listed purposes (`none` = other). -/
def dutyOutside (reasonedSuperiorOrder strictlyIndispensable : Bool) (purpose : Option OutsidePurpose) : Bool :=
  reasonedSuperiorOrder && strictlyIndispensable && purpose.isSome

/-- One-hour cliff of art. 6 n.º 1 b): an act started 59 minutes before closing never grounds the duty under b). -/
theorem inconvenience_cliff (e p : Bool) (c : Nat) (h : 60 ≤ c) :
    inconvenienceGround e p (c - 59) c = false ∧ inconvenienceGround e p (c - 60) c = (e && p) := by
  simp only [inconvenienceGround]
  have h1 : ¬ (c - 59 + 60 ≤ c) := by omega
  have h2 : c - 60 + 60 ≤ c := by omega
  simp [h1, h2]

/-- Kinds of after-hours work. -/
inductive AfterHours
  | availability   -- art. 6 n.os 1-2
  | ltfpSupplementary
  | turno
  | eleicoes
  deriving DecidableEq, Repr

/-- Source: DL 27/2025 [decreto] art. 6 n.º 3 (vigor 2026-09-14). Supplementary work under the LTFP, shift service and
election work stay outside the availability duty and are paid under the LTFP overtime rules. -/
def paidAsLtfpOvertime : AfterHours → Bool
  | .availability => false
  | _ => true

/-! ## Art. 12 — suplemento de disponibilidade -/

inductive Post
  | secretarioTribunalSuperior | secretarioJustica | other
  deriving DecidableEq, Repr

/-- Source: DL 27/2025 [decreto] art. 12 n.os 1-2 (vigor 1900-01-01). Members of the career are entitled, except those
holding the posts of secretário de tribunal superior and secretário de justiça. -/
def supplementEntitled (inCareer : Bool) (p : Post) : Bool :=
  inCareer && (p == .other)

def dailyCapMin : Nat := 120
def monthlyCapMin : Nat := 24 * 60

/-- Source: DL 27/2025 [decreto] art. 12 n.os 1 e 4 (vigor 1900-01-01). Minutes of availability service covered by the
supplement (no other compensation): at most 2 h each day and 24 h in the month. -/
def coveredMinutes (days : List Nat) : Nat :=
  min monthlyCapMin (days.map (fun m => min m dailyCapMin)).sum

/-- Source: DL 27/2025 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Availability minutes beyond the daily or monthly
limits are supplementary work paid under the LTFP. -/
def overtimeMinutes (days : List Nat) : Nat :=
  days.sum - coveredMinutes days

/-- Source: DL 27/2025 [decreto] art. 6 n.º 3 (vigor 2026-09-14). Total LTFP-paid minutes: availability beyond the
art. 12 limits plus shift, election and other LTFP supplementary work. -/
def ltfpPaidMinutes (availabilityDays : List Nat) (otherAfterHours : Nat) : Nat :=
  overtimeMinutes availabilityDays + otherAfterHours

theorem capped_sum_le (days : List Nat) :
    (days.map (fun m => min m dailyCapMin)).sum ≤ days.sum := by
  induction days with
  | nil => simp
  | cons x xs ih => simp only [List.map_cons, List.sum_cons]; have := Nat.min_le_left x dailyCapMin; omega

/-- Covered and overtime minutes split the month's availability service exactly, and the covered part never exceeds
24 h. -/
theorem split_exact (days : List Nat) :
    coveredMinutes days ≤ monthlyCapMin ∧ coveredMinutes days + overtimeMinutes days = days.sum := by
  have h1 := capped_sum_le days
  have h2 := Nat.min_le_left monthlyCapMin (days.map (fun m => min m dailyCapMin)).sum
  have h3 := Nat.min_le_right monthlyCapMin (days.map (fun m => min m dailyCapMin)).sum
  simp only [overtimeMinutes, coveredMinutes] at *
  omega

/-- A single day over two hours always produces overtime, even in a month far below 24 h. -/
theorem day_over_two_hours_overtime (m : Nat) (h : dailyCapMin < m) : 0 < overtimeMinutes [m] := by
  simp [overtimeMinutes, coveredMinutes, dailyCapMin, monthlyCapMin] at *
  omega

/-! ## Art. 12 n.º 3 and art. 23 — amount and phasing -/

/-- Source: DL 27/2025 [decreto] art. 12 n.º 3 (vigor 1900-01-01). € 180, updated each year by the reference increase
`r y` (milli-percent); `k` counts the years after 2026 (truncating, rounding unspecified). -/
def updatedAmount (r : Nat → Rate) : Nat → Cents
  | 0 => 18000
  | k + 1 => updatedAmount r k + updatedAmount r k * r (2027 + k) / 100000

/-- Source: DL 27/2025 [decreto] art. 23 n.os 1-3 (vigor 1900-01-01). Supplement amount by year: 2025 € 120, 2026
€ 180, from 2027 the art. 12 n.º 3 amount with its updates (`none` before 2025). -/
def supplementAmount (r : Nat → Rate) (y : Nat) : Option Cents :=
  if y < 2025 then none
  else if y = 2025 then some 12000
  else some (updatedAmount r (y - 2026))

theorem step_le (a x : Int) (ha : 0 ≤ a) (hx : 0 ≤ x) : a ≤ a + a * x / 100000 := by
  have : 0 ≤ a * x / 100000 := Int.ediv_nonneg (Int.mul_nonneg ha hx) (by decide)
  omega

theorem updatedAmount_ge (r : Nat → Rate) (hr : ∀ y, 0 ≤ r y) (k : Nat) :
    18000 ≤ updatedAmount r k ∧ updatedAmount r k ≤ updatedAmount r (k + 1) := by
  have hs : ∀ j, updatedAmount r (j + 1) = updatedAmount r j + updatedAmount r j * r (2027 + j) / 100000 :=
    fun _ => rfl
  induction k with
  | zero =>
    have h0 : updatedAmount r 0 = 18000 := rfl
    refine ⟨by rw [h0]; decide, ?_⟩
    rw [hs 0]; exact step_le _ _ (by rw [h0]; decide) (hr _)
  | succ k ih =>
    have hk : (18000 : Int) ≤ updatedAmount r (k + 1) := Int.le_trans ih.1 ih.2
    refine ⟨hk, ?_⟩
    rw [hs (k + 1)]; exact step_le _ _ (Int.le_trans (by decide) hk) (hr _)

/-- With non-negative reference increases the supplement never falls from one year to the next, and 2026 (€ 180)
is fixed regardless of the 2026 reference increase. -/
theorem supplement_monotone (r : Nat → Rate) (hr : ∀ y, 0 ≤ r y) (y : Nat) (hy : 2025 ≤ y) :
    ∃ a b, supplementAmount r y = some a ∧ supplementAmount r (y + 1) = some b ∧ a ≤ b := by
  by_cases h25 : y = 2025
  · subst h25
    exact ⟨12000, 18000, by simp [supplementAmount], by simp [supplementAmount, updatedAmount], by decide⟩
  · have hy' : 2026 ≤ y := by omega
    refine ⟨updatedAmount r (y - 2026), updatedAmount r (y + 1 - 2026), ?_, ?_, ?_⟩
    · simp [supplementAmount]; omega
    · simp [supplementAmount]; omega
    · have : y + 1 - 2026 = (y - 2026) + 1 := by omega
      rw [this]; exact (updatedAmount_ge r hr _).2

theorem supplement_2026_fixed (r : Nat → Rate) : supplementAmount r 2026 = some 18000 := by
  simp [supplementAmount, updatedAmount]

/-! ## Old categories -/

inductive OldCategory
  | secretarioTribunalSuperior | secretarioJustica | escrivaoDireito | tecnicoJusticaPrincipal
  | escrivaoAdjunto | tecnicoJusticaAdjunto | escrivaoAuxiliar | tecnicoJusticaAuxiliar
  deriving DecidableEq, Repr

/-! ## Art. 15 — substitutes -/

/-- First TRU level in `[lo, hi]` whose amount is strictly above `base`. -/
def firstLevelAbove (tru : Nat → Cents) (base : Cents) (lo hi : Nat) : Option Nat :=
  ((List.range (hi + 1)).filter (fun l => lo ≤ l)).find? (fun l => decide (base < tru l))

/-- Source: DL 27/2025 [decreto] art. 15 n.os 2-3 (vigor 2025-07-01). Pay level of a worker in substitution:
secretário posts per art. 9 (48 / 46, plus representation expenses); escrivão de direito and técnico de justiça
principal: escrivão position 1 (level 35), or the level immediately above the base if the base is ≥ that amount.
`maxLevel` is the top of the TRU (parameter). -/
def substitutionLevel (tru : Nat → Cents) (maxLevel : Nat) (base : Cents) : OldCategory → Option Nat
  | .secretarioTribunalSuperior => some levelSecretarioTS
  | .secretarioJustica => some levelSecretarioJ
  | .escrivaoDireito | .tecnicoJusticaPrincipal =>
      if base < tru 35 then some 35 else firstLevelAbove tru base 35 maxLevel
  | _ => none

/-- Source: DL 27/2025 [decreto] art. 15 n.º 2 (vigor 2025-07-01). Representation expenses accrue only to substitutes
in the two secretário posts. -/
def substitutionRepresentation : OldCategory → Bool
  | .secretarioTribunalSuperior | .secretarioJustica => true
  | _ => false

/-- An escrivão-de-direito / TJP substitute is always paid strictly above his current base pay. -/
theorem substitution_above_base (tru : Nat → Cents) (mx : Nat) (base : Cents) (c : OldCategory)
    (hc : c = .escrivaoDireito ∨ c = .tecnicoJusticaPrincipal) (l : Nat)
    (h : substitutionLevel tru mx base c = some l) : base < tru l := by
  rcases hc with rfl | rfl <;>
  · simp only [substitutionLevel] at h
    split at h
    · cases h; assumption
    · simp only [firstLevelAbove] at h
      have := List.find?_some h
      simpa using this

/-! ## Art. 17 — repositioning -/

/-- Source: DL 27/2025 [decreto] art. 17 n.os 1, 2 e 5 (vigor 2026-09-14). Table in which each old category is
repositioned: escrivão table for the four higher categories, técnico de justiça table (preceded by the transitional
levels 13 and 15 of anexo IV) for the four lower ones. -/
def tableFor : OldCategory → List Nat
  | .secretarioTribunalSuperior | .secretarioJustica | .escrivaoDireito | .tecnicoJusticaPrincipal => escrivaoLevels
  | _ => transitionalLevels ++ tecnicoLevels

/-- 14 × (base + SRP × 12 : 14), kept exact. -/
def target14 (base srp : Cents) : Int := 14 * base + 12 * srp

/-- Next level after `l` in a table (`l` itself at the top). -/
def bump (levels : List Nat) (l : Nat) : Nat := (levels.find? (fun m => decide (l < m))).getD l

/-- Source: DL 27/2025 [decreto] art. 17 n.os 3-4 (vigor 2026-09-14). First level of the table whose amount is ≥ base
+ SRP×12/14; if that gives an increase below € 28, the next position. `none` if the amount is above the table. -/
def repositionLevel (tru : Nat → Cents) (levels : List Nat) (base srp : Cents) : Option Nat :=
  (levels.find? (fun l => decide (target14 base srp ≤ 14 * tru l))).map fun l =>
    if 14 * tru l - target14 base srp < 14 * 2800 then bump levels l else l

/-- Source: DL 27/2025 [decreto] art. 17 n.os 1-5 (vigor 2026-09-14). Repositioning of a worker by old category. -/
def reposition (tru : Nat → Cents) (c : OldCategory) (base srp : Cents) : Option Nat :=
  repositionLevel tru (tableFor c) base srp

/-- With TRU amounts increasing with the level, no repositioned worker ends below base + SRP×12/14. -/
theorem reposition_not_below (tru : Nat → Cents) (hmono : ∀ a b, a ≤ b → tru a ≤ tru b)
    (levels : List Nat) (base srp : Cents) (l' : Nat)
    (h : repositionLevel tru levels base srp = some l') : target14 base srp ≤ 14 * tru l' := by
  simp only [repositionLevel, Option.map_eq_some_iff] at h
  obtain ⟨l, hl, rfl⟩ := h
  have hp := List.find?_some hl
  simp only [decide_eq_true_eq] at hp
  split
  · simp only [bump]
    cases hf : levels.find? (fun m => decide (l < m)) with
    | none => simpa using hp
    | some m =>
      have hm := List.find?_some hf
      simp only [decide_eq_true_eq] at hm
      have := hmono l m (Nat.le_of_lt hm)
      simp only [Option.getD_some]
      simp only [Cents] at *
      omega
  · exact hp

/-- The tables are strictly increasing, so `bump` really is "the next position", and the transitional levels sit
below the whole técnico table. -/
theorem tables_ascending :
    (escrivaoLevels.zip escrivaoLevels.tail).all (fun p => p.1 < p.2) = true ∧
    ((transitionalLevels ++ tecnicoLevels).zip (transitionalLevels ++ tecnicoLevels).tail).all
      (fun p => p.1 < p.2) = true := by decide

/-- A worker of the lower categories whose amount fits level 15 but whose gain there is under € 28 is bumped out of
the transitional positions into técnico position 1 (level 18). -/
theorem bump_leaves_transitional : bump (transitionalLevels ++ tecnicoLevels) 15 = 18 := by decide

/-! ### Art. 17 n.os 7-9 — dated moves -/

def jan2026 : Date := ⟨2026, 1, 1⟩
def jan2027 : Date := ⟨2027, 1, 1⟩

/-- Source: DL 27/2025 [decreto] art. 17 n.os 7-9 (vigor 2026-09-14). Level at date `d` of a worker repositioned at
level `init` at transition, `pc` the date of successful conclusion of the probation period (any early date if none
is running). 13 → 15 on 2026-01-01 and → 18 at the later of 2027-01-01 and `pc`; 15 → 18 at the later of 2026-01-01
and `pc`; 18 (n.º 2) → 21 on 2027-01-01. Simultaneous reading of n.º 7 a). -/
def levelAt (init : Nat) (pc d : Date) : Nat :=
  if init = 13 then
    (if d.key < jan2026.key then 13 else if d.key < (dmax jan2027 pc).key then 15 else 18)
  else if init = 15 then
    (if d.key < (dmax jan2026 pc).key then 15 else 18)
  else if init = 18 then
    (if d.key < jan2027.key then 18 else 21)
  else init

/-- Source: DL 27/2025 [decreto] art. 17 n.º 7 (vigor 2026-09-14). Sequential reading of n.º 7 a): on 2026-01-01 a
13-worker goes to 15 by i) and then to 18 by ii). -/
def levelAtSequential (init : Nat) (pc d : Date) : Nat :=
  if init = 13 then
    (if d.key < jan2026.key then 13 else if d.key < (dmax jan2026 pc).key then 15 else 18)
  else levelAt init pc d

/-- The two readings of n.º 7 a) differ: mid-2026, a 13-worker with no probation running is at 15 or at 18. -/
theorem art17_7_readings_differ :
    levelAt 13 ⟨2025, 7, 1⟩ ⟨2026, 6, 1⟩ = 15 ∧ levelAtSequential 13 ⟨2025, 7, 1⟩ ⟨2026, 6, 1⟩ = 18 := by
  decide

/-- Under the simultaneous reading the order 13 ≤ 15 ≤ 18 at transition is preserved at every date. -/
theorem art17_order_preserved (pc d : Date) :
    levelAt 13 pc d ≤ levelAt 15 pc d ∧ levelAt 15 pc d ≤ levelAt 18 pc d := by
  have k26 : jan2026.key = 20260101 := rfl
  have k27 : jan2027.key = 20270101 := rfl
  simp only [levelAt, dmax, k26, k27]
  constructor
  · by_cases a : d.key < 20260101 <;> by_cases b : (20260101 : Nat) ≤ pc.key <;>
      by_cases c : (20270101 : Nat) ≤ pc.key <;> simp [a, b, c] <;> (try split) <;> (try split) <;> omega
  · by_cases a : d.key < 20270101 <;> by_cases b : (20260101 : Nat) ≤ pc.key <;> simp [a, b] <;>
      (try split) <;> omega

/-! ## Art. 25-A — extraordinary movement -/

structure MovementCandidate where
  /-- rank of the old (extinct-career) category; higher is superior -/
  oldRank : Nat
  lastClassification : Nat
  seniorityDays : Nat
  inProbation : Bool

/-- Source: DL 27/2025 [decreto] art. 25-A n.º 2 a) (vigor 2025-07-01). `a` is preferred to `b`: higher old category,
then last service classification, then seniority in the career. -/
def prefers (a b : MovementCandidate) : Bool :=
  a.oldRank > b.oldRank ||
  (a.oldRank == b.oldRank && (a.lastClassification > b.lastClassification ||
    (a.lastClassification == b.lastClassification && a.seniorityDays > b.seniorityDays)))

theorem prefers_asymm (a b : MovementCandidate) : ¬ (prefers a b = true ∧ prefers b a = true) := by
  simp only [prefers, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq]
  omega

/-- Source: DL 27/2025 [decreto] art. 25-A n.º 2 b) (vigor 2025-07-01). The year limits of EFJ art. 13 n.os 1 and 3
apply in the extraordinary movement only to workers in probation. -/
def yearLimitsApply (c : MovementCandidate) : Bool := c.inProbation

/-- Source: DL 27/2025 [decreto] art. 25-A n.os 3-4 (vigor 2025-07-01). Officers under an unfinished three-year
commitment (EFJ art. 40 b)) may apply; if placed, they start at the new place at the later of the placement and the
end of the commitment. -/
def startDate (placement : Date) (commitmentEnd : Option Date) : Date :=
  match commitmentEnd with
  | none => placement
  | some e => dmax placement e

theorem startDate_after_commitment (p e : Date) : e.key ≤ (startDate p (some e)).key := by
  simp only [startDate, dmax]; split <;> omega

/-- Source: DL 27/2025 [decreto] art. 25-A n.º 5 (vigor 2025-07-01). The special ranking of n.º 2 a) applies to the
n.º 1 movement and to every annual or extraordinary movement until all officers' last classification concerns an
inspection period begun after the transition date. -/
def specialRankingApplies (isN1Movement allClassificationsPostTransition : Bool) : Bool :=
  isN1Movement || !allClassificationsPostTransition

/-! ## Art. 26 — first filling of chefia posts -/

/-- Source: DL 27/2025 [decreto] art. 26 n.os 1-2 (vigor 2026-09-14). Post first filled by each old secretário. -/
def firstFilling : OldCategory → Option Post
  | .secretarioTribunalSuperior => some .secretarioTribunalSuperior
  | .secretarioJustica => some .secretarioJustica
  | _ => none

/-- Source: DL 27/2025 [decreto] art. 26 n.º 4 (vigor 2026-09-14). An opposition is effective if communicated in the 60
days preceding the renewal date. -/
def oppositionTimely (renewal opp : Date) : Bool :=
  decide (renewal.toDays ≤ opp.toDays + 60) && decide (opp.toDays < renewal.toDays)

/-- Source: DL 27/2025 [decreto] art. 26 n.º 4 (vigor 2026-09-14). The commission renews automatically for an equal
period unless an effective opposition was communicated. -/
def renews (renewal : Date) (opposition : Option Date) : Bool :=
  match opposition with
  | none => true
  | some o => !oppositionTimely renewal o

/-- Source: DL 27/2025 [decreto] art. 26 n.º 5 (vigor 2026-09-14). Old secretários de justiça in a public entity
(EFJ art. 54 n.º 1 a)) are designated when their commission ends and they start in a secretaria with a vacant post. -/
def designatedFromPublicEntity (commissionEnded startsInSecretaria vacantPost : Bool) : Bool :=
  commissionEnded && startsInSecretaria && vacantPost

/-- Source: DL 27/2025 [decreto] art. 26 n.º 6 (vigor 2026-09-14). Until the art. 27-A revision of the staff maps, a
designated worker has no escrivão vacancy while renewed; an effective opposition automatically creates a new
vacancy. -/
def newVacancyCreated (beforeMapRevision : Bool) (renewal : Date) (opposition : Option Date) : Bool :=
  beforeMapRevision && !renews renewal opposition

/-- An opposition sent more than 60 days before the renewal date does not stop the renewal. -/
theorem art26_early_opposition_ineffective (renewal o : Date) (h : o.toDays + 60 < renewal.toDays) :
    renews renewal (some o) = true := by
  simp only [renews, oppositionTimely]
  have : ¬ renewal.toDays ≤ o.toDays + 60 := by omega
  simp [this]

/-! ## Art. 27, 27-A and 31 — deadlines -/

/-- Source: DL 27/2025 [decreto] art. 31 (vigor 1900-01-01). Entry into force 30 days after publication
(DR 56/2025, 2025-03-20). -/
def entryIntoForce : Date := Date.addDays ⟨2025, 3, 20⟩ 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2025, 4, 19⟩ := by decide

/-- Same calendar date one year later. -/
def oneYearAfter (d : Date) : Date := ⟨d.y + 1, d.m, d.d⟩

/-- Source: DL 27/2025 [decreto] art. 27 (vigor 2025-06-30). Recruitment and selection procedures (escrivão,
secretário, secretário de tribunal superior) must be opened within one year of entry into force. -/
def concursosOpenedInTime (opened : Date) : Bool := decide (opened ≤ oneYearAfter entryIntoForce)

/-- Source: DL 27/2025 [decreto] art. 27-A (vigor 2025-07-01). The portaria with the new staff maps must be approved
within one year of entry into force. -/
def mapsApprovedInTime (approved : Date) : Bool := decide (approved ≤ oneYearAfter entryIntoForce)

/-- Both deadlines fall on 2026-04-19, after the 2025-07-01 transition, so the substitution regime of art. 15 n.º 1
and the art. 26 n.º 6 regime necessarily run for some time after the transition. -/
theorem deadlines_after_transition :
    oneYearAfter entryIntoForce = ⟨2026, 4, 19⟩ ∧ transitionDate < oneYearAfter entryIntoForce := by
  decide

end Law.Acts.DL_27_2025.P007
