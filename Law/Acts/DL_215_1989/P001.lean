import Law.Common
import Law.Civil.GeralObrigacoes
import Law.IRC.Base
import Law.IRC.Regimes
import Law.IRS.Incidencia

/-!
# DL 215/1989 (batch 001): transitional rules of 1989 and EBF arts. 9, 20-A, 22, 29 to 33 and 36

Formalized. Decree: 2, 3, 4, 7, 8. Annex (Estatuto dos Benefícios Fiscais): 9, 20-A, 22, 29, 30, 31, 32,
32-A, 32-B, 33, 36. None triaged. Whether these rules are still in force (art. 3 EBF and the extension acts)
is the subject of `Law/EBF/Sunset.lean`; art. 32, for instance, was revoked from 2014 by Lei 83-C/2013 art. 210.

## Units
Money is integer cents, rates and holdings milli-percent. A percentage of money is returned exact, multiplied
by the constant named in the docstring, not rounded (except the 65 % loss ceiling of art. 22, floored to the cent in
`Law.IRC.Base`). Periods of months and years end as in
`Law.Civil.GeralObrigacoes.addMonths`; periods in days use `Date.addDays` (the first day is not counted) and
are not moved when they end on a holiday. The date of entry into force of DL 215/89 is not in its text: parameter.

## Readings chosen
* Decree 2 n.º 2: "temporários e condicionados" is one class with both features or two classes (`Leitura2`).
  The definition qualifies the acquired rights of n.º 1, first part; benefits decided later and carried back
  (n.º 5) enter through the second part of n.º 1 without that test.
* Decree 7 and 8: "nos termos previstos" in DL 197-C/86 brings in its art. 4 n.os 2 and 3: at most 90 % of the
  collection each year, until the end of the fifth year after the goods enter into operation or the year they are sold.
* 20-A: the regime of art. 5 n.º 3 CIRS is taken with its 35 % test, which a deposit made at once always meets.
  "Após cinco anos" in that number is taken both ways (`Leitura5`); 20-A, which admits a contract of exactly five years,
  supports counting completed years (`cinco_anos_exatos`). 20-A n.º 2: the breach that removes the benefit is repayment
  before five years; repayment after five years but before a longer agreed term is not treated as a breach.
* 30 n.º 3 b) and 31 n.º 2 b): "essa entidade" is the non-resident entity that is held, since the holders are by
  hypothesis residents of Portugal. "Sem estabelecimento estável" is applied as written: n.º 3 b) does not reach an
  entity that has any establishment in Portugal (`limite_25_so_sem_ee`).
* 30 n.º 3 a) and 31 n.º 2 a) refer only to n.º 1 of art. 63-D LGT (the list), not to its n.º 5.
* 31 has no clause on income attributable to an establishment in Portugal, unlike 30 (`deposito_vs_emprestimo`).
* 32 n.º 3: "a alienante" is the SGPS that now sells, as the last part of the number (transformation) requires.
* 32-A n.º 4 cites art. 90 n.º 2 b) CIRC; tax benefits are in c) since Lei 2/2014. Only the order of deductions is
  concerned, and the collection available after earlier deductions is an input.
* 33 n.º 14 a): items 1 to 3 cumulative or alternative (`LeituraProva`).
* 33 n.º 14 c) 3): a document with a shorter validity and no reference year serves until its validity ends; the text gives
  only the rule for "o ano referido". In 2) "não anterior a três anos" is tested as operation not later than issue plus three years.
* 33 n.os 12, 15, 16 and 20 refer to n.º 1 or 2, revoked; the classes of entities they need are inputs.
* 36 n.º 1 refers to n.º 1 of art. 33, revoked too, but Lei 64-B/2011 art. 146 n.º 4 fixes that reference to the
  wording of 31 December 2011. Those conditions are an input.
* 36 n.º 2: "serviços internacionais" is taken as every sector other than industry and shipping.
* 36 n.º 5: the 50 % deduction applies to the whole collection, as written.
* 36 n.º 10: entities of the earlier regimes need the job and investment requirements, not the starting deadline.

## Findings
* `swap_leituras`: 30 n.º 2 exempts "os ganhos e os juros", but its establishment condition speaks only of
  "esses ganhos" (n.º 1 says "esses juros ou ganhos").

## Left out
Conversion tables of decree 2 n.º 1 e) (not in the article), international and code rules saved "sem prejuízo".
22 n.os 7, 8, 11 and 13: content of the CIRC articles referred to. 33 n.º 18 b) and the procedure for rebutting the presumption.
-/

namespace Law.Acts.DL_215_1989.P001
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.IRC.Regimes (lastDayMonthAfter)

local macro "lin" : tactic => `(tactic| ((try simp only [Cents, Rate] at *); omega))

def maxData (a b : Date) : Date := if a ≤ b then b else a
def minData (a b : Date) : Date := if a ≤ b then a else b

/-- Part of a credit `saldo` absorbed by the successive ceilings of a list of years. -/
def absorver (saldo : Int) : List Int → Int
  | [] => 0
  | l :: ls => min saldo (max l 0) + absorver (saldo - min saldo (max l 0)) ls

theorem absorver_limites (ls : List Int) : ∀ s : Int, 0 ≤ s → 0 ≤ absorver s ls ∧ absorver s ls ≤ s := by
  induction ls with
  | nil => intro s h; simp [absorver, h]
  | cons l ls ih =>
    intro s h
    have := ih (s - min s (max l 0)) (by omega)
    simp only [absorver]; omega

/-! ## Decree, art. 2: benefits acquired under the old taxes -/

def fim1988 : Date := ⟨1988, 12, 31⟩

/-- `cumulativa`: one class, benefits both temporary and conditional. `separada`: either feature is enough. -/
inductive Leitura2 | cumulativa | separada
  deriving DecidableEq, Repr

structure BeneficioAntigo where
  fonteInternacional : Bool
  fonteContratual : Bool
  temporario : Bool
  condicionado : Bool
  /-- Date on which the right was acquired, if it was. -/
  aquisicao : Option Date
  /-- Date of the request to the competent services, if any. -/
  pedido : Option Date
  /-- On 31 December 1988 the decision was pending because the file was still being prepared. -/
  pendenteDeInstrucao : Bool
  /-- A favourable decision was later given under the provisions on which the request was based. -/
  decisaoFavoravel : Bool

/-- Source: DL 215/1989 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Benefits that count as acquired rights: of international or contractual source, and "os benefícios temporários e condicionados" under either reading. -/
def BeneficioAntigo.direitoAdquirido (r : Leitura2) (b : BeneficioAntigo) : Bool :=
  b.fonteInternacional || b.fonteContratual ||
    match r with
    | .cumulativa => b.temporario && b.condicionado
    | .separada => b.temporario || b.condicionado

/-- Source: DL 215/1989 [decreto] art. 2 n.º 5 (vigor 1900-01-01). A benefit requested by 31 December 1988, whose decision was pending on the preparation of the file, is decided under the old provisions and the decision is carried back to 31 December 1988. -/
def BeneficioAntigo.reportado (b : BeneficioAntigo) : Bool :=
  (b.pedido.any fun d => decide (d ≤ fim1988)) && b.pendenteDeInstrucao && b.decisaoFavoravel

/-- Source: DL 215/1989 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Benefits kept on the terms on which they were granted: right acquired by 31 December 1988, or later decision carried back to that date. -/
def BeneficioAntigo.mantido (r : Leitura2) (b : BeneficioAntigo) : Bool :=
  (b.direitoAdquirido r && b.aquisicao.any fun d => decide (d ≤ fim1988)) || b.reportado

/-- The two readings of n.º 2 separate only benefits with exactly one of the two features and no special source. -/
theorem leituras_art2 (b : BeneficioAntigo) :
    b.direitoAdquirido .cumulativa ≠ b.direitoAdquirido .separada ↔
      b.fonteInternacional = false ∧ b.fonteContratual = false ∧ b.temporario ≠ b.condicionado := by
  rcases b with ⟨i, c, t, k, _, _, _, _⟩
  cases i <;> cases c <;> cases t <;> cases k <;> simp [BeneficioAntigo.direitoAdquirido]

/-- What the old benefit consisted of. -/
inductive Natureza
  /-- Higher costs (accelerated depreciation) or deductions from the taxable profit. -/
  | aumentoCustosOuDeducaoLucro
  /-- Exemption from a schedular tax and the corresponding complementary tax. -/
  | isencaoImpostoParcelar
  | isencaoMaisValias
  /-- Exemption from contribuição predial of an entity of art. 50 EBF; `concessao`: date of the grant (31 December 1988 if carried back by n.º 5). -/
  | isencaoPredialEntidadeArt50 (concessao : Date)
  | outra
  deriving DecidableEq

inductive Conversao
  /-- Takes effect in IRS or IRC under the legislation that applied to it. -/
  | efetivaEmIrsIrcPelaLeiAntiga
  | isencaoRendimentosIrsIrc
  | exclusaoGanhosIrsIrc
  | isencaoContribuicaoAutarquica
  /-- Equivalent benefit by the conversion tables annexed to the Statute. -/
  | tabelasDeConversao
  deriving DecidableEq

/-- Source: DL 215/1989 [decreto] art. 2 n.º 1 a) to e) (vigor 1900-01-01). Form taken in the new taxes by each kept benefit; e) is the residual case. `entrada`: entry into force of the decree. -/
def converter (entrada : Date) : Natureza → Conversao
  | .aumentoCustosOuDeducaoLucro => .efetivaEmIrsIrcPelaLeiAntiga
  | .isencaoImpostoParcelar => .isencaoRendimentosIrsIrc
  | .isencaoMaisValias => .exclusaoGanhosIrsIrc
  | .isencaoPredialEntidadeArt50 c =>
      if c < entrada then .isencaoContribuicaoAutarquica else .tabelasDeConversao
  | .outra => .tabelasDeConversao

inductive RegimeJuros
  /-- Treatment under imposto de capitais by the legislation in force on the given date. -/
  | impostoCapitaisEm (lei : Date)
  | regimeGeral
  deriving DecidableEq

/-- Source: DL 215/1989 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Interest on bonds in circulation on 31 December 1988 follows the imposto de capitais rules in force when they were issued (for art. 74 CIRS and arts. 69 and 75 CIRC). `reembolso`: date on which the bond left circulation. -/
def regimeJuros (emissao : Date) (reembolso : Option Date) : RegimeJuros :=
  if emissao ≤ fim1988 ∧ (reembolso.all fun d => decide (fim1988 < d)) then .impostoCapitaisEm emissao
  else .regimeGeral

/-- Source: DL 215/1989 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Interest of n.º 3 still enters the IRC taxable base, and then the conversion tables apply: (enters the base, tables apply). -/
def jurosNaMateriaColetavelIrc (emissao : Date) (reembolso : Option Date) : Bool × Bool :=
  (true, regimeJuros emissao reembolso != .regimeGeral)

/-! ## Decree, art. 3: late requests -/

/-- Source: DL 215/1989 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Situations that arose from 1 January 1989 to the entry into force must be the subject of a request within 60 days of the entry into force; `none`: other situations, outside the rule. -/
def prazoPedido (entrada situacao : Date) : Option Date :=
  if (⟨1989, 1, 1⟩ : Date) ≤ situacao ∧ situacao ≤ entrada then some (entrada.addDays 60) else none

/-- Source: DL 215/1989 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Start and end of the benefit for a request made on `pedido`: after the deadline it starts on the day of the request but ends when it would have ended if requested in time. `inicio`, `fim`: dates that correspond to a request in time (`none`: no end). -/
def vigenciaBeneficio (prazo pedido inicio : Date) (fim : Option Date) : Date × Option Date :=
  (if pedido ≤ prazo then inicio else pedido, fim)

/-- A late request only shortens the benefit: it starts strictly later and ends on the same day. -/
theorem pedido_tardio_so_encurta (prazo pedido inicio : Date) (f : Option Date) (h : inicio ≤ prazo)
    (hp : prazo < pedido) :
    inicio < (vigenciaBeneficio prazo pedido inicio f).1 ∧ (vigenciaBeneficio prazo pedido inicio f).2 = f := by
  have h1 : inicio.key ≤ prazo.key := h
  have h2 : prazo.key < pedido.key := hp
  have h3 : ¬ pedido ≤ prazo := fun x => by have : pedido.key ≤ prazo.key := x; omega
  simp only [vigenciaBeneficio, if_neg h3]
  exact ⟨show inicio.key < pedido.key by omega, trivial⟩

structure ImovelPoupancaEmigrante where
  /-- Date of the title of acquisition. -/
  titulo : Date
  aoAbrigoDoSistema : Bool
  isencaoJaRequerida : Bool
  pedido : Date

/-- Source: DL 215/1989 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Property bought by 31 December 1988 under "poupança-emigrante", with no exemption from contribuição predial requested: it may still be granted if requested within 180 days of the entry into force. Returns the date from which it takes effect (the title); from 1 January 1989 art. 3 of DL 442-C/88 applies (it continues, referred to contribuição autárquica). -/
def isencaoPredialEmigrante (entrada : Date) (i : ImovelPoupancaEmigrante) : Option Date :=
  if i.aoAbrigoDoSistema ∧ i.titulo ≤ fim1988 ∧ ¬ i.isencaoJaRequerida ∧ i.pedido ≤ entrada.addDays 180
  then some i.titulo else none

/-! ## Decree, art. 4 -/

inductive Titulo
  | obrigacao (dividaPublica : Bool)
  | tituloParticipacao
  | certificadoConsignacao
  | outro
  deriving DecidableEq

/-- Source: DL 215/1989 [decreto] art. 4 (vigor 1900-01-01). Income counted for IRS or IRC, times 100: 80 % for bonds other than public debt, participation securities and consignment certificates issued during 1989. -/
def rendimentoConsiderado (t : Titulo) (emissao : Date) (rendimento : Cents) : Int :=
  let abrangido : Bool := match t with
    | .obrigacao dp => !dp
    | .tituloParticipacao | .certificadoConsignacao => true
    | .outro => false
  if abrangido ∧ emissao.y = 1989 then 80 * rendimento else 100 * rendimento

/-! ## Decree, arts. 7 and 8: tax credit for investment -/

structure Investimento where
  inicio : Date
  /-- Date on which it was actually completed (art. 7 n.º 2); `none`: not completed. -/
  conclusao : Option Date
  /-- Covered by DL 197-C/86 and DL 161/87. -/
  contemplado : Bool
  valor : Cents
  /-- Value of the assets in progress on 31 December 1989. -/
  imobilizacoesEmCurso : Cents

/-- Source: DL 215/1989 [decreto] art. 7 n.os 1 and 2 (vigor 1989-10-31). Investment completed in 1988, or started by 31 December 1988 and completed in 1989, by the date on which completion really occurs. -/
def Investimento.noArt7 (i : Investimento) : Bool :=
  i.contemplado && i.conclusao.any fun c => c.y == 1988 || (c.y == 1989 && decide (i.inicio ≤ fim1988))

/-- Source: DL 215/1989 [decreto] art. 8 n.º 1 (vigor 1989-10-31). Investment started by 31 December 1988 and still in progress on 31 December 1989. -/
def Investimento.noArt8 (i : Investimento) : Bool :=
  i.contemplado && decide (i.inicio ≤ fim1988) && i.conclusao.all fun c => decide (1989 < c.y)

/-- Credit, times 100. Source: DL 215/1989 [decreto] art. 7 n.º 1 (vigor 1989-10-31), art. 8 n.º 1 (vigor 1989-10-31). 4 % of the value of the investment (art. 7) or of the assets in progress on 31 December 1989 (art. 8). -/
def Investimento.credito (i : Investimento) : Int :=
  if i.noArt7 then 4 * i.valor else if i.noArt8 then 4 * i.imobilizacoesEmCurso else 0

/-- Total deducted, times 100. Source: DL 215/1989 [decreto] art. 7 n.os 1 and 3 (vigor 1989-10-31), art. 8 n.os 1 and 2 (vigor 1989-10-31). The credit is deducted from the IRS or IRC collection of the period in which the goods enter into operation and, if that is not enough, of the next five years or until the year the goods are sold (DL 197-C/86 art. 4 n.º 3, through art. 6 of this decree and art. 19 of DL 442-B/88), up to 90 % of each collection (art. 4 n.º 2). `coletas` starts with the year of entry into operation; for IRS each is the collection after the deductions of art. 80 n.os 1 to 3 CIRS in proportion to the net income of categories C and D (art. 6 n.os 1 and 2). `venda`: years from entry into operation to the sale. -/
def Investimento.deduzido (i : Investimento) (coletas : List Cents) (venda : Option Nat) : Int :=
  let anos := match venda with
    | none => 6
    | some k => min 6 (k + 1)
  absorver i.credito ((coletas.take anos).map fun c => 90 * c)

/-- No investment is in both articles, and one covered, started by 31 December 1988 and not completed before 1988, is in one of them. -/
theorem art7_art8_particao (i : Investimento) :
    ¬ (i.noArt7 = true ∧ i.noArt8 = true) ∧
    (i.contemplado = true → i.inicio ≤ fim1988 → (∀ c, i.conclusao = some c → 1988 ≤ c.y) →
      i.noArt7 = true ∨ i.noArt8 = true) := by
  rcases i with ⟨ini, c, k, v, e⟩
  cases c with
  | none =>
    simp only [Investimento.noArt7, Investimento.noArt8]
    exact ⟨by simp, fun h1 h2 _ => by simp [h1, h2]⟩
  | some c =>
    simp only [Investimento.noArt7, Investimento.noArt8]
    refine ⟨by simp; intros; omega, fun h1 h2 h3 => ?_⟩
    have := h3 c rfl
    simp [h1, h2]; omega

/-- An investment begun in 1989 and completed in 1989 or later has no credit under these articles. -/
theorem iniciado_em_1989_sem_credito (i : Investimento) (h : fim1988 < i.inicio)
    (hc : ∀ c, i.conclusao = some c → 1989 ≤ c.y) : i.credito = 0 := by
  have h' : ¬ i.inicio ≤ fim1988 := fun x => by
    have a : fim1988.key < i.inicio.key := h
    have b : i.inicio.key ≤ fim1988.key := x
    omega
  have h7 : i.noArt7 = false := by
    cases hq : i.conclusao with
    | none => simp [Investimento.noArt7, hq]
    | some c => have := hc c hq; simp [Investimento.noArt7, hq, h']; intro; omega
  simp [Investimento.credito, h7, Investimento.noArt8, h']

/-! ## Annex, art. 9 -/

/-- Source: DL 215/1989 [anexo] art. 9 (vigor 2008-07-01). Last day for the holder of a tax benefit to declare that the situation of fact or law on which it was based has ceased: 30 days from the cessation; `none`: no duty, the cessation being known to the administration of its own motion. -/
def prazoDeclararCessacao (cessacao : Date) (conhecimentoOficioso : Bool) : Option Date :=
  if conhecimentoOficioso then none else some (cessacao.addDays 30)

/-! ## Annex, art. 20-A: long-term savings -/

/-- `estrita`: "após cinco e antes de oito anos" and "depois dos primeiros oito anos" leave out the anniversaries.
`anosCompletos`: the fifth and eighth anniversaries open the respective bracket. -/
inductive Leitura5 | estrita | anosCompletos
  deriving DecidableEq, Repr

structure Aplicacao where
  sujeitoPassivoIRS : Bool
  /-- Deposit or other investment in a financial institution, or public debt security. -/
  tipoAbrangido : Bool
  contrato : Date
  /-- Date until which the contract immobilises the capital. -/
  imobilizadoAte : Date
  /-- The contract sets the payment of the remuneration at the end of the agreed period. -/
  remuneracaoNoFinal : Bool
  /-- Date of the actual repayment of the capital. -/
  reembolso : Date
  /-- Amounts invested in the first half of the contract, and in all. -/
  entregasPrimeiraMetade : Cents
  entregas : Cents

/-- Source: DL 215/1989 [anexo] art. 20-A n.º 1 (vigor 2015-01-01). Conditions fixed in the contract: capital immobilised for at least five years and remuneration due at the end of the period, for IRS taxpayers and the listed products. -/
def Aplicacao.contratoElegivel (a : Aplicacao) : Bool :=
  a.sujeitoPassivoIRS && a.tipoAbrangido && decide (addYears a.contrato 5 ≤ a.imobilizadoAte) && a.remuneracaoNoFinal

/-- Fifths of the income left out of tax by duration. Source: Lei 82-E/2014 [anexo] art. 5 n.º 3 a) and b) (vigor 2023-01-01). -/
def quintosPorDuracao (r : Leitura5) (contrato fim : Date) : Nat :=
  match r with
  | .estrita =>
      if addYears contrato 8 < fim then 3
      else if addYears contrato 5 < fim ∧ fim < addYears contrato 8 then 1 else 0
  | .anosCompletos =>
      if addYears contrato 8 ≤ fim then 3 else if addYears contrato 5 ≤ fim then 1 else 0

/-- Source: DL 215/1989 [anexo] art. 20-A n.os 1 and 2 (vigor 2015-01-01). Fifths of the income excluded from tax under art. 5 n.º 3 CIRS; none if the capital is repaid in breach of the five-year immobilisation. -/
def Aplicacao.quintosExcluidos (r : Leitura5) (a : Aplicacao) : Nat :=
  if a.contratoElegivel ∧ addYears a.contrato 5 ≤ a.reembolso ∧
      Law.IRS.Incidencia.firstHalfTest a.entregasPrimeiraMetade a.entregas
  then quintosPorDuracao r a.contrato a.reembolso else 0

private theorem key_irrefl (d : Date) : ¬ d < d := Nat.lt_irrefl d.key

/-- A contract of exactly five years, paid in at once, meets 20-A ("período mínimo de cinco anos"). The strict reading of the regime referred to ("após cinco … anos") would leave it without any benefit; counting completed years gives one fifth, so only that reading gives effect to the five-year minimum of 20-A. -/
theorem cinco_anos_exatos (a : Aplicacao) (h1 : a.contratoElegivel = true)
    (h2 : a.reembolso = addYears a.contrato 5) (h3 : a.entregasPrimeiraMetade = a.entregas)
    (h4 : 0 ≤ a.entregas) :
    a.quintosExcluidos .estrita = 0 ∧ a.quintosExcluidos .anosCompletos = 1 := by
  have t : Law.IRS.Incidencia.firstHalfTest a.entregasPrimeiraMetade a.entregas = true := by
    simp only [Law.IRS.Incidencia.firstHalfTest, h3, decide_eq_true_eq]; lin
  have l : addYears a.contrato 5 < addYears a.contrato 8 :=
    Law.Civil.GeralObrigacoes.addMonths_strict a.contrato (by omega)
  have n1 : ¬ addYears a.contrato 8 < addYears a.contrato 5 := Nat.lt_asymm l
  have n2 : ¬ addYears a.contrato 8 ≤ addYears a.contrato 5 := Nat.not_le_of_lt l
  have r : addYears a.contrato 5 ≤ addYears a.contrato 5 := Nat.le_refl _
  constructor <;> simp [Aplicacao.quintosExcluidos, quintosPorDuracao, h1, h2, t, n1, n2, r, key_irrefl]

/-! ## Annex, art. 22: collective investment undertakings -/

/-- An item of income of the undertaking with the expenses linked to it. -/
structure Rendimento where
  valor : Cents
  gastosLigados : Cents
  /-- Income of art. 5, 8 or 10 CIRS (capital, rents, capital gains). -/
  cat5_8_10 : Bool
  /-- Paid by an entity resident in a territory on the list of clearly more favourable tax regimes. -/
  origemListada : Bool

structure ContasOIC where
  /-- Net result of the year under the applicable accounting rules. -/
  resultadoLiquido : Cents
  rendimentos : List Rendimento
  /-- Expenses of art. 23-A CIRC not already among `gastosLigados`. -/
  gastos23A : Cents
  /-- Income (discounts included) and expenses from management and other fees reverting to the undertakings. -/
  rendimentosComissoes : Cents
  gastosComissoes : Cents

/-- Source: DL 215/1989 [anexo] art. 22 n.º 3 (vigor 2024-06-29). Income left out of the taxable profit: that of arts. 5, 8 and 10 CIRS, unless it comes from entities in a listed territory. -/
def Rendimento.desconsiderado (r : Rendimento) : Bool := r.cat5_8_10 && !r.origemListada

/-- Source: DL 215/1989 [anexo] art. 22 n.os 2 and 3 (vigor 2024-06-29). Taxable profit: net result without the disregarded income and the expenses linked to it, the expenses of art. 23-A CIRC, and the income and expenses of fees. -/
def ContasOIC.lucroTributavel (c : ContasOIC) : Int :=
  c.resultadoLiquido
    - ((c.rendimentos.filter Rendimento.desconsiderado).map fun r => (r.valor - r.gastosLigados : Int)).sum
    + c.gastos23A - (c.rendimentosComissoes - c.gastosComissoes)

/-- Source: DL 215/1989 [anexo] art. 22 n.os 4 and 5 (vigor 2024-06-29). Taxable base: taxable profit less earlier losses under art. 52 n.os 1 and 2 CIRC (at most 65 % of the profit), and zero when there is no profit. -/
def materiaOIC (prejuizos lucro : Int) : Int := max 0 (Law.IRC.Base.mc false prejuizos lucro)

/-- IRC due, times 100 000. Source: DL 215/1989 [anexo] art. 22 n.os 1, 5, 6 and 8 (vigor 2024-06-29). Undertakings formed and operating under national law: general rate of art. 87 n.º 1 CIRC (`taxa`) on the taxable base, no municipal or state surtax, plus autonomous taxation (`autonoma`, same unit). `none`: not formed and operating under national law, outside the article. -/
def ircOIC (leiNacional : Bool) (taxa : Rate) (prejuizos autonoma : Int) (c : ContasOIC) : Option Int :=
  if leiNacional then some (taxa * materiaOIC prejuizos c.lucroTributavel + autonoma) else none

/-- Source: DL 215/1989 [anexo] art. 22 n.º 9 (vigor 2024-06-29). Tax period for civil year `ano`: the civil year, cut at the start of activity and at its cessation when they fall in that year; `none`: a year before the start or after the cessation. -/
def periodoOIC (ano : Nat) (inicioAtividade : Date) (cessacao : Option Date) : Option (Date × Date) :=
  if ano < inicioAtividade.y ∨ (cessacao.any fun c => decide (c.y < ano)) then none else some
  (if inicioAtividade.y = ano then inicioAtividade else ⟨ano, 1, 1⟩,
   match cessacao with
   | some c => if c.y = ano then c else ⟨ano, 12, 31⟩
   | none => ⟨ano, 12, 31⟩)

/-- Source: DL 215/1989 [anexo] art. 22 n.os 11 and 12 (vigor 2024-06-29). Last day to pay the tax of year `ano`: that of the return of art. 120 CIRC, i.e. the end of May of the next year, or the end of the third month after cessation of activity in that year; the second term also applies to the year before the cessation if its return was not yet due then (art. 120 n.º 3 CIRC). -/
def prazoPagamentoOIC (ano : Nat) (cessacao : Option Date) : Date :=
  match cessacao with
  | some c =>
      if c.y = ano ∨ (c.y = ano + 1 ∧ c ≤ ⟨ano + 1, 5, 31⟩) then lastDayMonthAfter c 3 else ⟨ano + 1, 5, 31⟩
  | none => ⟨ano + 1, 5, 31⟩

/-- Source: DL 215/1989 [anexo] art. 22 n.º 10 (vigor 2024-06-29). IRC withheld at source on income of an undertaking of n.º 1: none; any other taxpayer keeps its own withholding. -/
def retencaoNaFonte (oicDoN1 : Bool) (retencaoNormal : Int) : Int := if oicDoN1 then 0 else retencaoNormal

inductive Sede
  | portugal
  | uniaoEuropeia
  /-- `cooperacao`: duty of administrative cooperation on information and recovery equivalent to that of the EU. -/
  | eee (cooperacao : Bool)
  | terceiro
  deriving DecidableEq

inductive OperacaoOIC | fusao | cisao | subscricaoEmEspecie | outra
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 22 n.os 7 and 14 (vigor 2024-06-29). Mergers, divisions and subscriptions in kind between undertakings follow arts. 73, 74, 76 and 78 CIRC if every entity involved has its seat, effective management or domicile in Portugal, the EU or an EEA state with equivalent cooperation. -/
def regimeNeutralidade (op : OperacaoOIC) (entidades : List Sede) : Bool :=
  op != .outra && entidades.all fun
    | .portugal | .uniaoEuropeia => true
    | .eee c => c
    | .terceiro => false

inductive Devedor | organismo | gestora (gereEsteOrganismo : Bool) | outro
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 22 n.º 15 (vigor 2024-06-29). Amount of the undertaking's tax debt that may be claimed from each person: all of it from the undertaking and, jointly and severally, from the entity that manages it. -/
def exigivel (divida : Cents) : Devedor → Cents
  | .organismo => divida
  | .gestora g => if g then divida else 0
  | .outro => 0

/-- Source: DL 215/1989 [anexo] art. 22 n.º 16 (vigor 2024-06-29). In an undertaking divided into autonomous compartments the rules apply to each one: the taxable base is the sum of those of the compartments, given as (earlier losses, profit). -/
def materiaCompartimentos (cs : List (Int × Int)) : Int := (cs.map fun c => materiaOIC c.1 c.2).sum

/-- The loss of one compartment does not offset the profit of another in the year: without earlier losses the separate bases add up to at least that of an undivided undertaking with the same total. -/
theorem compartimentos_nao_compensam (lucros : List Int) :
    materiaOIC 0 lucros.sum ≤ materiaCompartimentos (lucros.map fun l => (0, l)) := by
  have base (l : Int) : materiaOIC 0 l = max 0 l := by
    have := Law.IRC.Base.ded_bounds false 0 l
    simp only [materiaOIC, Law.IRC.Base.mc]; omega
  induction lucros with
  | nil => simp [materiaCompartimentos, base]
  | cons l ls ih =>
    simp only [materiaCompartimentos, List.map_cons, List.sum_cons, base] at ih ⊢
    omega

/-! ## Annex, art. 29 -/

/-- Source: DL 215/1989 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Taxable income of a public entity of art. 9 CIRC from financing companies with funds borrowed for that purpose from credit institutions: interest and other capital income of the year from those operations less the interest due to the institutions. `none`: other operations. No withholding; the tax is assessed in the periodic return. -/
def baseFinanciamento (entidadeArt9 fundosEmprestadosParaEsseFim : Bool) (rendimentos jurosDevidos : Cents) :
    Option Cents :=
  if entidadeArt9 && fundosEmprestadosParaEsseFim then some (rendimentos - jurosDevidos) else none

/-- Source: DL 215/1989 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Taxable income of the State, through the Treasury, from its financial investments: capital income of the year less the interest due on the accounts held in its bank-like services. -/
def baseTesouro (rendimentosAplicacoes jurosDasContas : Cents) : Cents := rendimentosAplicacoes - jurosDasContas

structure CobrancaTesouro where
  retencaoSobreAplicacoes : Bool
  /-- The holders of the accounts still suffer withholding on the interest the State pays them. -/
  retencaoSobreJurosDasContas : Bool
  entregaAte : Date
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Collection in the case of n.º 2 for year `exercicio`: separate taxation, no withholding on the State's income, tax handed over by 15 January of the next year, withholding kept on the interest paid on the accounts. -/
def cobrancaTesouro (exercicio : Nat) : CobrancaTesouro := ⟨false, true, ⟨exercicio + 1, 1, 15⟩⟩

/-! ## Annex, arts. 30 and 31: non-resident financial institutions -/

structure NaoResidente where
  instituicaoFinanceira : Bool
  instituicaoCredito : Bool
  /-- Resident or domiciled in a territory of the list of art. 63-D n.º 1 LGT. -/
  territorioListado : Bool
  /-- Has some permanent establishment in Portugal. -/
  temEEemPortugal : Bool
  /-- Direct or indirect holding by entities resident in Portugal, in milli-percent. -/
  detidaPorResidentes : Rate
  /-- Resident in another EU state, in an EEA state bound to equivalent tax cooperation, or in a state with a double-taxation convention in force that provides for exchange of information. -/
  estadoCooperante : Bool

/-- Source: DL 215/1989 [anexo] art. 30 n.º 3 (vigor 1900-01-01), art. 31 n.º 2 (vigor 1900-01-01). Holders without the exemption: a) those in a listed territory; b) entities without establishment in Portugal held for more than 25 % by residents, unless resident in a cooperating state. -/
def NaoResidente.excluida (e : NaoResidente) : Bool :=
  e.territorioListado || (!e.temEEemPortugal && decide (25000 < e.detidaPorResidentes) && !e.estadoCooperante)

inductive Contraparte
  | instituicaoCreditoResidente
  /-- The State through IGCP. -/
  | estadoIGCP
  /-- Instituto de Gestão de Fundos de Capitalização da Segurança Social, for itself or for its funds. -/
  | igfcss
  | outra
  deriving DecidableEq

inductive Operacao | emprestimo | swap | forward | conexaSwapForward
  deriving DecidableEq

inductive TipoRendimento | juro | ganho
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 30 n.os 1 and 3 (vigor 1900-01-01). IRC exemption of interest on loans to resident credit institutions and of gains on swaps with them, if "esses juros ou ganhos" are not attributable to an establishment of the lender in Portugal (`imputavelEE`). -/
def isento30n1 (e : NaoResidente) (op : Operacao) (t : TipoRendimento) (cp : Contraparte) (imputavelEE : Bool) : Bool :=
  e.instituicaoFinanceira && !e.excluida && cp == .instituicaoCreditoResidente && !imputavelEE &&
    ((op == .emprestimo && t == .juro) || (op == .swap && t == .ganho))

/-- Literal text. Source: DL 215/1989 [anexo] art. 30 n.os 2 and 3 (vigor 1900-01-01). IRC exemption of gains and interest on swaps, forwards and connected operations with the State (IGCP) or IGFCSS, "desde que esses ganhos não sejam imputáveis a estabelecimento estável": the condition names only the gains. -/
def isento30n2 (e : NaoResidente) (op : Operacao) (t : TipoRendimento) (cp : Contraparte) (imputavelEE : Bool) : Bool :=
  e.instituicaoFinanceira && !e.excluida && (cp == .estadoIGCP || cp == .igfcss) && op != .emprestimo &&
    !(t == .ganho && imputavelEE)

/-- The same number if "esses ganhos" is read as covering the interest too. -/
def isento30n2Coerente (e : NaoResidente) (op : Operacao) (t : TipoRendimento) (cp : Contraparte) (imputavelEE : Bool) : Bool :=
  isento30n2 e op t cp imputavelEE && !imputavelEE

/-- FINDING. The two readings of 30 n.º 2 differ exactly for interest attributable to an establishment in Portugal: exempt on the words, taxed if the condition is extended to interest as in n.º 1. -/
theorem swap_leituras (e : NaoResidente) (op : Operacao) (t : TipoRendimento) (cp : Contraparte) (ee : Bool) :
    isento30n2 e op t cp ee ≠ isento30n2Coerente e op t cp ee ↔
      t = .juro ∧ ee = true ∧ e.instituicaoFinanceira = true ∧ e.excluida = false ∧
        (cp = .estadoIGCP ∨ cp = .igfcss) ∧ op ≠ .emprestimo := by
  unfold isento30n2Coerente isento30n2
  cases e.instituicaoFinanceira <;> cases e.excluida <;> cases op <;> cases t <;> cases cp <;> cases ee <;> decide

/-- Source: DL 215/1989 [anexo] art. 31 n.os 1 and 2 (vigor 1900-01-01). IRC exemption of interest on time deposits made by non-resident credit institutions with establishments authorised to receive them. Attribution to an establishment in Portugal (`_imputavelEE`) is not mentioned. -/
def isento31 (e : NaoResidente) (depositoAPrazo depositarioAutorizado _imputavelEE : Bool) : Bool :=
  e.instituicaoCredito && !e.excluida && depositoAPrazo && depositarioAutorizado

/-- Interest attributable to the Portuguese branch of a foreign credit institution is exempt, on the words of 31, when it comes from a time deposit and never, under 30 n.º 1, when it comes from a loan to the same bank. -/
theorem deposito_vs_emprestimo (e : NaoResidente) (h1 : e.instituicaoCredito = true) (h2 : e.excluida = false) :
    isento31 e true true true = true ∧
      isento30n1 e .emprestimo .juro .instituicaoCreditoResidente true = false := by
  simp [isento31, isento30n1, h1, h2]

/-- The 25 % limit does not reach an entity with any establishment in Portugal, however much of it residents own. -/
theorem limite_25_so_sem_ee (e : NaoResidente) (h : e.temEEemPortugal = true) :
    e.excluida = e.territorioListado := by
  simp [NaoResidente.excluida, h]

/-! ## Annex, art. 32: holding companies (SGPS) -/

structure SociedadeGestora where
  /-- SGPS governed by DL 495/88. -/
  sgps : Bool
  /-- Seat or effective management in Portugal. -/
  sedeOuDirecaoEmPortugal : Bool
  /-- Formed under the law of another EU member state. -/
  direitoOutroEstadoUE : Bool
  /-- Management of holdings in other companies is its only contractual object. -/
  objetoUnicoGestaoParticipacoes : Bool
  /-- Meets the other requirements of companies governed by DL 495/88. -/
  demaisRequisitos : Bool

/-- Source: DL 215/1989 [anexo] art. 32 n.º 9 (vigor 1900-01-01). Companies to which n.os 2 and 3 apply: SGPS, and companies of another EU member state's law with seat or effective management in Portugal, holding management as only object and the remaining requirements. -/
def SociedadeGestora.abrangida (s : SociedadeGestora) : Bool :=
  s.sgps || (s.sedeOuDirecaoEmPortugal && s.direitoOutroEstadoUE && s.objetoUnicoGestaoParticipacoes && s.demaisRequisitos)

structure ParteCapital where
  aquisicao : Date
  transmissao : Date
  /-- Bought from an entity with special relations (art. 63 n.º 4 CIRC). -/
  compradaARelacionada : Bool
  /-- Bought from an entity domiciled, seated or managed in a territory on the list of more favourable regimes. -/
  compradaEmTerritorioListado : Bool
  /-- Bought from a resident entity under a special tax regime. -/
  compradaARegimeEspecial : Bool
  /-- Date on which the seller was transformed from a company to which n.º 2 did not apply. -/
  transformacao : Option Date

/-- Source: DL 215/1989 [anexo] art. 32 n.º 3, first part (vigor 1900-01-01). Shares bought from a related entity, from one in a listed territory or from a resident under a special regime, and held by the seller for less than three years. -/
def ParteCapital.origemSuspeita (p : ParteCapital) : Bool :=
  (p.compradaARelacionada || p.compradaEmTerritorioListado || p.compradaARegimeEspecial) &&
    decide (p.transmissao < addYears p.aquisicao 3)

/-- Source: DL 215/1989 [anexo] art. 32 n.º 3, last part (vigor 1900-01-01). The seller results from the transformation of a company outside n.º 2, and less than three years passed between transformation and transfer. -/
def ParteCapital.transformacaoRecente (p : ParteCapital) : Bool :=
  p.transformacao.any fun t => decide (p.transmissao < addYears t 3)

inductive Componente | maisValia | menosValia | encargosFinanceiros
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 32 n.os 2 and 3 (vigor 1900-01-01). Does the component enter the taxable profit? Not when the shares were held for at least one year, save for n.º 3: the first part brings back gains and financial charges, the part on transformation only gains. Losses are never named in n.º 3. -/
def concorreParaLucro (s : SociedadeGestora) (p : ParteCapital) (c : Componente) : Bool :=
  !(s.abrangida && decide (addYears p.aquisicao 1 ≤ p.transmissao)) ||
    match c with
    | .maisValia => p.origemSuspeita || p.transformacaoRecente
    | .encargosFinanceiros => p.origemSuspeita
    | .menosValia => false

/-- Asymmetry of n.º 3: for shares held at least a year, whenever the exception applies the gain is taxed and a loss on the same shares would still not count; and a recent transformation alone taxes the gain without allowing the charges. -/
theorem assimetria_sgps (s : SociedadeGestora) (p : ParteCapital) (hs : s.abrangida = true)
    (h1 : addYears p.aquisicao 1 ≤ p.transmissao) :
    concorreParaLucro s p .menosValia = false ∧
    (concorreParaLucro s p .maisValia = true ↔ p.origemSuspeita = true ∨ p.transformacaoRecente = true) ∧
    (p.origemSuspeita = false → concorreParaLucro s p .encargosFinanceiros = false) := by
  refine ⟨by simp [concorreParaLucro, hs, h1], by simp [concorreParaLucro, hs, h1], fun h => ?_⟩
  simp [concorreParaLucro, hs, h1, h]

/-! ## Annex, art. 32-A: venture capital -/

/-- Source: DL 215/1989 [anexo] art. 32-A n.º 3 (vigor 1900-01-01). Amount a venture capital company may deduct: the sum used in investments in companies with potential for growth and appreciation, up to the sum of its IRC collections of the five preceding years. -/
def limiteSCR (coletasAnteriores : List Cents) (investido : Cents) : Cents :=
  max 0 (min investido (coletasAnteriores.take 5).sum)

/-- Source: DL 215/1989 [anexo] art. 32-A n.os 3 and 4 (vigor 1900-01-01). Deduction from the collection of the year of the investment, up to its amount, and of the rest in the next five years. `coletasAnteriores` from the latest backwards; `coletas` from the year of the investment on. -/
def deduzidoSCR (coletasAnteriores : List Cents) (investido : Cents) (coletas : List Cents) : Int :=
  absorver (limiteSCR coletasAnteriores investido) (coletas.take 6)

/-- The total over the six years never exceeds the investment or the five earlier collections; a company with no collection in those years, such as a new one, deducts nothing whatever it invests. -/
theorem deducao_scr (ant : List Cents) (inv : Cents) (cs : List Cents) (h : 0 ≤ inv) :
    deduzidoSCR ant inv cs ≤ inv ∧ ((ant.take 5).sum ≤ 0 → deduzidoSCR ant inv cs = 0) := by
  have := absorver_limites (cs.take 6) (limiteSCR ant inv) (by unfold limiteSCR; lin)
  unfold deduzidoSCR
  unfold limiteSCR at *
  constructor
  · lin
  · intro h0; lin

inductive Investidor
  | socioUnipessoalICR
  /-- Informal investor of a vehicle company certified under COMPETE. -/
  | informalVeiculoCOMPETE
  /-- Individual informal investor certified by IAPMEI under FINICIA. -/
  | informalFINICIA
  | outro
  deriving DecidableEq

structure InvestimentoRisco where
  /-- Cash contributed to subscribe or buy shares, or as supplementary or accessory capital. -/
  entradasEmDinheiro : Cents
  /-- The company actually uses it in investments with potential for growth and appreciation. -/
  usadasEmCrescimento : Bool
  sociedadeCotada : Bool
  controladaPorSociedades : Bool
  /-- The investment is made in a venture capital company or fund. -/
  emSCRouFundo : Bool
  /-- Company regulated by Banco de Portugal or Instituto de Seguros de Portugal. -/
  reguladaBdPouISP : Bool

/-- Source: DL 215/1989 [anexo] art. 32-A n.º 7 (vigor 1900-01-01). Amount invested: cash contributions that the company really uses in investments with potential for growth. -/
def InvestimentoRisco.valorInvestido (i : InvestimentoRisco) : Cents :=
  if i.usadasEmCrescimento then i.entradasEmDinheiro else 0

/-- Source: DL 215/1989 [anexo] art. 32-A n.º 6 (vigor 1900-01-01). Investments without the deduction: listed companies and companies under majority control of other companies, except venture capital companies and funds; and companies regulated by Banco de Portugal or the insurance regulator. -/
def InvestimentoRisco.excluido (i : InvestimentoRisco) : Bool :=
  ((i.sociedadeCotada || i.controladaPorSociedades) && !i.emSCRouFundo) || i.reguladaBdPouISP

/-- Deduction from the IRS collection of the year, times 100. Source: DL 215/1989 [anexo] art. 32-A n.os 5 and 6 (vigor 1900-01-01). 20 % of the amount invested by the listed investors (or by the single-member ICR company of which they are members), up to 15 % of the collection. -/
def deducaoInvestidor (v : Investidor) (is : List InvestimentoRisco) (coleta : Cents) : Int :=
  if v = .outro then 0
  else min (20 * ((is.filter fun i => !i.excluido).map InvestimentoRisco.valorInvestido).sum) (15 * max 0 coleta)

/-! ## Annex, art. 32-B: Schuldscheindarlehen -/

structure EmprestimoSchuldschein where
  /-- Contract concluded by IGCP in the name and on behalf of the Republic. -/
  celebradoPeloIGCP : Bool
  credorNaoResidente : Bool
  /-- The loan is attributed to an establishment of the creditor in Portugal. -/
  imputadoEE : Bool
  pagamento : Date
  /-- When IGCP did not know the beneficial owner on the payment date: the date on which it came to know. -/
  conhecimentoPosterior : Option Date
  /-- Date on which IGCP verified non-residence and absence of establishment, if it did. -/
  verificacao : Option Date

/-- Source: DL 215/1989 [anexo] art. 32-B n.º 2 (vigor 1900-01-01). Last day for the verification by IGCP: the payment date or, if the beneficial owner was not known then, 60 days after he became known. -/
def EmprestimoSchuldschein.prazoVerificacao (e : EmprestimoSchuldschein) : Date :=
  match e.conhecimentoPosterior with
  | none => e.pagamento
  | some c => c.addDays 60

/-- Source: DL 215/1989 [anexo] art. 32-B n.os 1 and 2 (vigor 1900-01-01). IRS or IRC exemption of the interest: creditor non-resident without an establishment in Portugal to which the loan is attributed, verified by IGCP in time. -/
def EmprestimoSchuldschein.isento (e : EmprestimoSchuldschein) : Bool :=
  e.celebradoPeloIGCP && e.credorNaoResidente && !e.imputadoEE &&
    e.verificacao.any fun v => decide (v ≤ e.prazoVerificacao)

/-! ## Annex, art. 33: free zones of Madeira and Santa Maria -/

/-- Position of a person towards the Portuguese territory. "Fora": in Portugal, outside the free zones. -/
inductive Localizacao
  | residenteFora
  /-- Establishment outside the free zones of a non-resident. -/
  | eeFora
  | instaladaZF
  /-- Establishment of a non-resident located in the free zone. -/
  | eeNaZF
  | naoResidente
  deriving DecidableEq, Repr

def Localizacao.emPortugalFora : Localizacao → Bool
  | .residenteFora | .eeFora => true
  | _ => false

/-- Source: DL 215/1989 [anexo] art. 33 n.º 13 (vigor 2012-05-15). Resident in Portugal for this article: so qualified by CIRS or CIRC and not resident of another state under a double-taxation convention. -/
def residenteParaArt33 (residentePelosCodigos residenteNoutroEstadoPorConvencao : Bool) : Bool :=
  residentePelosCodigos && !residenteNoutroEstadoPorConvencao

inductive Rendimento33
  /-- n.º 4: interest on loans taken by an entity of the zone. -/
  | juros (mutuariaNaZF destinoInvestimentoEFuncionamentoNaZF : Bool) (mutuante : Localizacao)
  /-- n.º 5 a): grant or temporary transfer of industrial property and similar rights, technical assistance, know-how. -/
  | direitosOuAssistencia (titular : Localizacao) (respeitaAtividadeNaZF : Bool)
  /-- n.º 5 b): services due by an entity installed in the zone. -/
  | servicos (titular : Localizacao) (devedorNaZF respeitaAtividadeNaZF : Bool)
  /-- n.º 7: paid by an off-shore trust company or branch of the zone to users of its services. -/
  | trust (pagoPorTrustDaZF : Bool) (utente : Localizacao)
  /-- n.º 8: pay of the crew, as such, of a ship in the international register of Madeira or Santa Maria. -/
  | tripulante (registoInternacional registoValido remuneracaoNessaQualidade : Bool)

/-- Income obtained in Portugal outside the free zones. -/
structure Origem33 where
  /-- n.º 10 a): income of art. 18 CIRS or art. 4 n.º 3 and following CIRC, obtained outside the free zones. -/
  territorialPelosCodigos : Bool
  /-- n.º 10 a): national public debt, securities of the Autonomous Regions, municipalities, public institutes or funds, and others classified as public funds. -/
  fundosPublicos : Bool
  /-- n.º 10 b): for income from services, the recipients of the service. -/
  destinatariosServico : List Localizacao

/-- Source: DL 215/1989 [anexo] art. 33 n.º 10 (vigor 2012-05-15). Income outside every exemption of the earlier numbers because obtained in Portugal outside the zones, including services to residents or to establishments there, unless the recipient is installed in the zones. -/
def Origem33.excluida (o : Origem33) : Bool :=
  o.territorialPelosCodigos || o.fundosPublicos || o.destinatariosServico.any Localizacao.emPortugalFora

/-- Source: DL 215/1989 [anexo] art. 33 n.os 4, 5, 7 and 8 (vigor 2012-05-15). Conditions of each exemption from IRS or IRC, before n.º 10. Lenders of n.º 4 and users of n.º 7 may also be entities of the zones; holders of n.º 5 must be non-residents, acting through no establishment in Portugal outside the zones. -/
def Rendimento33.condicoes : Rendimento33 → Bool
  | .juros m d l => m && d && !l.emPortugalFora
  | .direitosOuAssistencia t r => r && (t == .naoResidente || t == .eeNaZF)
  | .servicos t d r => d && r && (t == .naoResidente || t == .eeNaZF)
  | .trust p u => p && !u.emPortugalFora
  | .tripulante i v q => i && v && q

/-- Source: DL 215/1989 [anexo] art. 33 n.os 4, 5, 7, 8 and 10 (vigor 2012-05-15). Exempt income: conditions of its own number met and not obtained in Portugal outside the zones. -/
def isento33 (r : Rendimento33) (o : Origem33) : Bool := r.condicoes && !o.excluida

/-- Source: DL 215/1989 [anexo] art. 33 n.º 9 (vigor 2012-05-15). Exempt income still aggregated under art. 22 n.º 4 CIRS, to fix the rate on the rest: the crew's pay. -/
def englobadoParaTaxa (r : Rendimento33) (o : Origem33) : Bool :=
  isento33 r o && match r with
    | .tripulante .. => true
    | _ => false

/-- Source: DL 215/1989 [anexo] art. 33 n.º 11 (vigor 2012-05-15). Stamp duty exemption of acts of the general table concerning licensed entities or the concession companies of the zones, unless a resident outside the zones or an establishment located there takes part or is a recipient. -/
def isentoSelo (respeitaLicenciadaOuConcessionaria : Bool) (intervenientesEDestinatarios : List Localizacao) : Bool :=
  respeitaLicenciadaOuConcessionaria && !intervenientesEDestinatarios.any Localizacao.emPortugalFora

inductive PessoaConcessao | concessionaria | socioOuTitular | outra
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 33 n.º 12 (vigor 2012-05-15). Concession companies, their members and the connected acts have the regime of n.os 4 and 5 (n.º 2 is revoked); only the companies are also exempt from IRC, until 31 December 2017. Returns (regime of n.os 4 and 5, general IRC exemption). -/
def regimeConcessao (p : PessoaConcessao) (data : Date) : Bool × Bool :=
  (p != .outra, p == .concessionaria && decide (data ≤ ⟨2017, 12, 31⟩))

/-! ### Proof of non-residence -/

structure DocumentoResidencia where
  /-- Certificate of residence or equivalent of the tax authorities, document of a Portuguese consulate, or document issued specially to certify residence by an official entity of the state. Passports, identity cards, work or stay permits do not count. -/
  tipoAdmitido : Bool
  originalOuCopiaAutenticada : Bool
  emissao : Date
  /-- End of the document's own validity, if it has one. -/
  validade : Option Date
  anoReferencia : Option Nat

/-- Source: DL 215/1989 [anexo] art. 33 n.º 14 c) 1) to 3) (vigor 2012-05-15). Does the document prove non-residence for an operation on `op`? Admitted type, original or authenticated copy; issued not more than three years before nor three months after the operation, and within its own validity. A document with a reference year serves instead for that year and for the next one if issued in it. -/
def DocumentoResidencia.comprova (d : DocumentoResidencia) (op : Date) : Bool :=
  d.tipoAdmitido && d.originalOuCopiaAutenticada &&
    match d.anoReferencia with
    | some a => op.y == a || (op.y == a + 1 && d.emissao.y == a + 1)
    | none => decide (op ≤ addYears d.emissao 3) && decide (d.emissao ≤ addMonths op 3) &&
        d.validade.all fun v => decide (op ≤ v)

/-- Source: DL 215/1989 [anexo] art. 33 n.º 14 c) 4) (vigor 2012-05-15). A document that is valid proof on the date an operation is contracted stays effective until the term first agreed, if that term is not longer than one year. -/
def DocumentoResidencia.eficazAteTermo (d : DocumentoResidencia) (contratacao termo data : Date) : Bool :=
  d.comprova contratacao && decide (termo ≤ addYears contratacao 1) && decide (contratacao ≤ data) && decide (data ≤ termo)

/-- A certificate that states a reference year and is issued in that same year proves nothing after 31 December, whereas one without a reference year serves for three years. -/
theorem ano_referencia_encurta (d : DocumentoResidencia) (op : Date) (a : Nat)
    (h : d.anoReferencia = some a) (he : d.emissao.y = a) (hc : d.comprova op = true) : op.y = a := by
  simp [DocumentoResidencia.comprova, h, he] at hc
  omega

/-- `cumulativa`: tax identification (if any) and certificate, or declaration for public bodies, all required.
`alternativa`: any one of them is enough. -/
inductive LeituraProva | cumulativa | alternativa
  deriving DecidableEq

inductive TitularProva
  /-- n.º 14 a): central banks, public-law institutions, international bodies, credit and financial institutions, funds and insurers, domiciled in the OECD or in a treaty state and under special supervision or registration. `publico`: central bank, public institution of the administration, or international body. -/
  | supervisionado (publico temIdentificacaoFiscal : Bool)
  /-- n.º 14 b) -/
  | emigranteNoAtivo
  /-- n.º 14 c) -/
  | restante
  deriving DecidableEq

structure Provas where
  identificacaoFiscal : Bool
  /-- Certificate of the registering or supervising entity on legal existence and domicile. -/
  certidaoSupervisor : Bool
  declaracaoPropria : Bool
  /-- Documents of the ministerial order on emigrant savings. -/
  documentosEmigrante : Bool
  documento : Option DocumentoResidencia

/-- Source: DL 215/1989 [anexo] art. 33 n.º 14 a) to c) (vigor 2012-05-15). Is non-residence proved for an operation on `op`? Supervised bodies by tax identification, certificate and, for public ones, own declaration, or by the means of c) if they choose; emigrants by the documents of the ministerial order; the others by a document of c). -/
def provaNaoResidencia (r : LeituraProva) (t : TitularProva) (p : Provas) (op : Date) : Bool :=
  let porC := p.documento.any fun d => d.comprova op
  match t with
  | .supervisionado pub temId =>
      porC || match r with
        | .cumulativa => (!temId || p.identificacaoFiscal) && (p.certidaoSupervisor) && (!pub || p.declaracaoPropria)
        | .alternativa => (temId && p.identificacaoFiscal) || p.certidaoSupervisor || (pub && p.declaracaoPropria)
  | .emigranteNoAtivo => p.documentosEmigrante
  | .restante => porC

/-- Source: DL 215/1989 [anexo] art. 33 n.º 15 (vigor 2012-05-15). Entities of the former n.º 1 g) and h) need only sufficient proof by any means for payments received and for purchases of goods and services; the formal proof of n.º 14 stays for payments of the income of art. 71 n.º 2 d), n.º 3 and n.º 4 CIRS. -/
def provaBastante (entidadeGouH operacaoAbrangida rendimentoArt71 : Bool) (provaFormal provaQualquerMeio : Bool) : Bool :=
  if entidadeGouH && operacaoAbrangida && !rendimentoArt71 then provaQualquerMeio || provaFormal else provaFormal

/-- Source: DL 215/1989 [anexo] art. 33 n.º 16 (vigor 2012-05-15). The entities of n.º 1 bear the proof, for every co-holder, and must keep it for at least five years and show it on request: duty met when all holders are proved, the documents were kept until five years after `data` (or are still kept today) and were shown if asked for. -/
def cumpreN16 (titularesComprovados : List Bool) (data conservadoAte hoje : Date) (solicitado exibido : Bool) : Bool :=
  titularesComprovados.all id &&
    decide (minData hoje (addYears data 5) ≤ conservadoAte) && (!solicitado || exibido)

/-- Source: DL 215/1989 [anexo] art. 33 n.º 17 (vigor 2012-05-15). Last day for the managing entities of the zones to report who was authorised to operate in year `exercicio`: the last day of February of the next year. -/
def prazoComunicacaoAnual (exercicio : Nat) : Date := ⟨exercicio + 1, 2, daysInMonth (exercicio + 1) 2⟩

structure ConsequenciaFaltaProva where
  beneficioMantido : Bool
  /-- The operation is treated as made with a resident in Portugal. -/
  contraparteTratadaComoResidente : Bool
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 33 n.º 18 a) and c) (vigor 2012-05-15). Failure by an obliged entity of the zones to present the proof, in the tax period concerned: benefits that presuppose non-residence lose effect and the operations are presumed made with residents, unless the presumption is rebutted. -/
def faltaDeProva (provaApresentada beneficioPressupoeNaoResidencia presuncaoIlidida : Bool) : ConsequenciaFaltaProva :=
  if provaApresentada then ⟨true, false⟩
  else ⟨!beneficioPressupoeNaoResidencia, !presuncaoIlidida⟩

/-- Source: DL 215/1989 [anexo] art. 33 n.º 20 (vigor 2012-05-15). Brokering of contracts is outside the institutional scope of the zone when the seller or provider, or the buyer or user, is a resident in Portugal outside the zones or an establishment located there, even if non-residents pay the income. -/
def intermediacaoForaDoAmbito (alienanteOuPrestador adquirenteOuUtilizador : Localizacao) : Bool :=
  alienanteOuPrestador.emPortugalFora || adquirenteOuUtilizador.emPortugalFora

/-! ## Annex, art. 36: Madeira entities licensed from 2007 to 2014 -/

/-- Source: DL 215/1989 [anexo] art. 36 n.º 1 a) to c) (vigor 2014-10-01). Reduced IRC rate by year; `none` outside 2007 to 2020. -/
def taxa36 (ano : Nat) : Option Rate :=
  if ano < 2007 then none
  else if ano ≤ 2009 then some 3000
  else if ano ≤ 2012 then some 4000
  else if ano ≤ 2020 then some 5000
  else none

inductive Setor36 | servicosInternacionais | industria | registoMaritimo
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 36 n.º 2 (vigor 2014-10-01). Last day to start activity, from the date of the licence: six months for international services, one year for industry and shipping. -/
def prazoInicio36 (s : Setor36) (licenca : Date) : Date :=
  match s with
  | .servicosInternacionais => addMonths licenca 6
  | .industria | .registoMaritimo => addYears licenca 1

/-- Source: DL 215/1989 [anexo] art. 36 n.º 2 a) and b) (vigor 2014-10-01). One to five jobs created in the first six months and at least 75 000 € invested in fixed assets in the first two years, or six or more jobs in the first six months. -/
def elegivel36 (postosSeisMeses : Nat) (investimentoDoisAnos : Cents) : Bool :=
  (decide (1 ≤ postosSeisMeses ∧ postosSeisMeses ≤ 5) && decide (7500000 ≤ investimentoDoisAnos)) ||
    decide (6 ≤ postosSeisMeses)

/-- Source: DL 215/1989 [anexo] art. 36 n.os 3 and 4 (vigor 2014-10-01). Ceiling of the taxable base at the reduced rate, by the jobs kept in the year (2,73 to 205,50 million euros); with no job there is no bracket, hence nothing at the reduced rate. -/
def plafond36 (postos : Nat) : Cents :=
  if postos = 0 then 0
  else if postos ≤ 2 then 273000000
  else if postos ≤ 5 then 355000000
  else if postos ≤ 30 then 2187000000
  else if postos ≤ 50 then 3554000000
  else if postos ≤ 100 then 5468000000
  else 20550000000

theorem plafond36_mono {a b : Nat} (h : a ≤ b) : plafond36 a ≤ plafond36 b := by
  unfold plafond36; repeat' split
  all_goals lin

/-- NACE Rev. 1.1 code: section letter and four-digit class (01.4 covers 0140 to 0149). -/
structure Nace where
  seccao : Char
  classe : Nat
  deriving DecidableEq

def Nace.divisao (n : Nace) : Nat := n.classe / 100

/-- Source: DL 215/1989 [anexo] art. 36 n.º 6 (vigor 2014-10-01). Activities named in the list, which is introduced by "designadamente" and so is not exhaustive. -/
def Nace.listada (n : Nace) : Bool :=
  (n.seccao == 'A' && (n.classe / 10 == 14 || n.classe == 202)) ||
  (n.seccao == 'B' && n.divisao == 5) ||
  n.seccao == 'D' ||
  (n.seccao == 'E' && n.divisao == 40) ||
  (n.seccao == 'G' && (n.divisao == 50 || n.divisao == 51)) ||
  (n.seccao == 'I' && decide (60 ≤ n.divisao ∧ n.divisao ≤ 64)) ||
  (n.seccao == 'K' && decide (70 ≤ n.divisao ∧ n.divisao ≤ 74)) ||
  (n.seccao == 'M' && (n.classe / 10 == 803 || n.classe / 10 == 804)) ||
  (n.seccao == 'O' && (n.divisao == 90 || n.divisao == 92 || n.classe == 9301))

/-- Source: DL 215/1989 [anexo] art. 36 n.º 7 (vigor 2014-10-01). Excluded: financial and insurance intermediation and auxiliaries (J, 65 to 67) and intragroup services such as coordination, treasury and distribution centres (K, 74). -/
def Nace.excluida (n : Nace) (servicosIntragrupo : Bool) : Bool :=
  (n.seccao == 'J' && decide (65 ≤ n.divisao ∧ n.divisao ≤ 67)) || (n.seccao == 'K' && n.divisao == 74 && servicosIntragrupo)

/-- How the entity comes under the regime. -/
inductive Licenca
  /-- Licensed on `data`, with activity in `setor` started on `inicio`. -/
  | propria (data : Date) (setor : Setor36) (inicio : Date)
  /-- Licensed under the regimes of arts. 33 and 34 and opting for this one. -/
  | regimeAnterior

structure Entidade36 where
  licenca : Licenca
  atividade : Nace
  servicosIntragrupo : Bool
  /-- Meets the conditions of art. 33 n.º 1 in the wording of 31 December 2011. -/
  condicoes33n1 : Bool
  postosSeisMeses : Nat
  investimentoDoisAnos : Cents
  /-- Carries on industrial activities. -/
  industrial : Bool
  modernizacao : Bool
  diversificacao : Bool
  recursosHumanosQualificados : Bool
  condicoesAmbientais : Bool
  /-- At least 15 jobs created and kept for at least five years. -/
  quinzePostosCincoAnos : Bool

/-- Source: DL 215/1989 [anexo] art. 36 n.os 1, 2, 7 and 10 (vigor 2014-10-01). Access in year `ano`: licensed from 1 January 2007 to 31 December 2014, not later than that year, and started in time, or licensed under the earlier regimes and from 2012 on; activity not excluded, conditions of art. 33 n.º 1, and jobs or investment requirement. -/
def Entidade36.acede (e : Entidade36) (ano : Nat) : Bool :=
  (match e.licenca with
    | .propria d s i => decide ((⟨2007, 1, 1⟩ : Date) ≤ d ∧ d ≤ ⟨2014, 12, 31⟩ ∧ d.y ≤ ano) && decide (i ≤ prazoInicio36 s d)
    | .regimeAnterior => decide (2012 ≤ ano)) &&
  !e.atividade.excluida e.servicosIntragrupo && e.condicoes33n1 &&
  elegivel36 e.postosSeisMeses e.investimentoDoisAnos

/-- Source: DL 215/1989 [anexo] art. 36 n.º 5 (vigor 2014-10-01). Industrial entities meeting at least two of the five conditions deduct 50 % of the IRC collection. -/
def Entidade36.deducaoIndustrial (e : Entidade36) : Bool :=
  e.industrial && decide (2 ≤ [e.modernizacao, e.diversificacao, e.recursosHumanosQualificados,
    e.condicoesAmbientais, e.quinzePostosCincoAnos].count true)

/-- Collection, times 100 000: rate `r` up to the ceiling and general rate `g` above it. Source: DL 215/1989 [anexo] art. 36 n.os 1 and 3 (vigor 2014-10-01). -/
def coleta36 (g r : Rate) (postos : Nat) (materia : Cents) : Int :=
  r * min materia (plafond36 postos) + g * (materia - min materia (plafond36 postos))

/-- IRC, times 200 000. Source: DL 215/1989 [anexo] art. 36 n.os 1 to 5 (vigor 2014-10-01). For an entity with access, in a year with a reduced rate, the collection of `coleta36`, halved for industry under n.º 5; otherwise the general rate `g`. `postos`: jobs kept in the year; `materia`: taxable base, not negative. -/
def irc36 (e : Entidade36) (g : Rate) (ano postos : Nat) (materia : Cents) : Int :=
  match taxa36 ano with
  | some r =>
      if e.acede ano then (if e.deducaoIndustrial then 1 else 2) * coleta36 g r postos materia
      else 2 * (g * materia)
  | none => 2 * (g * materia)

/-- Collection of a holding company, times 100 000. Source: DL 215/1989 [anexo] art. 36 n.º 8 (vigor 2014-10-01). SGPS licensed from 2007 to 2014: terms of n.º 1, except income obtained in Portugal outside the zones or in other EU member states (`ptForaOuUE`), taxed at the general rate. `outros`: the remaining base, with the ceilings of n.º 3, since n.º 3 covers the entities of n.º 1. -/
def coletaSGPS36 (g r : Rate) (postos : Nat) (outros ptForaOuUE : Cents) : Int :=
  coleta36 g r postos outros + g * ptForaOuUE

/-- Source: DL 215/1989 [anexo] art. 36 n.º 9 (vigor 2014-10-01). For situations not covered by n.os 1 to 8, the other benefits and conditions in force in the free zone (such as art. 33 n.os 4 to 20) apply to activities not excluded from the regime. -/
def aplicaDemaisBeneficios (reguladoNosN1a8 atividadeExcluida : Bool) : Bool := !reguladoNosN1a8 && !atividadeExcluida

/-- Cliff at the sixth job: with a base that fills both ceilings, going from five to six jobs saves exactly the difference between the two rates on 18,32 million euros of taxable base in the year. -/
theorem sexto_posto (g r : Rate) (m : Cents) (h : 2187000000 ≤ m) :
    coleta36 g r 5 m - coleta36 g r 6 m = (g - r) * 1832000000 := by
  have a : min m (plafond36 5) = 355000000 := by
    have : plafond36 5 = 355000000 := by decide
    rw [this]; lin
  have b : min m (plafond36 6) = 2187000000 := by
    have : plafond36 6 = 2187000000 := by decide
    rw [this]; lin
  simp only [coleta36, a, b, Int.mul_sub, Int.sub_mul]
  lin

/-- More jobs never raise the collection while the reduced rate is below the general one. -/
theorem coleta36_antitona (g r : Rate) (hr : r ≤ g) {a b : Nat} (h : a ≤ b) (m : Cents) :
    coleta36 g r b m ≤ coleta36 g r a m := by
  have hp := plafond36_mono h
  have hm : min m (plafond36 a) ≤ min m (plafond36 b) := by lin
  have k : 0 ≤ (g - r) * (min m (plafond36 b) - min m (plafond36 a)) :=
    Int.mul_nonneg (by lin) (by lin)
  simp only [coleta36, Int.mul_sub, Int.sub_mul] at *
  lin

end Law.Acts.DL_215_1989.P001
