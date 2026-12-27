import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 75-B/2020 (Orçamento do Estado para 2021), batch 045: arts. 146 to 189

## Articles formalized
art. 146 (annulment of social-security credits: 20 years, or under 50 € and 10 years), 148 (FEFSS: 50 000 000 € cap
on the FNRE, onerosity rule for IGFSS buildings, 2019 rents without late interest until 30 June 2021), 151 n.os 2, 3
(data-exchange deadlines between social security, CGA and AT), 154 (six-month extension of unemployment benefit ending
in 2021), 155 (unemployment benefit raised to 1,15 IAS), 156 (extraordinary income support: eligibility, amounts,
floors, caps and durations), 157 (contingency months not counted for the early-pension reduction factor, up to 12),
158 (25 % unemployment-benefit supplement), 160 (revision of childcare fees), 170 (leasing instalments, 32 669 000 €),
171 (advances of European funds), 172 (treasury unity: scope and sanctions), 173 (guarantee ceilings), 174 and 175
(chapter 60 / chapter 70 balances), 177 (net borrowing, 19 900 000 000 €), 178 (IHRU borrowing), 179 (gross borrowing,
50-year term), 180 (15 % currency exposure), 181 (floating debt, 25 000 000 000 €), 183 (debt management, extra
1 000 000 000 €), 185 (treasury credit line for micro and small firms).
Triaged: art. 188 (`superseded`, legislative authorisation limited to the 2021 economic year) and art. 189
(`organisational`, instruction to the Government to legislate).

## Modelling choices and readings
* Money is `Cents`. The statute never says how to round; where a fraction of a cent may arise, 1,15 IAS (art. 155) and
  the 25 % supplement (art. 158) are kept exact in hundredths of a cent, while the 2/3 shares of
  art. 156 are rounded down to the cent, and the halves of n.º 9, which is a minimum, up
  (stated on each definition). Thresholds ("inferior a 1,5 IAS", "superior a 40 %") are always
  compared exactly by cross-multiplication.
* IAS, RMMG/salário mínimo, the DL 220/2006 benefit limits, the per-capita income of DL 220/2006 art. 24 and the IRS
  filing deadline are inputs. The cap of art. 156 n.º 8 ("valor a que se refere o n.º 3 do artigo 305.º da Lei n.º
  7/2009") is an input `teto305`; the DB text of that paragraph (vigor 2023-05-01) says "até ao triplo da retribuição
  mínima mensal garantida"; the 2021 wording is not in the DB, so the value is not filled in.
* Judgment and administrative facts (justification of a credit, "situação de crise empresarial", ministerial
  authorisation of compensation, closure by government order) are `Bool` inputs.
* Entry into force: 1 January 2021 (art. 445, read from the DB).
* Art. 146: the age/amount branches are read as applying to debts "por contribuições, prestações ou rendas"; the other
  three grounds apply to any credit.
* Art. 151 n.º 3: initial sending within 60 days of the IRS filing deadline (input); after an alteration, by the last
  day of the second month after the month of the alteration. In n.os 2 and 3 the end passes from a
  Sunday or holiday to the next working day (Código Civil, art. 279 e), `passaFim`).
* The other dates for an act (arts. 148 n.º 5, 174 and 175) pass the same way; they all fall on
  working days. The ends of the budget year of art. 171 n.os 1, 7 and 11 close an accounting period
  and do not pass. 31 December 2022 is a Saturday, so the other reading gives the same day.
* Art. 154: "prorrogados por seis meses" adds six calendar months to the end date, clamping the day to the month length.
* Art. 156 n.º 5: after the 6th month the support goes on, with the means test, up to the maximum
  of n.º 12; `apoio156n5` answers only for n.º 5.
* Art. 156 n.º 2 e) ii): a fall of 40 % needs billing in the reference period; with none there is
  no fall.
* Art. 160 n.º 2: the income of the two months is added. The other reading: their monthly mean,
  which is what compares with a monthly per-capita income.
* Art. 156 n.º 9 floor is applied on top of the amount of n.os 3 to 8 (`apoioComPiso156`): "tem um limite mínimo" for
  "o apoio previsto no presente artigo", i.e. every case.
* Art. 171 n.º 3 (compensation between the n.º 2 caps when authorised) is a joint ceiling equal to the sum of the four.
* Art. 173: n.os 2, 3, 8, 9 are "em acréscimo ao limite fixado no n.º 1", n.º 4 is "no âmbito do limite fixado no n.º 1";
  n.os 10 and 11 say nothing on the n.º 1 limit and are modelled as separate ceilings.
* Art. 177/183: the 1 000 000 000 € of art. 183 n.º 4 is a separate ceiling for the borrowing needed by the n.º 3
  operations; the IHRU borrowing of art. 178 counts inside the 19 900 000 000 € (art. 178 n.º 2).
* Art. 179 n.º 1 a): "limites ... estabelecido nos termos dos artigos 177.º e 183.º" is read to include the advance
  financing that art. 177 n.º 4 lets add to the limit (input, may be 0).
* Year-on-year (block-1 comparison): the Lei 2/2020 (OE 2020) counterparts were read from the DB and are defined locally:
  leasing 101 668 000 € → 32 669 000 € (`locacao_2021_menor`), net borrowing 20 000 000 000 € → 19 900 000 000 €
  (`endividamento_2021_menor`), floating debt unchanged at 25 000 000 000 € (`divida_flutuante_igual`), State guarantees
  (n.º 1) 4 000 000 000 € → 5 000 000 000 €, other public persons 14 000 000 000 € → 6 000 000 000 €, IGFSS unchanged at
  48 500 000 € (`garantias_2020_2021`).

## Notes (not findings)
* Art. 157 cites "Decreto-Lei n.º 220/2006, de 6 de novembro", while arts. 155 and 156 of the same law cite it as "de 3
  de novembro": a drafting slip in the date that does not change which act is meant.
* Art. 156 n.º 8 inverts the ordering at 1,5 IAS: a base just under 1,5 IAS receives the full base, a base of 1,5 IAS or
  more receives two thirds of it, so every base in [1,5 IAS, 2,25 IAS) receives less than a base just under 1,5 IAS
  (`n8_inversao`). This is a designed step, recorded as a property, not a finding.
* Art. 156 n.º 9 also has a step at 0,5 IAS: a loss just under 0,5 IAS has a floor of 50 €, a loss of 0,5 IAS has a
  floor of 0,25 IAS (`n9_degrau`), larger than 50 € whenever IAS > 200 €.
* Arts. 174 and 175 differ by one day in both deadlines (15/22 vs 14/21 February 2022) (`saldos_174_175_diferem`).

## Findings
* Art. 156 n.º 9 vs n.º 4: depends on the reading. N.º 9 gives the support a «limite mínimo de
  50 (euro)»; n.º 4 says «não podendo, em nenhum dos casos, o valor do apoio ser superior ao
  rendimento relevante médio mensal de 2019». For a self-employed worker whose 2019 average relevant
  income is below 50 € (and whose loss is under 0,5 IAS) the floor is above that income
  (`piso_excede_teto_n4`), and the act does not say which number yields:
  - the cap of n.º 4 is absolute: the two numbers contradict each other;
  - n.º 9 is a floor applied after n.os 3 to 8 (the choice of `apoioComPiso156`): the worker gets
    50 € and there is no contradiction.
  The support ended by February 2022 (n.º 12; DL 104/2021 art. 12).

## Left out
Art. 148 n.os 1, 3 (transfers to FEFSS, public-procurement principles); art. 151 n.os 1, 4 to 7 (lists, information
exchange, concerted positions); art. 156 n.os 1, 10, 11, 16 to 18 (purpose, means-test method of DL 220/2006, duties,
abono supplement, financing, regulation); art. 158 n.º 4 (definition by reference); art. 160 n.º 3 (means of proof);
art. 171 n.os 5, 8, 9, 12; art. 172 n.os 2, 6, 7, 9, 10, and the third sanction of n.º 8 c) (no
use of the temporary increase of available funds: no limit or condition of its own); art. 173 n.º 7;
art. 177 n.os 2, 3 (definition of the aggregate, an input); art. 180 n.º 2 (definition of exposure,
an input); art. 183 n.os 1 to 3 (types of operations).
-/

namespace Law.Acts.Lei_75_B_2020.P045

open Law
open Law.Prazos (addMonths passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Source: Lei 75-B/2020 [decreto] art. 445 (vigor 1900-01-01). Entry into force on 1 January 2021. -/
def entradaEmVigor : Date := ⟨2021, 1, 1⟩

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## Art. 146 -/

/-- A credit held by a social-security institution. -/
structure Credito146 where
  careceJustificacao : Bool
  insuficientementeDocumentado : Bool
  /-- Unrecoverable because the debtor has no attachable assets. -/
  semBensPenhoraveis : Bool
  /-- Debt for contributions, benefits or rents. -/
  contribuicoesPrestacoesRendas : Bool
  montante : Cents
  antiguidadeAnos : Nat

/-- Source: Lei 75-B/2020 [decreto] art. 146 (vigor 1900-01-01). The credit may be annulled if unjustified, insufficiently
documented, unrecoverable for lack of attachable assets, or, for contributions/benefits/rents, if 20 or more years old or
under 50 € and 10 or more years old. -/
def anulavel146 (c : Credito146) : Bool :=
  c.careceJustificacao || c.insuficientementeDocumentado || c.semBensPenhoraveis ||
  (c.contribuicoesPrestacoesRendas &&
    (decide (20 ≤ c.antiguidadeAnos) ||
      (decide (c.montante < 50 * euro) && decide (10 ≤ c.antiguidadeAnos))))

/-- The 50 € branch only matters for debts aged 10 to 19 years: from 20 years the amount is irrelevant. -/
theorem anulavel146_montante_irrelevante_20 (c : Credito146) (h : 20 ≤ c.antiguidadeAnos)
    (hc : c.contribuicoesPrestacoesRendas = true) : anulavel146 c = true := by
  simp [anulavel146, hc, h]

/-- Under 10 years, a contributions debt with no other ground is never annulled, however small. -/
theorem anulavel146_menos10 (c : Credito146) (h : c.antiguidadeAnos < 10)
    (h1 : c.careceJustificacao = false) (h2 : c.insuficientementeDocumentado = false)
    (h3 : c.semBensPenhoraveis = false) : anulavel146 c = false := by
  have a : ¬ (20 ≤ c.antiguidadeAnos) := by omega
  have b : ¬ (10 ≤ c.antiguidadeAnos) := by omega
  simp [anulavel146, h1, h2, h3, a, b]

/-! ## Art. 148 -/

/-- Source: Lei 75-B/2020 [decreto] art. 148 n.º 2 (vigor 1900-01-01). The FEFSS participation in the FNRE may not exceed
a global investment of 50 000 000 €. -/
def participacaoFNRELicita148 (investimento : Cents) : Bool :=
  decide (investimento ≤ 50000000 * euro)

/-- Source: Lei 75-B/2020 [decreto] art. 148 n.º 4 (vigor 1900-01-01). The State-property onerosity rules (Portaria
278/2012) apply to an IGFSS building used by another public entity without a lease, until a lease is signed. -/
def aplicaOnerosidade148 (ocupadoPorEntidadePublica temContratoArrendamento : Bool) : Bool :=
  ocupadoPorEntidadePublica && !temContratoArrendamento

/-- Source: Lei 75-B/2020 [decreto] art. 148 n.º 5 (vigor 1900-01-01). Unpaid 2019 onerosity consideration for IGFSS
buildings may be paid without late-payment interest if paid by 30 June 2021; otherwise interest is due. -/
def jurosMoraDevidos148 (anoContrapartida : Nat) (pagamento : Date) : Bool :=
  !(anoContrapartida == 2019 && decide (pagamento ≤ passaFim ⟨2021, 6, 30⟩))

/-! ## Art. 151 -/

/-- Source: Lei 75-B/2020 [decreto] art. 151 n.º 2 (vigor 1900-01-01). Social security and CGA send AT the benefits paid in
the previous year by the end of February of year `ano`. -/
def prazoEnvioPrestacoes151 (ano : Nat) : Date := passaFim (fimDoMes ano 2)

/-- Source: Lei 75-B/2020 [decreto] art. 151 n.º 3 (vigor 1900-01-01). AT sends the IRS income data within 60 days after
the IRS filing deadline (an input). -/
def prazoEnvioIRS151 (prazoEntregaDeclaracao : Date) : Date :=
  passaFim (Date.addDays prazoEntregaDeclaracao 60)

/-- Source: Lei 75-B/2020 [decreto] art. 151 n.º 3 (vigor 1900-01-01). After any alteration, AT sends it by the end of the
second month following the alteration. -/
def prazoEnvioAlteracao151 (alteracao : Date) : Date :=
  let t := addMonths ⟨alteracao.y, alteracao.m, 1⟩ 2
  passaFim (fimDoMes t.y t.m)

example : prazoEnvioPrestacoes151 2024 = ⟨2024, 2, 29⟩ := by decide +kernel
example : prazoEnvioAlteracao151 ⟨2021, 11, 15⟩ = ⟨2022, 1, 31⟩ := by decide +kernel

/-- 28 February and 29 August 2021 are Sundays. -/
example : prazoEnvioPrestacoes151 2021 = ⟨2021, 3, 1⟩ ∧
    prazoEnvioIRS151 ⟨2021, 6, 30⟩ = ⟨2021, 8, 30⟩ := by
  decide +kernel

/-! ## Art. 154 -/

/-- Source: Lei 75-B/2020 [decreto] art. 154 (vigor 1900-01-01). A grant period of unemployment benefit ending in 2021 is
extended by six months; periods ending in other years are unchanged. -/
def fimConcessao154 (fim : Date) : Date :=
  if fim.y = 2021 then addMonths fim 6 else fim

/-- Cliff at the turn of the year: a period ending on 31 December 2020 is not extended, one ending a day later runs to
1 July 2021. -/
theorem prorrogacao154_degrau :
    fimConcessao154 ⟨2020, 12, 31⟩ = ⟨2020, 12, 31⟩ ∧
    fimConcessao154 ⟨2021, 1, 1⟩ = ⟨2021, 7, 1⟩ ∧
    fimConcessao154 ⟨2021, 12, 31⟩ = ⟨2022, 6, 30⟩ := by decide

/-! ## Art. 155 -/

/-- Source: Lei 75-B/2020 [decreto] art. 155 (vigor 1900-01-01). If the reference pay was at least the minimum wage, the
benefit is raised to at least 1,15 IAS, within the DL 220/2006 maximum (`limiteMaximo`). Result in hundredths of a
cent (exact). -/
def subsidioMajorado155 (remuneracaoBase salarioMinimo ias calculado limiteMaximo : Cents) : Int :=
  if salarioMinimo ≤ remuneracaoBase then
    min (100 * limiteMaximo) (max (100 * calculado) (115 * ias))
  else 100 * calculado

/-- The raise never lowers a benefit that is within the maximum. -/
theorem majoracao155_nao_reduz (b s i c l : Int) (h : c ≤ l) :
    100 * c ≤ subsidioMajorado155 b s i c l := by
  unfold subsidioMajorado155
  simp only [Cents] at *
  split <;> omega

/-! ## Art. 156 -/

/-- The groups of art. 156 n.º 2. -/
inductive Alinea156 where
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 2 a) (vigor 1900-01-01). Covered if the unemployment protection ends after
the entry into force of the law. -/
def elegivel156a (fimProtecao : Date) : Bool := decide (entradaEmVigor < fimProtecao)

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 2 b) (vigor 1900-01-01). Involuntary unemployment without access to the
benefit, with at least three months of contributions in the previous 12 months. -/
def elegivel156b (involuntario semAcessoPrestacao : Bool) (mesesContribuicao12 : Nat) : Bool :=
  involuntario && semAcessoPrestacao && decide (3 ≤ mesesContribuicao12)

/-- "Quebra superior a 40 %" of `atual` against `referencia`, exact. -/
def quebraSuperior40 (referencia atual : Cents) : Bool :=
  decide (40 * referencia < 100 * (referencia - atual))

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 2 c) (vigor 1900-01-01). At least three months of contributions in the
12 months before the request and a fall above 40 % of average relevant income against 2019, both for March-December 2020
and for the last quarterly declaration. -/
def elegivel156c (mesesContribuicao12 : Nat) (rendimento2019 rendimentoMarDez2020 rendimentoUltimaTrimestral : Cents) :
    Bool :=
  decide (3 ≤ mesesContribuicao12) && quebraSuperior40 rendimento2019 rendimentoMarDez2020 &&
    quebraSuperior40 rendimento2019 rendimentoUltimaTrimestral

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 2 d) (vigor 1900-01-01). No access to any protection, not in a) to c),
and registered as self-employed during the support and the 30 following months. -/
def elegivel156d (semProtecao naoAbrangidoAC vinculaIndependente : Bool) (mesesVinculacaoApos : Nat) : Bool :=
  semProtecao && naoAbrangidoAC && vinculaIndependente && decide (30 ≤ mesesVinculacaoApos)

/-- Managers of micro/small firms and equivalent, exclusively covered as such, with three
consecutive or six interpolated months of contributions in the previous 12 months, and either a
proven total stop or (with own declaration and accountant's certificate) a turnover fall of at
least 40 % against the chosen reference, which must be above zero.

Source: Lei 75-B/2020 [decreto] art. 156 n.º 2 e) (vigor 1900-01-01). -/
def elegivel156e (exclusivamenteAbrangido : Bool) (mesesSeguidos mesesInterpolados : Nat)
    (paragemTotal declaracaoECertidao : Bool) (faturacaoReferencia faturacao30Dias : Cents) : Bool :=
  exclusivamenteAbrangido && (decide (3 ≤ mesesSeguidos) || decide (6 ≤ mesesInterpolados)) &&
    (paragemTotal ||
      (declaracaoECertidao && decide (0 < faturacaoReferencia) &&
        decide (40 * faturacaoReferencia ≤ 100 * (faturacaoReferencia - faturacao30Dias))))

/-- The reference monthly value of n.os 3 to 5: 501,16 €. -/
def valorReferencia156 : Cents := 50116

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 3 (vigor 1900-01-01). Employees (and n.º 7 for d) as employees): the
difference between 501,16 € and the monthly income per equivalent adult, not above the net reference pay. -/
def apoio156n3 (rendimentoAdultoEquivalente rendimentoLiquidoReferencia : Cents) : Cents :=
  max 0 (min (valorReferencia156 - rendimentoAdultoEquivalente) rendimentoLiquidoReferencia)

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 4, n.º 7 (vigor 1900-01-01). Self-employed of b): the fall in average
relevant income (2019 vs last quarterly declaration); of c) (and d) as self-employed): 2/3 of it, rounded down to the
cent; capped at 501,16 € and at the 2019 average relevant income. -/
def apoio156n4 (doisTercos : Bool) (rendimento2019 rendimentoUltimaTrimestral : Cents) : Cents :=
  let quebra := max 0 (rendimento2019 - rendimentoUltimaTrimestral)
  let v := if doisTercos then 2 * quebra / 3 else quebra
  min (min v valorReferencia156) rendimento2019

/-- Group a) and workers whose activity was closed by government order: in the first 6 months,
without means test, the unemployment benefit received or due, up to 501,16 €; a) workers may
instead ask for a six-month extension. `none` after the 6th month says only that n.º 5 no longer
applies: the support goes on, with the means test, up to the maximum of n.º 12 (12 months for a)).

Source: Lei 75-B/2020 [decreto] art. 156 n.º 5, n.º 6 (vigor 1900-01-01). -/
def apoio156n5 (mesDoApoio : Nat) (subsidio : Cents) : Option Cents :=
  if 1 ≤ mesDoApoio ∧ mesDoApoio ≤ 6 then some (min subsidio valorReferencia156) else none

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 8 (vigor 1900-01-01). Group e): the registered contribution base if
below 1,5 IAS, otherwise 2/3 of it (rounded down to the cent), capped by the value of art. 305 n.º 3 of the Labour Code
(`teto305`). -/
def apoio156n8 (ias teto305 base : Cents) : Cents :=
  min teto305 (if 2 * base < 3 * ias then base else 2 * base / 3)

/-- Floor: 0,5 IAS if the loss of work income exceeds 1 IAS; 50 % of the loss if it is between 0,5
and 1 IAS; 50 € otherwise. Halves are rounded up to the cent: a minimum rounded down would fall
below that of the law.

Source: Lei 75-B/2020 [decreto] art. 156 n.º 9 (vigor 1900-01-01). -/
def piso156 (ias perda : Cents) : Cents :=
  if ias < perda then (ias + 1) / 2
  else if ias ≤ 2 * perda then (perda + 1) / 2
  else 50 * euro

/-- IAS of 438,81 € and a loss of 500 €: half the IAS is 219,405 €, and the floor 219,41 €. -/
example : piso156 43881 50000 = 21941 := by decide

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 9 (vigor 1900-01-01). The amount of n.os 3 to 8 lifted to the floor. -/
def apoioComPiso156 (ias perda montante : Cents) : Cents := max montante (piso156 ias perda)

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 12, n.º 13 (vigor 1900-01-01). Maximum months of support: 12 for a) and b),
6 (consecutive or not) for the others; the n.º 8 support (group e) lasts one month, renewable up to six. -/
def duracaoMaxima156 : Alinea156 → Nat
  | .a | .b => 12
  | _ => 6

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 12 (vigor 1900-01-01). The support is paid until December 2021. -/
def pagavel156 (mes : Date) : Bool := decide (mes ≤ fimDoMes 2021 12)

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 14 (vigor 1900-01-01). Not cumulable with other unemployment, cessation or
reduction benefits or with retributive compensation for suspension. -/
def acumulavel156 (recebeOutraPrestacaoDesemprego recebeCompensacaoSuspensao : Bool) : Bool :=
  !recebeOutraPrestacaoDesemprego && !recebeCompensacaoSuspensao

/-- Source: Lei 75-B/2020 [decreto] art. 156 n.º 15 (vigor 1900-01-01). Group a) workers on social unemployment benefit get
an extraordinary complement equal to the difference to the support they would be entitled to. -/
def complemento156 (subsidioSocial apoioDevido : Cents) : Cents := max 0 (apoioDevido - subsidioSocial)

/-- Finding that depends on the reading. For a self-employed worker with 2019 average income under
50 € and a loss under 0,5 IAS, the amount of n.º 4 respects its cap, but with the 50 € floor of
n.º 9 applied on top the support exceeds the 2019 income. The two numbers contradict each other only
if the cap is absolute. -/
theorem piso_excede_teto_n4 (ias r2019 rUlt : Int) (dois : Bool)
    (hi : 0 ≤ ias) (hr : r2019 < 50 * euro) (hp : 2 * (r2019 - rUlt) < ias) (hu : 0 ≤ rUlt) :
    apoio156n4 dois r2019 rUlt ≤ r2019 ∧
    r2019 < apoioComPiso156 ias (r2019 - rUlt) (apoio156n4 dois r2019 rUlt) := by
  unfold apoio156n4 apoioComPiso156 piso156 euro valorReferencia156 at *
  simp only [Cents] at *
  constructor
  · cases dois <;> simp <;> omega
  · have h1 : ¬ ias < r2019 - rUlt := by omega
    have h2 : ¬ ias ≤ 2 * (r2019 - rUlt) := by omega
    simp only [h1, h2, if_false]
    omega

/-- n.º 8 inverts the ordering at 1,5 IAS: any base `b'` of at least 1,5 IAS with `2 b' < 3 b` gets less than a base `b`
just under 1,5 IAS (within the cap). -/
theorem n8_inversao (ias teto b b' : Int) (hb : 2 * b < 3 * ias) (hb' : 3 * ias ≤ 2 * b')
    (hlt : 2 * b' < 3 * b) (ht : b ≤ teto) :
    apoio156n8 ias teto b' < apoio156n8 ias teto b := by
  unfold apoio156n8
  simp only [Cents] at *
  have h1 : ¬ 2 * b' < 3 * ias := by omega
  simp only [hb, h1, if_true, if_false]
  omega

/-- n.º 9 step at 0,5 IAS: just under it the floor is 50 €, at it the floor is 0,25 IAS. -/
theorem n9_degrau (k : Int) (hk : 0 < k) :
    piso156 (4 * k) (2 * k - 1) = 50 * euro ∧ piso156 (4 * k) (2 * k) = k := by
  unfold piso156 euro
  simp only [Cents] at *
  constructor
  · have h1 : ¬ 4 * k < 2 * k - 1 := by omega
    have h2 : ¬ 4 * k ≤ 2 * (2 * k - 1) := by omega
    simp only [h1, h2, if_false]
  · have h1 : ¬ 4 * k < 2 * k := by omega
    have h2 : 4 * k ≤ 2 * (2 * k) := by omega
    simp only [h1, h2, if_false, if_true]
    omega

/-- The n.º 13 duration of the group e) support coincides with the n.º 12 maximum for "os restantes". -/
theorem duracao156_e : duracaoMaxima156 .e = 6 := rfl

/-! ## Art. 157 -/

/-- Source: Lei 75-B/2020 [decreto] art. 157 (vigor 1900-01-01). In 2021, the months of contingency state or higher between
March 2020 and the month of the request are not counted for the early-pension reduction factor, up to 12. Returns the
months of anticipation that still count. -/
def mesesContados157 (anoRequerimento mesesAntecipacao mesesContingencia : Nat) : Nat :=
  if anoRequerimento = 2021 then mesesAntecipacao - min mesesContingencia 12 else mesesAntecipacao

/-- At most 12 months are discounted, and none outside 2021. -/
theorem desconto157_limitado (a m c : Nat) :
    m - 12 ≤ mesesContados157 a m c ∧ (a ≠ 2021 → mesesContados157 a m c = m) := by
  unfold mesesContados157
  constructor
  · split <;> omega
  · intro h; simp [h]

/-! ## Art. 158 -/

/-- Source: Lei 75-B/2020 [decreto] art. 158 n.º 1, n.º 2, n.º 5 (vigor 1900-01-01). On request and proof, the daily
unemployment / cessation benefit is raised by 25 % (for each spouse) when both spouses or partners hold it and have
dependent children, or when the single parent of a single-parent household holds it. Hundredths of a cent, exact. -/
def diarioMajorado158 (diario : Cents) (ambosTitularesComFilhos monoparentalTitular requeridoEProvado : Bool) : Int :=
  if requeridoEProvado && (ambosTitularesComFilhos || monoparentalTitular) then 125 * diario else 100 * diario

/-- Source: Lei 75-B/2020 [decreto] art. 158 n.º 3 (vigor 1900-01-01). When one spouse stops holding the benefit, the
other keeps the supplement if the first moved to subsequent social unemployment benefit or stays unemployed without
any benefit. -/
def mantemMajoracao158 (outroSubsidioSocialSubsequente outroDesempregadoSemPrestacao : Bool) : Bool :=
  outroSubsidioSocialSubsequente || outroDesempregadoSemPrestacao

/-- Source: Lei 75-B/2020 [decreto] art. 158 n.º 6 (vigor 1900-01-01). Applies to those receiving the benefit at entry into
force, with a request pending then, or requesting it while the law is in force. -/
def abrangido158 (recebiaEmVigor pendenteEmVigor requerEnquantoVigora : Bool) : Bool :=
  recebiaEmVigor || pendenteEmVigor || requerEnquantoVigora

/-! ## Art. 160 -/

/-- Source: Lei 75-B/2020 [decreto] art. 160 n.º 1, n.º 4 (vigor 1900-01-01). On the user's request, a childcare institution
revises the family contribution when its activity is suspended or reduced, or when, staying open, the child must remain
at home on health-authority recommendation. -/
def revisaoDevida160 (requerimento atividadeSuspensaOuReduzida criancaEmCasaPorRecomendacao : Bool) : Bool :=
  requerimento && (atividadeSuspensaOuReduzida || criancaEmCasaPorRecomendacao)

/-- The per-capita income of the revision uses the household income of the last two months, here
their sum. The other reading is their monthly mean, to compare with a monthly per-capita income.

Source: Lei 75-B/2020 [decreto] art. 160 n.º 2 (vigor 1900-01-01). -/
def rendimentoRevisao160 (mesAnterior mesPenultimo : Cents) : Cents := mesAnterior + mesPenultimo

/-! ## Art. 170 -/

/-- Source: Lei 75-B/2020 [decreto] art. 170 (vigor 1900-01-01). Leasing instalments for public investment: ceiling of
32 669 000 €. -/
def tetoLocacao2021 : Cents := 32669000 * euro

/-- Source: Lei 75-B/2020 [decreto] art. 170 (vigor 1900-01-01). Charges within the ceiling are authorised. -/
def locacaoLicita170 (encargos : Cents) : Bool := decide (encargos ≤ tetoLocacao2021)

/-- Source: Lei 2/2020 [decreto] art. 158 (vigor 1900-01-01). OE 2020 leasing ceiling: 101 668 000 €. -/
def tetoLocacao2020 : Cents := 101668000 * euro

/-- The 2021 leasing ceiling is lower than 2020's by 68 999 000 €. -/
theorem locacao_2021_menor : tetoLocacao2020 - tetoLocacao2021 = 68999000 * euro := by decide

/-! ## Art. 171 -/

/-- Outstanding advances by fund group (n.º 2 a) to d)), including those not regularised until 2020 (n.º 4). -/
structure Antecipacoes171 where
  feder : Cents
  feoga : Cents
  famiFsi : Cents
  nextGen : Cents

/-- Source: Lei 75-B/2020 [decreto] art. 171 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Caps at each moment: 2 000 000 000 €,
550 000 000 €, 35 000 000 €, 1 200 000 000 €; with ministerial authorisation of compensation, a joint cap of their sum. -/
def antecipacoesLicitas171 (a : Antecipacoes171) (compensacaoAutorizada : Bool) : Bool :=
  if compensacaoAutorizada then
    decide (a.feder + a.feoga + a.famiFsi + a.nextGen ≤ (2000000000 + 550000000 + 35000000 + 1200000000) * euro)
  else
    decide (a.feder ≤ 2000000000 * euro) && decide (a.feoga ≤ 550000000 * euro) &&
      decide (a.famiFsi ≤ 35000000 * euro) && decide (a.nextGen ≤ 1200000000 * euro)

/-- Source: Lei 75-B/2020 [decreto] art. 171 n.º 1, n.º 7 (vigor 1900-01-01). Regularisation of the treasury operations and
of the FSE advances by the end of the 2022 budget year. -/
def prazoRegularizacao171 : Date := ⟨2022, 12, 31⟩

/-- Source: Lei 75-B/2020 [decreto] art. 171 n.º 6 (vigor 1900-01-01). FSE advances from social-security funds, counted
since 2007, may not exceed 2 000 000 € at any moment. -/
def antecipacaoFSELicita171 (acumuladoDesde2007 : Cents) : Bool :=
  decide (acumuladoDesde2007 ≤ 2000000 * euro)

/-- Source: Lei 75-B/2020 [decreto] art. 171 n.º 10, n.º 11 (vigor 1900-01-01). IFAP public-storage purchases up to
15 000 000 €; regularised by the end of the economic year if advanced under this law, by end 2022 if on EU funds. -/
def ifap171 (montante : Cents) (porContaFundosEuropeus : Bool) (anoEconomico : Nat) : Bool × Date :=
  (decide (montante ≤ 15000000 * euro),
    if porContaFundosEuropeus then ⟨2022, 12, 31⟩ else ⟨anoEconomico, 12, 31⟩)

/-- Compensation only helps: within the separate caps implies within the joint cap. -/
theorem compensacao171_alarga (a : Antecipacoes171) (h : antecipacoesLicitas171 a false = true) :
    antecipacoesLicitas171 a true = true := by
  simp [antecipacoesLicitas171, euro] at *
  simp only [Cents] at *
  omega

/-! ## Art. 172 -/

/-- Entity types of art. 172. -/
inductive Entidade172 where
  | servicoIntegradoOuSFA
  | igfss
  | excecionadoPorLei
  | ensinoSuperior
  | empresaPublicaNaoFinanceira
  | outra
  deriving DecidableEq

/-- Source: Lei 75-B/2020 [decreto] art. 172 n.º 1, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Bound by treasury unity: the
integrated services and autonomous funds, higher-education institutions and non-financial public enterprises, except
IGFSS, bodies excepted by law, and those dispensed by the Government. -/
def sujeitoUnidade172 (e : Entidade172) (dispensado : Bool) : Bool :=
  !dispensado &&
  match e with
  | .servicoIntegradoOuSFA | .ensinoSuperior | .empresaPublicaNaoFinanceira => true
  | _ => false

/-- Source: Lei 75-B/2020 [decreto] art. 172 n.º 8 a), b) (vigor 1900-01-01). Sanctions on non-compliance: additional
cativação of up to 5 % of the goods-and-services appropriation, and retention of up to one twelfth of the appropriation
or transfer (staff costs excluded). The sanction of c) has no limit to check. -/
def sancoesLicitas172 (cativacao dotacaoBensServicos retencao dotacaoSemPessoal : Cents) : Bool :=
  decide (100 * cativacao ≤ 5 * dotacaoBensServicos) && decide (12 * retencao ≤ dotacaoSemPessoal)

/-- Source: Lei 75-B/2020 [decreto] art. 172 n.º 8 b) (vigor 1900-01-01). The retention starts in the second month after
DGO verifies the non-compliance (returned as the first day of that month). -/
def inicioRetencao172 (verificacao : Date) : Date := addMonths ⟨verificacao.y, verificacao.m, 1⟩ 2

/-! ## Art. 173 -/

/-- Guarantees granted in the year (net annual flows), by paragraph. -/
structure Garantias173 where
  /-- n.º 1, including the n.º 4 guarantees to EU-funded financing. -/
  estadoGeral : Cents
  exportacao : Cents
  contragarantia : Cents
  outrasPessoasPublicas : Cents
  igfss : Cents
  bancoAfricano : Cents
  sofid : Cents
  madeiraHospital : Cents

/-- Source: Lei 75-B/2020 [decreto] art. 173 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 6, n.º 9, n.º 10, n.º 11 (vigor 1900-01-01).
Separate ceilings: 5 000 000 000 € (n.º 1, n.º 4 inside), 2 000 000 000 € export, 1 350 000 000 € counter-guarantee fund,
6 000 000 000 € other public persons, 48 500 000 € IGFSS, 400 000 000 € African Development Bank, 15 000 000 € SOFID,
158 700 000 € Madeira hospital. -/
def garantiasLicitas173 (g : Garantias173) : Bool :=
  decide (g.estadoGeral ≤ 5000000000 * euro) && decide (g.exportacao ≤ 2000000000 * euro) &&
  decide (g.contragarantia ≤ 1350000000 * euro) && decide (g.outrasPessoasPublicas ≤ 6000000000 * euro) &&
  decide (g.igfss ≤ 48500000 * euro) && decide (g.bancoAfricano ≤ 400000000 * euro) &&
  decide (g.sofid ≤ 15000000 * euro) && decide (g.madeiraHospital ≤ 158700000 * euro)

/-- Source: Lei 75-B/2020 [decreto] art. 173 n.º 8 (vigor 1900-01-01). Guarantees to each autonomous region's refinancing,
up to 7 % of that region's total 2019 debt, on top of the n.º 1 limit. -/
def garantiaRegiaoLicita173 (garantia dividaTotal2019 : Cents) : Bool :=
  decide (100 * garantia ≤ 7 * dividaTotal2019)

/-- Source: Lei 2/2020 [decreto] art. 161 n.º 1, n.º 4, n.º 5 (vigor 2020-07-25). OE 2020 ceilings: State guarantees
4 000 000 000 €, other public persons 14 000 000 000 €, IGFSS 48 500 000 €. -/
def garantias2020 : Cents × Cents × Cents := (4000000000 * euro, 14000000000 * euro, 48500000 * euro)

/-- 2020 → 2021: State ceiling up by 1 000 000 000 €, other public persons down by 8 000 000 000 €, IGFSS unchanged. -/
theorem garantias_2020_2021 :
    5000000000 * euro - garantias2020.1 = 1000000000 * euro ∧
    garantias2020.2.1 - 6000000000 * euro = 8000000000 * euro ∧
    garantias2020.2.2 = 48500000 * euro := by decide

/-! ## Arts. 174 and 175 -/

/-- Source: Lei 75-B/2020 [decreto] art. 174 n.º 1, n.º 2 (vigor 1900-01-01). Chapter 60 balances may pay expenses payable
by 15 February 2022 for obligations constituted by 31 December 2021 whose amount was then known or estimable; the special
account closes by 22 February 2022. -/
def utilizavel174 (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ passaFim ⟨2022, 2, 15⟩) && decide (constituicao ≤ ⟨2021, 12, 31⟩) &&
    quantiaConhecida

/-- Source: Lei 75-B/2020 [decreto] art. 174 n.º 2 (vigor 1900-01-01). Closing date of the chapter 60 special account. -/
def encerramento174 : Date := passaFim ⟨2022, 2, 22⟩

/-- Source: Lei 75-B/2020 [decreto] art. 175 n.º 1, n.º 2 (vigor 1900-01-01). Chapter 70 balances (current transfers): same
rule with payment by 14 February 2022; the special account closes by 21 February 2022. -/
def utilizavel175 (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ passaFim ⟨2022, 2, 14⟩) && decide (constituicao ≤ ⟨2021, 12, 31⟩) &&
    quantiaConhecida

/-- Source: Lei 75-B/2020 [decreto] art. 175 n.º 2 (vigor 1900-01-01). Closing date of the chapter 70 special account. -/
def encerramento175 : Date := passaFim ⟨2022, 2, 21⟩

/-- Arts. 174 and 175 differ by one day: a payment on 15 February 2022 is covered for chapter 60 only; both leave seven
days between the payment deadline and the account closing. -/
theorem saldos_174_175_diferem :
    utilizavel174 ⟨2022, 2, 15⟩ ⟨2021, 12, 31⟩ true = true ∧
    utilizavel175 ⟨2022, 2, 15⟩ ⟨2021, 12, 31⟩ true = false ∧
    Date.addDays ⟨2022, 2, 15⟩ 7 = encerramento174 ∧ Date.addDays ⟨2022, 2, 14⟩ 7 = encerramento175 := by
  decide +kernel

/-! ## Arts. 177, 178, 179, 183 -/

/-- Source: Lei 75-B/2020 [decreto] art. 177 n.º 1 (vigor 1900-01-01). Net direct borrowing ceiling: 19 900 000 000 €. -/
def limite177 : Cents := 19900000000 * euro

/-- Source: Lei 75-B/2020 [decreto] art. 183 n.º 4 (vigor 1900-01-01). Extra net borrowing for the n.º 3 debt-management
operations: 1 000 000 000 €, on top of the art. 177 n.º 1 limit. -/
def limite183 : Cents := 1000000000 * euro

/-- Source: Lei 75-B/2020 [decreto] art. 177 n.º 1, n.º 4 (vigor 1900-01-01); Lei 75-B/2020 [decreto] art. 178 n.º 1, n.º 2
(vigor 1900-01-01); Lei 75-B/2020 [decreto] art. 183 n.º 4 (vigor 1900-01-01). Lawful net borrowing: IHRU loans up to
50 000 000 € counted inside the 177 limit, which may be raised by the advance financing allowed by law; the 183 n.º 3
operations within their own 1 000 000 000 €. -/
def endividamentoLicito (geral ihru gestao183 antecipacao : Cents) : Bool :=
  decide (ihru ≤ 50000000 * euro) && decide (geral + ihru ≤ limite177 + antecipacao) &&
    decide (gestao183 ≤ limite183)

/-- Source: Lei 75-B/2020 [decreto] art. 178 n.º 3 (vigor 1900-01-01). Maximum capital-utilisation period of the IHRU loans:
five years. -/
def prazoUtilizacaoIHRU178 : Nat := 5

/-- Source: Lei 75-B/2020 [decreto] art. 179 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Gross issuance (net of gains and losses)
may not exceed the 177 and 183 limits (plus admitted advance financing), plus the year's amortisations other than FRDP
amortisations from privatisation receipts, plus other debt-reducing operations; maximum term 50 years. -/
def emissaoLicita179 (produto antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) (prazoAnos : Nat) :
    Bool :=
  decide (produto ≤ limite177 + limite183 + antecipacao + (amortizacoes - amortizacoesFRDP) + outrasReducoes) &&
    decide (prazoAnos ≤ 50)

/-- Source: Lei 2/2020 [decreto] art. 166 n.º 1 (vigor 2020-07-25). OE 2020 net borrowing ceiling: 20 000 000 000 €. -/
def limite2020_166 : Cents := 20000000000 * euro

/-- The 2021 net borrowing ceiling is 100 000 000 € below 2020's. -/
theorem endividamento_2021_menor : limite2020_166 - limite177 = 100000000 * euro := by decide

/-- With no amortisations or reductions, gross issuance is bounded by 20 900 000 000 € plus advance financing. -/
theorem emissao179_sem_amortizacoes (p a : Int) :
    emissaoLicita179 p a 0 0 0 10 = decide (p ≤ 20900000000 * euro + a) := by
  simp [emissaoLicita179, limite177, limite183, euro]

/-! ## Arts. 180 and 181 -/

/-- Source: Lei 75-B/2020 [decreto] art. 180 n.º 1 (vigor 1900-01-01). Unhedged currency exposure at most 15 % of the
direct public debt at every moment. -/
def exposicaoLicita180 (exposicao dividaDireta : Cents) : Bool :=
  decide (100 * exposicao ≤ 15 * dividaDireta)

/-- Source: Lei 75-B/2020 [decreto] art. 181 (vigor 1900-01-01). Floating debt outstanding at most 25 000 000 000 €. -/
def tetoDividaFlutuante181 : Cents := 25000000000 * euro

/-- Source: Lei 2/2020 [decreto] art. 172 (vigor 1900-01-01). OE 2020 floating-debt ceiling: 25 000 000 000 €. -/
def tetoDividaFlutuante2020 : Cents := 25000000000 * euro

/-- The floating-debt ceiling is unchanged from 2020. -/
theorem divida_flutuante_igual : tetoDividaFlutuante181 = tetoDividaFlutuante2020 := rfl

/-! ## Art. 185 -/

/-- Source: Lei 75-B/2020 [decreto] art. 185 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Credit line (up to 750 000 000 €,
created by the end of Q1 2021) for micro and small firms in business crisis that commit not to cut, for one year after
the financing, the jobs they had on 1 October 2020; repayment within 10 years with 18 months' capital grace. -/
def financiamentoLicito185 (microOuPequena emCrise compromissoEmprego : Bool) (prazoMeses carenciaMeses : Nat) : Bool :=
  microOuPequena && emCrise && compromissoEmprego && decide (prazoMeses ≤ 120) && carenciaMeses == 18

/-- Source: Lei 75-B/2020 [decreto] art. 185 n.º 1 (vigor 1900-01-01). Total endowment of the line within 750 000 000 €. -/
def dotacaoLicita185 (dotacao : Cents) : Bool := decide (dotacao ≤ 750000000 * euro)

/-- Source: Lei 75-B/2020 [decreto] art. 185 n.º 3 (vigor 1900-01-01). The job commitment is kept if headcount never falls
below the 1 October 2020 level during the year after the financing. -/
def compromissoCumprido185 (postos1Out2020 : Nat) (postosNoAno : List Nat) : Bool :=
  postosNoAno.all (fun p => decide (postos1Out2020 ≤ p))

/-- A lawful financing leaves at most 102 months of capital repayment after the grace period. -/
theorem amortizacao185 (m c : Nat) (a b d : Bool) (h : financiamentoLicito185 a b d m c = true) :
    m - c ≤ 102 := by
  simp [financiamentoLicito185] at h
  omega

end Law.Acts.Lei_75_B_2020.P045
