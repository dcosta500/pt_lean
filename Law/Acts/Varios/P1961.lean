import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios — batch 1961

## Articles formalized
* DL 135-B/2017 [decreto] arts. 10, 11, 12, 13 (support for companies hit by the October 2017 fires:
  financing rates, beneficiary obligations, application window and decision deadlines, payments).
* DL 4/2017 [corpo] arts. 1, 2, 3 (pensions of police, SEF, PJ, prison guards, SIRP and forest guards:
  scope, pension complement, access age reduced by 6 years, safeguard of rights, ex officio revision).
* DL 68/2018 [corpo] arts. 3, 4, 5, 8, 10, 12 (internationalisation fund: investment limits, public
  participation cap, capital tranches, general council, managing entity deadlines, statutory auditor).
* DL 47/2019 [corpo] art. 4 (MAP: seven indicators; AT e-mail and alert by 31 December, postponed with IES).
* DL 160/2019 [decreto] arts. 4, 5, 6 (multiple-purpose equivalent schemes: 60-day contract deadline,
  30-day report deadline, interest/prescription, cost split by actual consumption, Alqueva tariff).
* DL 92-A/2021 [corpo] arts. 5, 6 («AUTOvoucher»: monthly ceiling 0,40 € × 50 l, credit and use).
* DL 54/2023 [corpo] art. 10 n.º 3 (CTI technicians: pay up to level 70 of the TRU).
* DL 20/2024 [corpo] art. 5 (180/240-day regulation deadlines).
* DR 10/2012 [decreto] arts. 3 n.º 3, 4 n.º 3 (support staff of the MNE secretary-general; delegation of
  the UNESCO National Commission presidency).

Triaged: DR 10/2012 art. 7 (`organisational`).

## Modelling choices and readings
* Money in cents; rates in milli-percent; `scaled` products are in 10⁻⁵ cent, so cent amounts are
  multiplied by `100000` when compared with them. No rounding (the statutes give none).
* "Dias úteis" periods are given as working days elapsed (`Nat`), counted by the caller (holidays are
  not in these texts). Calendar-day periods from a fixed date use `Date.addDays`.
* Entry-into-force dates read from the DB (each "dia seguinte ao da sua publicação"): DL 135-B/2017
  art. 16 n.º 1 (published 2017-11-03 → 2017-11-04), DL 4/2017 art. 9 (2017-01-06 → 2017-01-07),
  DL 160/2019 art. 10 (2019-10-24 → 2019-10-25), DL 20/2024 art. 8 (2024-02-02 → 2024-02-03).
* DL 135-B/2017 art. 10 n.º 2 literally says the eligible expenses are deducted *from* the indemnities;
  n.º 3 ("despesas elegíveis apuradas nos termos do número anterior") shows the intended direction,
  expenses minus indemnities/compensation, floored at 0. The damage cost of n.º 4 comes from the annex,
  which is "(ver documento original)" in the DB: it is a parameter. N.º 6 ("não são cumuláveis") is
  modelled as no support under this scheme for expenses already supported by another of the same nature.
* DL 135-B/2017 art. 11 d), g): the three-year windows run from the project conclusion date (last
  invoice, art. 2 e)) to the same day three years later, inclusive.
* DL 4/2017 art. 2: pensions computed under the two formulas are inputs (`pLei60`: art. 5 of Lei
  60/2005; `pGeral`: regime geral rules). Ages in months; the normal access age of the regime geral is
  a parameter. Art. 2 n.º 6 (incapacity/invalidity) is modelled as "n.º 5 does not apply" (`none`).
* DL 68/2018 art. 3 n.º 9 b): 200 basis points = 2 % = `2000` milli-percent; "superior" is strict.
  Shares of capital/votes are milli-percent.
* DL 92-A/2021 art. 6: the percentage and minimum payment set by despacho are parameters.
* DL 160/2019 art. 6 n.º 2: the creditor claims by an act, so the end of the two years passes from a
  Sunday or holiday (CC arts. 279 e) and 296). The other reading: a prescription is a duration, and
  its end does not pass.
* DR 10/2012: the ranking of diplomatic categories is not in these texts, so "não inferior a conselheiro
  de embaixada" is a `Bool` input.

## Theorems
* `naoPme_le_pme`, `naoPme_monotono`, `diferenca_pme_acima_limiar` (DL 135-B/2017 art. 10 n.º 3).
* `entrada_vigor_sabado` (DL 135-B/2017 art. 12 n.º 2: the window cannot open before Monday 2017-11-06).
* `leituras_prazo_decisao_diferem_iff` (art. 12 n.º 5, see Findings).
* `adiantamento_dentro_95`, `teto_adiantamento_vincula_iff` (art. 13 n.ºs 1 a), 3).
* `pensaoConvergente_eq_max`, `complementoGeral_literal_negativo_iff`, `geral_igual_convergente`
  (DL 4/2017 art. 2 n.ºs 3/4).
* `realizacao_integral_min_cinco_parcelas` (DL 68/2018 art. 5 n.º 2), `prazos_contas_ordenados`
  (art. 10 n.º 1 o), p) vs art. 8 n.º 3).
* `parte_suportada_le_teto_mensal` (DL 92-A/2021 arts. 5/6).

## Findings
* DL 135-B/2017 art. 12 n.º 5: «Os projetos de pequena dimensão, previstos na alínea a) do n.º 3 do
  artigo 10.º, são decididos no prazo de 20 dias úteis». Art. 10 n.º 3 in force (redaction of DL
  31/2018, vigor 2018-05-08) has no alíneas and does not define «pequena dimensão», so the reference
  has no target in the text in force. The act does not say which projects keep the 20 days. The
  threshold of 235 000 € (arts. 10 n.º 3 and 12 n.º 3) is a hypothesis of this module:
  `leituras_prazo_decisao_diferem_iff` shows that it differs from 40 days for all exactly for
  eligible investment up to 235 000 €. DL 31/2018 and the 2017 wording of art. 10 are not in the DB.
  Applications closed on 2018-10-01.

## Notes (not findings)
* DL 4/2017 art. 2 n.º 4 has no "se inferior" condition (unlike n.º 3): read literally the complement
  is negative when the art. 2 n.º 1 a) pension is lower (`complementoGeral_literal_negativo_iff`); a
  "complemento" is read as floored at 0, and then both regimes pay the larger of the two formulas.
* DL 135-B/2017 art. 12 n.º 9 and art. 13 n.ºs 1/4 send follow-up and payments to "os organismos
  referidos no n.º 3", which n.º 3 names only for applications above 235 000 €; the sector split
  (turismo / IAPMEI) still identifies a body for smaller ones, so no rule is lost.
* DL 135-B/2017 arts. 12, 13 are spent (window closed 2018-10-01); formalized anyway.
* DL 160/2019 art. 6 n.º 1: the permilage table of annex II is "(ver documento original)"; the shares are
  a parameter, while n.ºs 2–5 carry rules formalized here.
* DL 4/2017 art. 3 n.º 4: the entry-into-force date of DL 243/2015 was not read here and is a parameter.

## Left out
Organisational: DL 68/2018 art. 8 n.º 1 composition, art. 10 n.º 1 tasks without a deadline, art. 12
n.ºs 3–4; DL 54/2023 art. 10 n.ºs 1–2; DR 10/2012 arts. 3 n.ºs 1–2, 4 n.ºs 1–2.
-/

namespace Law.Acts.Varios.P1961
open Law
open Law.Prazos (passaFim)

/-- Same day `k` years later (29 February → 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + k) = false then 28 else t.d⟩

/-! ## DL 135-B/2017 -/

/-- 235 000 € in cents. -/
def limiar235k : Cents := 23500000

/-- Source: DL 135-B/2017 [decreto] art. 10 n.º 2 (vigor 2018-05-08). Eligible expenses (art. 8) net of
insurance indemnities and other donations/compensation for the fire damage, floored at 0. -/
def despesaApurada (despesas compensacoes : Cents) : Cents := max 0 (despesas - compensacoes)

/-- Source: DL 135-B/2017 [decreto] art. 10 n.º 3 (vigor 2018-05-08). Financing ceiling (10⁻⁵ cent):
85 % for SMEs; for non-SMEs 85 % on the part up to 235 000 € and 25 % on the excess. -/
def financiamentoMax (pme : Bool) (e : Cents) : Int :=
  if pme then scaled e 85000
  else if e ≤ limiar235k then scaled e 85000
  else scaled limiar235k 85000 + scaled (e - limiar235k) 25000

/-- Source: DL 135-B/2017 [decreto] art. 10 n.ºs 1, 4, 6 (vigor 2018-05-08). Final non-repayable grant
(10⁻⁵ cent): the n.º 3 ceiling on the net expense, capped by the damage cost computed under the annex
(parameter, cents); nothing for expenses already supported by another aid of the same nature. -/
def apoioFinal (pme : Bool) (despesas compensacoes custoDanos : Cents)
    (outroApoioMesmaNatureza : Bool) : Int :=
  if outroApoioMesmaNatureza then 0
  else min (financiamentoMax pme (despesaApurada despesas compensacoes)) (custoDanos * 100000)

theorem naoPme_le_pme (e : Cents) : financiamentoMax false e ≤ financiamentoMax true e := by
  unfold financiamentoMax limiar235k scaled; simp only [Bool.false_eq_true, if_false, if_true]
  split <;> (simp only [Cents] at *; omega)

theorem naoPme_monotono (e₁ e₂ : Cents) (h : e₁ ≤ e₂) :
    financiamentoMax false e₁ ≤ financiamentoMax false e₂ := by
  simp only [Cents] at *
  unfold financiamentoMax limiar235k scaled; simp only [Bool.false_eq_true, if_false]
  split <;> split <;> (simp only [Cents] at *; omega)

/-- Above 235 000 € a non-SME gets 60 points less on every euro of the excess. -/
theorem diferenca_pme_acima_limiar (e : Cents) (h : limiar235k < e) :
    financiamentoMax true e - financiamentoMax false e = (e - limiar235k) * 60000 := by
  simp only [Cents] at *
  unfold financiamentoMax scaled; unfold limiar235k at *
  simp only [Bool.false_eq_true, if_false, if_true]
  rw [if_neg (by simp only [Cents] at *; omega)]; simp only [Cents] at *; omega

/-- Source: DL 135-B/2017 [decreto] art. 11 d) (vigor 2022-01-08). Breach: assigning to other purposes,
leasing, selling or encumbering supported goods without prior authorisation within three years after
project conclusion. -/
def incumpreAlineaD (conclusao d : Date) (oneraOuAliena autorizacaoPrevia : Bool) : Bool :=
  oneraOuAliena && !autorizacaoPrevia && decide (conclusao ≤ d) && decide (d ≤ addYears conclusao 3)

/-- Source: DL 135-B/2017 [decreto] art. 11 g) (vigor 2022-01-08). Breach: the investment leaves its
activity or geographic location during three years from project conclusion. -/
def incumpreAlineaG (conclusao d : Date) (desafetadoOuDeslocalizado : Bool) : Bool :=
  desafetadoOuDeslocalizado && decide (conclusao ≤ d) && decide (d ≤ addYears conclusao 3)

/-- Source: DL 135-B/2017 [decreto] art. 11 (vigor 2022-01-08). All obligations a)–i) met; d) and g)
are checked on the dates where the window matters, the rest are judgment inputs. -/
structure Obrigacoes where
  executaNosTermos : Bool          -- a)
  prestaElementosNosPrazos : Bool  -- b)
  comunicaAlteracoes : Bool        -- c)
  semOneracaoNaoAutorizada : Bool  -- d) (see `incumpreAlineaD`)
  situacaoRegularizada : Bool      -- e)
  contratacaoPublica : Bool        -- f) (when applicable)
  investimentoMantido : Bool       -- g) (see `incumpreAlineaG`)
  indicaSeguros : Bool             -- h)
  seguroVidaUtil : Bool            -- i) insurance kept during the economic useful life

/-- Source: DL 135-B/2017 [decreto] art. 11 (vigor 2022-01-08). Conjunction of obligations a)–i). -/
def cumpreObrigacoes (o : Obrigacoes) : Bool :=
  o.executaNosTermos && o.prestaElementosNosPrazos && o.comunicaAlteracoes &&
  o.semOneracaoNaoAutorizada && o.situacaoRegularizada && o.contratacaoPublica &&
  o.investimentoMantido && o.indicaSeguros && o.seguroVidaUtil

/-- Source: DL 135-B/2017 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Entry into force: day after
publication (2017-11-03). -/
def entradaVigor135B : Date := ⟨2017, 11, 4⟩

/-- Source: DL 135-B/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Last day for applications. -/
def fimCandidaturas : Date := ⟨2018, 10, 1⟩

/-- Source: DL 135-B/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Application on time: between the
working day after entry into force (`inicio`, computed by the caller) and 2018-10-01. -/
def candidaturaTempestiva (inicio d : Date) : Bool :=
  decide (entradaVigor135B < inicio) && decide (inicio ≤ d) && decide (d ≤ fimCandidaturas)

/-- The entry into force fell on a Saturday (weekday 5), so the window opened no earlier than Monday
2017-11-06. -/
theorem entrada_vigor_sabado : Date.weekday entradaVigor135B = 5 ∧
    Date.weekday (Date.addDays entradaVigor135B 2) = 0 ∧
    Date.addDays entradaVigor135B 2 = ⟨2017, 11, 6⟩ := by decide +kernel

inductive Organismo | turismoPortugal | iapmei
  deriving DecidableEq, Repr

/-- Source: DL 135-B/2017 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Technical opinion required above
235 000 € of eligible investment: Turismo de Portugal for tourism projects, IAPMEI otherwise. -/
def parecerTecnico (investimentoElegivel : Cents) (setorTurismo : Bool) : Option Organismo :=
  if limiar235k < investimentoElegivel then
    some (if setorTurismo then .turismoPortugal else .iapmei)
  else none

/-- Source: DL 135-B/2017 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Decision deadline in working days
after receipt: 20 for small projects, 40 for the others. -/
def prazoDecisao (pequenaDimensao : Bool) : Nat := if pequenaDimensao then 20 else 40

/-- Art. 12 n.º 5 by the letter alone: art. 10 n.º 3 in force has no alínea a), so no project is "de
pequena dimensão". -/
def prazoDecisaoLiteral (_investimentoElegivel : Cents) : Nat := prazoDecisao false

/-- Hypothesis of this module: small means eligible investment up to 235 000 €. -/
def prazoDecisaoProposital (investimentoElegivel : Cents) : Nat :=
  prazoDecisao (decide (investimentoElegivel ≤ limiar235k))

theorem leituras_prazo_decisao_diferem_iff (i : Cents) :
    prazoDecisaoLiteral i ≠ prazoDecisaoProposital i ↔ i ≤ limiar235k := by
  unfold prazoDecisaoLiteral prazoDecisaoProposital prazoDecisao
  by_cases h : i ≤ limiar235k <;> simp [h]

/-- Source: DL 135-B/2017 [decreto] art. 12 n.º 8 (vigor 1900-01-01). The approval lapses if the
acceptance term is not signed within 30 working days of notification (`assinaturaDia = none`: not
signed), unless a justified reason not attributable to the applicant is accepted by the CCDR. -/
def aprovacaoCaduca (assinaturaDia : Option Nat) (diasUteisDecorridos : Nat)
    (motivoJustificadoNaoImputavel aceiteCCDR : Bool) : Bool :=
  let fora := match assinaturaDia with
    | some k => decide (30 < k)
    | none => decide (30 < diasUteisDecorridos)
  fora && !(motivoJustificadoNaoImputavel && aceiteCCDR)

/-- 500 000 € in cents. -/
def tetoAdiantamento : Cents := 50000000

/-- Source: DL 135-B/2017 [decreto] art. 13 n.º 1 a) (vigor 1900-01-01). Initial advance (10⁻⁵ cent):
20 % of the approved incentive, at most 500 000 €. -/
def adiantamentoInicialMax (incentivo : Cents) : Int :=
  min (scaled incentivo 20000) (tetoAdiantamento * 100000)

/-- Source: DL 135-B/2017 [decreto] art. 13 n.º 1 b) (vigor 1900-01-01). Breach: proof of full payment
of the invoiced expense not presented within 30 working days of the advance payment. -/
def adiantamentoFaturaIncumprido (diasUteisDesdePagamento : Nat) (comprovou : Bool) : Bool :=
  !comprovou && decide (30 < diasUteisDesdePagamento)

/-- Source: DL 135-B/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Cumulative b)/c) payments net of
the initial advance. -/
def pagamentosLiquidos (brutoBC adiantamento : Cents) : Cents := max 0 (brutoBC - adiantamento)

/-- Source: DL 135-B/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Payments a)+b)+c) may not exceed
95 % of the approved (or execution-adjusted) support; the balance d) is paid at the end. -/
def pagamentosIntercalaresOk (a b c apoio : Cents) : Bool :=
  decide ((a + b + c) * 100000 ≤ scaled apoio 95000)

theorem adiantamento_dentro_95 (i : Cents) (h : 0 ≤ i) :
    adiantamentoInicialMax i ≤ scaled i 95000 := by
  simp only [Cents] at *
  unfold adiantamentoInicialMax scaled tetoAdiantamento; omega

/-- The 500 000 € cap bites exactly for incentives above 2 500 000 €. -/
theorem teto_adiantamento_vincula_iff (i : Cents) :
    adiantamentoInicialMax i < scaled i 20000 ↔ 250000000 < i := by
  simp only [Cents] at *
  unfold adiantamentoInicialMax scaled tetoAdiantamento; omega

/-! ## DL 4/2017 -/

inductive Grupo
  | psp | sef | pj | guardaPrisional | sirp | guardaFlorestalRA | outro
  deriving DecidableEq, Repr

/-- Source: DL 4/2017 [corpo] art. 1 (vigor 2023-06-01). Workers covered: PSP police, SEF
investigation, PJ criminal investigation/security/inspection staff, prison guards, SIRP special corps
with at least eight years of service there, forest guards of the Autonomous Regions. -/
def abrangido (g : Grupo) (anosServicoSIRP : Nat) : Bool :=
  match g with
  | .sirp => decide (8 ≤ anosServicoSIRP)
  | .outro => false
  | _ => true

/-- Source: DL 4/2017 [corpo] art. 2 n.º 1 (vigor 1900-01-01). CGA enrolment up to 1993-08-31 → Lei
60/2005 art. 5 formula; after → regime geral rules. -/
def inscritoAte1993 (inscricao : Date) : Bool := decide (inscricao ≤ ⟨1993, 8, 31⟩)

/-- Source: DL 4/2017 [corpo] art. 2 n.ºs 1, 3 (vigor 1900-01-01). Convergent regime: pension under
the worker's own formula plus a complement equal to the shortfall against the other formula. -/
def pensaoConvergente (inscricao : Date) (pLei60 pGeral : Cents) : Cents :=
  let propria := if inscritoAte1993 inscricao then pLei60 else pGeral
  let outra := if inscritoAte1993 inscricao then pGeral else pLei60
  propria + (if propria < outra then outra - propria else 0)

/-- Source: DL 4/2017 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Regime geral complement, literal:
art. 2 n.º 1 a) pension minus regime geral pension (no "se inferior" condition). -/
def complementoGeralLiteral (pLei60 pGeral : Cents) : Int := pLei60 - pGeral

/-- Source: DL 4/2017 [corpo] art. 2 n.ºs 2, 4 (vigor 1900-01-01). Regime geral pension plus the
complement, read as floored at 0. -/
def pensaoGeral (pLei60 pGeral : Cents) : Cents := pGeral + max 0 (pLei60 - pGeral)

theorem pensaoConvergente_eq_max (i : Date) (a b : Cents) : pensaoConvergente i a b = max a b := by
  simp only [Cents] at *
  unfold pensaoConvergente; cases inscritoAte1993 i <;> simp only [Bool.false_eq_true, if_false, if_true] <;> split <;>
    (simp only [Cents] at *; omega)

theorem complementoGeral_literal_negativo_iff (a b : Cents) :
    complementoGeralLiteral a b < 0 ↔ a < b := by
  simp only [Cents] at *
  unfold complementoGeralLiteral; omega

/-- With the floored reading, both regimes pay the better of the two formulas. -/
theorem geral_igual_convergente (i : Date) (a b : Cents) : pensaoGeral a b = pensaoConvergente i a b := by
  rw [pensaoConvergente_eq_max]; simp only [Cents] at *; unfold pensaoGeral; omega

/-- Source: DL 4/2017 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Access age: normal regime geral age of
the year reduced by 6 years (ages in months). -/
def idadeAcesso (idadeNormalMeses : Nat) : Nat := idadeNormalMeses - 72

/-- Source: DL 4/2017 [corpo] art. 2 n.ºs 5, 6 (vigor 1900-01-01). Whether both the sustainability
factor and the early-retirement reduction apply (both or neither): only before the access age;
`none` for incapacity retirement / invalidity pensions, which keep their own regime. -/
def aplicaFatores (idadeNormalMeses idadeMeses : Nat) (incapacidade : Bool) : Option Bool :=
  if incapacidade then none else some (decide (idadeMeses < idadeAcesso idadeNormalMeses))

/-- Source: DL 4/2017 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Safeguard of rights: on 2005-12-31 at
least 60 years of age and 36 years of service. -/
def salvaguarda (idadeEm2005 servicoEm2005 : Nat) : Bool :=
  decide (60 ≤ idadeEm2005) && decide (36 ≤ servicoEm2005)

/-- Source: DL 4/2017 [corpo] art. 3 n.ºs 2, 3 (vigor 1900-01-01). Safeguarded pension: Estatuto da
Aposentação (2005 wording) if enrolled up to 1993-08-31; otherwise regime geral rules unless art. 2
gives more; no early-retirement reduction factor. -/
def pensaoSalvaguarda (inscricao : Date) (pEA2005 pGeral pArt2 : Cents) : Cents :=
  if inscritoAte1993 inscricao then pEA2005 else max pGeral pArt2

/-- Source: DL 4/2017 [corpo] art. 9 (vigor 1900-01-01). Entry into force: day after publication
(2017-01-06). -/
def entradaVigorDL4 : Date := ⟨2017, 1, 7⟩

/-- Source: DL 4/2017 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Ex officio revision deadline: 90 days
from entry into force. -/
def prazoRevisaoCGA : Date := Date.addDays entradaVigorDL4 90

/-- Source: DL 4/2017 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Pensions to revise (removing the
sustainability factor): PSP police and prison guards retired under DL 243/2015 art. 116 n.º 2 a)–c)
after its entry into force (`vigorDL243`, parameter) and before 2017-01-07. -/
def abrangidoRevisao (g : Grupo) (alineasAaC : Bool) (vigorDL243 aposentacao : Date) : Bool :=
  (g == .psp || g == .guardaPrisional) && alineasAaC &&
  decide (vigorDL243 ≤ aposentacao) && decide (aposentacao < entradaVigorDL4)

example : prazoRevisaoCGA = ⟨2017, 4, 7⟩ := by decide +kernel

/-! ## DL 68/2018 -/

/-- Source: DL 68/2018 [corpo] art. 3 n.ºs 7, 8 (vigor 2019-06-29). Consolidated participation in other
funds ≤ 20 % of the Fund's capital, unless prior approval of the three Government members. -/
def participacaoFundosOk (participacao capitalFundo : Cents) (aprovacaoPrevia : Bool) : Bool :=
  decide (participacao * 100 ≤ capitalFundo * 20) || aprovacaoPrevia

/-- Source: DL 68/2018 [corpo] art. 3 n.º 9 (vigor 2019-06-29). Co-investor eligible: audited, with
positive results and average annual return above the 10-year OT average + 200 bp over the last three
years. -/
def coinvestidorElegivel (auditado resultadosPositivos3Anos : Bool) (rendibMedia otMedia : Rate) : Bool :=
  auditado && resultadosPositivos3Anos && decide (otMedia + 2000 < rendibMedia)

/-- Source: DL 68/2018 [corpo] art. 3 n.ºs 11, 12 (vigor 2019-06-29). Participated funds hold less than
50 % of capital and voting rights of a project, except funds held by funds of funds when the strategy
is pursued through funds of funds. -/
def participacaoProjetoOk (quotaCapital quotaVotos : Rate) (excecaoFundosDeFundos : Bool) : Bool :=
  excecaoFundosDeFundos || (decide (quotaCapital < 50000) && decide (quotaVotos < 50000))

/-- Source: DL 68/2018 [corpo] art. 4 (vigor 1900-01-01). Other Portuguese public entities together
may not reach 50 % of capital and voting rights of instruments where the Fund participates. -/
def participacaoPublicaOk (quotaCapital quotaVotos : Rate) : Bool :=
  decide (quotaCapital < 50000) && decide (quotaVotos < 50000)

/-- Source: DL 68/2018 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Initial capital: 100 000 000,00 €. -/
def capitalInicial : Cents := 10000000000

/-- Source: DL 68/2018 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Each tranche (initial or yearly) is at
most 20 % of the initial capital. -/
def tetoParcela : Cents := capitalInicial * 20 / 100

/-- Source: DL 68/2018 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A further tranche may be paid in only
when the previous one is fully used or committed, on the managing entity's proposal, after council
resolution and prior Government approval, and within the 20 % cap. -/
def novaParcelaPermitida (valor : Cents) (anteriorUtilizadaOuComprometida proposta deliberacao
    aprovacaoGoverno : Bool) : Bool :=
  anteriorUtilizadaOuComprometida && proposta && deliberacao && aprovacaoGoverno &&
  decide (0 ≤ valor) && decide (valor ≤ tetoParcela)

def somaParcelas : List Cents → Int
  | [] => 0
  | p :: ps => p + somaParcelas ps

theorem somaParcelas_le (l : List Cents) (h : ∀ p ∈ l, p ≤ tetoParcela) :
    somaParcelas l ≤ tetoParcela * l.length := by
  induction l with
  | nil => simp [somaParcelas]
  | cons p ps ih =>
    have hp := h p (by simp)
    have := ih (fun q hq => h q (by simp [hq]))
    simp only [somaParcelas, List.length_cons, Cents] at *
    rw [Int.natCast_add, Int.mul_add]; omega

/-- Paying in the whole initial capital takes at least five tranches (one per year). -/
theorem realizacao_integral_min_cinco_parcelas (l : List Cents) (h : ∀ p ∈ l, p ≤ tetoParcela)
    (hs : somaParcelas l = capitalInicial) : 5 ≤ l.length := by
  have := somaParcelas_le l h
  simp only [tetoParcela, capitalInicial, Cents] at *; omega

/-- Source: DL 68/2018 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Council mandates: three years,
renewable once (at most two consecutive mandates). -/
def mandatoConselhoValido (numMandato : Nat) : Bool := decide (1 ≤ numMandato) && decide (numMandato ≤ 2)

/-- Source: DL 68/2018 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Annual meeting to approve the reports
and accounts by 15 July. -/
def prazoAprovacaoContas (ano : Nat) : Date := ⟨ano, 7, 15⟩

/-- Source: DL 68/2018 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Meeting requirement: at least one per
quarter; extra meetings convened by the president or at the request of at least three members. -/
def reuniaoConvocavel (pelPresidente : Bool) (membrosQuePedem : Nat) : Bool :=
  pelPresidente || decide (3 ≤ membrosQuePedem)

/-- Source: DL 68/2018 [corpo] art. 8 n.º 4 g) (vigor 1900-01-01). Operations with a Fund participation
above 5 000 000,00 € require council approval. -/
def requerAprovacaoConselho (participacao : Cents) : Bool := decide (500000000 < participacao)

/-- Source: DL 68/2018 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Resolutions under n.º 4 a)–d) (plans,
budgets, accounts, capital changes) need prior Government approval. -/
def requerAprovacaoGoverno (alinea : Char) : Bool := alinea ∈ ['a', 'b', 'c', 'd']

/-- Source: DL 68/2018 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Valid notice: written, with agenda,
at least 10 working days in advance. -/
def convocatoriaValida (escrita comOrdemTrabalhos : Bool) (diasUteisAntecedencia : Nat) : Bool :=
  escrita && comOrdemTrabalhos && decide (10 ≤ diasUteisAntecedencia)

/-- Source: DL 68/2018 [corpo] art. 8 n.ºs 7, 8 (vigor 1900-01-01). Quorum: majority of members present
or represented (by another member, per meeting); absolute majority of votes cast (abstentions do not
count), the president's vote deciding ties. -/
def deliberacaoAprovada (membros presentesOuRepresentados favor contra : Nat)
    (presidenteVotaFavor : Bool) : Bool :=
  decide (membros < 2 * presentesOuRepresentados) &&
  (decide (contra < favor) || (decide (favor = contra) && decide (0 < favor) && presidenteVotaFavor))

/-- Source: DL 68/2018 [corpo] art. 10 n.º 1 o) (vigor 1900-01-01). Reports and accounts (with the
auditor's report) to the IGF by 31 May. -/
def prazoIGF (ano : Nat) : Date := ⟨ano, 5, 31⟩

/-- Source: DL 68/2018 [corpo] art. 10 n.º 1 p) (vigor 1900-01-01). Reports and accounts with the IGF
opinion to the council by 30 June. -/
def prazoSubmissaoConselho (ano : Nat) : Date := ⟨ano, 6, 30⟩

/-- Source: DL 68/2018 [corpo] art. 10 n.º 1 k), s) (vigor 1900-01-01). Quarterly valuation of the Fund;
the follow-up dossier is kept five years after the investments end. -/
def dossieDeveExistir (conclusaoAplicacoes d : Date) : Bool := decide (d ≤ addYears conclusaoAplicacoes 5)

/-- IGF (31 May) → council submission (30 June) → approval (15 July): the deadlines are ordered. -/
theorem prazos_contas_ordenados (ano : Nat) :
    prazoIGF ano < prazoSubmissaoConselho ano ∧ prazoSubmissaoConselho ano < prazoAprovacaoContas ano := by
  refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
    simp only [prazoIGF, prazoSubmissaoConselho, prazoAprovacaoContas, Date.key] <;> omega

/-- Source: DL 68/2018 [corpo] art. 12 n.ºs 1, 2 (vigor 1900-01-01). Statutory auditor: a ROC or ROC
firm on the Ordem's list, appointed for three years, renewable once. -/
def fiscalUnicoValido (rocInscrito : Bool) (numMandato : Nat) : Bool :=
  rocInscrito && decide (1 ≤ numMandato) && decide (numMandato ≤ 2)

/-! ## DL 47/2019 -/

/-- Source: DL 47/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Number of economic-financial
indicators computed from the IES. -/
def numIndicadores : Nat := 7

/-- Source: DL 47/2019 [corpo] art. 4 n.ºs 4–6 (vigor 1900-01-01). Deadline for the AT e-mail to board
members and the Portal alert: 31 December of each year, postponed by as many days as the IES deadline. -/
def prazoAT (ano adiamentoIESDias : Nat) : Date := Date.addDays ⟨ano, 12, 31⟩ adiamentoIESDias

/-- Source: DL 47/2019 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Indicators passed to IAPMEI may not
reproduce reserved underlying information. -/
def indicadoresPermitidos (reproduzInformacaoReservada : Bool) : Bool := !reproduzInformacaoReservada

/-! ## DL 160/2019 -/

/-- Source: DL 160/2019 [decreto] art. 10 (vigor 1900-01-01). Entry into force: day after publication
(2019-10-24). -/
def entradaVigor160 : Date := ⟨2019, 10, 25⟩

/-- Source: DL 160/2019 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Concession contracts must be signed
within 60 days of entry into force. -/
def prazoContratosConcessao : Date := Date.addDays entradaVigor160 60

example : prazoContratosConcessao = ⟨2019, 12, 24⟩ := by decide +kernel

/-- Source: DL 160/2019 [decreto] art. 5 n.º 2 c) (vigor 1900-01-01). Reports (autos) sent to the
national water authority within 30 days. -/
def autoTempestivo (diasDesdeLevantamento : Nat) : Bool := decide (diasDesdeLevantamento ≤ 30)

/-- Users' debts prescribe after two years (commercial interest rate applies meanwhile); the end
passes from a Sunday or holiday.

Source: DL 160/2019 [decreto] art. 6 n.º 2 (vigor 2020-07-21);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def dividaPrescrita (vencimento d : Date) : Bool := decide (passaFim (addYears vencimento 2) < d)

/-- Due on 9 March 2023: the two years end on Sunday, 9 March 2025. -/
example : [10, 11].map (fun d => dividaPrescrita ⟨2023, 3, 9⟩ ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Source: DL 160/2019 [decreto] art. 6 n.ºs 1, 4 (vigor 2020-07-21). Cost share of one user
(numerator over `consumoTotal`): transfer costs from other schemes by actual consumption (no n.º 5 of
DL 311/2007 coefficients); other costs by the annex II permilage (parameter, ‰). -/
def quotaCusto (transferencia : Bool) (custo : Cents) (consumo consumoTotal permilagem : Nat) : Int × Nat :=
  if transferencia then (custo * consumo, consumoTotal) else (custo * permilagem, 1000)

inductive Origem | alqueva | outra
  deriving DecidableEq, Repr

/-- Source: DL 160/2019 [decreto] art. 6 n.º 5 (vigor 2020-07-21). Transfers from Alqueva to Monte
Novo use the Alqueva tariff in force; otherwise the n.º 4 split applies. -/
def usaTarifarioAlqueva (origem : Origem) (destinoMonteNovo : Bool) : Bool :=
  origem == .alqueva && destinoMonteNovo

/-! ## DL 92-A/2021 -/

/-- Source: DL 92-A/2021 [corpo] art. 5 n.º 1 (vigor 2022-03-12). Monthly benefit ceiling:
0,40 €/litre × 50 litres = 20 € (cents). -/
def tetoMensalAutovoucher : Cents := 40 * 50

/-- Source: DL 92-A/2021 [corpo] art. 5 n.ºs 1, 2 (vigor 2022-03-12). The monthly amount set by despacho
is within the ceiling; it is credited by the end of the first working day of the month, or within two
working days of a later adhesion. -/
def creditoConforme (montante : Cents) (aderiuAntes : Bool) (diaUtilCredito : Nat) : Bool :=
  decide (0 ≤ montante) && decide (montante ≤ tetoMensalAutovoucher) &&
  (if aderiuAntes then decide (diaUtilCredito ≤ 1) else decide (diaUtilCredito ≤ 2))

/-- Source: DL 92-A/2021 [corpo] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Part of a payment borne by the
benefit (10⁻⁵ cent): the despacho percentage of the payment, if made with an eligible means at a
covered merchant and at least the minimum amount, limited to the benefit available. -/
def parteSuportada (elegivel : Bool) (pagamento minimo disponivel : Cents) (percentagem : Rate) : Int :=
  if elegivel && decide (minimo ≤ pagamento) then
    min (scaled pagamento percentagem) (disponivel * 100000)
  else 0

/-- Source: DL 92-A/2021 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Refund to the consumer's bank
account within two working days of the payment. -/
def ressarcimentoTempestivo (diasUteis : Nat) : Bool := decide (diasUteis ≤ 2)

theorem parte_suportada_le_teto_mensal (e : Bool) (p m d : Cents) (r : Rate)
    (hd : d ≤ tetoMensalAutovoucher) : parteSuportada e p m d r ≤ tetoMensalAutovoucher * 100000 := by
  unfold parteSuportada tetoMensalAutovoucher at *; split <;> (simp only [Cents] at *; omega)

/-! ## DL 54/2023 -/

/-- Source: DL 54/2023 [corpo] art. 10 n.º 3 (vigor 1900-01-01). CTI technicians' pay may be set up
to level 70 of the single pay scale. -/
def nivelRemuneratorioValido (nivel : Nat) : Bool := decide (1 ≤ nivel) && decide (nivel ≤ 70)

/-! ## DL 20/2024 -/

/-- Source: DL 20/2024 [corpo] art. 8 (vigor 1900-01-01). Entry into force: day after publication
(2024-02-02). -/
def entradaVigor20_2024 : Date := ⟨2024, 2, 3⟩

/-- Source: DL 20/2024 [corpo] art. 5 n.ºs 1, 2 (vigor 1900-01-01). Regulations of DL 16/2019 arts. 5,
8, 16, 17 revised within 180 days; regulation of art. 9-C approved within 240 days. -/
def prazoRegulamento (art9C : Bool) : Date :=
  Date.addDays entradaVigor20_2024 (if art9C then 240 else 180)

example : prazoRegulamento false = ⟨2024, 8, 1⟩ ∧ prazoRegulamento true = ⟨2024, 9, 30⟩ := by decide +kernel

/-! ## DR 10/2012 -/

inductive Categoria
  | embaixador | ministroPlenipotenciario | conselheiro | secretario | adido | outra
  deriving DecidableEq, Repr

/-- Source: DR 10/2012 [decreto] art. 3 n.º 3 (vigor 2018-01-26). Support staff of the
secretary-general: at most one diplomat not below conselheiro de embaixada (`naoInferiorConselheiro`)
and at most two secretaries or attachés. -/
def apoioSGValido (alineaA : List Bool) (alineaB : List Categoria) : Bool :=
  decide (alineaA.length ≤ 1) && alineaA.all id &&
  decide (alineaB.length ≤ 2) && alineaB.all (fun c => c == .secretario || c == .adido)

/-- Source: DR 10/2012 [decreto] art. 4 n.º 3 (vigor 2018-01-26). The UNESCO National Commission
presidency may be delegated only to an ambassador or minister plenipotentiary. -/
def delegacaoUnescoValida (c : Categoria) : Bool := c == .embaixador || c == .ministroPlenipotenciario

end Law.Acts.Varios.P1961
