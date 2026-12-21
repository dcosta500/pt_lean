import Law.Common

/-!
# Portaria 247/2025 (LEADER / local development support, PEPAC), part 13

## Articles formalized
Decreto: 5 (definitions: al. v) "not materially concluded" = physical and financial execution ≤ 50 %; al. gg) net job
creation), 10 (operations, chapter II: € 2 000–€ 50 000 band, irrigation conditions of n.os 3–6), 11, 18, 25, 33, 41
(temporal eligibility of expenses: floor 1 January 2023, pre-application expenses only in the first payment request
within 60 days of the signature of the termo de aceitação; 33 n.º 4 cap of € 4 056 on travel per farm holder),
16, 23, 30, 38 (eligibility of beneficiaries with the date by which each condition must be met, the 25 % own-equity
alternative for candidates without activity and its 12,5 % / remainder phasing), 17, 24, 31, 39 (eligibility of
operations of chapters III–VI: investment bands and conditions).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`), percentages milli-percent (`Rate`, 1 % = 1000). Investment bands are inclusive at both
  ends, as the text says ("igual ou superior ... igual ou inferior").
* 5 v): "execução física e financeira igual ou inferior a 50 %" is read as both executions ≤ 50 %.
* Each beneficiary condition is given as the date from which it is satisfied (`Option Date`, `none` = never) and is
  checked against the date the article sets (submission, decision, termo de aceitação, first or last payment request).
  The documentary evidence rules (16 n.º 6 and n.º 9, 23 n.º 7, 30 n.º 8) only say how a condition is proved; they are
  folded into the corresponding input.
* Equity alternative (16 n.º 7-8, 23 n.º 8 and 10, 30 n.º 7 and 9, 38 n.º 6 and 8): own equity must cover at least
  12,5 % of the eligible cost at the first payment request and the full 25 % by the last one (`equityPhased`).
* 23 n.º 6: for candidates without activity the conditions it lists may be met up to the termo de aceitação; this
  is read as overriding the earlier dates of n.º 4 and n.º 5 for those conditions (both rules are permissive).
* 38 n.º 3 (not in difficulty) has no date in n.º 4; it is taken as a plain Boolean condition.
* "Viabilidade económica e financeira medida através do VAL" fixes no threshold: it is a `Bool` input. Likewise
  technical coherence, legal compliance, interest certified by the competent entity, plan completeness.
* Temporal eligibility (n.º 2 and 3 of 11/18/25/33/41): an expense dated before the submission must be in the first
  (non-advance) payment request, presented at most 60 calendar days after the signature of the termo (calendar-day
  reading; the article says "60 dias" and names no counting rule).
* 5 gg): the net increase is `now − average of the 6 prior monthly headcounts` (FTE at 1 800 h/year); only posts
  that meet conditions i)-v) can count, so the net creation is capped by the qualifying hires (both kept ×6 to
  avoid division). The 3-month window of iii) uses calendar-month addition with day clamping.
* 10 n.º 5 (5 % effective reduction where a water body is below good status for quantity reasons) is applied to
  irrigation investments, the subject of n.os 3–6.

## Notes (not findings)
* 10 n.º 6 exempts the listed investments from n.os 3 and 4 but not from n.º 5: an energy-efficiency-only investment
  in an existing installation touching a below-good water body still needs the 5 % effective reduction
  (`art10_n6_nao_dispensa_n5`).
* 23 n.º 4 lists alínea e) of n.º 2, which is revoked; harmless.
* 24 n.º 1 d) prices the VAL at the REFI rate on the date of submission, while 17 n.º 1 d) and 31 n.º 1 d) use the
  rate at the start of the call period; 24 also has no waiver of the coherence criterion (17 n.º 2, 10 n.º 2 do).
* 38 n.º 6 measures the 25 % on "custo total do investimento", 38 n.º 8 the 12,5 % on "custo total do investimento
  elegível"; modelled with separate bases (`equityPhasedBases`).
* 31: the three components have different bands (comercialização € 10 000–€ 250 000, cadeias curtas
  € 500–€ 300 000, mercados locais € 10 000–€ 300 000), see `art31_bandas_diferem`.

## Findings
* 16 n.º 8 (wrong reference): «O cumprimento do disposto no artigo anterior relativamente ao capital
  próprio deve ser comprovado no momento da apresentação do primeiro pedido de pagamento em, no
  mínimo, 12,5 %». The preceding article (art. 15, read from the DB) only names the beneficiaries;
  the own-equity rule is n.º 7 of art. 16 itself («o mínimo de 25 % do custo total do investimento
  elegível»), and the parallel rules (23 n.º 10, 30 n.º 9, 38 n.º 8) cite the number of their own
  article. The target is clear, so the 12,5 % interim check applies to a candidate without activity
  (`Leitura16.corrigida`). `art16_n8_leituras_diferem` only illustrates what the reference would do
  if it were followed to art. 15.

## Left out
The content of the annexes (eligible expense lists, CAE codes of anexos iii, vi, ix), the objectives of arts. 2, 21,
28, 36 and the action types of arts. 32 and 40 (inputs), definitions of art. 5 other than v) and gg) (qualitative
terms with no decidable content beyond their use as inputs), the "empresa em dificuldade" test of the EU regulations
(an input).
-/

namespace Law.Acts.Portaria_247_2025.P013

open Law

/-! ## Helpers -/

/-- Euros to cents. -/
def euros (e : Int) : Cents := e * 100

/-- Inclusive band test. -/
def inBand (lo hi x : Cents) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- Date from which a condition is satisfied; `none` = never satisfied. -/
abbrev Cumpre := Option Date

/-- The condition is satisfied on or before `lim`. -/
def cumpridaAte (c : Cumpre) (lim : Date) : Bool :=
  match c with
  | some d => decide (d ≤ lim)
  | none => false

/-- `k` calendar months later, the day clamped to the month length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Key dates of an application. -/
structure Datas where
  submissao : Date
  decisao : Date
  termoAceitacao : Date
  primeiroPP : Date
  ultimoPP : Date
  deriving Repr

/-! ## Art. 5 — definitions -/

/-- Source: Portaria 247/2025 [decreto] art. 5 al. v) (vigor 2026-09-09). An operation is "not materially concluded
nor fully executed" when its physical and financial execution are both at most 50 %. -/
def naoConcluida (execFisica execFinanceira : Rate) : Bool :=
  decide (execFisica ≤ 50000) && decide (execFinanceira ≤ 50000)

theorem naoConcluida_limite :
    naoConcluida 50000 50000 = true ∧ naoConcluida 50001 0 = false ∧ naoConcluida 0 50001 = false := by
  decide

/-- One hired worker, for art. 5 gg) i)-v). -/
structure Contratacao where
  contratoEscrito : Bool
  /-- labour link with the beneficiary or its partner / associated firms in the 12 months before the application -/
  vinculoNos12Meses : Bool
  gerenteAdminSocio : Bool
  autoempregoDesempregado : Bool
  gerenteRemuneradoEmpresaNova : Bool
  constituicaoEmpresa : Date
  primeiraDespesa : Date
  associadoOperacao : Bool
  validadoNoutraOperacao : Bool
  deriving Repr

/-- Source: Portaria 247/2025 [decreto] art. 5 al. gg) (vigor 2026-09-09). A post counts towards net job creation
only if conditions i)-v) hold (written contract; no link in the prior 12 months; not a manager/director/partner unless
self-employment of an unemployment-benefit recipient or a paid manager of a new firm whose first expense is within
3 months of incorporation; tied to the operation; not validated for another operation). -/
def postoQualifica (c : Contratacao) : Bool :=
  c.contratoEscrito && !c.vinculoNos12Meses &&
  (!c.gerenteAdminSocio || c.autoempregoDesempregado ||
    (c.gerenteRemuneradoEmpresaNova && decide (c.primeiraDespesa ≤ addMonths c.constituicaoEmpresa 3))) &&
  c.associadoOperacao && !c.validadoNoutraOperacao

/-- Source: Portaria 247/2025 [decreto] art. 5 al. gg) (vigor 2026-09-09). Net job creation, times 6: FTE headcount
(1 800 h/year) at the last payment request minus the monthly average of the 6 months before the application, capped
by the qualifying hires and floored at 0. -/
def criacaoLiquida6 (atual : Int) (anteriores : Fin 6 → Int) (contratacoes : List Contratacao) : Int :=
  let bruto := 6 * atual - (List.ofFn anteriores).foldl (· + ·) 0
  let q : Int := (contratacoes.filter postoQualifica).length
  max 0 (min bruto (6 * q))

theorem criacaoLiquida6_le_qualificados (a : Int) (p : Fin 6 → Int) (cs : List Contratacao) :
    criacaoLiquida6 a p cs ≤ 6 * ((cs.filter postoQualifica).length : Int) := by
  unfold criacaoLiquida6
  simp only
  omega

/-- A hire with a labour link in the prior 12 months never qualifies. -/
theorem vinculo_exclui (c : Contratacao) (h : c.vinculoNos12Meses = true) : postoQualifica c = false := by
  simp [postoQualifica, h]

/-! ## Common operation conditions -/

/-- Conditions shared by the operation articles. -/
structure OpBase where
  investimento : Cents
  enquadramento : Bool          -- fits the objectives / purposes article of the chapter
  noTerritorioGAL : Bool
  execFisica : Rate              -- at submission
  execFinanceira : Rate
  cumpreLegislacao : Bool
  pendenteOuFinanciado : Bool    -- pending decision, or already approved / financed by EAFRD or another EU fund
  desistencia : Bool
  deriving Repr

/-- Not double-funded unless a withdrawal was filed. -/
def semDuploFinanciamento (o : OpBase) : Bool := !o.pendenteOuFinanciado || o.desistencia

/-! ## Art. 10 — operations, chapter II -/

/-- Irrigation data for art. 10 n.os 3-6. -/
structure Regadio where
  eRegadio : Bool
  melhoria : Bool
  pgbhNotificado : Bool
  contadores : Bool
  poupancaPotencial : Rate
  massaAguaInferiorBomQuantidade : Bool
  reducaoEfetiva : Rate
  soEficienciaEnergeticaExistente : Bool
  criacaoReservatorio : Bool
  reutilizacaoSemIncidencia : Bool
  deriving Repr

/-- Source: Portaria 247/2025 [decreto] art. 10 n.º 6 (vigor 2026-09-09). Investments exempt from n.os 3 and 4. -/
def isentoN3N4 (r : Regadio) : Bool :=
  r.soEficienciaEnergeticaExistente || r.criacaoReservatorio || r.reutilizacaoSemIncidencia

/-- Source: Portaria 247/2025 [decreto] art. 10 n.º 3 (vigor 2026-09-09). Irrigation conditions (river basin plan
notified, water meters); n.º 4 at least 7,5 % potential saving for improvements; n.º 5 at least 5 % effective
reduction for below-good water bodies; n.º 6 exemption from n.os 3 and 4. -/
def regadioOK (r : Regadio) : Bool :=
  !r.eRegadio ||
  ((isentoN3N4 r || (r.pgbhNotificado && r.contadores &&
      (!r.melhoria || decide (7500 ≤ r.poupancaPotencial)))) &&
   (!r.massaAguaInferiorBomQuantidade || decide (5000 ≤ r.reducaoEfetiva)))

/-- Source: Portaria 247/2025 [decreto] art. 10 n.º 1 (vigor 2026-09-09). Eligibility of chapter II operations:
investment € 2 000–€ 50 000 and conditions a)-e); n.º 2 the coherence criterion c) can be waived by the call. -/
def elegivel10 (o : OpBase) (coerenciaTecnica dispensaCoerencia : Bool) (r : Regadio) : Bool :=
  o.enquadramento && inBand (euros 2000) (euros 50000) o.investimento &&
  o.noTerritorioGAL && naoConcluida o.execFisica o.execFinanceira &&
  (coerenciaTecnica || dispensaCoerencia) && o.cumpreLegislacao && semDuploFinanciamento o &&
  regadioOK r

/-- n.º 6 does not exempt from n.º 5. -/
theorem art10_n6_nao_dispensa_n5 (r : Regadio) (h1 : r.eRegadio = true)
    (h2 : r.massaAguaInferiorBomQuantidade = true) (h3 : r.reducaoEfetiva < 5000) :
    regadioOK r = false := by
  have h4 : decide (5000 ≤ r.reducaoEfetiva) = false := by
    simp only [decide_eq_false_iff_not]; unfold Rate at *; omega
  simp [regadioOK, h1, h2, h4]

/-! ## Temporal eligibility of expenses (arts. 11, 18, 25, 33, 41) -/

/-- Floor of temporal eligibility. -/
def pisoTemporal : Date := ⟨2023, 1, 1⟩

/-- An expense and its context. -/
structure Despesa where
  data : Date
  inicioAviso : Date             -- start of temporal eligibility set by the call
  submissao : Date
  assinaturaTermo : Date
  execFisica : Rate              -- execution of the operation at submission
  execFinanceira : Rate
  noPrimeiroPP : Bool            -- included in the first (non-advance) payment request
  dataPrimeiroPP : Date
  deriving Repr

/-- Temporal eligibility rule shared by n.º 2 and n.º 3 of the five expense articles. -/
def elegivelTemporal (e : Despesa) : Bool :=
  decide (pisoTemporal ≤ e.data) && decide (e.inicioAviso ≤ e.data) &&
  naoConcluida e.execFisica e.execFinanceira &&
  (if e.data < e.submissao then
     e.noPrimeiroPP && decide (e.dataPrimeiroPP ≤ e.assinaturaTermo.addDays 60)
   else true)

/-- Source: Portaria 247/2025 [decreto] art. 11 n.º 2 (vigor 2026-09-09). Chapter II temporal eligibility (n.º 3
pre-application expenses in the first payment request within 60 days of the termo). -/
def elegivelTemporal11 : Despesa → Bool := elegivelTemporal

/-- Source: Portaria 247/2025 [decreto] art. 18 n.º 2 (vigor 2026-09-09). Chapter III temporal eligibility (n.º 3
pre-application expenses in the first payment request within 60 days of the termo). -/
def elegivelTemporal18 : Despesa → Bool := elegivelTemporal

/-- Source: Portaria 247/2025 [decreto] art. 25 n.º 2 (vigor 2026-09-09). Chapter IV temporal eligibility (n.º 3
pre-application expenses in the first payment request within 60 days of the termo). -/
def elegivelTemporal25 : Despesa → Bool := elegivelTemporal

/-- Source: Portaria 247/2025 [decreto] art. 33 n.º 2 (vigor 2026-09-09). Chapter V temporal eligibility (n.º 3
pre-application expenses in the first payment request within 60 days of the termo). -/
def elegivelTemporal33 : Despesa → Bool := elegivelTemporal

/-- Source: Portaria 247/2025 [decreto] art. 41 n.º 2 (vigor 2026-09-09). Chapter VI temporal eligibility (n.º 3
pre-application expenses in the first payment request within 60 days of the termo). -/
def elegivelTemporal41 : Despesa → Bool := elegivelTemporal

/-- No expense dated before 1 January 2023 is ever eligible, whatever the call says. -/
theorem nunca_antes_de_2023 (e : Despesa) (h : elegivelTemporal e = true) : pisoTemporal ≤ e.data := by
  simp only [elegivelTemporal, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1

/-- Example expense dated before the application; first payment request on `pp`. -/
def despesaExemplo (pp : Date) : Despesa :=
  { data := ⟨2025, 3, 1⟩, inicioAviso := ⟨2025, 1, 1⟩, submissao := ⟨2025, 4, 1⟩,
    assinaturaTermo := ⟨2025, 9, 1⟩, execFisica := 0, execFinanceira := 0, noPrimeiroPP := true,
    dataPrimeiroPP := pp }

/-- A pre-application expense presented in the first payment request on day 61 after the termo is lost
(termo 1 September; 31 October is day 60). -/
theorem dia61_inelegivel :
    elegivelTemporal (despesaExemplo ⟨2025, 11, 1⟩) = false ∧
    elegivelTemporal (despesaExemplo ⟨2025, 10, 31⟩) = true := by
  decide

/-- Source: Portaria 247/2025 [decreto] art. 33 n.º 4 (vigor 2026-09-09). Travel support per farm holder is capped
at € 4 056 over the project: the amount admissible for a new claim given what was already supported. -/
def deslocacoesAdmissivel (jaApoiado pedido : Cents) : Cents :=
  max 0 (min pedido (euros 4056 - jaApoiado))

theorem deslocacoes_teto (a p : Cents) (ha : 0 ≤ a) (ha' : a ≤ euros 4056) :
    a + deslocacoesAdmissivel a p ≤ euros 4056 := by
  unfold deslocacoesAdmissivel euros Cents at *
  omega

/-! ## Own-equity alternative for candidates without activity -/

/-- Own equity covers ≥ 12,5 % of `base125` at the first payment request and ≥ 25 % of `base25` by the last one
(money compared exactly: 8·eq ≥ base, 4·eq ≥ base). -/
def equityPhasedBases (eq1 eqUlt base125 base25 : Cents) : Bool :=
  decide (base125 ≤ 8 * eq1) && decide (base25 ≤ 4 * eqUlt)

/-- Same base (eligible cost) for both tests. -/
def equityPhased (eq1 eqUlt custoElegivel : Cents) : Bool :=
  equityPhasedBases eq1 eqUlt custoElegivel custoElegivel

/-! ## Art. 16 — beneficiaries, chapter III -/

/-- A chapter III candidate. -/
structure Cand16 where
  pessoaColetiva : Bool
  constituida : Cumpre              -- 1 a)
  situacaoTribContrib : Cumpre      -- 1 b)
  condicoesLegais : Cumpre          -- 1 c)
  reposicoes : Cumpre               -- 1 d)
  capitaisPropriosPositivos : Cumpre  -- 2 a)
  transformacao : Bool
  caeAnexoIII : Cumpre              -- 2 b)
  semCondenacao : Cumpre            -- 2 c)
  sujeitoRCBE : Bool
  rcbe : Cumpre                     -- 2 d)
  bioOuCircular : Bool
  naoDificuldade : Cumpre           -- 3
  semAtividade : Bool
  capProprio1PP : Cents
  capProprioUltPP : Cents
  custoElegivel : Cents
  deriving Repr

/-- Readings of the cross-reference in 16 n.º 8 ("artigo anterior"). -/
inductive Leitura16 where
  | literal     -- art. 15, which has no equity rule: no interim 12,5 % check (illustration only)
  | corrigida   -- n.º 7 of art. 16, as in 23 n.º 10, 30 n.º 9, 38 n.º 8
  deriving DecidableEq, Repr

/-- Source: Portaria 247/2025 [decreto] art. 16 n.º 1 (vigor 2026-09-09). Chapter III beneficiary eligibility with the
deadlines of n.º 4 (submission) and n.º 5 (1 b) by first payment request, 2 d) by decision), the n.º 3 exclusion for
bioeconomy / circular economy, and the n.º 7 / n.º 8 equity alternative for candidates without activity. -/
def elegivel16 (lt : Leitura16) (c : Cand16) (d : Datas) : Bool :=
  let s := d.submissao
  (!c.pessoaColetiva || cumpridaAte c.constituida s) &&
  cumpridaAte c.situacaoTribContrib d.primeiroPP &&
  cumpridaAte c.condicoesLegais s && cumpridaAte c.reposicoes s &&
  (if c.semAtividade then
     match lt with
     | .corrigida => equityPhased c.capProprio1PP c.capProprioUltPP c.custoElegivel
     | .literal => decide (c.custoElegivel ≤ 4 * c.capProprioUltPP)
   else cumpridaAte c.capitaisPropriosPositivos s) &&
  (!c.transformacao || cumpridaAte c.caeAnexoIII s) &&
  cumpridaAte c.semCondenacao s &&
  (!c.sujeitoRCBE || cumpridaAte c.rcbe d.decisao) &&
  (!c.bioOuCircular || cumpridaAte c.naoDificuldade s)

/-- Example dates, all on 1 January 2026. -/
def datasExemplo : Datas :=
  let dt : Date := ⟨2026, 1, 1⟩
  ⟨dt, dt, dt, dt, dt⟩

/-- Example candidate without activity: € 25 000 own equity on € 100 000 eligible cost, but only at the last payment
request. -/
def cand16Exemplo : Cand16 :=
  { pessoaColetiva := false, constituida := none, situacaoTribContrib := some ⟨2026, 1, 1⟩,
    condicoesLegais := some ⟨2026, 1, 1⟩, reposicoes := some ⟨2026, 1, 1⟩, capitaisPropriosPositivos := none,
    transformacao := false, caeAnexoIII := none, semCondenacao := some ⟨2026, 1, 1⟩, sujeitoRCBE := false,
    rcbe := none, bioOuCircular := false, naoDificuldade := none, semAtividade := true, capProprio1PP := 0,
    capProprioUltPP := euros 25000, custoElegivel := euros 100000 }

/-- Illustration of the wrong reference of 16 n.º 8: followed to art. 15, it would let a candidate
without activity show no equity at the first payment request. The rule meant is n.º 7 of art. 16,
and under it that candidate is not eligible. -/
theorem art16_n8_leituras_diferem :
    elegivel16 .literal cand16Exemplo datasExemplo = true ∧
    elegivel16 .corrigida cand16Exemplo datasExemplo = false := by
  decide

/-! ## Art. 23 — beneficiaries, chapter IV -/

/-- A chapter IV candidate. -/
structure Cand23 where
  pessoaColetiva : Bool
  constituida : Cumpre              -- 1 a)
  situacaoTribContrib : Cumpre      -- 1 b)
  condicoesLegais : Cumpre          -- 1 c)
  reposicoes : Cumpre               -- 1 d)
  capitaisPropriosPositivos : Cumpre  -- 2 a)
  caeAnexoVI : Cumpre               -- 2 b)
  semCondenacao : Cumpre            -- 2 c)
  sujeitoRCBE : Bool
  rcbe : Cumpre                     -- 2 d)
  certificacaoPME : Cumpre          -- 2 f)
  capacidadeProfissional : Cumpre   -- 2 g)
  naoDificuldade : Cumpre           -- 3
  semAtividade : Bool
  capProprio1PP : Cents
  capProprioUltPP : Cents
  custoElegivel : Cents
  deriving Repr

/-- Source: Portaria 247/2025 [decreto] art. 23 n.º 1 (vigor 2026-09-09). Chapter IV beneficiary eligibility: n.º 4
deadlines (submission), n.º 5 (1 b) first payment request, 2 d) decision), n.º 6 (no activity: 1 a, c, d and
2 b-d by the termo), n.º 8 / n.º 10 equity alternative, n.º 9 (2 g) by the last payment request if no activity). -/
def elegivel23 (c : Cand23) (d : Datas) : Bool :=
  let s := d.submissao
  let s6 := if c.semAtividade then d.termoAceitacao else s
  (!c.pessoaColetiva || cumpridaAte c.constituida s6) &&
  cumpridaAte c.situacaoTribContrib d.primeiroPP &&
  cumpridaAte c.condicoesLegais s6 && cumpridaAte c.reposicoes s6 &&
  (if c.semAtividade then equityPhased c.capProprio1PP c.capProprioUltPP c.custoElegivel
   else cumpridaAte c.capitaisPropriosPositivos s) &&
  cumpridaAte c.caeAnexoVI s6 && cumpridaAte c.semCondenacao s6 &&
  (!c.sujeitoRCBE || cumpridaAte c.rcbe (if c.semAtividade then d.termoAceitacao else d.decisao)) &&
  cumpridaAte c.certificacaoPME s &&
  cumpridaAte c.capacidadeProfissional (if c.semAtividade then d.ultimoPP else s) &&
  cumpridaAte c.naoDificuldade s

/-! ## Art. 30 — beneficiaries, chapter V -/

/-- A chapter V candidate (one partner, in a partnership). -/
structure Cand30 where
  pessoaColetiva : Bool
  constituida : Cumpre
  situacaoTribContrib : Cumpre
  condicoesLegais : Cumpre
  reposicoes : Cumpre
  capitaisPropriosPositivos : Cumpre  -- 2 a)
  componenteComercializacao : Bool
  caeAnexoIX : Cumpre               -- 2 b)
  semCondenacao : Cumpre            -- 2 c)
  sujeitoRCBE : Bool
  rcbe : Cumpre                     -- 2 d)
  pmeAplicavel : Bool
  certificacaoPME : Cumpre          -- 2 e)
  dificuldadeAplicavel : Bool
  naoDificuldade : Cumpre           -- 3
  semAtividade : Bool
  capProprio1PP : Cents
  capProprioUltPP : Cents
  custoElegivel : Cents
  deriving Repr

/-- Conditions of n.os 1 and 2 (with the n.º 4/5 deadlines and the n.º 7/9 equity alternative). -/
def cond30N1N2 (c : Cand30) (d : Datas) : Bool :=
  let s := d.submissao
  (!c.pessoaColetiva || cumpridaAte c.constituida s) &&
  cumpridaAte c.situacaoTribContrib d.primeiroPP &&
  cumpridaAte c.condicoesLegais s && cumpridaAte c.reposicoes s &&
  (if c.semAtividade then equityPhased c.capProprio1PP c.capProprioUltPP c.custoElegivel
   else cumpridaAte c.capitaisPropriosPositivos s) &&
  (!c.componenteComercializacao || cumpridaAte c.caeAnexoIX s) &&
  cumpridaAte c.semCondenacao s &&
  (!c.sujeitoRCBE || cumpridaAte c.rcbe d.decisao) &&
  (!c.pmeAplicavel || cumpridaAte c.certificacaoPME s)

/-- Source: Portaria 247/2025 [decreto] art. 30 n.º 1 (vigor 2026-09-09). Chapter V beneficiary eligibility: n.os 1-2
with the n.º 4/5 deadlines, n.º 3 (not in difficulty, when applicable, at submission), n.º 6 partnerships (every
partner meets n.os 1-2 and the partnership contract is presented), n.º 7/9 equity alternative. -/
def elegivel30 (candidato : Cand30) (parceiros : List Cand30) (contratoParceria : Bool) (d : Datas) : Bool :=
  cond30N1N2 candidato d &&
  (!candidato.dificuldadeAplicavel || cumpridaAte candidato.naoDificuldade d.submissao) &&
  (parceiros.isEmpty || (contratoParceria && parceiros.all (cond30N1N2 · d)))

/-! ## Art. 38 — beneficiaries, chapter VI -/

/-- A chapter VI candidate. -/
structure Cand38 where
  pessoaColetiva : Bool
  constituida : Cumpre
  situacaoTribContrib : Cumpre
  condicoesLegais : Cumpre
  reposicoes : Cumpre
  capitaisPropriosPositivos : Cumpre  -- 2 a)
  associacaoPrivada : Bool
  situacaoLiquidaPositiva : Cumpre  -- 2 b)
  detemPatrimonio : Cumpre          -- 2 c)
  semCondenacao : Cumpre            -- 2 d)
  sujeitoRCBE : Bool
  rcbe : Cumpre                     -- 2 e)
  naoDificuldade : Bool             -- 3
  semAtividadeOuContabSimplificada : Bool
  capProprio1PP : Cents
  capProprioUltPP : Cents
  custoElegivel : Cents
  custoTotal : Cents
  deriving Repr

/-- n.os 1 and 2 with the n.º 4/5 deadlines and the n.º 6/8 equity alternative. -/
def cond38N1N2 (c : Cand38) (d : Datas) : Bool :=
  let s := d.submissao
  (!c.pessoaColetiva || cumpridaAte c.constituida s) &&
  cumpridaAte c.situacaoTribContrib d.primeiroPP &&
  cumpridaAte c.condicoesLegais s && cumpridaAte c.reposicoes s &&
  (if c.semAtividadeOuContabSimplificada then
     equityPhasedBases c.capProprio1PP c.capProprioUltPP c.custoElegivel c.custoTotal
   else cumpridaAte c.capitaisPropriosPositivos s &&
        (!c.associacaoPrivada || cumpridaAte c.situacaoLiquidaPositiva s)) &&
  cumpridaAte c.detemPatrimonio s && cumpridaAte c.semCondenacao s &&
  (!c.sujeitoRCBE || cumpridaAte c.rcbe d.decisao)

/-- Source: Portaria 247/2025 [decreto] art. 38 n.º 1 (vigor 2026-09-09). Chapter VI beneficiary eligibility: n.os 1-2
with n.º 4/5 deadlines, n.º 3, n.º 6 exemption from 2 a)-b) (no activity or simplified accounting) against 25 % own
equity of the total investment cost, n.º 7 partnerships, n.º 8 12,5 % of eligible cost at the first payment request. -/
def elegivel38 (candidato : Cand38) (parceiros : List Cand38) (contratoParceria : Bool) (d : Datas) : Bool :=
  cond38N1N2 candidato d && candidato.naoDificuldade &&
  (parceiros.isEmpty || (contratoParceria && parceiros.all (cond38N1N2 · d)))

/-! ## Arts. 17, 24, 31, 39 — operations of chapters III-VI -/

/-- Shared core: purposes, GAL territory, not concluded, legal compliance, no double funding. -/
def nucleoOp (o : OpBase) : Bool :=
  o.enquadramento && naoConcluida o.execFisica o.execFinanceira && o.cumpreLegislacao && semDuploFinanciamento o

/-- Source: Portaria 247/2025 [decreto] art. 17 n.º 1 (vigor 2026-09-09). Chapter III operations: € 10 000–€ 250 000,
on agricultural processing / bioeconomy / circular economy, in the GAL territory, viable (VAL at the REFI rate at the
start of the call), coherent (waivable by the call, n.º 2), compliant, not double-funded. -/
def elegivel17 (o : OpBase) (transfBioCirc viavelVAL coerencia dispensaCoerencia : Bool) : Bool :=
  nucleoOp o && inBand (euros 10000) (euros 250000) o.investimento && o.noTerritorioGAL &&
  transfBioCirc && viavelVAL && (coerencia || dispensaCoerencia)

/-- Source: Portaria 247/2025 [decreto] art. 24 n.º 1 (vigor 2026-09-09). Chapter IV operations: € 10 000–€ 300 000,
GAL territory, anexo VI activity codes, viable (VAL at the REFI rate at submission), coherent, compliant, not
double-funded. -/
def elegivel24 (o : OpBase) (caeAnexoVI viavelVAL coerencia : Bool) : Bool :=
  nucleoOp o && inBand (euros 10000) (euros 300000) o.investimento && o.noTerritorioGAL &&
  caeAnexoVI && viavelVAL && coerencia

/-- Components of chapter V. -/
inductive Comp31 where
  | comercializacao | cadeiasCurtas | mercadosLocais
  deriving DecidableEq, Repr

/-- Location of a chapter V operation. -/
inductive Local31 where
  | territorioGAL | concelhoDoTerritorio | concelhoLimitrofe | mesmaCIM | outro
  deriving DecidableEq, Repr

/-- Inputs specific to art. 31. -/
structure Op31 where
  base : OpBase
  componente : Comp31
  localizacao : Local31
  tipologia : Bool               -- action type of the component in art. 32
  viavelVAL : Bool               -- n.º 1 d)
  planoInvestimento : Bool       -- n.º 2 d) / n.º 3 d)
  coerencia : Bool
  coerenciaAplicavel : Bool      -- n.º 2 e) / n.º 3 e) "quando aplicável"
  deriving Repr

/-- Source: Portaria 247/2025 [decreto] art. 31 n.º 1 (vigor 2026-09-09). Chapter V operations by component:
comercialização € 10 000–€ 250 000 with VAL and coherence; cadeias curtas (n.º 2) € 500–€ 300 000, area extended to
the territory's municipalities, neighbouring ones and the same CIM, with an investment plan; mercados locais (n.º 3)
€ 10 000–€ 300 000 in the GAL territory with an investment plan. -/
def elegivel31 (o : Op31) : Bool :=
  nucleoOp o.base && o.tipologia &&
  match o.componente with
  | .comercializacao =>
      inBand (euros 10000) (euros 250000) o.base.investimento && o.localizacao == .territorioGAL &&
      o.viavelVAL && o.coerencia
  | .cadeiasCurtas =>
      inBand (euros 500) (euros 300000) o.base.investimento && o.localizacao != .outro &&
      o.planoInvestimento && (!o.coerenciaAplicavel || o.coerencia)
  | .mercadosLocais =>
      inBand (euros 10000) (euros 300000) o.base.investimento && o.localizacao == .territorioGAL &&
      o.planoInvestimento && (!o.coerenciaAplicavel || o.coerencia)

/-- The component bands differ: € 260 000 or € 500 fits short chains but not marketing. -/
theorem art31_bandas_diferem :
    inBand (euros 500) (euros 300000) (euros 260000) = true ∧
    inBand (euros 10000) (euros 250000) (euros 260000) = false ∧
    inBand (euros 500) (euros 300000) (euros 500) = true ∧
    inBand (euros 10000) (euros 300000) (euros 500) = false := by
  decide

/-- Components of chapter VI named in 39 n.º 1 c). -/
inductive Comp39 where
  | patrimonio | coletividades | aldeiasInteligentes | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 247/2025 [decreto] art. 39 n.º 1 (vigor 2026-09-09). Chapter VI operations: € 10 000–€ 300 000,
GAL territory, one of the three components, interest certified (except municipalities); n.º 2 heritage / local
associations need, when applicable, an action plan and (basic-needs services) not to be a typified social response;
n.º 3 Smart Villages need a strategy plan. -/
def elegivel39 (o : OpBase) (comp : Comp39) (interesseCertificado autarquia : Bool)
    (n2Aplicavel planoAcao servicoNecessidadesBasicas naoRespostaSocial planoEstrategia : Bool) : Bool :=
  nucleoOp o && inBand (euros 10000) (euros 300000) o.investimento && o.noTerritorioGAL &&
  (interesseCertificado || autarquia) &&
  match comp with
  | .patrimonio | .coletividades =>
      !n2Aplicavel || (planoAcao && (!servicoNecessidadesBasicas || naoRespostaSocial))
  | .aldeiasInteligentes => planoEstrategia
  | .outra => false

end Law.Acts.Portaria_247_2025.P013
