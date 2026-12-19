import Law.Common

/-!
# DL 40/2023 (transition of SEF staff after the extinction of the SEF), batch 007

## Articles formalized
art. 6 (repositioning of SEF inspectors in the PJ criminal investigation career, n.os 1 and 2: relevance of past
evaluation points by size of the pay increase; n.º 4: repositioning of vigilância e segurança staff on an identical
level or an automatically created one; n.º 6: 20-day deadline for the list), 9 (SEF workers on unpaid leave: which
ones follow the transition procedures and which go to valorização profissional), 13 (selection criteria for the
IRN, sequential application up to the annex I headcount; 10-day deadline for the expression of will), 15 (20-day
deadline for the list), 16 (afetação funcional transitória in the GNR / PSP: one year renewable once, exceptional
extension to 2026-04-09, 50 % renewal quota, 10-day deadline), 17 (same in the AIMA, without the extension), 18 (same
in the AT: five years, option between supplements, mobility requests that cannot be refused after the period,
supplements only during the mobility), 19 (pre-retirement: eligibility 55 years of age or 36 of service, six-month
window, five-day decision, effect date, benefit RBM × T / 36 with T ≤ 36), 20 (rescisão por mútuo acordo: eligibility,
six-month window, 10-day acceptance in writing, compensation, bar on new public engagements), 21 (UCFE composition:
15 + 5, 8 and up to 10 workers), 22 (PJ repositioning: next position, skipped once more when the increase is below
28,00 €).

Triaged: none (`results/triage/DL_40_2023_007.jsonl` is empty).

## Modelling choices and readings
* The entry-into-force date of the decree-law approving the AIMA organic law, the date of the art. 7 n.º 3 despacho,
  pay tables, the annex I headcount and the government contingents are parameters (not in this batch's text).
* Day counts (10, 20 days) are applied as calendar days from the trigger with `Date.addDays`; the articles do not say
  how the period is counted. Months and years are added on the calendar (`addMonths`, `addYears`); a 29 February or
  month-end start is not handled specially (the statute says nothing).
* Pay tables are lists of amounts by position, ascending (index 0 = 1.ª posição).
* Art. 6 n.º 1 b) "nível remuneratório imediatamente seguinte à remuneração base": the first PJ inspector position whose
  amount is strictly above the current base pay (`posicaoInspetor6`); none if no such position exists (the text
  does not say).
* Art. 6 n.º 2: the "acréscimo remuneratório" is the new pay minus the old pay and "o previsto para a próxima
  progressão" is the next PJ position's amount minus the new pay; both inputs. Points are kept in halves to avoid
  rounding (`pontosRelevantesX2` returns twice the points that count).
* Art. 6 n.º 4 b): the auto-created position carries the current base pay, but not below the first position of the
  category ("de nível remuneratório não inferior ao da primeira posição"); when the base is below the first position
  the two conditions cannot both hold and we read the floor as prevailing (`remuneracaoSeguranca6`).
* Art. 9: n.º 3 (other unpaid leaves → valorização profissional) and n.º 4 (unpaid leaves in the investigation and
  fiscalization careers → chapters II and III) overlap literally for an inspector on a long leave; n.º 4 is read as the
  special rule (`destinoLicenca9`). The worker stays on leave in every case (n.º 1).
* Art. 13 n.º 1 b): the four criteria are tiers applied in order: i) expressed will (greatest seniority first),
  ii) SEF desk in a Loja do Cidadão, iii) exclusive public-desk work, iv) everyone else, each of ii)–iv) by least
  seniority. A worker is selected when fewer than the headcount precede them; ties within a tier are not settled by
  the text (`selecionado13`). N.º 1 a) (passport functions) is selected without the sequential criteria.
* Art. 16 n.º 3: the end date is start + 1 year, or + 2 years if renewed, extended to 2026-04-09 when earlier; the
  extension is read as applying whether or not the renewal took place.
* Art. 19 n.º 4: "expressão em anos do número de meses" is months / 12 capped at 36 years, so benefit =
  RBM × min(months, 432) / 432 floored to the cent. Eligibility combines the n.º 1 categories with the n.º 2 age /
  service condition.
* Art. 20 n.º 2: compensation = monthly permanent pay × the months left until the legal retirement age (input); the
  yearly January instalment is the monthly pay × that year's months.

## Notes (not findings)
* Art. 6 n.º 2: the points that count fall as the increase grows (all → half → none) and the thresholds are cliffs:
  one cent more of increase can cost half or all of the points (`cliff6_metade`, `cliff6_nenhum`). This is the design
  of the rule.
* Art. 19 n.os 4 and 5: n.º 4 takes the RBM "à data do requerimento", n.º 5 refers to the escalão "à data da entrada
  em vigor" of the AIMA decree-law. They give different amounts if the worker progressed in between
  (`leituras19_diferem`); n.º 5 is read as the special rule fixing the reference (`prestacaoPreReforma19` takes the
  base of the n.º 5 escalão). Since the request must fall in the six months after that entry into force, the gap is
  narrow.
* Art. 19 / 20: a worker with exactly 36 years of service gets the full RBM (`preReforma19_36anos_integral`).
* Art. 16 vs 17: only the GNR / PSP regime has the 2026 extension; for the same start and renewal the art. 16 end is
  never earlier (`fim16_ge_fim17`).
* Art. 22 n.º 2 skips one more position only "quando exista": a worker already one below the top stays at the top.
* Art. 6 n.º 2, 3 and art. 16 n.º 9 e): the equivalence of evaluation scales (Portaria 634/2015, PJ 1983 regulations)
  is not in the DB text of this batch and is not modelled.

## Findings
None.

## Left out
Art. 6 n.os 3, 5, 7, 8 (scale equivalence, approval by despacho, content of the list, effect date = despacho input);
art. 15 n.º 1, art. 16 n.os 1, 2, 4, 7, 8, 10, 11, art. 17 n.os 1, 2, 4, 7, 8, 10, 11, art. 18 n.os 2, 4, 6, 8, 9
(definitions, competence, publicity, discipline and direction); art. 21 n.º 2 and the content of the UCFE functions.
-/

namespace Law.Acts.DL_40_2023.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` years (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Add `k` months (same day). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  { t with y := t.y + z / 12, m := z % 12 + 1 }

/-! ## Art. 6 — repositioning of SEF staff in the PJ -/

/-- SEF investigation and fiscalization career categories. -/
inductive CategoriaSEF
  | inspetorCoordenadorSuperior
  | inspetorCoordenador
  | inspetorChefe
  | inspetor
  deriving DecidableEq, Repr

/-- PJ criminal investigation career categories. -/
inductive CategoriaPJ
  | coordenadorSuperiorIC
  | coordenadorIC
  | inspetorChefe
  | inspetor
  deriving DecidableEq, Repr

/-- Source: DL 40/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Destination PJ category of each SEF category. -/
def categoriaDestino6 : CategoriaSEF → CategoriaPJ
  | .inspetorCoordenadorSuperior => .coordenadorSuperiorIC
  | .inspetorCoordenador => .coordenadorIC
  | .inspetorChefe => .inspetorChefe
  | .inspetor => .inspetor

/-- Index of the first position in an ascending table whose amount is strictly above `base`. -/
def primeiraAcima (tabela : List Cents) (base : Cents) : Option Nat :=
  tabela.findIdx? (fun v => decide (base < v))

/-- Source: DL 40/2023 [decreto] art. 6 n.º 1 a), b) (vigor 1900-01-01). Pay position (0 = 1.ª posição) in the PJ
category: 1.ª posição for the three senior categories; for inspetor, the level immediately above the base pay held on
the AIMA entry-into-force date in the PJ inspector table (none if the table has no higher level). -/
def posicaoInspetor6 (cat : CategoriaSEF) (tabelaInspetorPJ : List Cents) (baseNaEntrada : Cents) : Option Nat :=
  match cat with
  | .inspetor => primeiraAcima tabelaInspetorPJ baseNaEntrada
  | _ => some 0

/-- How the SEF evaluation points count in the new career. -/
inductive RelevanciaPontos
  | nenhum
  | metade
  | totalidade
  deriving DecidableEq, Repr

/-- Source: DL 40/2023 [decreto] art. 6 n.º 2 a), b) i), ii) (vigor 1900-01-01). With increase `acr` and the
increase of the next progression `prox`: above `prox` the points do not count; above half of `prox` (and ≤ `prox`)
half count; at most half of `prox`, all count. -/
def relevancia6 (acr prox : Cents) : RelevanciaPontos :=
  if acr > prox then .nenhum
  else if 2 * acr > prox then .metade
  else .totalidade

/-- Source: DL 40/2023 [decreto] art. 6 n.º 2 b) i), ii) (vigor 1900-01-01). Twice the SEF points that count
(halves kept exact). -/
def pontosRelevantesX2 (acr prox : Cents) (pontosSEF : Nat) : Nat :=
  match relevancia6 acr prox with
  | .nenhum => 0
  | .metade => pontosSEF
  | .totalidade => 2 * pontosSEF

/-- The points that count never grow with the increase. -/
theorem pontos6_antimonotone (a b prox : Cents) (p : Nat) (h : a ≤ b) :
    pontosRelevantesX2 b prox p ≤ pontosRelevantesX2 a prox p := by
  unfold pontosRelevantesX2 relevancia6
  unfold Cents at *
  by_cases h1 : b > prox <;> by_cases h2 : 2 * b > prox <;> by_cases h3 : a > prox <;>
    by_cases h4 : 2 * a > prox <;> simp [h1, h2, h3, h4] <;> omega

/-- Cliff at half of the next progression: one cent more loses half of the points. -/
theorem cliff6_metade (prox : Cents) (p : Nat) (hp : 0 < prox) (heven : prox % 2 = 0) :
    pontosRelevantesX2 (prox / 2) prox p = 2 * p ∧ pontosRelevantesX2 (prox / 2 + 1) prox p = p := by
  unfold pontosRelevantesX2 relevancia6
  unfold Cents at *
  have h1 : ¬ prox / 2 > prox := by omega
  have h2 : ¬ 2 * (prox / 2) > prox := by omega
  have h3 : ¬ prox / 2 + 1 > prox := by omega
  have h4 : 2 * (prox / 2 + 1) > prox := by omega
  simp [h1, h2, h3, h4]

/-- Cliff at the next progression: one cent more loses all the points. -/
theorem cliff6_nenhum (prox : Cents) (p : Nat) (hp : 0 < prox) :
    pontosRelevantesX2 prox prox p = p ∧ pontosRelevantesX2 (prox + 1) prox p = 0 := by
  unfold pontosRelevantesX2 relevancia6
  unfold Cents at *
  have h1 : ¬ prox > prox := by omega
  have h2 : 2 * prox > prox := by omega
  have h3 : prox + 1 > prox := by omega
  simp [h1, h2, h3]

/-- Repositioning of a vigilância e segurança worker: a position of the table or an automatically created one. -/
inductive Reposicionamento
  | existente (idx : Nat)
  | criada (montante : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 40/2023 [decreto] art. 6 n.º 4 a), b) (vigor 1900-01-01). Position with an identical amount if one
exists; otherwise an automatically created position with the current base pay, not below the first position. -/
def reposicionamentoSeguranca6 (tabela : List Cents) (base : Cents) : Reposicionamento :=
  match tabela.findIdx? (fun v => decide (v = base)) with
  | some i => .existente i
  | none => .criada (max base (tabela.headD base))

/-- Pay that results from `reposicionamentoSeguranca6`. -/
def remuneracaoSeguranca6 (tabela : List Cents) (base : Cents) : Cents :=
  match reposicionamentoSeguranca6 tabela base with
  | .existente i => tabela.getD i base
  | .criada m => m

/-- Art. 6 n.º 4 never lowers the base pay. -/
theorem seguranca6_sem_perda (tabela : List Cents) (base : Cents) :
    base ≤ remuneracaoSeguranca6 tabela base := by
  unfold remuneracaoSeguranca6 reposicionamentoSeguranca6
  cases h : tabela.findIdx? (fun v => decide (v = base)) with
  | none => exact Int.le_max_left _ _
  | some i =>
    simp only
    have := List.findIdx?_eq_some_iff_getElem.mp h
    obtain ⟨hlt, hv, _⟩ := this
    simp at hv
    simp [List.getD, List.getElem?_eq_getElem hlt, hv]

/-- Source: DL 40/2023 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Last day to notify and publish the nominative
list: 20 days from the AIMA decree-law's entry into force. -/
def prazoLista6 (entradaAIMA : Date) : Date := entradaAIMA.addDays 20

/-! ## Art. 9 — SEF workers on unpaid leave -/

/-- Kind of leave of a SEF worker. -/
structure Licenca9 where
  interessePublico : Bool
  duracaoMeses : Nat
  acompanhamentoConjugeEstrangeiro : Bool
  organismoInternacional : Bool
  carreiraInvestigacaoFiscalizacao : Bool
  deriving Repr

/-- Destination of a worker on leave (besides staying on leave). -/
inductive Destino9
  | transicaoReafetacao
  | valorizacaoProfissional
  deriving DecidableEq, Repr

/-- Source: DL 40/2023 [decreto] art. 9 n.º 2 a)–d) (vigor 1900-01-01). Leaves covered by the transition
procedures: public interest; under one year; accompanying a spouse abroad under two years; international bodies. -/
def abrangida9n2 (l : Licenca9) : Bool :=
  l.interessePublico || l.duracaoMeses < 12 ||
  (l.acompanhamentoConjugeEstrangeiro && l.duracaoMeses < 24) || l.organismoInternacional

/-- Source: DL 40/2023 [decreto] art. 9 n.os 1–4 (vigor 1900-01-01). The worker stays on leave (n.º 1); covered leaves
(n.º 2) and leaves in the investigation and fiscalization careers (n.º 4) follow chapters II and III; other unpaid
leaves go to valorização profissional on the merger's conclusion (n.º 3). -/
def destinoLicenca9 (l : Licenca9) : Destino9 :=
  if abrangida9n2 l || l.carreiraInvestigacaoFiscalizacao then .transicaoReafetacao
  else .valorizacaoProfissional

/-- N.os 3 and 4 overlap literally: an inspector on a two-year private leave is "não abrangida pelo número
anterior" (n.º 3) and in the investigation career (n.º 4); the special rule (n.º 4) is applied. -/
theorem n3_n4_sobrepostos :
    let l : Licenca9 := ⟨false, 24, false, false, true⟩
    abrangida9n2 l = false ∧ destinoLicenca9 l = .transicaoReafetacao := by decide

/-! ## Art. 13 — selection for the IRN -/

/-- A candidate for the IRN public-desk functions (art. 13 n.º 1 b)). -/
structure Candidato13 where
  manifestouVontade : Bool
  lojaCidadao : Bool
  exclusivoAtendimento : Bool
  antiguidadeDias : Nat
  deriving Repr

/-- Tier of the sequential criteria (0 = i), 3 = iv)). -/
def escalao13 (c : Candidato13) : Nat :=
  if c.manifestouVontade then 0
  else if c.lojaCidadao then 1
  else if c.exclusivoAtendimento then 2
  else 3

/-- Source: DL 40/2023 [decreto] art. 13 n.º 1 b) i)–iv) (vigor 1900-01-01). `a` comes strictly before `b`: lower
tier, or same tier with greater seniority in tier i) and lesser seniority in tiers ii)–iv). -/
def precede13 (a b : Candidato13) : Bool :=
  escalao13 a < escalao13 b ||
  (escalao13 a == escalao13 b &&
    (if escalao13 a == 0 then a.antiguidadeDias > b.antiguidadeDias else a.antiguidadeDias < b.antiguidadeDias))

/-- Source: DL 40/2023 [decreto] art. 13 n.º 1 b) (vigor 1900-01-01). A candidate is selected when fewer than the
annex I headcount precede them in the sequential order. -/
def selecionado13 (pool : List Candidato13) (quota : Nat) (c : Candidato13) : Bool :=
  decide ((pool.filter (fun o => precede13 o c)).length < quota)

/-- Whoever expressed the will to stay in the same locality comes before everyone who did not. -/
theorem vontade_primeiro (a b : Candidato13) (ha : a.manifestouVontade = true) (hb : b.manifestouVontade = false) :
    precede13 a b = true := by
  unfold precede13 escalao13
  simp [ha, hb]
  split <;> (try split) <;> omega

/-- Source: DL 40/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Last day for the expression of will: 10 days from
the AIMA decree-law's entry into force. -/
def prazoManifestacao13 (entradaAIMA : Date) : Date := entradaAIMA.addDays 10

/-! ## Art. 15 — nominative list -/

/-- Source: DL 40/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Last day to notify and publish the list of
arts. 12 to 14: 20 days from the AIMA decree-law's entry into force (same as art. 6 n.º 6). -/
def prazoLista15 (entradaAIMA : Date) : Date := entradaAIMA.addDays 20

/-! ## Arts. 16 to 18 — afetação funcional transitória -/

/-- Exceptional extension date of the GNR / PSP regime. -/
def prorrogacao16 : Date := ⟨2026, 4, 9⟩

/-- Source: DL 40/2023 [decreto] art. 16 n.º 3 (vigor 2025-10-29). End of the GNR / PSP afetação: one year from the
despacho, two if renewed, exceptionally extended to 9 April 2026. -/
def fimAfetacao16 (inicio : Date) (renovada : Bool) : Date :=
  let base := addYears inicio (if renovada then 2 else 1)
  if base < prorrogacao16 then prorrogacao16 else base

/-- Source: DL 40/2023 [decreto] art. 17 n.º 3 (vigor 1900-01-01). End of the AIMA afetação: one year from the
despacho, two if renewed. -/
def fimAfetacao17 (inicio : Date) (renovada : Bool) : Date :=
  addYears inicio (if renovada then 2 else 1)

/-- Source: DL 40/2023 [decreto] art. 18 n.º 3 (vigor 1900-01-01). End of the AT afetação: five years from the
despacho. -/
def fimAfetacao18 (inicio : Date) : Date := addYears inicio 5

/-- Source: DL 40/2023 [decreto] art. 16 n.º 6 (vigor 2025-10-29). The renewal covers at most 50 % of the maximum
number of workers of the first year. -/
def renovacaoDentroQuota16 (renovados maxPrimeiroAno : Nat) : Bool := decide (2 * renovados ≤ maxPrimeiroAno)

/-- Source: DL 40/2023 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Same 50 % quota for the AIMA renewal. -/
def renovacaoDentroQuota17 (renovados maxPrimeiroAno : Nat) : Bool := decide (2 * renovados ≤ maxPrimeiroAno)

/-- Source: DL 40/2023 [decreto] art. 16 n.º 5 (vigor 2025-10-29). Last day for the list of workers assigned to each
force: 10 days from publication of the art. 6 n.º 5 list. -/
def prazoLista16 (publicacaoLista6 : Date) : Date := publicacaoLista6.addDays 10

/-- Source: DL 40/2023 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Same 10-day deadline for the AIMA list. -/
def prazoLista17 (publicacaoLista6 : Date) : Date := publicacaoLista6.addDays 10

/-- Source: DL 40/2023 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Same 10-day deadline for the AT list. -/
def prazoLista18 (publicacaoLista6 : Date) : Date := publicacaoLista6.addDays 10

/-- Source: DL 40/2023 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Only inspetor coordenador and inspetor
coordenador superior are covered by the AIMA regime. -/
def abrangido17 (c : CategoriaSEF) : Bool :=
  c == .inspetorCoordenador || c == .inspetorCoordenadorSuperior

/-- Source: DL 40/2023 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Same categories for the AT regime. -/
def abrangido18 (c : CategoriaSEF) : Bool :=
  c == .inspetorCoordenador || c == .inspetorCoordenadorSuperior

/-- The art. 16 regime never ends before the art. 17 one started on the same date with the same renewal. -/
theorem fim16_ge_fim17 (inicio : Date) (r : Bool) : fimAfetacao17 inicio r ≤ fimAfetacao16 inicio r := by
  unfold fimAfetacao16 fimAfetacao17
  generalize addYears inicio (if r = true then 2 else 1) = b
  by_cases h : b < prorrogacao16
  · rw [if_pos h]; exact Nat.le_of_lt h
  · rw [if_neg h]; exact Nat.le_refl _

/-- Which supplements the AT-assigned worker opted for (art. 18 n.º 7 b)). -/
inductive Suplementos18
  | pj
  | at
  deriving DecidableEq, Repr

/-- Source: DL 40/2023 [decreto] art. 18 n.º 7 a), b) (vigor 1900-01-01). Monthly pay in the AT: base pay of the
category of origin plus the chosen career's supplements. -/
def remuneracaoAT18 (baseOrigem supPJ supAT : Cents) (opcao : Suplementos18) : Cents :=
  baseOrigem + (match opcao with | .pj => supPJ | .at => supAT)

/-- Source: DL 40/2023 [decreto] art. 18 n.º 11 (vigor 1900-01-01). After the five-year period, an intercareer
mobility request to the AT inspection career by a worker in this regime cannot be refused (on `data`). -/
def mobilidadeIrrecusavel18 (inicio data : Date) (emAfetacao : Bool) : Bool :=
  emAfetacao && decide (fimAfetacao18 inicio ≤ data)

/-- Source: DL 40/2023 [decreto] art. 18 n.º 12 (vigor 1900-01-01). AT supplements are due only while in the
intercareer mobility. -/
def suplementosATMobilidade18 (emMobilidade : Bool) (supAT : Cents) : Cents :=
  if emMobilidade then supAT else 0

/-! ## Art. 19 — pre-retirement -/

/-- Source: DL 40/2023 [decreto] art. 19 n.os 1, 2 (vigor 1900-01-01). Eligibility: inspetor coordenador or
coordenador superior, aged 55 or more or with 36 years of service, requesting within six months of the AIMA
decree-law's entry into force. -/
def elegivelPreReforma19 (c : CategoriaSEF) (idade anosServico : Nat) (entradaAIMA requerimento : Date) : Bool :=
  (c == .inspetorCoordenador || c == .inspetorCoordenadorSuperior) &&
  (decide (55 ≤ idade) || decide (36 ≤ anosServico)) &&
  decide (entradaAIMA ≤ requerimento) && decide (requerimento ≤ addMonths entradaAIMA 6)

/-- Source: DL 40/2023 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Last day of the five-day decision period. -/
def prazoDecisao19 (apresentacao : Date) : Date := apresentacao.addDays 5

/-- Source: DL 40/2023 [decreto] art. 19 n.º 3 a), b) (vigor 1900-01-01). Effect date: the art. 7 n.º 3 despacho, or
the earlier despacho determining the pre-retirement. -/
def efeitosPreReforma19 (despachoArt7 despachoPreReforma : Date) : Date :=
  if despachoPreReforma < despachoArt7 then despachoPreReforma else despachoArt7

/-- Source: DL 40/2023 [decreto] art. 19 n.os 4, 5 (vigor 1900-01-01). Monthly benefit RBM × T / 36, with T the
months of CGA service in years capped at 36: RBM × min(months, 432) / 432, floored to the cent. -/
def prestacaoPreReforma19 (rbm : Cents) (mesesServico : Nat) : Cents :=
  rbm * (min mesesServico 432 : Nat) / 432

/-- With 36 years of service the full RBM is paid. -/
theorem preReforma19_36anos_integral (rbm : Cents) (m : Nat) (h : 432 ≤ m) :
    prestacaoPreReforma19 rbm m = rbm := by
  unfold prestacaoPreReforma19
  rw [Nat.min_eq_right h]
  simp

/-- The benefit never exceeds the RBM (for a non-negative RBM). -/
theorem preReforma19_le_rbm (rbm : Cents) (m : Nat) (h : 0 ≤ rbm) : prestacaoPreReforma19 rbm m ≤ rbm := by
  unfold prestacaoPreReforma19
  have hm : ((min m 432 : Nat) : Int) ≤ 432 := by omega
  have : rbm * ((min m 432 : Nat) : Int) ≤ rbm * 432 := Int.mul_le_mul_of_nonneg_left hm h
  have h2 : rbm * ((min m 432 : Nat) : Int) / 432 ≤ rbm * 432 / 432 := Int.ediv_le_ediv (by decide) this
  simpa using h2

/-- N.º 4 (RBM at the request date) and n.º 5 (escalão at the AIMA entry into force) differ when the worker
progressed in between. -/
theorem leituras19_diferem :
    prestacaoPreReforma19 300000 432 ≠ prestacaoPreReforma19 310000 432 := by decide

/-! ## Art. 20 — rescisão por mútuo acordo -/

/-- Source: DL 40/2023 [decreto] art. 20 n.os 1, 4 (vigor 1900-01-01). Eligibility: inspetor coordenador or
coordenador superior, aged 55 or more or with 36 years of service, request within six months of the AIMA decree-law's
entry into force. -/
def elegivelRescisao20 (c : CategoriaSEF) (idade anosServico : Nat) (entradaAIMA requerimento : Date) : Bool :=
  (c == .inspetorCoordenador || c == .inspetorCoordenadorSuperior) &&
  (decide (55 ≤ idade) || decide (36 ≤ anosServico)) &&
  decide (entradaAIMA ≤ requerimento) && decide (requerimento ≤ addMonths entradaAIMA 6)

/-- Source: DL 40/2023 [decreto] art. 20 n.os 2, 3 (vigor 1900-01-01). Compensation: the permanent monthly pay (at the
level of the AIMA entry into force) times the months left until the legal retirement age. -/
def compensacao20 (mensalPermanente : Cents) (mesesAteReforma : Nat) : Cents :=
  mensalPermanente * mesesAteReforma

/-- Source: DL 40/2023 [decreto] art. 20 n.º 2 (vigor 1900-01-01). January instalment: the months of that year
until the legal retirement age. -/
def parcelaJaneiro20 (mensalPermanente : Cents) (mesesNoAno : Nat) : Cents :=
  mensalPermanente * (min mesesNoAno 12 : Nat)

/-- Source: DL 40/2023 [decreto] art. 20 n.os 5, 6 (vigor 1900-01-01). The agreement takes effect only if the
acceptance is written and communicated within 10 days of notification; otherwise it is deemed refused. -/
def acordoEfetivado20 (notificacao comunicacao : Date) (escrita : Bool) : Bool :=
  escrita && decide (notificacao ≤ comunicacao) && decide (comunicacao ≤ notificacao.addDays 10)

/-- Source: DL 40/2023 [decreto] art. 20 n.º 7 (vigor 1900-01-01). After acceptance the worker may not take up any
new engagement (employment or services) with the State, regional and local administrations, their public companies
or other public bodies. -/
def novoVinculoPublicoPermitido20 (aceitou : Bool) (entidadePublica : Bool) : Bool :=
  !(aceitou && entidadePublica)

/-! ## Art. 21 — UCFE -/

/-- Workers placed in the UCFE under art. 21 n.º 1 b) to d). -/
structure UCFE21 where
  inspetoresETIAS : Nat
  geraisETIAS : Nat
  informatica : Nat
  geraisOutrasUnidades : Nat
  deriving Repr

/-- Source: DL 40/2023 [decreto] art. 21 n.º 1 b), c), d) (vigor 1900-01-01). 15 inspectors and 5 general-career
staff for the ETIAS unit, 8 IT staff, and up to 10 general-career staff from other units. -/
def composicaoValida21 (u : UCFE21) : Bool :=
  u.inspetoresETIAS == 15 && u.geraisETIAS == 5 && u.informatica == 8 && decide (u.geraisOutrasUnidades ≤ 10)

/-- Paragraphs b) to d) place between 28 and 38 workers. -/
theorem ucfe21_limites (u : UCFE21) (h : composicaoValida21 u = true) :
    28 ≤ u.inspetoresETIAS + u.geraisETIAS + u.informatica + u.geraisOutrasUnidades ∧
    u.inspetoresETIAS + u.geraisETIAS + u.informatica + u.geraisOutrasUnidades ≤ 38 := by
  unfold composicaoValida21 at h
  simp at h
  omega

/-! ## Art. 22 — PJ repositioning -/

/-- Increase threshold of art. 22 n.º 2: 28,00 €. -/
def limiarAcrescimo22 : Cents := 2800

/-- Source: DL 40/2023 [decreto] art. 22 n.os 1, 2 (vigor 1900-01-01). From position `p` held on 31 December 2021
(index in the category table), move to `p + 1`; if the increase is below 28,00 €, to `p + 2` when it exists. Returns
the new position (unchanged if `p` is the top). -/
def reposicionamento22 (tabela : List Cents) (p : Nat) : Nat :=
  if p + 1 < tabela.length then
    if tabela.getD (p + 1) 0 - tabela.getD p 0 < limiarAcrescimo22 ∧ p + 2 < tabela.length then p + 2 else p + 1
  else p

/-- Example: a 20 € step is skipped, a 50 € step is not. -/
example : reposicionamento22 [100000, 102000, 107000] 0 = 2 := by decide
example : reposicionamento22 [100000, 105000, 107000] 0 = 1 := by decide

/-- Below the top, art. 22 always moves at least one position and at most two. -/
theorem reposicionamento22_avanca (t : List Cents) (p : Nat) (h : p + 1 < t.length) :
    p + 1 ≤ reposicionamento22 t p ∧ reposicionamento22 t p ≤ p + 2 := by
  unfold reposicionamento22
  simp only [h, if_true]
  split <;> omega

end Law.Acts.DL_40_2023.P007
