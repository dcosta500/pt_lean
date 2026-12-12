import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting
import Law.Fiscal.CIEC

/-!
# DL n.º 73/2010 and the Código dos Impostos Especiais de Consumo (CIEC) in its annex — batch 001

Unqualified articles are those of the CIEC (ctx `anexo`).

## Articles formalized (none triaged)
Decreto: 2 (transition of old statuses), 7 (repeal and transitional survival), 8 (entry into force).
CIEC: 10-B (replacement of the DIC), 11 (notification of the assessment), 15, 17, 18, 19 (refunds), 23, 24, 29, 32, 33
(statuses and tax warehouse: requirements, tacit refusal, revocation), 34 (records), 36, 43, 46 (movement under
suspension), 48, 50 (losses), 54, 55, 56, 59 (guarantees).

## Modelling choices
* Money in cents, rates in milli-percent; `Law.scaled` results are in 10⁻⁵ cent, because no rounding rule is given.
* Dates are compared by day number (`Antes`). Periods in days do not count the day of the event; months and years
  end on the corresponding day (`Law.LGT.Deadlines`). These are calendar ends, before any transfer to the next working
  day (CPPT art. 20 n.º 1, CC art. 279). Working days depend on a calendar `Cal` (`Law.Prazos`).
* Judgments and outside facts (idoneidade fiscal, negligência grave, prova suficiente, "casos especiais") are `Bool`s.
* Lists introduced by "nomeadamente" (art. 19 n.º 1, 33 n.os 2 and 3) keep an input for the cases not named.

## Readings
* Art. 10-B n.º 2 b): the length of the "prazo de caducidade" is a parameter in years (4 in LGT 45 n.º 1; other cases
  in LGT 45 and 46), counted, as n.º 2 says, from the assessment.
* Art. 15 n.º 3 "sem prejuízo": the 2-working-day limits of 17 a) and 18 a) are added to the three years
  (`cumulativo = true`) or replace them (`false`); `prazo15_leituras` gives the difference.
* Arts. 23, 29, 32, "contraordenação tributária punível com coima igual ou superior a 5 000 (euro)": the upper limit of
  the frame reaches 5 000 (`porMaximo = true`) or the lower limit does (`false`). `frame_rgit109` shows that this decides
  whether the RGIT 109 infractions count at all. "Nos últimos cinco anos" is counted from the conviction.
* Same articles: "com prestação de garantia" is attached to payment in instalments only.
* Art. 43 n.º 1: the five-day limit is written for the report of the recipient; no limit is written for n.os 2 and 3.
* Art. 46 n.º 4: the four months for proof concern only the case of n.º 3 ("dessa última data").
* Art. 48: only the part of the loss above the limit is taxable (art. 9 n.º 6 a): "perdas que ultrapassem os limites").
* Art. 56 n.º 2: each percentage applies to its own part of the monthly average.

## Findings
* `sociedade_contraordenacao_irrelevante`: the conviction requirement of 23 n.º 2 b), 29 n.º 1 b) and 32 n.º 2 a) looks,
  for a company, only at its members, managers and directors, not at the company. RGIT 7 n.º 4 says that the company's
  liability for contraordenações excludes that of its agents. So contraordenações committed for the company, of any
  amount, never meet the requirement. Only the open test of "idoneidade fiscal" can catch them.
* `garantia55n9_leituras`: in 55 n.º 9 b), "A outro Estado-Membro ou, quando expedidos por via marítima, com o acordo
  desse Estado", the "ou" read literally waives the guarantee for every destination State and leaves the agreement
  without effect. The text before Lei 24-E/2022 was "A outro Estado membro, com o acordo desse Estado".
* `art43_omite_g`: 43 n.º 2 has the customs office send the report for recipients of 6 n.º 1 a) to d). Art. 9 n.º 2 b) and
  n.º 7 group these with g) (EU defence forces). For g), 43 n.º 1 leaves the report to the forces themselves.
* `art55_n13_taxa_zero`: 55 n.º 13 halves the n.º 5 minimum for shippers of zero-rated products, but for one who ships
  only those that minimum is already zero, and the € 2 500 of n.º 8 that does bind them is not reduced.
* `remissao_artigo26`: decreto 2 n.º 2 places the status of destinatário registado in "artigo 26.º do CIEC"; it is in
  art. 28 (art. 26 is about production warehouses).

## Observations that are not findings
* `erro_neutro_sem_substituicao`: after day 14 a DIC whose error leaves the tax unchanged (always so at a zero rate)
  has no replacement period in 10-B n.º 2.
* `cobrado_nao_reembolsavel`: amounts from € 10 to € 24,99 are collected (12 n.º 3) but not refunded (15 n.º 4).
* `global_cobre_iff`: the 10 % minimum of 55 n.º 5 satisfies n.º 7 for equal movements only from ten a month.

## Left out
Art. 55 n.º 4 (a guarantee may be global or individual and is valid in the whole Community); content of forms and the special-part documents of 24 n.º 2 c) (one input); 11 n.º 5 (customs law, only named); the SPNE
notification rules saved by 11 n.os 1 and 4; internal steps of 33 n.º 5; 36 n.º 3 (automatic code); the small wine
producers' regime saved by 55 n.os 8 and 13.
-/

namespace Law.Acts.DL_73_2010.P001
open Law Law.Date
open Law.LGT.Deadlines (addYears addMonths)
open Law.Prazos (Cal addC)

/-- `t` is not later than `lim`. -/
def Antes (t lim : Date) : Prop := t.toDays ≤ lim.toDays

instance (a b : Date) : Decidable (Antes a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- Later of two dates. -/
def maisTarde (a b : Date) : Date := if a.toDays ≤ b.toDays then b else a

/-! ## Decreto: entry into force, repeal, transition -/

/-- Publication: Diário da República n.º 118/2010, Série I, 2010-06-21. -/
def publicacao : Date := ⟨2010, 6, 21⟩

/-- The parts of the CIEC that art. 8 distinguishes. -/
inductive Parte | expedidorRegistado | restante
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [decreto] art. 8 n.º 1–2 (vigor 1900-01-01). Entry into force 30 days after publication;
the rules on the expedidor registado (CIEC art. 31) on 1 January 2011. -/
def entradaEmVigor : Parte → Date
  | .restante => addDays publicacao 30
  | .expedidorRegistado => ⟨2011, 1, 1⟩

example : entradaEmVigor .restante = ⟨2010, 7, 21⟩ := by decide +kernel

/-- What a movement must be for the old arts. 32 to 36 to survive: a) duty-suspended movement inside Portugal or
dispatch to another Member State; b) duty-suspended receipt from another Member State, dispatched under the
formalities of arts. 15 n.º 6 and 18 of Directive 92/12/CEE. -/
inductive Operacao
  | circulacaoNacionalOuExpedicaoUE (suspensao : Bool)
  | rececaoDeOutroEM (suspensao formalidades92_12 : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [decreto] art. 7 n.º 1–2 (vigor 1900-01-01). Whether article `art` of the old Code (DL 566/99)
applies at `t`: repealed when this decree enters into force, except arts. 32 to 36, until 31-12-2010, for the
movements of a) and b). -/
def antigoCodigoAplicavel (art : Nat) (op : Operacao) (t : Date) : Prop :=
  ¬ Antes (entradaEmVigor .restante) t ∨
  (32 ≤ art ∧ art ≤ 36 ∧ Antes t ⟨2010, 12, 31⟩ ∧
    match op with
    | .circulacaoNacionalOuExpedicaoUE s => s = true
    | .rececaoDeOutroEM s f => s = true ∧ f = true
    | .outra => False)

/-- Source: DL 73/2010 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Items of RGIT art. 109 n.º 2 repealed. -/
def alineaRGIT109n2Revogada (alinea : Char) : Bool := alinea == 'g' || alinea == 'i' || alinea == 'j'

/-- The old surviving articles and the new rules on the registered consignor never apply together. -/
theorem antigo_e_expedidor_disjuntos (art : Nat) (op : Operacao) (t : Date)
    (h : antigoCodigoAplicavel art op t) : ¬ Antes (entradaEmVigor .expedidorRegistado) t := by
  have e1 : (entradaEmVigor .restante).toDays = (⟨2010, 7, 21⟩ : Date).toDays := by decide
  have e2 : (⟨2010, 7, 21⟩ : Date).toDays < (⟨2011, 1, 1⟩ : Date).toDays := by decide
  have e3 : (⟨2010, 12, 31⟩ : Date).toDays < (⟨2011, 1, 1⟩ : Date).toDays := by decide
  simp only [antigoCodigoAplicavel, Antes] at *
  show ¬ (⟨2011, 1, 1⟩ : Date).toDays ≤ t.toDays
  rcases h with h | h
  · omega
  · have := h.2.2.1; omega

/-- Statuses under the CIEC. -/
inductive Estatuto | depositarioAutorizado | destinatarioRegistado | destinatarioTemporario | expedidorRegistado
  deriving DecidableEq, Repr

/-- Article of the CIEC that defines each status (headings of arts. 22, 28, 30 and 31). -/
def artigoDoEstatuto : Estatuto → Nat
  | .depositarioAutorizado => 22
  | .destinatarioRegistado => 28
  | .destinatarioTemporario => 30
  | .expedidorRegistado => 31

/-- Holders of authorisations granted under the old Code. -/
inductive AntigoTitular | depositarioAutorizado | operadorRegistado
  deriving DecidableEq, Repr

/-- Last day to file the express declaration to the contrary: three months from entry into force. -/
def fimDeclaracaoContraria : Date := addMonths (entradaEmVigor .restante) 3

example : fimDeclaracaoContraria = ⟨2010, 10, 21⟩ := by decide

/-- Source: DL 73/2010 [decreto] art. 2 n.º 1–3 (vigor 1900-01-01). Status after the decree, with no further
formality: an authorised warehousekeeper keeps it; a registered trader becomes destinatário registado unless an
express declaration to the contrary (`declaracao`, its date) is filed within three months. -/
def estatutoTransitorio : AntigoTitular → (declaracao : Option Date) → Option Estatuto
  | .depositarioAutorizado, _ => some .depositarioAutorizado
  | .operadorRegistado, none => some .destinatarioRegistado
  | .operadorRegistado, some d =>
      if Antes d fimDeclaracaoContraria then none else some .destinatarioRegistado

/-- **Finding.** Decreto art. 2 n.º 2 says "o estatuto de destinatário registado, previsto no artigo 26.º do CIEC",
but no status is defined in art. 26 (which deals with the yield rates of production warehouses). -/
theorem remissao_artigo26 : ∀ e, artigoDoEstatuto e ≠ 26 := by intro e; cases e <;> decide

/-! ## Arts. 10-B and 11: replacing the DIC, notifying the assessment -/

/-- Day `d` of the globalisation month, i.e. the month after the month `m` of year `a` in which the products were
released for consumption (art. 10-A n.º 1; under special legislation, after the last month of its period). -/
def diaDaGlobalizacao (a m d : Nat) : Date := if m = 12 then ⟨a + 1, 1, d⟩ else ⟨a, m + 1, d⟩

/-- Data of a replacement of a DIC. `liquidado`: tax assessed; `devido`: tax that results from the correction. -/
structure SubstituicaoDIC where
  ano : Nat
  mes : Nat
  liquidacao : Date
  imputavelAoSujeito : Bool
  liquidado : Cents
  devido : Cents
  pedido : Date

/-- Source: DL 73/2010 [anexo] art. 10-B n.º 2 (vigor 2023-01-01). Last day of the later replacement, counted from the
assessment: a) the three years of art. 15 if the tax goes down; b) the caducity period (`anosCaducidade`) if it goes up.
`none`: the text gives no period. The contraordenação liability is not affected. -/
def fimSubstituicaoTardia (anosCaducidade : Nat) (s : SubstituicaoDIC) : Option Date :=
  if s.imputavelAoSujeito = false then none
  else if s.devido < s.liquidado then some (addYears s.liquidacao 3)
  else if s.liquidado < s.devido then some (addYears s.liquidacao anosCaducidade)
  else none

/-- Source: DL 73/2010 [anexo] art. 10-B n.º 1–2 (vigor 2023-01-01). The DIC may be replaced until the 14th of the
globalisation month, whatever the reason, and later only within the periods of n.º 2. -/
def podeSubstituir (anosCaducidade : Nat) (s : SubstituicaoDIC) : Prop :=
  Antes s.pedido (diaDaGlobalizacao s.ano s.mes 14) ∨
  ∃ f, fimSubstituicaoTardia anosCaducidade s = some f ∧ Antes s.pedido f

/-- After the 14th, an error that leaves the amount unchanged cannot be corrected by replacement under n.º 2. -/
theorem erro_neutro_sem_substituicao (k : Nat) (s : SubstituicaoDIC) (h : s.devido = s.liquidado)
    (hp : ¬ Antes s.pedido (diaDaGlobalizacao s.ano s.mes 14)) : ¬ podeSubstituir k s := by
  rintro (h1 | ⟨f, hf, _⟩)
  · exact hp h1
  · unfold fimSubstituicaoTardia at hf
    rw [h] at hf
    split at hf
    · cases hf
    · simp only [Int.lt_irrefl, if_false] at hf; cases hf

/-- With the general four-year caducity, corrections against the taxpayer stay open at least 362 days longer than
corrections in the taxpayer's favour. -/
theorem janela_desfavoravel_mais_longa (l : Date) (hy : 1 ≤ l.y) :
    (addYears l 3).toDays + 362 ≤ (addYears l 4).toDays := by
  have := Law.LGT.Deadlines.toDays_addYears_gap l 3 1 hy
  simp only [Nat.reduceAdd, Nat.mul_one] at this; omega

/-- Means of notification in art. 11. -/
inductive Via
  | eletronicaAutomatica
  | postalSimplesDomicilioFiscal
  | cartaRegistadaAposAudicaoPrevia
  | legislacaoAduaneira
  deriving DecidableEq, Repr

/-- Situations distinguished by art. 11. `oficiosa`: assessment by the customs office after a missing or late
assessment attributable to the taxpayer, or an error, omission or irregularity that affects the amount. -/
inductive Liquidacao
  | globalizada (ano mes : Nat) (eletronicaPossivel : Bool)
  | semEstatuto
  | importacao
  | oficiosa
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 11 n.º 1–3, 5–6 (vigor 2023-01-01). Means and last day for notifying the assessment:
electronic by the 15th of the globalisation month; if not possible, simple post by the 20th; taxpayers with no status,
simple post, no date; import, customs law; ex officio assessment, registered letter after a prior hearing, no date. -/
def notificacao : Liquidacao → Via × Option Date
  | .globalizada a m true => (.eletronicaAutomatica, some (diaDaGlobalizacao a m 15))
  | .globalizada a m false => (.postalSimplesDomicilioFiscal, some (diaDaGlobalizacao a m 20))
  | .semEstatuto => (.postalSimplesDomicilioFiscal, none)
  | .importacao => (.legislacaoAduaneira, none)
  | .oficiosa => (.cartaRegistadaAposAudicaoPrevia, none)

/-- Source: DL 73/2010 [anexo] art. 11 n.º 4 (vigor 2023-01-01). Day number on which an electronic notification is
effective: the 5th day after it is made available, unless the taxpayer proves that, for a reason not attributable to
the taxpayer, it happened later (`provada`: the day proved). -/
def diaNotificado (disponibilizada : Nat) (provada : Option Nat) : Nat :=
  match provada with
  | none => disponibilizada + 5
  | some d => max (disponibilizada + 5) d

/-- An electronic notification made available by the 15th is deemed made by the 20th of the same month, the same limit
as the postal route; so the month that fixes the payment date (art. 12 n.º 1) does not depend on the route. -/
theorem eletronica_ate_dia_20 (a m d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 15) :
    diaNotificado (toDays ⟨a, m, d⟩) none ≤ toDays ⟨a, m, 20⟩ := by
  simp only [diaNotificado, toDays]; omega

/-! ## Arts. 15 and 17 to 19: refunds -/

inductive Fundamento | erroNaLiquidacao | expedicao | exportacao | retiradaDoMercado
  deriving DecidableEq, Repr

/-- Data of a refund claim. `sujeitoPassivo`: one of those of art. 4 n.º 1 or n.º 2 a). -/
structure Reembolso where
  fundamento : Fundamento
  fundamentoComprovado : Bool
  sujeitoPassivo : Bool
  introduziuNoConsumoEmPT : Bool
  provaPagamento : Bool
  liquidacao : Date
  pedido : Date
  valor : Cents

/-- Source: DL 73/2010 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Claim within three years of the assessment. With
`cumulativo = false` the special limits of arts. 17 a) and 18 a) replace the three years (reading of "sem prejuízo"). -/
def prazo15 (cumulativo : Bool) (r : Reembolso) : Prop :=
  Antes r.pedido (addYears r.liquidacao 3) ∨
  (cumulativo = false ∧ (r.fundamento = .expedicao ∨ r.fundamento = .exportacao))

/-- Source: DL 73/2010 [anexo] art. 15 n.º 1–4 (vigor 1900-01-01). General conditions of a refund: proven ground; claimant
is a listed taxpayer who released the products in Portugal and proves payment; claim in time; at least € 25. -/
def reembolsavel (cumulativo : Bool) (r : Reembolso) : Prop :=
  r.fundamentoComprovado = true ∧ r.sujeitoPassivo = true ∧ r.introduziuNoConsumoEmPT = true ∧
  r.provaPagamento = true ∧ prazo15 cumulativo r ∧ 2500 ≤ r.valor

/-- The two readings differ exactly for dispatches and exports claimed after the three years. -/
theorem prazo15_leituras (r : Reembolso) :
    (prazo15 false r ∧ ¬ prazo15 true r) ↔
      (r.fundamento = .expedicao ∨ r.fundamento = .exportacao) ∧
        ¬ Antes r.pedido (addYears r.liquidacao 3) := by
  simp only [prazo15, true_and, Bool.true_eq_false, false_and, or_false]
  constructor
  · rintro ⟨h1 | h1, h2⟩
    · exact absurd h1 h2
    · exact ⟨h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨Or.inr h1, h2⟩

/-- Collection starts at € 10 (art. 12 n.º 3) and refund at € 25: what was paid in between is never refunded, even when
the assessment was wrong. -/
theorem cobrado_nao_reembolsavel (c : Bool) (r : Reembolso) (h1 : 1000 ≤ r.valor) (h2 : r.valor < 2500) :
    Law.Fiscal.CIEC.collected r.valor = r.valor ∧ ¬ reembolsavel c r := by
  simp only [Cents] at h1 h2
  constructor
  · unfold Law.Fiscal.CIEC.collected; rw [if_neg (by omega)]
  · rintro ⟨_, _, _, _, _, h⟩; simp only [Cents] at h; omega

/-- Working days in `[a, b)`. -/
def uteisEntre (C : Cal) (a b : Nat) : Nat := ((List.range (b - a)).filter (fun i => C.biz (a + i))).length

/-- `pedido` is filed "até dois dias úteis antes" of `evento`: at the latest on the second working day before it. -/
def doisUteisAntes (C : Cal) (pedido evento : Date) : Prop := 2 ≤ uteisEntre C pedido.toDays evento.toDays

/-- In any calendar the claim must come at least two days before the dispatch or the export declaration. -/
theorem doisUteis_minimo (C : Cal) (p e : Date) (h : doisUteisAntes C p e) : p.toDays + 2 ≤ e.toDays := by
  unfold doisUteisAntes uteisEntre at h
  have := List.length_filter_le (fun i => C.biz (p.toDays + i)) (List.range (e.toDays - p.toDays))
  rw [List.length_range] at this; omega

/-- Facts common to arts. 17 to 19. `marcas`: the products bear a fiscal or national identification mark. -/
structure Formalidades where
  indicaLocalEMarcas : Bool
  documentoCobranca : Bool
  identificaDIC : Bool
  marcas : Bool
  destruicaoControlada : Bool

/-- Marks must be destroyed under the control of the customs office (17 f), 18 f), 19 n.º 4). -/
def marcasOk (f : Formalidades) : Prop := f.marcas = true → f.destruicaoControlada = true

/-- Evidence of a dispatch. `relatorioRececao`: report of receipt of the e-DAS filed by the expedidor certificado;
`transmissaoIntracomunitaria`: document proving the intra-Community supply. -/
structure ProvaExpedicao where
  bebidaNaoAlcoolica : Bool
  relatorioRececao : Bool
  transmissaoIntracomunitaria : Bool

/-- Source: DL 73/2010 [anexo] art. 17 a)–f) (vigor 2023-02-13). Refund on dispatch to another Member State: claim two
working days before; place and marks; proof of payment; report of receipt or, for non-alcoholic drinks instead, proof
of the intra-Community supply; controlled destruction of marks. -/
def reembolsoExpedicao (C : Cal) (cumulativo : Bool) (r : Reembolso) (f : Formalidades) (p : ProvaExpedicao)
    (expedicao : Date) : Prop :=
  r.fundamento = .expedicao ∧ reembolsavel cumulativo r ∧ doisUteisAntes C r.pedido expedicao ∧
  f.indicaLocalEMarcas = true ∧ f.documentoCobranca = true ∧ f.identificaDIC = true ∧
  (if p.bebidaNaoAlcoolica then p.transmissaoIntracomunitaria = true else p.relatorioRececao = true) ∧ marcasOk f

/-- Source: DL 73/2010 [anexo] art. 18 a)–f) (vigor 1900-01-01). Refund on export: claim two working days before the export
declaration is lodged and mentioned in it; place and marks; proof of payment; certified exit; controlled destruction
of marks. -/
def reembolsoExportacao (C : Cal) (cumulativo : Bool) (r : Reembolso) (f : Formalidades) (declaracao : Date)
    (mencionadoNaDeclaracao certificacaoSaida : Bool) : Prop :=
  r.fundamento = .exportacao ∧ reembolsavel cumulativo r ∧ doisUteisAntes C r.pedido declaracao ∧
  f.indicaLocalEMarcas = true ∧ mencionadoNaDeclaracao = true ∧ f.documentoCobranca = true ∧
  f.identificaDIC = true ∧ certificacaoSaida = true ∧ marcasOk f

/-- Why the products left the market. -/
inductive Retirada
  /-- deterioration, contamination, unfit for human consumption, or another cause that prevents marketing -/
  | impossibilidadeDeComercializacao
  /-- return of the products for commercial reasons, on a date -/
  | devolucaoComercial (data : Date)
  | outra

/-- Source: DL 73/2010 [anexo] art. 19 n.º 1–2 (vigor 1900-01-01). Withdrawal from the market: the products cannot be
marketed, or they are returned for commercial reasons within 90 days of release for consumption. -/
def retiradaDoMercado (introducao : Date) : Retirada → Prop
  | .impossibilidadeDeComercializacao => True
  | .devolucaoComercial d => d.toDays ≤ introducao.toDays + 90
  | .outra => False

/-- Source: DL 73/2010 [anexo] art. 19 n.º 1–4 (vigor 1900-01-01). Refund for withdrawal from the market: ground of n.º 1 or
n.º 2, proof of payment identifying the DIC, controlled destruction of marks, besides art. 15. -/
def reembolsoRetirada (r : Reembolso) (f : Formalidades) (introducao : Date) (m : Retirada) : Prop :=
  r.fundamento = .retiradaDoMercado ∧ reembolsavel true r ∧ retiradaDoMercado introducao m ∧
  f.documentoCobranca = true ∧ f.identificaDIC = true ∧ marcasOk f

/-! ## Arts. 23, 24, 29, 32, 33: statuses and the tax warehouse -/

/-- Infraction of a conviction. A contraordenação carries the limits of its statutory fine, in cents. -/
inductive Infracao
  | crimeTributario
  | contraordenacaoTributaria (minimo maximo : Cents)
  deriving DecidableEq, Repr

structure Condenacao where
  infracao : Infracao
  data : Date

/-- Tax or contribution debt. `contestada`: reclamação graciosa, impugnação judicial, recurso judicial or oposição à
execução pending. -/
structure Divida where
  cobrancaCoerciva : Bool
  contestada : Bool
  prestacoes : Bool
  garantiaPrestada : Bool

/-- Main economic activity, in relation to products subject to excise duties. -/
inductive Atividade | producao | transformacao | armazenagem | comercializacao | outra
  deriving DecidableEq, Repr

/-- The applicant. `proprias`: convictions of the applicant; `deMembros`: convictions of any of the partners, managers or
directors, when it is a legal person. -/
structure Interessado where
  pessoaColetiva : Bool
  proprias : List Condenacao
  deMembros : List Condenacao
  dividas : List Divida
  idoneidadeFiscal : Bool
  demaisRequisitosLegais : Bool
  atividade : Atividade
  soServicosDeArmazenagem : Bool

/-- "Crime tributário" or "contraordenação tributária punível com coima igual ou superior a 5 000 (euro)". -/
def infracaoRelevante (porMaximo : Bool) : Infracao → Bool
  | .crimeTributario => true
  | .contraordenacaoTributaria mi ma => decide (500000 ≤ if porMaximo then ma else mi)

/-- Conviction requirement shared by arts. 23 n.º 2 b), 29 n.º 1 b) and 32 n.º 2 a): the sole trader or, for a legal
person, every partner, manager and director, has no relevant conviction in the last five years. -/
def semCondenacao (porMaximo : Bool) (t : Date) (i : Interessado) : Prop :=
  ∀ c ∈ (if i.pessoaColetiva then i.deMembros else i.proprias),
    infracaoRelevante porMaximo c.infracao = true → ¬ Antes t (addYears c.data 5)

/-- Debt requirement shared by arts. 23 n.º 2 c), 29 n.º 1 c) and 32 n.º 2 b): no debt in enforced collection unless it is
contested or is being paid in instalments with a guarantee. -/
def semDividas (i : Interessado) : Prop :=
  ∀ d ∈ i.dividas, d.cobrancaCoerciva = true →
    d.contestada = true ∨ (d.prestacoes = true ∧ d.garantiaPrestada = true)

/-- Source: DL 73/2010 [anexo] art. 23 n.º 1 a), n.º 2 (vigor 2023-01-01). Requirements of the depositário autorizado: fiscal
good standing and other legal requirements; main activity in producing, processing, storing or marketing excise
products, unless the sole activity is storage services; no conviction; no debts. Other activities are no obstacle (n.º 4). -/
def requisitosDepositario (porMaximo : Bool) (t : Date) (i : Interessado) : Prop :=
  i.idoneidadeFiscal = true ∧ i.demaisRequisitosLegais = true ∧
  (i.soServicosDeArmazenagem = true ∨ i.atividade ≠ .outra) ∧ semCondenacao porMaximo t i ∧ semDividas i

/-- Source: DL 73/2010 [anexo] art. 23 n.º 1 (vigor 2023-01-01). The status needs the requirements and an authorised tax
warehouse (art. 24). -/
def adquireDepositario (porMaximo : Bool) (t : Date) (i : Interessado) (entrepostoAutorizado : Bool) : Prop :=
  requisitosDepositario porMaximo t i ∧ entrepostoAutorizado = true

/-- Source: DL 73/2010 [anexo] art. 23 n.º 3 (vigor 2023-01-01). Keeping the status needs the same requirements and the duties
of art. 22 n.º 3 (`obrigacoes22n3`). -/
def mantemDepositario (porMaximo : Bool) (t : Date) (i : Interessado) (obrigacoes22n3 : Bool) : Prop :=
  requisitosDepositario porMaximo t i ∧ obrigacoes22n3 = true

/-- Source: DL 73/2010 [anexo] art. 29 n.º 1 (vigor 2023-01-01). Requirements of the destinatário registado: good standing,
main activity in marketing excise products, no conviction, no debts. -/
def requisitosDestinatario (porMaximo : Bool) (t : Date) (i : Interessado) : Prop :=
  i.idoneidadeFiscal = true ∧ i.demaisRequisitosLegais = true ∧ i.atividade = .comercializacao ∧
  semCondenacao porMaximo t i ∧ semDividas i

/-- Source: DL 73/2010 [anexo] art. 29 n.º 3 (vigor 2023-01-01). Keeping that status: same requirements and the duties of
art. 28 n.º 3. -/
def mantemDestinatario (porMaximo : Bool) (t : Date) (i : Interessado) (obrigacoes28n3 : Bool) : Prop :=
  requisitosDestinatario porMaximo t i ∧ obrigacoes28n3 = true

/-- Source: DL 73/2010 [anexo] art. 32 n.º 2 (vigor 2023-01-01). The two cumulative requirements of n.º 2. -/
def requisitos32n2 (porMaximo : Bool) (t : Date) (i : Interessado) : Prop :=
  semCondenacao porMaximo t i ∧ semDividas i

/-- Source: DL 73/2010 [anexo] art. 32 n.º 1–2 (vigor 2023-01-01). Requirements of the expedidor registado: request on the AT
form, good standing, no conviction, no debts. No main activity is required. -/
def requisitosExpedidor (porMaximo : Bool) (t : Date) (i : Interessado) (pedidoEmFormulario : Bool) : Prop :=
  pedidoEmFormulario = true ∧ i.idoneidadeFiscal = true ∧ i.demaisRequisitosLegais = true ∧
  requisitos32n2 porMaximo t i

/-- Source: DL 73/2010 [anexo] art. 32 n.º 4 (vigor 2023-01-01). Keeping that status: n.os 1 and 2 and the duties of art. 31
n.º 2. -/
def mantemExpedidor (porMaximo : Bool) (t : Date) (i : Interessado) (obrigacoes31n2 : Bool) : Prop :=
  requisitosExpedidor porMaximo t i true ∧ obrigacoes31n2 = true

/-- The requirements are nested: registered consignee, then warehousekeeper, then registered consignor. -/
theorem requisitos_encaixados (b : Bool) (t : Date) (i : Interessado) :
    (requisitosDestinatario b t i → requisitosDepositario b t i) ∧
    (requisitosDepositario b t i → requisitosExpedidor b t i true) := by
  constructor
  · rintro ⟨h1, h2, h3, h4, h5⟩
    exact ⟨h1, h2, Or.inr (by rw [h3]; decide), h4, h5⟩
  · rintro ⟨h1, h2, _, h4, h5⟩; exact ⟨rfl, h1, h2, h4, h5⟩

/-- Who is convicted when an organ or representative commits an infraction in the name and interest of the company:
the company; the agent too if it is a crime (RGIT art. 7 n.º 3), but not if it is a contraordenação (RGIT art. 7 n.º 4:
"exclui a responsabilidade individual dos respectivos agentes"). -/
def condenarPorConta (i : Interessado) (c : Condenacao) : Interessado :=
  { i with
    proprias := c :: i.proprias
    deMembros := match c.infracao with
      | .crimeTributario => c :: i.deMembros
      | .contraordenacaoTributaria _ _ => i.deMembros }

/-- **Finding.** The provisions name, for a legal person, only "qualquer dos sócios, gerentes ou administradores". A
contraordenação committed for the company, whatever its fine and date, therefore leaves the conviction requirement of
the company unchanged. Only the open test of "idoneidade fiscal" remains. -/
theorem sociedade_contraordenacao_irrelevante (b : Bool) (t : Date) (i : Interessado) (hi : i.pessoaColetiva = true)
    (mi ma : Cents) (d : Date) :
    semCondenacao b t (condenarPorConta i ⟨.contraordenacaoTributaria mi ma, d⟩) ↔ semCondenacao b t i := by
  simp [semCondenacao, condenarPorConta, hi]

/-- The same conviction of a sole trader does bar the status for five years. -/
theorem individual_contraordenacao_impede (t : Date) (i : Interessado) (hi : i.pessoaColetiva = false)
    (mi ma : Cents) (d : Date) (hm : 500000 ≤ ma) (ht : Antes t (addYears d 5)) :
    ¬ semCondenacao true t { i with proprias := ⟨.contraordenacaoTributaria mi ma, d⟩ :: i.proprias } := by
  intro h
  have := h ⟨.contraordenacaoTributaria mi ma, d⟩ (by simp [hi])
  simp [infracaoRelevante] at this
  exact this hm ht

/-- With the frames of RGIT art. 109 n.º 1 (€ 1 500 to € 165 000) and n.º 2 (€ 250 to € 165 000), every conviction for
irregular release for consumption counts if "punível com" looks at the maximum, and none if it looks at the minimum. -/
theorem frame_rgit109 :
    (infracaoRelevante true (.contraordenacaoTributaria 150000 16500000) = true ∧
      infracaoRelevante true (.contraordenacaoTributaria 25000 16500000) = true) ∧
    (infracaoRelevante false (.contraordenacaoTributaria 150000 16500000) = false ∧
      infracaoRelevante false (.contraordenacaoTributaria 25000 16500000) = false) := by decide

/-- State of a request for authorisation. -/
inductive EstadoPedido | pendente | indeferimentoPresumido | autorizado
  deriving DecidableEq, Repr

/-- State at `t` of a request filed on `pedido`; `comunicada`: date on which an authorisation was communicated. The office
has 30 days from the filing; after that refusal is presumed for the purposes of appeal, which does not prevent a later
authorisation.
Source: DL 73/2010 [anexo] art. 24 n.º 4, 6 (vigor 2023-01-01)
Source: DL 73/2010 [anexo] art. 29 n.º 2, 4 (vigor 2023-01-01)
Source: DL 73/2010 [anexo] art. 32 n.º 3, 5 (vigor 2023-01-01) -/
def estadoPedido (pedido t : Date) (comunicada : Option Date) : EstadoPedido :=
  match comunicada with
  | some c => if Antes c t then .autorizado
      else if t.toDays ≤ pedido.toDays + 30 then .pendente else .indeferimentoPresumido
  | none => if t.toDays ≤ pedido.toDays + 30 then .pendente else .indeferimentoPresumido

/-- Documents of the request for a tax warehouse. -/
structure DocumentosEntreposto where
  licenciamentoExigivel : Bool
  licenciamento : Bool
  /-- land registry, tax registry, lease or other title to use the premises -/
  tituloDasInstalacoes : Bool
  entrepostoDeArmazenagem : Bool
  /-- production plan with yield rates -/
  planoProducaoAnual : Bool
  /-- forecast of the average annual movement per product -/
  previsaoMovimentoAnual : Bool
  documentosParteEspecial : Bool

/-- Source: DL 73/2010 [anexo] art. 24 n.º 2 a)–c) (vigor 2023-01-01). Documents: licence when required and title to the
premises; production plan (production or processing) or movement forecast (storage); those of the special part. -/
def pedidoInstruido (d : DocumentosEntreposto) : Prop :=
  (d.licenciamentoExigivel = true → d.licenciamento = true) ∧ d.tituloDasInstalacoes = true ∧
  (if d.entrepostoDeArmazenagem then d.previsaoMovimentoAnual = true else d.planoProducaoAnual = true) ∧
  d.documentosParteEspecial = true

/-- Source: DL 73/2010 [anexo] art. 24 n.º 2, 4 (vigor 2023-01-01). The warehouse is authorised when the request is complete
and the requirements of art. 23 and of the special part are met. -/
def entrepostoAutorizavel (porMaximo : Bool) (t : Date) (i : Interessado) (d : DocumentosEntreposto)
    (requisitosParteEspecial : Bool) : Prop :=
  pedidoInstruido d ∧ requisitosDepositario porMaximo t i ∧ requisitosParteEspecial = true

/-- Source: DL 73/2010 [anexo] art. 24 n.º 5 (vigor 2023-01-01). Date of effect of the authorisation: only once the guarantee
that is due has been given (`none` while it has not). -/
def efeitosEntreposto (autorizacao : Date) (garantiaExigivel : Bool) (garantia : Option Date) : Option Date :=
  if garantiaExigivel then garantia.map (maisTarde autorizacao) else some autorizacao

/-- Titles that can be revoked. `certificado`: destinatário or expedidor certificado (arts. 60-A, 60-B), to which n.º 6
extends the article. -/
inductive Titulo | depositario | destinatario | destinatarioTemporario | expedidor | certificado
  deriving DecidableEq, Repr

/-- Facts for an ex officio revocation. `outroFundamento`: "nomeadamente". -/
structure FactosRevogacao where
  inobservanciaReiterada : Bool
  /-- tax unpaid and unsecured at the end of the voluntary period (art. 13 n.º 1) -/
  faltaPagamento13n1 : Bool
  usoForaDosFins : Bool
  naoExercicio : Bool
  outroFundamento : Bool

/-- Source: DL 73/2010 [anexo] art. 33 n.º 2 e) (vigor 2023-01-01). Later failure of the requirements: 23 n.º 1 a) and n.º 2 for
the warehousekeeper, 29 n.º 1 for the registered consignee, 32 n.º 2 for the registered consignor. -/
def requisitosPerdidos (porMaximo : Bool) (t : Date) (i : Interessado) : Titulo → Prop
  | .depositario => ¬ requisitosDepositario porMaximo t i
  | .destinatario => ¬ requisitosDestinatario porMaximo t i
  | .expedidor => ¬ requisitos32n2 porMaximo t i
  | .destinatarioTemporario => False
  | .certificado => False

/-- Source: DL 73/2010 [anexo] art. 33 n.º 3 (vigor 2023-01-01). No activity, for n.º 2 d): more than 90 days with no entry or
exit in a storage warehouse, or with no receipt by a registered consignee; `outroSinal` for the cases not named.
`ultimo`: day of the last movement or receipt. -/
def semAtividade (armazenagemOuDestinatario : Bool) (ultimo t : Date) (outroSinal : Bool) : Prop :=
  (armazenagemOuDestinatario = true ∧ ultimo.toDays + 90 < t.toDays) ∨ outroSinal = true

/-- Source: DL 73/2010 [anexo] art. 33 n.º 1–2, 6 (vigor 2023-01-01). An authorisation may be revoked at the request of the
holder, or by decision of the director on one of the grounds of n.º 2 (a non-exhaustive list). -/
def revogavel (porMaximo : Bool) (t : Date) (i : Interessado) (k : Titulo) (aPedido : Bool) (f : FactosRevogacao) :
    Prop :=
  aPedido = true ∨ f.inobservanciaReiterada = true ∨ f.faltaPagamento13n1 = true ∨ f.usoForaDosFins = true ∨
  f.naoExercicio = true ∨ requisitosPerdidos porMaximo t i k ∨ f.outroFundamento = true

/-- Source: DL 73/2010 [anexo] art. 33 n.º 4 (vigor 2023-01-01). A revocation is notified by registered letter after a prior
hearing, which the director-general of the AT may waive when it could compromise the decision. -/
def revogacaoRegular (cartaRegistada audicaoPrevia dispensaPeloDG riscoParaDecisao : Bool) : Prop :=
  cartaRegistada = true ∧ (audicaoPrevia = true ∨ (dispensaPeloDG = true ∧ riscoParaDecisao = true))

/-- Losing fiscal good standing ends the right of a registered consignor to keep the status (32 n.º 4), but is not in
33 n.º 2 e), which cites only 32 n.º 2: the revocation must rest on "nomeadamente". For the other two it is in e). -/
theorem expedidor_sem_idoneidade (b : Bool) (t : Date) (i : Interessado) (h : i.idoneidadeFiscal = false)
    (hr : requisitos32n2 b t i) (o : Bool) :
    ¬ mantemExpedidor b t i o ∧ ¬ requisitosPerdidos b t i .expedidor ∧
    requisitosPerdidos b t i .depositario ∧ requisitosPerdidos b t i .destinatario := by
  simp [mantemExpedidor, requisitosExpedidor, requisitosPerdidos, requisitosDepositario, requisitosDestinatario, h, hr]

/-! ## Arts. 34, 36, 43, 46: documents and movement under duty suspension -/

/-- Source: DL 73/2010 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Data on the e-DA and the DIC recorded in the national system
prevail over any other document. -/
def dadoPrevalecente {α : Type} (sistema : Option α) (outroDocumento : α) : α := sistema.getD outroDocumento

/-- Source: DL 73/2010 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Last day of the duty to keep the documents of the declarative
process: four years from issue or validation, as the case may be. -/
def fimConservacao (emissaoOuValidacao : Date) : Date := addYears emissaoOuValidacao 4

/-- Source: DL 73/2010 [anexo] art. 36 n.º 2 (vigor 2023-02-13). The e-DA is submitted for validation at most seven days before
the dispatch date it states (and not after it, since it is submitted "com a antecedência"). -/
def apresentacaoAtempada (apresentado expedicao : Date) : Prop :=
  apresentado.toDays ≤ expedicao.toDays ∧ expedicao.toDays ≤ apresentado.toDays + 7

/-- Source: DL 73/2010 [anexo] art. 36 n.º 1–4 (vigor 2023-02-13). Regular movement: under an e-DA submitted in time and
validated (which gives it its reference code), accompanied by its printed version or by a commercial document that
clearly states the code. The paper fallback of art. 41 is outside this definition. -/
def circulacaoRegular (apresentado expedicao : Date) (validado versaoImpressa comercialComCodigo : Bool) : Prop :=
  apresentacaoAtempada apresentado expedicao ∧ validado = true ∧
  (versaoImpressa = true ∨ comercialComCodigo = true)

/-- Items of art. 6 n.º 1: a) diplomatic relations, b) international bodies, c) NATO forces, d) agreements with third
countries, e) dispatch or export, f) supplies, g) forces of a Member State in an EU defence effort. -/
inductive Alinea6 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- End of the movement. `operador`: a recipient that is not exempt. -/
inductive Destino
  | operador
  | isento (al : Alinea6)
  | exportacao
  deriving DecidableEq, Repr

inductive Relator | destinatario | estanciaLocalRececao | estanciaExportacaoOuSaida
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 43 n.º 1–3 (vigor 2026-01-01). Who sends the report: the recipient; the customs office of
the place of receipt for the entities of 6 n.º 1 a) to d); on export, the office of export (report) or of exit
(certification). -/
def relator : Destino → Relator
  | .operador => .destinatario
  | .isento .a | .isento .b | .isento .c | .isento .d => .estanciaLocalRececao
  | .isento _ => .destinatario
  | .exportacao => .estanciaExportacaoOuSaida

/-- Source: DL 73/2010 [anexo] art. 43 n.º 1 (vigor 2026-01-01). The recipient sends the report at receipt or within five
working days of it, unless a delay is justified and accepted by the customs office. -/
def relatorioAtempado (C : Cal) (rececao envio : Date) (atrasoJustificadoEAceite : Bool) : Prop :=
  envio.toDays ≤ addC C.biz rececao.toDays 5 ∨ atrasoJustificadoEAceite = true

/-- Source: DL 73/2010 [anexo] art. 43 n.º 4 (vigor 2026-01-01). The movement is discharged by the report of receipt or, for an
export, by the export report or the exit certification. -/
def apurada (d : Destino) (relatorioRececao relatorioExportacao certificacaoSaida : Bool) : Bool :=
  if d = .exportacao then relatorioExportacao || certificacaoSaida else relatorioRececao

/-- Exempt recipients whose receipt fixes the release for consumption: "alíneas a) a d) e g) do n.º 1 do artigo 6.º"
(art. 9 n.º 2 b) and n.º 7). -/
def destinatarioIsento9 : Alinea6 → Bool
  | .a | .b | .c | .d | .g => true
  | .e | .f => false

/-- **Finding.** Among the exempt recipients that art. 9 treats alike, exactly those of g) are left out of 43 n.º 2, so the
report falls on the forces themselves under n.º 1. -/
theorem art43_omite_g (x : Alinea6) :
    (destinatarioIsento9 x = true ∧ relator (.isento x) ≠ .estanciaLocalRececao) ↔ x = .g := by
  cases x <;> decide

/-- Source: DL 73/2010 [anexo] art. 46 n.º 8 (vigor 2023-02-13). "Irregularidade na circulação": an event during the movement
because of which the movement, or part of it, did not end regularly, including a person involved who is not
registered or certified. -/
def irregularidade (duranteCirculacao terminouRegularmente faltaRegistoOuCertificacao : Bool) : Bool :=
  duranteCirculacao && (!terminouRegularmente || faltaRegistoOuCertificacao)

/-- The cases of art. 46 in which tax becomes due in Portugal. -/
inductive Irregular
  /-- n.º 1: committed or detected in national territory; date of the finding -/
  | emPortugal (constatacao : Date)
  /-- n.º 3: dispatched from Portugal, did not arrive, place of the irregularity unknown; date of dispatch -/
  | naoChegou (expedicao : Date)

/-- Sufficient proof, in the case of n.º 3, and the situation of the guarantor. `notificacao`: date of the notice of the
intention to assess, for a guarantor who did not know, or may not have known, that the products did not arrive. -/
structure ProvaRegularidade where
  data : Option Date
  garanteSemConhecimento : Bool
  notificacao : Option Date

/-- Source: DL 73/2010 [anexo] art. 46 n.º 4, 6 (vigor 2023-02-13). Proof in time that the movement was regular or of where the
irregularity happened: four months from dispatch; a guarantor unaware of the non-arrival also has one month from the
notice of the intention to assess. -/
def provaAtempada (expedicao : Date) (p : ProvaRegularidade) : Prop :=
  ∃ d, p.data = some d ∧ (Antes d (addMonths expedicao 4) ∨
    (p.garanteSemConhecimento = true ∧ ∃ n, p.notificacao = some n ∧ Antes d (addMonths n 1)))

open Classical in
/-- Source: DL 73/2010 [anexo] art. 46 n.º 1, 3–4, 6 (vigor 2023-02-13). Date whose rate applies to the tax due in Portugal:
the finding (n.º 1) or the dispatch (n.º 3). `none`: no assessment under n.º 3, because proof was given in time (proof that the
irregularity happened in Portugal leads to n.º 1). -/
noncomputable def dataDaTaxa (p : ProvaRegularidade) : Irregular → Option Date
  | .emPortugal c => some c
  | .naoChegou e => if provaAtempada e p then none else some e

/-- Source: DL 73/2010 [anexo] art. 46 n.º 2 (vigor 2023-02-13). The other Member State is told of the collection when the
products had been dispatched from it. -/
def informaOutroEM (expedidoDeOutroEM cobradoEmPT : Bool) : Bool := expedidoDeOutroEM && cobradoEmPT

/-- Source: DL 73/2010 [anexo] art. 46 n.º 5, 7 (vigor 2023-02-13). The tax is collected from the guarantor of the movement,
who may claim it back within three years of the start of the movement on sufficient proof that it was collected in the
other Member State where the irregularity was found to have been committed. -/
def garanteReembolsado (inicio pedido : Date) (provaCobrancaNoutroEM : Bool) : Prop :=
  Antes pedido (addYears inicio 3) ∧ provaCobrancaNoutroEM = true

/-- The extra month of n.º 6 helps the unaware guarantor exactly with proof given after the four months but within one
month of the notice; with no notice nothing is added. -/
theorem prova_mes_adicional (e d n : Date) :
    (provaAtempada e ⟨some d, true, some n⟩ ∧ ¬ provaAtempada e ⟨some d, false, some n⟩) ↔
      (¬ Antes d (addMonths e 4) ∧ Antes d (addMonths n 1)) := by
  simp only [provaAtempada, Option.some.injEq, exists_eq_left', Bool.false_eq_true, false_and, or_false, true_and]
  constructor
  · rintro ⟨h | h, h'⟩
    · exact absurd h h'
    · exact ⟨h', h⟩
  · rintro ⟨h, h'⟩; exact ⟨Or.inr h', h⟩

/-! ## Arts. 48 and 50: losses -/

inductive ProdutoPerda
  | alcoolNaoEngarrafado
  | petroliferoEnergetico
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 48 n.º 1–2 (vigor 2018-01-01). Limit of non-taxable storage losses: 1,5 % for alcohol and
alcoholic drinks not bottled; 0,4 % for petroleum and energy products; none for others. `ajuste`: the rate set in a
specific case, in the distillation of wine or ageing in wooden casks, which n.º 2 allows only for a). -/
def limitePerda : ProdutoPerda → (ajuste : Option Rate) → Rate
  | .alcoolNaoEngarrafado, aj => aj.getD 1500
  | .petroliferoEnergetico, _ => 400
  | .outro, _ => 0

/-- Quantities since the last stocktaking. `existenciasInventario`: quantities in the inventory of the previous year,
used when there was no stocktaking in the year before the inspected period (n.º 4). -/
structure Armazem where
  ultimoVarejo : Option Int
  existenciasInventario : Int
  entradas : Int
  saldoContabilistico : Int
  existencias : Int

/-- Source: DL 73/2010 [anexo] art. 48 n.º 1, 4 (vigor 2018-01-01). Base of the percentage: what was in the warehouse at the
last stocktaking (or, failing one, in the inventory) plus what entered since. -/
def basePerda (w : Armazem) : Int := w.ultimoVarejo.getD w.existenciasInventario + w.entradas

/-- Source: DL 73/2010 [anexo] art. 48 n.º 1–4 (vigor 2018-01-01). Taxable loss, times 100 000: the shortfall of the stock
against the book balance, less the limit. It also applies to finished products kept in a production warehouse (n.º 3). -/
def perdaTributavel (p : ProdutoPerda) (aj : Option Rate) (w : Armazem) : Int :=
  max 0 ((w.saldoContabilistico - w.existencias) * 100000 - limitePerda p aj * basePerda w)

/-- The allowance depends on how often stock is taken: an intermediate stocktaking that finds `e1` adds exactly
`limit × e1` to the total allowance, because the stock found then counts again in the base. -/
theorem varejo_intermedio (r e0 i1 e1 i2 : Int) :
    r * (e0 + i1) + r * (e1 + i2) = r * (e0 + (i1 + i2)) + r * e1 := by
  simp only [Int.mul_add]; omega

/-- A loss by fortuitous event or force majeure. -/
structure PerdaFortuita where
  fortuitoOuForcaMaior : Bool
  negligenciaGrave : Bool
  ocorrencia : Date
  comunicacao : Date
  provaSuficiente : Bool

/-- Source: DL 73/2010 [anexo] art. 50 n.º 1–2 (vigor 2023-02-13). Such a loss is not taxable if there was no gross negligence,
it is communicated to the customs authority by the 2nd working day after it happened, and the irreparable loss is
sufficiently proved. -/
def perdaNaoTributavel (C : Cal) (p : PerdaFortuita) : Prop :=
  p.fortuitoOuForcaMaior = true ∧ p.negligenciaGrave = false ∧
  p.comunicacao.toDays ≤ addC C.biz p.ocorrencia.toDays 2 ∧ p.provaSuficiente = true

/-- Source: DL 73/2010 [anexo] art. 50 n.º 2 (vigor 2023-02-13). Office for the proof: that of the place of the loss or, if it
cannot be determined, that of the place where the loss was found. -/
def estanciaDaProva {α : Type} (localDaPerda : Option α) (localDaConstatacao : α) : α :=
  localDaPerda.getD localDaConstatacao

/-- Source: DL 73/2010 [anexo] art. 50 n.º 3 (vigor 2023-02-13). The art. 55 guarantee is released, in whole or in part, only
after satisfactory proof before the competent office. -/
def garantiaLiberavel (provaSatisfatoria : Bool) : Bool := provaSatisfatoria

/-! ## Arts. 54 to 56 and 59: guarantees -/

/-- A product expected in a storage warehouse. `mensal`: forecast monthly average, over the first year, of the tax due or,
for an exempt product, of the tax that would be due on its release for consumption. -/
structure ProdutoArmazenado where
  mensal : Cents
  taxaZero : Bool
  alcoolDeIntervencao : Bool

/-- Source: DL 73/2010 [anexo] art. 54 n.º 1, 3–4 (vigor 1900-01-01). Monthly base of the storage guarantee: exempt products
count for the tax they would pay; zero-rated products and alcohol from Community intervention do not count. -/
def baseArmazenagem (ps : List ProdutoArmazenado) : Cents :=
  ((ps.filter (fun p => !p.taxaZero && !p.alcoolDeIntervencao)).map (·.mensal)).sum

/-- Source: DL 73/2010 [anexo] art. 54 n.º 1–4 (vigor 1900-01-01). Initial storage guarantee, in 10⁻⁵ cent: 2 % of the monthly
base; none for public bodies and entities of intervention, quality control or protection of the designation of origin. -/
def garantiaArmazenagem (entidadeDispensada : Bool) (ps : List ProdutoArmazenado) : Int :=
  if entidadeDispensada then 0 else scaled (baseArmazenagem ps) 2000

/-- Source: DL 73/2010 [anexo] art. 54 n.º 5 (vigor 1900-01-01). A holder of several warehouses may give one global guarantee
equal to the sum of the guarantees of each. -/
def garantiaGlobalUnica (entrepostos : List Int) : Int := entrepostos.sum

/-- Monthly average on which 55 n.º 5 and 56 n.º 1 are based: last year's or, when activity starts, the forecast for the
first year. -/
def mediaMensal (inicioDeAtividade : Bool) (anoAnterior previsao : Cents) : Cents :=
  if inicioDeAtividade then previsao else anoAnterior

/-- Who may give the movement guarantee. -/
inductive Garante | depositarioAutorizado | expedidorRegistado | transportador | outro
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 55 n.º 1–2 (vigor 2023-02-13). The authorised warehousekeeper, the registered consignor
or, by derogation, the carrier. -/
def podeGarantir (g : Garante) : Bool := g != .outro

/-- Source: DL 73/2010 [anexo] art. 55 n.º 3 (vigor 2023-02-13). The storage guarantee of art. 54 may cover movements wholly in
national territory when the guarantor is the consignor. -/
def cobertaPelaArmazenagem (soTerritorioNacional garanteEExpedidor : Bool) : Bool :=
  soTerritorioNacional && garanteEExpedidor

/-- Source: DL 73/2010 [anexo] art. 55 n.º 5, 13 (vigor 2023-02-13). Minimum global guarantee, in 10⁻⁵ cent: 10 % of the monthly
average of the tax on the movements, halved for consignors of zero-rated or intermediate products. -/
def minimoGlobal (expedidorTaxaZeroOuIntermedios : Bool) (media : Cents) : Int :=
  scaled media (if expedidorTaxaZeroOuIntermedios then 5000 else 10000)

/-- Source: DL 73/2010 [anexo] art. 55 n.º 6 (vigor 2023-02-13). An individual guarantee equals the whole tax that would be due
on release for consumption of the products moved (in 10⁻⁵ cent). -/
def garantiaIsolada (imposto : Cents) : Int := scaled imposto 100000

/-- Source: DL 73/2010 [anexo] art. 55 n.º 7 (vigor 2023-02-13). Each movement invokes a single valid guarantee, not lower than
the tax at stake in it (`garantia` in 10⁻⁵ cent). -/
def garantiaBastante (garantiasInvocadas : List Int) (imposto : Cents) : Prop :=
  ∃ g, garantiasInvocadas = [g] ∧ scaled imposto 100000 ≤ g

/-- Source: DL 73/2010 [anexo] art. 55 n.º 8 (vigor 2023-02-13). Annual global guarantee of consignors of zero-rated products:
€ 2 500 to € 15 000 by frequency of dispatches to other Member States; the minimum may be lowered by the customs office
for occasional consignments. -/
def garantiaTaxaZeroOk (remessasOcasionais reducaoAutorizada : Bool) (g : Cents) : Prop :=
  g ≤ 1500000 ∧ (250000 ≤ g ∨ (remessasOcasionais = true ∧ reducaoAutorizada = true ∧ 0 ≤ g))

/-- For `k ≥ 1` equal movements a month, each with tax `x`, the n.º 5 minimum is enough for n.º 7 exactly when `k ≥ 10`
(20 with the n.º 13 reduction). Below that, n.º 7 is what fixes the guarantee. -/
theorem global_cobre_iff (red : Bool) (k x : Int) (hx : 0 < x) :
    garantiaBastante [minimoGlobal red (k * x)] x ↔ (if red then 20 else 10) ≤ k := by
  have key : ∀ c : Int, 0 < c → (x * (100000 : Int) ≤ k * x * c ↔ 100000 ≤ k * c) := by
    intro c _
    have : k * x * c = x * (k * c) := by
      rw [Int.mul_comm k x, Int.mul_assoc]
    rw [this]
    exact ⟨fun h => Int.le_of_mul_le_mul_left h hx, fun h => Int.mul_le_mul_of_nonneg_left h (Int.le_of_lt hx)⟩
  cases red
  · simp [garantiaBastante, minimoGlobal, scaled, key 10000 (by decide)]; omega
  · simp [garantiaBastante, minimoGlobal, scaled, key 5000 (by decide)]; omega

/-- **Finding.** For a consignor whose movements are all at the zero rate the monthly tax is zero, so the halving of n.º 13
changes nothing, while the € 2 500 of n.º 8 (not a minimum "prevista no n.º 5") stays whole. -/
theorem art55_n13_taxa_zero :
    minimoGlobal true 0 = minimoGlobal false 0 ∧ minimoGlobal false 0 = 0 ∧
    ∀ g, garantiaTaxaZeroOk false false g → 250000 ≤ g := by
  refine ⟨by decide, by decide, ?_⟩
  rintro g ⟨_, h | ⟨h, _⟩⟩
  · exact h
  · cases h

inductive Transporte | viaMaritima | condutaFixa | outro
  deriving DecidableEq, Repr

/-- Destination; `acordo`: the other Member State agrees. -/
inductive DestinoUE | nacional | outroEM (acordo : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 55 n.º 9 (vigor 2023-02-13). Waiver for petroleum and energy products sent by sea or fixed
pipeline. `literal = true` keeps the "ou" of b): to another Member State, or by sea with its agreement. `literal = false`
reads b) as: to another Member State, and, if by sea, with its agreement. -/
def dispensa9 (literal : Bool) (petroliferoEnergetico : Bool) (tr : Transporte) (d : DestinoUE) : Bool :=
  petroliferoEnergetico && tr != .outro &&
  match d with
  | .nacional => true
  | .outroEM acordo =>
      if literal then true || (tr == .viaMaritima && acordo) else tr != .viaMaritima || acordo

/-- **Finding.** Read literally, b) waives the guarantee whether or not the State of destination agrees. The readings differ
exactly for sea transport to a Member State that has not agreed. -/
theorem garantia55n9_leituras (p : Bool) (tr : Transporte) (d : DestinoUE) :
    (dispensa9 true p tr d = true ∧ dispensa9 false p tr d = false) ↔
      (p = true ∧ tr = .viaMaritima ∧ d = .outroEM false) := by
  cases p <;> cases tr <;> cases d <;> (try rename_i a; cases a) <;> decide

/-- Source: DL 73/2010 [anexo] art. 55 n.º 10 (vigor 2023-02-13). Waiver for movements wholly in national territory: the bodies
of 54 n.º 2 and zero-rated products. -/
def dispensa10 (soTerritorioNacional entidade54n2 taxaZero : Bool) : Bool :=
  soTerritorioNacional && (entidade54n2 || taxaZero)

/-- Source: DL 73/2010 [anexo] art. 55 n.º 11–12 (vigor 2023-02-13). The guarantor is released by the report of receipt or, on
export, the export report or exit certification; for non-alcoholic drinks, by receipt by the recipient. -/
def garanteLiberto (bebidaNaoAlcoolica exportacao relatorioRececao relatorioExportacaoOuSaida recebidos : Bool) : Bool :=
  if bebidaNaoAlcoolica then recebidos
  else if exportacao then relatorioExportacaoOuSaida else relatorioRececao

/-- Source: DL 73/2010 [anexo] art. 56 n.º 1–3 (vigor 2023-01-01). Guarantee of the registered consignee, in 10⁻⁵ cent: 25 % of
the monthly average of the tax and 50 % for manufactured tobacco, petrol and diesel, which a reasoned decision may lower
by 25 points if last year's duties were regularly met. -/
def garantiaDestinatario (mediaGeral mediaTabacoCombustiveis : Cents) (cumprimentoRegular despachoDeReducao : Bool) :
    Int :=
  scaled mediaGeral 25000 +
  scaled mediaTabacoCombustiveis (if cumprimentoRegular && despachoDeReducao then 50000 - 25000 else 50000)

/-- Source: DL 73/2010 [anexo] art. 56 n.º 4 (vigor 2023-01-01). A temporary registered consignee (art. 30) guarantees at least
the tax on each receipt. -/
def garantiaTemporarioOk (imposto garantia : Cents) : Prop := imposto ≤ garantia

/-- The reduced guarantee makes no difference between products; without it, tobacco and fuels carry twice the rate. -/
theorem destinatario_reduzida (g t : Cents) :
    garantiaDestinatario g t true true = scaled (g + t) 25000 := by
  simp [garantiaDestinatario, scaled, Int.add_mul]

/-- End of the `n`-th year of a guarantee set up on `c`. -/
def termoGarantia (c : Date) (n : Nat) : Date := addYears c n

/-- Source: DL 73/2010 [anexo] art. 59 (vigor 1900-01-01). Validity at `t` of a guarantee set up on `c`: one year, renewed
automatically for equal periods unless expressly denounced (`denuncia`) at least 30 days before the end of a period,
in which case it ends with that period. The rules on movement are not affected. -/
def garantiaValida (c t : Date) (denuncia : Option Date) : Prop :=
  Antes c t ∧ ∀ n ≥ 1, ∀ d, denuncia = some d → d.toDays + 30 ≤ (termoGarantia c n).toDays →
    Antes t (termoGarantia c n)

/-- A denunciation less than 30 days before the end of year `n` keeps the guarantee alive for the whole of year `n + 1`. -/
theorem denuncia_tardia (c t d : Date) (n : Nat) (hy : 1 ≤ c.y) (hc : Antes c t)
    (hd : (termoGarantia c n).toDays < d.toDays + 30) (ht : Antes t (termoGarantia c (n + 1))) :
    garantiaValida c t (some d) := by
  refine ⟨hc, ?_⟩
  intro k _ d' hd' hk
  cases hd'
  have mono : ∀ a b : Nat, a ≤ b → (termoGarantia c a).toDays ≤ (termoGarantia c b).toDays := by
    intro a b h
    rcases Nat.lt_or_eq_of_le h with h | h
    · have := Law.LGT.Deadlines.toDays_addYears_gap c a (b - a) hy
      have e : a + (b - a) = b := by omega
      rw [e] at this; unfold termoGarantia; omega
    · rw [h]; exact Nat.le_refl _
  have hkn : n + 1 ≤ k := by
    rcases Nat.lt_or_ge n k with h | h
    · exact h
    · have := mono k n h; omega
  have := mono (n + 1) k hkn
  unfold Antes at *; omega

end Law.Acts.DL_73_2010.P001
