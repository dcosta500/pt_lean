import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Código Civil (DL 47344/1966, anexo): empreitada, rendas, posse, acessão, águas, compropriedade

## Articles formalized
Empreitada: 1224 (lapse of the owner's rights), 1225 (long-lasting immovables), 1226 (recourse against subcontractors).
Rendas: 1235 (termination), 1236 (redemption), 1239 (form). Posse: 1267 (loss), 1278 (maintenance and restitution).
Ocupação e acessão: 1323 (lost animals and things), 1324 (treasure), 1329 (avulsion), 1337 (specification in bad
faith), 1343 (building over the boundary). Propriedade de imóveis: 1358 (ditches), 1366 (trees), 1379 (sanctions for
splitting farmland). Águas: 1386, 1392, 1400, 1402. Compropriedade: 1407, 1412. Propriedade horizontal: 1419.
Articles 1220, 1282 and 1357 are also encoded, because the rules above need them.
Article 1276 is in the triage file.

## Modelling choices and readings
* Dates are `Law.Date`. Periods in months and years end on the corresponding day (`Law.Prazos.addMonths`, CC 279 c)) and
  an act on the last day is in time. Periods in days end on the n-th day after the trigger. The
  causes that prevent lapse (CC 331) are not applied here.
* The end of the period to sue (CC 1282 and 1379 n.º 4) passes from a Sunday, a holiday or the
  judicial holidays (CC 279 e) and 296, `ateFimEmJuizo`). The other reading: the application may be
  filed during the judicial holidays, so they are not equated to Sundays.
* The ends of CC 1220, 1224, 1225 n.ºs 2-3 and 1226 are for an act, and pass from a Sunday or
  holiday (CC 279 e) and 296). The report of a defect, its communication to a subcontractor, and a
  right claimed from the other party, are not
  acts in court, so the judicial holidays do not move them; an action in court passes from them too
  (`emJuizo`, `fimDoExercicio`). The other reading: these ends do not move. The five years and the
  agreed guarantee of CC 1225 n.º 1 are durations and do not pass. The other periods are nominal.
* CC 1224: the two-year limit counted from delivery ("em nenhum caso") is applied to n.º 1 as well as to n.º 2. A thing
  accepted without reserve with knowledge of the defects gives no right (CC 1219), so no period starts.
* CC 1225 n.º 1: the five years and the agreed guarantee are joined by "ou", so either one is enough.
  `garantia_leituras` gives the cases where the reading "the agreed period replaces the five years" differs.
* CC 1225 n.º 2 does not say when the year for the denúncia starts. It is counted from knowledge of the defect, as in
  CC 1220; the date is an input.
* CC 1235: "prestações correspondentes a dois anos" is the sum of the periods covered by the instalments in mora.
* CC 1236 n.º 2: the text does not say what happens to a stipulation above twenty years. Both readings (reduced to
  twenty years, or without effect) are encoded; `remicao_leituras` gives the cases where they differ.
* CC 1267 n.º 2: if the new possession was both hidden and violent, both events must have happened before it counts.
* CC 1278 n.º 3 says "na falta de título, a mais antiga" and does not mention two titled possessions. `melhorPosse` then
  goes on to seniority; `melhorPosseLiteral` gives no answer (`melhorPosse_leituras`). The date on which the possession
  must be more than one year old is also not stated and is an input.
* CC 1324 n.º 3: the loss is "sem exclusão dos que lhe possam caber como proprietário", so a finder who is also the owner
  of the place loses that half too (`achadorEProprietarioDoLugar`). The rights it takes away arise only if the owner cannot be determined, so the case "fizer seu o achado …
  sabendo quem é o dono" has an effect only if the finder learned who the owner was after the find. `quinhoes1324` gives
  no shares when the owner can be determined.
* CC 1337: the increase is compared with the value of the thing before the work.
* CC 1379 n.º 2 covers every split under 1377 c), which includes "rectificação de estremas", where no construction is
  planned. Read literally, such a split becomes voidable after three years. `sancao1379` takes the purpose as an input
  and applies n.º 2 only to splits for construction; `estremas_leituras` shows the difference. The start of the three
  years is not stated; the date of the act is used.
* CC 1402: summer use ends when 1 October begins. If 1 October were included, it would belong to both the summer and the
  winter use, and it is the only such day (`estival_leituras`).
* CC 1412: a convention with no term, or with a longer one, binds for five years.

## Findings
* CC 1324 n.º 2 sends the finder of a treasure to announce it "nos termos do n.º 1 do artigo anterior". Since the new
  wording of CC 1323 (Lei 8/2017, in force 2017-05-01) the duty to announce is in n.º 2; n.º 1 now covers only the finder
  who knows the owner, which is not the case of CC 1324 n.º 1 (`remissao_1324_sem_objeto`).
* CC 1267 n.º 2 and CC 1282: when a public dispossession is kept up by violence, the old possessor keeps the possession
  until one year after the violence ends, but his action for restitution lapses one year after the dispossession
  (`posse_sem_acao`). Without violence he can sue for as long as he has the possession
  (`com_posse_pode_agir`). Depends on
  reading "facto … do esbulho" in CC 1282 as the moment of the taking.
* CC 1225 n.º 3 extends the longer periods only to the elimination of defects. Price reduction and termination, which
  CC 1222 allows when the defects are not eliminated, stay under the two-year limit of CC 1224 n.º 2
  (`reducao_resolucao_caducam`, `imovel_lacuna`). Depends on not extending CC 1225 to them by analogy.

## Left out
The way to announce a find (CC 1323 n.º 2 "modo mais conveniente"), the assessment of damages, the adaptation of CC 985
beyond the majority rule (CC 1407 n.º 1), the equity decision of the court (CC 1407 n.º 2), and the special legislation
that CC 1366 n.º 2, 1239 and 1419 n.º 1 preserve (inputs).
-/

namespace Law.Acts.DL_47344_1966.P003

open Law.Prazos (addMonths ateFimEmJuizo ccEndJuizo passaFim passaFimEmJuizo roll_mono)

/-! ## Dates -/

/-- `n` years after `t`, ending on the corresponding day. -/
def anos (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- The later of two dates. -/
def maisTarde (a b : Date) : Date := if a ≤ b then b else a

/-- `a` happened and was not later than `limite`. -/
def ate (a : Option Date) (limite : Date) : Bool :=
  match a with
  | some d => decide (d ≤ limite)
  | none => false

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem anos_eq (t : Date) (n : Nat) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    anos t n = ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩ := by
  have a : (t.m - 1 + 12 * n) / 12 = n := by omega
  have b : (t.m - 1 + 12 * n) % 12 + 1 = t.m := by omega
  simp only [anos, addMonths, a, b]

theorem valid_bounds (t : Date) (h : t.valid = true) : 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31 := by
  have := daysInMonth_le t.y t.m
  simp [Date.valid] at h; omega

/-- A later trigger never gives an earlier end. -/
theorem anos_mono (a b : Date) (n : Nat) (ha : a.valid = true) (hb : b.valid = true) (h : a ≤ b) :
    anos a n ≤ anos b n := by
  obtain ⟨a1, a2, a3⟩ := valid_bounds a ha
  obtain ⟨b1, b2, b3⟩ := valid_bounds b hb
  rw [anos_eq a n a1 a2, anos_eq b n b1 b2]
  rw [le_iff] at h ⊢
  simp only [Date.key] at h ⊢
  by_cases hy : a.y = b.y
  · by_cases hm : a.m = b.m
    · rw [hy, hm] at h ⊢; omega
    · omega
  · omega

/-- Two successive periods of years never end after a single period of the total length. -/
theorem anos_anos_le (t : Date) (m n : Nat) (h : t.valid = true) : anos (anos t m) n ≤ anos t (m + n) := by
  obtain ⟨h1, h2, _⟩ := valid_bounds t h
  rw [anos_eq t m h1 h2, anos_eq ⟨t.y + m, t.m, min t.d (Date.daysInMonth (t.y + m) t.m)⟩ n h1 h2,
    anos_eq t (m + n) h1 h2, le_iff]
  simp only [Date.key, Nat.add_assoc]
  omega

theorem daysInMonth_ge (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem anos_valid (t : Date) (n : Nat) (h : t.valid = true) : (anos t n).valid = true := by
  obtain ⟨h1, h2, _⟩ := valid_bounds t h
  have g := daysInMonth_ge (t.y + n) t.m
  rw [anos_eq t n h1 h2]
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  omega

/-- Days before 1 March of the year `y`, in the count of `Date.toDays`. -/
def ateMarco (y : Nat) : Nat := 365 * y + y / 4 - y / 100 + y / 400

theorem ateMarco_mono (a b : Nat) (h : a ≤ b) : ateMarco a ≤ ateMarco b := by
  have c : a / 400 ≤ b / 400 := Nat.div_le_div_right h
  have d : b / 100 - a / 100 ≤ b - a := by omega
  unfold ateMarco
  generalize a / 400 = p at *
  generalize b / 400 = q at *
  omega

theorem ateMarco_succ (y : Nat) :
    ateMarco y + 337 + Date.daysInMonth (y + 1) 2 ≤ ateMarco (y + 1) := by
  have h4 : (y + 1) / 4 = y / 4 + (if (y + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have h100 : (y + 1) / 100 = y / 100 + (if (y + 1) % 100 = 0 then 1 else 0) := by split <;> omega
  have h400 : (y + 1) / 400 = y / 400 + (if (y + 1) % 400 = 0 then 1 else 0) := by split <;> omega
  have hs : y / 100 ≤ y / 4 := by omega
  simp only [ateMarco, Date.daysInMonth, Date.isLeap, h4, h100, h400]
  simp only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, bne_iff_ne]
  by_cases a : (y + 1) % 4 = 0 <;> by_cases b : (y + 1) % 100 = 0 <;>
    by_cases c : (y + 1) % 400 = 0 <;> simp [a, b, c] <;> omega

theorem ano_marco (y : Nat) : ateMarco y + 365 ≤ ateMarco (y + 1) := by
  have h := ateMarco_succ y
  have : 28 ≤ Date.daysInMonth (y + 1) 2 := daysInMonth_ge (y + 1) 2
  omega

theorem toDays_eq (y m d : Nat) : (Date.mk y m d).toDays =
    if m ≤ 2 then ateMarco (y - 1) + (153 * (m + 9) + 2) / 5 + (d - 1)
    else ateMarco y + (153 * (m - 3) + 2) / 5 + (d - 1) := by
  unfold Date.toDays ateMarco
  split <;> rfl

theorem mes_seguinte (y m : Nat) (hy : 1 ≤ y) (h1 : 1 ≤ m) (h2 : m ≤ 11) :
    (Date.mk y m 1).toDays + Date.daysInMonth y m ≤ (Date.mk y (m + 1) 1).toDays := by
  have hf := ateMarco_succ (y - 1)
  rw [Nat.sub_add_cancel hy] at hf
  rw [toDays_eq, toDays_eq]
  match m, h1, h2 with
  | 1, _, _ | 3, _, _ | 4, _, _ | 5, _, _ | 6, _, _ | 7, _, _ | 8, _, _ | 9, _, _ | 10, _, _
  | 11, _, _ => simp [Date.daysInMonth]; try omega
  | 2, _, _ => simp; omega

theorem meses_seguintes (y m k : Nat) (hy : 1 ≤ y) (h1 : 1 ≤ m) (h2 : m + 1 + k ≤ 12) :
    (Date.mk y m 1).toDays + Date.daysInMonth y m ≤ (Date.mk y (m + 1 + k) 1).toDays := by
  induction k with
  | zero => exact mes_seguinte y m hy h1 (by omega)
  | succ k ih =>
    exact Nat.le_trans (ih (by omega))
      (Nat.le_trans (Nat.le_add_right _ _) (mes_seguinte y (m + 1 + k) hy (by omega) (by omega)))

theorem toDays_dia (y m d : Nat) (h : 1 ≤ d) :
    (Date.mk y m d).toDays + 1 = (Date.mk y m 1).toDays + d := by
  simp only [Date.toDays]
  omega

/-- The day number follows the order of the dates. -/
theorem toDays_mono (a b : Date) (ha : a.valid = true) (hb : b.valid = true) (hy : 1 ≤ a.y)
    (h : a ≤ b) : a.toDays ≤ b.toDays := by
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at ha hb
  rw [le_iff] at h
  simp only [Date.key] at h hy
  have l := daysInMonth_le y m
  have l' := daysInMonth_le y' m'
  by_cases c : y = y'
  · subst c
    have e := toDays_dia y m d ha.1.2
    have e' := toDays_dia y m' d' hb.1.2
    by_cases c2 : m = m'
    · subst c2; omega
    · have := meses_seguintes y m (m' - (m + 1)) hy ha.1.1.1 (by omega)
      rw [show m + 1 + (m' - (m + 1)) = m' by omega] at this
      omega
  · have g := ateMarco_mono y (y' - 1) (by omega)
    have s1 := ano_marco (y - 1)
    have s2 := ano_marco (y' - 1)
    rw [Nat.sub_add_cancel hy] at s1
    rw [Nat.sub_add_cancel (by omega : 1 ≤ y')] at s2
    rw [toDays_eq, toDays_eq]
    split <;> split <;> omega

/-- An act in court within a period is within any period that ends later. -/
theorem ateFimEmJuizo_mono (a b x : Date) (ha : a.valid = true) (hb : b.valid = true)
    (hy : 1 ≤ a.y) (h : a ≤ b) (hx : ateFimEmJuizo a x = true) : ateFimEmJuizo b x = true := by
  simp only [ateFimEmJuizo, ccEndJuizo, decide_eq_true_eq] at hx ⊢
  exact Nat.le_trans hx (roll_mono _ (Nat.add_le_add_right (toDays_mono a b ha hb hy h) _))

/-! ## CC 1220, 1224 — lapse of the rights of the owner of the works -/

/-- Source: DL 47344/1966 [anexo] art. 1220 n.ºs 1-2 (vigor 1900-01-01); art. 279 e) (vigor
1900-01-01). Defects reported to the contractor within thirty days of their discovery; `denuncia`
is the date of the report or of the contractor's recognition of the defect. -/
def denunciaAtempada1220 (descoberta : Date) (denuncia : Option Date) : Bool :=
  ate denuncia (passaFim (descoberta.addDays 30))

/-- Thirty days from 6 March 2026 end on Easter Sunday, 5 April: a report of Monday is in time. -/
example : [6, 7].map (fun d => denunciaAtempada1220 ⟨2026, 3, 6⟩ (some ⟨2026, 4, d⟩)) =
    [true, false] := by
  decide +kernel

/-- Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). The last day to use a right whose
period ends on `fim`: passed from a Sunday or holiday and, in court (`emJuizo`), also from the
judicial holidays. -/
def fimDoExercicio (emJuizo : Bool) (fim : Date) : Date :=
  if emJuizo then passaFimEmJuizo fim else passaFim fim

/-- What the owner did with the works (the date is that of the refusal or acceptance). -/
inductive Desfecho
  | recusa (em : Date)
  | aceitacaoComReserva (em : Date)
  | aceitacaoSemReserva (em : Date)

/-- Source: DL 47344/1966 [anexo] art. 1224 n.ºs 1-2 (vigor 1900-01-01). Start of the one-year
period: the refusal or the acceptance with reserve; if the defect was unknown and the works were
accepted, the denúncia. `none`: known defect accepted without reserve, or no denúncia of an unknown
one. -/
def inicio1224 (desfecho : Desfecho) (defeitoDesconhecido : Bool)
    (denuncia : Option Date) : Option Date :=
  match desfecho with
  | .recusa d => some d
  | .aceitacaoComReserva d => if defeitoDesconhecido then denuncia else some d
  | .aceitacaoSemReserva _ => if defeitoDesconhecido then denuncia else none

/-- Source: DL 47344/1966 [anexo] art. 1224 n.ºs 1-2 (vigor 1900-01-01). Whether elimination of
defects, price reduction, termination or compensation can still be exercised on `exercicio`: within
one year of the start, never more than two years after delivery (`entrega`, if there was one), and
with a timely denúncia ("sem prejuízo" of CC 1220). -/
def emTempo1224 (emJuizo : Bool) (desfecho : Desfecho) (defeitoDesconhecido : Bool)
    (entrega : Option Date) (descoberta : Date) (denuncia : Option Date)
    (exercicio : Date) : Bool :=
  denunciaAtempada1220 descoberta denuncia &&
  (match inicio1224 desfecho defeitoDesconhecido denuncia with
    | some i => decide (exercicio ≤ fimDoExercicio emJuizo (anos i 1))
    | none => false) &&
  (match entrega with
    | some en => decide (exercicio ≤ fimDoExercicio emJuizo (anos en 2))
    | none => true)

/-- The year from a refusal of 9 August 2025 ends on Sunday, 9 August 2026, in the judicial
holidays: a claim passes to 10 August, an action to 1 September. -/
example : let r : Date := ⟨2025, 8, 9⟩
    [(false, 8, 10), (false, 8, 11), (true, 9, 1), (true, 9, 2)].map (fun x =>
      emTempo1224 x.1 (.recusa r) false none r (some r) ⟨2026, x.2.1, x.2.2⟩) =
    [true, false, true, false] := by
  decide +kernel

/-- Once the two years from delivery have ended nothing can be exercised, whatever the outcome, the
defect or the denúncia. -/
theorem teto_dois_anos (j : Bool) (o : Desfecho) (desc : Bool) (en descoberta e : Date)
    (den : Option Date) (h : fimDoExercicio j (anos en 2) < e) :
    emTempo1224 j o desc (some en) descoberta den e = false := by
  have : ¬ e ≤ fimDoExercicio j (anos en 2) := by
    rw [le_iff]
    rw [lt_iff] at h
    omega
  simp [emTempo1224, this]

/-- So a hidden defect discovered after those two years never gives a right under CC 1224, even if
it is reported at once. -/
theorem defeito_tardio_sem_direito (j : Bool) (o : Desfecho) (en descoberta e : Date)
    (den : Option Date) (h : fimDoExercicio j (anos en 2) < descoberta) (he : descoberta ≤ e) :
    emTempo1224 j o true (some en) descoberta den e = false := by
  apply teto_dois_anos
  rw [lt_iff] at h ⊢
  rw [le_iff] at he
  omega

/-! ## CC 1225 — buildings and other long-lasting immovables -/

/-- Causes listed in CC 1225 n.º 1. -/
inductive Causa1225
  | vicioDoSolo
  | vicioDaConstrucaoModificacaoOuReparacao
  | erroNaExecucao
  | outra
  deriving DecidableEq

/-- Who answers: the contractor (n.º 1) or a seller of the immovable (n.º 4). -/
inductive Responsavel1225
  | empreiteiro
  | vendedor (construiuModificouOuReparou : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1225 n.º 1 (vigor 1995-01-01). The collapse or defect appeared within five years of
delivery, or within the agreed guarantee period (`fimGarantia`, if there is one). -/
def dentroDaGarantia (entrega : Date) (fimGarantia : Option Date) (ocorrencia : Date) : Bool :=
  decide (ocorrencia ≤ anos entrega 5) ||
  (match fimGarantia with
    | some g => decide (ocorrencia ≤ g)
    | none => false)

/-- The other reading of n.º 1: an agreed guarantee period replaces the five years. -/
def dentroDaGarantiaSupletiva (entrega : Date) (fimGarantia : Option Date) (ocorrencia : Date) : Bool :=
  match fimGarantia with
  | some g => decide (ocorrencia ≤ g)
  | none => decide (ocorrencia ≤ anos entrega 5)

/-- The readings differ exactly when the agreed guarantee ended before the event and the five years had not. -/
theorem garantia_leituras (en oc : Date) (fim : Option Date) :
    dentroDaGarantia en fim oc ≠ dentroDaGarantiaSupletiva en fim oc ↔
      ∃ g, fim = some g ∧ g < oc ∧ oc ≤ anos en 5 := by
  cases fim with
  | none => simp [dentroDaGarantia, dentroDaGarantiaSupletiva]
  | some g =>
    by_cases h1 : oc ≤ anos en 5 <;> by_cases h2 : oc ≤ g <;>
      simp [dentroDaGarantia, dentroDaGarantiaSupletiva, h1, h2] <;>
      rw [lt_iff] <;> rw [le_iff] at h2 <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1225 n.ºs 1, 4 (vigor 1995-01-01). Liability for the loss caused to the owner of the
works or to a third-party acquirer: long-lasting immovable, total or partial collapse or defects, a listed cause, and the
event within the period; a seller answers if he built, modified or repaired the immovable. -/
def responde1225 (r : Responsavel1225) (imovelDeLongaDuracao ruinaTotalOuParcial apresentaDefeitos : Bool)
    (causa : Causa1225) (entrega : Date) (fimGarantia : Option Date) (ocorrencia : Date) : Bool :=
  (match r with
    | .empreiteiro => true
    | .vendedor c => c) &&
  imovelDeLongaDuracao && (ruinaTotalOuParcial || apresentaDefeitos) && causa != .outra &&
  dentroDaGarantia entrega fimGarantia ocorrencia

/-- Rights of the owner of the works (CC 1221, 1222, 1223). -/
inductive Direito
  | eliminacao | reducaoDoPreco | resolucao | indemnizacao
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1225 n.ºs 2-3 (vigor 1995-01-01); art. 279 e) (vigor
1900-01-01). The right was used in time: denúncia within one year (of knowledge of the defect) and
claim within the year after the denúncia. Only compensation (n.º 2) and elimination of defects
(n.º 3) have these periods. -/
def emTempo1225 (emJuizo : Bool) (direito : Direito) (conhecimento denuncia pedido : Date) : Bool :=
  (direito == .indemnizacao || direito == .eliminacao) &&
  decide (denuncia ≤ passaFim (anos conhecimento 1)) &&
  decide (pedido ≤ fimDoExercicio emJuizo (anos denuncia 1))

/-- Delivery on 10 January 2020, defect on 10 January 2025, reported a year later: the year to claim
ends on Sunday, 10 January 2027, so a claim of Monday, more than seven years after delivery, is in
time. -/
example : [11, 12].map (fun d =>
    emTempo1225 false .eliminacao ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ ⟨2027, 1, d⟩) = [true, false] ∧
    anos ⟨2020, 1, 10⟩ 7 = ⟨2027, 1, 10⟩ := by
  decide +kernel

/-- Without a longer agreed guarantee, with the defect known on the day it appears and no end
moved by a Sunday or holiday, the last possible day to claim is seven years after delivery. -/
theorem sete_anos_sem_passagem (en oc den ped : Date) (h1 : en.valid = true)
    (h2 : oc.valid = true) (h3 : den.valid = true) (hg : dentroDaGarantia en none oc = true)
    (hd : den ≤ anos oc 1) (hp : ped ≤ anos den 1) : ped ≤ anos en 7 := by
  simp [dentroDaGarantia] at hg
  obtain ⟨o1, o2, o3⟩ := valid_bounds oc h2
  obtain ⟨e1, e2, e3⟩ := valid_bounds en h1
  obtain ⟨n1, n2, n3⟩ := valid_bounds den h3
  rw [anos_eq en 5 e1 e2] at hg
  rw [anos_eq oc 1 o1 o2] at hd
  rw [anos_eq den 1 n1 n2] at hp
  rw [anos_eq en 7 e1 e2]
  rw [le_iff] at *
  simp only [Date.key] at *
  have k1 := daysInMonth_le (den.y + 1) den.m
  have k2 := daysInMonth_le (oc.y + 1) oc.m
  have k3 := daysInMonth_le (en.y + 5) en.m
  have hy : den.y ≤ oc.y + 1 := by omega
  have hy2 : oc.y ≤ en.y + 5 := by omega
  by_cases q : den.y + 1 = en.y + 7
  · have q1 : den.y = oc.y + 1 := by omega
    have q2 : oc.y = en.y + 5 := by omega
    by_cases m1 : den.m = en.m
    · have m2 : oc.m = en.m := by omega
      rw [q, m1] at hp
      omega
    · omega
  · omega

/-- Finding: once the two years from delivery have ended, price reduction and termination are out of
time under both articles, for every date of knowledge, denúncia and claim. -/
theorem reducao_resolucao_caducam (j : Bool) (d : Direito)
    (hd : d = .reducaoDoPreco ∨ d = .resolucao) (o : Desfecho) (desc : Bool)
    (en conhecimento denuncia pedido : Date) (h : fimDoExercicio j (anos en 2) < pedido) :
    emTempo1224 j o desc (some en) conhecimento (some denuncia) pedido = false ∧
    emTempo1225 j d conhecimento denuncia pedido = false := by
  refine ⟨teto_dois_anos j o desc en conhecimento pedido _ h, ?_⟩
  rcases hd with h | h <;> subst h <;> simp [emTempo1225]

/-- Finding, concrete case: building delivered on 2020-01-10, defect found on 2023-03-01 and
reported on 2023-03-10. On 2023-06-01 the owner can claim elimination and compensation, but not the
remedies for a failed elimination. -/
theorem imovel_lacuna (j : Bool) :
    let en : Date := ⟨2020, 1, 10⟩
    let co : Date := ⟨2023, 3, 1⟩
    let de : Date := ⟨2023, 3, 10⟩
    let pe : Date := ⟨2023, 6, 1⟩
    responde1225 .empreiteiro true false true .erroNaExecucao en none co = true ∧
    emTempo1225 j .eliminacao co de pe = true ∧ emTempo1225 j .indemnizacao co de pe = true ∧
    emTempo1225 j .reducaoDoPreco co de pe = false ∧ emTempo1225 j .resolucao co de pe = false ∧
    emTempo1224 j (.aceitacaoSemReserva en) true (some en) co (some de) pe = false := by
  cases j <;> decide +kernel

/-! ## CC 1226 — subcontractors -/

/-- Source: DL 47344/1966 [anexo] art. 1226 (vigor 1900-01-01); art. 279 e) (vigor 1900-01-01).
The contractor keeps his recourse against the subcontractors only if the denúncia was communicated
to them within thirty days of his receiving it. -/
def mantemRegresso1226 (recepcaoDaDenuncia : Date)
    (comunicacaoAoSubempreiteiro : Option Date) : Bool :=
  ate comunicacaoAoSubempreiteiro (passaFim (recepcaoDaDenuncia.addDays 30))

/-- Received on 6 March 2026: the thirtieth day is Easter Sunday, and Monday is in time. -/
example : [6, 7].map (fun d => mantemRegresso1226 ⟨2026, 3, 6⟩ (some ⟨2026, 4, d⟩)) =
    [true, false] := by
  decide +kernel

/-! ## CC 1235, 1236, 1239 — annuities -/

/-- An instalment of the annuity: the number of months it covers and whether the debtor is in mora on it. -/
structure Prestacao where
  meses : Nat
  emMora : Bool

/-- Months of annuity covered by the instalments in mora. -/
def mesesEmMora : List Prestacao → Nat
  | [] => 0
  | p :: ps => (if p.emMora then p.meses else 0) + mesesEmMora ps

/-- Cases of CC 780 n.º 1, to which CC 1235 refers. The second and third require a cause attributable to the debtor
(`por causa imputável ao devedor` governs both); the inputs state the result of that judgment. -/
structure Casos780 where
  insolvente : Bool
  garantiasDiminuidasPorCausaImputavelAoDevedor : Bool
  garantiasPrometidasNaoPrestadas : Bool

/-- Source: DL 47344/1966 [anexo] art. 1235 (vigor 1900-01-01). The beneficiary may terminate: mora on instalments
corresponding to two years, or any of the cases of CC 780. -/
def podeResolver1235 (prestacoes : List Prestacao) (c : Casos780) : Bool :=
  decide (24 ≤ mesesEmMora prestacoes) || c.insolvente || c.garantiasDiminuidasPorCausaImputavelAoDevedor ||
  c.garantiasPrometidasNaoPrestadas

/-- Source: DL 47344/1966 [anexo] art. 1236 n.º 1 (vigor 1900-01-01). `pago` redeems a perpetual annuity of `rendaAnual` at
the legal interest rate `taxa` (milli-percent): the capital whose yearly interest at that rate is the annuity, kept exact
as `pago × taxa ≥ rendaAnual × 100 %`. -/
def remicaoSuficiente (pago rendaAnual : Cents) (taxa : Rate) : Prop := scaled rendaAnual 100000 ≤ scaled pago taxa

/-- Redemption gets dearer when the legal rate falls: what is enough at a lower rate is enough at a higher one. -/
theorem remicao_taxa_menor_mais_cara (pago renda : Cents) (t t' : Rate) (hp : 0 ≤ pago) (h : t ≤ t')
    (hs : remicaoSuficiente pago renda t) : remicaoSuficiente pago renda t' :=
  Int.le_trans hs (Int.mul_le_mul_of_nonneg_left h hp)

/-- Stipulations on the right of redemption. -/
inductive Estipulacao1236
  | nenhuma
  | renuncia
  | naoEmVidaDoPrimeiroBeneficiario
  | naoAntesDe (anos : Nat)

/-- Source: DL 47344/1966 [anexo] art. 1236 n.º 2 (vigor 1900-01-01). Lawful stipulations: the right cannot be waived, but
may be excluded during the life of the first beneficiary or for a period of at most twenty years. -/
def estipulacaoLicita : Estipulacao1236 → Bool
  | .nenhuma => true
  | .renuncia => false
  | .naoEmVidaDoPrimeiroBeneficiario => true
  | .naoAntesDe n => decide (n ≤ 20)

/-- Source: DL 47344/1966 [anexo] art. 1236 n.ºs 1-2 (vigor 1900-01-01). Whether the debtor may redeem on `hoje`: at any
time, except while a stipulation holds. A waiver has no effect. `reduz` chooses what happens to a period above twenty
years, on which the text is silent: cut to twenty years (`true`) or without effect (`false`). -/
def podeRemir (reduz : Bool) (e : Estipulacao1236) (contrato : Date) (primeiroBeneficiarioVivo : Bool) (hoje : Date) :
    Bool :=
  match e with
  | .nenhuma => true
  | .renuncia => true
  | .naoEmVidaDoPrimeiroBeneficiario => !primeiroBeneficiarioVivo
  | .naoAntesDe n =>
    if n ≤ 20 then decide (anos contrato n < hoje) else !reduz || decide (anos contrato 20 < hoje)

/-- The two readings differ only for a stipulated period above twenty years, and only during the first twenty. -/
theorem remicao_leituras (e : Estipulacao1236) (c h : Date) (v : Bool) :
    podeRemir true e c v h ≠ podeRemir false e c v h ↔ ∃ n, e = .naoAntesDe n ∧ 20 < n ∧ h ≤ anos c 20 := by
  cases e with
  | naoAntesDe n =>
    by_cases hn : n ≤ 20
    · simp [podeRemir, hn]
      intro m hm; omega
    · by_cases hh : anos c 20 < h
      · have : ¬ h ≤ anos c 20 := by rw [le_iff]; rw [lt_iff] at hh; omega
        simp [podeRemir, hn, hh, this]
      · have : h ≤ anos c 20 := by rw [le_iff]; rw [lt_iff] at hh; omega
        simp [podeRemir, hn, hh, this]; omega
  | _ => simp [podeRemir]

/-- Forms of a legal act, from the least to the most demanding. -/
inductive Forma
  | verbal | documentoEscrito | documentoParticularAutenticado | escrituraPublica
  deriving DecidableEq

def Forma.grau : Forma → Nat
  | .verbal => 0
  | .documentoEscrito => 1
  | .documentoParticularAutenticado => 2
  | .escrituraPublica => 3

/-- Source: DL 47344/1966 [anexo] art. 1239 (vigor 2008-07-21). Least demanding form that is enough for a life annuity by
the value of the thing or right alienated (cents): written document, or authenticated private document (a public deed also
serves) from 25 000 euros. -/
def formaMinima1239 (valorAlienado : Cents) : Forma :=
  if 2500000 ≤ valorAlienado then .documentoParticularAutenticado else .documentoEscrito

/-- Source: DL 47344/1966 [anexo] art. 1239 (vigor 2008-07-21). The form used is enough: the special rules on the alienation of
the thing or right (`formaDaAlienacao`) always apply as well, and a special law on the form of the annuity (`leiEspecial`)
replaces the form of the article. -/
def formaSuficiente1239 (valorAlienado : Cents) (formaDaAlienacao leiEspecial : Option Forma) (usada : Forma) : Bool :=
  (match leiEspecial with
    | some f => decide (f.grau ≤ usada.grau)
    | none => decide ((formaMinima1239 valorAlienado).grau ≤ usada.grau)) &&
  (match formaDaAlienacao with
    | some f => decide (f.grau ≤ usada.grau)
    | none => true)

/-! ## CC 1267, 1282, 1278 — possession -/

/-- Possession taken by another person against the former possessor. -/
structure NovaPosse where
  inicio : Date
  /-- Taken in secret (otherwise publicly). -/
  oculta : Bool
  /-- When the dispossessed learned of it, if he did. -/
  conhecida : Option Date
  /-- Acquired by violence. -/
  violenta : Bool
  /-- When the violence ended, if it did. -/
  fimDaViolencia : Option Date

/-- Source: DL 47344/1966 [anexo] art. 1267 n.º 2 (vigor 1900-01-01). Date from which the new possession counts: its start if
public, its knowledge by the dispossessed if hidden; if acquired by violence, not before the violence ends. -/
def inicioDaContagem1267 (p : NovaPosse) : Option Date :=
  let base := if p.oculta then p.conhecida else some p.inicio
  if p.violenta then
    match base, p.fimDaViolencia with
    | some b, some f => some (maisTarde b f)
    | _, _ => none
  else base

/-- Source: DL 47344/1966 [anexo] art. 1267 n.º 1 d), n.º 2 (vigor 1900-01-01). The former possessor has lost the possession
to the new possessor, even against his will: the new possession has lasted more than one year. -/
def perdidaParaOutrem (p : NovaPosse) (hoje : Date) : Bool :=
  match inicioDaContagem1267 p with
  | some i => decide (anos i 1 < hoje)
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 1267 n.º 1 a)-d) (vigor 1900-01-01). All the ways of losing possession: abandonment,
material loss or destruction of the thing or its being put out of commerce, transfer, possession by another. -/
def perdePosse (abandono perdaOuDestruicao foraDoComercio cedencia : Bool) (outrem : Option NovaPosse) (hoje : Date) :
    Bool :=
  abandono || perdaOuDestruicao || foraDoComercio || cedencia ||
  (match outrem with
    | some p => perdidaParaOutrem p hoje
    | none => false)

/-- The action for restitution is in time: brought within the year after the dispossession, or after
it became known if it was hidden (no knowledge: the year has not started).
Source: DL 47344/1966 [anexo] art. 1282 (vigor 1900-01-01). -/
def acaoEmTempo1282 (p : NovaPosse) (hoje : Date) : Bool :=
  if p.oculta then
    match p.conhecida with
    | some c => ateFimEmJuizo (anos c 1) hoje
    | none => true
  else ateFimEmJuizo (anos p.inicio 1) hoje

/-- Without violence the former possessor can sue for as long as he still has the possession. He may
sue for a little longer: the end of the year to sue passes, and that of the possession does not. -/
theorem com_posse_pode_agir (p : NovaPosse) (h : Date) (hv : p.violenta = false)
    (hi : p.inicio.valid = true) (hc : ∀ c, p.conhecida = some c → c.valid = true)
    (hh : h.valid = true ∧ 1 ≤ h.y) (h0 : perdidaParaOutrem p h = false) :
    acaoEmTempo1282 p h = true := by
  obtain ⟨i, o, c, v, f⟩ := p
  simp only at hv hi hc
  subst hv
  have key : ∀ a : Date, a.valid = true → ¬ anos a 1 < h → ateFimEmJuizo (anos a 1) h = true := by
    intro a ha q
    rw [lt_iff] at q
    exact Law.Prazos.ateFimEmJuizo_of_le _ _
      (toDays_mono _ _ hh.1 (anos_valid a 1 ha) hh.2 (by rw [le_iff]; omega))
  cases o <;> cases c <;>
    simp_all [acaoEmTempo1282, perdidaParaOutrem, inicioDaContagem1267]

/-- Taken on 5 August 2024: on 1 September 2025 the possession is lost, and the action still in
time. -/
example : let p : NovaPosse := ⟨⟨2024, 8, 5⟩, false, none, false, none⟩
    perdidaParaOutrem p ⟨2025, 9, 1⟩ = true ∧ acaoEmTempo1282 p ⟨2025, 9, 1⟩ = true ∧
    acaoEmTempo1282 p ⟨2025, 9, 2⟩ = false := by decide +kernel

/-- Finding: in a public dispossession kept up by violence until `f`, from the end of the year to
sue, counted from the taking, to one year after the violence ended the former possessor still has
the possession, but his action has lapsed. -/
theorem posse_sem_acao (i f h : Date) (c : Option Date) (hif : i ≤ f)
    (h1 : ateFimEmJuizo (anos i 1) h = false) (h2 : h ≤ anos f 1) :
    let p : NovaPosse := ⟨i, false, c, true, some f⟩
    acaoEmTempo1282 p h = false ∧ perdidaParaOutrem p h = false := by
  have b : ¬ anos f 1 < h := by rw [lt_iff]; rw [le_iff] at h2; omega
  simp [acaoEmTempo1282, perdidaParaOutrem, inicioDaContagem1267, maisTarde, hif, h1, b]

/-- If the violence never ends the possession is never lost this way, yet the action lapses at the
end of the year. -/
theorem violencia_permanente (i h : Date) (c : Option Date)
    (h1 : ateFimEmJuizo (anos i 1) h = false) :
    let p : NovaPosse := ⟨i, false, c, true, none⟩
    acaoEmTempo1282 p h = false ∧ perdidaParaOutrem p h = false := by
  simp [acaoEmTempo1282, perdidaParaOutrem, inicioDaContagem1267, h1]

/-- A possession to be compared under CC 1278 n.º 3. -/
structure Posse where
  titulada : Bool
  inicio : Date
  atual : Bool

/-- Source: DL 47344/1966 [anexo] art. 1278 n.º 3 (vigor 1900-01-01). `a` is a better possession than `b`: the titled one;
if the title does not decide, the older one; if equally old, the current one. -/
def melhorPosse (a b : Posse) : Bool :=
  if a.titulada != b.titulada then a.titulada
  else if a.inicio < b.inicio then true
  else if b.inicio < a.inicio then false
  else a.atual && !b.atual

/-- Strictly literal n.º 3: seniority decides only "na falta de título", so two titled possessions get no answer. -/
def melhorPosseLiteral (a b : Posse) : Option Bool :=
  if a.titulada && b.titulada then none else some (melhorPosse a b)

theorem melhorPosse_leituras (a b : Posse) :
    melhorPosseLiteral a b = none ↔ a.titulada = true ∧ b.titulada = true := by
  unfold melhorPosseLiteral
  cases a.titulada <;> cases b.titulada <;> simp

/-- Two possessions are never each better than the other. -/
theorem melhorPosse_assimetrica (a b : Posse) (h : melhorPosse a b = true) : melhorPosse b a = false := by
  obtain ⟨ta, ia, ca⟩ := a
  obtain ⟨tb, ib, cb⟩ := b
  simp only [melhorPosse, lt_iff] at h ⊢
  by_cases h1 : ia.key < ib.key
  · have h2 : ¬ ib.key < ia.key := by omega
    cases ta <;> cases tb <;> simp_all
  · by_cases h2 : ib.key < ia.key <;> cases ta <;> cases tb <;> cases ca <;> cases cb <;> simp_all <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1278 n.ºs 1-2 (vigor 1900-01-01). The disturbed or dispossessed possessor who goes to
court is maintained or restored while he has not been defeated on the question of title; if his possession is not more than
one year old on `referencia`, only against someone who does not have a better possession. -/
def mantidoOuRestituido (possuidor contra : Posse) (referencia : Date) (convencidoNaTitularidade : Bool) : Bool :=
  !convencidoNaTitularidade &&
  (decide (anos possuidor.inicio 1 < referencia) || !melhorPosse contra possuidor)

/-! ## CC 1323, 1324 — lost things and treasure -/

/-- Duties of a finder. -/
inductive Dever
  | restituirOuAvisarODono | anunciar | avisarAutoridades | recorrerAMeiosDeIdentificacao
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1323 n.º 1 (vigor 2017-05-01). Who knows the owner must return the animal or thing, or
tell him of the find. -/
def deveres1323n1 (conheceODono : Bool) : List Dever :=
  if conheceODono then [.restituirOuAvisarODono] else []

/-- Source: DL 47344/1966 [anexo] art. 1323 n.ºs 2-3 (vigor 2017-05-01). Who does not know the owner must announce the find
and tell the authorities; for an animal, also use, when possible, the identification means available through a vet. -/
def deveres1323n2 (conheceODono ehAnimal identificacaoPossivel : Bool) : List Dever :=
  if conheceODono then []
  else [.anunciar, .avisarAutoridades] ++ (if ehAnimal && identificacaoPossivel then [.recorrerAMeiosDeIdentificacao] else [])

/-- Source: DL 47344/1966 [anexo] art. 1323 n.º 4 (vigor 2017-05-01). The finder becomes the owner: the find was announced and
the owner did not claim it within one year of the announcement or notice (`anuncioOuAviso`). -/
def achadorAdquire (anunciado : Bool) (anuncioOuAviso : Date) (reclamadaPeloDono : Option Date) (hoje : Date) : Bool :=
  anunciado && decide (anos anuncioOuAviso 1 < hoje) && !ate reclamadaPeloDono (anos anuncioOuAviso 1)

/-- Source: DL 47344/1966 [anexo] art. 1323 n.º 5 (vigor 2017-05-01). Due to the finder on return: the loss suffered and the
expenses made. -/
def indemnizacaoAoAchador (prejuizo despesas : Cents) : Cents := prejuizo + despesas

/-- Source: DL 47344/1966 [anexo] art. 1323 n.ºs 6-7 (vigor 2017-05-01). The finder may hold the find: as a guarantee while
the sum of n.º 5 is unpaid, or, for an animal, on a well-founded fear of ill-treatment by its owner. -/
def podeReter (emDivida : Cents) (ehAnimal receioFundadoDeMausTratos : Bool) : Bool :=
  decide (0 < emDivida) || (ehAnimal && receioFundadoDeMausTratos)

/-- Source: DL 47344/1966 [anexo] art. 1323 n.º 6 (vigor 2017-05-01). The finder answers for loss or deterioration only in
case of dolo or gross fault. -/
def achadorResponde (perdaOuDeterioracao dolo culpaGrave : Bool) : Bool := perdaOuDeterioracao && (dolo || culpaGrave)

/-- Finding: CC 1324 n.º 2 orders an announcement "nos termos do n.º 1 do artigo anterior", but n.º 1 never orders an
announcement, and it orders nothing at all from a finder who does not know the owner, the only case of CC 1324 n.º 1. The
duty to announce is in n.º 2. -/
theorem remissao_1324_sem_objeto :
    (∀ conhece, Dever.anunciar ∉ deveres1323n1 conhece) ∧ deveres1323n1 false = [] ∧
    (∀ animal possivel, Dever.anunciar ∈ deveres1323n2 false animal possivel) := by decide

/-- A find that may be a treasure. -/
structure Achado where
  movelDeAlgumValor : Bool
  escondidaOuEnterrada : Bool
  donoDeterminavel : Bool
  data : Date
  anunciou : Bool
  avisouAutoridades : Bool
  /-- Latest date by which the thing was evidently already hidden, if that is evident. -/
  evidentementeEscondidoEm : Option Date
  fezSeuSabendoQuemEODono : Bool
  ocultouDoProprietarioDoLugar : Bool
  /-- The finder is himself the owner of the thing or land where the treasure was hidden. -/
  achadorEProprietarioDoLugar : Bool

/-- Source: DL 47344/1966 [anexo] art. 1324 n.º 2 (vigor 1900-01-01). The finder must announce the find or tell the
authorities, unless it is evident that the treasure was hidden more than twenty years ago. -/
def cumpriuAnuncio1324 (a : Achado) : Bool :=
  a.anunciou || a.avisouAutoridades ||
  (match a.evidentementeEscondidoEm with
    | some e => decide (anos e 20 < a.data)
    | none => false)

/-- Source: DL 47344/1966 [anexo] art. 1324 n.º 3 (vigor 1900-01-01). The finder loses his rights to the State: no
announcement, taking the find or part of it knowing the owner, or hiding it from the owner of the place. -/
def perdeParaOEstado (a : Achado) : Bool :=
  !cumpriuAnuncio1324 a || a.fezSeuSabendoQuemEODono || a.ocultouDoProprietarioDoLugar

/-- Shares of a treasure, in halves. -/
structure Quinhoes where
  achador : Nat
  proprietarioDoLugar : Nat
  estado : Nat
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1324 n.ºs 1, 3 (vigor 1900-01-01). Half to the finder (to the State if he loses it),
half to the owner of the movable or immovable where it was hidden. The loss of n.º 3 is "sem exclusão dos que lhe possam
caber como proprietário": a finder who loses his rights also loses the half he would have as owner of the place, and the
State takes both halves. `none`: not a treasure, or the owner can be determined. -/
def quinhoes1324 (a : Achado) : Option Quinhoes :=
  if a.movelDeAlgumValor && a.escondidaOuEnterrada && !a.donoDeterminavel then
    some (if perdeParaOEstado a then
            (if a.achadorEProprietarioDoLugar then ⟨0, 0, 2⟩ else ⟨0, 1, 1⟩)
          else ⟨1, 1, 0⟩)
  else none

/-- The treasure is always fully shared out, and a finder who owns the place and loses his rights gives the State the whole
treasure. -/
theorem tesouro_repartido (a : Achado) (q : Quinhoes) (h : quinhoes1324 a = some q) :
    q.achador + q.proprietarioDoLugar + q.estado = 2 ∧
    (a.achadorEProprietarioDoLugar = true → perdeParaOEstado a = true → q.estado = 2) := by
  unfold quinhoes1324 at h
  split at h
  · split at h
    · rename_i hp
      split at h <;> (injection h with h; subst h; simp [hp]) <;> simp_all
    · injection h with h; subst h; simp_all
  · simp at h

/-! ## CC 1329, 1337, 1343 — accession -/

/-- A judicial notice to remove: when it was served and the last day of the period fixed by the court. -/
structure Notificacao where
  data : Date
  fimDoPrazo : Date

/-- Source: DL 47344/1966 [anexo] art. 1329 n.º 1 (vigor 1900-01-01). Last day for the owner of plants, objects or a known
portion of land carried onto another's land by a violent natural current: six months, or the period fixed by the court if he
was notified before those six months ended. -/
def limite1329 (arrojo : Date) (notificacao : Option Notificacao) : Date :=
  match notificacao with
  | some n => if n.data ≤ addMonths arrojo 6 then n.fimDoPrazo else addMonths arrojo 6
  | none => addMonths arrojo 6

/-- Source: DL 47344/1966 [anexo] art. 1329 n.º 1 (vigor 1900-01-01). The owner may still demand delivery. -/
def podeExigirEntrega (arrojo : Date) (notificacao : Option Notificacao) (hoje : Date) : Bool :=
  decide (hoje ≤ limite1329 arrojo notificacao)

/-- Source: DL 47344/1966 [anexo] art. 1329 n.º 2 (vigor 1900-01-01). If the things are not removed in time, the rule on
alluvion (CC 1328) applies: they belong to the owner of the land where they came to rest. -/
def ficaParaODonoDoPredio (arrojo : Date) (notificacao : Option Notificacao) (remocao : Option Date) : Bool :=
  !ate remocao (limite1329 arrojo notificacao)

/-- Source: DL 47344/1966 [anexo] art. 1337 (vigor 1900-01-01). Three times what the owner must pay back to a bad-faith
specifier, for a thing worth `valorDaCoisa` and an increase of `aumento`: nothing up to one third of that value, above it
the excess over the third. -/
def reposicao1337x3 (valorDaCoisa aumento : Cents) : Int :=
  if 3 * aumento ≤ valorDaCoisa then 0 else 3 * aumento - valorDaCoisa

/-- Source: DL 47344/1966 [anexo] art. 1337 (vigor 1900-01-01). Three times the owner's final position: the thing returned as
it is, plus compensation for the damage, less what he pays back. -/
def posicaoDoDono1337x3 (valorDaCoisa aumento danos : Cents) : Int :=
  3 * (valorDaCoisa + aumento) + 3 * danos - reposicao1337x3 valorDaCoisa aumento

/-- There is no jump at the third: the owner keeps the increase up to one third of the original value and no more. -/
theorem dono_ganha_ate_um_terco (v a danos : Cents) :
    posicaoDoDono1337x3 v a danos = 3 * v + 3 * danos + min (3 * a) v := by
  simp only [posicaoDoDono1337x3, reposicao1337x3, Int.min_def]
  split <;> simp only [Cents] at * <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1343 n.ºs 1-2 (vigor 1900-01-01). The builder may acquire the occupied strip (n.º 1) or
a third party's real right over it (n.º 2): building on his own land, strip occupied in good faith, three months gone since
the occupation began, and no opposition by the holder in that time. -/
def podeAdquirir1343 (construcaoEmTerrenoProprio boaFe : Bool) (inicioDaOcupacao : Date) (oposicao : Option Date)
    (hoje : Date) : Bool :=
  construcaoEmTerrenoProprio && boaFe && decide (addMonths inicioDaOcupacao 3 < hoje) &&
  !ate oposicao (addMonths inicioDaOcupacao 3)

/-- Source: DL 47344/1966 [anexo] art. 1343 n.ºs 1-2 (vigor 1900-01-01). Price: value of the land (or of the real right) plus
the loss caused, which includes any depreciation of the remaining land. -/
def preco1343 (valorDoTerreno depreciacaoDoRestante outroPrejuizo : Cents) : Cents :=
  valorDoTerreno + depreciacaoDoRestante + outroPrejuizo

/-! ## CC 1357, 1358, 1366, 1379 — neighbours and farmland -/

/-- A boundary work between two properties. -/
inductive Obra1358
  /-- Vala or regueira, with the width of its external mota (0 if none) and its depth, in the same unit. -/
  | valaOuRegueira (larguraDaMota profundidade : Nat)
  /-- Valado, with or without an external regueira or alcorca. -/
  | valado (regueiraOuAlcorcaExterior : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1357 (vigor 1900-01-01). The conditions for the work: an external mota as wide as the
ditch is deep and respect for CC 1348 (`cumpre1348`), or an external regueira or alcorca; local custom may differ. -/
def cumpre1357 (usoDaTerraEmContrario cumpre1348 : Bool) : Obra1358 → Bool
  | .valaOuRegueira l p => usoDaTerraEmContrario || (decide (p ≤ l) && cumpre1348)
  | .valado r => usoDaTerraEmContrario || r

inductive Lado
  | a | b
  deriving DecidableEq

inductive Presuncao
  | comum
  | doProprietario (l : Lado)
  /-- This article gives no presumption. -/
  | nenhuma
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1358 n.º 2 (vigor 1900-01-01). Side on which the earth from digging or cleaning a vala
or regueira without external mota has been thrown, on that side only, for more than one year. -/
def sinalDaTerra (obra : Obra1358) (terraSoDeUmLado : Option (Lado × Date)) (hoje : Date) : Option Lado :=
  match obra, terraSoDeUmLado with
  | .valaOuRegueira 0 _, some (l, desde) => if anos desde 1 < hoje then some l else none
  | _, _ => none

/-- Source: DL 47344/1966 [anexo] art. 1358 n.ºs 1-2 (vigor 1900-01-01). Between properties of different owners, a work that
lacks the conditions of CC 1357 is presumed common, unless there is a sign to the contrary; the sign of n.º 2 gives it to
the owner on whose side the earth lies. -/
def presuncao1358 (donosDiversos usoDaTerraEmContrario cumpre1348 outroSinalEmContrario : Bool) (obra : Obra1358)
    (terraSoDeUmLado : Option (Lado × Date)) (hoje : Date) : Presuncao :=
  if !donosDiversos then .nenhuma
  else match sinalDaTerra obra terraSoDeUmLado hoje with
    | some l => .doProprietario l
    | none =>
      if cumpre1357 usoDaTerraEmContrario cumpre1348 obra || outroSinalEmContrario then .nenhuma else .comum

/-- Source: DL 47344/1966 [anexo] art. 1366 n.ºs 1-2 (vigor 1900-01-01). Trees and shrubs may be planted up to the dividing
line (`distancia`: signed distance inside one's own land), unless a special law restricts it. -/
def plantacaoLicita (distancia : Int) (proibidaPorLeiEspecial : Bool) : Bool :=
  decide (0 ≤ distancia) && !proibidaPorLeiEspecial

/-- Source: DL 47344/1966 [anexo] art. 1366 n.º 1 (vigor 1900-01-01). The neighbour may pull up and cut the roots that entered
his land and the trunk or branches that hang over it, if they are still there when three days have passed since the owner of
the tree was asked, in or out of court, to do it. -/
def vizinhoPodeCortar (raizesNoTerreno troncoOuRamosSobreOTerreno : Bool) (pedidoAoDonoDaArvore : Option Date)
    (hoje : Date) : Bool :=
  (raizesNoTerreno || troncoOuRamosSobreOTerreno) &&
  (match pedidoAoDonoDaArvore with
    | some r => decide (r.addDays 3 < hoje)
    | none => false)

/-- Why a split under CC 1377 c) was allowed. -/
inductive Fim1377c
  | construcao | rectificacaoDeEstremas
  deriving DecidableEq

/-- A split or exchange of farmland. -/
structure AtoRustico where
  data : Date
  contrario1376ou1378 : Bool
  /-- Split made under CC 1377 c), with its purpose. -/
  aoAbrigo1377c : Option Fim1377c
  inicioDaConstrucao : Option Date

inductive Sancao
  | nulo | anulavel | nenhuma
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1379 n.º 2 (vigor 2015-09-26). Last day to start the construction. -/
def fimDoPrazoDeConstrucao (a : AtoRustico) : Date := anos a.data 3

/-- Source: DL 47344/1966 [anexo] art. 1379 n.ºs 1-2 (vigor 2015-09-26). Void if contrary to CC 1376 or 1378; voidable if made
under CC 1377 c) for construction and the construction did not start within three years. -/
def sancao1379 (a : AtoRustico) (hoje : Date) : Sancao :=
  if a.contrario1376ou1378 then .nulo
  else if a.aoAbrigo1377c = some .construcao ∧ fimDoPrazoDeConstrucao a < hoje ∧
      ate a.inicioDaConstrucao (fimDoPrazoDeConstrucao a) = false then .anulavel
  else .nenhuma

/-- Literal n.ºs 1-2: every split under CC 1377 c) is voidable without construction, whatever its purpose. -/
def sancao1379Literal (a : AtoRustico) (hoje : Date) : Sancao :=
  if a.contrario1376ou1378 then .nulo
  else if a.aoAbrigo1377c.isSome ∧ fimDoPrazoDeConstrucao a < hoje ∧
      ate a.inicioDaConstrucao (fimDoPrazoDeConstrucao a) = false then .anulavel
  else .nenhuma

/-- The readings differ only for boundary corrections, after three years with no construction. -/
theorem estremas_leituras (a : AtoRustico) (h : Date) (hne : sancao1379 a h ≠ sancao1379Literal a h) :
    a.aoAbrigo1377c = some .rectificacaoDeEstremas ∧ fimDoPrazoDeConstrucao a < h ∧
    sancao1379 a h = .nenhuma ∧ sancao1379Literal a h = .anulavel := by
  obtain ⟨d, c, f, i⟩ := a
  cases c
  · cases f with
    | none => simp [sancao1379, sancao1379Literal] at hne
    | some g =>
      cases g
      · simp [sancao1379, sancao1379Literal] at hne
      · simp [sancao1379, sancao1379Literal] at hne ⊢
        exact ⟨hne.1, hne.2⟩
  · simp [sancao1379, sancao1379Literal] at hne

/-- Source: DL 47344/1966 [anexo] art. 1379 n.º 3 (vigor 2015-09-26). Who may bring the action for annulment: the Ministério
Público or any owner with the right of preference of CC 1380. -/
def legitimidade1379 (ministerioPublico proprietarioComPreferencia1380 : Bool) : Bool :=
  ministerioPublico || proprietarioComPreferencia1380

/-- Source: DL 47344/1966 [anexo] art. 1379 n.ºs 2-4 (vigor 2015-09-26). The action for annulment can be brought on `hoje`:
voidable act, standing, and no more than three years since the end of the period to build. -/
def acaoDeAnulacaoProcede (a : AtoRustico) (ministerioPublico proprietarioComPreferencia1380 : Bool) (hoje : Date) :
    Bool :=
  decide (sancao1379 a hoje = .anulavel) && legitimidade1379 ministerioPublico proprietarioComPreferencia1380 &&
  ateFimEmJuizo (anos (fimDoPrazoDeConstrucao a) 3) hoje

/-- Six years after the act, once that end has passed to a day on which the court is open, the split
can no longer be annulled, even if nothing was ever built. -/
theorem anulacao_seis_anos (a : AtoRustico) (mp pr : Bool) (h : Date) (hv : a.data.valid = true)
    (hh : ateFimEmJuizo (anos a.data 6) h = false) : acaoDeAnulacaoProcede a mp pr h = false := by
  have q : ateFimEmJuizo (anos (anos a.data 3) 3) h = false := by
    cases e : ateFimEmJuizo (anos (anos a.data 3) 3) h
    · rfl
    · have := ateFimEmJuizo_mono _ (anos a.data 6) h (anos_valid _ 3 (anos_valid _ 3 hv))
        (anos_valid _ 6 hv) (by simp only [anos, addMonths]; omega) (anos_anos_le a.data 3 3 hv) e
      rw [this] at hh
      exact hh
  simp [acaoDeAnulacaoProcede, fimDoPrazoDeConstrucao, q]

/-- A split of 1 August 2019 with no construction: the action ends on 1 September 2025, after the
judicial holidays. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (acaoDeAnulacaoProcede
    ⟨⟨2019, 8, 1⟩, false, some .construcao, none⟩ true false) = [true, false] := by decide +kernel

/-! ## CC 1386, 1392, 1400, 1402 — waters -/

/-- Waters by the cases of CC 1386 n.º 1. -/
inductive Agua
  /-- a) spring in, or rain fallen on, private property: whether it crossed, abandoned, the limits of that property or of
  the one its owner led it to; and, if so, whether it runs through private properties and is used up before reaching the
  sea or other public water. -/
  | nascenteOuPluvial (transposAbandonada correPorPrediosParticulares consumidaAntesDeAguaPublica : Bool)
  /-- b) -/
  | subterraneaEmPredioParticular
  /-- c) -/
  | lagoOuLagoa (dentroDeUmPredioParticular alimentadoPorCorrentePublica : Bool)
  /-- d) originally public water that entered private hands by preocupação, royal gift or concession. -/
  | originariamentePublica (porPreocupacaoDoacaoRegiaOuConcessao : Bool) (entrada : Date)
  /-- e) -/
  | publicaConcedida (perpetuamente paraRegasOuMelhoramentosAgricolas : Bool)
  /-- f) -/
  | subterraneaEmTerrenoPublico (exploradaMedianteLicenca paraRegasOuMelhoramentosAgricolas : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1386 n.º 1 a)-f) (vigor 1900-01-01). Whether a water is private. -/
def particular : Agua → Bool
  | .nascenteOuPluvial t c u => !t || (c && u)
  | .subterraneaEmPredioParticular => true
  | .lagoOuLagoa d p => d && !p
  | .originariamentePublica titulo e => titulo && decide (e ≤ ⟨1868, 3, 21⟩)
  | .publicaConcedida p r => p && r
  | .subterraneaEmTerrenoPublico l r => l && r

/-- Source: DL 47344/1966 [anexo] art. 1386 n.º 2 (vigor 1900-01-01). Flow to which there is a right in the cases of alíneas d),
e) and f): the fixed volume, or, if none was fixed, only the flow needed for the purpose. `none`: n.º 2 does not apply. -/
def caudalDevido (a : Agua) (volumeFixado : Option Nat) (caudalNecessario : Nat) : Option Nat :=
  if particular a then
    match a with
    | .originariamentePublica _ _ | .publicaConcedida _ _ | .subterraneaEmTerrenoPublico _ _ =>
      some (volumeFixado.getD caudalNecessario)
    | _ => none
  else none

inductive Povoado
  | povoacao | casal

inductive Pagador
  | juntaDeFreguesia | donoDoCasal
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1392 n.º 1 (vigor 1900-01-01). The owner of a spring may not change its usual course if
the inhabitants of a povoação or casal have drawn on it, or on its run-off, for domestic use for more than five years. -/
def proibidoMudarCurso (abastecimentoDesde : Option Date) (paraGastosDomesticos : Bool) (hoje : Date) : Bool :=
  match abastecimentoDesde with
  | some d => paraGastosDomesticos && decide (anos d 5 < hoje)
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 1392 n.º 2 (vigor 1900-01-01). Who compensates the bound owner: nobody if the
inhabitants acquired the use by just title; otherwise the parish council for a povoação, the owner of the casal for a
casal. -/
def indemnizaProprietario (p : Povoado) (abastecimentoDesde : Option Date) (paraGastosDomesticos usoPorTituloJusto : Bool)
    (hoje : Date) : Option Pagador :=
  if proibidoMudarCurso abastecimentoDesde paraGastosDomesticos hoje && !usoPorTituloJusto then
    some (match p with
      | .povoacao => .juntaDeFreguesia
      | .casal => .donoDoCasal)
  else none

/-- Source: DL 47344/1966 [anexo] art. 1400 n.ºs 1-2 (vigor 1900-01-01). Waters used in common stay divided as they are, with no
new division: a custom followed for more than twenty years divides them or submits them to a stable and normal distribution.
It binds all co-users, whether or not they own the water. -/
def mantemDivisaoCostumeira (fruidasEmComum divididasOuRegimeEstavelENormal : Bool) (costumeDesde hoje : Date) : Bool :=
  fruidasEmComum && divididasOuRegimeEstavelENormal && decide (anos costumeDesde 20 < hoje)

/-- Source: DL 47344/1966 [anexo] art. 1400 n.º 2 (vigor 1900-01-01). The owner may at any time divert or reclaim water used by
someone who neither has nor acquired a right to it, whatever the custom. -/
def proprietarioPodeReivindicar (utenteTemDireito utenteAdquiriuDireito : Bool) : Bool :=
  !(utenteTemDireito || utenteAdquiriuDireito)

/-- Uses of water named in titles (CC 1402). A day is a `Date.toDays` number; `semanal s` is the turn that begins on
day `s`, and `diario d` the turn of day `d`. -/
inductive Uso
  | continuo
  | diario (d : Nat)
  | diurno
  | nocturno
  | semanal (s : Nat)
  | estival
  | hibernal

/-- Sunrise and sunset of each day, in minutes after midnight. -/
structure Sol where
  nascer : Nat → Nat
  por : Nat → Nat

/-- Summer use on a calendar day: from 1 April until 1 October begins. -/
def diaEstival (t : Date) : Bool := decide (401 ≤ t.m * 100 + t.d) && decide (t.m * 100 + t.d < 1001)

/-- The same if 1 October is itself included. -/
def diaEstivalInclusivo (t : Date) : Bool := decide (401 ≤ t.m * 100 + t.d) && decide (t.m * 100 + t.d ≤ 1001)

/-- Winter use on a calendar day: the other months, October to March. -/
def diaHibernal (t : Date) : Bool := decide (t.m < 4) || decide (10 ≤ t.m)

/-- Source: DL 47344/1966 [anexo] art. 1402 (vigor 1900-01-01). Whether minute `m` of day `d` is inside a use named in a title:
every instant (continuous); 24 hours from midnight (daily); sunrise to sunset or the reverse (day, night); Sunday noon to
noon of the next Sunday (weekly); 1 April to 1 October (summer); the other months (winter). If the title means something
else, that meaning (`outroSentido`) prevails. -/
def dentroDoUso (outroSentido : Option (Nat → Nat → Bool)) (sol : Sol) (u : Uso) (d m : Nat) : Bool :=
  match outroSentido with
  | some f => f d m
  | none =>
    match u with
    | .continuo => true
    | .diario d0 => d == d0
    | .diurno => decide (sol.nascer d ≤ m) && decide (m < sol.por d)
    | .nocturno => decide (m < sol.nascer d) || decide (sol.por d ≤ m)
    | .semanal s => s % 7 == 4 && decide (s * 1440 + 720 ≤ d * 1440 + m) && decide (d * 1440 + m < (s + 7) * 1440 + 720)
    | .estival => diaEstival (Date.ofDays d)
    | .hibernal => diaHibernal (Date.ofDays d)

/-- `s % 7 = 4` above means that day `s` is a Sunday. -/
theorem domingo_iff (t : Date) : t.weekday = 6 ↔ t.toDays % 7 = 4 := by
  unfold Date.weekday; omega

/-- Two different weekly turns never overlap. -/
theorem semanas_disjuntas (sol : Sol) (s s' d m : Nat) (h : dentroDoUso none sol (.semanal s) d m = true)
    (h' : dentroDoUso none sol (.semanal s') d m = true) : s = s' := by
  simp [dentroDoUso] at h h'; omega

/-- With the summer use ending when 1 October begins, summer and winter share out the year with no gap or overlap; if
1 October were included, it would be the only day in both. -/
theorem estival_leituras (t : Date) (h : t.valid = true) :
    diaHibernal t = !diaEstival t ∧
    ((diaEstivalInclusivo t = true ∧ diaHibernal t = true) ↔ t.m = 10 ∧ t.d = 1) := by
  obtain ⟨_, _, h3⟩ := valid_bounds t h
  have h4 : 1 ≤ t.d := by simp [Date.valid] at h; omega
  constructor
  · rw [Bool.eq_iff_iff]; simp [diaHibernal, diaEstival]; omega
  · simp [diaHibernal, diaEstivalInclusivo]; omega

/-! ## CC 1407, 1412 — co-ownership -/

/-- One side of a vote among co-owners: how many they are and the value of their quotas. -/
structure LadoVoto where
  consortes : Nat
  valor : Nat

/-- Source: DL 47344/1966 [anexo] art. 1407 n.º 1 (vigor 1900-01-01). Legal majority of the co-owners: more than half of them
(CC 985 n.º 4, unless otherwise agreed), who also represent at least half of the total value of the quotas. -/
def maioriaLegal (totalConsortes valorTotal : Nat) (l : LadoVoto) : Bool :=
  decide (totalConsortes < 2 * l.consortes) && decide (valorTotal ≤ 2 * l.valor)

/-- Source: DL 47344/1966 [anexo] art. 1407 n.º 2 (vigor 1900-01-01). Any co-owner may go to court when no legal majority is
formed, for or against. -/
def podeRecorrerAoTribunal (totalConsortes valorTotal : Nat) (aFavor contra : LadoVoto) : Bool :=
  !maioriaLegal totalConsortes valorTotal aFavor && !maioriaLegal totalConsortes valorTotal contra

/-- Source: DL 47344/1966 [anexo] art. 1407 n.º 3 (vigor 1900-01-01). An act done by a co-owner against the opposition of the
legal majority is voidable, and its author answers for the loss it causes. -/
def anulavelEResponsavel (totalConsortes valorTotal : Nat) (oposicao : LadoVoto) : Bool :=
  maioriaLegal totalConsortes valorTotal oposicao

/-- A co-owner with more than half of the value can neither decide alone nor be outvoted by all the others together: if they
disagree, only the court can decide. -/
theorem quota_maioritaria_impasse (n total q : Nat) (hn : 2 ≤ n) (hq : total < 2 * q) (hle : q ≤ total) :
    podeRecorrerAoTribunal n total ⟨1, q⟩ ⟨n - 1, total - q⟩ = true := by
  have a : ¬ n < 2 * 1 := by omega
  have b : ¬ total ≤ 2 * (total - q) := by omega
  simp [podeRecorrerAoTribunal, maioriaLegal, b]; omega

/-- With exactly half of the value he can be outvoted, as soon as there are three co-owners. -/
theorem metade_exata_vencida (n q : Nat) (hn : 3 ≤ n) : maioriaLegal n (2 * q) ⟨n - 1, 2 * q - q⟩ = true := by
  simp [maioriaLegal]; omega

/-- An agreement to keep the thing undivided: the start of its period and the agreed end, if any. Each renewal is a new one. -/
structure Indivisao where
  inicio : Date
  fim : Option Date
  registada : Bool

/-- Source: DL 47344/1966 [anexo] art. 1412 n.º 2 (vigor 1900-01-01). Last day on which the agreement binds: never more than
five years after the start of its period. -/
def fimDaIndivisao (c : Indivisao) : Date :=
  match c.fim with
  | some f => if f ≤ anos c.inicio 5 then f else anos c.inicio 5
  | none => anos c.inicio 5

/-- Source: DL 47344/1966 [anexo] art. 1412 n.º 3 (vigor 1900-01-01). The agreement counts against this person: always between
the parties; against third parties, only if registered when the thing is immovable or subject to registration. -/
def oponivel (c : Indivisao) (contraTerceiro imovelOuMovelSujeitoARegisto : Bool) : Bool :=
  !contraTerceiro || !imovelOuMovelSujeitoARegisto || c.registada

/-- Source: DL 47344/1966 [anexo] art. 1412 n.ºs 1-3 (vigor 1900-01-01). Division can be demanded on `hoje`, unless one of the
agreements (the first or a renewal) is in its period and counts against the person concerned. -/
def podeExigirDivisao (convencoes : List Indivisao) (contraTerceiro imovelOuMovelSujeitoARegisto : Bool) (hoje : Date) :
    Bool :=
  !convencoes.any fun c =>
    decide (c.inicio ≤ hoje) && decide (hoje ≤ fimDaIndivisao c) && oponivel c contraTerceiro imovelOuMovelSujeitoARegisto

/-- Whatever was agreed, with no agreement or renewal starting in the last five years division can be demanded. -/
theorem divisao_sem_renovacao (cs : List Indivisao) (t r : Bool) (h : Date)
    (hh : ∀ c ∈ cs, anos c.inicio 5 < h) : podeExigirDivisao cs t r h = true := by
  simp only [podeExigirDivisao, Bool.not_eq_true', List.any_eq_false]
  intro c hc
  have h1 := hh c hc
  have h2 : ¬ h ≤ fimDaIndivisao c := by
    rw [lt_iff] at h1
    unfold fimDaIndivisao
    split
    · split
      · rename_i q; rw [le_iff] at q ⊢; omega
      · rw [le_iff]; omega
    · rw [le_iff]; omega
  simp [h2]

/-! ## CC 1419 — changing the constitutive title of horizontal property -/

/-- Source: DL 47344/1966 [anexo] art. 1419 n.º 2 (vigor 2022-04-10). The court may supply the missing agreement: change about
common parts, votes that do not consent (`semConsentir`) below one tenth of the invested capital (`capital`, same unit),
and no change to the conditions of use, the relative value or the purpose of those owners' fractions. -/
def suprivelJudicialmente (quantoAPartesComuns : Bool) (capital semConsentir : Nat)
    (alteraCondicoesDeUso alteraValorRelativo alteraFim : Bool) : Bool :=
  quantoAPartesComuns && decide (10 * semConsentir < capital) &&
  !alteraCondicoesDeUso && !alteraValorRelativo && !alteraFim

/-- Why a change of the title does not need, or already has, the consent it requires. -/
inductive Consenso
  | acordoDeTodos
  /-- Judicial decision in place of the missing agreement, with the facts of n.º 2. -/
  | suprido (quantoAPartesComuns : Bool) (capital semConsentir : Nat)
      (alteraCondicoesDeUso alteraValorRelativo alteraFim : Bool)
  /-- Division of fractions authorised by the title or by the assembly with no opposition (CC 1422-A n.º 3), or a special
  law that allows the change. -/
  | ressalvado1422AOuLeiEspecial
  | falta

/-- Source: DL 47344/1966 [anexo] art. 1419 n.ºs 1-2 (vigor 2022-04-10). The consent needed to change the title exists. -/
def temConsenso : Consenso → Bool
  | .acordoDeTodos => true
  | .suprido p c s u v f => suprivelJudicialmente p c s u v f
  | .ressalvado1422AOuLeiEspecial => true
  | .falta => false

/-- Source: DL 47344/1966 [anexo] art. 1419 n.ºs 1, 4 (vigor 2022-04-10). The change is valid: consent, public deed or
authenticated private document, and fractions that still meet CC 1415 (otherwise the agreement is void). -/
def modificacaoValida (c : Consenso) (forma : Forma) (respeita1415 : Bool) : Bool :=
  temConsenso c && (forma == .escrituraPublica || forma == .documentoParticularAutenticado) && respeita1415

/-- Source: DL 47344/1966 [anexo] art. 1419 n.º 3 (vigor 2022-04-10). The administrator may sign the deed or document for the
condominium if the agreement is in minutes signed by all the owners. -/
def administradorPodeOutorgar (acordoConstaDeAta ataAssinadaPorTodos : Bool) : Bool :=
  acordoConstaDeAta && ataAssinadaPorTodos

/-- Source: DL 47344/1966 [anexo] art. 1419 n.º 4 (vigor 2022-04-10). Who may ask for the nullity for breach of CC 1415 (the
persons of CC 1416 n.º 2): an owner, or the Ministério Público on a report from the public body that approves or inspects the
construction. -/
def podeArguirNulidade (condomino ministerioPublico participacaoDaEntidadePublica : Bool) : Bool :=
  condomino || (ministerioPublico && participacaoDaEntidadePublica)

/-- In a building of `n` equal fractions, the refusal of one owner can be overcome only if there are at least eleven: up to
ten, each owner has a veto over the common parts. -/
theorem veto_ate_dez_fracoes (n v : Nat) (hv : 0 < v) :
    suprivelJudicialmente true (n * v) v false false false = true ↔ 11 ≤ n := by
  simp only [suprivelJudicialmente, Bool.true_and, Bool.not_false, Bool.and_true, decide_eq_true_eq]
  rw [Nat.mul_lt_mul_right hv]; omega

end Law.Acts.DL_47344_1966.P003
