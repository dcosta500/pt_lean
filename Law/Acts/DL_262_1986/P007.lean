import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): sociedades anónimas, bonds, general meeting, board, audit board

## Articles formalized
370 (capital increase by conversion of bonds), 372-B (bonds with warrant); general meeting: 374 (chair), 375 (calling),
376 (annual meeting), 377 (notice and place), 378 (additions to the agenda), 387 (suspension), 389 (special meetings);
conselho de administração: 390 (composition), 391 (designation), 392 (special election rules), 393 (replacement),
394 (judicial appointment), 396 (caução), 397 (dealings with the company), 398 (other activities), 400 (suspension),
401 (supervening incapacity), 403 (removal), 408 (representation), 410 (meetings), 412 (invalid resolutions);
413 (audit board).

## Modelling choices and readings
* Money is in cents; shares and capital are in any common unit (only ratios matter) and percentages are compared by
  cross-multiplication. "Até um terço" is `3 * k ≤ n`, so nothing is rounded.
* Dates are compared by day number. Periods in months or years end on the corresponding day
  (`Law.Prazos.addMonths`); a period of `n` days after day `d` has `d + n` as last day. "Quinze
  dias" (375 n.ºs 4 and 5) is counted as such; the Código Civil, art. 279 d), treats it as two
  weeks, which end one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in
  the exercise time of 372-B n.º 3, in the notice periods of 377 n.º 4 and 378 n.º 3, in the
  durations of 387 n.º 2, 391 n.º 4, 394 n.º 1 and 398 n.º 2, in the time the security of 396
  n.º 4 is kept.
* Both ends of the limitation of 398 n.º 5 (254 n.º 6; `prescrito398`) pass from a Sunday or
  holiday too (Código Civil arts. 279 e) and 296), because the right is claimed by an act. The
  other reading: a prescription is a duration, and its end does not pass.
* 370 n.º 4: the periods of the commercial registry are continuous, and an end on a Saturday passes
  too (Código do Registo Predial, art. 155 n.º 2 and 3, through the Código do Registo Comercial,
  art. 115; `passaFimNoRegisto`).
* An act dated after `hoje` does not exist yet: it is left out before the period is checked. A
  failure exists only after the last day of the period.
* 370 n.º 2: a different periodicity in the conditions counts only if it is not above 12 months; otherwise the legal one.
  n.º 1 and n.º 4: the conditions can only shorten the periods.
* 374 n.º 4: the order is number of shares, then seniority, then age. The text does not break a tie on all three.
* 375 n.º 4: "antes de decorridos 45 dias" includes day 45, as in CSC 168. The 45 days are a
  period for holding the meeting, so their end passes; in the other reading they are a maximum
  interval, which does not. n.º 6: the request counts as not granted when it is refused, when the
  15 days pass without publication, or when the meeting called is outside n.º 4. n.º 7: "nos casos
  previstos no número anterior, se o tribunal julgar procedente o requerimento" governs both the
  expenses of calling and holding and the court costs; the paragraph says nothing of who bears
  them otherwise.
* 377 n.º 1: "nos casos especiais previstos na lei" is read of every body listed after it, not
  only of the court; n.º 7 adds the previous request to the chair.
* 377 n.º 4: the month is counted back from the meeting (`Law.Prazos.mesesAntes`).
* 377 n.º 4: "deve mediar, pelo menos, 21 dias" is read as a meeting on day `d + 21` or later.
* 378 n.º 1: a request may also be made before the notice, so only the end of the 5 days is checked.
* 391 n.º 4: a term of `k` calendar years ends on 31 December of the `k`-th year, the first being that of the designation.
* 393 n.º 3: the four forms are read as successive. "Número suficiente para o conselho poder funcionar" is the quorum
  of 410 n.º 4. During the first 60 days, if co-optation is impossible, what remains is the election of d).
* 396 n.º 1: "critérios da alínea a) do n.º 2 do artigo 413.º" is the whole size test there, with the exclusion of wholly
  dominated companies.
* 397 n.º 5 sets aside n.ºs 2, 3 and 4 but not n.º 1. Taken literally this also removes the extension of n.º 1 to companies in a
  control or group relation (`emprestimo_no_comercio_proprio`).
* 398 n.º 2: the age of the contract is counted from its conclusion to the designation, in whole days. A designation exactly
  one year after the conclusion is in neither branch of the text (`semRegraNoTexto`); this is a boundary of the day count,
  not reported as a finding.
* 392 n.º 7: "nos sistemas previstos nos números anteriores" is not read as bringing the election of n.º 1 under the
  outvoted-minority vote: the list that wins the separate vote of n.º 4 is itself a winning proposal, and n.º 8 pairs n.ºs 6 and
  7. No conflict with n.º 5 is claimed.
* 408 n.º 1: who concluded and who ratified are not added up ("ou por eles ratificados"); in the
  other reading a transaction concluded by some and ratified by the rest binds the company.
* 408 n.º 1: the contract can lower the number of directors needed, not raise it above the majority.
* 410 n.º 7: main reading, majority of the votes of all the directors who are present, represented or vote by letter, so an
  abstention counts against; `leituras410` compares it with a majority of the votes cast. Directors barred by n.º 6
  count for the quorum but not for the vote.
* 412 n.º 1: the year and the limit of three years both pass from a Sunday or holiday, but not the
  judicial holidays: the request goes to the board or the general meeting, not to a court.
* 412 n.º 2: "os prazos referidos no número anterior não se aplicam" lifts only the periods; the
  request of one of those listed in n.º 1 is still needed.
* 412 n.º 3: "desde que esta não verse" is read of the null resolution that is replaced; `leituras412` compares it with the
  reading that also restricts ratification.
* 413 n.º 2 a): "ultrapassem dois" is at least two limits, in each of two consecutive years, not necessarily the same two.

## Findings
* `limites392_literal`: 392 n.º 1, "mais de 20% e de menos de 10%", taken literally excludes nobody.
* `remissao393`: 393 n.ºs 5 and 6 refer to substitutions "nos termos do n.º 1", but n.º 1 is about absences; the
  substitutions are in n.º 3.
* `correio_sem_prazo378`: 378 n.º 3 gives a period for letters and for publications, none for the e-mail notice that 377
  n.º 3 allows.

## Left out
The content of the articles that 372-B n.º 5 makes applicable (366 to 369, 371, 372); the laws on directors appointed by the
State (392 n.º 11); the general rules on quorum and majorities of the meeting (383, 386: `Law.Majorias.Votes`).
-/

namespace Law.Acts.DL_262_1986.P007

open Law Law.Prazos

/-! ## Helpers -/

/-- `x` is on or before `d`. -/
def ate (d x : Date) : Bool := decide (x.toDays ≤ d.toDays)

/-- `x` is no later than `n` days after `d`, for a duration: the end does not pass. -/
def ateDias (d : Date) (n : Nat) (x : Date) : Bool := decide (x.toDays ≤ d.toDays + n)

/-- `x` is no later than the end of the `n` days after `d` for an act, passed from a Sunday or
holiday. Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def actoEmPrazo (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (x.toDays ≤ roll (ccOpen calendario) (d.toDays + n))

/-- What is in time before any passing is in time. -/
theorem actoEmPrazo_of_le (d x : Date) (n : Nat) (h : x.toDays ≤ d.toDays + n) :
    actoEmPrazo d n x = true :=
  decide_eq_true (Nat.le_trans h (roll_ge _ _))

/-- The event happened on or before `t`. -/
def ocorrido (x : Option Date) (t : Date) : Bool := x.any (ate t)

/-- `k` is at most one third of `n`. -/
def ateUmTerco (k n : Nat) : Bool := decide (3 * k ≤ n)

/-- `parte` is at least `pct` per cent of `total`. -/
def peloMenosPct (pct parte total : Nat) : Bool := decide (pct * total ≤ 100 * parte)

theorem meses_1_a_12 {m : Nat} (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega

/-- The date one month before, with the month and the year written out. -/
theorem mes_anterior (y m d : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) (hy : 1 ≤ y) :
    mesesAntes ⟨y, m, d⟩ 1 =
      if m = 1 then ⟨y - 1, 12, min d 31⟩ else ⟨y, m - 1, min d (Date.daysInMonth y (m - 1))⟩ := by
  by_cases h : m = 1
  · subst h
    have e1 : (y * 12 + (1 - 1) - 1) / 12 = y - 1 := by omega
    have e2 : (y * 12 + (1 - 1) - 1) % 12 + 1 = 12 := by omega
    simp only [mesesAntes, e1, e2, if_true]
    rfl
  · have e1 : (y * 12 + (m - 1) - 1) / 12 = y := by omega
    have e2 : (y * 12 + (m - 1) - 1) % 12 + 1 = m - 1 := by omega
    simp only [mesesAntes, e1, e2, if_neg h]

/-- The leap days counted up to a year, against those up to the year before. -/
theorem dias_bissextos (y : Nat) (hy : 1 ≤ y) :
    y / 4 + y / 400 + (y - 1) / 100 =
      (y - 1) / 4 + (y - 1) / 400 + y / 100 + (if Date.isLeap y then 1 else 0) := by
  have a1 : y / 4 = (y - 1) / 4 + (if y % 4 = 0 then 1 else 0) := by split <;> omega
  have a2 : y / 100 = (y - 1) / 100 + (if y % 100 = 0 then 1 else 0) := by split <;> omega
  have a3 : y / 400 = (y - 1) / 400 + (if y % 400 = 0 then 1 else 0) := by split <;> omega
  have b1 : y % 100 = 0 → y % 4 = 0 := by omega
  have b2 : y % 400 = 0 → y % 100 = 0 := by omega
  rw [a1, a2, a3]
  by_cases c1 : y % 4 = 0
  all_goals by_cases c2 : y % 100 = 0
  all_goals by_cases c3 : y % 400 = 0
  all_goals simp [Date.isLeap, c1, c2, c3] at b1 b2 ⊢
  all_goals omega

/-- From a day of March to the same day of February, or the last one, there are 28 to 31 days. -/
theorem um_mes_antes_marco (y d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 31) (hy : 2 ≤ y) :
    (Date.mk y 2 (min d (Date.daysInMonth y 2))).toDays + 28 ≤ (Date.mk y 3 d).toDays ∧
      (Date.mk y 3 d).toDays ≤ (Date.mk y 2 (min d (Date.daysInMonth y 2))).toDays + 31 := by
  have hb := dias_bissextos y (by omega)
  have hc : y / 100 ≤ y / 4 := by omega
  have hd : (y - 1) / 100 ≤ (y - 1) / 4 := by omega
  cases hl : Date.isLeap y
  all_goals
    simp [hl] at hb
    simp [Date.daysInMonth, Date.toDays, hl, Nat.min_def]
    generalize y / 4 = q4 at *
    generalize y / 100 = q100 at *
    generalize y / 400 = q400 at *
    generalize (y - 1) / 4 = p4 at *
    generalize (y - 1) / 100 = p100 at *
    generalize (y - 1) / 400 = p400 at *
    split <;> omega

/-- The day one month before a date is 28 to 31 days before it. -/
theorem um_mes_antes (t : Date) (hv : t.valid = true) (hy : 2 ≤ t.y) :
    (mesesAntes t 1).toDays + 28 ≤ t.toDays ∧ t.toDays ≤ (mesesAntes t 1).toDays + 31 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨hm1, hm2⟩, hd1⟩, hd2⟩ := hv
  rw [mes_anterior y m d hm1 hm2 (by omega)]
  by_cases h3 : m = 3
  · subst h3
    exact um_mes_antes_marco y d hd1 hd2 hy
  have hd3 : Date.daysInMonth y 2 ≤ 29 := by
    cases hl : Date.isLeap y <;> simp [Date.daysInMonth, hl]
  by_cases h2 : m = 2
  · subst h2
    simp only [Date.daysInMonth, Date.toDays, Nat.min_def] at hd2 hd3 ⊢
    simp
    split <;> omega
  rcases meses_1_a_12 hm1 hm2 with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  all_goals first | exact absurd rfl h2 | exact absurd rfl h3 | skip
  all_goals
    simp [Date.daysInMonth, Date.toDays, Nat.min_def] at hd2 ⊢
    (repeat' split) <;> omega

/-! ## CSC 370 — capital increase resulting from the conversion of bonds -/

/-- Source: DL 262/1986 [anexo] art. 370 n.º 1 (vigor 2015-03-02). The written declaration of a director is made within 30 days
after the end of the period for conversion requests (of each such period, if there are several), or within the shorter
number of days set in the conditions of the issue. -/
def declaracaoEmPrazo370 (fimDoPrazoDePedidos : Date) (diasNasCondicoes : Option Nat) (declaracao : Date) : Bool :=
  decide (fimDoPrazoDePedidos.toDays < declaracao.toDays) &&
    actoEmPrazo fimDoPrazoDePedidos (min 30 (diasNasCondicoes.getD 30)) declaracao

/-- Treatment of requests when there is only a moment from which conversion may be asked: length of the cycle in months,
date on which a request takes effect, and first and last day for the declaration. -/
structure Ciclo370 where
  meses : Nat
  efeito : Date → Date
  janela : Date → Date × Date

/-- Source: DL 262/1986 [anexo] art. 370 n.º 2, n.º 3 b) (vigor 2015-03-02). Legal cycle: requests of January to June are
declared in July and take effect on 30 June; those of July to December are declared in January and take effect on 31
December. -/
def cicloLegal370 : Ciclo370 where
  meses := 6
  efeito t := if t.m ≤ 6 then ⟨t.y, 6, 30⟩ else ⟨t.y, 12, 31⟩
  janela t := if t.m ≤ 6 then (⟨t.y, 7, 1⟩, ⟨t.y, 7, 31⟩) else (⟨t.y + 1, 1, 1⟩, ⟨t.y + 1, 1, 31⟩)

/-- Source: DL 262/1986 [anexo] art. 370 n.º 2, n.º 3 b) (vigor 2015-03-02). The conditions of the issue may set another cycle of
not more than one year. -/
def ciclo370 (condicoes : Option Ciclo370) : Ciclo370 :=
  match condicoes with
  | some c => if 1 ≤ c.meses ∧ c.meses ≤ 12 then c else cicloLegal370
  | none => cicloLegal370

/-- Source: DL 262/1986 [anexo] art. 370 n.º 2 (vigor 2015-03-02). The written declaration for a request made on day `pedido` is
within the window of the cycle that applies, whose last day passes from a Sunday or holiday. -/
def declaracaoNaJanela370 (condicoes : Option Ciclo370) (pedido declaracao : Date) : Bool :=
  let j := (ciclo370 condicoes).janela pedido
  decide (j.1.toDays ≤ declaracao.toDays) && ate (passaFim j.2) declaracao

/-- How the conditions of the issue organise the conversion: fixed periods for the requests, or only a starting moment. -/
inductive Modo370
  | comPrazo (fimDoPrazoDePedidos : Date)
  | soMomentoInicial (pedido : Date) (condicoes : Option Ciclo370)

/-- Source: DL 262/1986 [anexo] art. 370 n.º 3 (vigor 2015-03-02). Date on which the conversion is deemed made: last day of the
period for the request, or the date given by the cycle. -/
def efeito370 : Modo370 → Date
  | .comPrazo fim => fim
  | .soMomentoInicial pedido c => (ciclo370 c).efeito pedido

/-- Source: DL 262/1986 [anexo] art. 370 n.º 4 (vigor 2015-03-02). Last day to register the
increase: two months from the declaration, or the earlier day that results from the conditions,
passed as an end of the commercial registry. -/
def ultimoDiaRegisto370 (declaracao : Date) (diaPelasCondicoes : Option Date) : Date :=
  let legal := addMonths declaracao 2
  passaFimNoRegisto (match diaPelasCondicoes with
    | some c => if ate legal c then c else legal
    | none => legal)

/-- Declaration of 1 July 2026: the two months end on Tuesday 1 September. Declaration of 5 July:
they end on Saturday the 5th, so the last day is Monday the 7th. -/
example : ultimoDiaRegisto370 ⟨2026, 7, 1⟩ none = ⟨2026, 9, 1⟩ ∧
    ultimoDiaRegisto370 ⟨2026, 7, 5⟩ none = ⟨2026, 9, 7⟩ := by
  decide +kernel

/-- In the legal cycle a request never takes effect before it is made, and the period for the declaration opens on the
day after the effect. -/
theorem ciclo370_coerente (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays ≤ (cicloLegal370.efeito t).toDays ∧
      (cicloLegal370.janela t).1.toDays = (cicloLegal370.efeito t).toDays + 1 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have := meses_1_a_12 (m := m) (by simp at hv; omega) (by simp at hv; omega)
  cases h1 : Date.isLeap y <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, cicloLegal370, Date.toDays, h1] at hv ⊢ <;> omega

/-! ## CSC 372-B — bonds with warrant -/

/-- Meetings that must approve the issue. -/
inductive Assembleia372B | daEmitenteDasObrigacoes | daSociedadeQueEmiteAsAccoes
  deriving DecidableEq

/-- Whose shares can be subscribed. `participacao` is the direct or indirect holding of that company in the issuer. -/
inductive Accoes372B
  | daPropriaEmitente
  | deOutraSociedade (participacao capitalDaEmitente : Nat)

/-- Source: DL 262/1986 [anexo] art. 372-B n.ºs 1, 2 (vigor 1988-07-09). The right is to shares of the issuer or of a company with
a majority holding in it, whose general meeting must then also approve; `none` means that the issue is not allowed. -/
def aprovacoes372B : Accoes372B → Option (List Assembleia372B)
  | .daPropriaEmitente => some [.daEmitenteDasObrigacoes]
  | .deOutraSociedade p c =>
    if c < 2 * p then some [.daEmitenteDasObrigacoes, .daSociedadeQueEmiteAsAccoes] else none

/-- Terms of an issue of bonds with warrant. -/
structure Emissao372B where
  prazoPrecoECondicoesFixadosNaEmissao : Bool
  fimDoExercicioDoDireito : Date
  /-- Day on which the whole loan should be repaid. -/
  amortizacaoTotal : Date
  proibeAlienacaoSeparada : Bool

/-- Source: DL 262/1986 [anexo] art. 372-B n.ºs 1, 3 (vigor 1988-07-09). Period, price and other conditions are set at the
issue, and the subscription right ends no later than three months after the day on which the whole loan should be repaid. -/
def condicoesValidas372B (e : Emissao372B) : Bool :=
  e.prazoPrecoECondicoesFixadosNaEmissao && ate (addMonths e.amortizacaoTotal 3) e.fimDoExercicioDoDireito

/-- Source: DL 262/1986 [anexo] art. 372-B n.º 4 (vigor 1988-07-09). The rights can be sold apart from the bonds unless the
conditions of the issue say otherwise. -/
def alienavelSeparadamente372B (e : Emissao372B) : Bool := !e.proibeAlienacaoSeparada

/-! ## CSC 374 — chair of the general meeting -/

/-- Source: DL 262/1986 [anexo] art. 374 n.ºs 1, 2 (vigor 2006-06-30). The mesa has at least a chair and a secretary; if the contract
provides for their election, the term is at most four years. -/
def mesaValida374 (presidentes secretarios : Nat) (anosDeMandato : Option Nat) : Bool :=
  decide (1 ≤ presidentes) && decide (1 ≤ secretarios) && anosDeMandato.all (fun a => decide (a ≤ 4))

/-- A shareholder at the meeting. -/
structure Accionista374 where
  accoes : Nat
  /-- Days as a shareholder. -/
  antiguidade : Nat
  idade : Nat
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 374 n.º 4 (vigor 2006-06-30). `a` comes before `b`: more shares; if equal, longer as a
shareholder; if equal, older. -/
def Precede374 (a b : Accionista374) : Prop :=
  b.accoes < a.accoes ∨ (a.accoes = b.accoes ∧
    (b.antiguidade < a.antiguidade ∨ (a.antiguidade = b.antiguidade ∧ b.idade < a.idade)))

/-- Who takes the chair. -/
inductive Presidente374
  | eleito
  /-- Chair of the conselho fiscal, the comissão de auditoria or the conselho geral e de supervisão. -/
  | presidenteDoOrgaoDeFiscalizacao
  | accionista (a : Accionista374)

/-- Source: DL 262/1986 [anexo] art. 374 n.ºs 3, 4 (vigor 2006-06-30). Who may chair: the elected person if there is one and is
present; failing that, the chair of the supervisory body, if present; failing that, a shareholder whom no other precedes. -/
def Preside374 (eleitoPresente fiscalizacaoPresente : Bool) (accionistas : List Accionista374) : Presidente374 → Prop
  | .eleito => eleitoPresente = true
  | .presidenteDoOrgaoDeFiscalizacao => eleitoPresente = false ∧ fiscalizacaoPresente = true
  | .accionista a => eleitoPresente = false ∧ fiscalizacaoPresente = false ∧
      a ∈ accionistas ∧ ∀ b ∈ accionistas, ¬ Precede374 b a

/-- Who acts as secretary. -/
inductive Secretario374 | eleito | accionistaPresenteEscolhidoPeloPresidente
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 374 n.º 3 (vigor 2006-06-30). Without an elected secretary present, the secretary is a
shareholder present chosen by the chair. -/
def secretario374 (eleitoPresente : Bool) : Secretario374 :=
  if eleitoPresente then .eleito else .accionistaPresenteEscolhidoPeloPresidente

theorem primeiro374 (l : List Accionista374) (h : l ≠ []) : ∃ a ∈ l, ∀ b ∈ l, ¬ Precede374 b a := by
  induction l with
  | nil => exact absurd rfl h
  | cons x xs ih =>
    by_cases hx : xs = []
    · subst hx
      refine ⟨x, by simp, ?_⟩
      intro b hb; simp at hb; subst hb; unfold Precede374; omega
    · obtain ⟨a, ha, hm⟩ := ih hx
      by_cases hp : Precede374 x a
      · refine ⟨x, by simp, ?_⟩
        intro b hb
        rcases List.mem_cons.1 hb with rfl | hb
        · unfold Precede374; omega
        · have := hm b hb; unfold Precede374 at *; omega
      · refine ⟨a, by simp [ha], ?_⟩
        intro b hb
        rcases List.mem_cons.1 hb with rfl | hb
        · exact hp
        · exact hm b hb

/-- A meeting with at least one shareholder always has somebody to chair it. -/
theorem ha_sempre_presidente374 (e f : Bool) (l : List Accionista374) (h : l ≠ []) : ∃ p, Preside374 e f l p := by
  cases e
  · cases f
    · obtain ⟨a, ha, hm⟩ := primeiro374 l h
      exact ⟨.accionista a, rfl, rfl, ha, hm⟩
    · exact ⟨.presidenteDoOrgaoDeFiscalizacao, rfl, rfl⟩
  · exact ⟨.eleito, rfl⟩

/-- n.º 4 leaves two candidates only when they tie on all three criteria. -/
theorem empate374 (l : List Accionista374) (a b : Accionista374)
    (ha : Preside374 false false l (.accionista a)) (hb : Preside374 false false l (.accionista b)) : a = b := by
  obtain ⟨_, _, ha1, ha2⟩ := ha
  obtain ⟨_, _, hb1, hb2⟩ := hb
  have h1 := ha2 b hb1
  have h2 := hb2 a ha1
  obtain ⟨a1, a2, a3⟩ := a
  obtain ⟨b1, b2, b3⟩ := b
  unfold Precede374 at h1 h2
  simp only at h1 h2
  simp only [Accionista374.mk.injEq]
  omega

/-! ## CSC 375 — calling the general meeting at the request of shareholders -/

/-- A request by shareholders. -/
structure Requerimento375 where
  accoes : Nat
  capital : Nat
  escrito : Bool
  dirigidoAoPresidenteDaMesa : Bool
  indicaAssuntos : Bool
  justificaNecessidade : Bool
  recepcao : Date

/-- Source: DL 262/1986 [anexo] art. 375 n.º 2 (vigor 2006-06-30). One or more shareholders with at least 5 % of the capital. -/
def minoria375 (accoes capital : Nat) : Bool := peloMenosPct 5 accoes capital

/-- Source: DL 262/1986 [anexo] art. 375 n.ºs 2, 3 (vigor 2006-06-30). The request binds the chair: 5 % of the capital, in writing,
addressed to the chair, with precise matters and the reasons. -/
def valido375 (r : Requerimento375) : Bool :=
  minoria375 r.accoes r.capital && r.escrito && r.dirigidoAoPresidenteDaMesa && r.indicaAssuntos && r.justificaNecessidade

/-- Source: DL 262/1986 [anexo] art. 375 n.ºs 1, 2 (vigor 2006-06-30). The meeting must be called when the law so requires, when one
of the bodies listed finds it convenient, or on a valid request. -/
def deveSerConvocada375 (leiDetermina orgaoEntendeConveniente : Bool) (r : Option Requerimento375) : Bool :=
  leiDetermina || orgaoEntendeConveniente || r.any valido375

/-- What the chair did with the request. -/
inductive Resposta375
  /-- `justificacaoEscrita`: day of the written reasons for not calling the meeting under n.º 4. -/
  | convocou (publicacao reuniao : Date) (justificacaoEscrita : Option Date)
  | indeferiu (dia : Date) (justificacaoEscrita : Option Date)
  | nadaFez

/-- Source: DL 262/1986 [anexo] art. 375 n.º 4 (vigor 2006-06-30). Publication within 15 days of
receipt and meeting before 45 days from the publication have passed. -/
def convocacaoConforme375 (recepcao publicacao reuniao : Date) : Bool :=
  actoEmPrazo recepcao 15 publicacao && actoEmPrazo publicacao 45 reuniao

/-- Source: DL 262/1986 [anexo] art. 375 n.ºs 4, 5 (vigor 2006-06-30). The chair complies by calling
the meeting under n.º 4 or by giving written reasons within the same 15 days. For use as a final
balance, when those days are over. -/
def presidenteCumpre375 (recepcao : Date) : Resposta375 → Bool
  | .convocou p r j => convocacaoConforme375 recepcao p r || j.any (actoEmPrazo recepcao 15)
  | .indeferiu _ j => j.any (actoEmPrazo recepcao 15)
  | .nadaFez => false

/-- Source: DL 262/1986 [anexo] art. 375 n.º 6 (vigor 2006-06-30). On day `hoje` the shareholders
of a valid request that was not granted may ask the court to call the meeting: it was refused by
then, the 15 days ended without a publication in them, or the meeting called is after the 45 days.
-/
def convocacaoJudicial375 (r : Requerimento375) (resposta : Resposta375) (hoje : Date) : Bool :=
  let prazoFindo := !actoEmPrazo r.recepcao 15 hoje
  valido375 r && match resposta with
    | .convocou p m _ =>
      if actoEmPrazo r.recepcao 15 p then ate hoje p && !convocacaoConforme375 r.recepcao p m
      else prazoFindo
    | .indeferiu dia _ => ate hoje dia || prazoFindo
    | .nadaFez => prazoFindo

/-- Request received on 1 September 2026. A refusal of the 14th does not count on the 5th; without a
publication the way to the court opens on the 17th, whether or not one comes on the 21st. -/
example :
    let requerimento : Requerimento375 := ⟨5, 100, true, true, true, true, ⟨2026, 9, 1⟩⟩
    let judicial := convocacaoJudicial375 requerimento
    judicial (.indeferiu ⟨2026, 9, 14⟩ none) ⟨2026, 9, 5⟩ = false ∧
    judicial (.convocou ⟨2026, 9, 21⟩ ⟨2026, 10, 30⟩ none) ⟨2026, 9, 16⟩ = false ∧
    judicial (.convocou ⟨2026, 9, 21⟩ ⟨2026, 10, 30⟩ none) ⟨2026, 9, 17⟩ = true := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 375 n.º 7 (vigor 2006-06-30). In the case of judicial convocation of n.º 6, the expenses of the call and
the meeting and the court costs are borne by the company if the court grants the request. -/
def aCargoDaSociedade375 (tribunalJulgouProcedente : Bool) : Bool := tribunalJulgouProcedente

/-! ## CSC 377 — notice, place and content -/

/-- Form of the notice. -/
inductive Forma377 | publicacao | cartaRegistada | correioElectronico
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 377 n.ºs 2, 3 (vigor 2006-06-30). Publication is the rule. If all shares are registered shares
(nominativas) the contract may replace it by registered letters or, for a shareholder who agreed beforehand, by e-mail with a
read receipt. -/
def formaAdmitida377 (f : Forma377) (contratoSubstitui todasNominativas accionistaConsentiu : Bool) : Bool :=
  match f with
  | .publicacao => true
  | .cartaRegistada => contratoSubstitui && todasNominativas
  | .correioElectronico => contratoSubstitui && todasNominativas && accionistaConsentiu

/-- Source: DL 262/1986 [anexo] art. 377 n.º 4 (vigor 2006-06-30). The interval between notice and
meeting is respected: the last publication at least one month before the meeting, counted back, or
the letters or e-mails sent at least 21 days before it. -/
def antecedencia377 (f : Forma377) (divulgacao reuniao : Date) : Bool :=
  match f with
  | .publicacao => ate (mesesAntes reuniao 1) divulgacao
  | _ => decide (divulgacao.toDays + 21 ≤ reuniao.toDays)

/-- For a meeting on 30 April 2026 the last day to publish is 30 March. -/
example : antecedencia377 .publicacao ⟨2026, 3, 30⟩ ⟨2026, 4, 30⟩ = true ∧
    antecedencia377 .publicacao ⟨2026, 3, 31⟩ ⟨2026, 4, 30⟩ = false := by
  decide +kernel

inductive Convocante377 | presidenteDaMesa | comissaoDeAuditoria | conselhoGeralESupervisao | conselhoFiscal | tribunal
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 377 n.ºs 1, 7 (vigor 2006-06-30). The chair calls the meeting;
a supervisory body or the court only in the special cases set by law, and the body only after asking
the chair without result. -/
def podeConvocar377 (c : Convocante377) (requereuAoPresidenteSemResultado casoPrevistoNaLei : Bool) : Bool :=
  match c with
  | .presidenteDaMesa => true
  | .tribunal => casoPrevistoNaLei
  | _ => casoPrevistoNaLei && requereuAoPresidenteSemResultado

/-- Asking the chair without result is not enough: n.º 1 also wants a special case set by law. -/
example : podeConvocar377 .conselhoFiscal true false = false := rfl

/-- What the notice says, and the facts that make some items necessary. -/
structure Convocatoria377 where
  mencoesDoArtigo171 : Bool
  lugarDiaHora : Bool
  especieDaAssembleia : Bool
  haRequisitosDeParticipacao : Bool
  indicaRequisitos : Bool
  ordemDoDia : Bool
  votoPorCorrespondenciaProibido : Bool
  descreveVotoPorCorrespondencia : Bool
  mencionaClaramenteOAssunto : Bool
  alteraContrato : Bool
  indicaClausulas : Bool
  textoIntegralDasClausulas : Bool
  textoDisponivelNaSedeDesdeAPublicacao : Bool

/-- Source: DL 262/1986 [anexo] art. 377 n.ºs 5, 8 (vigor 2006-06-30). Minimum content: items a) to f), the last one unless the
statutes forbid voting by letter; the matter stated clearly; for a change of the contract, the clauses concerned and either
their full text or the statement that it is available at the seat. -/
def conteudoSuficiente377 (c : Convocatoria377) : Bool :=
  c.mencoesDoArtigo171 && c.lugarDiaHora && c.especieDaAssembleia && (!c.haRequisitosDeParticipacao || c.indicaRequisitos)
    && c.ordemDoDia && (c.votoPorCorrespondenciaProibido || c.descreveVotoPorCorrespondencia)
    && c.mencionaClaramenteOAssunto
    && (!c.alteraContrato || (c.indicaClausulas && (c.textoIntegralDasClausulas || c.textoDisponivelNaSedeDesdeAPublicacao)))

/-- Where or how the meeting is held. -/
inductive Local377
  | sede
  | outroLocalNoTerritorioNacional (instalacoesDaSedeInsatisfatorias : Bool)
  | foraDoTerritorioNacional
  | meiosTelematicos (contratoExclui autenticidadeESeguranca registoDoConteudoEIntervenientes : Bool)

/-- Source: DL 262/1986 [anexo] art. 377 n.º 6 (vigor 2006-06-30). The seat; another place in the national territory if the seat does
not allow satisfactory conditions; or telematic means, unless the contract excludes them, with authenticity, security and
record. -/
def localAdmitido377 : Local377 → Bool
  | .sede => true
  | .outroLocalNoTerritorioNacional insatisfatorias => insatisfatorias
  | .foraDoTerritorioNacional => false
  | .meiosTelematicos exclui autenticidade registo => !exclui && autenticidade && registo

/-- Source: DL 262/1986 [anexo] art. 377 n.º 7 (vigor 2006-06-30). A supervisory body that calls the meeting sets the agenda and may
choose something other than a physical meeting at the seat only if there are reasons for it, within n.º 6. -/
def localEscolhidoPeloOrgao377 (l : Local377) (motivosJustificam : Bool) : Bool :=
  match l with
  | .sede => true
  | _ => motivosJustificam && localAdmitido377 l

/-- A published notice on request of shareholders always leaves a window: the last day to publish
and each of the 14 days before it respect both the month of 377 n.º 4 and the 45 days of 375 n.º
4. -/
theorem janela_375_377 (publicacao reuniao : Date) (hv : reuniao.valid = true)
    (hy : 2 ≤ reuniao.y) (h1 : publicacao.toDays ≤ (mesesAntes reuniao 1).toDays)
    (h2 : (mesesAntes reuniao 1).toDays ≤ publicacao.toDays + 14) :
    antecedencia377 .publicacao publicacao reuniao = true ∧
      actoEmPrazo publicacao 45 reuniao = true := by
  have := (um_mes_antes reuniao hv hy).2
  exact ⟨decide_eq_true h1, actoEmPrazo_of_le _ _ _ (by omega)⟩

/-! ## CSC 376 — annual general meeting -/

/-- Source: DL 262/1986 [anexo] art. 376 n.º 1 (vigor 2006-06-30). Last day for the annual
meeting: three months from the end of the financial year, five if the company must present
consolidated accounts or applies the equity method, passed from a Sunday or holiday. -/
def ultimoDia376 (encerramento : Date) (contasConsolidadas equivalenciaPatrimonial : Bool) : Date :=
  passaFim (addMonths encerramento
    (if contasConsolidadas || equivalenciaPatrimonial then 5 else 3))

/-- Business of the annual meeting. -/
inductive Assunto376
  | relatorioEContas | aplicacaoDeResultados | apreciacaoGeral | destituicaoOuDesconfianca | eleicoes
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 376 n.º 1 a) to d) (vigor 2006-06-30). Removal of directors and a vote of no confidence are
possible even if they are not on the agenda; the text says this of no other matter. -/
def dispensaOrdemDoDia376 : Assunto376 → Bool
  | .destituicaoOuDesconfianca => true
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 376 n.ºs 2, 3 (vigor 2006-06-30). The board must ask for the call and present the proposals and
documents. Result: the meeting can still be called later (always), and those responsible are liable to the legal sanctions. -/
def consequencias376 (conselhoPediu apresentouPropostasEDocumentos : Bool) : Bool × Bool :=
  (true, !(conselhoPediu && apresentouPropostasEDocumentos))

/-- With a financial year equal to the calendar year and no consolidation, a published notice for a
meeting on the last day is in time only if published by the end of February, when 31 March is
neither a Sunday nor a holiday. -/
theorem publicacao_ate_fevereiro (y : Nat) (publicacao : Date)
    (h : ultimoDia376 ⟨y, 12, 31⟩ false false = ⟨y + 1, 3, 31⟩) :
    antecedencia377 .publicacao publicacao (ultimoDia376 ⟨y, 12, 31⟩ false false) =
      ate ⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩ publicacao := by
  have hm : min 31 (Date.daysInMonth (y + 1) 2) = Date.daysInMonth (y + 1) 2 := by
    cases h1 : Date.isLeap (y + 1) <;> simp [Date.daysInMonth, h1]
  rw [h, antecedencia377, mes_anterior _ _ _ (by omega) (by omega) (by omega)]
  simp [hm]

/-- The last day was 31 March in 2026. In 2024 that day was Easter Sunday, so the last day was 1
April and the notice could still be published on 1 March. -/
example : ultimoDia376 ⟨2025, 12, 31⟩ false false = ⟨2026, 3, 31⟩ ∧
    ultimoDia376 ⟨2023, 12, 31⟩ false false = ⟨2024, 4, 1⟩ ∧
    antecedencia377 .publicacao ⟨2024, 3, 1⟩ ⟨2024, 4, 1⟩ = true := by
  decide +kernel

/-! ## CSC 378 — additions to the agenda -/

/-- Source: DL 262/1986 [anexo] art. 378 n.ºs 1, 2 (vigor 1900-01-01). The holders of the 5 % of 375 n.º 2 ask for the inclusion in
writing, addressed to the chair, up to five days after the last publication of the notice. -/
def pedidoValido378 (accoes capital : Nat) (escritoAoPresidenteDaMesa : Bool) (ultimaPublicacao pedido : Date) : Bool :=
  minoria375 accoes capital && escritoAoPresidenteDaMesa && actoEmPrazo ultimaPublicacao 5 pedido

/-- Source: DL 262/1986 [anexo] art. 378 n.º 3 (vigor 1900-01-01). Days before the meeting by which the new matters must be
communicated, in the same form as the notice: five by registered letter, ten by publication; for e-mail the text has no
number. -/
def antecedencia378 : Forma377 → Option Nat
  | .cartaRegistada => some 5
  | .publicacao => some 10
  | .correioElectronico => none

/-- Source: DL 262/1986 [anexo] art. 378 n.º 3 (vigor 1900-01-01). The communication of the new matters is in time; `none` when the
text gives no period. -/
def comunicacaoEmPrazo378 (f : Forma377) (comunicacao reuniao : Date) : Option Bool :=
  (antecedencia378 f).map fun n => decide (comunicacao.toDays + n ≤ reuniao.toDays)

/-- Source: DL 262/1986 [anexo] art. 378 n.º 4 (vigor 1900-01-01). If a valid request is not
satisfied, those concerned may ask the court to call a new meeting on the matters (first
component); the costs follow 375 n.º 7 (second component). For use after the last day to
communicate the matters (n.º 3). -/
def novaAssembleia378 (pedidoValido satisfeito : Bool) (procedente : Bool) : Bool × Bool :=
  (pedidoValido && !satisfeito, aCargoDaSociedade375 procedente)

/-- With a published notice, after the five days for the request, before any passing, there are
still at least 13 days to communicate the new matters ten days before the meeting. -/
theorem tempo378 (p r : Date) (hv : r.valid = true) (hy : 2 ≤ r.y)
    (h : antecedencia377 .publicacao p r = true) : p.toDays + 5 + 13 + 10 ≤ r.toDays := by
  have h1 := (um_mes_antes r hv hy).1
  simp only [antecedencia377, ate, decide_eq_true_eq] at h
  omega

/-- Finding. 378 n.º 3 requires the same form as the notice, "até cinco dias ou dez dias antes [...] conforme se trate de
carta registada ou de publicação"; e-mail, a form allowed by 377 n.º 3, is exactly the one left without a period. -/
theorem correio_sem_prazo378 (f : Forma377) :
    (formaAdmitida377 f true true true = true ∧ antecedencia378 f = none) ↔ f = .correioElectronico := by
  cases f <;> decide

/-! ## CSC 387 — suspension of the meeting -/

/-- A suspension voted by the meeting. -/
structure Suspensao387 where
  dia : Date
  recomecoLogoFixado : Bool
  recomeco : Date

/-- Source: DL 262/1986 [anexo] art. 387 n.ºs 1 to 3 (vigor 1900-01-01). The meeting may suspend the same session at most twice, each
time fixing at once a day not more than 90 days away. Normal suspensions decided by the chair are not in the list. -/
def suspensoesValidas387 (l : List Suspensao387) : Bool :=
  decide (l.length ≤ 2) &&
    l.all fun s => s.recomecoLogoFixado && decide (s.dia.toDays ≤ s.recomeco.toDays) && ateDias s.dia 90 s.recomeco

/-- If the second suspension is voted on the day the work resumed, the session ends at most 180 days after the first. -/
theorem maximo387 (s t : Suspensao387) (h : suspensoesValidas387 [s, t] = true) (hd : t.dia = s.recomeco) :
    t.recomeco.toDays ≤ s.dia.toDays + 180 := by
  simp [suspensoesValidas387, ateDias, hd] at h; omega

/-! ## CSC 389 — special meetings of a class of shareholders -/

inductive Categoria389 | ordinarias | outra
  deriving DecidableEq

/-- A majority that a resolution needs: at least `num/den` of the votes, or more than that if `estrita`. -/
structure Maioria389 where
  num : Nat
  den : Nat
  estrita : Bool
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 389 n.ºs 1 to 3 (vigor 1900-01-01). Majority needed in the special meeting on the matter for
which the general meeting needs `geral`: the same one. There is no special meeting of holders of ordinary shares (`none`). -/
def maioriaEspecial389 (c : Categoria389) (geral : Maioria389) : Option Maioria389 :=
  match c with
  | .ordinarias => none
  | .outra => some geral

/-! ## CSC 390 — composition of the conselho de administração -/

/-- Source: DL 262/1986 [anexo] art. 390 n.ºs 1, 2 (vigor 2006-06-30). The contract sets the number of directors; it may be one only
if the share capital is not above 200 000 €. -/
def numeroValido390 (administradores : Nat) (capital : Cents) : Bool :=
  decide (1 ≤ administradores) && (decide (administradores ≠ 1) || decide (capital ≤ 20000000))

/-- The person designated as director. -/
inductive Designado390
  | pessoaSingular (capacidadePlena : Bool)
  /-- A legal person and the individual it named, if any (with or without full capacity). -/
  | pessoaColectiva (nomeado : Option Bool)

/-- Source: DL 262/1986 [anexo] art. 390 n.ºs 3, 4 (vigor 2006-06-30). The office is held by an individual with full legal capacity,
shareholder or not; a legal person must name such an individual, who acts in his own name. -/
def podeExercer390 : Designado390 → Bool
  | .pessoaSingular c => c
  | .pessoaColectiva n => n.getD false

/-- Source: DL 262/1986 [anexo] art. 390 n.º 4 (vigor 2006-06-30). The legal person is jointly liable with the individual it named. -/
def haResponsavelSolidario390 : Designado390 → Bool
  | .pessoaSingular _ => false
  | .pessoaColectiva n => n.isSome

/-- Source: DL 262/1986 [anexo] art. 390 n.º 5 (vigor 2006-06-30). Alternates: only if the contract authorizes them, up to one third of
the number of effective directors. -/
def suplentesValidos390 (contratoAutoriza : Bool) (efectivos suplentes : Nat) : Bool :=
  decide (suplentes = 0) || (contratoAutoriza && ateUmTerco suplentes efectivos)

/-! ## CSC 391 — designation and term -/

/-- Source: DL 262/1986 [anexo] art. 391 n.º 2 (vigor 2021-12-10). Documents for the registration: proof of the designation and, when
they are not in it, a declaration of acceptance and one of no known impediment. -/
def registavel391 (comprovativo aceitacaoNoDocumento aceitacaoEmSeparado
    naoImpedimentoNoDocumento naoImpedimentoEmSeparado : Bool) : Bool :=
  comprovativo && (aceitacaoNoDocumento || aceitacaoEmSeparado) && (naoImpedimentoNoDocumento || naoImpedimentoEmSeparado)

/-- Clauses of the contract on the election of directors. -/
inductive Clausula391
  | aprovacaoPorPercentagemDoCapital
  /-- Election of `k` of the `n` directors must also be approved by the majority of the votes of certain shares. -/
  | aprovacaoPorCertasAccoes (k n : Nat)
  | designacaoPorCategoriaDeAccoes

/-- Source: DL 262/1986 [anexo] art. 391 n.º 3 (vigor 2021-12-10). A percentage of the capital may be required; approval by certain
shares, for up to one third of the directors; a class of shares cannot have the right to designate. -/
def clausulaValida391 : Clausula391 → Bool
  | .aprovacaoPorPercentagemDoCapital => true
  | .aprovacaoPorCertasAccoes k n => ateUmTerco k n
  | .designacaoPorCategoriaDeAccoes => false

/-- Source: DL 262/1986 [anexo] art. 391 n.º 4 (vigor 2021-12-10). Term in calendar years: that of the contract, at most four; four if
the contract is silent; `none` if the contract exceeds the limit. -/
def anosDeMandato391 (contrato : Option Nat) : Option Nat :=
  match contrato with
  | none => some 4
  | some k => if 1 ≤ k ∧ k ≤ 4 then some k else none

/-- Source: DL 262/1986 [anexo] art. 391 n.º 4 (vigor 2021-12-10). Last day of a term of `anos` calendar years; the year of the
designation counts as a full year. -/
def fimDoMandato391 (designacao : Date) (anos : Nat) : Date := ⟨designacao.y + anos - 1, 12, 31⟩

/-- Source: DL 262/1986 [anexo] art. 391 n.º 5 (vigor 2021-12-10). After the end of the term the director stays in office until a new
designation, or until judicial appointment, removal or resignation takes effect (394, 403, 404). -/
def emFuncoes391 (novaDesignacao cessacaoPor394_403_404 : Option Date) (hoje : Date) : Bool :=
  !ocorrido novaDesignacao hoje && !ocorrido cessacaoPor394_403_404 hoje

/-- Source: DL 262/1986 [anexo] art. 391 n.º 6 (vigor 2021-12-10). Acceptance may be express or tacit. -/
def aceitacao391 (expressa tacita : Bool) : Bool := expressa || tacita

/-- Ways in which somebody acts in the place of a director. -/
inductive Representacao391
  | porOutroAdministradorEmReuniao (permitidaPelo410n5 : Bool)
  | delegacaoDePoderes (previstaNaLei : Bool)
  /-- Attorney of the company for certain acts or classes of acts, named by the directors who represent it. -/
  | mandatarioDaSociedadeParaCertosActos
  | outra

/-- Source: DL 262/1986 [anexo] art. 391 n.ºs 7, 8 (vigor 2021-12-10). No representation in the office, except in a meeting under 410
n.º 5 and delegation allowed by law; attorneys of the company need no clause in the contract. -/
def representacaoPermitida391 : Representacao391 → Bool
  | .porOutroAdministradorEmReuniao p => p
  | .delegacaoDePoderes p => p
  | .mandatarioDaSociedadeParaCertosActos => true
  | .outra => false

/-! ## CSC 392 — special election rules -/

/-- The two systems of the article. -/
inductive Sistema392
  /-- n.ºs 1 to 5: separate election among persons proposed by groups of shareholders. -/
  | eleicaoIsolada
  /-- n.ºs 6 and 7: designation by the minority that voted against the winning proposal. -/
  | minoriaVencida
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 392 n.º 1 (vigor 2006-06-30). A group can propose a list if it holds neither more than 20 % nor
less than 10 % of the capital. -/
def grupoProponente392 (accoes capital : Nat) : Bool :=
  decide (¬ (20 * capital < 100 * accoes)) && decide (¬ (100 * accoes < 10 * capital))

/-- The words of n.º 1 taken literally: what is excluded is a holding "de mais de 20% e de menos de 10%". -/
def grupoProponenteLiteral392 (accoes capital : Nat) : Bool :=
  !(decide (20 * capital < 100 * accoes) && decide (100 * accoes < 10 * capital))

/-- A list for the separate election. -/
structure Lista392 where
  subscritores : List Nat
  accoesDoGrupo : Nat
  pessoasElegiveis : Nat

/-- Source: DL 262/1986 [anexo] art. 392 n.ºs 1 to 3 (vigor 2006-06-30). Separate election of `k` of the `n` directors: `k` is at most one
third, each group is within the limits, each list has at least two persons per post, no shareholder signs two lists. -/
def eleicaoIsoladaValida392 (k n capital : Nat) (listas : List Lista392) : Bool :=
  ateUmTerco k n && listas.all (fun l => grupoProponente392 l.accoesDoGrupo capital && decide (2 * k ≤ l.pessoasElegiveis))
    && decide (listas.flatMap (·.subscritores)).Nodup

/-- Source: DL 262/1986 [anexo] art. 392 n.º 4 (vigor 2006-06-30). With lists of more than one group the vote is on all the lists
together. -/
def votacaoSobreOConjunto392 (listas : List Lista392) : Bool := decide (1 < listas.length)

/-- Source: DL 262/1986 [anexo] art. 392 n.º 5 (vigor 2006-06-30). The other directors can be elected only after the number fixed in the
contract was elected separately, unless no such lists were presented. -/
def podeElegerOutros392 (eleitosIsoladamente fixadoNoContrato : Nat) (haListas : Bool) : Bool :=
  decide (fixadoNoContrato ≤ eleitosIsoladamente) || !haListas

/-- Source: DL 262/1986 [anexo] art. 392 n.º 6 (vigor 2006-06-30). Where the system applies, the shareholders who voted against the
winning proposal may designate at least one director if they represent at least 10 % of the capital. -/
def minoriaDesigna392 (sistemaAplicavel : Bool) (accoesQueVotaramContra capital : Nat) : Bool :=
  sistemaAplicavel && peloMenosPct 10 accoesQueVotaramContra capital

/-- Position of the person with fewest votes in the winning list; of several, the last one. `i` is the position of the
head of the rest, `m` and `v` the best position and its votes so far. -/
def menosVotado (i m v : Nat) : List Nat → Nat
  | [] => m
  | w :: ws => if w ≤ v then menosVotado (i + 1) i w ws else menosVotado (i + 1) m v ws

/-- Source: DL 262/1986 [anexo] art. 392 n.º 7 (vigor 2006-06-30). The winning list (votes of each person, in the order of the list)
after `k` directors elected by the minority take the place of the `k` persons with fewest votes; on a tie the last of the
list leaves. -/
def listaVencedoraRestante392 : Nat → List Nat → List Nat
  | 0, l => l
  | _ + 1, [] => []
  | k + 1, v :: vs => listaVencedoraRestante392 k ((v :: vs).eraseIdx (menosVotado 1 0 v vs))

/-- Source: DL 262/1986 [anexo] art. 392 n.º 8 (vigor 2006-06-30). Systems in force: those of the contract; if the contract has none and
the company has public subscription or is a concessionaire of the State or of an equivalent body, that of n.ºs 6 and 7. -/
def sistemas392 (subscricaoPublicaOuConcessionaria : Bool) (contrato : List Sistema392) : List Sistema392 :=
  if contrato.isEmpty && subscricaoPublicaOuConcessionaria then [.minoriaVencida] else contrato

/-- Source: DL 262/1986 [anexo] art. 392 n.º 9 (vigor 2006-06-30). The change of the contract that introduces one of the systems passes
by simple majority of the votes cast. -/
def introduzSistema392 (favor contra : Nat) : Bool := decide (contra < favor)

/-- Source: DL 262/1986 [anexo] art. 392 n.º 10 (vigor 2006-06-30). Alternates elected under the same rules: as many as the directors to
whom the rules were applied, if the contract allows alternates. -/
def suplentesEspeciais392 (contratoPermiteSuplentes : Bool) (administradoresComRegrasEspeciais : Nat) : Nat :=
  if contratoPermiteSuplentes then administradoresComRegrasEspeciais else 0

/-- Source: DL 262/1986 [anexo] art. 392 n.º 11 (vigor 2006-06-30). Directors for the State or an equivalent public body are named under
their own legislation, not under this article. -/
def segueRegrasDoArtigo392 (porParteDoEstado : Bool) : Bool := !porParteDoEstado

/-- Finding. Literally, "contando que nenhum desses grupos possua acções representativas de mais de 20% e de menos de 10%"
excludes no group, since no holding is both. -/
theorem limites392_literal (a c : Nat) : grupoProponenteLiteral392 a c = true := by
  simp [grupoProponenteLiteral392]; omega

/-- The separate election needs a board of at least three. With fewer directors, a company bound by n.º 8 can only use the
system of the outvoted minority. -/
theorem isolada_exige_tres (k n c : Nat) (l : List Lista392) (h : eleicaoIsoladaValida392 k n c l = true) (hk : 1 ≤ k) :
    3 ≤ n := by
  simp [eleicaoIsoladaValida392, ateUmTerco] at h; omega

theorem menosVotado_ge (ws : List Nat) (i m v : Nat) (h : m < i) : menosVotado i m v ws < i + ws.length := by
  induction ws generalizing i m v with
  | nil => simpa [menosVotado] using h
  | cons w ws ih =>
    simp only [menosVotado, List.length_cons]
    split
    · have := ih (i + 1) i w (by omega); omega
    · have := ih (i + 1) m v (by omega); omega

/-- Each director of the minority removes exactly one person of the winning list, while there are any: the size of the
board does not change. -/
theorem substituicao392_tamanho (k : Nat) (l : List Nat) : (listaVencedoraRestante392 k l).length = l.length - k := by
  induction k generalizing l with
  | zero => simp [listaVencedoraRestante392]
  | succ k ih =>
    cases l with
    | nil => simp [listaVencedoraRestante392]
    | cons v vs =>
      have := menosVotado_ge vs 1 0 v (by omega)
      rw [listaVencedoraRestante392, ih, List.length_eraseIdx_of_lt (by simp; omega)]
      simp

/-- The lowest two leave; of the two persons with 5 votes the one lower on the list leaves first. -/
example : listaVencedoraRestante392 1 [9, 5, 7, 5, 8] = [9, 5, 7, 8] ∧
    listaVencedoraRestante392 2 [9, 5, 7, 5, 8] = [9, 7, 8] := by decide

/-! ## CSC 410 — meetings and resolutions of the board -/

/-- Source: DL 262/1986 [anexo] art. 410 n.º 1 (vigor 2006-06-30). The board meets when called by its chair or by two other directors. -/
def reuniaoConvocada410 (peloPresidente : Bool) (outrosAdministradores : Nat) : Bool :=
  peloPresidente || decide (2 ≤ outrosAdministradores)

/-- Source: DL 262/1986 [anexo] art. 410 n.º 2 (vigor 2006-06-30). At least one meeting in each month, unless the contract provides
otherwise (`contratoDispoeDiversamente` gives whether the contract's own rule is respected). -/
def frequencia410 (reunioesEmCadaMes : List Nat) (contratoDispoeDiversamente : Option Bool) : Bool :=
  contratoDispoeDiversamente.getD (reunioesEmCadaMes.all fun n => decide (1 ≤ n))

/-- Source: DL 262/1986 [anexo] art. 410 n.º 3 (vigor 2006-06-30). Notice in writing and with adequate advance, unless the contract
provides for dates fixed beforehand or for another form of notice that was followed. -/
def convocatoriaRegular410 (porEscrito antecedenciaAdequada datasPrefixadas outraFormaDoContratoCumprida : Bool) : Bool :=
  (porEscrito && antecedenciaAdequada) || datasPrefixadas || outraFormaDoContratoCumprida

/-- Source: DL 262/1986 [anexo] art. 410 n.º 4 (vigor 2006-06-30). Quorum: the majority of the members present or represented. Votes by
letter do not count for it. -/
def quorum410 (membros presentesOuRepresentados : Nat) : Bool := decide (membros < 2 * presentesOuRepresentados)

/-- Source: DL 262/1986 [anexo] art. 410 n.º 5 (vigor 2006-06-30). A director is represented by another director if the contract allows
it, by a letter to the chair that was not used before. -/
def representacao410 (contratoPermite representanteEAdministrador cartaAoPresidente instrumentoJaUsado : Bool) : Bool :=
  contratoPermite && representanteEAdministrador && cartaAoPresidente && !instrumentoJaUsado

/-- Source: DL 262/1986 [anexo] art. 410 n.º 6 (vigor 2006-06-30). A director with a conflict of interest, own or of a third party,
cannot vote (first component) and must inform the chair (second component). -/
def conflito410 (interesseEmConflito : Bool) : Bool × Bool := (!interesseEmConflito, interesseEmConflito)

/-- A vote of the board. `votantes` are the directors present, represented or (if the contract allows it) voting by letter who
are not barred by n.º 6; abstentions are `votantes - favor - contra`. -/
structure Votacao410 where
  membros : Nat
  presentesOuRepresentados : Nat
  votantes : Nat
  favor : Nat
  contra : Nat

/-- Source: DL 262/1986 [anexo] art. 410 n.ºs 4, 7 (vigor 2006-06-30). The resolution passes: quorum, and more than half of the votes of
the directors present, represented or voting by letter. The casting vote of the chair (395 n.º 3) is not included. -/
def aprovada410 (v : Votacao410) : Bool :=
  quorum410 v.membros v.presentesOuRepresentados && decide (v.votantes < 2 * v.favor)

/-- The other reading of n.º 7: majority of the votes cast, as 386 n.º 1 says for the general meeting. -/
def aprovadaVotosEmitidos410 (v : Votacao410) : Bool :=
  quorum410 v.membros v.presentesOuRepresentados && decide (v.contra < v.favor)

/-- Source: DL 262/1986 [anexo] art. 410 n.º 8 (vigor 2006-06-30). Meetings by telematic means: not forbidden by the statutes, and with
authenticity, security and a record of content and participants. -/
def meiosTelematicos410 (estatutosProibem autenticidadeESeguranca registo : Bool) : Bool :=
  !estatutosProibem && autenticidadeESeguranca && registo

/-- The readings of n.º 7 differ exactly when, with quorum, the votes in favour beat those against but not those against plus
the abstentions. -/
theorem leituras410 (v : Votacao410) (h : v.favor + v.contra ≤ v.votantes) :
    aprovada410 v ≠ aprovadaVotosEmitidos410 v ↔
      quorum410 v.membros v.presentesOuRepresentados = true ∧ v.contra < v.favor ∧ 2 * v.favor ≤ v.votantes := by
  unfold aprovada410 aprovadaVotosEmitidos410
  cases quorum410 v.membros v.presentesOuRepresentados
  · simp
  · by_cases h1 : v.votantes < 2 * v.favor <;> by_cases h2 : v.contra < v.favor <;> simp [h1, h2] <;> omega

/-! ## CSC 393 — replacement of directors -/

/-- Source: DL 262/1986 [anexo] art. 393 n.ºs 1, 2 (vigor 2006-06-30). Definitive absence by missed meetings: the number set in the
statutes is reached, counting only absences without an accepted justification, and the board declares it. -/
def faltaDefinitiva393 (limiteNosEstatutos : Option Nat) (faltasNaoJustificadas : Nat) (declaradaPeloOrgao : Bool) : Bool :=
  declaradaPeloOrgao && limiteNosEstatutos.any fun l => decide (l ≤ faltasNaoJustificadas)

/-- Ways of replacing a director. -/
inductive Substituicao393
  | chamadaDeSuplente | cooptacao | designacaoPeloOrgaoDeFiscalizacao | eleicao
  deriving DecidableEq

/-- State of the company after a definitive absence. -/
structure Falta393 where
  eleitoPelasRegrasDo392 : Bool
  /-- There is an alternate (for a director elected under 392, his own alternate). -/
  haSuplente : Bool
  membros : Nat
  emExercicio : Nat
  /-- Day of the absence, and day on which the question is asked. -/
  falta : Date
  hoje : Date
  orgaoDeFiscalizacaoNaoDesignou : Bool

/-- Source: DL 262/1986 [anexo] art. 393 n.ºs 3, 7 (vigor 2006-06-30). How the absent director is replaced: an alternate; without one,
co-optation in the first 60 days if the directors in office are enough for the board to work; after 60 days without it,
designation by the conselho fiscal or the comissão de auditoria; otherwise election. A director elected under 392 is replaced
by his alternate or by a new election under the same rules. -/
def substituicao393 (f : Falta393) : Substituicao393 :=
  if f.haSuplente then .chamadaDeSuplente
  else if f.eleitoPelasRegrasDo392 then .eleicao
  else if actoEmPrazo f.falta 60 f.hoje then
    (if quorum410 f.membros f.emExercicio then .cooptacao else .eleicao)
  else if f.orgaoDeFiscalizacaoNaoDesignou then .eleicao else .designacaoPeloOrgaoDeFiscalizacao

/-- Source: DL 262/1986 [anexo] art. 393 n.º 4 (vigor 2006-06-30). Co-optation and designation by the supervisory body go to the next
general meeting for ratification. -/
def exigeRatificacao393 : Substituicao393 → Bool
  | .cooptacao | .designacaoPeloOrgaoDeFiscalizacao => true
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 393 n.º 5 (vigor 2006-06-30). The substitute serves until the end of the period for which the
directors were elected, not for a new period (the reference to n.º 1 is read as to n.º 3). -/
def fimDaSubstituicao393 (eleicaoDosAdministradores : Date) (anos : Nat) : Date :=
  fimDoMandato391 eleicaoDosAdministradores anos

/-- Source: DL 262/1986 [anexo] art. 393 n.º 6 (vigor 2006-06-30). A temporary substitution is possible only while a director is
suspended. -/
def substituicaoTemporaria393 (administradorSuspenso : Bool) : Bool := administradorSuspenso

/-- The paragraphs of 393 that matter for the references in n.ºs 5 and 6. -/
inductive Numero393 | n1 | n3
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 393 n.ºs 1, 3 (vigor 2006-06-30). Forms of substitution that each paragraph provides: n.º 1, on the
number of absences, none; n.º 3 the four of a) to d). -/
def formasPrevistas393 : Numero393 → List Substituicao393
  | .n1 => []
  | .n3 => [.chamadaDeSuplente, .cooptacao, .designacaoPeloOrgaoDeFiscalizacao, .eleicao]

/-- Finding. "As substituições efectuadas nos termos do n.º 1" (n.º 5): no substitution is made under n.º 1, every one is made
under n.º 3. The same wrong reference is in n.º 6. -/
theorem remissao393 (f : Falta393) :
    substituicao393 f ∉ formasPrevistas393 .n1 ∧ substituicao393 f ∈ formasPrevistas393 .n3 := by
  refine ⟨by simp [formasPrevistas393], ?_⟩
  cases substituicao393 f <;> simp [formasPrevistas393]

/-! ## CSC 394 — judicial appointment -/

/-- Source: DL 262/1986 [anexo] art. 394 n.º 1 (vigor 1987-07-13). On day `hoje` any shareholder may ask the court to appoint a
director: the board could not meet for more than 60 days for lack of effective directors, and the substitutions of 393 were
not made; or more than 180 days passed since the end of the term without a new election. -/
def nomeacaoJudicial394 (conselhoNaoReuneDesde : Option Date) (faltaDeAdministradores substituidosPelo393 : Bool)
    (fimDoPrazo : Date) (novaEleicao : Bool) (hoje : Date) : Bool :=
  (conselhoNaoReuneDesde.any (fun d => !ateDias d 60 hoje) && faltaDeAdministradores && !substituidosPelo393)
    || (!ateDias fimDoPrazo 180 hoje && !novaEleicao)

inductive Estatuto394 | administradorUnico | funcoesTerminadas
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 394 n.ºs 2, 3 (vigor 1987-07-13). From the day of the appointment the person appointed has the
position of a sole director (390 n.º 2) and the directors who remained cease. -/
def estatutoAposNomeacao394 (nomeadoPeloTribunal : Bool) : Estatuto394 :=
  if nomeadoPeloTribunal then .administradorUnico else .funcoesTerminadas

/-- With a term that ends on 31 December, the request for lack of election opens on 29 or 30 June of
the next year, so at least 29 days after 31 May, where the longer period of the annual meeting (376)
ends before any passing. -/
theorem abertura394 (y : Nat) (hoje : Date) :
    (nomeacaoJudicial394 none false false ⟨y, 12, 31⟩ false hoje = true →
      (addMonths ⟨y, 12, 31⟩ 5).toDays + 29 ≤ hoje.toDays) ∧
    nomeacaoJudicial394 none false false ⟨y, 12, 31⟩ false ⟨y + 1, 6, 30⟩ = true ∧
    nomeacaoJudicial394 none false false ⟨y, 12, 31⟩ false ⟨y + 1, 6, 28⟩ = false := by
  have hL : Date.isLeap (y + 1) = true ∨ Date.isLeap (y + 1) = false := by
    cases Date.isLeap (y + 1) <;> simp
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [nomeacaoJudicial394, ateDias, addMonths, Date.toDays, Date.daysInMonth] <;> omega

/-- For the years 2001 to 2100, 31 May passes at most to 1 June, so the annual meeting is still over
before that request opens. -/
example : ∀ y ∈ List.range' 2000 100, ultimoDia376 ⟨y, 12, 31⟩ true false ≤ ⟨y + 1, 6, 1⟩ := by
  decide +kernel

/-- When the board cannot meet from the day of the absence, on every day on which the supervisory
body may designate (393 n.º 3 c)) the shareholders may already go to court (394 n.º 1). -/
theorem designacao_com_via_judicial (f : Falta393) (fim : Date)
    (h : substituicao393 f = .designacaoPeloOrgaoDeFiscalizacao) :
    nomeacaoJudicial394 (some f.falta) true false fim true f.hoje = true := by
  have h1 : actoEmPrazo f.falta 60 f.hoje = false := by
    cases hp : actoEmPrazo f.falta 60 f.hoje
    · rfl
    · unfold substituicao393 at h
      rw [hp] at h
      split at h
      · cases h
      · split at h
        · cases h
        · simp only [if_true] at h
          split at h <;> cases h
  have h2 : ¬ f.hoje.toDays ≤ f.falta.toDays + 60 := fun hle => by
    rw [actoEmPrazo_of_le _ _ _ hle] at h1
    cases h1
  simp [nomeacaoJudicial394, ateDias, h2]

/-- When day 60 is neither a Sunday nor a holiday, the two open together when the board cannot meet
from the day of the absence: on every day on which the shareholders may go to court, the supervisory
body may designate, if there is no substitute, no election under the special rules and no failure of
that body. -/
theorem via_judicial_com_designacao (f : Falta393) (fim : Date)
    (h0 : f.haSuplente = false) (h1 : f.eleitoPelasRegrasDo392 = false)
    (h2 : f.orgaoDeFiscalizacaoNaoDesignou = false)
    (hd : ccOpen calendario (f.falta.toDays + 60) = true) :
    substituicao393 f = .designacaoPeloOrgaoDeFiscalizacao ↔
      nomeacaoJudicial394 (some f.falta) true false fim true f.hoje = true := by
  refine ⟨designacao_com_via_judicial f fim, fun h => ?_⟩
  have h3 : ¬ f.hoje.toDays ≤ f.falta.toDays + 60 := by
    simpa [nomeacaoJudicial394, ateDias] using h
  simp [substituicao393, h0, h1, h2, actoEmPrazo, roll_self _ _ hd, h3]

/-- The two may open on different days: after an absence of 2 September 2026 day 60 is Sunday 1
November, so on the Monday the board may still co-opt, and the shareholders may already go to
court. -/
example :
    let falta : Falta393 := ⟨false, false, 5, 4, ⟨2026, 9, 2⟩, ⟨2026, 11, 2⟩, false⟩
    substituicao393 falta = .cooptacao ∧
    nomeacaoJudicial394 (some falta.falta) true false ⟨2028, 12, 31⟩ true falta.hoje = true := by
  decide +kernel

/-! ## CSC 413 — audit board -/

/-- Figures of one year. -/
structure Ano413 where
  balanco : Cents
  volumeDeNegocios : Cents
  empregados : Nat

/-- Source: DL 262/1986 [anexo] art. 413 n.º 2 a) i) to iii) (vigor 2016-01-01). Number of limits exceeded: balance sheet 20 000 000 €,
net turnover 40 000 000 €, average of 250 employees. -/
def limitesExcedidos413 (a : Ano413) : Nat :=
  (if 2000000000 < a.balanco then 1 else 0) + (if 4000000000 < a.volumeDeNegocios then 1 else 0)
    + (if 250 < a.empregados then 1 else 0)

/-- Source: DL 262/1986 [anexo] art. 413 n.º 2 a) (vigor 2016-01-01). Size test: two limits exceeded in two consecutive years, by a
company not wholly dominated by another that adopts this model. -/
def criterios413 (totalmenteDominadaPorSociedadeComEsteModelo : Bool) (ano anoSeguinte : Ano413) : Bool :=
  !totalmenteDominadaPorSociedadeComEsteModelo && decide (2 ≤ limitesExcedidos413 ano)
    && decide (2 ≤ limitesExcedidos413 anoSeguinte)

/-- Models of supervision for a company of 278 n.º 1 a). -/
inductive Fiscalizacao413 | fiscalUnico | conselhoFiscal | conselhoFiscalERevisorSeparado
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 413 n.ºs 1, 2 (vigor 2016-01-01). The conselho fiscal with a separate auditor is compulsory for
issuers of securities admitted to a regulated market and for those that meet the size test; otherwise any model is open. -/
def modeloAdmitido413 (cotada criterios : Bool) : Fiscalizacao413 → Bool
  | .conselhoFiscalERevisorSeparado => true
  | _ => !(cotada || criterios)

/-- Source: DL 262/1986 [anexo] art. 413 n.º 1 a), n.º 3 (vigor 2016-01-01). The sole supervisor and the compulsory alternate are both
revisores oficiais de contas (or firms of them). -/
def fiscalUnicoValido413 (fiscalERevisor : Bool) (suplenteERevisor : Option Bool) : Bool :=
  fiscalERevisor && suplenteERevisor.getD false

/-- Source: DL 262/1986 [anexo] art. 413 n.ºs 4, 5 (vigor 2016-01-01). Conselho fiscal: the number of members in the statutes, at least
three; with three, one or two alternates; with more, two. -/
def conselhoFiscalValido413 (nosEstatutos efectivos suplentes : Nat) : Bool :=
  decide (efectivos = nosEstatutos) && decide (3 ≤ efectivos) &&
    (if efectivos = 3 then decide (suplentes = 1 ∨ suplentes = 2) else decide (suplentes = 2))

/-- Source: DL 262/1986 [anexo] art. 413 n.º 1 b) (vigor 2016-01-01). The separate auditor is a revisor oficial de contas who is not a
member of the conselho fiscal. -/
def revisorSeparadoValido413 (eRevisor membroDoConselhoFiscal : Bool) : Bool := eRevisor && !membroDoConselhoFiscal

/-! ## CSC 396 — security for the liability of directors -/

/-- Source: DL 262/1986 [anexo] art. 396 n.º 1 (vigor 2013-01-01). Minimum security: 250 000 € in companies with securities admitted to a
regulated market and in those that meet the test of 413 n.º 2 a); 50 000 € in the others. -/
def minimo396 (cotada criterios : Bool) : Cents := if cotada || criterios then 25000000 else 5000000

/-- Source: DL 262/1986 [anexo] art. 396 n.º 1 (vigor 2013-01-01). The amount is that of the contract, not below the minimum, and in one
of the forms that the law admits. -/
def caucaoValida396 (cotada criterios : Bool) (fixadaNoContrato : Cents) (formaAdmitidaNaLei : Bool) : Bool :=
  formaAdmitidaNaLei && decide (minimo396 cotada criterios ≤ fixadaNoContrato)

/-- Source: DL 262/1986 [anexo] art. 396 n.º 2 (vigor 2013-01-01). With an insurance contract in place of the security, the company may
pay the cost only of the part of the cover above the minimum of n.º 1 (this is that part). -/
def coberturaPagavelPelaSociedade396 (cotada criterios : Bool) (cobertura : Cents) : Cents :=
  max 0 (cobertura - minimo396 cotada criterios)

/-- Source: DL 262/1986 [anexo] art. 396 n.ºs 3, 5 (vigor 2013-01-01). No security is due from non-executive unpaid directors, nor when
the meeting that elects (or the contract, if it designates) waives it; the waiver is not open to the companies with the higher
minimum. -/
def dispensada396 (cotada criterios dispensaPelaAssembleiaOuContrato executivo remunerado : Bool) : Bool :=
  (!executivo && !remunerado) || (!cotada && !criterios && dispensaPelaAssembleiaOuContrato)

/-- Source: DL 262/1986 [anexo] art. 396 n.º 4 (vigor 2013-01-01). The security is kept until the end of the calendar year after that in
which the director ceases office. -/
def caucaoAte396 (cessacaoDeFuncoes : Date) : Date := ⟨cessacaoDeFuncoes.y + 1, 12, 31⟩

/-- Source: DL 262/1986 [anexo] art. 396 n.º 4 (vigor 2013-01-01). On day `hoje` the director has ceased office at once: security due and
not given in the 30 days after the designation or election, or not kept up. -/
def cessacaoImediata396 (dispensada : Bool) (designacao : Date) (prestada : Option Date) (deixouDeSeManter : Bool)
    (hoje : Date) : Bool :=
  !dispensada &&
    ((!actoEmPrazo designacao 30 hoje && !prestada.any (actoEmPrazo designacao 30)) ||
      deixouDeSeManter)

/-- Designation of 2 October 2026: day 30 is Sunday 1 November, so security given on the Monday is
in time. -/
example :
    cessacaoImediata396 false ⟨2026, 10, 2⟩ (some ⟨2026, 11, 2⟩) false ⟨2026, 11, 3⟩ = false := by
  decide +kernel

/-- In the companies with the higher minimum the only exemption is that of n.º 5. -/
theorem dispensa_nas_grandes (c k d e r : Bool) (h : (c || k) = true) :
    dispensada396 c k d e r = true ↔ e = false ∧ r = false := by
  cases c <;> cases k <;> cases d <;> cases e <;> cases r <;> simp_all [dispensada396]

/-! ## CSC 397 — dealings with the company -/

/-- Acts between the company and a director. -/
inductive Acto397
  | emprestimoOuCredito
  | pagamentoPorConta
  | garantiaDeObrigacaoDele
  | adiantamentoDeRemuneracao (valor remuneracaoMensal : Cents)
  | outroContrato

/-- The company that deals with the director: that of which he is a director, or one in a control or group relation with it. -/
inductive Parte397 | propriaSociedade | sociedadeEmDominioOuGrupo
  deriving DecidableEq

inductive Regime397 | proibido | nulo | permitido
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 397 n.º 1 (vigor 2010-05-24). Prohibited acts: loans or credit, payments on the director's account,
guarantees for his obligations, advances of more than one month of remuneration. -/
def proibido397 : Acto397 → Bool
  | .emprestimoOuCredito | .pagamentoPorConta | .garantiaDeObrigacaoDele => true
  | .adiantamentoDeRemuneracao v m => decide (m < v)
  | .outroContrato => false

/-- The requirements of n.º 2 and the exception of n.º 5. -/
structure Circunstancias397 where
  autorizacaoPreviaDoConselho : Bool
  interessadoVotou : Bool
  parecerFavoravelDaFiscalizacao : Bool
  compreendidoNoComercioDaSociedade : Bool
  vantagemEspecialAoAdministrador : Bool

/-- Source: DL 262/1986 [anexo] art. 397 n.º 5 (vigor 2010-05-24). Act within the company's own trade that gives the director no special
advantage. -/
def excepcao397 (c : Circunstancias397) : Bool :=
  c.compreendidoNoComercioDaSociedade && !c.vantagemEspecialAoAdministrador

/-- Source: DL 262/1986 [anexo] art. 397 n.º 2 (vigor 2010-05-24). Prior authorization of the board, without the vote of the director
concerned, and favourable opinion of the conselho fiscal or the comissão de auditoria. -/
def autorizado397 (c : Circunstancias397) : Bool :=
  c.autorizacaoPreviaDoConselho && !c.interessadoVotou && c.parecerFavoravelDaFiscalizacao

/-- Source: DL 262/1986 [anexo] art. 397 n.ºs 1, 2, 3, 5 (vigor 2010-05-24). Treatment of an act made directly or through another person.
n.º 5 sets aside n.ºs 2 and 3, so it does not lift the prohibition of n.º 1 for the company itself, but it does lift the extension
of n.º 1 to companies in a control or group relation. -/
def regime397 (a : Acto397) (p : Parte397) (c : Circunstancias397) : Regime397 :=
  if p = .sociedadeEmDominioOuGrupo ∧ excepcao397 c = true then .permitido
  else if proibido397 a then .proibido
  else if excepcao397 c || autorizado397 c then .permitido
  else .nulo

/-- Source: DL 262/1986 [anexo] art. 397 n.ºs 4, 5 (vigor 2010-05-24). The annual report of the board lists the authorizations given under
n.º 2, and that of the supervisory body its opinions on them, except for the acts of n.º 5. -/
def mencaoNosRelatorios397 (c : Circunstancias397) : Bool := c.autorizacaoPreviaDoConselho && !excepcao397 c

/-- A loan in the ordinary trade of the lender and without special advantage is prohibited if the lender is the director's own
company, and permitted if it is a company in the same group. -/
theorem emprestimo_no_comercio_proprio (c : Circunstancias397) (h : excepcao397 c = true) :
    regime397 .emprestimoOuCredito .propriaSociedade c = .proibido ∧
      regime397 .emprestimoOuCredito .sociedadeEmDominioOuGrupo c = .permitido := by
  simp [regime397, proibido397, h]

/-! ## CSC 398 — other activities of directors -/

/-- Source: DL 262/1986 [anexo] art. 398 n.º 1 (vigor 2006-06-30). During the period of designation a director cannot work, under a
contract of employment or for services, in the company or one in a control or group relation, nor conclude such a contract for
when the office ends. -/
def vedado398 (noPeriodoDaDesignacao naSociedadeDominioOuGrupo exerceFuncoesPorContratoDeTrabalho
    celebraContratoParaDepoisDaCessacao : Bool) : Bool :=
  noPeriodoDaDesignacao && naSociedadeDominioOuGrupo &&
    (exerceFuncoesPorContratoDeTrabalho || celebraContratoParaDepoisDaCessacao)

/-- Effect of the designation on an earlier contract. -/
inductive Efeito398 | extingueSe | suspendeSe | semRegraNoTexto
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 398 n.º 2 (vigor 2006-06-30). The contract ends if concluded less than one year before the
designation, and is suspended if it has lasted more than that year. -/
def efeito398 (celebracao designacao : Date) : Efeito398 :=
  if designacao.toDays < (addMonths celebracao 12).toDays then .extingueSe
  else if (addMonths celebracao 12).toDays < designacao.toDays then .suspendeSe
  else .semRegraNoTexto

/-- Source: DL 262/1986 [anexo] art. 398 n.º 5 (vigor 2006-06-30). By 254 n.º 2, an activity competes if it is within the object of the
company and the company carries it on or has resolved to do so. -/
def concorrente398 (noObjectoDaSociedade exercidaPelaSociedade exercicioDeliberado : Bool) : Bool :=
  noObjectoDaSociedade && (exercidaPelaSociedade || exercicioDeliberado)

/-- Source: DL 262/1986 [anexo] art. 398 n.º 3 (vigor 2006-06-30). Without authorization of the general meeting a director cannot carry on
a competing activity, on his own or another's account, hold office in a competitor, or be designated on its behalf. -/
def concorrenciaProibida398 (autorizadoPelaAssembleia actividadeConcorrente funcoesEmSociedadeConcorrente
    designadoPorContaDeConcorrente : Bool) : Bool :=
  !autorizadoPelaAssembleia && (actividadeConcorrente || funcoesEmSociedadeConcorrente || designadoPorContaDeConcorrente)

/-- Source: DL 262/1986 [anexo] art. 398 n.º 4 (vigor 2006-06-30). The authorization must define the director's access to sensitive
information. -/
def autorizacaoCompleta398 (autorizado defineAcessoAInformacaoSensivel : Bool) : Bool :=
  autorizado && defineAcessoAInformacaoSensivel

/-- Source: DL 262/1986 [anexo] art. 398 n.º 5 (vigor 2006-06-30). By 254 n.º 5, a breach of the prohibition is just cause for removal
and obliges the director to compensate the loss: (just cause, compensation). -/
def consequencias398 (violacao : Bool) (prejuizo : Cents) : Bool × Cents := (violacao, if violacao then prejuizo else 0)

/-- Source: DL 262/1986 [anexo] art. 398 n.º 5 (vigor 2006-06-30). By 254 n.º 6, the rights of the company lapse 90 days after all the
shareholders know of the activity and in any case five years after it began; both ends pass from a
Sunday or holiday. -/
def prescrito398 (conhecimentoDeTodos : Option Date) (inicioDaActividade hoje : Date) : Bool :=
  conhecimentoDeTodos.any (fun c => !actoEmPrazo c 90 hoje) ||
    !ate (passaFim (addMonths inicioDaActividade 60)) hoje

/-- The five years from 9 March 2020 end on Sunday, 9 March 2025, and so do the 90 days from 9
December 2024: the last day is Monday, the 10th. -/
example : [none, some ⟨2024, 12, 9⟩].map (fun k =>
      (prescrito398 k ⟨2020, 3, 9⟩ ⟨2025, 3, 10⟩, prescrito398 k ⟨2020, 3, 9⟩ ⟨2025, 3, 11⟩)) =
    [(false, true), (false, true)] := by
  decide +kernel

/-! ## CSC 400 — suspension of directors -/

/-- Source: DL 262/1986 [anexo] art. 400 n.º 1 (vigor 2006-06-30). The conselho fiscal or the comissão de auditoria may suspend a director:
health that prevents him for a time; or other personal circumstances that prevent him for presumably more than 60 days, if he
asks for it or the body finds that the interest of the company requires it. -/
def podeSuspender400 (saudeImpossibilitaTemporariamente outrasCircunstanciasObstam : Bool) (diasPresumiveis : Nat)
    (administradorSolicitou interesseDaSociedadeExige : Bool) : Bool :=
  saudeImpossibilitaTemporariamente ||
    (outrasCircunstanciasObstam && decide (60 < diasPresumiveis) && (administradorSolicitou || interesseDaSociedadeExige))

inductive Situacao400 | poder | direito | deverQuePressupoeExercicio | deverQueNaoPressupoeExercicio
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 400 n.º 2 (vigor 2006-06-30). What is suspended: what the contract says; if silent, all powers,
rights and duties except the duties that do not presuppose the actual exercise of the office. -/
def ficaSuspenso400 (contrato : Option (Situacao400 → Bool)) (s : Situacao400) : Bool :=
  match contrato with
  | some regra => regra s
  | none => decide (s ≠ .deverQueNaoPressupoeExercicio)

/-! ## CSC 401 — supervening incapacity -/

/-- Source: DL 262/1986 [anexo] art. 401 (vigor 2006-06-30). On day `hoje` the conselho fiscal or the comissão de auditoria must declare
the end of office: an incapacity or incompatibility that would have barred the designation arose after it, and in 30 days
the director neither left office nor removed the incompatibility. -/
def deveDeclararTermo401 (impediriaADesignacao : Bool) (ocorrencia : Date) (deixouOCargoOuRemoveu : Option Date)
    (hoje : Date) : Bool :=
  impediriaADesignacao && !actoEmPrazo ocorrencia 30 hoje &&
    !deixouOCargoOuRemoveu.any (actoEmPrazo ocorrencia 30)

/-! ## CSC 403 — removal of directors -/

/-- Source: DL 262/1986 [anexo] art. 403 n.ºs 1, 2 (vigor 2006-06-30). The meeting may remove a director at any time; the resolution has no
effect if it is without just cause, the director was elected under 392, and shareholders with at least 20 % of the capital
voted against. -/
def destituicaoEficaz403 (justaCausa eleitoPelasRegrasDo392 : Bool) (accoesContra capital : Nat) : Bool :=
  justaCausa || !eleitoPelasRegrasDo392 || !peloMenosPct 20 accoesContra capital

/-- Source: DL 262/1986 [anexo] art. 403 n.º 3 (vigor 2006-06-30). Shareholders with at least 10 % of the capital may ask the court for the
removal for just cause while no meeting has been called to decide on it. -/
def destituicaoJudicial403 (accoes capital : Nat) (assembleiaConvocadaParaOAssunto invocaJustaCausa : Bool) : Bool :=
  peloMenosPct 10 accoes capital && !assembleiaConvocadaParaOAssunto && invocaJustaCausa

/-- Source: DL 262/1986 [anexo] art. 403 n.º 4 (vigor 2006-06-30). Just cause: among others (`outroMotivo`), serious breach of duties or
inability for the normal exercise of the office. -/
def justaCausa403 (violacaoGraveDosDeveres inaptidao outroMotivo : Bool) : Bool :=
  violacaoGraveDosDeveres || inaptidao || outroMotivo

/-- Source: DL 262/1986 [anexo] art. 403 n.º 5 (vigor 2006-06-30). Compensation for removal without just cause: the loss, computed as
agreed or under the general law, up to the remuneration presumably due until the end of the term. -/
def indemnizacao403 (justaCausa : Bool) (danos remuneracoesAteAoFimDoPeriodo : Cents) : Cents :=
  if justaCausa then 0 else min danos remuneracoesAteAoFimDoPeriodo

/-- The minority that can elect a director (392 n.º 6, 10 %) cannot by itself protect him from removal without cause unless it
has 20 %. -/
theorem minoria_elege_mas_nao_protege (a c : Nat) (h1 : 10 * c ≤ 100 * a) (h2 : 100 * a < 20 * c) :
    minoriaDesigna392 true a c = true ∧ destituicaoEficaz403 false true a c = true := by
  simp [minoriaDesigna392, destituicaoEficaz403, peloMenosPct]; omega

/-- In the separate election, a group that may propose a list blocks such a removal alone only if it has exactly 20 %. -/
theorem grupo_protege_so_com_vinte (a c : Nat) (h : grupoProponente392 a c = true) :
    destituicaoEficaz403 false true a c = false ↔ 100 * a = 20 * c := by
  simp [grupoProponente392, destituicaoEficaz403, peloMenosPct] at *; omega

/-! ## CSC 408 — representation of the company -/

/-- Source: DL 262/1986 [anexo] art. 408 n.º 1 (vigor 2006-06-30). Directors needed to bind the company: the majority, or the smaller
number set in the contract. -/
def necessarios408 (administradores : Nat) (contrato : Option Nat) : Nat :=
  match contrato with
  | some k => if 1 ≤ k ∧ k < administradores / 2 + 1 then k else administradores / 2 + 1
  | none => administradores / 2 + 1

/-- Source: DL 262/1986 [anexo] art. 408 n.ºs 1, 2 (vigor 2006-06-30). The company is bound if the transaction was concluded or ratified by
the number of directors needed, or concluded by delegated directors within the delegation when the contract so provides. -/
def vinculada408 (administradores : Nat) (contrato : Option Nat) (concluiram ratificaram : Nat)
    (contratoPreveDelegados porDelegadosDentroDosLimites : Bool) : Bool :=
  decide (necessarios408 administradores contrato ≤ concluiram) ||
    decide (necessarios408 administradores contrato ≤ ratificaram) ||
    (contratoPreveDelegados && porDelegadosDentroDosLimites)

/-- Who sends a notification or declaration to the company, and who can receive it. -/
inductive Autor408 | terceiro | presidenteDoConselho | outroAdministrador
  deriving DecidableEq

inductive Destinatario408 | presidenteDoConselho | outroAdministrador | orgaoDeFiscalizacao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 408 n.ºs 3, 4 (vigor 2006-06-30). Third parties may address any director, whatever the contract says; a
director must address the chair of the board; the chair, the conselho fiscal or the comissão de auditoria. -/
def destinatarioValido408 : Autor408 → Destinatario408 → Bool
  | .terceiro, .presidenteDoConselho => true
  | .terceiro, .outroAdministrador => true
  | .terceiro, .orgaoDeFiscalizacao => false
  | .outroAdministrador, d => decide (d = .presidenteDoConselho)
  | .presidenteDoConselho, d => decide (d = .orgaoDeFiscalizacao)

/-! ## CSC 412 — challenge of invalid board resolutions -/

/-- Who may ask. -/
inductive Requerente412 | administrador | conselhoFiscal | accionistaComDireitoDeVoto | accionistaSemDireitoDeVoto | outro
  deriving DecidableEq

/-- The body that decides. -/
inductive Orgao412 | conselhoDeAdministracao | assembleiaGeral
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 412 n.º 1 (vigor 2006-06-30). Directors, the conselho fiscal and shareholders with the right to vote. -/
def legitimidade412 : Requerente412 → Bool
  | .administrador | .conselhoFiscal | .accionistaComDireitoDeVoto => true
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 412 n.º 1 (vigor 2006-06-30). One year from knowledge of the irregularity, and never after three years
from the date of the resolution; both ends pass from a Sunday or holiday. -/
def emPrazo412 (deliberacao conhecimento hoje : Date) : Bool :=
  ate (passaFim (addMonths conhecimento 12)) hoje &&
    ate (passaFim (addMonths deliberacao 36)) hoje

/-- Source: DL 262/1986 [anexo] art. 412 n.ºs 1, 2 (vigor 2006-06-30). The board or the general
meeting can declare the nullity of, or annul, a defective resolution at the request of those in
n.º 1 and in time. Only the periods fall away when the general meeting appraises acts of directors,
even if the matter is not in the notice. -/
def podeInvalidar412 (o : Orgao412) (apreciaActosDeAdministradores : Bool) (r : Requerente412)
    (deliberacao conhecimento hoje : Date) : Bool :=
  legitimidade412 r &&
    ((decide (o = .assembleiaGeral) && apreciaActosDeAdministradores) ||
      emPrazo412 deliberacao conhecimento hoje)

/-- n.º 2 lifts the periods, not the list of those who may ask. -/
example (d c h : Date) :
    podeInvalidar412 .assembleiaGeral true .accionistaSemDireitoDeVoto d c h = false := rfl

inductive Vicio412 | anulavel | nula
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 412 n.º 3 (vigor 2006-06-30). The general meeting may ratify a voidable resolution of the board, or
replace a null one by its own unless the matter belongs exclusively to the board. -/
def assembleiaSana412 (v : Vicio412) (competenciaExclusivaDoConselho : Bool) : Bool :=
  match v with
  | .anulavel => true
  | .nula => !competenciaExclusivaDoConselho

/-- The other reading of n.º 3: the limit of the exclusive competence applies to ratification too. -/
def assembleiaSanaRestrita412 (_ : Vicio412) (competenciaExclusivaDoConselho : Bool) : Bool := !competenciaExclusivaDoConselho

/-- Source: DL 262/1986 [anexo] art. 412 n.º 4 (vigor 2006-06-30). Directors must not carry out null resolutions or let others do so; the
text does not say it of voidable ones. -/
def execucaoVedada412 (v : Vicio412) : Bool := decide (v = .nula)

/-- The readings of n.º 3 differ only for a voidable resolution on a matter of the exclusive competence of the board. -/
theorem leituras412 (v : Vicio412) (e : Bool) :
    assembleiaSana412 v e ≠ assembleiaSanaRestrita412 v e ↔ v = .anulavel ∧ e = true := by
  cases v <;> cases e <;> decide

/-- If the irregularity becomes known after the three years, the board can never invalidate the resolution, but the general
meeting still can, at the request of those in n.º 1, when it appraises acts of directors. -/
theorem conhecimento_tardio412 (r : Requerente412) (b : Bool) (d c h : Date)
    (hr : legitimidade412 r = true)
    (h1 : (passaFim (addMonths d 36)).toDays < c.toDays) (h2 : c.toDays ≤ h.toDays) :
    podeInvalidar412 .conselhoDeAdministracao b r d c h = false ∧
      podeInvalidar412 .assembleiaGeral true r d c h = true := by
  have : ¬ h.toDays ≤ (passaFim (addMonths d 36)).toDays := by omega
  simp [podeInvalidar412, emPrazo412, ate, this, hr]

end Law.Acts.DL_262_1986.P007
