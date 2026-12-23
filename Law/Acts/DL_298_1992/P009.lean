import Law.Common
import Law.Prazos.Counting
import Law.Penal.Frames
import Law.Financeiro.RGICSF

/-!
# RGICSF (DL 298/1992): Resolution Fund, Deposit Guarantee Fund, branches of financial companies, sanctions

"FdR" is the Fundo de Resolução (título VIII-A), "FGD" the Fundo de Garantia de Depósitos (título IX). The statute
calls each of them "o Fundo" inside its own title (153.º-B n.º 1, 154.º n.º 1).

## Articles formalized
153-F to 153-I (resources and contributions of the FdR), 153-T and 172 (report and accounts), 155 (what is a deposit,
language), 156 (participants), 157 (information, mergers), 158 (management board), 160 to 162 (contributions, special
contributions and loans of the FGD), 165 (excluded deposits), 167-A (other schemes), 167-B (intervention in
resolution), 184 and 188 (branches of subsidiaries of credit institutions), 186 (opinion of the CMVM), 196 (prudential
supervision of financial companies), 200 (crime), 207 (injunctions), 215 (searches), 218 (witnesses and experts).

## Modelling choices and readings
* Money is in cents (`Nat`). Percentages are compared by cross-multiplication, so nothing is rounded.
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte».
  Periods in days are therefore calendar days, with the day of the event excluded; the «dias úteis»
  of 218 are the special rule and use the national calendar of `Law.Prazos`. Periods in months or
  years use `Law.Prazos.addMonths`.
* The end of a period for an act (153-G n.º 1, 156 n.º 8, 157 n.º 13, 160 n.º 1, 162 n.º 13, 186,
  196 n.º 2) moves from a Sunday or holiday to the next open day (`fimPrazo`, Código Civil 279 e)),
  for any calendar `C`. So do the last days fixed as a date: 31 March (153-T, 172) and the end of
  April (161 n.º 1, which n.º 8 calls the «prazo estabelecido no n.º 1»).
* The 15 days of 104 n.º 1 are counted as 15, because art. 12-A n.º 1 makes the periods of this
  act continuous, with no exception for this one. In the other reading, Código Civil 279 d)
  applies, «quinze dias» are two weeks, and the last day, before any move, is one day earlier.
* What is not a period for an act does not move: the six years in which the level of 153-F n.º 3 is
  to be reached, which guide the amounts that the Banco de Portugal fixes, the terms of 158 n.º 4,
  the suspensions of 180 days, the exemption of 162 n.º 6, the yearly form of 157 n.º 7, the periods
  counted back from an event (165 n.º 1 d), 167-A n.º 9) and the minimum notice of 157 n.º 12.
* Art. 12-A n.ºs 2 and 3 interrupt the periods «de 30 dias ou de um mês» for the exercise of powers
  of the Banco de Portugal. They do not reach the 30 days of 153-G, 156 n.º 8, 157 and 160, which
  are for the institutions.
* Judgments ("condições razoáveis", "comprometer a liquidez", "dúvidas fundadas", equivalence of a foreign scheme) are
  `Bool` inputs. "Pode" is encoded as what is open to the authority.
* 153-F n.º 2 and 153-H n.º 2 speak of "depósitos garantidos pelo Fundo" in the title on the FdR, which guarantees
  none; the limit of 166.º shows that the deposits guaranteed by the FGD are meant, and this is the reading used.
* 153-F n.º 3: the text does not say when the six years start; the start is a parameter.
* 153-F n.º 9: "salvo acordo em contrário" is applied to the common terms and to the proportional amounts.
* 153-H n.º 6 and 161 n.º 8: the 30 % is taken of the contribution of the institution concerned. n.º 7 / n.º 9: the
  text does not say whether the "recursos financeiros disponíveis" include the commitments themselves; see
  `compromissos_leituras`.
* 153-I n.º 2: "repartidas […] de acordo com o previsto nos n.os 2 e 3 do artigo anterior" is
  encoded as shares proportional to the base of 153-H n.º 2 times the risk factor of n.º 3, to
  within one cent.
* 153-I n.º 2: the triple is encoded for each institution and for the aggregate; see `triplo_individual_agregado`.
* 153-H n.º 3 and 161 n.º 2: the risk profile enters as a factor multiplying rate and base. The cycle is taken into
  account by the Banco de Portugal in fixing the rate. The concrete method is left by the law to the Banco de Portugal.
* 158 n.º 2: "maioria dos votos dos membros presentes" is read as more than half of the members present; a tie of votes
  for and against is broken by the president. Abstentions therefore count against approval unless the votes tie.
* 158 n.º 4: "renováveis até ao máximo de quatro mandatos" is four terms in all.
* 157 n.º 7: "pelo menos uma vez por ano" is read in two ways: at most twelve months between two
  deliveries (`fichaAnualConforme`) or one delivery in each calendar year (`fichaAnualPorAnoCivil`).
* 165 n.º 1 d) and 167-A n.º 9: the two-year and twelve-month windows are counted back from the
  event (`mesesAntes`) and include the day of the event.
* 167-B n.º 1: limit a) applies to the bail-in and b) to every other measure. A measure combining both is not modelled.
* 167-B n.º 4: "limite previsto no artigo 166.º" is the 100 000 € of n.º 1 or the regime of the whole article, which
  lifts the limit for the deposits of n.º 2; see `credito_transferencia_leituras`.
* 188 n.º 1 c) and 184 n.º 1 c): the 90 % is held by the parents together.
* 196 n.º 1: the ranges of articles include the lettered ones inside them (122-A). 196 n.º 2: the duty to communicate
  10 % concerns the companies named at the start of the paragraph.

## Findings
* 161 n.º 5 (`art161_nivel_do_outro_fundo`): the contribution rate of the FGD must allow reaching «o
  nível mínimo estabelecido no n.º 2 do artigo 153.º-F», which is the level of the Resolution Fund
  (1 %), the other fund. The FGD has its own level in 159.º n.º 2 (0,8 %), and 161 n.º 7 refers to
  that one. Depends on the reading. (A) 153.º-F is a slip for 159.º, since art. 161 is the FGD's and
  n.º 7 cites 159.º: the rate aims at 0,8 % and the reference is to the wrong fund. (B) Literal, and
  coherent: the rate has to allow reaching 1 %, above the 0,8 % that 159.º n.º 2 fixes as a «nível
  mínimo», which aiming higher does not violate, and no text contradicts it. The effect that a rate
  short of 1 % fails n.º 5 exists only in B.
* 153-F n.º 6 c) (`art153F_n6c_remissao`): borrowing from the mechanisms of other Member States
  requires that «Os meios de financiamento previstos no n.º 5» be out of reach, but n.º 5 («Os
  empréstimos previstos na alínea d) do n.º 1 não podem ser concedidos pelo Banco de Portugal»)
  provides no means of funding of its own, it only forbids loans from the Banco de Portugal. Depends
  on the reading. (A) The reference is one number off: the means are those of n.º 4 («empréstimos ou
  outras formas de apoio»); only if c) were read as having no content could the fund borrow abroad
  even when reasonable funding under n.º 4 is available. (B) n.º 5 points, through n.º 1 d), to the
  loans it mentions, which are means of funding: c) has content, gives the same result as n.º 4, and
  there is no defect. The empty reading of the theorem is a construct for comparison, which the text
  does not impose.
* 161 n.º 6 (`art161_n6_remissao`): the Banco de Portugal informs the European Banking Authority «do
  método fixado nos termos do disposto no número anterior», but the number before, n.º 5, fixes a
  rate and a minimum contribution. The method is the one of n.º 3, and n.º 4 says so: «O método
  fixado pelo Banco de Portugal ao abrigo do número anterior». The reference should be to n.º 3.
  Depends on reading «o método» of n.º 6 as the «método concreto de cálculo» of n.º 3, which n.º 4
  supports. If the rate and the minimum contribution of n.º 5 counted as a method, the reference
  would be right.

## Left out
153-F n.º 8 (terms to be agreed), 155 n.ºs 1 and 8 (object; website), 156 n.ºs 6 and 9, 157 n.ºs 9,
10 and 11, 158 n.ºs 1 and 5 (composition, guests), 161 n.º 4 and, but for the finding, n.ºs 3 and 6,
162 n.º 3 (portaria), n.º 14 (a portaria may require participants to provide guarantees for the
loans of n.ºs 1 and 2) and n.º 16 (no duty of the State), 167-A n.ºs 7, 8, 10, 11, 188 n.º 4
(further regime). 162 n.ºs 1 and 2 are missing from the DB text, which starts at n.º 3. 165 n.º 1 c)
still cites Lei 25/2008, revoked by Lei 83/2017; whether the holder was identified is an input here.
-/

namespace Law.Acts.DL_298_1992.P009

open Law.Prazos (addMonths addC Cal ccOpen mesesAntes pt roll)
open Law.Financeiro.RGICSF (nivelMinimoFGD gatilhoFGD limite166 garantido garantidoFGD Moldura moldura)

/-- End of a period for an act whose last day is `ultimo` (a day number): that day or, if it is a
Sunday or holiday, the next open day.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazo (C : Cal) (ultimo : Nat) : Nat := roll (ccOpen C) ultimo

/-- The same for a period whose last day is the date `ultimo`.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazoData (C : Cal) (ultimo : Date) : Date := Date.ofDays (fimPrazo C ultimo.toDays)

/-- `f` is within the period of `n` calendar days from `inicio`, for an act (the day of the event is
not counted).

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 b),
e) (vigor 1900-01-01). -/
def emDias (C : Cal) (inicio f : Date) (n : Nat) : Prop := f.toDays ≤ fimPrazo C (inicio.toDays + n)

instance (C : Cal) (a b : Date) (n : Nat) : Decidable (emDias C a b n) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-! ## Resolution Fund: resources (153-F) -/

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 1 (vigor 2020-01-01). The resources of the FdR. The special contributions
of 153.º-I, which fall under g), are kept apart because their use is restricted (153.º-I n.º 3). -/
inductive Recurso
  | contribuicaoSetorBancario | iniciais | periodicas | emprestimos | rendimentos | liberalidades
  | especiais | outras
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 2 (vigor 2020-01-01). Minimum level of the FdR: 1 % of the covered deposits
`dep` of all credit institutions authorised in Portugal, in units of 10⁻⁵ cent. -/
def nivelMinimoFdR (dep : Nat) : Nat := 1000 * dep

/-- Source: DL 298/1992 [corpo] art. 153-F n.ºs 2, 10 (vigor 2020-01-01). Whether the level is reached with resources `r`
and loans `emprestado` granted to other mechanisms, which may be counted towards it (`contar`). -/
def atingeNivelFdR (r emprestado dep : Nat) (contar : Bool) : Prop :=
  nivelMinimoFdR dep ≤ (r + if contar then emprestado else 0) * 100000

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 3 (vigor 2020-01-01). Trigger of replenishment: the level was once reached
and the resources are now below two thirds of it. -/
def gatilhoFdR (jaAtingido : Bool) (r dep : Nat) : Prop :=
  jaAtingido = true ∧ 3 * (r * 100000) < 2 * nivelMinimoFdR dep

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 3 (vigor 2020-01-01). After the trigger, the periodic contributions fixed by
the Banco de Portugal must bring the projected resources to the minimum level within six years of `inicio`. -/
def reposicaoConforme (jaAtingido : Bool) (r dep : Nat) (inicio : Date) (projecao : Date → Nat) : Prop :=
  gatilhoFdR jaAtingido r dep →
    ∃ d, inicio ≤ d ∧ d ≤ addMonths inicio 72 ∧ nivelMinimoFdR dep ≤ projecao d * 100000

/-- Facts on which borrowing by the FdR depends (153-F n.ºs 4 and 6). -/
structure Necessidade where
  /-- The initial and periodic contributions do not cover obligations, losses, costs and expenses. -/
  contribuicoesInsuficientes : Bool
  /-- The special contributions of 153.º-I are immediately accessible. -/
  especiaisAcessiveis : Bool
  /-- The special contributions of 153.º-I are sufficient. -/
  especiaisSuficientes : Bool
  /-- The funding of n.º 4 is immediately accessible on reasonable terms. -/
  apoioN4Razoavel : Bool
  deriving DecidableEq, Repr

inductive Mutuante
  | instituicaoParticipante | instituicaoFinanceira | terceiro | bancoDePortugal
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-F n.ºs 4, 5 (vigor 2020-01-01). Loans from participants, financial institutions or
third parties: ordinary contributions insufficient, and special ones not immediately accessible or insufficient. The
Banco de Portugal may never be the lender. -/
def podeContrairN4 (s : Necessidade) (m : Mutuante) : Bool :=
  s.contribuicoesInsuficientes && (!s.especiaisAcessiveis || !s.especiaisSuficientes) && m != .bancoDePortugal

/-- How to read "os meios de financiamento previstos no n.º 5" in 153-F n.º 6 c). -/
inductive LeituraN6c
  /-- n.º 5 provides no means of funding, so c) excludes nothing. -/
  | literalSemConteudo
  /-- The means are those of n.º 4 (or the loans of n.º 1 d) that n.º 5 mentions). -/
  | meiosDoN4
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 6 (vigor 2020-01-01). Loans from the resolution financing mechanisms of other
Member States: a), b) and c) together, c) under either reading. -/
def podeContrairN6 (l : LeituraN6c) (s : Necessidade) : Bool :=
  s.contribuicoesInsuficientes && !s.especiaisAcessiveis &&
    (match l with | .literalSemConteudo => true | .meiosDoN4 => !s.apoioN4Razoavel)

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 7 (vigor 2020-01-01). The FdR may lend to another mechanism that asks for it and
is itself in the circumstances of n.º 6. -/
def podeConcederN7 (l : LeituraN6c) (pedido : Bool) (requerente : Necessidade) : Bool :=
  pedido && podeContrairN6 l requerente

/-- A loan granted by one mechanism together with others: term in months, rate, other terms (coded), amount, and the
covered deposits of the scheme of its State. -/
structure EmprestimoConjunto where
  prazo : Nat
  taxa : Nat
  outrasCondicoes : Nat
  montante : Nat
  depositosCobertos : Nat
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 9 (vigor 2020-01-01). When several mechanisms lend together, the terms are equal
and each amount is proportional to the covered deposits of the State, unless all of them agree otherwise. -/
def conjuntoConforme (acordoTodos : Bool) (l : List EmprestimoConjunto) : Prop :=
  acordoTodos = true ∨
    ((∀ a ∈ l, ∀ b ∈ l, a.prazo = b.prazo ∧ a.taxa = b.taxa ∧ a.outrasCondicoes = b.outrasCondicoes) ∧
     ∀ a ∈ l, a.montante * (l.map (·.depositosCobertos)).sum = (l.map (·.montante)).sum * a.depositosCobertos)

inductive Uso
  /-- The purposes of 145.º-AA n.º 1. -/
  | fins145AA
  /-- Repayment of a loan; the flag says whether it was taken for those purposes. -/
  | reembolsoEmprestimo (paraFins145AA : Bool)
  | emprestimoOutroMecanismo
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-F n.º 11 (vigor 2020-01-01); art. 153-I n.º 3 (vigor 2015-03-31). Uses open to each
resource: initial, periodic and special contributions only serve the purposes of 145.º-AA n.º 1, repayment of loans taken
for them, or loans to other mechanisms. The paragraph does not restrict the other resources. -/
def usoPermitido : Recurso → Uso → Bool
  | .iniciais, u | .periodicas, u | .especiais, u =>
    match u with
    | .fins145AA | .reembolsoEmprestimo true | .emprestimoOutroMecanismo => true
    | _ => false
  | _, _ => true

/-- **Finding** (depends on the reading). The two readings of 153-F n.º 6 c) differ exactly when a)
and b) hold and reasonable funding under n.º 4 is available: only with c) read as having no content
may the fund then borrow abroad. -/
theorem art153F_n6c_remissao (s : Necessidade) :
    (podeContrairN6 .literalSemConteudo s = true ∧ podeContrairN6 .meiosDoN4 s = false) ↔
      (s.contribuicoesInsuficientes = true ∧ s.especiaisAcessiveis = false ∧ s.apoioN4Razoavel = true) := by
  cases s with | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- Whoever may borrow abroad may also borrow at home (from a lender other than the Banco de Portugal). The converse
fails when the special contributions are accessible but insufficient: n.º 6 b) does not repeat "ou não sejam
suficientes". -/
theorem n6_implica_n4 (l : LeituraN6c) (s : Necessidade) (m : Mutuante) (hm : m ≠ .bancoDePortugal)
    (h : podeContrairN6 l s = true) : podeContrairN4 s m = true := by
  cases s with | mk a b c d =>
  cases l <;> cases m <;> cases a <;> cases b <;> cases c <;> cases d <;> simp_all [podeContrairN6, podeContrairN4]

theorem especiais_insuficientes_so_n4 (l : LeituraN6c) (apoio : Bool) :
    podeContrairN4 ⟨true, true, false, apoio⟩ .terceiro = true ∧ podeContrairN6 l ⟨true, true, false, apoio⟩ = false := by
  cases l <;> cases apoio <;> decide

/-! ## Initial contributions (153-G, 160) -/

inductive Origem
  | nova | fusaoCisaoTransformacaoDeParticipantes | instituicaoDeTransicao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-G n.ºs 1–3 (vigor 2015-03-31). Initial contribution to the FdR. `aviso` is the amount
fixed by aviso of the Banco de Portugal as a function of the accounting own funds at constitution. Institutions resulting
from a merger, division or transformation of participants, and bridge institutions, are exempt. -/
def contribuicaoInicialFdR (aviso : Nat → Nat) (capitaisProprios : Nat) : Origem → Nat
  | .nova => aviso capitaisProprios
  | _ => 0

/-- Due within 30 days of the registration of the start of activity.

Source: DL 298/1992 [corpo] art. 153-G n.º 1 (vigor 2015-03-31); DL 47344/1966 [anexo] art. 279 b),
e) (vigor 1900-01-01). -/
def inicialFdRATempo (C : Cal) (registoInicio entrega : Date) : Prop :=
  emDias C registoInicio entrega 30

/-- Registration on 30 January 2026: the 30th day is Sunday 1 March, and the contribution can still
be paid on Monday the 2nd. -/
example : inicialFdRATempo pt ⟨2026, 1, 30⟩ ⟨2026, 3, 2⟩ ∧
    ¬ inicialFdRATempo pt ⟨2026, 1, 30⟩ ⟨2026, 3, 3⟩ := by
  unfold inicialFdRATempo
  decide +kernel

/-- Source: DL 298/1992 [corpo] art. 160 n.ºs 1, 2 (vigor 2015-03-31). Initial contribution to the FGD: the amount fixed by
aviso (no base is stated), with the same exemptions. -/
def contribuicaoInicialFGD (valorAviso : Nat) : Origem → Nat
  | .nova => valorAviso
  | _ => 0

/-- Due within 30 days of the registration of the start of activity.

Source: DL 298/1992 [corpo] art. 160 n.º 1 (vigor 2015-03-31); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def inicialFGDATempo (C : Cal) (registoInicio entrega : Date) : Prop :=
  emDias C registoInicio entrega 30

/-! ## Periodic and special contributions to the FdR (153-H, 153-I) -/

/-- Source: DL 298/1992 [corpo] art. 153-H n.ºs 2, 4 (vigor 2020-01-01). Base: liabilities without own funds, less the covered
deposits. For the Caixa Central do Crédito Agrícola Mútuo the figures are the consolidated ones of the SICAM. -/
def base153H (ehCaixaCentral : Bool) (individual consolidadoSICAM : Nat × Nat) : Nat :=
  let (passivoSemFundosProprios, depositosCobertos) := if ehCaixaCentral then consolidadoSICAM else individual
  passivoSemFundosProprios - depositosCobertos

/-- Source: DL 298/1992 [corpo] art. 153-H n.ºs 2, 3, 5 (vigor 2020-01-01). Periodic contribution: rate (milli-percent) fixed by
the Banco de Portugal × base × risk factor (thousandths); units of 10⁻⁸ cent. -/
def periodicaFdR (taxa base fatorRisco : Nat) : Nat := taxa * base * fatorRisco

/-- Source: DL 298/1992 [corpo] art. 153-H n.º 5 (vigor 2020-01-01). The rate must allow reaching the minimum level of 153-F
n.º 2 and the amount `adequado` (cents) that the Banco de Portugal considers adequate. `recursosPrevistos`: resources
to which the rate leads. -/
def taxaAdequadaFdR (recursosPrevistos dep adequado : Nat) : Prop :=
  nivelMinimoFdR dep ≤ recursosPrevistos * 100000 ∧ adequado ≤ recursosPrevistos

/-- Conditions of an irrevocable payment commitment. -/
structure Compromisso where
  valor : Nat
  irrevogavel : Bool
  /-- Financial pledge in favour of the fund over low-risk assets. -/
  penhorAtivosBaixoRisco : Bool
  /-- The assets are at the fund's free disposal and not encumbered by rights of third parties. -/
  livresDeOnus : Bool
  /-- Payable whenever the fund asks, in part or in full. -/
  exigivelAQualquerMomento : Bool
  deriving DecidableEq, Repr

/-- Formal conditions common to both funds. -/
def Compromisso.valido (c : Compromisso) : Bool :=
  c.irrevogavel && c.penhorAtivosBaixoRisco && c.livresDeOnus && c.exigivelAQualquerMomento

/-- Source: DL 298/1992 [corpo] art. 153-H n.ºs 6, 7 (vigor 2020-01-01). Commitments may replace payment on time up to 30 % of the
periodic contribution, provided that all commitments (`totalCompromissos`, this one included) stay within 30 % of the
resources available in the fund. -/
def compromissoAdmissivelFdR (contribuicao : Nat) (c : Compromisso) (totalCompromissos recursos : Nat) : Prop :=
  c.valido = true ∧ 100 * c.valor ≤ 30 * contribuicao ∧ 100 * totalCompromissos ≤ 30 * recursos

/-- The ceiling on all commitments `c`, with `n` the other resources: if the commitments count among the "recursos
financeiros disponíveis" the ceiling is 3/7 of the others, otherwise 3/10. The readings differ exactly in between. -/
theorem compromissos_leituras (c n : Nat) :
    (100 * c ≤ 30 * (n + c) ∧ ¬ 100 * c ≤ 30 * n) ↔ (7 * c ≤ 3 * n ∧ 3 * n < 10 * c) := by omega

/-- A rate on the base of n.º 2 makes contributions proportional to the bases as long as the risk factor is the same for
all (n.º 2); the adjustment of n.º 3 is the only source of deviation. -/
theorem periodica_proporcional (taxa fator : Nat) (bases : List Nat) (b : Nat) :
    periodicaFdR taxa b fator * bases.sum = (bases.map (periodicaFdR taxa · fator)).sum * b := by
  have h : (bases.map (periodicaFdR taxa · fator)).sum = taxa * fator * bases.sum := by
    induction bases with
    | nil => simp
    | cons x xs ih =>
      simp only [List.map_cons, List.sum_cons, periodicaFdR] at ih ⊢
      rw [ih, Nat.mul_add]
      congr 1
      rw [Nat.mul_right_comm, Nat.mul_assoc]
  rw [h]; simp only [periodicaFdR]
  rw [Nat.mul_comm (taxa * b), Nat.mul_assoc, Nat.mul_assoc, Nat.mul_assoc]
  simp only [Nat.mul_comm, Nat.mul_left_comm, Nat.mul_assoc]

/-- The special contribution of one institution, with what its share depends on. -/
structure QuotaEspecial where
  especial : Nat
  /-- Last periodic contribution paid (153-H). -/
  ultimaPeriodica : Nat
  /-- Present base of 153-H n.º 2 (`base153H`). -/
  base : Nat
  /-- Risk factor of 153-H n.º 3 (thousandths), as in `periodicaFdR`. -/
  fatorRisco : Nat

/-- Weight of the institution in the division. -/
def QuotaEspecial.peso (q : QuotaEspecial) : Nat := q.base * q.fatorRisco

/-- Source: DL 298/1992 [corpo] art. 153-I n.º 2 (vigor 2015-03-31); art. 153-H n.ºs 2, 3 (vigor
2020-01-01). Each institution bears the part of the total that its weight has in the sum of the
weights, to within one cent (rounding). -/
def repartidasPeloPeso (l : List QuotaEspecial) : Prop :=
  let total := (l.map (·.especial)).sum
  let pesos := (l.map QuotaEspecial.peso).sum
  ∀ q ∈ l, total * q.peso < (q.especial + 1) * pesos ∧ q.especial * pesos < total * q.peso + pesos

/-- Source: DL 298/1992 [corpo] art. 153-I n.ºs 1, 2 (vigor 2015-03-31). Special contributions may
be imposed by portaria if the resources are insufficient, divided as in 153-H n.ºs 2 and 3. None may
exceed three times the last periodic one. -/
def especiaisFdRIndividual (recursosInsuficientes portaria : Bool) (l : List QuotaEspecial) :
    Prop :=
  recursosInsuficientes = true ∧ portaria = true ∧ repartidasPeloPeso l ∧
    ∀ q ∈ l, q.especial ≤ 3 * q.ultimaPeriodica

/-- Source: DL 298/1992 [corpo] art. 153-I n.ºs 1, 2 (vigor 2015-03-31). Same, with the triple read
as a ceiling on the total of the special contributions. -/
def especiaisFdRAgregado (recursosInsuficientes portaria : Bool) (l : List QuotaEspecial) : Prop :=
  recursosInsuficientes = true ∧ portaria = true ∧ repartidasPeloPeso l ∧
    (l.map (·.especial)).sum ≤ 3 * (l.map (·.ultimaPeriodica)).sum

/-- The ceiling per institution implies the aggregate one. -/
theorem triplo_individual_agregado (i p : Bool) (l : List QuotaEspecial)
    (h : especiaisFdRIndividual i p l) : especiaisFdRAgregado i p l := by
  refine ⟨h.1, h.2.1, h.2.2.1, ?_⟩
  have := h.2.2.2
  clear h
  induction l with
  | nil => simp
  | cons x xs ih =>
    have h1 := this x (by simp)
    have h2 := ih (fun q hq => this q (by simp [hq]))
    simp only [List.map_cons, List.sum_cons]; omega

/-- The converse fails when an institution's base has grown since the last periodic contribution:
shares follow the present bases (here 2 to 1), the ceiling the past payments. -/
theorem triplo_agregado_nao_individual :
    let l : List QuotaEspecial := [⟨400, 100, 2000, 1000⟩, ⟨200, 100, 1000, 1000⟩]
    especiaisFdRAgregado true true l ∧ ¬ especiaisFdRIndividual true true l := by
  constructor
  · exact ⟨rfl, rfl, by unfold repartidasPeloPeso; decide, by decide⟩
  · intro h
    exact absurd (h.2.2.2 ⟨400, 100, 2000, 1000⟩ (by simp)) (by decide)

/-- Of two institutions with the same base and risk, one alone cannot be made to pay the whole of a
total of 300 cents. For a total of one cent it can, because of the margin for rounding. -/
theorem especiais_nao_recaem_numa_so :
    ¬ especiaisFdRAgregado true true [⟨300, 100, 1000, 1000⟩, ⟨0, 100, 1000, 1000⟩] := by
  intro h
  exact absurd h.2.2.1 (by unfold repartidasPeloPeso; decide)

/-- A suspension of the duty to pay special contributions. -/
structure Suspensao where
  devido : Nat
  suspenso : Nat
  dias : Nat
  prorrogada : Bool
  prorrogacaoPedidaPelaInstituicao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-I n.º 4 (vigor 2015-03-31). The Banco de Portugal may suspend all or part of the payment
for up to 180 days if it endangers the liquidity or solvency of the institution; a period over 180 days needs an extension requested by the
institution (the text sets no maximum for it). -/
def suspensaoAdmissivelFdR (comprometeLiquidezOuSolvabilidade : Bool) (s : Suspensao) : Prop :=
  comprometeLiquidezOuSolvabilidade = true ∧ s.suspenso ≤ s.devido ∧
    (s.dias ≤ 180 ∨ (s.prorrogada = true ∧ s.prorrogacaoPedidaPelaInstituicao = true))

/-- Source: DL 298/1992 [corpo] art. 153-I n.ºs 4, 5 (vigor 2015-03-31). Amount payable: while payment endangers the institution
and the suspension is running, the part not suspended; as soon as it does not, everything at once. -/
def exigivelFdR (aindaCompromete emCurso : Bool) (s : Suspensao) : Nat :=
  if aindaCompromete && emCurso then s.devido - s.suspenso else s.devido

/-! ## Report and accounts (153-T, 172) -/

structure RelatorioContas where
  apresentado : Date
  referidoA : Date
  parecerConselhoAuditoria : Bool
  deriving DecidableEq, Repr

/-- The FdR submits to the member of the Government responsible for finance, for approval, by 31
March of `ano`, accounts as of 31 December of the year before, with the opinion of the Audit Board
of the Banco de Portugal.

Source: DL 298/1992 [corpo] art. 153-T (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 e) (vigor
1900-01-01). -/
def relatorioFdRConforme (C : Cal) (ano : Nat) (r : RelatorioContas) : Prop :=
  r.apresentado.y = ano ∧ r.apresentado ≤ fimPrazoData C ⟨ano, 3, 31⟩ ∧
    r.referidoA = ⟨ano - 1, 12, 31⟩ ∧ r.parecerConselhoAuditoria = true

/-- The same duty for the FGD, towards the Ministro das Finanças.

Source: DL 298/1992 [corpo] art. 172 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 e) (vigor
1900-01-01). -/
def relatorioFGDConforme (C : Cal) (ano : Nat) (r : RelatorioContas) : Prop :=
  r.apresentado.y = ano ∧ r.apresentado ≤ fimPrazoData C ⟨ano, 3, 31⟩ ∧
    r.referidoA = ⟨ano - 1, 12, 31⟩ ∧ r.parecerConselhoAuditoria = true

/-! ## Deposits (155), participants (156) -/

inductive Saldo
  /-- Money standing in an account. -/
  | disponibilidadeEmConta
  /-- Transitional situation arising from normal banking operations. -/
  | situacaoTransitoria
  /-- Certificate of deposit issued by the credit institution. -/
  | certificadoDeposito (emissao : Date) (titularIdentificado : Bool)
  | outroTituloDeDivida
  /-- Instruments of a) to f) of n.º 1 of article 2.º of the Código dos Valores Mobiliários. -/
  | instrumentoFinanceiro
  | aceiteProprioOuPromissoria
  /-- Any investment operation, even with the capital guaranteed by a specific contractual commitment. -/
  | operacaoDeInvestimento
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 155 n.ºs 4–6 (vigor 2020-01-01). What counts as a deposit: a credit balance that the
institution must repay (`restituivel`, under the legal and contractual terms) and that is money in an account, a
transitional situation, or a certificate of deposit issued up to 2 July 2014 to an identified holder. Later or unnamed
certificates are taken to be other debt securities. -/
def ehDeposito (restituivel : Bool) : Saldo → Bool
  | .disponibilidadeEmConta | .situacaoTransitoria => restituivel
  | .certificadoDeposito emissao identificado =>
    restituivel && identificado && decide (emissao ≤ (⟨2014, 7, 2⟩ : Date))
  | .outroTituloDeDivida | .instrumentoFinanceiro | .aceiteProprioOuPromissoria | .operacaoDeInvestimento => false

/-- Languages are coded by numbers. -/
structure LinguasDepositante where
  /-- Official EU language used by the institution holding the deposit to write to the depositor. -/
  usadaPelaInstituicao : Nat
  /-- Official languages of the Member State where the deposit was made. -/
  oficiaisDoEstado : List Nat
  /-- Language chosen by the depositor when opening the account. -/
  escolhidaNaAbertura : Nat
  /-- The institution works in another Member State under the freedom to provide services. -/
  livrePrestacao : Bool
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 155 n.º 7 (vigor 2020-01-01). Languages in which the FGD may correspond with a depositor; the
depositor's choice only counts under the freedom to provide services. -/
def linguaAdmitida (d : LinguasDepositante) (l : Nat) : Bool :=
  l == d.usadaPelaInstituicao || d.oficiaisDoEstado.contains l || (d.livrePrestacao && l == d.escolhidaNaAbertura)

inductive Sede
  | portugal | outroEstadoMembro | paisTerceiro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 156 n.º 1 (vigor 2020-01-01). Compulsory participation in the FGD: institutions with head
office in Portugal authorised to take deposits; those of non-EU countries, for the deposits taken by their branches in
Portugal, unless the home scheme covers them in terms the Banco de Portugal considers equivalent. Bilateral agreements
(`acordoBilateral`, what one prescribes if it exists) prevail in the second case. -/
def participaFGD (sede : Sede) (autorizadaDepositos sucursalCaptaEmPortugal coberturaEquivalente : Bool)
    (acordoBilateral : Option Bool) : Bool :=
  match sede with
  | .portugal => autorizadaDepositos
  | .outroEstadoMembro => false
  | .paisTerceiro => acordoBilateral.getD (sucursalCaptaEmPortugal && !coberturaEquivalente)

/-- An institution that ceases to participate informs its depositors within 30 days of the moment it
ceases.

Source: DL 298/1992 [corpo] art. 156 n.º 8 (vigor 2020-01-01); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def avisoCessacaoATempo (C : Cal) (cessacao informacao : Date) : Prop :=
  emDias C cessacao informacao 30

/-! ## Duties of information (157) -/

/-- Source: DL 298/1992 [corpo] art. 157 n.º 3 (vigor 2015-03-31). An institution with several brands: the limit of 166.º n.º 1
applies to the total over all brands, and depositors must be told so. -/
def garantidoVariasMarcas (saldosPorMarca : List Nat) : Nat := garantido saldosPorMarca.sum

/-- What an institution did towards one depositor. -/
structure InformacaoPrestada where
  contrato : Date
  /-- Information on the scheme given to the depositor (n.ºs 1 and 4). -/
  informacao : Option Date
  /-- Available at the counters, in a well identified and directly accessible place (n.º 4). -/
  disponivelNosBalcoes : Bool
  /-- The deposit is excluded from the guarantee, and the depositor was told (n.º 2). -/
  excluido : Bool
  informouExclusao : Bool
  /-- The depositor acknowledged receipt by filling in the form of annex I to Directive 2014/49/EU (n.º 6). -/
  rececaoConfirmadaNaFicha : Bool
  /-- Statements of account refer to the form (n.º 7). -/
  extratosComReferencia : Bool
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 157 n.ºs 1, 2, 4, 6, 7 (vigor 2015-03-31). Duties around the contract: information before the
deposit contract and at the counters, notice of exclusion, acknowledgement on the form, and, for guaranteed deposits,
the reference in the statements. -/
def informacaoConforme (i : InformacaoPrestada) : Prop :=
  (∃ d, i.informacao = some d ∧ d ≤ i.contrato) ∧ i.disponivelNosBalcoes = true ∧
    (i.excluido = true → i.informouExclusao = true) ∧ i.rececaoConfirmadaNaFicha = true ∧
    (i.excluido = false → i.extratosComReferencia = true)

/-- Source: DL 298/1992 [corpo] art. 157 n.º 7 (vigor 2015-03-31). The information form is supplied at least once a year: at most
twelve months between one delivery and the next. -/
def fichaAnualConforme (anterior seguinte : Date) : Prop := seguinte ≤ addMonths anterior 12

/-- Source: DL 298/1992 [corpo] art. 157 n.º 7 (vigor 2015-03-31). The other reading: one delivery
in each calendar year, so that no year passes between two of them. -/
def fichaAnualPorAnoCivil (anterior seguinte : Date) : Prop := seguinte.y ≤ anterior.y + 1

/-- Forms of 10 January 2025 and 20 December 2026: one in each year, but 23 months apart. -/
theorem fichaAnual_leituras :
    fichaAnualPorAnoCivil ⟨2025, 1, 10⟩ ⟨2026, 12, 20⟩ ∧
      ¬ fichaAnualConforme ⟨2025, 1, 10⟩ ⟨2026, 12, 20⟩ := by
  unfold fichaAnualPorAnoCivil fichaAnualConforme
  decide

/-- Source: DL 298/1992 [corpo] art. 157 n.ºs 5, 15 (vigor 2015-03-31). Admissible languages: the one agreed when the account was
opened or the official language of the Member State of the branch; for branches in Portugal of non-EU institutions with an
equivalent home scheme, Portuguese or the agreed one. -/
def linguaInformacaoAdmitida (sucursalPaisTerceiroEquivalente : Bool) (portugues acordada oficialDoEstado l : Nat) : Bool :=
  l == acordada || l == (if sucursalPaisTerceiroEquivalente then portugues else oficialDoEstado)

inductive ConteudoPublicidade
  | fundoGaranteODeposito | funcionamentoDoFundo | coberturaIlimitada | outraInformacaoSobreAGarantia
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 157 n.º 8 (vigor 2015-03-31). As to the guarantee, advertising may only state as facts that the
fund guarantees the deposits and how it works; unlimited coverage may not be mentioned. -/
def publicidadeAdmitida (factual : Bool) : ConteudoPublicidade → Bool
  | .fundoGaranteODeposito | .funcionamentoDoFundo => factual
  | .coberturaIlimitada | .outraInformacaoSobreAGarantia => false

/-- Source: DL 298/1992 [corpo] art. 157 n.º 14 (vigor 2015-03-31). Electronic communication is enough for a user of homebanking
who has not asked for paper. (The duty of n.º 9 to inform on request about reimbursement is not modelled.) -/
def viaEletronicaBasta (usaHomebanking pediuPapel : Bool) : Bool := usaHomebanking && !pediuPapel

/-- Source: DL 298/1992 [corpo] art. 157 n.º 12 (vigor 2015-03-31). A merger, conversion of subsidiaries into branches or similar
operation is notified to depositors at least 30 days before it takes effect. The Banco de Portugal may authorise a
shorter period (`autorizado`, in days) for business secrecy or financial stability. -/
def notificacaoFusaoConforme (notificacao efeitos : Date) (autorizado : Option Nat)
    (segredoOuEstabilidade : Bool) : Prop :=
  let antecedencia := match autorizado with
    | some k => if segredoOuEstabilidade then min k 30 else 30
    | none => 30
  notificacao.toDays + antecedencia ≤ efeitos.toDays

/-- Last day for withdrawing or transferring without penalty: 90 days from the notification.

Source: DL 298/1992 [corpo] art. 157 n.º 13 (vigor 2015-03-31); DL 47344/1966 [anexo] art. 279 b),
e) (vigor 1900-01-01). -/
def fimResgate (C : Cal) (notificacao : Date) : Nat := fimPrazo C (notificacao.toDays + 90)

/-- Source: DL 298/1992 [corpo] art. 157 n.º 13 (vigor 2015-03-31). Amount that may be withdrawn without penalty when two institutions
merge: the part of the guaranteed deposits that goes over the limit because of the operation. `a` and `b` are the
balances in each, with vested interest and benefits. -/
def resgatavelFusao (a b : Nat) : Nat := garantido a + garantido b - limite166

/-- The penalty-free amount is exactly the coverage the depositor loses with the merger. -/
theorem resgatavel_eq_cobertura_perdida (a b : Nat) :
    resgatavelFusao a b = garantido a + garantido b - garantido (a + b) := by
  unfold resgatavelFusao garantido limite166; omega

/-! ## Management board (158) -/

/-- Source: DL 298/1992 [corpo] art. 158 n.º 2 (vigor 2012-02-15). Votes of the members present: more than half in favour, or a tie
broken by the casting vote of the president (`presidenteAFavor`). -/
def deliberacaoAprovada (presentes favor contra : Nat) (presidenteAFavor : Bool) : Prop :=
  presentes < 2 * favor ∨ (favor = contra ∧ presidenteAFavor = true)

/-- Source: DL 298/1992 [corpo] art. 158 n.º 3 (vigor 2012-02-15). The fund is bound by two signatures of members of the board. -/
def fundoObrigado (assinaturasDeMembros : Nat) : Prop := 2 ≤ assinaturasDeMembros

/-- Source: DL 298/1992 [corpo] art. 158 n.º 4 (vigor 2012-02-15). End of the `k`-th term of three years (terms counted from 1);
none after the fourth. -/
def fimDoMandato (inicio : Date) (k : Nat) : Option Date :=
  if 1 ≤ k ∧ k ≤ 4 then some (addMonths inicio (36 * k)) else none

/-- Source: DL 298/1992 [corpo] art. 158 n.º 4 (vigor 2012-02-15). Other functions may be held only if authorised in the act of
appointment. -/
def acumulacaoLicita (temOutrasFuncoes autorizadaNaNomeacao : Bool) : Bool := !temOutrasFuncoes || autorizadaNaNomeacao

/-! ## Periodic contributions to the FGD (161) -/

/-- The periodic contribution of `ano` is due by the last day of April.

Source: DL 298/1992 [corpo] art. 161 n.º 1 (vigor 2020-01-01); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def periodicaFGDATempo (C : Cal) (ano : Nat) (entrega : Date) : Prop :=
  entrega ≤ fimPrazoData C ⟨ano, 4, 30⟩

/-- 30 April 2028 is a Sunday and 1 May a holiday, so the last day is 2 May. -/
example : fimPrazoData pt ⟨2028, 4, 30⟩ = ⟨2028, 5, 2⟩ := by decide +kernel

/-- Source: DL 298/1992 [corpo] art. 161 n.ºs 2, 5 (vigor 2020-01-01). Periodic contribution: rate (milli-percent) × average of the
monthly covered deposits of the year before × risk factor (thousandths), not below the minimum contribution (cents).
`saldos` are the twelve monthly balances. Units of 10⁻⁸/12 cent. -/
def periodicaFGD (taxa : Nat) (saldos : List Nat) (fatorRisco contribuicaoMinima : Nat) : Nat :=
  max (taxa * saldos.sum * fatorRisco) (contribuicaoMinima * (12 * 100000000))

/-- Which minimum level 161 n.º 5 points to. -/
inductive LeituraNivel161
  /-- "n.º 2 do artigo 153.º-F", as written: the level of the Resolution Fund. -/
  | literal153F
  /-- The level of the FGD itself (159.º n.º 2), as in 161 n.º 7. -/
  | nivelProprio159
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 161 n.º 5 (vigor 2020-01-01). Rate and minimum contribution must allow reaching the minimum level
and the amount the Banco de Portugal considers adequate. `depAutorizadas`: covered deposits of the institutions
authorised in Portugal (153.º-F); `depParticipantes`: of the participants in the FGD (159.º). -/
def taxaAdequadaFGD (l : LeituraNivel161) (recursosPrevistos depAutorizadas depParticipantes adequado : Nat) : Prop :=
  (match l with
    | .literal153F => nivelMinimoFdR depAutorizadas
    | .nivelProprio159 => nivelMinimoFGD depParticipantes) ≤ recursosPrevistos * 100000 ∧ adequado ≤ recursosPrevistos

/-- What the Banco de Portugal fixes for the periodic contributions of the FGD. -/
inductive ObjetoFixado
  | metodoDeCalculo | taxaEContribuicaoMinima
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 161 n.ºs 3, 5 (vigor 2020-01-01). What each number of the
article fixes: «o método concreto de cálculo» in n.º 3, «uma taxa contributiva […] bem como uma
contribuição mínima» in n.º 5. -/
def fixadoNoNumero161 : Nat → Option ObjetoFixado
  | 3 => some .metodoDeCalculo
  | 5 => some .taxaEContribuicaoMinima
  | _ => none

/-- **Finding.** N.º 6 speaks of the method fixed under «o número anterior», which is n.º 5; the
only number that fixes the method is n.º 3. -/
theorem art161_n6_remissao :
    fixadoNoNumero161 (6 - 1) ≠ some .metodoDeCalculo ∧
      ∀ n, fixadoNoNumero161 n = some .metodoDeCalculo ↔ n = 3 := by
  refine ⟨by decide, fun n => ?_⟩
  unfold fixadoNoNumero161
  split <;> simp_all

/-- Source: DL 298/1992 [corpo] art. 161 n.º 7 (vigor 2020-01-01). After a loan from another scheme, later periodic contributions must
cover its repayment and restore the level of 159.º n.º 2, as fast as possible. -/
def contribuicoesAposEmprestimo (recursos cobradas emprestimo dep : Nat) : Prop :=
  emprestimo * 100000 + nivelMinimoFGD dep ≤ (recursos + cobradas) * 100000

/-- Source: DL 298/1992 [corpo] art. 161 n.ºs 8, 9 (vigor 2020-01-01). Commitments instead of payment by the end of April: up to 30 %
of the periodic contribution, and all commitments within 30 % of the resources available in the FGD. -/
def compromissoAdmissivelFGD (contribuicao : Nat) (c : Compromisso) (totalCompromissos recursos : Nat) : Prop :=
  c.valido = true ∧ 100 * c.valor ≤ 30 * contribuicao ∧ 100 * totalCompromissos ≤ 30 * recursos

/-- **Finding** (depends on the reading: it holds on the literal reading). With the same covered
deposits `dep` on both bases, a rate that leads the FGD to its own minimum level (0,8 %) fails 161
n.º 5 as written exactly when it stops short of 1 %. -/
theorem art161_nivel_do_outro_fundo (r dep ad : Nat) :
    (taxaAdequadaFGD .nivelProprio159 r dep dep ad ∧ ¬ taxaAdequadaFGD .literal153F r dep dep ad) ↔
      (dep ≤ 125 * r ∧ 100 * r < dep ∧ ad ≤ r) := by
  simp only [taxaAdequadaFGD, nivelMinimoFGD, nivelMinimoFdR]; omega

/-! ## Complementary resources of the FGD (162) -/

/-- Source: DL 298/1992 [corpo] art. 162 n.ºs 4, 5 (vigor 2015-03-31). The special contributions asked from an institution in one
financial year of the fund stay within 0,5 % of its covered deposits, except in exceptional circumstances with the
approval of the Banco de Portugal. -/
def especiaisFGDConforme (pedidasNoExercicio : List Nat) (depCobertos : Nat)
    (circunstanciasExcecionais aprovacaoBdP : Bool) : Prop :=
  1000 * pedidasNoExercicio.sum ≤ 5 * depCobertos ∨ (circunstanciasExcecionais = true ∧ aprovacaoBdP = true)

/-- Source: DL 298/1992 [corpo] art. 162 n.º 6 (vigor 2015-03-31). The portaria may spare new participants from special contributions for
three years (counted here from `adesao`), unless they result from a merger, division or transformation of participants.
This paragraph does not mention bridge institutions, so they are not excluded. -/
def podeSerDispensadaEspeciais (origem : Origem) (adesao data : Date) : Prop :=
  origem ≠ .fusaoCisaoTransformacaoDeParticipantes ∧ data ≤ addMonths adesao 36

/-- Source: DL 298/1992 [corpo] art. 162 n.º 7 (vigor 2015-03-31). Suspension for up to 180 days, extendable beyond that only at the
institution's request, if payment would materially endanger its liquidity or solvency. -/
def suspensaoAdmissivelFGD (comprometeMaterialmente : Bool) (s : Suspensao) : Prop :=
  comprometeMaterialmente = true ∧ s.suspenso ≤ s.devido ∧
    (s.dias ≤ 180 ∨ (s.prorrogada = true ∧ s.prorrogacaoPedidaPelaInstituicao = true))

/-- Source: DL 298/1992 [corpo] art. 162 n.ºs 7, 8 (vigor 2015-03-31). Amount payable: the part not suspended while payment materially
endangers the institution and the suspension runs; everything at once as soon as it does not. -/
def exigivelFGD (aindaCompromete emCurso : Bool) (s : Suspensao) : Nat :=
  if aindaCompromete && emCurso then s.devido - s.suspenso else s.devido

/-- A request for a loan to another officially recognised deposit guarantee scheme. -/
structure PedidoEmprestimo where
  recursosInsuficientes : Bool          -- a)
  especiaisDeterminadas : Bool          -- b)
  destinadoAoReembolso164 : Bool        -- c)
  deveEmprestimoAOutroSistema : Bool    -- d), negated
  montanteIndicado : Option Nat         -- e)
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 162 n.º 9 (vigor 2015-03-31). The FGD may borrow from another scheme if a) to f) all hold; the loan
may not exceed 0,5 % of the covered deposits. -/
def podeContrairDeOutroSistema (p : PedidoEmprestimo) (depCobertos : Nat) : Prop :=
  p.recursosInsuficientes = true ∧ p.especiaisDeterminadas = true ∧ p.destinadoAoReembolso164 = true ∧
    p.deveEmprestimoAOutroSistema = false ∧ ∃ m, p.montanteIndicado = some m ∧ 1000 * m ≤ 5 * depCobertos

/-- Source: DL 298/1992 [corpo] art. 162 n.º 11 (vigor 2015-03-31). The FGD may lend to a scheme that asks for it and that itself
meets the conditions of n.º 9 (with its own covered deposits). The duties to inform the European Banking Authority (n.º 10
when borrowing, n.º 11 when lending: initial rate and term) are duties that accompany the loan, not conditions of it, and
are not modelled. -/
def podeEmprestarAOutroSistema (pedido : Bool) (p : PedidoEmprestimo) (depCobertosRequerente : Nat) : Prop :=
  pedido = true ∧ podeContrairDeOutroSistema p depCobertosRequerente

/-- Terms of these loans: on every day of the term the rate is at least that of the ECB marginal
lending facility, and repayment, possibly in instalments, is complete within five years.

Source: DL 298/1992 [corpo] art. 162 n.ºs 12, 13 (vigor 2015-03-31); DL 47344/1966 [anexo] art. 279
c), e) (vigor 1900-01-01). -/
def condicoesEmprestimoConformes (C : Cal) (inicio : Date) (taxa taxaCedenciaBCE : Nat → Nat)
    (reembolsos : List Date) : Prop :=
  reembolsos ≠ [] ∧
    (∀ d ∈ reembolsos, inicio ≤ d ∧ d ≤ fimPrazoData C (addMonths inicio 60)) ∧
    ∀ d ∈ reembolsos, ∀ t, inicio.toDays ≤ t → t ≤ d.toDays → taxaCedenciaBCE t ≤ taxa t

/-- Source: DL 298/1992 [corpo] art. 162 n.º 13 (vigor 2015-03-31). Interest only falls due on the date of repayment. -/
def jurosExigiveis (dataReembolso data : Date) : Prop := dataReembolso ≤ data

/-- Source: DL 298/1992 [corpo] art. 162 n.º 15 (vigor 2015-03-31). Loans from the Banco de Portugal to the FGD: four cumulative
conditions. (The FdR may not borrow from it at all: `podeContrairN4`.) -/
def emprestimoBdPAdmissivel (estabilidadeSistemaEmCausa condicoesLeiOrganica necessidadesImediatasUrgentes
    reembolsoCurtoPeriodo : Bool) : Bool :=
  estabilidadeSistemaEmCausa && condicoesLeiOrganica && necessidadesImediatasUrgentes && reembolsoCurtoPeriodo

/-! ## Deposits excluded from the guarantee (165) -/

inductive Titular
  | instituicaoDeCredito | empresaDeInvestimento | instituicaoFinanceira | empresaDeSegurosOuResseguros
  | investimentoColetivo
  | fundoDePensoes (associadosPME : Bool)
  | autarquiaLocal (orcamentoAnual : Nat)
  | outraEntidadeSetorPublicoAdministrativo
  | organismoSupranacionalOuInternacional
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 165 n.º 1 a) (vigor 2015-03-31). Holders whose deposits are excluded; pension funds whose members are
small or medium-sized enterprises and local authorities with an annual budget up to 500 000 € are not. -/
def Titular.excluido : Titular → Bool
  | .fundoDePensoes associadosPME => !associadosPME
  | .autarquiaLocal orcamento => decide (50000000 < orcamento)
  | .outro => false
  | _ => true

structure Deposito where
  titular : Titular
  /-- Made in the name and for the account of `titular`. -/
  emNomeEPorConta : Bool
  /-- Arises from operations for which there is a final conviction for money laundering. -/
  condenacaoBranqueamentoTransitada : Bool
  /-- The holder had been identified at the date of unavailability. -/
  titularIdentificado : Bool
  capitalSocial : Nat
  /-- Holdings of the depositor in the institution. Each entry is a day and the total held on it,
  direct and indirect together. -/
  participacoes : List (Date × Nat)
  /-- Days on which the depositor was a member of the management bodies. -/
  diasNaAdministracao : List Date
  /-- Shown: not at the origin of the financial difficulties, by act or omission. -/
  demonstradoNaoOrigem : Bool
  /-- Shown: did not contribute to aggravating them, by act or omission. -/
  demonstradoNaoAgravou : Bool
  deriving Repr

/-- `d` lies in the two years before `evento`, counted back from it. -/
def nosDoisAnos (d evento : Date) : Bool :=
  decide (mesesAntes evento 24 ≤ d) && decide (d ≤ evento)

/-- Two years back from 29 February 2028 is 28 February 2026, and a holding on that day counts. -/
example : nosDoisAnos ⟨2026, 2, 28⟩ ⟨2028, 2, 29⟩ = true ∧
    nosDoisAnos ⟨2026, 2, 27⟩ ⟨2028, 2, 29⟩ = false := by decide

/-- Source: DL 298/1992 [corpo] art. 165 n.º 1 d) (vigor 2015-03-31). Link with the institution: in the two years before one of the
`eventos` (unavailability of deposits, resolution measure), a holding of 2 % or more of the capital or membership of the
management bodies, unless the depositor shows both absence of fault in the origin and in the aggravation. -/
def Deposito.ligadoAInstituicao (x : Deposito) (eventos : List Date) : Bool :=
  eventos.any (fun e =>
    x.participacoes.any (fun p => nosDoisAnos p.1 e && decide (2 * x.capitalSocial ≤ 100 * p.2)) ||
    x.diasNaAdministracao.any (nosDoisAnos · e)) &&
  !(x.demonstradoNaoOrigem && x.demonstradoNaoAgravou)

/-- Source: DL 298/1992 [corpo] art. 165 n.º 1 (vigor 2015-03-31). A deposit is excluded under any of a) to d). -/
def Deposito.excluido (x : Deposito) (eventos : List Date) : Bool :=
  (x.emNomeEPorConta && x.titular.excluido) || x.condenacaoBranqueamentoTransitada || !x.titularIdentificado ||
    x.ligadoAInstituicao eventos

inductive Reembolso
  | efetua | suspende | naoEfetua
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 165 n.ºs 1, 2 (vigor 2015-03-31). With well-founded doubts about an exclusion, payment is suspended
until a court decision recognises the depositor's right; `decisao` is its content, if any. -/
def decisaoReembolso (excluido duvidasFundadas : Bool) (decisao : Option Bool) : Reembolso :=
  match duvidasFundadas, decisao with
  | true, none => .suspende
  | true, some true => .efetua
  | true, some false => .naoEfetua
  | false, _ => if excluido then .naoEfetua else .efetua

/-- Source: DL 298/1992 [corpo] art. 165 n.º 4 (vigor 2015-03-31). A payment already made is reversed in favour of the fund if a court
decides that there was no right to coverage. Result: amount to be returned. -/
def aReverter (pago : Nat) (decisao : Option Bool) : Nat := if decisao = some false then pago else 0

/-! ## Other guarantee schemes (167-A) -/

inductive SistemaGarantia
  | fgd | outroEstadoMembro
  deriving DecidableEq, Repr

structure ReembolsoTransfronteirico where
  /-- Who pays the depositors of the branch. -/
  paga : SistemaGarantia
  /-- Who gives the instructions and bears the responsibility for acts done under them. -/
  instrui : SistemaGarantia
  /-- Who provides the funding in advance and compensates the costs, where this article says so. -/
  financia : Option SistemaGarantia
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 167-A n.ºs 1, 2 (vigor 2015-03-31). Unavailable deposits in a branch in another Member State: the
scheme of the host State pays on the instructions of the home scheme. For institutions based in Portugal, the FGD funds
the payment beforehand and compensates the costs; for the reverse case this article is silent on funding. -/
def reembolsoSucursal (sedeEmPortugal : Bool) : ReembolsoTransfronteirico :=
  if sedeEmPortugal then ⟨.outroEstadoMembro, .fgd, some .fgd⟩ else ⟨.fgd, .outroEstadoMembro, none⟩

structure ContribuicaoPaga where
  data : Date
  valor : Nat
  especial : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 167-A n.º 9 (vigor 2015-03-31). Contributions that count for the transfer to the new scheme: those
paid in the 12 months before the institution left the FGD, except special contributions. -/
def contribuicoesTransferiveis (cessacao : Date) (l : List ContribuicaoPaga) : Nat :=
  let doAno := fun c : ContribuicaoPaga =>
    decide (mesesAntes cessacao 12 ≤ c.data) && decide (c.data ≤ cessacao)
  ((l.filter (fun c => !c.especial && doAno c)).map (·.valor)).sum

/-- A contribution of 28 February 2027 is within the 12 months before 29 February 2028. -/
example : contribuicoesTransferiveis ⟨2028, 2, 29⟩ [⟨⟨2027, 2, 28⟩, 100, false⟩] = 100 := by decide

/-- Source: DL 298/1992 [corpo] art. 167-A n.º 9 (vigor 2015-03-31). The FGD transfers `x`, the share of those contributions that
corresponds to the covered deposits transferred (`depTransferidos` of `depTotais`). -/
def transferenciaConforme (cessacao : Date) (l : List ContribuicaoPaga) (depTransferidos depTotais x : Nat) : Prop :=
  x * depTotais = contribuicoesTransferiveis cessacao l * depTransferidos

/-! ## Intervention of the FGD in a resolution (167-B) -/

/-- Loss rates as fractions (numerator, denominator). -/
structure TaxasDePerda where
  /-- Reduction of the nominal value of claims of the same rank in the bail-in. -/
  reducaoRecapitalizacaoInterna : Nat × Nat
  /-- Losses of the other creditors of the same rank caused by the other measures. -/
  prejuizoOutrasMedidas : Nat × Nat
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 167-B n.º 1 (vigor 2015-03-31). Ceiling of the intervention `x`: what the covered deposits
`depCobertos` would have lost had they been treated like claims of the same rank: in the bail-in (a), or through the
other measures (b). -/
def dentroDoLimite167B (recapitalizacaoInterna : Bool) (t : TaxasDePerda) (depCobertos x : Nat) : Prop :=
  let r := if recapitalizacaoInterna then t.reducaoRecapitalizacaoInterna else t.prejuizoOutrasMedidas
  x * r.2 ≤ depCobertos * r.1

/-- Source: DL 298/1992 [corpo] art. 167-B n.º 2 (vigor 2015-03-31). The intervention may not leave the fund with half of its minimum
level or less; `depSistema` are the covered deposits of all participants (159.º n.º 2). -/
def preservaMetadeDoNivel (recursos x depSistema : Nat) : Prop :=
  x ≤ recursos ∧ nivelMinimoFGD depSistema < 2 * ((recursos - x) * 100000)

/-- Source: DL 298/1992 [corpo] art. 167-B n.ºs 1, 2 (vigor 2015-03-31). Intervention that the Banco de Portugal may order. -/
def intervencaoAdmissivel (bail : Bool) (t : TaxasDePerda) (depCobertos recursos depSistema x : Nat) : Prop :=
  dentroDoLimite167B bail t depCobertos x ∧ preservaMetadeDoNivel recursos x depSistema

/-- Source: DL 298/1992 [corpo] art. 167-B n.º 3 (vigor 2015-03-31). Claim of the fund on the institution under resolution: the amount of
the intervention. Under 166.º-A n.º 3 it has the privileges of n.ºs 1 and 2 (second component). -/
def creditoDoFundo (intervencao : Nat) : Nat × Bool := (intervencao, true)

/-- Source: DL 298/1992 [corpo] art. 167-B n.º 4 (vigor 2015-03-31). Covered deposits moved to a buyer or a bridge institution: the holder
has no claim on the fund for the part left behind if the amount moved reaches the limit of 166.º. `regular` is the
ordinary balance, `temp` a temporary high balance (166.º n.º 2), `movido` the amount transferred. Under `numerico` the
limit is the 100 000 € of 166.º n.º 1; otherwise it is the amount guaranteed under the whole article. -/
def perdeCreditoSobreFundo (numerico : Bool) (regular temp movido : Nat) : Prop :=
  (if numerico then limite166 else garantidoFGD regular temp false) ≤ movido

/-- Once the resources are at half the minimum level or below, no intervention is possible, not even of one cent. -/
theorem sem_margem_sem_intervencao (bail : Bool) (t : TaxasDePerda) (dc r ds x : Nat)
    (h : 2 * (r * 100000) ≤ nivelMinimoFGD ds) : ¬ intervencaoAdmissivel bail t dc r ds x := by
  rintro ⟨_, h1, h2⟩; omega

/-- n.º 2 allows resources to fall into the zone (above one half, below two thirds of the level) where 159.º n.º 3 makes the
Banco de Portugal raise the contributions: the exact range of interventions that do so. -/
theorem intervencao_aciona_reposicao (r ds x : Nat) (hx : x ≤ r) :
    (preservaMetadeDoNivel r x ds ∧ gatilhoFGD (r - x) ds) ↔
      (ds < 250 * (r - x) ∧ 375 * (r - x) < 2 * ds) := by
  simp only [preservaMetadeDoNivel, gatilhoFGD, nivelMinimoFGD]; omega

/-- With them, the numerical reading extinguishes a claim that the guarantee of 166.º n.º 2 would still cover. The readings
differ exactly when the amount moved is between 100 000 € and the guaranteed amount. -/
theorem credito_transferencia_leituras (regular temp movido : Nat) :
    (perdeCreditoSobreFundo true regular temp movido ∧ ¬ perdeCreditoSobreFundo false regular temp movido) ↔
      (limite166 ≤ movido ∧ movido < garantido regular + temp) := by
  simp [perdeCreditoSobreFundo, garantidoFGD]

/-! ## Branches of financial subsidiaries of credit institutions (184, 186, 188) -/

structure EmpresaMae where
  /-- Authorised as a credit institution in the State whose law governs the subsidiary. -/
  autorizadaInstituicaoCredito : Bool
  votosNaFilial : Nat
  /-- Declares itself jointly and severally liable for the commitments of the subsidiary. -/
  garanteSolidaria : Bool
  /-- The subsidiary is effectively included in the consolidated supervision of this parent, in particular for the
  activities in question. -/
  incluiFilialNaSupervisaoConsolidada : Bool
  deriving DecidableEq, Repr

structure Filial where
  maes : List EmpresaMae
  totalVotos : Nat
  /-- Points of annex I to Directive 2013/36/EU that its legal regime lets it exercise. -/
  pontosAnexoI : List Nat
  /-- The activities are effectively exercised in the territory of the same State. -/
  exerceNoTerritorio : Bool
  /-- Prudent management ensured by the parents to the satisfaction of the supervisor. -/
  gestaoPrudenteAContento : Bool
  /-- The supervisor agrees to the guarantee of the parents. -/
  anuenciaGarantia : Bool
  supervisaoIndividual : Bool
  deriving DecidableEq, Repr

/-- The requirements that 184 n.º 1 and 188 n.º 1 share. -/
def Filial.condicoes (f : Filial) : Prop :=
  f.maes ≠ [] ∧ (∃ p ∈ f.pontosAnexoI, (2 ≤ p ∧ p ≤ 12) ∨ p = 15) ∧
  (∀ m ∈ f.maes, m.autorizadaInstituicaoCredito = true) ∧                         -- a)
  f.exerceNoTerritorio = true ∧                                                   -- b)
  90 * f.totalVotos ≤ 100 * (f.maes.map (·.votosNaFilial)).sum ∧                  -- c)
  f.gestaoPrudenteAContento = true ∧ f.anuenciaGarantia = true ∧
    (∀ m ∈ f.maes, m.garanteSolidaria = true) ∧                                   -- d)
  (∀ m ∈ f.maes, m.incluiFilialNaSupervisaoConsolidada = true) ∧                  -- e)
  f.supervisaoIndividual = true                                                   -- f)

/-- Source: DL 298/1992 [corpo] art. 184 n.º 1 (vigor 2014-11-23). A financial company based in Portugal, subsidiary of one or more
credit institutions governed by Portuguese law, sets up branches in the EU under the regime of credit institutions
(36.º, 37.º n.º 1, 38.º to 40.º) if it meets the conditions; here the State of `condicoes` is Portugal and the supervisor
the Banco de Portugal. -/
def sucursalNaUEPeloRegimeDas_IC (sedeEmPortugal maesSujeitasLeiPortuguesa : Bool) (f : Filial) : Prop :=
  sedeEmPortugal = true ∧ maesSujeitasLeiPortuguesa = true ∧ f.condicoes

/-- Source: DL 298/1992 [corpo] art. 184 n.ºs 2, 3 (vigor 2014-11-23). The communication of 37.º n.º 1 states the amount, composition and
requirements of own funds. Once a condition fails, the supervisors of the countries where the company has branches are
informed (second component). -/
def deveres184 (montante composicao requisitos : Bool) (f : Filial) : Prop × Prop :=
  (montante = true ∧ composicao = true ∧ requisitos = true, ¬ f.condicoes)

inductive RegimeSucursal
  /-- 44.º and 46.º to 56.º: branches of credit institutions of other Member States. -/
  | regimeUE
  /-- 189.º and 190.º: other branches of foreign financial institutions. -/
  | regimeGeralEstrangeiras
  deriving DecidableEq, Repr

open Classical in
/-- Source: DL 298/1992 [corpo] art. 188 n.ºs 1, 3 (vigor 2014-11-23). Branch in Portugal of a financial institution governed by the law of
another Member State and subsidiary of credit institutions: the EU regime while all the conditions hold, the regime of
189.º and 190.º once any of them fails. Here the State and the supervisor of `condicoes` are those of origin. -/
noncomputable def regime188 (f : Filial) : RegimeSucursal :=
  if f.condicoes then .regimeUE else .regimeGeralEstrangeiras

/-- Source: DL 298/1992 [corpo] art. 188 n.º 2 (vigor 2014-11-23). Contents of the communication that the Banco de Portugal must receive from
the home supervisor before the branch is set up. -/
structure Comunicacao188 where
  programaAtividadesECertificado : Bool   -- 49.º n.º 1 a), adapted
  enderecoSucursal : Bool                 -- 49.º n.º 1 b)
  responsaveis : Bool                     -- 49.º n.º 1 c)
  fundosProprios : Bool
  racioSolvabilidadeConsolidadoDaMae : Bool
  atestadoCondicoesN1 : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 188 n.º 2 (vigor 2014-11-23). The branch can be set up only if the communication is complete. -/
def Comunicacao188.completa (c : Comunicacao188) : Bool :=
  c.programaAtividadesECertificado && c.enderecoSucursal && c.responsaveis && c.fundosProprios &&
    c.racioSolvabilidadeConsolidadoDaMae && c.atestadoCondicoesN1

/-- When a financial company that wants a branch abroad has in its object any activity of
intermediation in financial instruments, the Banco de Portugal asks for the opinion of the CMVM, due
within two months (counted here from the request). Result: last day for the opinion, if one is
needed.

Source: DL 298/1992 [corpo] art. 186 (vigor 2007-11-01); DL 47344/1966 [anexo] art. 279 c), e)
(vigor 1900-01-01). -/
def prazoParecerCMVM (C : Cal) (objetoIncluiIntermediacao : Bool) (pedido : Date) : Option Date :=
  if objetoIncluiIntermediacao then some (fimPrazoData C (addMonths pedido 2)) else none

/-! ## Prudential supervision of financial companies (196) -/

/-- An article of the RGICSF: number and lettered suffix (0 = none, A = 1, …, Z = 26, AA = 27, …). -/
structure Artigo where
  num : Nat
  suf : Nat
  deriving DecidableEq, Repr

/-- Título VII runs from 91.º to 138.º (138.º-A and following belong to another title). -/
def Artigo.tituloVII (a : Artigo) : Bool := (91 ≤ a.num && a.num ≤ 137) || (a.num == 138 && a.suf == 0)

inductive TipoSociedade
  /-- Regional development companies: 6.º n.º 1 b) vii). -/
  | desenvolvimentoRegional
  /-- Exchange offices: 6.º n.º 1 b) viii). -/
  | agenciaDeCambios
  /-- Microcredit companies: 6.º n.º 1 b) x). -/
  | microcredito
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 196 n.ºs 1, 2 (vigor 2022-12-10). Articles of título VII that apply to a financial company, absent a
special law: all but 91, 92, 116-G to 116-Z, 117 to 117-B and 122 to 124; and for the three types of n.º 2, also without
102 to 111 (control of holdings). -/
def aplicavelASociedadeFinanceira (t : TipoSociedade) (a : Artigo) : Bool :=
  a.tituloVII && a.num != 91 && a.num != 92 && !(a.num == 116 && 7 ≤ a.suf && a.suf ≤ 26) &&
    !(a.num == 117 && a.suf ≤ 2) && !(122 ≤ a.num && a.num ≤ 124) &&
    (t == .outra || !(102 ≤ a.num && a.num ≤ 111))

/-- Source: DL 298/1992 [corpo] art. 196 n.º 2 (vigor 2022-12-10). Who acquires 10 % or more of the capital or of the votes of a company of
those three types, not covered by título X-A, communicates it to the Banco de Portugal under 104.º: within 15 days of
the event. -/
def deveComunicarAquisicao (t : TipoSociedade) (abrangidaTituloXA : Bool) (capital capitalTotal votos votosTotal : Nat) :
    Prop :=
  t ≠ .outra ∧ abrangidaTituloXA = false ∧ (capitalTotal ≤ 10 * capital ∨ votosTotal ≤ 10 * votos)

/-- Period of that communication, by reference to 104.º n.º 1.

Source: DL 298/1992 [corpo] art. 196 n.º 2 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def comunicacaoAquisicaoATempo (C : Cal) (facto comunicacao : Date) : Prop :=
  emDias C facto comunicacao Law.Financeiro.RGICSF.prazo104

/-- Source: DL 298/1992 [corpo] art. 196 n.º 3 (vigor 2022-12-10). The CMVM also supervises the intermediation in financial instruments that
a foreign financial institution exercises in Portugal through services or a representative office. -/
def supervisaoTambemCMVM (sedeNoEstrangeiro prestaServicosOuEscritorio exerceIntermediacaoNoPais : Bool) : Bool :=
  sedeNoEstrangeiro && prestaServicosOuEscritorio && exerceIntermediacaoNoPais

/-! ## Crime and administrative offences (200, 207, 215, 218) -/

/-- Source: DL 298/1992 [corpo] art. 200 (vigor 2009-06-20). Receiving deposits or other repayable funds from the public as an activity,
for oneself or for others, without the necessary authorisation and outside the cases of 8.º n.º 3: prison up to 5 years.
Frame in days; the lower bound is the general minimum of prison. -/
def penaRececaoIlicita (atividadeDeRececaoDoPublico autorizado situacao8n3 : Bool) : Option (Nat × Nat) :=
  if atividadeDeRececaoDoPublico && !autorizado && !situacao8n3 then
    some (Law.Penal.Frames.prisonMin, 5 * Law.Penal.Frames.year)
  else none

/-- Source: DL 298/1992 [corpo] art. 207 n.º 1 (vigor 2018-08-01). Sanction and payment of the coima do not release the offender from the duty
omitted, if it can still be fulfilled. -/
def deverSubsiste (infracaoPorOmissao cumprimentoPossivel : Bool) : Bool := infracaoPorOmissao && cumprimentoPossivel

/-- Source: DL 298/1992 [corpo] art. 207 n.ºs 2, 3 (vigor 2018-08-01). The Banco de Portugal may order the offender to fulfil the duty, to stop
and to avoid the consequences. If the order is not fulfilled by `termo`, the frame of the especially serious offences
applies (before any raise under 211.º n.º 2). -/
def molduraInjuncao (coletivo : Bool) (termo : Date) (cumprida : Option Date) : Option Moldura :=
  match cumprida with
  | some d => if d ≤ termo then none else some (moldura true coletivo)
  | none => some (moldura true coletivo)

/-- Ignoring an order issued over a merely serious offence moves the offender to a frame with a higher minimum and a higher
maximum. -/
theorem injuncao_agrava (coletivo : Bool) (termo : Date) :
    ∃ m, molduraInjuncao coletivo termo none = some m ∧ (moldura false coletivo).min < m.min ∧
      (moldura false coletivo).max < m.max := by
  refine ⟨_, rfl, ?_⟩; cases coletivo <;> decide

structure Busca where
  domiciliaria : Bool
  /-- Office of a lawyer or statutory auditor, or a medical practice. -/
  escritorioAdvogadoROCOuConsultorio : Bool
  /-- The entity searched is supervised by the Banco de Portugal. -/
  supervisionada : Bool
  /-- Case of 126.º: well-founded suspicion of reserved activity by an entity without licence. -/
  situacao126 : Bool
  deriving DecidableEq, Repr

inductive Requisito
  | mandadoJudicial
  /-- Decreed and carried out by the investigating judge, on pain of nullity. -/
  | juizDeInstrucao
  | autorizacaoAutoridadeJudiciaria
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 215 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). What a search needs, if necessary to the case: nothing from a court
by default; the requirements for homes, for professional offices and for entities not supervised add up. -/
def requisitosBusca (b : Busca) : List Requisito :=
  (if b.domiciliaria then [.mandadoJudicial] else []) ++
  (if b.escritorioAdvogadoROCOuConsultorio then [.juizDeInstrucao] else []) ++
  (if !b.supervisionada && !b.situacao126 then [.autorizacaoAutoridadeJudiciaria] else [])

/-- Source: DL 298/1992 [corpo] art. 215 n.º 6 (vigor 1900-01-01). Equipment seized in a search that may hold information other than that on
clients, operations, accounts or prudential matters goes to the judicial authority, which authorises the search of the
data. -/
def pesquisaPrecisaAutoridadeJudiciaria (apreendidoEmBusca podeConterOutraInformacao : Bool) : Bool :=
  apreendidoEmBusca && podeConterOutraInformacao

/-- Source: DL 298/1992 [corpo] art. 215 n.ºs 3, 7 (vigor 1900-01-01). Duty to hand over: anyone, what is necessary to the case; a supervised
entity under inspection, unrestricted access to systems with information relevant to the tasks of the Banco de Portugal,
with copies. -/
def deveFacultar (necessarioAInstrucao supervisionadaEmInspecao relevanteParaBdP : Bool) : Bool :=
  necessarioAInstrucao || (supervisionadaEmInspecao && relevanteParaBdP)

/-- Conduct of a witness or expert called for the day number `dia`. -/
structure Convocado where
  dia : Nat
  compareceu : Bool
  /-- Day on which the absence was justified, if it was. -/
  justificacao : Option Nat
  /-- Appeared but refused, without justification, to testify or to act as expert. -/
  recusaInjustificada : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 218 n.º 1 (vigor 1900-01-01). Maximum of the pecuniary sanction (10 UC, with `uc` in cents) for who does not
appear and does not justify it on the same day or in the five following business days, or appears and refuses without
justification. -/
def sancaoMaxConvocado (uc : Nat) (c : Convocado) : Option Nat :=
  let faltaInjustificada := !c.compareceu &&
    (match c.justificacao with | some j => decide (addC pt.biz c.dia 5 < j) | none => true)
  if faltaInjustificada || (c.compareceu && c.recusaInjustificada) then some (10 * uc) else none

/-- Source: DL 298/1992 [corpo] art. 218 n.º 2 (vigor 1900-01-01). Last day to pay: 10 business days from notification; after it, enforced
collection. -/
def cobrancaCoerciva (notificacao : Nat) (pagamento : Option Nat) (hoje : Nat) : Prop :=
  addC pt.biz notificacao 10 < hoje ∧ ∀ p, pagamento = some p → addC pt.biz notificacao 10 < p

/-- Source: DL 298/1992 [corpo] art. 218 n.ºs 3, 4 (vigor 1900-01-01). Recorded statements are not transcribed; a copy is due to whoever among the
parties to the proceedings asks, within two business days (counted here from the request). -/
def copiaGravacaoATempo (requerimento entrega : Nat) : Prop := entrega ≤ addC pt.biz requerimento 2

/-- Source: DL 298/1992 [corpo] art. 218 n.º 5 (vigor 1900-01-01). Only on judicial challenge, and if essential to a good decision, may the court,
by a reasoned order, ask the Banco de Portugal for a transcription. -/
def transcricaoPodeSerPedida (impugnacaoJudicial essencial despachoFundamentado : Bool) : Bool :=
  impugnacaoJudicial && essencial && despachoFundamentado

end Law.Acts.DL_298_1992.P009
