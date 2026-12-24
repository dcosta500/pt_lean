import Law.Common

/-!
# Administrative procedure deadlines: CPA (DL 4/2015) and CPTA (Lei 15/2002)

## 1. What is formalized (all text from `data/dre.sqlite3`)
* Business-day arithmetic on `Date.toDays` day numbers (`addUtil`, `nextUtil`, `rollUtil`) with
  a closed form and strict monotonicity — the counting rules of CPA art. 87 b), c), f).
* CPA (DL 4/2015 [anexo]): 29 (quórum), 86 (10-day default), 87 (counting, incl. d) "mais de seis
  meses" as a reading parameter and e) hours), 88 (dilação, two readings of n.º 4), 90 c)–d)
  (provisional measures), 92 n.º 3 (pareceres), 100 n.º 5 vs 121 n.º 5 (audiência suspends / does
  not suspend), 113 n.º 1 and 6 (deemed notification, two readings), 117 n.º 4, 122 n.º 1
  (audiência ≥ 10 days), 128 n.º 1, 3 (60 days; two readings of the 90-day extension cap), 130
  n.º 2 (tacit approval), 168 n.º 1, 2, 4 (annulment windows, two readings), 190 n.º 1–3, 191 n.º 3,
  192 n.º 2, 193 n.º 2, 195 n.º 1–2, 198 n.º 1–2 (reclamação / recurso hierárquico).
* CPTA (Lei 15/2002 [anexo]): 58 n.º 1–3 (3 months / 1 year / none for null acts; transfer out of
  férias judiciais; 58 n.º 3 c) excusable delay), 59 n.º 2, 4, 6 (dies a quo; resumption of the
  suspended deadline).
* CC (DL 47344/1966 [anexo]) art. 279 c) months (`addMonths`) with day-count bounds; Lei 62/2013
  [decreto] art. 28 (férias judiciais).

## 2. FINDINGS
* `cliff_87d`, `cpa180_outlasts`: whatever number of days "seis meses" means, CPA 87 c)/d) make the
  end date non-monotone in the legal length: `thr + 1` days end before `thr` days; a 180-day period
  (90 d)) outlasts every 181…247-day period counted as "more than six months".
  `cpa_day_deadlines_util`: no CPA day-deadline (all "N dias" of the CPA, enumerated from the DB)
  exceeds 180, so none falls in the ambiguous 181–184 band and the cliff is latent in the CPA itself.
* `notifRegU_eq`: under the literal reading of 113 n.º 1 ("terceiro dia útil") the clause "ou no
  primeiro dia útil seguinte a esse, quando esse dia não seja útil" is dead letter.
  `notifReg_gap`: the literal and calendar readings differ by exactly 0/1/2 days by weekday of
  registration (Fri: 2; Thu, Sat: 1). `notifEl_gap`: for 113 n.º 6 they differ by up to 2 days and
  coincide only for Monday/Sunday dispatch.
* `audiencia_fits_iff`, `audiencia_last_day_registered`: since 121 n.º 5 does not suspend the
  60-day deadline, an audiência (registered letter, 10 days) must be dispatched by dia útil 47.
  `tacit_during_audiencia_iff`: where the law attaches deferimento tácito (130 n.º 1), it forms
  (130 n.º 2) while the audiência is still open iff `j + N + L > 61` (dispatch after dia útil 48 by
  registered letter). `susp_no_overlap`: with a 100 n.º 5-style suspension (a counterfactual for
  128 procedures: 100 governs regulations) this cannot happen; this is near-definitional, since the
  model adds exactly the `N + L` audiência días úteis to the deadline.
* `parecer_then_audiencia`: pareceres (92 n.º 3, 15 days) awaited before the audiência force the
  request by dia útil 32 of the procedure.
* `deadline117_flat`, `deadline117_mono`: under 117 n.º 4 (modelled as `c - 10` suspended días
  úteis) the first 10 días úteis of the interested party's delay are borne by the Administration's
  60 days. Both are immediate from the model; the content is the reading of "a partir do décimo dia".
* `art90c_first`, `plus90_calendar_conflict`: 90 d) (180 days) is redundant for procedures under
  128 n.º 1 except under the combination "extensions may add 90 days" + calendar counting of 90 d),
  where provisional measures always lapse before the extended decision deadline. Calendar counting
  of 90 d) cannot come from 87 d) (180 days are never "more than six months"); it requires art. 87
  not to govern 90 d). Instauração is identified with entry of the request.
* `dilacao_readings`: the cumulative and max readings of 88 n.º 4 coincide iff the notification is
  translated, electronic, or no n.º 1 dilação applies (model: the edital 30 days of 88 n.º 1 c)
  apply also to residents of the continent, although the chapeau of n.º 1 speaks of interested
  parties "fora do continente"; 88 n.os 2–3 and the "estrangeiro" condition of n.º 4 are not
  modelled).
* `addMonths3_ge89`, `addMonths3_bounds`, `addMonths12_ge365`, `addMonths12_bounds`: 3 months
  (CC 279 c)) last 89–92 days, a year 365–366.
  `necessario_before_facultativo`: the 30-day necessary appeal always closes before the facultative
  one, which has no deadline at all for null acts. `reclamacao_outcome_before_3m`: the outcome of a
  timely reclamação always arrives before the 3-month deadline (190 n.º 2 harmless).
  `reclamacao_vs_necessario`: without 190 n.º 1 every reclamação's decision deadline would fall
  after the necessary-appeal deadline (immediate: both are 30 días úteis).
  `recurso_phase_bound`: the legal decision deadline of a necessary hierarchical appeal falls
  within 120 días úteis (≤ 168 days) of the notification (notification of the decision is not
  included).
* `resumeFirst_bounded`, `resumeNotif_unbounded`, `resume_readings_agree_iff`: CPTA 59 n.º 4's
  "consoante o que ocorra em primeiro lugar" bounds the suspension; the rival reading of CPA 190
  n.º 3 (no such words) lets a late decision push the contentious deadline arbitrarily far
  (immediate from the reading; the content is the textual difference).
* `transfer58_bounds`: the férias transfer of CPTA 58 n.º 2 lengthens a deadline by ≤ 49 days.
  `summer_plateau`, `plateau_gain`: every act notified 16 April–31 May has the same impugnation
  deadline (first dia útil from 1 September), i.e. ≥ 138 days from 16 April. (Bounds are on the
  model without public holidays; `palm` is unconstrained.)
* `excusable_vacuous`, `excusable_effective`: if notification comes ≥ 277 days after the act, the
  58 n.º 3 c) excusable-delay window and the MP's one-year window (59 n.º 6) close no later than the
  addressee's ordinary 3-month deadline (the safety valve is empty); within 272 days it is not.
  Raw CC 279 ends are compared (no 58 n.º 2 férias transfer applied to either).
* `special_inverts`, `special_inverts_n4` vs `cumulative_protects`, `cumulative_n4_eq`: reading 168 n.os 2/4 as replacing
  n.º 1 makes constitutive acts *less* protected than non-constitutive ones; only the cumulative
  reading is coherent with n.º 2, and under it n.º 4 merely lifts the one-year cap.
* `single_member_ceil`, `single_member_floor`, `floor_zero`: 29 n.º 4 only fixes 3-member organs;
  a 2-member organ (and, with ⌊n/3⌋, 4–5-member organs) can deliberate with one member in second
  convocation; the floor reading even yields a zero quorum for n ≤ 2.

## 3. Left out
Public holidays and tolerância de ponto (días úteis = Mon–Fri); Easter is a parameter (`palm`),
not computed; 87 c) applied literally to deadlines fixed in months ≤ 6 (e.g. 168 n.º 1 "seis
meses") is incoherent (one cannot suspend a month count on weekends) and is not modelled; the
annulment windows of 168 are abstract day numbers; suspension of a month-counted contentious
deadline (59 n.º 4) is modelled as a count of calendar days; CPA 13 n.º 2, 130 n.º 3–6, 132, 187
and CPTA 69 are not modelled beyond the docstrings; the multiple-alínea case of 88 n.º 1 takes the
maximum.
-/

namespace Law.Processo.Administrativo
open Law Law.Date

/-! ## 0. Business-day arithmetic on day numbers (`Date.toDays`) -/

/-- Weekday of a day number, `Date.weekday` convention (0 = Monday … 5 = Saturday, 6 = Sunday). -/
def wd (n : Nat) : Nat := (n + 2) % 7

theorem wd_toDays (t : Date) : wd t.toDays = t.weekday := rfl

/-- "Dia útil": Monday–Friday (public holidays and tolerância de ponto are not modelled). -/
def util (n : Nat) : Prop := wd n < 5

instance (n : Nat) : Decidable (util n) := inferInstanceAs (Decidable (wd n < 5))

/-- First dia útil strictly after `n`. -/
def nextUtil (n : Nat) : Nat :=
  if wd (n + 1) < 5 then n + 1 else if wd (n + 2) < 5 then n + 2 else n + 3

/-- First dia útil on or after `n` (CPA 87 f): the end "transfere-se para o primeiro dia útil
seguinte"). -/
def rollUtil (n : Nat) : Nat :=
  if wd n < 5 then n else if wd (n + 1) < 5 then n + 1 else n + 2

/-- The day on which a period of `k` días úteis counted from event day `s` ends
(CPA 87 b): the event day is excluded; 87 c): Saturdays and Sundays do not count). -/
def addUtil (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => nextUtil (addUtil s k)

theorem nextUtil_util (n : Nat) : util (nextUtil n) := by
  unfold nextUtil util wd; split <;> (try split) <;> omega

theorem nextUtil_bounds (n : Nat) : n + 1 ≤ nextUtil n ∧ nextUtil n ≤ n + 3 := by
  unfold nextUtil; split <;> (try split) <;> omega

theorem nextUtil_of_util (n : Nat) (h : util n) :
    nextUtil n = if wd n = 4 then n + 3 else n + 1 := by
  unfold nextUtil util wd at *; (repeat' split) <;> omega

theorem nextUtil_mono {n n' : Nat} (h : n ≤ n') : nextUtil n ≤ nextUtil n' := by
  unfold nextUtil wd; (repeat' split) <;> omega

theorem rollUtil_util (n : Nat) : util (rollUtil n) := by
  unfold rollUtil util wd; (repeat' split) <;> omega

theorem rollUtil_bounds (n : Nat) : n ≤ rollUtil n ∧ rollUtil n ≤ n + 2 := by
  unfold rollUtil; (repeat' split) <;> omega

theorem rollUtil_of_util {n : Nat} (h : util n) : rollUtil n = n := by
  unfold rollUtil; unfold util at h; simp [h]

theorem rollUtil_mono {n n' : Nat} (h : n ≤ n') : rollUtil n ≤ rollUtil n' := by
  unfold rollUtil wd; (repeat' split) <;> omega

theorem addUtil_add (s a b : Nat) : addUtil s (a + b) = addUtil (addUtil s a) b := by
  induction b with
  | zero => rfl
  | succ b ih =>
    show addUtil s ((a + b) + 1) = addUtil (addUtil s a) (b + 1)
    simp only [addUtil, ih]

theorem addUtil_one (s : Nat) : addUtil s 1 = nextUtil s := rfl

theorem addUtil_util (s k : Nat) (hk : 1 ≤ k) : util (addUtil s k) := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  exact nextUtil_util _

/-- Closed form from a dia útil `s`: `k` días úteis add `k + 2·⌊(wd s + k)/5⌋` calendar days. -/
theorem addUtil_closed (s k : Nat) (hs : util s) :
    addUtil s k = s + k + 2 * ((wd s + k) / 5) := by
  unfold util at hs
  induction k with
  | zero => simp [addUtil]; omega
  | succ k ih =>
    simp only [addUtil, ih]
    unfold nextUtil wd at *
    (repeat' split) <;> omega

/-- Closed form for every start day and `k ≥ 1`. -/
theorem addUtil_succ_eq (s k : Nat) : addUtil s (k + 1) = addUtil (nextUtil s) k := by
  rw [Nat.add_comm, addUtil_add]; rfl

theorem addUtil_bounds (s k : Nat) (hk : 1 ≤ k) :
    s + k + 2 * ((k - 1) / 5) ≤ addUtil s k ∧ addUtil s k ≤ s + k + 2 * ((k + 4) / 5) := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  rw [addUtil_succ_eq, addUtil_closed _ _ (nextUtil_util s)]
  have := nextUtil_bounds s
  unfold nextUtil wd at *
  (repeat' split) <;> (simp only [*] at *) <;> omega

theorem addUtil_mono_s {s s' : Nat} (h : s ≤ s') (k : Nat) : addUtil s k ≤ addUtil s' k := by
  induction k with
  | zero => exact h
  | succ k ih => exact nextUtil_mono ih

theorem addUtil_lt_succ (s k : Nat) : addUtil s k < addUtil s (k + 1) :=
  (nextUtil_bounds _).1

theorem addUtil_strict (s : Nat) {k k' : Nat} (h : k < k') : addUtil s k < addUtil s k' := by
  induction k' with
  | zero => omega
  | succ k' ih =>
    rcases Nat.lt_succ_iff_lt_or_eq.mp h with h | h
    · exact Nat.lt_trans (ih h) (addUtil_lt_succ s k')
    · subst h; exact addUtil_lt_succ s k

theorem addUtil_lt_iff (s k k' : Nat) : addUtil s k < addUtil s k' ↔ k < k' := by
  constructor
  · intro h
    rcases Nat.lt_or_ge k k' with h' | h'
    · exact h'
    · rcases Nat.lt_or_eq_of_le h' with h'' | h''
      · have := addUtil_strict s h''; omega
      · subst h''; omega
  · exact addUtil_strict s

theorem addUtil_le_iff (s k k' : Nat) : addUtil s k ≤ addUtil s k' ↔ k ≤ k' := by
  have := addUtil_lt_iff s k' k; omega


/-! ## 1. CPA arts. 86–87: general deadline and counting -/

/-- Source: DL 4/2015 [anexo] art. 86 n.º 1 (vigor 1900-01-01): "o prazo para os atos a praticar
pelos órgãos administrativos é de 10 dias". -/
def prazoGeralOrgaos : Nat := 10

/-- Source: DL 4/2015 [anexo] art. 86 n.º 2 (vigor 1900-01-01): "É igualmente de 10 dias o prazo
para os interessados requererem ou praticarem quaisquer atos …". -/
def prazoGeralInteressados : Nat := 10

/-- Source: DL 4/2015 [anexo] art. 87 e) (vigor 1900-01-01): "É havido como prazo de um ou dois
dias o designado, respetivamente, por 24 ou 48 horas". -/
def horasEmDias : Nat → Option Nat
  | 24 => some 1
  | 48 => some 2
  | _ => none

/-- End (day number) of a deadline of `k` days counted from event day `s` under CPA art. 87.
Source: DL 4/2015 [anexo] art. 87 b), c), d), f) (vigor 1900-01-01):
b) the event day is excluded; c) "O prazo fixado suspende-se nos sábados, domingos e feriados";
d) "Na contagem dos prazos legalmente fixados em mais de seis meses, incluem-se os sábados, domingos
e feriados"; f) an end on a closed day "transfere-se para o primeiro dia útil seguinte".
A deadline fixed *in days* is "more than six months" iff `thr < k`; the statute does not say how
many days six months are (181–184 depending on the months), so `thr` is a parameter (the reading). -/
def cpaEnd (thr s k : Nat) : Nat := if thr < k then rollUtil (s + k) else addUtil s k

/-- Below the threshold the CPA end is monotone in the length. -/
theorem cpaEnd_mono_below (thr s k k' : Nat) (h : k ≤ k') (h' : k' ≤ thr) :
    cpaEnd thr s k ≤ cpaEnd thr s k' := by
  unfold cpaEnd; rw [if_neg (by omega), if_neg (by omega)]
  exact (addUtil_le_iff s k k').2 h

/-- **Finding (87 c)/d) cliff).** Whatever number of days `thr ≥ 11` is taken to be "six months",
a deadline of `thr + 1` days ends strictly *before* a deadline of `thr` days, for every start day:
the end date is not monotone in the length fixed by law. -/
theorem cliff_87d (thr s : Nat) (h : 11 ≤ thr) : cpaEnd thr s (thr + 1) < cpaEnd thr s thr := by
  unfold cpaEnd; rw [if_pos (by omega), if_neg (by omega)]
  have h1 := rollUtil_bounds (s + (thr + 1))
  have h2 := addUtil_bounds s thr (by omega)
  omega

/-- **Finding (size of the cliff).** Under every reading in which 180 days are *not* "more than six
months" (`180 ≤ thr`), the 180-day period of CPA 90 d) ends after **any** day-period of
181…247 days that is counted as "more than six months": 180 días úteis are ≥ 250 calendar days. -/
theorem cpa180_outlasts (thr s k : Nat) (h : 180 ≤ thr) (hk : thr < k) (hk' : k ≤ 247) :
    cpaEnd thr s k < cpaEnd thr s 180 := by
  unfold cpaEnd; rw [if_pos hk, if_neg (by omega)]
  have h1 := rollUtil_bounds (s + k)
  have h2 := addUtil_bounds s 180 (by omega)
  omega

/-- Every "N dias" period in the in-force text of DL 4/2015 [anexo] (art., days), enumerated from
`data/dre.sqlite3` by a regex over `(\d+|cinco) dias` (2026-12-09 snapshot): 24, 25, 38, 52, 62,
79, 81, 82, 84, 86, 88, 90, 92, 100, 101, 114, 117, 122, 123, 128, 130, 133, 137, 154, 159, 189,
191, 192, 193, 195, 198 (88's dilações are included although they are not deadlines; 117 n.º 4's
"décimo dia" is added by hand). The largest is 90 d)'s 180. -/
def cpaDayDeadlines : List (String × Nat) :=
  [("24.3", 15), ("25.2", 5), ("38", 30), ("52", 30), ("62 b)", 5), ("79", 15), ("79 conv", 5),
   ("79 adiam", 10), ("81.1", 60), ("81.1 prorrog", 30), ("82", 10), ("84", 10),
   ("86.1", 10), ("86.2", 10), ("88.1 a)", 5), ("88.1 b)", 15), ("88.1 c)", 30), ("88.4", 30),
   ("90 d)", 180), ("92.3", 15), ("100.1", 30), ("101.2", 30), ("114", 30), ("114 notif", 5),
   ("117.4", 10), ("122.1", 10), ("123.3", 20), ("128.1", 60), ("128.1 max", 90), ("128.5", 10),
   ("128.6", 120), ("130.5", 10), ("130.5b", 20), ("133", 10), ("137", 90), ("154", 10),
   ("159", 30), ("189.3", 5), ("191.3", 15), ("192.1", 15), ("192.2", 30), ("193.2", 30),
   ("195.1", 15), ("195.2", 30), ("198.1", 30), ("198.2", 60)]

/-- **Finding.** No day-denominated CPA period exceeds 180 days, so none lies in the ambiguous band
181…184: whichever number of days (≥ 180) "seis meses" is taken to mean, every one of them is
counted in días úteis (87 c)). The statement is a check over the hand-enumerated list
`cpaDayDeadlines`; its completeness rests on the DB enumeration described there. 87 d) therefore only bites on deadlines fixed in months/years (187: one year; 168: five
years), and the cliff of `cliff_87d` is latent (it bites special laws with day-deadlines > 180). -/
theorem cpa_day_deadlines_util (thr : Nat) (h : 180 ≤ thr) :
    ∀ p ∈ cpaDayDeadlines, ¬ thr < p.2 := by
  intro p hp
  simp only [cpaDayDeadlines, List.mem_cons, List.mem_nil_iff, or_false] at hp
  have key : ∀ p ∈ cpaDayDeadlines, p.2 ≤ 180 := by decide
  have := key p (by simp only [cpaDayDeadlines, List.mem_cons, List.mem_nil_iff, or_false]; exact hp)
  omega

/-! ## 2. CPA art. 113: when is a notification deemed made? -/

/-- Reading U (literal) of 113 n.º 1. Source: DL 4/2015 [anexo] art. 113 n.º 1 (vigor 2020-11-17):
"A notificação por carta registada presume-se efetuada no terceiro dia útil posterior ao registo
ou no primeiro dia útil seguinte a esse, quando esse dia não seja útil." -/
def notifRegU (r : Nat) : Nat := rollUtil (addUtil r 3)

/-- Reading C: "terceiro dia … posterior ao registo" counted in calendar days, then the transfer
clause (the LGT 45 n.º 6 / CPPT pattern the clause was copied from). -/
def notifRegC (r : Nat) : Nat := rollUtil (r + 3)

/-- **Finding (redundancy).** Under the literal reading the clause "ou no primeiro dia útil
seguinte a esse, quando esse dia não seja útil" is dead letter: the third dia útil is always útil. -/
theorem notifRegU_eq (r : Nat) : notifRegU r = addUtil r 3 :=
  rollUtil_of_util (addUtil_util r 3 (by omega))

/-- **Finding (the readings differ by 0–2 days, determined by the weekday of registration).**
Registration Mon/Tue/Wed/Sun: same day; Thursday or Saturday: literal reading 1 day later;
Friday: 2 days later. -/
theorem notifReg_gap (r : Nat) :
    notifRegU r = notifRegC r + (if wd r = 4 then 2 else if wd r = 3 ∨ wd r = 5 then 1 else 0) := by
  rw [notifRegU_eq]
  simp only [notifRegC, addUtil, rollUtil, nextUtil, wd]
  (repeat' split) <;> omega

/-- Source: DL 4/2015 [anexo] art. 113 n.º 6 (vigor 2020-11-17): electronic notification without
access "considera-se efetuada no quinto dia útil posterior ao seu envio ou no primeiro dia útil
seguinte a esse quando esse dia não seja útil". -/
def notifElU (r : Nat) : Nat := rollUtil (addUtil r 5)
def notifElC (r : Nat) : Nat := rollUtil (r + 5)

theorem notifEl_gap (r : Nat) : notifElC r ≤ notifElU r ∧ notifElU r ≤ notifElC r + 2 ∧
    (notifElU r = notifElC r ↔ wd r = 0 ∨ wd r = 6) := by
  have : notifElU r = addUtil r 5 := rollUtil_of_util (addUtil_util r 5 (by omega))
  rw [this, show 5 = 4 + 1 from rfl, addUtil_succ_eq, addUtil_closed _ _ (nextUtil_util r)]
  simp only [notifElC, rollUtil, nextUtil, wd]
  (repeat' split) <;> omega

/-! ## 3. Decision deadline (128), audiência prévia (121–122) and tacit approval (130) -/

/-- Source: DL 4/2015 [anexo] art. 128 n.º 1 (vigor 2023-02-11): "Os procedimentos de iniciativa
particular devem ser decididos no prazo de 60 dias". -/
def prazoDecisao : Nat := 60

/-- Source: DL 4/2015 [anexo] art. 128 n.º 3 (vigor 2023-02-11): "conta-se a partir da data de
entrada do requerimento" (`e` = entry day). Counted per art. 87 (60 ≤ six months). -/
def decisionDeadline (e : Nat) : Nat := addUtil e prazoDecisao

/-- Last day on which dispatching the notification of the decision still prevents tacit approval.
Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11): "Considera-se que há deferimento
tácito se a notificação do ato não for expedida até ao primeiro dia útil seguinte ao termo do
prazo da decisão." -/
def tacitLastDispatch (D : Nat) : Nat := nextUtil D

/-- Source: DL 4/2015 [anexo] art. 122 n.º 1 (vigor 1900-01-01): interested parties are notified
"para, em prazo não inferior a 10 dias, dizerem o que se lhes oferecer". -/
def minAudiencia : Nat := 10

/-- End of the audiência window when the notification is dispatched on day `a`, perfected after
`N` días úteis (113: `N = 3` registered letter, `N = 5` unread e-mail) and the window is `L ≥ 10`
días úteis (122 n.º 1, counted per 87). -/
def audEnd (a N L : Nat) : Nat := addUtil (addUtil a N) L

theorem audEnd_eq (a N L : Nat) : audEnd a N L = addUtil a (N + L) := (addUtil_add a N L).symm

/-- **Finding (latest audiência).** Source of the non-suspension: DL 4/2015 [anexo] art. 121 n.º 5
(vigor 2023-02-11): "A realização da audiência não suspende a contagem de prazos em procedimentos
administrativos." If the audiência is dispatched on the `j`-th dia útil of the procedure, the
window closes by the decision deadline iff `j + N + L ≤ 60`. With a registered letter and the
minimum 10 days, the audiência must be dispatched by dia útil **47**; by e-mail, by dia útil 45. -/
theorem audiencia_fits_iff (e j N L : Nat) :
    audEnd (addUtil e j) N L ≤ decisionDeadline e ↔ j + N + L ≤ 60 := by
  rw [audEnd_eq, ← addUtil_add, decisionDeadline, prazoDecisao, addUtil_le_iff]; omega

theorem audiencia_last_day_registered (e j : Nat) :
    audEnd (addUtil e j) 3 minAudiencia ≤ decisionDeadline e ↔ j ≤ 47 := by
  rw [audiencia_fits_iff, minAudiencia]; omega

/-- **Finding (tacit approval during the audiência).** Since 121 n.º 5 does not suspend the
deadline, deferimento tácito (130 n.º 2; only where the law attaches it, 130 n.º 1, and ignoring
the 130 n.º 3 suspension) forms while the interested party is still within the
audiência window exactly when `j + N + L > 61`: with a registered letter and 10 days, whenever the
audiência is dispatched after dia útil 48. -/
theorem tacit_during_audiencia_iff (e j N L : Nat) :
    tacitLastDispatch (decisionDeadline e) < audEnd (addUtil e j) N L ↔ 61 < j + N + L := by
  rw [audEnd_eq, ← addUtil_add, decisionDeadline, prazoDecisao, tacitLastDispatch,
    ← addUtil_one, ← addUtil_add, addUtil_lt_iff]; omega

/-- The regulation-procedure contrast. Source: DL 4/2015 [anexo] art. 100 n.º 5 (vigor
1900-01-01): "A realização da audiência suspende a contagem dos prazos do procedimento
administrativo." Model: the `N + L` días úteis of the audiência are added to the deadline. -/
def decisionDeadlineSusp (e N L : Nat) : Nat := addUtil e (prazoDecisao + (N + L))

/-- **Finding (121 n.º 5 vs 100 n.º 5).** With suspension, any audiência started within the
deadline always closes before the (suspended) deadline: the overlap of `tacit_during_audiencia_iff`
is created solely by 121 n.º 5. -/
theorem susp_no_overlap (e j N L : Nat) (hj : j ≤ prazoDecisao) :
    audEnd (addUtil e j) N L ≤ decisionDeadlineSusp e N L := by
  rw [audEnd_eq, ← addUtil_add, decisionDeadlineSusp, addUtil_le_iff]; omega

/-! ### 117 n.º 4: requests to the interested party -/

/-- Source: DL 4/2015 [anexo] art. 117 n.º 4 (vigor 2023-02-11): requests "só suspendem a contagem
de prazos a partir do décimo dia após a sua receção pelo interessado sem que este as observe".
Suspension (in días úteis) when the interested complies `c` días úteis after receipt. -/
def susp117 (c : Nat) : Nat := c - 10

/-- Decision deadline with a 117 request answered `c` días úteis after receipt. -/
def deadline117 (e c : Nat) : Nat := addUtil e (prazoDecisao + susp117 c)

/-- **Finding.** The deadline is monotone in the interested party's delay, and the first 10 días
úteis of that delay are borne by the Administration: replies within 10 days do not move it. -/
theorem deadline117_mono (e c c' : Nat) (h : c ≤ c') : deadline117 e c ≤ deadline117 e c' := by
  unfold deadline117 susp117; rw [addUtil_le_iff]; omega

theorem deadline117_flat (e c : Nat) (h : c ≤ 10) : deadline117 e c = decisionDeadline e := by
  unfold deadline117 susp117 decisionDeadline; congr 1; omega

/-! ## 4. Pareceres (92) before the audiência -/

/-- Source: DL 4/2015 [anexo] art. 92 n.º 3 (vigor 2023-02-11): "Na falta de disposição especial,
os pareceres são emitidos no prazo de 15 dias." (n.º 7: cannot be issued afterwards.) -/
def prazoParecer : Nat := 15

/-- **Finding.** If the pareceres (requested simultaneously, 92 n.º 2) are awaited in full and the
draft decision is then sent to audiência by registered letter with the minimum 10 days, the
decision can only be taken in time if the pareceres were requested by dia útil **32** of the
procedure — for every entry day. -/
theorem parecer_then_audiencia (e j : Nat) :
    audEnd (addUtil (addUtil e j) prazoParecer) 3 minAudiencia ≤ decisionDeadline e ↔ j ≤ 32 := by
  rw [← addUtil_add, audiencia_fits_iff, prazoParecer, minAudiencia]; omega

/-! ## 5. 128 n.º 1 extension ("até ao limite máximo de 90 dias") and 90 c)–d) -/

/-- Two readings of "podendo o prazo … ser prorrogado … por um ou mais períodos, até ao limite
máximo de 90 dias" (DL 4/2015 [anexo] art. 128 n.º 1, vigor 2023-02-11):
`total90` — the extended deadline is at most 90 days in total;
`plus90` — the extensions add up to at most 90 days (deadline ≤ 150).
(198 n.º 2 uses "é elevado até ao máximo de 60 dias" in the `total` sense.) -/
inductive Prorrog | total90 | plus90
  deriving DecidableEq, Repr

def maxDecisionDays : Prorrog → Nat
  | .total90 => 90
  | .plus90 => 150

/-- Source: DL 4/2015 [anexo] art. 90 d) (vigor 1900-01-01): provisional measures lapse when "A
decisão final não seja proferida dentro dos 180 dias seguintes à instauração do procedimento".
`calendar = true`: 180 consecutive days. Note that this reading can **not** come from 87 d): under
every `thr ≥ 180` (six months are 181–184 days) 180 days are not "more than six months"
(`cpa_day_deadlines_util`), so 87 c) gives días úteis. The calendar reading needs instead that
art. 87 does not govern 90 d) at all (e.g. a caducidade period counted continuously, CC 279/298). -/
def lapse90d (calendar : Bool) (e : Nat) : Nat := if calendar then rollUtil (e + 180) else addUtil e 180

/-- **Finding (90 d) is redundant under 128).** Under the `total90` reading, the maximum decision
deadline (90 c) trigger) always comes strictly before the 90 d) lapse, under both counting
readings; so is it under `plus90` with días úteis counting. -/
theorem art90c_first (e : Nat) (r : Prorrog) (cal : Bool) (h : r = .total90 ∨ cal = false) :
    addUtil e (maxDecisionDays r) < lapse90d cal e := by
  have b90 := addUtil_bounds e 90 (by omega)
  have b150 := addUtil_bounds e 150 (by omega)
  have r180 := rollUtil_bounds (e + 180)
  rcases h with h | h
  · subst h; cases cal <;> simp [maxDecisionDays, lapse90d] <;> (try exact addUtil_strict e (by omega)) <;> omega
  · subst h; cases r <;> simp [maxDecisionDays, lapse90d] <;> exact addUtil_strict e (by omega)

/-- **Finding (conflict).** Under `plus90` together with calendar counting of 90 d) (which requires
art. 87 not to apply to 90 d); see `lapse90d`), provisional measures *always* lapse strictly
before the maximal (extended) decision deadline. -/
theorem plus90_calendar_conflict (e : Nat) : lapse90d true e < addUtil e (maxDecisionDays .plus90) := by
  have b150 := addUtil_bounds e 150 (by omega)
  have r180 := rollUtil_bounds (e + 180)
  simp [lapse90d, maxDecisionDays]; omega

/-! ## 6. Dilação (88) -/

inductive Lugar | continente | regiaoAutonoma | europa | foraEuropa
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 88 n.º 1 (vigor 1900-01-01): a) 5 days (regiões autónomas),
b) 15 days (European foreign country), c) 30 days (edital, or outside Europe). Where several
alíneas apply we take the largest. Modelling choice: the edital 30 days apply whatever the
residence (the chapeau of n.º 1 speaks of interested parties "fora do continente"); the service is
taken to be on the continent (n.os 2–3 not modelled). -/
def dil88_1 (l : Lugar) (edital : Bool) : Nat :=
  max (if edital then 30 else 0)
    (match l with
     | .continente => 0 | .regiaoAutonoma => 5 | .europa => 15 | .foraEuropa => 30)

/-- 88 n.º 4 "Sem prejuízo do disposto nos números anteriores … há lugar a uma dilação de 30
dias" (untranslated notification), and 88 n.º 5: no dilação for electronic acts.
Readings: `cumul = true` adds n.º 4 to n.º 1; `false` takes the maximum. -/
def dilacao (cumul : Bool) (l : Lugar) (edital translated electronic : Bool) : Nat :=
  if electronic then 0
  else
    let a := dil88_1 l edital
    let b := if translated then 0 else 30
    if cumul then a + b else max a b

theorem dilacao_le (c : Bool) (l : Lugar) (ed tr el : Bool) : dilacao c l ed tr el ≤ 60 := by
  cases c <;> cases l <;> cases ed <;> cases tr <;> cases el <;> decide

/-- **Finding.** The two readings of 88 n.º 4 coincide exactly when the notification is translated,
electronic, or no n.º 1 dilação applies; otherwise the cumulative reading gives 5–30 more days. -/
theorem dilacao_readings (l : Lugar) (ed tr el : Bool) :
    dilacao false l ed tr el ≤ dilacao true l ed tr el ∧
    (dilacao false l ed tr el = dilacao true l ed tr el ↔
      (tr = true ∨ el = true ∨ dil88_1 l ed = 0)) := by
  cases l <;> cases ed <;> cases tr <;> cases el <;> decide

/-- Response deadline of an interested party (86 n.º 2) notified on day `s`, the dilação counted
in calendar days before the 10 días úteis start (88 n.º 1 "só se iniciam depois de decorridos"). -/
def respostaEnd (dil s : Nat) : Nat := addUtil (s + dil) prazoGeralInteressados

theorem respostaEnd_mono (s : Nat) {d d' : Nat} (h : d ≤ d') : respostaEnd d s ≤ respostaEnd d' s :=
  addUtil_mono_s (by omega) _


/-! ## 7. Calendar months (CC 279 c), used by CPTA 58 n.º 2) -/

theorem isLeap_iff (y : Nat) : isLeap y = true ↔ ((y % 4 = 0 ∧ y % 100 ≠ 0) ∨ y % 400 = 0) := by
  simp [isLeap]

theorem dim_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem dim_same_or_feb (y y' m : Nat) : daysInMonth y m = daysInMonth y' m ∨ m = 2 := by
  unfold daysInMonth; split <;> simp_all

theorem dim_feb (y : Nat) : daysInMonth y 2 = 28 ∨ daysInMonth y 2 = 29 := by
  simp only [daysInMonth]; split <;> simp

/-- Months per CC 279 c): "termina às 24 horas do dia que corresponda … mas, se no último mês não
existir dia correspondente, o prazo finda no último dia desse mês".
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := (t.m - 1) + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

def leapCount (Y : Nat) : Nat := Y / 4 - Y / 100 + Y / 400

theorem leapCount_succ (Y : Nat) :
    leapCount Y ≤ leapCount (Y + 1) ∧ leapCount (Y + 1) ≤ leapCount Y + 1 := by
  unfold leapCount
  have a4 : (Y + 1) / 4 = Y / 4 + (if (Y + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have a100 : (Y + 1) / 100 = Y / 100 + (if (Y + 1) % 100 = 0 then 1 else 0) := by split <;> omega
  have a400 : (Y + 1) / 400 = Y / 400 + (if (Y + 1) % 400 = 0 then 1 else 0) := by split <;> omega
  have : Y / 100 ≤ Y / 4 := by omega
  rw [a4, a100, a400]
  split <;> split <;> split <;> omega

/-- Day number of the first day of the month with *shifted index* `S = 12·y + m − 3`
(March-based years, as in `Date.toDays`). -/
def F (S : Nat) : Nat := 365 * (S / 12) + leapCount (S / 12) + (153 * (S % 12) + 2) / 5

theorem toDays_F (y m d : Nat) (hy : 1 ≤ y) (hm1 : 1 ≤ m) (hm : m ≤ 12) :
    toDays ⟨y, m, d⟩ = F (12 * y + m - 3) + (d - 1) := by
  unfold F leapCount
  by_cases h : m ≤ 2
  · have hq : (12 * y + m - 3) / 12 = y - 1 := by omega
    have hr : (12 * y + m - 3) % 12 = m + 9 := by omega
    rw [hq, hr]; simp only [toDays]; rw [if_pos h, if_pos h]
    have : (y - 1) / 100 ≤ (y - 1) / 4 := by omega
    omega
  · have hq : (12 * y + m - 3) / 12 = y := by omega
    have hr : (12 * y + m - 3) % 12 = m - 3 := by omega
    rw [hq, hr]; simp only [toDays]; rw [if_neg h, if_neg h]
    have : y / 100 ≤ y / 4 := by omega
    omega

theorem F_add3 (S : Nat) : F S + 89 ≤ F (S + 3) ∧ F (S + 3) ≤ F S + 92 := by
  have l := leapCount_succ (S / 12)
  unfold F
  by_cases h : 9 ≤ S % 12
  · have hq : (S + 3) / 12 = S / 12 + 1 := by omega
    have hr : (S + 3) % 12 = S % 12 - 9 := by omega
    rw [hq, hr]; omega
  · have hq : (S + 3) / 12 = S / 12 := by omega
    have hr : (S + 3) % 12 = S % 12 + 3 := by omega
    rw [hq, hr]; omega

theorem F_add12 (S : Nat) : F S + 365 ≤ F (S + 12) ∧ F (S + 12) ≤ F S + 366 := by
  have l := leapCount_succ (S / 12)
  unfold F
  have hq : (S + 12) / 12 = S / 12 + 1 := by omega
  have hr : (S + 12) % 12 = S % 12 := by omega
  rw [hq, hr]; omega

theorem toDays_addMonths (t : Date) (n : Nat) (hy : 1 ≤ t.y) (hm1 : 1 ≤ t.m) (hm : t.m ≤ 12) :
    toDays (addMonths t n) =
      F (12 * t.y + t.m - 3 + n) + (min t.d (daysInMonth (t.y + (t.m - 1 + n) / 12)
        ((t.m - 1 + n) % 12 + 1)) - 1) := by
  unfold addMonths
  simp only
  rw [toDays_F _ _ _ (by omega) (by omega) (by omega)]
  congr 2; omega

/-- A valid date (`Date.valid`) with a positive year. -/
structure VDate (t : Date) : Prop where
  y : 1 ≤ t.y
  m1 : 1 ≤ t.m
  m12 : t.m ≤ 12
  d1 : 1 ≤ t.d
  dle : t.d ≤ daysInMonth t.y t.m

theorem toDays_eq_F (t : Date) (h : VDate t) : toDays t = F (12 * t.y + t.m - 3) + (t.d - 1) := by
  have := toDays_F t.y t.m t.d h.y h.m1 h.m12; exact this

/-- Three months (CC 279 c)) last between 86 and 92 days, for every valid start date (a coarse
bound; the exact minimum is 89, see `addMonths3_ge89`). -/
theorem addMonths3_bounds (t : Date) (h : VDate t) :
    toDays t + 86 ≤ toDays (addMonths t 3) ∧ toDays (addMonths t 3) ≤ toDays t + 92 := by
  rw [toDays_addMonths t 3 h.y h.m1 h.m12, toDays_eq_F t h]
  have := F_add3 (12 * t.y + t.m - 3)
  have := dim_bounds (t.y + (t.m - 1 + 3) / 12) ((t.m - 1 + 3) % 12 + 1)
  have := dim_bounds t.y t.m
  have := h.d1; have := h.dle
  have e : 12 * t.y + t.m - 3 + 3 = (12 * t.y + t.m - 3) + 3 := rfl
  omega

/-- One year (12 months, CC 279 c)) lasts between 364 and 366 days (coarse; the exact minimum is
365, see `addMonths12_ge365`: 29 Feb → 28 Feb is 365 days). -/
theorem addMonths12_bounds (t : Date) (h : VDate t) :
    toDays t + 364 ≤ toDays (addMonths t 12) ∧ toDays (addMonths t 12) ≤ toDays t + 366 := by
  rw [toDays_addMonths t 12 h.y h.m1 h.m12, toDays_eq_F t h]
  have := F_add12 (12 * t.y + t.m - 3)
  have hq : (t.m - 1 + 12) / 12 = 1 := by have := h.m1; have := h.m12; omega
  have hr : (t.m - 1 + 12) % 12 + 1 = t.m := by have := h.m1; have := h.m12; omega
  rw [hq, hr]
  have := h.d1; have := h.dle
  have hd29 : t.m = 2 → daysInMonth t.y t.m ≤ 29 := by
    intro e; rw [e]; rcases dim_feb t.y with h' | h' <;> omega
  have hb := dim_bounds (t.y + 1) t.m
  have hmin : t.d ≤ min t.d (daysInMonth (t.y + 1) t.m) + 1 := by
    rcases dim_same_or_feb t.y (t.y + 1) t.m with e | e
    · rw [← e]; omega
    · have := hd29 e; omega
  have : min t.d (daysInMonth (t.y + 1) t.m) ≤ t.d := Nat.min_le_left _ _
  omega

/-- **Three months (CC 279 c)) last 89–92 days** for every valid start date (89 = Feb+Mar+Apr of a
common year; the end-of-month clamp never brings it lower). -/
theorem addMonths3_ge89 (t : Date) (h : VDate t) :
    toDays t + 89 ≤ toDays (addMonths t 3) := by
  rw [toDays_addMonths t 3 h.y h.m1 h.m12, toDays_eq_F t h]
  obtain ⟨y, m, d⟩ := t
  have hy := h.y; have hm1 := h.m1; have hm := h.m12; have hd := h.d1; have hdl := h.dle
  simp only at hy hm1 hm hd hdl ⊢
  have db := dim_bounds (y + (m - 1 + 3) / 12) ((m - 1 + 3) % 12 + 1)
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
    m = 11 ∨ m = 12 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [daysInMonth] at hdl db ⊢ <;> unfold F leapCount at * <;> (try split at hdl) <;> omega

/-- **One year (CC 279 c)) lasts 365–366 days** for every valid start date. -/
theorem addMonths12_ge365 (t : Date) (h : VDate t) :
    toDays t + 365 ≤ toDays (addMonths t 12) := by
  rw [toDays_addMonths t 12 h.y h.m1 h.m12, toDays_eq_F t h]
  obtain ⟨y, m, d⟩ := t
  have hy := h.y; have hm1 := h.m1; have hm := h.m12; have hd := h.d1; have hdl := h.dle
  simp only at hy hm1 hm hd hdl ⊢
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
    m = 11 ∨ m = 12 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [daysInMonth, isLeap] at hdl ⊢ <;> unfold F leapCount at * <;> (repeat' split at *) <;>
    simp_all <;> omega

/-! ## 8. CPTA art. 58–59: impugnação deadlines -/

inductive Vicio | nulo | anulavel
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 58 n.º 1 (vigor 2019-11-16): "a impugnação de atos nulos não
está sujeita a prazo e a de atos anuláveis tem lugar no prazo de: a) Um ano, se promovida pelo
Ministério Público; b) Três meses, nos restantes casos." Counted per CC 279 (58 n.º 2), from the
event of art. 59 (n.º 2 notification for addressees; n.º 6 prática/publicação for the MP).

This is the nominal end, before the transfer of n.º 2 (`transfer58`). `none` = no deadline. -/
def impugEnd (v : Vicio) (mp : Bool) (start : Date) : Option Date :=
  match v with
  | .nulo => none
  | .anulavel => some (addMonths start (if mp then 12 else 3))

/-- Source: DL 4/2015 [anexo] art. 193 n.º 2 (vigor 1900-01-01): "o recurso hierárquico necessário
dos atos administrativos deve ser interposto no prazo de 30 dias e o recurso hierárquico
facultativo, no prazo de impugnação contenciosa do ato em causa." -/
def prazoRecursoNecessario : Nat := 30

def recursoFacultativoEnd (v : Vicio) (notif : Date) : Option Date := impugEnd v false notif

/-- Source: DL 4/2015 [anexo] art. 191 n.º 3 (vigor 1900-01-01): reclamação "no prazo de 15 dias";
art. 192 n.º 2: "O prazo para o órgão competente apreciar e decidir a reclamação é de 30 dias". -/
def prazoReclamacao : Nat := 15
def prazoDecisaoReclamacao : Nat := 30

/-- **Finding.** For every valid notification date, the necessary hierarchical appeal (30 días
úteis, ≤ 44 calendar days) closes strictly before the facultative one (three months, ≥ 86 days),
and a facultative appeal against a null act has no deadline at all (it borrows CPTA 58's "não
está sujeita a prazo"). -/
theorem necessario_before_facultativo (t : Date) (h : VDate t) :
    (∃ e, recursoFacultativoEnd .anulavel t = some e ∧
      addUtil (toDays t) prazoRecursoNecessario < toDays e) ∧
    recursoFacultativoEnd .nulo t = none := by
  refine ⟨⟨addMonths t 3, rfl, ?_⟩, rfl⟩
  have := addMonths3_bounds t h
  have := addUtil_bounds (toDays t) 30 (by omega)
  simp only [prazoRecursoNecessario]; omega

/-- **Finding (190 n.º 2 is harmless for facultative remedies).** A reclamação filed on the last
day, decided on the last day, and notified up to 5 días úteis later still reaches the interested
party strictly before the three-month contentious/facultative-appeal deadline expires — for every
valid notification date, without any suspension. -/
theorem reclamacao_outcome_before_3m (t : Date) (h : VDate t) (j N : Nat) (hj : j ≤ prazoReclamacao)
    (hN : N ≤ 5) :
    addUtil (addUtil (addUtil (toDays t) j) prazoDecisaoReclamacao) N < toDays (addMonths t 3) := by
  rw [← addUtil_add, ← addUtil_add]
  unfold prazoReclamacao at hj
  have := addMonths3_bounds t h
  have h1 : addUtil (toDays t) (j + (prazoDecisaoReclamacao + N)) ≤ addUtil (toDays t) 50 :=
    (addUtil_le_iff _ _ _).2 (by unfold prazoDecisaoReclamacao; omega)
  have := addUtil_bounds (toDays t) 50 (by omega)
  omega

/-- **Finding (why 190 n.º 1 is needed).** Source: DL 4/2015 [anexo] art. 190 n.º 1 (vigor
1900-01-01): "A reclamação de atos ou omissões sujeitos a recurso administrativo necessário
suspende o prazo da respetiva interposição." Without it, *every* reclamação filed on or after the
first dia útil would have its decision deadline (192 n.º 2) fall after the 30-day necessary-appeal
deadline (193 n.º 2): the interested party could never await the answer. -/
theorem reclamacao_vs_necessario (s j : Nat) (hj : 1 ≤ j) :
    addUtil s prazoRecursoNecessario < addUtil (addUtil s j) prazoDecisaoReclamacao := by
  rw [← addUtil_add, addUtil_lt_iff]; simp [prazoRecursoNecessario, prazoDecisaoReclamacao]; omega

/-- Source: DL 4/2015 [anexo] art. 195 n.º 1–2 and 198 n.º 1–2 (vigor 1900-01-01 / 2020-11-17):
the author of the act pronounces and forwards within 15 días úteis (30 with contrainteressados);
the appeal is decided within 30 días úteis of the remessa, "elevado até ao máximo de 60 dias" with
new instruction. -/
def prazoRemessa (contra : Bool) : Nat := if contra then 30 else 15
def prazoDecisaoRecurso (instrucao : Bool) : Nat := if instrucao then 60 else 30

/-- Latest legal decision day of a necessary hierarchical appeal filed `j ≤ 30` días úteis after
notification day `s`. -/
def recursoDecisionEnd (s j : Nat) (contra instr : Bool) : Nat :=
  addUtil (addUtil (addUtil s j) (prazoRemessa contra)) (prazoDecisaoRecurso instr)

/-- **Finding.** The whole administrative phase of a necessary hierarchical appeal ends at most
120 días úteis (≤ 168 calendar days) after the notification of the act, for every start day. -/
theorem recurso_phase_bound (s j : Nat) (contra instr : Bool) (hj : j ≤ prazoRecursoNecessario) :
    recursoDecisionEnd s j contra instr ≤ addUtil s 120 ∧ addUtil s 120 ≤ s + 168 := by
  constructor
  · unfold recursoDecisionEnd; rw [← addUtil_add, ← addUtil_add, addUtil_le_iff]
    cases contra <;> cases instr <;> simp [prazoRemessa, prazoDecisaoRecurso, prazoRecursoNecessario] at * <;> omega
  · have := addUtil_bounds s 120 (by omega); omega

/-! ### When does the suspended contentious deadline resume? CPA 190 n.º 3 vs CPTA 59 n.º 4 -/

/-- CPTA reading. Source: Lei 15/2002 [anexo] art. 59 n.º 4 (vigor 2015-12-01): the deadline
"só retoma o seu curso com a notificação da decisão proferida sobre a impugnação administrativa ou
com o decurso do respetivo prazo legal, consoante o que ocorra em primeiro lugar." -/
def resumeFirst (dec : Option Nat) (legalEnd : Nat) : Nat :=
  match dec with
  | some n => min n legalEnd
  | none => legalEnd

/-- Rival reading of DL 4/2015 [anexo] art. 190 n.º 3 (vigor 1900-01-01), which lacks "consoante o
que ocorra em primeiro lugar": the deadline resumes on notification of the decision, and on the
lapse of the legal period only if no decision is ever notified. -/
def resumeNotif (dec : Option Nat) (legalEnd : Nat) : Nat :=
  match dec with
  | some n => n
  | none => legalEnd

/-- End of the contentious deadline: `W` days in total, `u` of which had run before the
administrative impugnation was filed. -/
def courtEnd (resume W u : Nat) : Nat := resume + (W - u)

/-- **Finding.** Under the CPTA reading the suspension is bounded by the legal decision period:
the action can always be brought by `legalEnd + W`. -/
theorem resumeFirst_bounded (dec : Option Nat) (L W u : Nat) :
    courtEnd (resumeFirst dec L) W u ≤ L + W := by
  unfold courtEnd resumeFirst; cases dec <;> simp <;> omega

/-- **Finding.** Under the rival reading of 190 n.º 3 the Administration controls the end of the
contentious deadline: for every bound `B` a late decision pushes it beyond `B`. -/
theorem resumeNotif_unbounded (L W u B : Nat) :
    ∃ dec, B < courtEnd (resumeNotif dec L) W u :=
  ⟨some (B + 1), by simp [courtEnd, resumeNotif]; omega⟩

theorem resume_readings_agree_iff (dec : Option Nat) (L W u : Nat) :
    courtEnd (resumeFirst dec L) W u = courtEnd (resumeNotif dec L) W u ↔
      ∀ n, dec = some n → n ≤ L := by
  unfold courtEnd resumeFirst resumeNotif
  cases dec <;> simp <;> omega

/-! ### CPTA 58 n.º 2: transfer of the end out of férias judiciais -/

/-- Source: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01): "As férias judiciais decorrem de 22 de
dezembro a 3 de janeiro, do Domingo de Ramos à Segunda-Feira de Páscoa e de 16 de julho a 31 de
agosto." and Lei 15/2002 [anexo] art. 58 n.º 2 (vigor 2019-11-16): the end is transferred, "quando
os prazos terminarem em férias judiciais ou em dia em que os tribunais estiverem encerrados, para o
1.º dia útil seguinte". `palm` = day number of Palm Sunday (a parameter: Easter is not computed). -/
def transfer58 (palm : Nat) (t : Date) : Nat :=
  if (t.m = 7 ∧ 16 ≤ t.d) ∨ t.m = 8 then rollUtil (toDays ⟨t.y, 9, 1⟩)
  else if t.m = 12 ∧ 22 ≤ t.d then rollUtil (toDays ⟨t.y + 1, 1, 4⟩)
  else if t.m = 1 ∧ t.d ≤ 3 then rollUtil (toDays ⟨t.y, 1, 4⟩)
  else if palm ≤ toDays t ∧ toDays t ≤ palm + 8 then rollUtil (palm + 9)
  else rollUtil (toDays t)

/-- The case of `transfer58_bounds` in the summer férias judiciais. -/
theorem transfer58_summer_bounds (y m d : Nat) (hy : 1 ≤ y) (hd : 1 ≤ d) (hd' : d ≤ 31)
    (hs : (m = 7 ∧ 16 ≤ d) ∨ m = 8) :
    F (12 * y + m - 3) + (d - 1) ≤ rollUtil (toDays ⟨y, 9, 1⟩) ∧
      rollUtil (toDays ⟨y, 9, 1⟩) ≤ F (12 * y + m - 3) + (d - 1) + 49 := by
  have r := rollUtil_bounds (toDays ⟨y, 9, 1⟩)
  generalize rollUtil (toDays ⟨y, 9, 1⟩) = R at r ⊢
  rw [toDays_F y 9 1 hy (by omega) (by omega)] at r
  unfold F at *
  have hq1 : (12 * y + 9 - 3) / 12 = y := by omega
  have hr1 : (12 * y + 9 - 3) % 12 = 6 := by omega
  have hq2 : (12 * y + m - 3) / 12 = y := by omega
  have hr2 : (12 * y + m - 3) % 12 = m - 3 := by omega
  rw [hq1, hr1] at r
  rw [hq2, hr2]
  rcases hs with ⟨h7, _⟩ | h8 <;> omega

/-- The case of `transfer58_bounds` from 22 to 31 December. -/
theorem transfer58_christmas_bounds (y m d : Nat) (hy : 1 ≤ y) (hd' : d ≤ 31)
    (hx : m = 12 ∧ 22 ≤ d) :
    F (12 * y + m - 3) + (d - 1) ≤ rollUtil (toDays ⟨y + 1, 1, 4⟩) ∧
      rollUtil (toDays ⟨y + 1, 1, 4⟩) ≤ F (12 * y + m - 3) + (d - 1) + 49 := by
  have r := rollUtil_bounds (toDays ⟨y + 1, 1, 4⟩)
  generalize rollUtil (toDays ⟨y + 1, 1, 4⟩) = R at r ⊢
  rw [toDays_F (y + 1) 1 4 (by omega) (by omega) (by omega)] at r
  unfold F at *
  have hq1 : (12 * (y + 1) + 1 - 3) / 12 = y := by omega
  have hr1 : (12 * (y + 1) + 1 - 3) % 12 = 10 := by omega
  have hq2 : (12 * y + m - 3) / 12 = y := by omega
  have hr2 : (12 * y + m - 3) % 12 = 9 := by omega
  rw [hq1, hr1] at r
  rw [hq2, hr2]
  omega

/-- **Finding.** The transfer never shortens a deadline and lengthens it by at most 49 days
(16 July → first dia útil from 1 September), for every valid date and every Easter. -/
theorem transfer58_bounds (palm : Nat) (t : Date) (h : VDate t) :
    toDays t ≤ transfer58 palm t ∧ transfer58 palm t ≤ toDays t + 49 := by
  obtain ⟨y, m, d⟩ := t
  have hy := h.y; have hm1 := h.m1; have hm := h.m12; have hd := h.d1; have hdl := h.dle
  simp only at hy hm1 hm hd hdl
  have dimb := dim_bounds y m
  unfold transfer58; simp only
  rw [toDays_F y m d hy hm1 hm]
  split
  · rename_i hs
    exact transfer58_summer_bounds y m d hy hd (by omega) hs
  · split
    · rename_i _ hx
      exact transfer58_christmas_bounds y m d hy (by omega) hx
    · split
      · rename_i _ _ hx
        have r := rollUtil_bounds (toDays ⟨y, 1, 4⟩)
        generalize rollUtil (toDays ⟨y, 1, 4⟩) = R at r ⊢
        rw [toDays_F y 1 4 hy (by omega) (by omega)] at r
        obtain ⟨h1, _⟩ := hx
        subst h1
        omega
      · split
        · have := rollUtil_bounds (palm + 9)
          omega
        · have := rollUtil_bounds (F (12 * y + m - 3) + (d - 1)); omega

/-- **Finding (summer plateau).** For every year and every Easter, all acts notified between
16 April and 31 May have the *same* three-month impugnation deadline: the first dia útil from
1 September. -/
theorem summer_plateau (palm : Nat) (t : Date) (h : VDate t)
    (hw : (t.m = 4 ∧ 16 ≤ t.d) ∨ t.m = 5) :
    transfer58 palm (addMonths t 3) = rollUtil (toDays ⟨t.y, 9, 1⟩) := by
  have hdl := h.dle
  rcases hw with ⟨h4, h16⟩ | h5
  · have : t.d ≤ 30 := by rw [h4] at hdl; simpa [daysInMonth] using hdl
    simp [transfer58, addMonths, h4, daysInMonth]; omega
  · have : t.d ≤ 31 := by rw [h5] at hdl; simpa [daysInMonth] using hdl
    simp [transfer58, addMonths, h5, daysInMonth]

/-- An act notified on 16 April thus has ≥ 138 days, against the nominal 89–92. -/
theorem plateau_gain (palm y : Nat) (hy : 1 ≤ y) :
    toDays ⟨y, 4, 16⟩ + 138 ≤ transfer58 palm (addMonths ⟨y, 4, 16⟩ 3) := by
  rw [summer_plateau palm _ ⟨hy, by simp, by simp, by simp, by simp [daysInMonth]⟩ (Or.inl ⟨rfl, by simp⟩)]
  have := rollUtil_bounds (toDays ⟨y, 9, 1⟩)
  generalize rollUtil (toDays ⟨y, 9, 1⟩) = R at *
  rw [toDays_F y 4 16 hy (by omega) (by omega)]
  rw [toDays_F y 9 1 hy (by omega) (by omega)] at this
  unfold F at *
  have hq1 : (12 * y + 4 - 3) / 12 = y := by omega
  have hr1 : (12 * y + 4 - 3) % 12 = 1 := by omega
  have hq2 : (12 * y + 9 - 3) / 12 = y := by omega
  have hr2 : (12 * y + 9 - 3) % 12 = 6 := by omega
  simp only [hq1, hr1, hq2, hr2] at *
  omega

/-! ### CPTA 58 n.º 3 c) and 59 n.º 6: the one-year windows counted from the act -/

/-- Source: Lei 15/2002 [anexo] art. 58 n.º 3 c) (vigor 2019-11-16): late impugnation admitted
"Quando, não tendo ainda decorrido um ano sobre a data da prática do ato ou da sua publicação …, o
atraso deva ser considerado desculpável"; art. 59 n.º 6 (vigor 2015-12-01): the MP's year "conta-se
a partir da data da prática do ato".

Both end at `addMonths act 12`. The ordinary private deadline ends at `addMonths notif 3` (59 n.º
2). These are the nominal ends, before any transfer out of the férias judiciais. -/
def excusableEnd (act : Date) : Date := addMonths act 12

/-- **Finding (58 n.º 3 c) can be empty).** For every valid act/notification dates, if the act is
notified ≥ 277 days after it was practised, the "excusable delay" window (and the MP's own one-year
window) closes no later than the ordinary three-month deadline of the addressee: the safety valve
gives nothing, and the private party outlasts the Ministério Público. -/
theorem excusable_vacuous (act notif : Date) (ha : VDate act) (hn : VDate notif)
    (h : toDays act + 277 ≤ toDays notif) :
    toDays (excusableEnd act) ≤ toDays (addMonths notif 3) := by
  have := addMonths12_bounds act ha; have := addMonths3_ge89 notif hn
  unfold excusableEnd; omega

/-- Conversely, notification within 272 days of the act always leaves a non-empty 58 n.º 3 c)
window beyond the ordinary deadline (between 273 and 276 days it depends on the dates).
Both comparisons are of the raw CC 279 ends, before any 58 n.º 2 transfer out of férias. -/
theorem excusable_effective (act notif : Date) (ha : VDate act) (hn : VDate notif)
    (h : toDays notif ≤ toDays act + 272) :
    toDays (addMonths notif 3) < toDays (excusableEnd act) := by
  have := addMonths12_ge365 act ha; have := addMonths3_bounds notif hn
  unfold excusableEnd; omega

/-! ## 9. CPA art. 168: time limits on administrative annulment -/

/-- Readings of the relation between 168 n.º 1 and n.os 2/4:
`special` — n.os 2/4 replace n.º 1 for constitutive acts;
`cumulative` — n.os 2/4 add a further limit (n.º 4 only lifting n.º 2's one-year cap). -/
inductive Read168 | special | cumulative
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 168 n.º 1, 2, 4 (vigor 1900-01-01): n.º 1 "no prazo de seis
meses, a contar da data do conhecimento … desde que não tenham decorrido cinco anos, a contar da
respetiva emissão"; n.º 2 constitutive acts "só podem ser objeto de anulação administrativa dentro
do prazo de um ano, a contar da data da respetiva emissão"; n.º 4 (fraud etc.) "no prazo de cinco
anos, a contar da data da respetiva emissão". Day numbers: `t` annulment day, `K6` end of the six
months from knowledge, `E1`/`E5` end of one/five years from emission. -/
def annulOK (r : Read168) (constitutive n4 : Bool) (t K6 E1 E5 : Nat) : Bool :=
  if !constitutive then decide (t ≤ K6 ∧ t ≤ E5)
  else match r with
    | .special => if n4 then decide (t ≤ E5) else decide (t ≤ E1)
    | .cumulative => decide (t ≤ K6 ∧ t ≤ E5 ∧ (n4 = true ∨ t ≤ E1))

/-- **Finding.** Under the cumulative reading, constitutive acts are never *less* protected than
non-constitutive ones (n.º 2's purpose). -/
theorem cumulative_protects (n4 : Bool) (t K6 E1 E5 : Nat) :
    annulOK .cumulative true n4 t K6 E1 E5 = true → annulOK .cumulative false n4 t K6 E1 E5 = true := by
  simp [annulOK]; omega

/-- **Finding (incoherence of the `special` reading).** Under it, whenever the organ has known of
the invalidity for more than six months but the act is less than a year old, a constitutive act
can be annulled while an otherwise identical non-constitutive act cannot: the protection of n.º 2
is inverted. The same happens under n.º 4 for every act between `K6` and `E5`
(`special_inverts_n4`). -/
theorem special_inverts (t K6 E1 E5 : Nat) (h1 : K6 < t) (h2 : t ≤ E1) (_h3 : E1 ≤ E5) :
    annulOK .special true false t K6 E1 E5 = true ∧ annulOK .special false false t K6 E1 E5 = false := by
  simp [annulOK]; omega

/-- The n.º 4 half of the `special_inverts` docstring: under the `special` reading, a constitutive
act within n.º 4 can be annulled for every `t` between `K6` and `E5`, when a non-constitutive act
no longer can (here the "inversion" is arguably intended: n.º 4 targets fraud etc.). -/
theorem special_inverts_n4 (t K6 E1 E5 : Nat) (h1 : K6 < t) (h2 : t ≤ E5) :
    annulOK .special true true t K6 E1 E5 = true ∧ annulOK .special false true t K6 E1 E5 = false := by
  simp [annulOK]; omega

/-- Under the cumulative reading, n.º 4 makes a constitutive act exactly as annullable as a
non-constitutive one: it only removes n.º 2's one-year cap. -/
theorem cumulative_n4_eq (t K6 E1 E5 : Nat) :
    annulOK .cumulative true true t K6 E1 E5 = annulOK .cumulative false true t K6 E1 E5 := by
  simp [annulOK]

/-! ## 10. CPA art. 29: quórum -/

/-- Source: DL 4/2015 [anexo] art. 29 n.º 1 (vigor 2020-11-17): "a maioria do número legal dos seus
membros com direito a voto". -/
def quorum1 (n : Nat) : Nat := n / 2 + 1

/-- Source: DL 4/2015 [anexo] art. 29 n.º 3–4 (vigor 2020-11-17): second convocation "desde que
esteja presente um terço dos seus membros"; "Nos órgãos colegiais compostos por três membros, é de
dois o quórum necessário para deliberar, mesmo em segunda convocatória." "Um terço" read as
`3·present ≥ n` (`ceil = true`) or as `present ≥ ⌊n/3⌋` (`ceil = false`). -/
def quorum2 (ceil : Bool) (n : Nat) : Nat :=
  if n = 3 then 2 else if ceil then (n + 2) / 3 else n / 3

/-- The second-call quorum never exceeds the first-call one. -/
theorem quorum2_le (c : Bool) (n : Nat) : quorum2 c n ≤ quorum1 n := by
  unfold quorum2 quorum1; cases c <;> simp <;> split <;> omega

/-- **Finding.** n.º 4 only closes the 3-member gap: under the natural (ceiling) reading, a single
member can still deliberate alone in second convocation in a 2-member organ; under the floor
reading also in 4- and 5-member organs (and, absurdly, *no* member is needed for n ≤ 2). -/
theorem single_member_ceil (n : Nat) (hn : 1 ≤ n) : quorum2 true n ≤ 1 ↔ n ≤ 2 := by
  unfold quorum2; simp; split <;> omega

theorem single_member_floor (n : Nat) (hn : 1 ≤ n) : quorum2 false n ≤ 1 ↔ n ≤ 5 ∧ n ≠ 3 := by
  unfold quorum2; simp; split <;> omega

theorem floor_zero (n : Nat) : quorum2 false n = 0 ↔ n ≤ 2 := by
  unfold quorum2; simp; split <;> omega


/-! ## 11. Concrete checks (2026-12-09 is a Wednesday) -/

-- 113 n.º 1: a letter registered on Friday 2026-12-11 is deemed received Wednesday 16 Dec under
-- the literal reading, Monday 14 Dec under the calendar reading.
example : ofDays (notifRegU (toDays ⟨2026, 12, 11⟩)) = ⟨2026, 12, 16⟩ := by decide +kernel
example : ofDays (notifRegC (toDays ⟨2026, 12, 11⟩)) = ⟨2026, 12, 14⟩ := by decide +kernel
-- 128: a request entered on 2026-12-09 must be decided by 2027-03-03 (60 días úteis, no holidays).
set_option maxRecDepth 100000 in
example : ofDays (decisionDeadline (toDays ⟨2026, 12, 9⟩)) = ⟨2027, 3, 3⟩ := by decide +kernel
-- 87 d) cliff with "six months" = 182 days: 182 days end 2027-08-20, 183 days end 2027-06-10.
set_option maxRecDepth 100000 in
example : ofDays (cpaEnd 182 (toDays ⟨2026, 12, 9⟩) 182) = ⟨2027, 8, 20⟩ := by decide +kernel
example : ofDays (cpaEnd 182 (toDays ⟨2026, 12, 9⟩) 183) = ⟨2027, 6, 10⟩ := by decide +kernel
-- CPTA 58 n.º 2: notified 16 April 2027 → deadline 1 September 2027 (a Wednesday).
example : ofDays (transfer58 0 (addMonths ⟨2027, 4, 16⟩ 3)) = ⟨2027, 9, 1⟩ := by decide +kernel
example : ofDays (transfer58 0 (addMonths ⟨2027, 5, 31⟩ 3)) = ⟨2027, 9, 1⟩ := by decide +kernel
-- 168 under the `special` reading (days from emission): known at day 0, annulled at day 300.
example : annulOK .special true false 300 181 365 1826 = true ∧
    annulOK .special false false 300 181 365 1826 = false := by decide

end Law.Processo.Administrativo
