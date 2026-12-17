import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# DL 159/2014: general rules for the European structural and investment funds (Portugal 2020)

## Articles formalized
7 (forms of support), 10 (durability), 13 (criteria for beneficiaries), 14 (bars and guarantees),
15 (eligible expenditure), 18 (large operations), 19 (revenue-generating projects), 20 (decision),
21 (acceptance), 23 (reduction and revocation), 24 (duties), 25 (payments), 26 (recovery).

## Modelling choices and readings
* Working-day periods follow CPA art. 87.º (`Law.Prazos.cpaEnd`): first day excluded, an end on a day
  the service is closed moves on. The calendar `C` is a parameter. Deadlines are day numbers.
* Suspension: the days from the request to the answer, both included, do not count (`contaSusp`).
  The law does not say whether those two days count.
* Periods in years end on the corresponding day (`Law.LGT.Deadlines.addYears`). The last day is inside.
* "quando aplicável", "sem prejuízo da regulamentação específica" and facts left to judgment are inputs.
* Money is exact. A share `r` of `x` is tested as `y * 100000 ≤ x * r`, so nothing is rounded.
* Art. 7 n.ºs 3 and 4: where both apply, `regime7` follows n.º 4 as the special rule.
* Art. 10 n.º 5: the words "neste caso, salvo as operações apoiadas pelo FSE" may take FSE operations
  out of the rule or put all of them in it; both are kept (`Leitura10`).
* Art. 13 i): holdings may be tested one by one or added up (`capital13`).
* Art. 14 n.º 4: "nos termos previstos no número anterior" may or may not import the risk test of n.º 3
  (`riscoNoN4`). Art. 14 n.º 11: facts of the managers count for the legal person.
* Art. 15 n.º 7: n.º 4 may or may not also bind FEADER expenditure (`n4NoFeader`).
* Art. 15 n.º 9 b): the market value caps rents and insurance together.
* Art. 19: the reduction is taken to be the subtraction of the net revenue, never below zero; "se mais
  vantajoso" is read as advantageous to the beneficiary, so the smaller revenue counts.
* Art. 20 n.º 2: "projetos referidos no artigo 18.º" may or may not include operations above
  25 million euros that art. 18 n.º 1 exempts from homologation (`ampla`).
* Art. 20 n.º 9: the 40 days are added to the 60. See `alargamento_ate_40_seria_vazio`.
* Art. 26 n.ºs 4 e 5: for cohesion funds the set-offs of n.º 5 come "primeiramente"; the general
  set-off of n.º 4 still follows before tax enforcement (n.º 5 is not read as exhaustive).

## Findings
* `conflito_7_3_7_4`: art. 7 n.º 3 ("exclusivamente em regime de custos simplificados") and n.º 4
  ("é adotado o regime de custos reais") both bind a small operation carried out wholly by public
  procurement, and the article gives no precedence. Treating n.º 4 as the special rule resolves it.
* `n4_literal_vazio`: if art. 14 n.º 4 imports the condition of n.º 3, which speaks only of an
  accusation or criminal report, the guarantee for refusing a control adds nothing to n.º 2.
* `saldo_FSE_decisao_nao_antes_do_pagamento`: art. 25 n.º 7 c) lets the decision on the FSE final
  balance come as late as the last day to pay it (n.º 9), and later if the period was suspended.

## Observations (not claimed as errors)
* `despedimento_apos_dois_anos` (plain consequence of the two-year window of art. 14 n.º 5),
  `deslocalizacao_depois_da_durabilidade`, `documentos_antes_dos_dez_anos`, `locacao_sem_limite`,
  `degrau_um_milhao`, `adiantamento_do_saldo`, `dispensa_100_absorvida`.

## Left out
Art. 14 n.ºs 6–7 (information systems, confidentiality); art. 18 n.º 7 procedure before the Commission;
art. 25 n.ºs 1 and 8 (who pays, controls); art. 26 n.ºs 2, 10, 14, 15 (form of notice, protocol with the
tax authority, extension to penalties, budget proposal); art. 31 n.º 5 (FEADER start of art. 20 n.º 1).
EU regulations are only inputs.
-/

namespace Law.Acts.DL_159_2014.P001
open Law Law.Date Law.Prazos
open Law.LGT.Deadlines (addYears)

/-! ## Common pieces -/

/-- `omega` after reading `Cents` and `Rate` as `Int`. -/
local macro "omegaC" : tactic => `(tactic| (simp only [Cents, Rate] at *; omega))

/-- The funds named in the act (FEEI). -/
inductive Fundo | feder | fse | fc | feader | feamp
  deriving DecidableEq, Repr

/-- "Fundos da política de coesão": FEDER, FSE and FC (art. 3.º g)). -/
def Fundo.coesao : Fundo → Bool
  | .feder | .fse | .fc => true
  | _ => false

/-- The later of two dates. -/
def maisTarde (a b : Date) : Date := if a ≤ b then b else a

/-- The later of a date and an optional one. -/
def maisTardeOpt (a : Date) : Option Date → Date
  | none => a
  | some b => maisTarde a b

/-- Last day of a period of `k` working days counted from `s`. -/
def prazoUteis (C : Cal) (s : Date) (k : Nat) : Nat := cpaEnd C false s.toDays k

/-- Number of working days from day `i` (included) to day `r` (excluded). -/
def uteisEntre (C : Cal) (i r : Nat) : Nat :=
  ((List.range (r - i)).filter (fun k => C.biz (i + k))).length

/-- Day on which `n` working days after `s` are complete when the count stops during the intervals
`(a, b)`, both ends included, given in order of time. -/
def contaSusp (C : Cal) : Nat → Nat → List (Nat × Nat) → Nat
  | s, n, [] => addC C.biz s n
  | s, n, (a, b) :: l =>
    let k := uteisEntre C (s + 1) a
    if n ≤ k then addC C.biz s n else contaSusp C (max s b) (n - k) l

/-- Last day of a period of `n` working days with suspensions. -/
def prazoSusp (C : Cal) (s : Date) (n : Nat) (l : List (Nat × Nat)) : Nat :=
  roll C.opn (contaSusp C s.toDays n l)

theorem addC_contados (C : Cal) (s m : Nat) :
    addC C.biz s ((List.range m).filter (fun k => C.biz (s + 1 + k))).length ≤ s + m := by
  induction m with
  | zero => simp [addC]
  | succ m ih =>
    rw [List.range_succ, List.filter_append, List.length_append]
    by_cases h : C.biz (s + 1 + m) = true
    · simp only [List.filter_cons, h, if_true, List.filter_nil, List.length_singleton]
      rw [addC_succ]
      have := firstFrom_le_of C.biz W
        (addC C.biz s ((List.range m).filter (fun k => C.biz (s + 1 + k))).length + 1)
        (s + 1 + m) (by omega) h
      unfold next; omega
    · simp [h]; omega

theorem contaSusp_ge (C : Cal) (l : List (Nat × Nat)) (s n : Nat) (hl : ∀ p ∈ l, p.1 ≤ p.2) :
    addC C.biz s n ≤ contaSusp C s n l := by
  induction l generalizing s n with
  | nil => exact Nat.le_refl _
  | cons p l ih =>
    obtain ⟨a, b⟩ := p
    simp only [contaSusp]
    split
    · exact Nat.le_refl _
    · rename_i hk
      have hab : a ≤ b := hl (a, b) (by simp)
      have h1 := addC_contados C s (a - (s + 1))
      have h2 : addC C.biz s (uteisEntre C (s + 1) a) ≤ max s b := by
        unfold uteisEntre; omega
      have h3 := ih (max s b) (n - uteisEntre C (s + 1) a) (fun p hp => hl p (by simp [hp]))
      have h4 := addC_add C.biz s (uteisEntre C (s + 1) a) (n - uteisEntre C (s + 1) a)
      rw [show uteisEntre C (s + 1) a + (n - uteisEntre C (s + 1) a) = n by omega] at h4
      rw [h4]
      exact Nat.le_trans (addC_mono_s C.biz h2 _) h3

/-- A suspension never brings the end of a period forward, whatever the calendar. -/
theorem suspensao_nunca_encurta (C : Cal) (s : Date) (n : Nat) (l : List (Nat × Nat))
    (hl : ∀ p ∈ l, p.1 ≤ p.2) : prazoUteis C s n ≤ prazoSusp C s n l := by
  simpa [prazoUteis, prazoSusp, cpaEnd] using roll_mono C.opn (contaSusp_ge C l s.toDays n hl)

/-! ## Art. 7.º: forms of support -/

/-- The forms listed in art. 7 n.º 1. -/
inductive Forma | subvencaoReembolsavel | subvencaoNaoReembolsavel | premio | instrumentoFinanceiro
  deriving DecidableEq

/-- Source: DL 159/2014 [corpo] art. 7 n.º 1 (vigor 2019-08-30). Support is one listed form or a combination; prizes exist only in FEADER and FEAMP, and the EU and specific rules must allow the choice. -/
def formasAdmitidas (f : Fundo) (formas : List Forma) (permitidoPelasRegrasAplicaveis : Bool) : Prop :=
  formas ≠ [] ∧ (Forma.premio ∈ formas → f = .feader ∨ f = .feamp) ∧ permitidoPelasRegrasAplicaveis = true

/-- Forms of a grant in force in art. 7 n.º 2: a), c), d), e). -/
inductive Modalidade | custosReais | custosUnitarios | montantesFixos | taxaFixa
  deriving DecidableEq

/-- Source: DL 159/2014 [corpo] art. 7 n.º 2 (vigor 2019-08-30). Forms may be combined only for different cost categories: no category has two forms. Each pair is (cost category, form). -/
def combinacaoValida (l : List (Nat × Modalidade)) : Prop :=
  l ≠ [] ∧ ∀ p ∈ l, ∀ q ∈ l, p.1 = q.1 → p.2 = q.2

/-- Source: DL 159/2014 [corpo] art. 7 n.º 3, n.º 2 c) a e) (vigor 2019-08-30). The simplified-cost forms. -/
def Modalidade.simplificada : Modalidade → Bool
  | .custosReais => false
  | _ => true

/-- Facts about an operation that art. 7 uses. -/
structure Op7 where
  fundo : Fundo
  financiamentoPublico : Cents
  /-- under State-aid rules other than the *de minimis* rule -/
  auxilioEstadoNaoDeMinimis : Bool
  /-- "exclusiva e integralmente executada através de procedimentos previstos no Código dos Contratos Públicos" -/
  soContratacaoPublica : Bool

/-- Source: DL 159/2014 [corpo] art. 7 n.ºs 3 e 12 (vigor 2019-08-30). Simplified costs only: public funding up to 100 000 €, no State-aid rules except de minimis, and not FC, FEADER or FEAMP. -/
def soCustosSimplificados (o : Op7) : Prop :=
  o.financiamentoPublico ≤ 10000000 ∧ o.auxilioEstadoNaoDeMinimis = false ∧
    o.fundo ≠ .fc ∧ o.fundo ≠ .feader ∧ o.fundo ≠ .feamp

instance (o : Op7) : Decidable (soCustosSimplificados o) := by
  unfold soCustosSimplificados; infer_instance

/-- What each rule of art. 7 says of a grant form taken alone, with no precedence between them.
Source: DL 159/2014 [corpo] art. 7 n.ºs 3, 4 e 12 (vigor 2019-08-30). -/
def cumpre7 (o : Op7) (m : Modalidade) : Prop :=
  (soCustosSimplificados o → m.simplificada = true) ∧ (o.soContratacaoPublica = true → m = .custosReais)

/-- The forms open to an operation. -/
inductive Regime7 | soReais | soSimplificados | qualquer
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 7 n.ºs 2 a 4 e 12 (vigor 2019-08-30). Forms open to an operation, reading n.º 4 (wholly procured: real costs) as special to n.º 3. -/
def regime7 (o : Op7) : Regime7 :=
  if o.soContratacaoPublica then .soReais
  else if soCustosSimplificados o then .soSimplificados
  else .qualquer

/-- Source: DL 159/2014 [corpo] art. 7 n.º 11 (vigor 2019-08-30). A managing authority that uses a simplified form must set out in a methodology document the assumptions behind the cost and the payment conditions. -/
def documentoMetodologicoCumprido (m : Modalidade) (pressupostos condicoesPagamento : Bool) : Prop :=
  m.simplificada = true → pressupostos = true ∧ condicoesPagamento = true

/-- No grant form satisfies both n.º 3 and n.º 4 exactly when the operation is under both of them. -/
theorem conflito_7_3_7_4 (o : Op7) :
    (¬ ∃ m, cumpre7 o m) ↔ (soCustosSimplificados o ∧ o.soContratacaoPublica = true) := by
  constructor
  · intro h
    by_cases h1 : soCustosSimplificados o
    · by_cases h2 : o.soContratacaoPublica = true
      · exact ⟨h1, h2⟩
      · exact absurd ⟨.taxaFixa, fun _ => rfl, fun h => absurd h h2⟩ h
    · exact absurd ⟨.custosReais, fun h => absurd h h1, fun _ => rfl⟩ h
  · rintro ⟨h1, h2⟩ ⟨m, h3, h4⟩
    have := h3 h1
    rw [h4 h2] at this
    exact absurd this (by decide)

/-- The conflict is not empty: an ERDF operation of 100 000 € carried out wholly by public procurement. -/
example : soCustosSimplificados ⟨.feder, 10000000, false, true⟩ := by decide

/-! ## Art. 10.º: durability -/

/-- Source: DL 159/2014 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Last day on which a co-financed productive or infrastructure investment must stay in its activity (and place, where applicable): 5 years, 3 for an SME, from the final payment, or the end of a longer period set by EU law or State-aid rules. -/
def fimDurabilidade (pme : Bool) (pagamentoFinal : Date) (fimSuperior : Option Date) : Date :=
  maisTardeOpt (addYears pagamentoFinal (if pme then 3 else 5)) fimSuperior

/-- Source: DL 159/2014 [corpo] art. 10 n.º 2 a) a c) (vigor 1900-01-01). The three events that beneficiaries must avoid during the period. -/
inductive Alteracao10
  /-- a) end of a productive activity, or its move out of the programme area -/
  | cessacaoOuRelocalizacaoForaDaZona
  /-- b) change of ownership of an item of infrastructure; does it give an undue advantage? -/
  | mudancaPropriedade (vantagemIndevida : Bool)
  /-- c) substantial change affecting nature, objectives or conditions; does it compromise the original objectives? -/
  | alteracaoSubstancial (comprometeObjetivos : Bool)

/-- Whether the event is one of those described in n.º 2. -/
def Alteracao10.proibida : Alteracao10 → Bool
  | .cessacaoOuRelocalizacaoForaDaZona => true
  | .mudancaPropriedade v => v
  | .alteracaoSubstancial c => c

/-- Facts about an operation that art. 10 uses. -/
structure Op10 where
  fundo : Fundo
  produtivoOuInfraestrutura : Bool
  pme : Bool
  pagamentoFinal : Date
  /-- end of a longer maintenance period under EU law or State-aid rules -/
  fimSuperior : Option Date
  /-- natural person supported for investment who, after the operation, became eligible for the
  Globalisation Fund (Reg. 1309/2013), the investment being directly linked to an eligible activity (n.º 6) -/
  pessoaSingularFEG : Bool
  /-- last day of the maintenance duty under State-aid rules, if there is one (n.º 5) -/
  fimAuxilioEstado : Option Date

/-- Source: DL 159/2014 [corpo] art. 10 n.ºs 1, 2 e 6 (vigor 1900-01-01). Breach of durability: a listed event between the final payment and the end of the period, except for the natural persons of n.º 6. -/
def violaDurabilidade (o : Op10) (a : Alteracao10) (t : Date) : Prop :=
  o.produtivoOuInfraestrutura = true ∧ o.pessoaSingularFEG = false ∧ a.proibida = true ∧
    o.pagamentoFinal ≤ t ∧ t ≤ fimDurabilidade o.pme o.pagamentoFinal o.fimSuperior

/-- Source: DL 159/2014 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Amount to recover after a breach, in proportion to the period of non-compliance, in units of `1/periodoTotal` cent. The unit of time is not in the text. -/
def recuperacaoProporcional (montante : Cents) (periodoIncumprido periodoTotal : Nat) : Int :=
  montante * (min periodoIncumprido periodoTotal : Nat)

/-- Source: DL 159/2014 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Repayment of the fund contribution when the productive activity moves out of the EU within 10 years of the final payment, unless the beneficiary is an SME. -/
def reembolsoForaUE (o : Op10) (deslocalizacao : Date) : Prop :=
  o.produtivoOuInfraestrutura = true ∧ o.pme = false ∧
    o.pagamentoFinal ≤ deslocalizacao ∧ deslocalizacao ≤ addYears o.pagamentoFinal 10

/-- Two readings of "neste caso, salvo as operações apoiadas pelo FSE" in n.º 5. -/
inductive Leitura10
  /-- FSE operations are outside n.º 5 -/
  | fseExcluido
  /-- FSE operations are under n.º 5 even if they involve such investments -/
  | fseSempreIncluido
  deriving DecidableEq

/-- Operations under n.º 5. Source: DL 159/2014 [corpo] art. 10 n.º 5 (vigor 1900-01-01). -/
def sobN5 (l : Leitura10) (o : Op10) : Prop :=
  match l with
  | .fseExcluido => o.produtivoOuInfraestrutura = false ∧ o.fundo ≠ .fse
  | .fseSempreIncluido => o.produtivoOuInfraestrutura = false ∨ o.fundo = .fse

/-- Source: DL 159/2014 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Other operations repay only if State-aid rules oblige them to maintain the investment and the productive activity ends or moves within the period of those rules. -/
def reembolsoN5 (l : Leitura10) (o : Op10) (cessacaoOuDeslocalizacao : Date) : Prop :=
  sobN5 l o ∧ ∃ fim, o.fimAuxilioEstado = some fim ∧ cessacaoOuDeslocalizacao ≤ fim

/-- Years 6 to 10: with no longer period, a move out of the EU after the durability period of a
non-SME, and within ten years, breaches n.º 4 only. -/
theorem deslocalizacao_depois_da_durabilidade (o : Op10) (t : Date)
    (hi : o.produtivoOuInfraestrutura = true) (hp : o.pme = false) (hs : o.fimSuperior = none)
    (h0 : o.pagamentoFinal ≤ t) (h1 : addYears o.pagamentoFinal 5 < t)
    (h2 : t ≤ addYears o.pagamentoFinal 10) :
    reembolsoForaUE o t ∧ ¬ violaDurabilidade o .cessacaoOuRelocalizacaoForaDaZona t := by
  refine ⟨⟨hi, hp, h0, h2⟩, ?_⟩
  rintro ⟨_, _, _, _, h⟩
  simp only [fimDurabilidade, hp, hs, maisTardeOpt] at h
  exact absurd h (Nat.not_le.mpr h1)

/-! ## Art. 13.º: criteria for beneficiaries -/

/-- Holdings, at one moment, in one company. Percentages of capital as `Rate`. -/
structure Participacoes where
  propria : Rate
  /-- spouse not separated "de pessoas e bens" (0 if separated) -/
  conjuge : Rate
  /-- each ascendant and descendant in the first degree -/
  ascendentesDescendentes1 : List Rate
  /-- person living with the beneficiary as a spouse would -/
  uniaoDeFacto : Rate
  /-- the company did not comply with a notice to return support from European funds -/
  empresaNaoDevolveu : Bool

/-- All the holdings that count. -/
def Participacoes.todas (p : Participacoes) : List Rate :=
  p.propria :: p.conjuge :: p.uniaoDeFacto :: p.ascendentesDescendentes1

/-- Source: DL 159/2014 [corpo] art. 13 i) (vigor 1900-01-01). No present or past holding above 50 % in a company that did not return support. `soma` = holdings of the household are added; otherwise each is tested alone. `h` lists every present and past situation. -/
def capital13 (soma : Bool) (h : List Participacoes) : Prop :=
  ∀ p ∈ h, p.empresaNaoDevolveu = true →
    if soma then p.todas.sum ≤ 50000 else ∀ r ∈ p.todas, r ≤ 50000

/-- Source: DL 159/2014 [corpo] art. 13 b) (vigor 1900-01-01). Moment up to which the tax and social security situation is verified: signature of the acceptance, unless specific FEADER or FEAMP rules set another. -/
def momentoVerificacao13 (f : Fundo) (assinatura : Date) (momentoRegulamentar : Option Date) : Date :=
  if f = .feader ∨ f = .feamp then momentoRegulamentar.getD assinatura else assinatura

/-- Facts for the criteria of art. 13. -/
structure Beneficiario13 where
  fundo : Fundo
  constituido : Bool
  /-- tax and social security situation in order on a given date -/
  fiscalRegular : Date → Bool
  segSocialRegular : Date → Bool
  assinatura : Date
  momentoRegulamentar : Option Date
  atividadeLegalNoTerritorioETipologia : Bool
  possuiMeios : Bool
  podeAssegurarMeiosAteAprovacao : Bool
  reposicoesRegularizadas : Bool
  situacaoEquilibrada : Bool
  capacidadeFinanciamento : Bool
  /-- the same application was already made and is pending or was approved -/
  mesmaCandidaturaPendenteOuFavoravel : Bool
  /-- that application was withdrawn -/
  desistencia : Bool
  certificado : Bool
  recorreAEntidadeCertificada : Bool
  /-- certification is required under art. 12.º n.ºs 3 to 5 -/
  certificacaoExigivel : Bool
  participacoes : List Participacoes

/-- The nine criteria. -/
inductive Criterio13 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq

/-- Source: DL 159/2014 [corpo] art. 13 a) a i) (vigor 1900-01-01). What each criterion requires. -/
def Criterio13.cumprido (soma : Bool) (x : Beneficiario13) : Criterio13 → Prop
  | .a => x.constituido = true
  | .b => let m := momentoVerificacao13 x.fundo x.assinatura x.momentoRegulamentar
          x.fiscalRegular m = true ∧ x.segSocialRegular m = true
  | .c => x.atividadeLegalNoTerritorioETipologia = true
  | .d => x.possuiMeios = true ∨ x.podeAssegurarMeiosAteAprovacao = true
  | .e => x.reposicoesRegularizadas = true
  | .f => x.situacaoEquilibrada = true ∨ x.capacidadeFinanciamento = true
  | .g => x.mesmaCandidaturaPendenteOuFavoravel = true → x.desistencia = true
  | .h => x.fundo = .fse → x.certificacaoExigivel = true →
            x.certificado = true ∨ x.recorreAEntidadeCertificada = true
  | .i => capital13 soma x.participacoes

/-- Source: DL 159/2014 [corpo] art. 13 (vigor 1900-01-01). Every criterion that specific rules make applicable to the beneficiary, support or measure must be met, with any other set by EU or specific rules. -/
def criteriosCumpridos (soma : Bool) (aplicavel : Criterio13 → Bool) (outrosCriterios : Bool)
    (x : Beneficiario13) : Prop :=
  (∀ k, aplicavel k = true → k.cumprido soma x) ∧ outrosCriterios = true

/-- Source: DL 159/2014 [corpo] art. 13 (vigor 1900-01-01). Duty of proof: a declaration is enough until the beneficiary is notified to prove the criteria. -/
def provaCriterios (notificadoParaComprovar declarou comprovou : Bool) : Prop :=
  if notificadoParaComprovar then comprovou = true else declarou = true ∨ comprovou = true

/-- Adding holdings is the stricter reading when no holding is negative. -/
theorem capital13_soma_mais_exigente (h : List Participacoes)
    (hn : ∀ p ∈ h, ∀ r ∈ p.todas, 0 ≤ r) : capital13 true h → capital13 false h := by
  have key : ∀ l : List Int, (∀ r ∈ l, 0 ≤ r) → 0 ≤ l.sum ∧ ∀ r ∈ l, r ≤ l.sum := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons a l ih =>
      intro hl
      have ⟨h1, h2⟩ := ih (fun r hr => hl r (by simp [hr]))
      have ha := hl a (by simp)
      refine ⟨by simp only [List.sum_cons]; omega, ?_⟩
      intro r hr
      simp only [List.sum_cons]
      rcases List.mem_cons.mp hr with rfl | hr
      · omega
      · have := h2 r hr; omega
  intro hs p hp he
  have h1 := hs p hp he
  simp only [if_true] at h1
  simp only [Bool.false_eq_true, if_false]
  intro r hr
  exact Int.le_trans ((key p.todas (hn p hp)).2 r hr) h1

/-- The readings differ: spouses with 30 % each pass one by one and fail when added. -/
theorem capital13_leituras_diferem :
    capital13 false [⟨30000, 30000, [], 0, true⟩] ∧ ¬ capital13 true [⟨30000, 30000, [], 0, true⟩] := by
  simp [capital13, Participacoes.todas]

/-! ## Art. 14.º: bars and guarantees -/

/-- Offences that bar access. -/
inductive Infracao14
  /-- n.º 1: criminal conviction for facts involving FEEI money -/
  | fundosEuropeus
  /-- n.º 5: criminal or administrative conviction, child labour or discrimination at work -/
  | trabalhoMenoresOuDiscriminacao
  /-- n.º 5: unlawful dismissal of pregnant, recent or breastfeeding mothers -/
  | despedimentoIlicito
  deriving DecidableEq

/-- A conviction. -/
structure Condenacao where
  infracao : Infracao14
  /-- date of the conviction -/
  data : Date
  /-- date it became final -/
  transito : Date
  /-- end of a longer bar that results from the penalty or decision -/
  fimSuperior : Option Date

/-- Source: DL 159/2014 [corpo] art. 14 n.ºs 1 e 5 (vigor 2019-08-30). Last day of the bar: three years from the final judgment, or the end of a longer period set by the decision. -/
def fimImpedimento (c : Condenacao) : Date := maisTardeOpt (addYears c.transito 3) c.fimSuperior

/-- Source: DL 159/2014 [corpo] art. 14 n.ºs 1 e 5 (vigor 2019-08-30). The conviction bars access on day `t`; for unlawful dismissal only if it came in the two years before the application. -/
def impede (c : Condenacao) (candidatura t : Date) : Prop :=
  (c.infracao = .despedimentoIlicito → c.data ≤ candidatura ∧ candidatura ≤ addYears c.data 2) ∧
    c.transito ≤ t ∧ t ≤ fimImpedimento c

instance (c : Condenacao) (k t : Date) : Decidable (impede c k t) := by unfold impede; infer_instance

/-- Facts about one person (the beneficiary or a manager). -/
structure Pessoa14 where
  condenacoes : List Condenacao
  /-- accused in criminal proceedings for the facts of n.º 1 -/
  acusado : Bool
  /-- criminal report for facts found in controls or audits -/
  participacaoCriminal : Bool
  /-- the paying entity found signs, underlying the accusation or report, of a risk for future payments (n.º 3) -/
  indiciosRisco : Bool
  /-- date of revocation of support because the person refused a control (n.º 4) -/
  revogacaoPorRecusa : Option Date

/-- Source: DL 159/2014 [corpo] art. 14 n.ºs 2 e 3 (vigor 2019-08-30). Access only with a suitable guarantee for each payment: accusation or criminal report, and the paying entity finds signs of risk. -/
def garantiaN2 (p : Pessoa14) : Prop :=
  (p.acusado = true ∨ p.participacaoCriminal = true) ∧ p.indiciosRisco = true

instance (p : Pessoa14) : Decidable (garantiaN2 p) := by unfold garantiaN2; infer_instance

/-- Source: DL 159/2014 [corpo] art. 14 n.º 4 (vigor 2019-08-30). Guarantee during the three years after support was revoked for refusing a control. `riscoNoN4`: "nos termos previstos no número anterior" also imports the condition of n.º 3. -/
def garantiaN4 (riscoNoN4 : Bool) (p : Pessoa14) (t : Date) : Prop :=
  match p.revogacaoPorRecusa with
  | none => False
  | some r => r ≤ t ∧ t ≤ addYears r 3 ∧ (riscoNoN4 = true → garantiaN2 p)

instance (b : Bool) (p : Pessoa14) (t : Date) : Decidable (garantiaN4 b p t) := by
  unfold garantiaN4; split <;> infer_instance

/-- Result of art. 14 for an applicant. -/
inductive Acesso | livre | comGarantia | impedido | regimeEuropeuProprio
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 14 n.ºs 1 a 5, 11, 12 e 13 (vigor 2019-08-30). Access on day `t`. For a legal person the facts of its managers count too; the programming period of the facts is irrelevant, so it is not an input; FEADER and FEAMP follow their own EU rules. -/
def acesso14 (riscoNoN4 : Bool) (f : Fundo) (beneficiario : Pessoa14) (pessoaColetiva : Bool)
    (gestores : List Pessoa14) (candidatura t : Date) : Acesso :=
  let ps := beneficiario :: (if pessoaColetiva then gestores else [])
  if f = .feader ∨ f = .feamp then .regimeEuropeuProprio
  else if ps.any (fun p => p.condenacoes.any (fun c => impede c candidatura t)) then .impedido
  else if ps.any (fun p => decide (garantiaN2 p ∨ garantiaN4 riscoNoN4 p t)) then .comGarantia
  else .livre

/-- Source: DL 159/2014 [corpo] art. 14 n.º 2 (vigor 2019-08-30). A guarantee must be valid on day `t` until the final balance is approved or, if support has to be returned, until it is returned. -/
def garantiaDeveValer (aprovacaoSaldo : Option Date) (haReposicao : Bool) (reposicao : Option Date)
    (t : Date) : Prop :=
  let fim := if haReposicao then reposicao else aprovacaoSaldo
  ∀ d, fim = some d → t ≤ d

/-- Source: DL 159/2014 [corpo] art. 14 n.º 8 (vigor 2019-08-30). Value to which a guarantee may be reduced when executed: what the final balance shows as due for return. -/
def garantiaReduzida (garantia devidoNoSaldoFinal : Cents) : Cents := min garantia devidoNoSaldoFinal

/-- Source: DL 159/2014 [corpo] art. 14 n.º 8 (vigor 2019-08-30). A guarantee may be released on return of the amounts, or after a control by the managing authority that finds no situation like those of n.ºs 2 and 4. -/
def garantiaLiberavel (montantesRepostos controloSemSituacoesSemelhantes : Bool) : Prop :=
  montantesRepostos = true ∨ controloSemSituacoesSemelhantes = true

/-- Source: DL 159/2014 [corpo] art. 14 n.º 9 (vigor 2019-08-30). One reimbursement a year without guarantee, for a person reported but not accused, in another application, after a control that finds no similar situation. -/
def podePedirReembolsoAnual (p : Pessoa14) (processoPendente candidaturaDiversa
    controloSemSituacoesSemelhantes : Bool) (pagosNesteAno : Nat) : Prop :=
  p.participacaoCriminal = true ∧ p.acusado = false ∧ processoPendente = true ∧
    candidaturaDiversa = true ∧ controloSemSituacoesSemelhantes = true ∧ pagosNesteAno = 0

/-- Source: DL 159/2014 [corpo] art. 14 n.º 10 (vigor 2019-08-30). That payment needs no guarantee (one already given is released) and is net of any amount already received. -/
def valorReembolsoAnual (reembolso jaRecebido : Cents) : Cents := max 0 (reembolso - jaRecebido)

/-- If n.º 4 imports the condition of n.º 3, it never requires a guarantee that n.º 2 does not. -/
theorem n4_literal_vazio (p : Pessoa14) (t : Date) : garantiaN4 true p t → garantiaN2 p := by
  unfold garantiaN4
  split
  · exact False.elim
  · exact fun h => h.2.2 rfl

/-- Without that import, refusing a control is enough by itself for three years. -/
theorem n4_autonomo (r t : Date) (h1 : r ≤ t) (h2 : t ≤ addYears r 3) :
    garantiaN4 false ⟨[], false, false, false, some r⟩ t := ⟨h1, h2, fun h => absurd h (by decide)⟩

/-- An application made more than two years after a conviction for unlawful dismissal is never barred
by it, on any day and whatever the date of the final judgment or the length of the bar. -/
theorem despedimento_apos_dois_anos (c : Condenacao) (candidatura t : Date)
    (hi : c.infracao = .despedimentoIlicito) (h : addYears c.data 2 < candidatura) :
    ¬ impede c candidatura t := fun hc => Nat.not_le.mpr h (hc.1 hi).2

/-- Example: convicted, with final judgment, on 1 March 2017. On 1 June 2019 the three years are still
running, and they bar an application of January 2019 but not one made that day. -/
example : let c : Condenacao := ⟨.despedimentoIlicito, ⟨2017, 3, 1⟩, ⟨2017, 3, 1⟩, none⟩
    impede c ⟨2019, 1, 10⟩ ⟨2019, 6, 1⟩ ∧ ¬ impede c ⟨2019, 6, 1⟩ ⟨2019, 6, 1⟩ := by decide

/-! ## Art. 15.º: eligible expenditure -/

/-- A change of programme that made the expenditure eligible (n.º 8). -/
structure AlteracaoPrograma where
  /-- the changed elements are subject to a decision of the Commission -/
  sujeitaADecisaoDaComissao : Bool
  pedidoRevisao : Date
  decisaoAlteracao : Date

/-- Source: DL 159/2014 [corpo] art. 15 n.º 8 (vigor 2024-05-16). First day of eligibility after a programme change: the request to the Commission, or the date of the decision on the change if the elements are not decided by the Commission. -/
def inicioPorAlteracao (a : AlteracaoPrograma) : Date :=
  if a.sujeitaADecisaoDaComissao then a.pedidoRevisao else a.decisaoAlteracao

/-- An expenditure claimed under an operation. -/
structure Despesa where
  fundo : Fundo
  /-- operation approved by the managing authority under the selection criteria, specific rules and calls (n.º 1) -/
  operacaoAprovadaConforme : Bool
  /-- a territorial limit applies to it ("quando aplicável") -/
  limiteTerritorial : Bool
  /-- made in the NUTS II regions of the programme -/
  noTerritorio : Bool
  /-- type of operation identified as an exception in the programmes and specific rules (n.º 3) -/
  excecaoTerritorial : Bool
  realizada : Date
  paga : Date
  sistemaIncentivos : Bool
  iniciativaEmpregoJovens : Bool
  /-- reimbursement to the beneficiary by the paying body -/
  reembolsadaPeloPagador : Option Date
  alteracaoPrograma : Option AlteracaoPrograma
  /-- under a factoring contract: has the final beneficiary paid the factoring company? -/
  factoringPago : Option Bool
  /-- the claimed item is recoverable VAT, recovered or not (n.º 12) -/
  ivaRecuperavel : Bool
  /-- contract through intermediaries or consultants priced as a share of the co-financing or eligible costs (n.º 13) -/
  intermediarioEmPercentagem : Bool
  emNumerario : Bool
  /-- cash is the most usual means for this kind of expenditure -/
  numerarioMaisFrequente : Bool
  valorUnitario : Cents
  /-- other EU and national rules, and stricter specific rules or calls (n.ºs 4, 7 and 11), are met -/
  cumpreOutrasRegras : Bool

/-- Source: DL 159/2014 [corpo] art. 15 n.ºs 1 a 3 (vigor 2024-05-16). Operation duly approved and, where a territorial limit applies, expenditure in the programme's NUTS II regions unless an exception is identified. The general criterion itself is that of art. 4.º n.º 5. -/
def cumpreOperacaoETerritorio (d : Despesa) : Prop :=
  d.operacaoAprovadaConforme = true ∧
    (d.limiteTerritorial = true → d.noTerritorio = true ∨ d.excecaoTerritorial = true)

/-- Source: DL 159/2014 [corpo] art. 15 n.ºs 4 e 6 (vigor 2024-05-16). Made and paid from 1 January 2014 (1 September 2013 for the Youth Employment Initiative) to 31 December 2023. -/
def dentroDoPeriodo (d : Despesa) : Prop :=
  let inicio : Date := if d.iniciativaEmpregoJovens then ⟨2013, 9, 1⟩ else ⟨2014, 1, 1⟩
  inicio ≤ d.realizada ∧ inicio ≤ d.paga ∧ d.realizada ≤ ⟨2023, 12, 31⟩ ∧ d.paga ≤ ⟨2023, 12, 31⟩

/-- Source: DL 159/2014 [corpo] art. 15 n.º 5 (vigor 2024-05-16). In incentive schemes the paying body must also have reimbursed the beneficiary between 1 January 2014 and 31 August 2024. -/
def reembolsoIncentivos (d : Despesa) : Prop :=
  d.sistemaIncentivos = true →
    ∃ r, d.reembolsadaPeloPagador = some r ∧ (⟨2014, 1, 1⟩ : Date) ≤ r ∧ r ≤ ⟨2024, 8, 31⟩

/-- Source: DL 159/2014 [corpo] art. 15 n.º 7 (vigor 2024-05-16). FEADER: reimbursed by the paying body within the programming period `ini`–`fim` (dates not in the text). -/
def reembolsoFeader (ini fim : Date) (d : Despesa) : Prop :=
  d.fundo = .feader → ∃ r, d.reembolsadaPeloPagador = some r ∧ ini ≤ r ∧ r ≤ fim

/-- Source: DL 159/2014 [corpo] art. 15 n.º 14 (vigor 2024-05-16). Cash is eligible only if it is the most usual means for that kind of expenditure and the unit amount is below 250 €. -/
def numerarioAceite (d : Despesa) : Prop :=
  d.emNumerario = true → d.numerarioMaisFrequente = true ∧ d.valorUnitario < 25000

/-- Source: DL 159/2014 [corpo] art. 15 n.ºs 1 a 8 e 10 a 14 (vigor 2024-05-16). An expenditure is eligible when all the rules hold. `n4NoFeader`: the dates of n.º 4 also bind FEADER expenditure, besides n.º 7. Leases also follow `cumpre15_9`. -/
def elegivel15 (n4NoFeader : Bool) (ini fim : Date) (d : Despesa) : Prop :=
  cumpreOperacaoETerritorio d ∧
  (d.fundo ≠ .feader ∨ n4NoFeader = true → dentroDoPeriodo d) ∧
  reembolsoIncentivos d ∧ reembolsoFeader ini fim d ∧
  (∀ a, d.alteracaoPrograma = some a →
    inicioPorAlteracao a ≤ d.realizada ∧ inicioPorAlteracao a ≤ d.paga) ∧
  d.factoringPago ≠ some false ∧ d.ivaRecuperavel = false ∧ d.intermediarioEmPercentagem = false ∧
  numerarioAceite d ∧ d.cumpreOutrasRegras = true

/-- A rent of a lease, split into interest and the rest. -/
structure Renda where
  vencimento : Date
  pagamento : Option Date
  semJuros : Cents
  juros : Cents

/-- A lease or long-term rental (n.º 9). Durations in one common unit. -/
structure Locacao where
  /-- "locação financeira"; otherwise long-term rental -/
  financeira : Bool
  opcaoCompra : Bool
  duracao : Nat
  /-- minimum lease period, if the contract sets one -/
  periodoMinimo : Option Nat
  vidaUtil : Nat
  valorMercado : Cents
  fimContrato : Date
  /-- eligible period of the operation covered by the contract -/
  periodoElegivel : Nat
  rendas : List Renda
  premiosSeguro : Cents

/-- Source: DL 159/2014 [corpo] art. 15 n.º 9 a), d), f) e g) (vigor 2024-05-16). A rent counts once paid; if the contract ends after the final payment date of the programme, only rents due and paid by that date count. -/
def rendaConta (l : Locacao) (dataFinalPagamentos : Date) (r : Renda) : Bool :=
  match r.pagamento with
  | none => false
  | some p => decide (dataFinalPagamentos < l.fimContrato →
      r.vencimento ≤ dataFinalPagamentos ∧ p ≤ dataFinalPagamentos)

/-- Rents that count, without the interest in them.
Source: DL 159/2014 [corpo] art. 15 n.º 9 a), d) e g) (vigor 2024-05-16). -/
def rendasElegiveis (l : Locacao) (dataFinalPagamentos : Date) : Cents :=
  ((l.rendas.filter (rendaConta l dataFinalPagamentos)).map (·.semJuros)).sum

/-- Case b): finance lease with a purchase option, or a minimum period equal to the useful life.
Source: DL 159/2014 [corpo] art. 15 n.º 9 b) (vigor 2024-05-16). -/
def casoB (l : Locacao) : Prop :=
  l.financeira = true ∧ (l.opcaoCompra = true ∨ l.periodoMinimo = some l.vidaUtil)

/-- Case c): finance lease without purchase option and shorter than the useful life.
Source: DL 159/2014 [corpo] art. 15 n.º 9 c) (vigor 2024-05-16). -/
def casoC (l : Locacao) : Prop :=
  l.financeira = true ∧ l.opcaoCompra = false ∧ l.duracao < l.vidaUtil

/-- Source: DL 159/2014 [corpo] art. 15 n.º 9 a) a g) (vigor 2024-05-16). Claimed rents, insurance and other costs are admissible: rents within those that count, insurance within the premiums, nothing else; market value as cap in case b); rents in proportion to the eligible period in case c). -/
def cumpre15_9 (l : Locacao) (dataFinalPagamentos : Date) (rendas seguros outros : Cents) : Prop :=
  rendas ≤ rendasElegiveis l dataFinalPagamentos ∧ seguros ≤ l.premiosSeguro ∧ outros ≤ 0 ∧
  (casoB l → rendas + seguros ≤ l.valorMercado) ∧
  (casoC l → rendas * l.duracao ≤
    rendasElegiveis l dataFinalPagamentos * (min l.periodoElegivel l.duracao : Nat))

/-- A finance lease escapes both the market-value cap and the proportional rule exactly when it has no
purchase option, lasts at least the useful life, and sets no minimum period equal to that life. -/
theorem locacao_sem_limite (l : Locacao) (hf : l.financeira = true) :
    (¬ casoB l ∧ ¬ casoC l) ↔
      (l.opcaoCompra = false ∧ l.vidaUtil ≤ l.duracao ∧ l.periodoMinimo ≠ some l.vidaUtil) := by
  unfold casoB casoC
  cases h : l.opcaoCompra <;> simp [hf]
  exact And.comm

/-! ## Art. 18.º and 19.º: large operations and revenue -/

/-- Facts about an operation that arts. 18 to 20 use. -/
structure Op18 where
  custoTotalElegivel : Cents
  assistenciaTecnica : Bool
  programaRegiaoAutonoma : Bool
  /-- "grande projeto" of art. 100 of Reg. 1303/2013 -/
  grandeProjeto : Bool
  /-- project of the contractual investment regime -/
  regimeContratualInvestimento : Bool

/-- Source: DL 159/2014 [corpo] art. 18 n.º 1 (vigor 2019-08-30). Homologation by CIC Portugal 2020 for a total eligible cost above 25 million euros, except technical assistance and the programmes of the autonomous regions. -/
def sujeitaAHomologacao (o : Op18) : Prop :=
  2500000000 < o.custoTotalElegivel ∧ o.assistenciaTecnica = false ∧ o.programaRegiaoAutonoma = false

instance (o : Op18) : Decidable (sujeitaAHomologacao o) := by unfold sujeitaAHomologacao; infer_instance

/-- Source: DL 159/2014 [corpo] art. 18 n.º 7 (vigor 2019-08-30). Major projects also go through the procedure of arts. 101 ff. of Reg. 1303/2013, prepared by the Agência. -/
def sujeitaAProcessoNaComissao (o : Op18) : Prop := o.grandeProjeto = true

/-- "Projetos referidos no artigo 18.º". `ampla` includes the operations above 25 million euros that
n.º 1 exempts. Source: DL 159/2014 [corpo] art. 18 n.ºs 1 e 7, art. 20 n.º 2 (vigor 2019-08-30). -/
def referidoNoArt18 (ampla : Bool) (o : Op18) : Prop :=
  o.grandeProjeto = true ∨
    if ampla then 2500000000 < o.custoTotalElegivel else sujeitaAHomologacao o

/-- Facts about a project that art. 19 uses. -/
structure Op19 where
  fundo : Fundo
  custoTotalElegivel : Cents
  auxilioEstado : Bool
  assistenciaTecnica : Bool
  instrumentoFinanceiro : Bool
  /-- public support computed from lump sums or standard scales of unit costs -/
  montantesUnicosOuTabelas : Bool

/-- Source: DL 159/2014 [corpo] art. 19 n.º 1 (vigor 2019-08-30). Projects whose eligible expenditure is reduced in advance: total eligible cost of 1 million euros or more, FEDER or FC, not State aid, technical assistance or financial instrument, support not based on lump sums or unit-cost scales. -/
def reducaoPorReceita (o : Op19) : Prop :=
  100000000 ≤ o.custoTotalElegivel ∧ (o.fundo = .feder ∨ o.fundo = .fc) ∧ o.auxilioEstado = false ∧
    o.assistenciaTecnica = false ∧ o.instrumentoFinanceiro = false ∧ o.montantesUnicosOuTabelas = false

instance (o : Op19) : Decidable (reducaoPorReceita o) := by unfold reducaoPorReceita; infer_instance

/-- Source: DL 159/2014 [corpo] art. 19 n.º 2 (vigor 2019-08-30). Potential net revenue: the discounted net revenue computed for the reference period or, if more advantageous, the one given by the flat rate of the sector (both amounts are inputs). -/
def receitaLiquida (calculada : Cents) (forfetaria : Option Cents) : Cents :=
  match forfetaria with
  | none => calculada
  | some f => min calculada f

/-- Source: DL 159/2014 [corpo] art. 19 n.ºs 1 e 2 (vigor 2019-08-30). Eligible expenditure after the advance reduction. -/
def despesaElegivel19 (o : Op19) (despesa calculada : Cents) (forfetaria : Option Cents) : Cents :=
  if reducaoPorReceita o then max 0 (despesa - receitaLiquida calculada forfetaria) else despesa

/-- Source: DL 159/2014 [corpo] art. 19 n.º 5 (vigor 2019-08-30). Projects outside n.º 1 with net revenue only during execution follow art. 65 n.º 8 of Reg. 1303/2013. -/
def aplicaArt65Regulamento (o : Op19) (receitaSoDuranteExecucao : Bool) : Prop :=
  receitaSoDuranteExecucao = true ∧ ¬ reducaoPorReceita o

/-- Cliff at one million euros: a project one cent below keeps its whole expenditure, so with net
revenue above one cent it has more eligible expenditure than the same project at the threshold. -/
theorem degrau_um_milhao (r : Cents) (h : 1 < r) :
    let o (x : Cents) : Op19 := ⟨.feder, x, false, false, false, false⟩
    despesaElegivel19 (o 100000000) 100000000 r none < despesaElegivel19 (o 99999999) 99999999 r none := by
  simp only [despesaElegivel19, reducaoPorReceita, receitaLiquida]
  simp
  omegaC

/-! ## Art. 20.º and 21.º: decision and acceptance -/

/-- Why the period of art. 20 n.º 1 stops. -/
inductive CausaSuspensao | pedidoAoCandidato | parecerPeritos
  deriving DecidableEq

/-- Source: DL 159/2014 [corpo] art. 20 n.º 4 (vigor 2015-10-07). Suspensions that count: every request for an opinion of outside experts, but only the first request to the applicant ("só pode ocorrer por uma vez"). -/
def suspensoesAdmitidas : Bool → List (CausaSuspensao × Nat × Nat) → List (Nat × Nat)
  | _, [] => []
  | usado, (.parecerPeritos, i) :: l => i :: suspensoesAdmitidas usado l
  | true, (.pedidoAoCandidato, _) :: l => suspensoesAdmitidas true l
  | false, (.pedidoAoCandidato, i) :: l => i :: suspensoesAdmitidas true l

/-- Source: DL 159/2014 [corpo] art. 20 n.º 2 (vigor 2015-10-07). The 60 days do not bind for the projects of art. 18.º nor for the contractual investment regime. -/
def semPrazoDecisao (ampla : Bool) (o : Op18) : Prop :=
  referidoNoArt18 ampla o ∨ o.regimeContratualInvestimento = true

/-- Working days to decide. Source: DL 159/2014 [corpo] art. 20 n.ºs 1 e 9 (vigor 2015-10-07). 60, plus an extension of up to 40 if observations were made in the hearing. -/
def diasDecisao (houveAlegacoes : Bool) (alargamento : Nat) : Nat :=
  60 + if houveAlegacoes then min alargamento 40 else 0

/-- Source: DL 159/2014 [corpo] art. 20 n.ºs 1, 4 e 9 (vigor 2015-10-07). Last day for the managing authority to decide, from the closing date for applications. -/
def fimDecisao (C : Cal) (dataLimiteCandidaturas : Date) (houveAlegacoes : Bool) (alargamento : Nat)
    (susp : List (CausaSuspensao × Nat × Nat)) : Nat :=
  prazoSusp C dataLimiteCandidaturas (diasDecisao houveAlegacoes alargamento)
    (suspensoesAdmitidas false susp)

/-- Source: DL 159/2014 [corpo] art. 20 n.º 3 (vigor 2015-10-07). The three possible decisions. -/
inductive Decisao20 | favoravel | desfavoravel | favoravelCondicionada

/-- Source: DL 159/2014 [corpo] art. 20 n.º 5 (vigor 2015-10-07). Last day to notify the decision: 5 working days from its date. -/
def fimNotificacao (C : Cal) (emissao : Date) : Nat := prazoUteis C emissao 5

/-- Elements of an approval and of its notice, where applicable.
Source: DL 159/2014 [corpo] art. 20 n.º 6 a) a m) (vigor 2015-10-07). -/
inductive Elemento20
  | a_beneficiario | b_programaFundoEixo | c_operacaoResultados | d_descricao | e_planoFinanceiro
  | f_datas | g_garantias | h_custoTotal | i_custoElegivel | j_participacaoBeneficiario
  | k_apoioPublicoETaxa | l_planoReembolsos | m_prazoAceitacao
  deriving DecidableEq

/-- Source: DL 159/2014 [corpo] art. 20 n.º 6 (vigor 2015-10-07). The approval must contain every element that applies. -/
def aprovacaoCompleta (aplicavel : Elemento20 → Bool) (contem : Elemento20 → Bool) : Prop :=
  ∀ e, aplicavel e = true → contem e = true

/-- Source: DL 159/2014 [corpo] art. 20 n.º 7 (vigor 2015-10-07). A change to a), b), i), j) or k) needs a new decision, before or after acceptance. -/
def exigeNovaDecisao : Elemento20 → Bool
  | .a_beneficiario | .b_programaFundoEixo | .i_custoElegivel | .j_participacaoBeneficiario
  | .k_apoioPublicoETaxa => true
  | _ => false

/-- Source: DL 159/2014 [corpo] art. 20 n.ºs 7 e 8 (vigor 2015-10-07). A change may be carried out: elements of n.º 7 need a new decision and, if the beneficiary asked, the explicit consent of the managing authority on file. -/
def alteracaoConcretizavel (e : Elemento20) (novaDecisao pedidoDoBeneficiario anuenciaExplicita : Bool) : Prop :=
  exigeNovaDecisao e = true →
    novaDecisao = true ∧ (pedidoDoBeneficiario = true → anuenciaExplicita = true)

/-- "Alargado até 40 dias úteis" cannot mean a total of 40: that is shorter than the 60 of n.º 1. -/
theorem alargamento_ate_40_seria_vazio (C : Cal) (s : Date) (x : Nat) :
    40 < diasDecisao true x ∧ addC C.biz s.toDays 40 < addC C.biz s.toDays (diasDecisao true x) := by
  have h : 40 < diasDecisao true x := by unfold diasDecisao; omega
  exact ⟨h, addC_strict C.biz _ h⟩

/-- Source: DL 159/2014 [corpo] art. 21 n.º 1 (vigor 2019-08-30). Form of acceptance: the signed acceptance, or a contract where specific rules provide for one. -/
def aceite (regulamentacaoPreveContrato termoAssinado contratoCelebrado : Bool) : Prop :=
  termoAssinado = true ∨ (regulamentacaoPreveContrato = true ∧ contratoCelebrado = true)

/-- Source: DL 159/2014 [corpo] art. 21 n.º 2 (vigor 2019-08-30). On day `hoje` the approval has lapsed: no acceptance within 30 working days of the notice of the decision, unless for a justified reason, not attributable to the beneficiary and accepted by the managing authority. -/
def caducou (C : Cal) (notificacao : Date) (aceitacao : Option Date) (hoje : Nat)
    (motivoJustificado naoImputavel aceitePelaAutoridade : Bool) : Prop :=
  prazoUteis C notificacao 30 < hoje ∧
    (∀ a, aceitacao = some a → prazoUteis C notificacao 30 < a.toDays) ∧
    ¬ (motivoJustificado = true ∧ naoImputavel = true ∧ aceitePelaAutoridade = true)

/-! ## Art. 23.º: reduction and revocation -/

/-- Facts behind the grounds for reduction of art. 23 n.º 2. -/
structure FactosReducao where
  obrigacoesIncumpridas : Bool
  despesaNaoJustificada : Bool
  custosSimplificados : Bool
  valoresAcimaDoPermitidoOuNaoElegiveis : Bool
  receitasNaoConsideradas : Bool
  /-- support financed by the FSE -/
  fse : Bool
  /-- non-certified trainer entity, or one without written contract, or trainers without teaching
  qualification, where applicable law requires it -/
  formacaoSemRequisitosExigiveis : Bool
  despesasSemRelacaoFaturaOuContabilidade : Bool
  incumpreInformacaoEPublicidade : Bool
  desrespeitaLegislacaoOuRegulamentacao : Bool
  /-- other ground (the list is introduced by "designadamente") -/
  outroFundamento : Bool

/-- Source: DL 159/2014 [corpo] art. 23 n.º 2 a) a g) (vigor 1900-01-01). Some ground for reducing the support exists. Unjustified expenditure is no ground under simplified costs. -/
def fundamentoReducao (x : FactosReducao) : Bool :=
  x.obrigacoesIncumpridas || (x.despesaNaoJustificada && !x.custosSimplificados) ||
  x.valoresAcimaDoPermitidoOuNaoElegiveis || x.receitasNaoConsideradas ||
  (x.fse && x.formacaoSemRequisitosExigiveis) || x.despesasSemRelacaoFaturaOuContabilidade ||
  x.incumpreInformacaoEPublicidade || x.desrespeitaLegislacaoOuRegulamentacao || x.outroFundamento

/-- Facts behind the grounds for revocation of art. 23 n.º 3. -/
structure FactosRevogacao where
  objetivosEssenciaisIncumpridos : Bool
  /-- "inexecução integral da candidatura nos termos em que foi aprovada" -/
  inexecucaoIntegral : Bool
  /-- changes to decisive elements that endanger the merit or financial soundness -/
  alteracoesQuePoemEmCausaOMerito : Bool
  alteracoesAceitesExpressamente : Bool
  formulariosForaDePrazo : Bool
  atrasoAceite : Bool
  /-- unauthorised interruption: first day, and day of resumption -/
  interrupcaoNaoAutorizada : Option (Nat × Nat)
  mesmosCustosSemCriterioDeImputacao : Bool
  processoDeficienteOuElementosNaoEnviadosOuDividasReiteradasAFormandos : Bool
  recusaControloOuAuditoria : Bool
  garantiaExigidaNaoApresentada : Bool
  formacaoUsadaParaProducao : Bool
  falsasDeclaracoesComEfeitoSubstancial : Bool
  outroFundamento : Bool

/-- Source: DL 159/2014 [corpo] art. 23 n.º 3 a) a k) (vigor 1900-01-01). Some ground for revoking the support exists. An unauthorised interruption counts only above 90 working days; accepted changes and accepted delays do not count. -/
def fundamentoRevogacao (C : Cal) (x : FactosRevogacao) : Bool :=
  x.objetivosEssenciaisIncumpridos || x.inexecucaoIntegral ||
  (x.alteracoesQuePoemEmCausaOMerito && !x.alteracoesAceitesExpressamente) ||
  (x.formulariosForaDePrazo && !x.atrasoAceite) ||
  (match x.interrupcaoNaoAutorizada with
    | none => false
    | some (i, r) => decide (90 < uteisEntre C i r)) ||
  x.mesmosCustosSemCriterioDeImputacao ||
  x.processoDeficienteOuElementosNaoEnviadosOuDividasReiteradasAFormandos ||
  x.recusaControloOuAuditoria || x.garantiaExigidaNaoApresentada || x.formacaoUsadaParaProducao ||
  x.falsasDeclaracoesComEfeitoSubstancial || x.outroFundamento

/-- What the managing authority may do. -/
structure Consequencia23 where
  podeReduzir : Bool
  podeRevogar : Bool
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 23 n.ºs 1 a 3 (vigor 1900-01-01). A ground of n.º 2 allows a reduction and, if the situation continues, revocation; a ground of n.º 3 allows revocation. -/
def consequencia23 (C : Cal) (red : FactosReducao) (situacaoMantemSe : Bool) (rev : FactosRevogacao) :
    Consequencia23 :=
  ⟨fundamentoReducao red, fundamentoRevogacao C rev || (fundamentoReducao red && situacaoMantemSe)⟩

/-- Source: DL 159/2014 [corpo] art. 23 n.º 3 d) (vigor 1900-01-01). When a late balance request is accepted, the eligible period still ends at the deadline for handing in that request. -/
def fimElegivelComAtrasoAceite (prazoPedidoSaldo _entregaEfetiva : Date) : Date := prazoPedidoSaldo

/-! ## Art. 24.º: duties of beneficiaries -/

/-- Phase in which the closure of the operation was included. -/
inductive FaseEncerramento
  | encerramento (data : Date)
  | aceitacaoDaDeclaracaoPelaComissao (data : Date)

/-- Start of the retention period. -/
def FaseEncerramento.inicio : FaseEncerramento → Date
  | .encerramento d => d
  | .aceitacaoDaDeclaracaoPelaComissao d => d

/-- Source: DL 159/2014 [corpo] art. 24 n.º 1 c) (vigor 2015-10-07). Last day on which documents must be kept: 3 years from the closure, or from the Commission's acceptance of the closure declaration, according to the phase; or the end of a longer period under national or State-aid law. -/
def fimConservacao (f : FaseEncerramento) (fimLegalSuperior : Option Date) : Date :=
  maisTardeOpt (addYears f.inicio 3) fimLegalSuperior

/-- Source: DL 159/2014 [corpo] art. 24 n.º 1 c) (vigor 2015-10-07). Accepted forms: originals or certified copies, on paper or, where the law allows, in digital form. -/
def suporteAceite (originalOuCopiaAutenticada digital digitalAdmissivel : Bool) : Prop :=
  originalOuCopiaAutenticada = true ∧ (digital = true → digitalAdmissivel = true)

/-- Source: DL 159/2014 [corpo] art. 24 n.º 1 g) (vigor 2015-10-07). Tax and social security situation in order up to the acceptance, or the other moment set for FEADER and FEAMP, and when each support is paid. -/
def situacaoRegular24 (f : Fundo) (regular : Date → Bool) (aceitacao : Date)
    (momentoRegulamentar : Option Date) (pagamentos : List Date) : Prop :=
  if (f = .feader ∨ f = .feamp) ∧ momentoRegulamentar.isSome then
    regular (momentoRegulamentar.getD aceitacao) = true
  else regular aceitacao = true ∧ ∀ p ∈ pagamentos, regular p = true

/-- The duties of art. 24 n.º 1 with no date or number in them, each true when met or not applicable. -/
structure OutrasObrigacoes24 where
  a_executaNosTermosAprovados : Bool
  b_permiteAcesso : Bool
  d_publicitaApoios : Bool
  e_mantemCondicoesLegais : Bool
  f_repoeMontantesECumpreSancoes : Bool
  h_contabilidade : Bool
  i_processoOrganizado : Bool
  j_forneceElementos : Bool
  k_transparenciaSemConflitos : Bool

/-- Source: DL 159/2014 [corpo] art. 24 n.ºs 1 e 2 (vigor 2015-10-07). All duties met. Under the FEADER integrated system or other simplified systems (n.º 2) the duties are those of EU and specific rules, an input. -/
def obrigacoesCumpridas (sistemaIntegradoFeader cumpreRegrasProprias : Bool)
    (documentosConservados situacaoRegular : Prop) (o : OutrasObrigacoes24) : Prop :=
  if sistemaIntegradoFeader then cumpreRegrasProprias = true
  else documentosConservados ∧ situacaoRegular ∧
    (o.a_executaNosTermosAprovados && o.b_permiteAcesso && o.d_publicitaApoios &&
     o.e_mantemCondicoesLegais && o.f_repoeMontantesECumpreSancoes && o.h_contabilidade &&
     o.i_processoOrganizado && o.j_forneceElementos && o.k_transparenciaSemConflitos) = true

/-- Source: DL 159/2014 [corpo] art. 21 n.º 3, art. 24 n.º 3 (vigor 2019-08-30). Managers are liable, after the beneficiary, for the duties of art. 24.º once support is accepted; for the return of amounts (n.º 1 f)), only those in office when the facts occurred. -/
def gestorResponde (gestorOuAdministrador aceitacaoFeita obrigacaoDeReposicao emFuncoesADataDosFactos : Bool) :
    Prop :=
  gestorOuAdministrador = true ∧ aceitacaoFeita = true ∧
    (obrigacaoDeReposicao = true → emFuncoesADataDosFactos = true)

/-- The three years of art. 24 may end before the ten years of art. 10 n.º 4: they do whenever the
programme closes less than seven calendar years after the final payment and no longer period applies. -/
theorem documentos_antes_dos_dez_anos (f : FaseEncerramento) (pagamentoFinal : Date)
    (hv : f.inicio.valid = true) (h : f.inicio.y + 3 < pagamentoFinal.y + 10) :
    fimConservacao f none < addYears pagamentoFinal 10 := by
  have hd : ∀ y m, daysInMonth y m ≤ 31 := by
    intro y m; unfold daysInMonth; split <;> (try split) <;> omega
  have h1 := hd (f.inicio.y + 3) f.inicio.m
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  show Date.key _ < Date.key _
  simp only [fimConservacao, maisTardeOpt, addYears, Date.key]
  omega

/-! ## Art. 25.º: payments -/

/-- At most one suspension, as an interval. -/
def umaSuspensao : Option (Nat × Nat) → List (Nat × Nat)
  | none => []
  | some p => [p]

/-- Source: DL 159/2014 [corpo] art. 25 n.º 2 a), n.º 7 a) (vigor 2020-03-28). Last day to decide a reimbursement request and order payment or give the reasons for refusal: 30 working days from receipt, with one suspension for clarifications. Same period for FSE projects. -/
def fimAnaliseReembolso (C : Cal) (rececao : Date) (esclarecimentos : Option (Nat × Nat)) : Nat :=
  prazoSusp C rececao 30 (umaSuspensao esclarecimentos)

/-- Source: DL 159/2014 [corpo] art. 25 n.º 2 b) (vigor 2020-03-28). If the request cannot be issued in that period for reasons not attributable to the beneficiary, the authority issues a payment as an advance. -/
def emiteAdiantamento (C : Cal) (rececao : Date) (esclarecimentos : Option (Nat × Nat)) (hoje : Nat)
    (pedidoEmitido imputavelAoBeneficiario : Bool) : Prop :=
  fimAnaliseReembolso C rececao esclarecimentos < hoje ∧ pedidoEmitido = false ∧
    imputavelAoBeneficiario = false

/-- Source: DL 159/2014 [corpo] art. 25 n.º 2 c) (vigor 2020-03-28). Last day to validate the expenditure and turn that advance into a reimbursement: 60 working days. The text gives no start; the payment of the advance is used. -/
def fimConversaoAdiantamento (C : Cal) (pagamentoAdiantamento : Date) : Nat :=
  prazoUteis C pagamentoAdiantamento 60

/-- Source: DL 159/2014 [corpo] art. 25 n.º 2 d) (vigor 2020-03-28). Advance on the final balance, only in exceptional situations recognised by CIC Portugal 2020: the support found due less 15 %, in units of 10⁻⁵ cent. -/
def adiantamentoSaldo (reconhecidoPelaCIC : Bool) (apoioAPagar : Cents) : Option Int :=
  if reconhecidoPelaCIC then some (scaled apoioAPagar (100000 - 15000)) else none

/-- Source: DL 159/2014 [corpo] art. 25 n.º 3 (vigor 2020-03-28). Payments before the final balance: at most 95 % of the amount of the financing decision. -/
def dentroDos95 (pagoAntesDoSaldo decisaoFinanciamento : Cents) : Prop :=
  scaled pagoAntesDoSaldo 100000 ≤ scaled decisaoFinanciamento 95000

/-- Source: DL 159/2014 [corpo] art. 25 n.º 3 (vigor 2020-03-28). The balance is paid only at the request of the managing authority, after the beneficiary's final request and confirmation that the operation was carried out; payments depend on the funds available. -/
def saldoPagavel (pedidoBeneficiario execucaoConfirmada pedidoAutoridade disponibilidade : Bool) : Prop :=
  pedidoBeneficiario = true ∧ execucaoConfirmada = true ∧ pedidoAutoridade = true ∧ disponibilidade = true

/-- Bases for an advance (art. 25 n.º 4). -/
inductive BaseAdiantamento
  | garantiaIdonea
  | faturasOuEquivalentes
  /-- other form set by specific rules, with its maximum -/
  | outraModalidade (previstaEmRegulamento : Bool) (valorMaximo : Cents)

/-- Source: DL 159/2014 [corpo] art. 25 n.ºs 4, 6 e 11 (vigor 2020-03-28). Advances on one of three bases; not for the FSE (n.º 6) nor, under n.º 11, for FEADER and FEAMP. -/
def adiantamentoAdmitido (f : Fundo) (b : BaseAdiantamento) (valor : Cents) : Prop :=
  (f = .feder ∨ f = .fc) ∧
    match b with
    | .garantiaIdonea => True
    | .faturasOuEquivalentes => True
    | .outraModalidade prevista maximo => prevista = true ∧ valor ≤ maximo

/-- Source: DL 159/2014 [corpo] art. 25 n.º 4 b) (vigor 2020-03-28). Last day to prove full payment of the invoices behind an advance: 30 working days from the payment of the advance. -/
def fimComprovativos (C : Cal) (pagamentoAdiantamento : Date) : Nat := prazoUteis C pagamentoAdiantamento 30

/-- Source: DL 159/2014 [corpo] art. 25 n.º 5 (vigor 2020-03-28). Part of an advance to recover: what was not used in the periods and conditions set. -/
def adiantamentoARecuperar (adiantado utilizadoNosPrazosECondicoes : Cents) : Cents :=
  max 0 (adiantado - utilizadoNosPrazosECondicoes)

/-- Source: DL 159/2014 [corpo] art. 25 n.º 6 a) (vigor 2020-03-28). FSE advance once the operation starts: up to 15 % of the total approved (yearly application) or of the value approved for each civil or school year (`valorDoAno`, multi-year application). -/
def adiantamentoFSE (iniciada plurianual : Bool) (totalAprovado valorDoAno adiantamento : Cents) : Prop :=
  iniciada = true ∧
    scaled adiantamento 100000 ≤ scaled (if plurianual then valorDoAno else totalAprovado) 15000

/-- Source: DL 159/2014 [corpo] art. 25 n.º 6 b) (vigor 2020-03-28). FSE: advance plus interim reimbursements within the maximum set by the managing authority, itself at most 85 % of the total approved. -/
def intermediosFSE (adiantamento reembolsos maximoDaAutoridade totalAprovado : Cents) : Prop :=
  adiantamento + reembolsos ≤ maximoDaAutoridade ∧
    scaled maximoDaAutoridade 100000 ≤ scaled totalAprovado 85000

/-- Source: DL 159/2014 [corpo] art. 25 n.º 7 b) (vigor 2020-03-28). Multi-year FSE applications: payment depends on the information for the yearly report, unless a justified reason is accepted. -/
def pagamentoCondicionadoCumprido (plurianual informacaoPrestada motivoJustificadoAceite : Bool) : Prop :=
  plurianual = true → informacaoPrestada = true ∨ motivoJustificadoAceite = true

/-- Source: DL 159/2014 [corpo] art. 25 n.º 7 c) e d) (vigor 2020-03-28). FSE: last day to request the final balance, 45 working days from the end of the operation, which is the final date of its last action in the approved schedule. -/
def fimPedidoSaldoFSE (C : Cal) (dataFinalUltimaAcaoNoCronograma : Date) : Nat :=
  prazoUteis C dataFinalUltimaAcaoNoCronograma 45

/-- Source: DL 159/2014 [corpo] art. 25 n.º 7 c), n.º 7 a) parte final (vigor 2020-03-28). FSE: last day to decide the balance request, the 45 working days that follow `inicio`, with one suspension for documents or clarifications. `inicio` is the date of the request or, in another reading, the end of the period to make it. -/
def fimDecisaoSaldoFSE (C : Cal) (inicio : Date) (esclarecimentos : Option (Nat × Nat)) : Nat :=
  prazoSusp C inicio 45 (umaSuspensao esclarecimentos)

/-- Source: DL 159/2014 [corpo] art. 25 n.º 7 e) (vigor 2020-03-28). Multi-year FSE applications: the approval may be revised if the funding approved for a civil year was not fully used. -/
def podeReverAprovacao (plurianual : Bool) (aprovadoNoAno executadoNoAno : Cents) : Prop :=
  plurianual = true ∧ executadoNoAno < aprovadoNoAno

/-- Source: DL 159/2014 [corpo] art. 25 n.º 9 (vigor 2020-03-28). Last day to pay in full: 45 working days from the date of the payment request by the beneficiary. Set-off of credits is allowed; seizure, attachment and assignment are not. -/
def fimPagamento (C : Cal) (pedido : Date) : Nat := prazoUteis C pedido 45

/-- Facts that allow payments to be suspended. -/
structure FactosSuspensao where
  semSituacaoRegularFiscalSegSocialOuRestituicoes : Bool
  deficienciasNoProcesso : Bool
  elementosNaoEnviadosNoPrazo : Bool
  justificacaoAceite : Bool
  mudancaContaSemComunicacaoPrevia : Bool
  /-- situations of art. 14.º or serious administrative inquiries -/
  situacoesArt14OuAveriguacoes : Bool
  dividasAFormandos : Bool
  fse : Bool

/-- Source: DL 159/2014 [corpo] art. 25 n.º 10 a) a f) (vigor 2020-03-28). Payment may be suspended until the situation is put right or decided. Missing documents do not count if the justification is accepted; debts to trainees count only in FSE funding. -/
def podeSuspenderPagamento (x : FactosSuspensao) : Bool :=
  x.semSituacaoRegularFiscalSegSocialOuRestituicoes || x.deficienciasNoProcesso ||
  (x.elementosNaoEnviadosNoPrazo && !x.justificacaoAceite) || x.mudancaContaSemComunicacaoPrevia ||
  x.situacoesArt14OuAveriguacoes || (x.dividasAFormandos && x.fse)

/-- Which payment rules apply. -/
inductive RegimePagamento | geral | fse | fseEspecificoCIC | regulamentosEuropeus
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 25 n.ºs 6, 7, 11 e 12 (vigor 2020-03-28). FEADER and FEAMP follow the EU regulations; the FSE has its own rules, or a specific system set by CIC Portugal 2020 in exceptional, reasoned situations. -/
def regimePagamento (f : Fundo) (excecionalFundamentadoDeliberadoPelaCIC : Bool) : RegimePagamento :=
  match f with
  | .feader | .feamp => .regulamentosEuropeus
  | .fse => if excecionalFundamentadoDeliberadoPelaCIC then .fseEspecificoCIC else .fse
  | _ => .geral

/-- The FSE balance may lawfully be decided as late as the last day to pay it in full, and no earlier
limit exists: for every calendar, every suspension, and whether the 45 days run from the request or
from a later day. -/
theorem saldo_FSE_decisao_nao_antes_do_pagamento (C : Cal) (pedido inicio : Date)
    (e : Option (Nat × Nat)) (he : ∀ p, e = some p → p.1 ≤ p.2)
    (h : pedido.toDays ≤ inicio.toDays) :
    fimPagamento C pedido ≤ fimDecisaoSaldoFSE C inicio e := by
  have h1 : prazoUteis C pedido 45 ≤ prazoUteis C inicio 45 := by
    simpa [prazoUteis, cpaEnd] using roll_mono C.opn (addC_mono_s C.biz h 45)
  refine Nat.le_trans h1 (suspensao_nunca_encurta C inicio 45 (umaSuspensao e) ?_)
  intro p hp
  cases e with
  | none => simp [umaSuspensao] at hp
  | some q => simp [umaSuspensao] at hp; subst hp; exact he _ rfl

/-- Example with the national calendar: request on 2 March 2020, clarifications asked on 16 March and
given on 31 March. The decision is due after the last day for payment. -/
theorem saldo_FSE_exemplo :
    fimPagamento pt ⟨2020, 3, 2⟩ <
      fimDecisaoSaldoFSE pt ⟨2020, 3, 2⟩ (some (toDays ⟨2020, 3, 16⟩, toDays ⟨2020, 3, 31⟩)) := by
  decide +kernel

/-- For the FSE the 85 % ceiling always keeps interim payments inside the 95 % of n.º 3. -/
theorem fse_dentro_dos_95 (a r m t : Cents) (ht : 0 ≤ t) (h : intermediosFSE a r m t) :
    dentroDos95 (a + r) t := by
  unfold intermediosFSE dentroDos95 scaled at *
  omegaC

/-- The advance on the balance of n.º 2 d) goes beyond the 95 % of n.º 3: with 95 % already paid and a
5 % balance found due, the payments before its validation reach 99,25 % of the decision. -/
theorem adiantamento_do_saldo (d pago saldo : Cents) (h1 : scaled pago 100000 = scaled d 95000)
    (h2 : pago + saldo = d) :
    ∃ x, adiantamentoSaldo true saldo = some x ∧ scaled pago 100000 + x = scaled d 99250 := by
  refine ⟨_, rfl, ?_⟩
  unfold scaled at *
  omegaC

/-! ## Art. 26.º: recovery -/

/-- Source: DL 159/2014 [corpo] art. 26 n.º 1 (vigor 2015-10-07). Amounts unduly received are a debt of the entity that benefited: breach of duties, any irregularity, or a missing or lost condition. -/
def constituiDivida (incumprimento irregularidade requisitoInexistenteOuPerdido : Bool) : Prop :=
  incumprimento = true ∨ irregularidade = true ∨ requisitoInexistenteOuPerdido = true

/-- Source: DL 159/2014 [corpo] art. 26 n.º 3 (vigor 2015-10-07). Last day to return the amount: 30 working days from receipt of the notice. -/
def fimReposicao (C : Cal) (rececaoNotificacao : Date) : Nat := prazoUteis C rececaoNotificacao 30

/-- Source: DL 159/2014 [corpo] art. 26 n.º 3 (vigor 2015-10-07). Yearly default rate: special EU provision if any, otherwise the legal rate of CC art. 559.º n.º 1. -/
def taxaMora (taxaEuropeiaEspecial : Option Rate) (taxaLegal : Rate) : Rate :=
  taxaEuropeiaEspecial.getD taxaLegal

/-- Source: DL 159/2014 [corpo] art. 26 n.º 3 (vigor 2015-10-07). Default interest on a debt paid in full on day `pagamento`, from the end of the voluntary period, in units of 10⁻⁵ cent times (days/days of the year). The text does not fix the day-count basis. -/
def jurosMora (C : Cal) (rececaoNotificacao : Date) (pagamento : Nat) (divida : Cents) (taxa : Rate) : Int :=
  scaled divida taxa * (pagamento - fimReposicao C rececaoNotificacao : Nat)

/-- Ways to recover. -/
inductive ViaRecuperacao
  | nenhuma | compensacaoMesmoPrograma | compensacaoOutroPrograma | compensacao | execucaoFiscal
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 26 n.ºs 4, 5 e 9 (vigor 2015-10-07). Without voluntary
payment or execution of the guarantee: set-off against amounts already established; in cohesion
funds "primeiramente" in the same programme, then in another (payment requests already submitted),
then the general set-off of n.º 4; failing that, tax enforcement. -/
def viaRecuperacao (f : Fundo) (pagouOuGarantiaExecutada : Bool)
    (apuradoMesmoPrograma pedidosSubmetidosOutroPrograma apuradoQualquer : Bool) : ViaRecuperacao :=
  if pagouOuGarantiaExecutada then .nenhuma
  else if f.coesao && apuradoMesmoPrograma then .compensacaoMesmoPrograma
  else if f.coesao && pedidosSubmetidosOutroPrograma then .compensacaoOutroPrograma
  else if apuradoQualquer then .compensacao
  else .execucaoFiscal

/-- Cohesion funds: with no set-off in a programme, amounts already established from any other
source are still set off (n.º 4) before tax enforcement. -/
example : viaRecuperacao .feder false false false true = .compensacao := rfl

/-- Source: DL 159/2014 [corpo] art. 26 n.º 6 (vigor 2015-10-07). Payment in instalments may be authorised: no voluntary payment, reasoned request of the debtor, at most 36 monthly instalments, with interest at the rate of CC art. 559.º n.º 1. -/
def prestacoesAutorizaveis (pagouVoluntariamente requerimentoFundamentado : Bool) (nPrestacoesMensais : Nat)
    (taxaAplicada taxaLegal : Rate) : Prop :=
  pagouVoluntariamente = false ∧ requerimentoFundamentado = true ∧
    1 ≤ nPrestacoesMensais ∧ nPrestacoesMensais ≤ 36 ∧ taxaAplicada = taxaLegal

/-- Source: DL 159/2014 [corpo] art. 26 n.º 7 (vigor 2015-10-07). Amount due at instalment `k` (from 0): if it was missed, all the remaining ones fall due at once. -/
def exigivel (prestacoes : List Cents) (k : Nat) (falhou : Bool) : Cents :=
  if falhou then (prestacoes.drop k).sum else (prestacoes.drop k).headD 0

/-- Source: DL 159/2014 [corpo] art. 26 n.º 8 (vigor 2015-10-07). Partial recovery goes first to interest and then to capital; if the creditor agrees (CC art. 785.º n.º 2), capital may come first. Returns (to interest, to capital). -/
def imputacao (credorConcordaCapitalPrimeiro : Bool) (recuperado juros capital : Cents) : Cents × Cents :=
  if credorConcordaCapitalPrimeiro then
    let c := min recuperado capital
    (min (recuperado - c) juros, c)
  else
    let j := min recuperado juros
    (j, min (recuperado - j) capital)

/-- Source: DL 159/2014 [corpo] art. 26 n.º 11 (vigor 2015-10-07). In tax enforcement, those who managed the beneficiary when the facts occurred are liable after it, under CPPT art. 153.º. -/
def gestorRespondeExecucao (gestorADataDosFactos condicoesArt153CPPT : Bool) : Prop :=
  gestorADataDosFactos = true ∧ condicoesArt153CPPT = true

/-- What happens with a debt. -/
inductive Destino | naoDesencadeia | podePrescindir | recupera
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 26 n.ºs 12 e 13 (vigor 2015-10-07). No recovery procedure up to the amount set each year by the budget execution decree (`limiar`); up to 100 €, per beneficiary and operation, the entity may waive recovery; otherwise it recovers. -/
def destinoDivida (limiar divida : Cents) : Destino :=
  if divida ≤ limiar then .naoDesencadeia
  else if divida ≤ 10000 then .podePrescindir
  else .recupera

/-- Source: DL 159/2014 [corpo] art. 26 n.º 13 (vigor 2015-10-07). The entity may also declare the debt impossible to collect, by a reasoned decision. -/
def incobravel (impossibilidade decisaoFundamentada : Bool) : Prop :=
  impossibilidade = true ∧ decisaoFundamentada = true

/-- Special guarantees of these claims and the claims that rank just before each one. -/
inductive Garantia26 | privilegioMobiliarioGeral | privilegioImobiliario | hipotecaLegal

/-- Provisions of the Civil Code whose claims come first. -/
inductive CreditosCC | art736n1 | art748 | art705a
  deriving DecidableEq, Repr

/-- Source: DL 159/2014 [corpo] art. 26 n.º 16 a) a c) (vigor 2015-10-07). Claims and default interest rank immediately after: general movable privilege, CC 736.º n.º 1; immovable privilege, CC 748.º; legal mortgage, CC 705.º a). -/
def logoApos : Garantia26 → CreditosCC
  | .privilegioMobiliarioGeral => .art736n1
  | .privilegioImobiliario => .art748
  | .hipotecaLegal => .art705a

/-- The waiver of n.º 13 has a use exactly in years when the threshold of n.º 12 is below 100 €
(both measured on the same debt). -/
theorem dispensa_100_absorvida (limiar : Cents) :
    (∃ d, destinoDivida limiar d = .podePrescindir) ↔ limiar < 10000 := by
  constructor
  · rintro ⟨d, h⟩
    unfold destinoDivida at h
    split at h
    · cases h
    · split at h
      · omegaC
      · cases h
  · intro h
    refine ⟨10000, ?_⟩
    unfold destinoDivida
    rw [if_neg (by omegaC), if_pos (by omegaC)]

/-- Without the creditor's consent, capital is only reduced once all the interest is covered. -/
theorem capital_so_depois_dos_juros (r j c : Cents) (h : 0 < (imputacao false r j c).2) :
    (imputacao false r j c).1 = j := by
  simp only [imputacao, Bool.false_eq_true, if_false] at *
  omegaC

/-- A return made on or before the last day carries no default interest. -/
theorem sem_mora_no_prazo (C : Cal) (n : Date) (p : Nat) (d : Cents) (t : Rate)
    (h : p ≤ fimReposicao C n) : jurosMora C n p d t = 0 := by
  unfold jurosMora; rw [Nat.sub_eq_zero_of_le h]; simp

end Law.Acts.DL_159_2014.P001
