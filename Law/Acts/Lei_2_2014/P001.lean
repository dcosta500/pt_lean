import Law.Common

/-!
# Lei n.º 2/2014 (IRC reform) and the Código do IRC republished in its annex — batch 001

Unqualified articles below are those of the Código do IRC (ctx `anexo`).

## Formalized
* decreto art. 12 (transitional rules); anexo arts. 4 (territorial scope), 8 (tax period), 10 (exemption of
  public-utility and solidarity bodies), 18 (period allocation), 22 (subsidies for non-current assets), 23-A
  (non-deductible charges), 26 (inventories), 31-B (exceptional impairments), 40 (environmental provision),
  42 (oil reserves), 44 (contributions to business associations).

## Modelling choices
* Money is integer cents, rates are milli-percent. A value that needs a division is a `Frac` (numerator and
  denominator) or is scaled by 100 000, as its docstring says: none of these articles gives a rounding rule.
* Tax periods are `Periodo` (two dates) when dates matter, otherwise an index `t : Nat` (t+1 is the next period).
* Judgments of fact or law ("anormal", "idóneo", "adequadas", "evento segurável") are `Bool` inputs.

## Readings
* Art. 8 n.º 2: "os cinco períodos de tributação imediatos" counts complete periods since the adoption.
* Art. 10 n.º 5: "a parte desse rendimento que deveria ter sido afeta" is read both as the missing part and as the
  whole 50 % (`tributadoFalta`, `tributadoTotal`); `art10_leituras_iff` gives the exact cases where they agree.
* Art. 23-A n.º 6: "respetivos ascendentes ou descendentes" is read both as those of the beneficiary and spouse
  and as those of the spouse only (parameter `soDoConjuge`).
* Art. 31-B n.º 7 b): when the "exposição" is waived, the acceptance that is obtained "mediante" it is waived too.
* Art. 40 n.º 6: "até ao máximo de cinco períodos" is the total length of the extended period, not five more.
* Art. 42 n.º 2 does not state the amount of the correction: both the missing investment and the whole deduction
  are given (`correcaoFalta`, `correcaoTotal`).

## Findings
* Art. 8 n.º 4 d), outdated cross-reference (depends on reading). It allows the short transition period when a
  different period is adopted "de acordo com o n.º 3", but n.º 3 only lifts the five-period lock of n.º 2, so it
  matters only to a taxpayer that has already left the calendar year (`art8_n3_so_releva_no_bloqueio`); adoption
  itself is governed by n.º 2. Paragraph d) also says "do que vinha sendo seguido nos termos gerais".
  - If "termos gerais" is the calendar year of n.º 1, the literal d) asks for a taxpayer that is on the calendar year
    and also needs n.º 3: no one. Neither an ordinary change under n.º 2 nor a group entrant has a stated short period.
  - If "termos gerais" is any period followed so far, d) reaches the group entrant, but starts its short period on
    1 January, so days stay in no period unless the old one also began on 1 January (`art8_4d_sem_lacuna_iff`,
    `art8_4d_exemplo_184_dias`).
  - If "n.º 3" is read as the adoption of a period under n.º 2, d) works for a taxpayer leaving the calendar year;
    a group entrant with another period is still without a fitting rule.
  In DL 198/2001 [corpo] art. 8, n.º 3 was the ministerial authorisation to adopt another period and d) already had
  these words, which points to a reference that was not updated.

## Left out
* Decreto art. 12 n.º 7, "sem prejuízo do limite máximo dedutível previsto no n.º 3": only the percentages are here.
* Art. 8 n.º 7, art. 23-A n.º 4 (information duty of the tax authority), the publication procedure of art. 10 n.º 2,
  and the internal division of competence in art. 31-B n.º 5.
* Triaged: decreto art. 8 (spent) and decreto art. 9 (revoked by DL 162/2014 art. 7 a)).
-/

namespace Law.Acts.Lei_2_2014.P001

/-! ## Shared helpers -/

/-- An exact fraction of cents; no rounding rule is stated in these articles. -/
structure Frac where
  num : Int
  den : Int
  deriving DecidableEq, Repr

/-- A tax period, both days included. -/
structure Periodo where
  inicio : Date
  fim : Date
  deriving DecidableEq, Repr

def Periodo.contem (p : Periodo) (d : Date) : Bool := decide (p.inicio ≤ d) && decide (d ≤ p.fim)

/-- Same day `n` months later, clamped to the end of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def vespera (d : Date) : Date := Date.ofDays (d.toDays - 1)

/-- Last day of the first month of the period that starts on `inicio`. -/
def fimPrimeiroMes (inicio : Date) : Date := vespera (addMonths inicio 1)

example : fimPrimeiroMes ⟨2025, 1, 1⟩ = ⟨2025, 1, 31⟩ := by decide +kernel

def somaInt (l : List Int) : Int := l.foldr (· + ·) 0

/-! ## Decreto art. 12 — transitional rules -/

def jan2014 : Date := ⟨2014, 1, 1⟩

/-- A provision of the new wording together with the fact that art. 12 uses to decide whether it applies. -/
inductive RegraNova
  /-- n.º 1: art. 45-A n.º 1, by acquisition date of the asset. -/
  | art45A_1 (aquisicao : Date)
  /-- n.º 2: art. 50-A, by registration date of the patent, design or model. -/
  | art50A (registo : Date)
  /-- n.º 3: art. 51-C, to the not yet included part of old net gains reinvested, in time, in shareholdings. -/
  | art51C_saldoAntigo (realizacao : Date) (aindaNaoIncluido emPartesSociais noPrazoLegal : Bool)
  /-- n.º 5: art. 52 n.ºs 1 and 4, by start of the period in which the loss arose. -/
  | art52_1e4 (inicioPeriodoPrejuizo : Date)
  /-- n.º 6: art. 52 n.º 2, by the periods of the loss and of the profit it is set against. -/
  | art52_2 (inicioPeriodoPrejuizo inicioPeriodoLucro : Date)
  /-- n.º 8: art. 76 n.ºs 3 to 6, by date of the operation. -/
  | art76_3a6 (operacao : Date)
  /-- n.º 9: arts. 87-A and 105-A, by start of the period of the taxable profit. -/
  | art87A_105A (inicioPeriodo : Date)
  /-- n.º 10: art. 88 n.º 3, light passenger cars and motorcycles, whatever the purchase or lease date. -/
  | art88_3 (exclusivamenteEletrico : Bool) (aquisicaoOuLocacao : Date)
  /-- n.º 11: art. 93, by start of the period of the special payment on account. -/
  | art93 (inicioPeriodo : Date)
  /-- n.º 12: whether a property counts in the percentage of art. 51-C n.º 4. -/
  | art51C_4_imovel (aquisicao : Date)

/-- Source: Lei 2/2014 [decreto] art. 12 n.º 1, 2, 3, 5, 6, 8, 9, 10, 11 e 12 (vigor 1900-01-01). Whether the new wording applies.
n.º 6 covers losses of periods before 1 January 2014 "ou em curso nesta data", that is, started on or before that day. -/
def RegraNova.aplicavel : RegraNova → Bool
  | .art45A_1 a => decide (jan2014 ≤ a)
  | .art50A r => decide (jan2014 ≤ r)
  | .art51C_saldoAntigo r naoIncl partes prazo => decide (r < ⟨2001, 1, 1⟩) && naoIncl && partes && prazo
  | .art52_1e4 p => decide (jan2014 ≤ p)
  | .art52_2 p l => decide (p ≤ jan2014) && decide (jan2014 ≤ l)
  | .art76_3a6 o => decide (jan2014 ≤ o)
  | .art87A_105A p => decide (jan2014 ≤ p)
  | .art88_3 eletrico _ => !eletrico
  | .art93 p => decide (jan2014 ≤ p)
  | .art51C_4_imovel a => decide (jan2014 ≤ a)

/-- Against a profit of a period started in or after 2014, every loss is reached by n.º 5 (carry-forward rules) or
by n.º 6 (annual cap); both name it only when its period started exactly on 1 January 2014. -/
theorem art12_prejuizos_cobertos (p l : Date) (hl : jan2014 ≤ l) :
    ((RegraNova.art52_1e4 p).aplicavel || (RegraNova.art52_2 p l).aplicavel) = true ∧
    (((RegraNova.art52_1e4 p).aplicavel && (RegraNova.art52_2 p l).aplicavel) = true ↔ p.key = jan2014.key) := by
  have hl' : jan2014.key ≤ l.key := hl
  have e1 : (jan2014 ≤ p) = (jan2014.key ≤ p.key) := rfl
  have e2 : (p ≤ jan2014) = (p.key ≤ jan2014.key) := rfl
  have e3 : (jan2014 ≤ l) = (jan2014.key ≤ l.key) := rfl
  simp only [RegraNova.aplicavel, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, e1, e2, e3]
  omega

/-- Facts of the old consolidated-profit groups. -/
structure GrupoAntigo where
  autorizacaoEmCursoNaEntradaEmVigorLei30G2000 : Bool
  optouRegimeEspecialDesde2001 : Bool
  dominantePassaADominadaPelasAlteracoesArt69 : Bool
  novaDominanteReuneRequisitos : Bool
  novaDominanteOptaPelaInclusao : Bool

/-- Source: Lei 2/2014 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Internal results still pending inclusion may keep the treatment
followed up to the end of the period begun in 2000 when all the conditions hold. -/
def resultadosInternosMantemTratamento (g : GrupoAntigo) (pendenteDeIncorporacao : Bool) : Bool :=
  g.autorizacaoEmCursoNaEntradaEmVigorLei30G2000 && g.optouRegimeEspecialDesde2001 &&
  g.dominantePassaADominadaPelasAlteracoesArt69 && g.novaDominanteReuneRequisitos &&
  g.novaDominanteOptaPelaInclusao && pendenteDeIncorporacao

/-- Source: Lei 2/2014 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Percentage that stands in art. 67 n.º 1 b) for a period begun in
year `ano`; `none` outside 2014-2017, where this rule says nothing. -/
def limite67bTransitorio (ano : Nat) : Option Rate :=
  if ano = 2014 then some 60000
  else if ano = 2015 then some 50000
  else if ano = 2016 then some 40000
  else if ano = 2017 then some 30000
  else none

/-- Source: Lei 2/2014 [decreto] art. 12 n.º 13 (vigor 1900-01-01). The Government had to approve the simplification decrees for the
simplified regime by the end of 2014. -/
def diplomasSimplificacaoATempo (aprovacao : Date) : Bool := decide (aprovacao ≤ ⟨2014, 12, 31⟩)

/-- Source: Lei 2/2014 [decreto] art. 12 n.º 14 (vigor 1900-01-01). New holding period of `meses` months of arts. 14, 51, 51-A, 51-C
and 91-A, tested at date `teste` for a holding kept from `aquisicao` to `fimDetencao`. `none`: the holding had ended before
the entry into force `vigor`, so the rule does not reach it. Otherwise time held before `vigor` counts. -/
def novoPrazoDetencao (vigor : Date) (meses : Nat) (aquisicao fimDetencao teste : Date) : Option Bool :=
  if fimDetencao < vigor then none
  else some (decide (addMonths aquisicao meses ≤ teste) && decide (teste ≤ fimDetencao))

/-! ## Art. 4 — territorial scope -/

inductive Lugar
  | territorioNacional
  /-- Zone where Portugal has sovereign rights over the resources of the sea bed, its subsoil and the waters above. -/
  | zonaDireitosSoberanos
  | estrangeiro
  deriving DecidableEq

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 5 (vigor 2018-01-01). Territory for the Code includes the maritime zones. -/
def Lugar.emPT : Lugar → Bool
  | .territorioNacional | .zonaDireitosSoberanos => true
  | .estrangeiro => false

/-- A service of item 7) of art. 4 n.º 3 c), with the facts used by n.º 4. -/
structure Servico where
  realizadoOuUtilizadoPT : Bool
  transportesComunicacoesOuFinanceiro : Bool
  realizadoIntegralmenteForaPT : Bool
  respeitaBensSituadosPT : Bool
  /-- Studies, projects, technical or management support, accounting or audit, consultancy, organisation, R&D. -/
  relacionadoComListaN4 : Bool

inductive CategoriaC
  | propriedadeIntelectualOuInformacoes
  | usoEquipamento
  | outrosCapitais
  | orgaosEstatutarios
  | jogoESorteios
  | intermediacaoContratos
  | outroServico (s : Servico)
  | derivados

inductive Titulo | parteCapital | outroValorMobiliario | direitoSimilar
  deriving DecidableEq

/-- Composition of the value of a holding `diasAntes` days before the sale. `imoveisPT` is the part that results,
directly or indirectly, from Portuguese property, already without property used in an agricultural, industrial or
commercial activity other than buying and selling property. -/
structure Composicao where
  diasAntes : Nat
  valor : Int
  imoveisPT : Int

inductive AquisicaoGratuita
  | direitosReaisImovel (l : Lugar)
  | movelRegistado (registadoOuSujeitoARegistoPT : Bool)
  | valoresMobiliarios (emitenteSedeOuDirecaoPT : Bool)
  | propriedadeIndustrialOuAutor (registadoOuSujeitoARegistoPT : Bool)
  | credito (devedorResidenciaSedeOuDirecaoPT : Bool)
  | partesSociedadeSemSedeNemDirecaoPT (ativoPredominantementeImoveisPT : Bool)

inductive Rendimento
  /-- a) Income of property, including gains on its sale. -/
  | imovel (l : Lugar)
  /-- b) and f) Gains on securities, including redemption, amortisation and the sharing-out value of art. 81. -/
  | ganhoTitulo (t : Titulo) (emitenteSedeOuDirecaoPT pagamentoImputavelEEemPT : Bool) (hist : List Composicao)
  /-- c) `encargoEEFora`: borne by an establishment abroad for the activity carried on through it (n.º 4). -/
  | alineaC (c : CategoriaC) (devedorPT pagamentoImputavelEEemPT encargoEEFora : Bool)
  /-- d) Entertainers and sportspersons. -/
  | espetaculoOuDesporto (exercidoPT : Bool)
  /-- e) Gratuitous acquisitions. -/
  | gratuito (g : AquisicaoGratuita)
  | outro

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 b) (vigor 2018-01-01). Gains on holdings and other securities. -/
def alineaB (t : Titulo) (emitentePT pagamentoEE : Bool) : Bool :=
  match t with
  | .parteCapital | .outroValorMobiliario => emitentePT || pagamentoEE
  | .direitoSimilar => false

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 f) (vigor 2018-01-01). At any moment in the previous 365 days more than 50 % of the value
came from Portuguese property. -/
def imobiliaria365 (hist : List Composicao) : Bool :=
  hist.any fun c => decide (c.diasAntes ≤ 365) && decide (c.valor < 2 * c.imoveisPT)

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 e) (vigor 2018-01-01). Gratuitous acquisitions located in Portugal. -/
def AquisicaoGratuita.emPT : AquisicaoGratuita → Bool
  | .direitosReaisImovel l => l.emPT
  | .movelRegistado r => r
  | .valoresMobiliarios e => e
  | .propriedadeIndustrialOuAutor r => r
  | .credito d => d
  | .partesSociedadeSemSedeNemDirecaoPT p => p

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 c) (vigor 2018-01-01). Item 7) needs services done or used in Portugal and leaves out
transport, communications and financial activities; the other items have no such test. -/
def CategoriaC.incluida : CategoriaC → Bool
  | .outroServico s => s.realizadoOuUtilizadoPT && !s.transportesComunicacoesOuFinanceiro
  | _ => true

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 a) a f) (vigor 2018-01-01). Income listed as obtained in Portugal when it is not
attributable to a permanent establishment here, before the exclusions of n.º 4. f) is only for what b) does not cover. -/
def enumerado : Rendimento → Bool
  | .imovel l => l.emPT
  | .ganhoTitulo t e p hist =>
      alineaB t e p || (decide (t ≠ .outroValorMobiliario) && imobiliaria365 hist)
  | .alineaC c devedorPT pagEE _ => (devedorPT || pagEE) && c.incluida
  | .espetaculoOuDesporto pt => pt
  | .gratuito g => g.emPT
  | .outro => false

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 4 (vigor 2018-01-01). Income of c) not deemed obtained in Portugal: borne by an
establishment abroad or, for the services of item 7), done wholly abroad and linked neither to goods in Portugal nor to the
listed technical services. -/
def excluidoN4 : Rendimento → Bool
  | .alineaC c _ _ encargoEEFora =>
      encargoEEFora ||
      (match c with
       | .outroServico s =>
           s.realizadoIntegralmenteForaPT && !s.respeitaBensSituadosPT && !s.relacionadoComListaN4
       | _ => false)
  | _ => false

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 3 e 4 (vigor 2018-01-01). Income obtained in Portuguese territory. -/
def obtidoPT (imputavelEEemPT : Bool) (r : Rendimento) : Bool :=
  imputavelEEemPT || (enumerado r && !excluidoN4 r)

/-- Source: Lei 2/2014 [anexo] art. 4 n.º 1 e 2 (vigor 2018-01-01). Entities with seat or effective management in Portugal are taxed on
worldwide income, the others only on income obtained here. -/
def sujeitoIRC (sedeOuDirecaoPT imputavelEEemPT : Bool) (r : Rendimento) : Bool :=
  sedeOuDirecaoPT || obtidoPT imputavelEEemPT r

/-- A service done wholly abroad for a Portuguese debtor and used here, not borne by an establishment abroad, is taxed
exactly when it concerns goods in Portugal or is one of the listed technical services. -/
theorem servico_no_estrangeiro_iff (s : Servico) (pagEE : Bool) (hu : s.realizadoOuUtilizadoPT = true)
    (ht : s.transportesComunicacoesOuFinanceiro = false) (hf : s.realizadoIntegralmenteForaPT = true) :
    obtidoPT false (.alineaC (.outroServico s) true pagEE false) =
      (s.respeitaBensSituadosPT || s.relacionadoComListaN4) := by
  cases h1 : s.respeitaBensSituadosPT <;> cases h2 : s.relacionadoComListaN4 <;>
    simp [obtidoPT, enumerado, excluidoN4, CategoriaC.incluida, hu, ht, hf, h1, h2]

/-- Under f), one day in the window above 50 % is enough: whatever the composition on every other day, the gain of a
non-resident on shares of a foreign company is caught. -/
theorem alineaF_um_dia_basta (c : Composicao) (resto : List Composicao) (h : c.diasAntes ≤ 365)
    (hv : c.valor < 2 * c.imoveisPT) :
    sujeitoIRC false false (.ganhoTitulo .parteCapital false false (c :: resto)) = true := by
  simp [sujeitoIRC, obtidoPT, enumerado, excluidoN4, alineaB, imobiliaria365, h, hv]

/-! ## Art. 8 — tax period -/

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 1 (vigor 2017-01-01). By default the tax period is the calendar year. -/
def periodoCivil (ano : Nat) : Periodo := ⟨⟨ano, 1, 1⟩, ⟨ano, 12, 31⟩⟩

/-- The taxpayer joins a group that must draw up consolidated accounts whose parent uses another tax period. -/
structure EntradaEmGrupo where
  passaAIntegrarGrupo : Bool
  grupoObrigadoAContasConsolidadas : Bool
  empresaMaeComPeriodoDiferente : Bool

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 3 (vigor 2017-01-01). Lifts the five-period lock of n.º 2. -/
def EntradaEmGrupo.levantaBloqueio (g : EntradaEmGrupo) : Bool :=
  g.passaAIntegrarGrupo && g.grupoObrigadoAContasConsolidadas && g.empresaMaeComPeriodoDiferente

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 2 e 3 (vigor 2017-01-01). Whether a different annual period may be adopted. `sedeOuDirecaoPT` or
a permanent establishment here is required, and the period must match the accounting period. `mantidos` is `none` while the
taxpayer follows the calendar year, or the number of complete periods since it adopted its present one. -/
def podeAdotarPeriodo (sedeOuDirecaoPT estabelecimentoEstavelPT coincideComPrestacaoContas : Bool)
    (mantidos : Option Nat) (g : EntradaEmGrupo) : Bool :=
  (sedeOuDirecaoPT || estabelecimentoEstavelPT) && coincideComPrestacaoContas &&
  (match mantidos with
   | none => true
   | some n => decide (5 ≤ n) || g.levantaBloqueio)

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 4 a), b) e c) (vigor 2017-01-01). Period cut at the date taxation starts (`comeco`: activity,
seat or management moving here, or first taxable income) and at the date activity ceases; with both, only the time elapsed. -/
def periodoReduzido (normal : Periodo) (comeco cessacao : Option Date) : Periodo :=
  ⟨comeco.getD normal.inicio, cessacao.getD normal.fim⟩

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 4 d) (vigor 2017-01-01). Transition period when a new period starting on `novoInicio` is
adopted: from the start of the calendar year to the day before. `none` when the new period itself starts on 1 January:
d) then leaves no day before it. Whether d) is open to the taxpayer ("de acordo com o n.º 3", "nos termos gerais") is not
decided here; see the finding in the header. -/
def periodoTransicao (novoInicio : Date) : Option Periodo :=
  if novoInicio.m = 1 ∧ novoInicio.d = 1 then none
  else some ⟨⟨novoInicio.y, 1, 1⟩, vespera novoInicio⟩

/-- n.º 3 changes the answer only for a taxpayer that already adopted its own period less than five periods ago; for one
still on the calendar year it is irrelevant. -/
theorem art8_n3_so_releva_no_bloqueio (s e c : Bool) (m : Option Nat) (g g' : EntradaEmGrupo)
    (h : podeAdotarPeriodo s e c m g ≠ podeAdotarPeriodo s e c m g') : ∃ n, m = some n ∧ n < 5 := by
  cases m with
  | none => exact absurd rfl h
  | some n =>
    refine ⟨n, rfl, ?_⟩
    rcases Nat.lt_or_ge n 5 with hn | hn
    · exact hn
    · exact absurd (by simp [podeAdotarPeriodo, hn]) h

/-- If the running period began on `antigo`, no later than 1 January of the year of the change, the short period `p` of d)
leaves no earlier day of the running period uncovered exactly when the running period began on that 1 January. -/
theorem art8_4d_sem_lacuna_iff (antigo novo : Date) (p : Periodo) (hp : periodoTransicao novo = some p)
    (h1 : antigo.toDays ≤ p.inicio.toDays) (h2 : antigo.toDays < novo.toDays) :
    (∀ dia, antigo.toDays ≤ dia → dia < novo.toDays → p.inicio.toDays ≤ dia) ↔
      antigo.toDays = Date.toDays ⟨novo.y, 1, 1⟩ := by
  have hi : p.inicio = ⟨novo.y, 1, 1⟩ := by
    unfold periodoTransicao at hp
    split at hp
    · cases hp
    · cases hp; rfl
  rw [hi] at h1 ⊢
  constructor
  · intro h
    have := h antigo.toDays (Nat.le_refl _) h2
    omega
  · intro h dia hd _
    omega

/-- July-June taxpayer that joins a group with an April-March parent and changes on 1 April 2025. If d) applies to it, the
short period is 1 January to 31 March 2025, and the 184 days from 1 July to 31 December 2024 fall in no period. -/
theorem art8_4d_exemplo_184_dias :
    periodoTransicao ⟨2025, 4, 1⟩ = some ⟨⟨2025, 1, 1⟩, ⟨2025, 3, 31⟩⟩ ∧
    Date.toDays ⟨2025, 1, 1⟩ - Date.toDays ⟨2024, 7, 1⟩ = 184 := by decide

inductive EventoCessacao
  | encerramentoLiquidacao
  | fusaoOuCisaoComExtincao
  | sedeEDirecaoDeixamPT
  | aceitacaoHerancaJacente
  | herancaDeclaradaVaga
  | fimCondicoesSujeicao
  | fimTotalAtividadePorEE
  | fimRendimentosPT
  deriving DecidableEq

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 5 (vigor 2017-01-01). Cessation date given by an event on date `d`, if the event is one that
counts for that kind of entity: a) with seat or management here, b) without. -/
def dataCessacao (sedeOuDirecaoPT : Bool) (e : EventoCessacao) (d : Date) : Option Date :=
  match e with
  | .fimTotalAtividadePorEE | .fimRendimentosPT => if sedeOuDirecaoPT then none else some d
  | _ => if sedeOuDirecaoPT then some d else none

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 6 (vigor 2017-01-01). When the tax authority may declare cessation on its own motion. It does
not release the taxpayer from its obligations (n.º 7). -/
def cessacaoOficiosaPossivel (manifestoNaoExercida semIntencaoDeContinuar declarouAtividade
    semEstruturaAdequada : Bool) : Bool :=
  (manifestoNaoExercida && semIntencaoDeContinuar) || (declarouAtividade && semEstruturaAdequada)

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 8 (vigor 2017-01-01). In liquidation the tax period lasts as long as the liquidation, even
beyond a year; without a liquidation (`none`) a period may not go beyond a year. -/
def duracaoAdmissivel (p : Periodo) (liquidacao : Option Periodo) : Bool :=
  match liquidacao with
  | some l => decide (p = l)
  | none => decide (p.fim < addMonths p.inicio 12)

inductive RendimentoNaoResidente
  | transmissaoImovel (transmissao : Date)
  | retencaoDefinitiva (dataObrigacaoReter : Date)
  /-- Art. 4 n.º 3 e). -/
  | aquisicaoGratuita (aquisicao : Date)
  | outro

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 9 e 10 (vigor 2017-01-01). Chargeable event: last day of the period, except three kinds of
income of non-residents not attributable to a permanent establishment in Portugal, charged on their own date. -/
def factoGerador (naoResidente imputavelEEemPT : Bool) (r : RendimentoNaoResidente) (p : Periodo) : Date :=
  if naoResidente && !imputavelEEemPT then
    match r with
    | .transmissaoImovel d | .retencaoDefinitiva d | .aquisicaoGratuita d => d
    | .outro => p.fim
  else p.fim

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 11 (vigor 2017-01-01). The accounting date fixed in a merger or division project counts for
tax only if it lies in the same tax period as the legal effects. -/
def dataFusaoRelevante (p : Periodo) (fixadaNoProjeto efeitosJuridicos : Date) : Bool :=
  p.contem fixadaNoProjeto && p.contem efeitosJuridicos

/-- Source: Lei 2/2014 [anexo] art. 8 n.º 12 (vigor 2017-01-01). Results of the merged or divided company between the two dates that go
into the beneficiary company's taxable profit. -/
def resultadosTransferidos (p : Periodo) (fixada efeitos : Date) (resultadosEntreDatas : Int) : Int :=
  if dataFusaoRelevante p fixada efeitos then resultadosEntreDatas else 0

/-! ## Art. 10 — public-utility and solidarity bodies -/

inductive Entidade
  | utilidadePublicaAdministrativa
  | ipssOuEquiparada
  /-- `finsC`: scientific, cultural, charity, assistance, beneficence, solidarity, environment or agri-food
  interprofessional ends, pursued exclusively or mainly. `reconhecida`: recognised by order of the finance minister. -/
  | meraUtilidadePublica (finsC reconhecida : Bool)

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 1 e 2 (vigor 2017-01-01). Entities exempt from IRC; only c) needs ministerial recognition. -/
def Entidade.isenta : Entidade → Bool
  | .utilidadePublicaAdministrativa | .ipssOuEquiparada => true
  | .meraUtilidadePublica fins rec => fins && rec

structure RendimentoEntidade where
  /-- Business income from commercial or industrial activities outside the statutory purposes. -/
  empresarialForaDosFins : Bool
  /-- Bearer securities neither registered nor deposited. -/
  tituloPortadorNaoRegistadoNemDepositado : Bool
  /-- Within the extent fixed by the recognition order (only relevant for c)). -/
  dentroDaAmplitude : Bool

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 2 e 3 (vigor 2017-01-01). Income covered by the exemption, before the continuing requirements. -/
def rendimentoAbrangido (e : Entidade) (r : RendimentoEntidade) : Bool :=
  e.isenta && !r.empresarialForaDosFins && !r.tituloPortadorNaoRegistadoNemDepositado &&
  (match e with
   | .meraUtilidadePublica _ _ => r.dentroDaAmplitude
   | _ => true)

/-- Requirements a) and c) of art. 10 n.º 3 in one period. -/
structure Conduta where
  /-- a) Effective activity, exclusively or mainly, for the purposes that justified the status or the exemption. -/
  atividadeNosFins : Bool
  /-- c) No direct or indirect interest of the members of the bodies in the results. -/
  semInteresseDosOrgaos : Bool

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 3 a) e c) e n.º 4 (vigor 2017-01-01). The exemption is lost from the period of the breach, that
period included: in period `t` it stands only if no breach happened up to `t`. -/
def isencaoMantida (c : Nat → Conduta) (t : Nat) : Bool :=
  (List.range (t + 1)).all fun s => (c s).atividadeNosFins && (c s).semInteresseDosOrgaos

/-- Last day of month `m`, going back from day `d`, that is neither weekend nor holiday. -/
def recuaDiaUtil (feriado : Date → Bool) (y m : Nat) : Nat → Date
  | 0 => ⟨y, m, 1⟩
  | d + 1 =>
      if Date.weekday ⟨y, m, d + 1⟩ < 5 && !feriado ⟨y, m, d + 1⟩ then ⟨y, m, d + 1⟩
      else recuaDiaUtil feriado y m d

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 3 b) (vigor 2017-01-01). Last day to notify the "justo impedimento": last working day of the
first month after the end of the allocation period. -/
def prazoJustoImpedimento (feriado : Date → Bool) (fimPrazoAfetacao : Date) : Date :=
  let seguinte := addMonths ⟨fimPrazoAfetacao.y, fimPrazoAfetacao.m, 1⟩ 1
  recuaDiaUtil feriado seguinte.y seguinte.m (Date.daysInMonth seguinte.y seguinte.m)

/-- Period ending 31 December 2025: January 2026 ends on a Saturday, so the notice is due by Friday 30 January. -/
example : prazoJustoImpedimento (fun _ => false) ⟨2025, 12, 31⟩ = ⟨2026, 1, 30⟩ := by decide

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 3 b) (vigor 2017-01-01). Amount allocated to the purposes from the period `t` of the income to
the end of the 4th period after it; `afetacoes` lists (period, amount). -/
def afetoATempo (t : Nat) (afetacoes : List (Nat × Int)) : Int :=
  somaInt ((afetacoes.filter fun a => decide (t ≤ a.1) && decide (a.1 ≤ t + 4)).map (·.2))

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 3 b) (vigor 2017-01-01). At least 50 % of the overall net income `liquido` allocated in time,
or "justo impedimento" duly notified with written reasons. -/
def requisitoAfetacao (liquido afeto : Int) (justoImpedimentoNotificado : Bool) : Bool :=
  decide (50 * liquido ≤ 100 * afeto) || justoImpedimentoNotificado

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 5 (vigor 2017-01-01). Income taxed in the 4th period after it was obtained, scaled by 100 000;
reading 1: the part still missing to reach 50 %. -/
def tributadoFalta (liquido afeto : Int) (jiNotificado : Bool) : Int :=
  if requisitoAfetacao liquido afeto jiNotificado then 0 else 50000 * liquido - 100000 * afeto

/-- Source: Lei 2/2014 [anexo] art. 10 n.º 5 (vigor 2017-01-01). Reading 2, scaled by 100 000: the whole 50 % that should have been allocated. -/
def tributadoTotal (liquido afeto : Int) (jiNotificado : Bool) : Int :=
  if requisitoAfetacao liquido afeto jiNotificado then 0 else 50000 * liquido

/-- The two readings of n.º 5 differ exactly when the entity allocated something, but too little. -/
theorem art10_leituras_iff (liquido afeto : Int) (ji : Bool) :
    tributadoFalta liquido afeto ji = tributadoTotal liquido afeto ji ↔
      requisitoAfetacao liquido afeto ji = true ∨ afeto = 0 := by
  unfold tributadoFalta tributadoTotal
  cases requisitoAfetacao liquido afeto ji <;> simp <;> omega

/-! ## Art. 18 — allocation to periods -/

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 1 (vigor 2014-01-21). An item belongs to the period in which it is obtained or incurred; the
date of receipt or payment is an input that plays no part. -/
def imputavelAoPeriodo (p : Periodo) (obtidoOuSuportado : Date) (_recebidoOuPago : Option Date) : Bool :=
  p.contem obtidoOuSuportado

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 2 (vigor 2014-01-21). An item of an earlier period may be taken in this one only if it was
unforeseeable or manifestly unknown when the accounts of the earlier period were closed. -/
def componenteAnteriorImputavel (imprevisivelNoFecho manifestamenteDesconhecidaNoFecho : Bool) : Bool :=
  imprevisivelNoFecho || manifestamenteDesconhecidaNoFecho

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 3 a) e n.º 4 (vigor 2014-01-21). Date of the revenue and cost of a sale: delivery or dispatch, or
the transfer of ownership if earlier. `transferencia` is the date ownership would pass without any retention-of-title
clause, because n.º 4 disregards such clauses. -/
def dataVenda (entregaOuExpedicao transferencia : Date) : Date :=
  if transferencia < entregaOuExpedicao then transferencia else entregaOuExpedicao

inductive Prestacao
  /-- Recognised when the service is concluded. -/
  | atoUnico (conclusao : Date)
  /-- Several acts, or a continuing or successive service: `noPeriodo` of `total` units of execution. -/
  | variosAtosOuContinuada (noPeriodo total : Int)
  /-- Construction contract: stage of completion (art. 19), in milli-percent, at the start and end of the period. -/
  | construcao (acabamentoInicio acabamentoFim : Rate)

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 3 b) e c) e n.º 5 (vigor 2014-01-21). Part of the nominal consideration allocated to period `p`. -/
def reditoServico (p : Periodo) (contraprestacaoNominal : Int) : Prestacao → Frac
  | .atoUnico c => ⟨if p.contem c then contraprestacaoNominal else 0, 1⟩
  | .variosAtosOuContinuada n t => ⟨contraprestacaoNominal * n, t⟩
  | .construcao a b => ⟨contraprestacaoNominal * (b - a), 100000⟩

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 5 (vigor 2014-01-21). Sales, services, inventories and external supplies enter at the nominal
amount, not at the present value the accounts may use. -/
def quantiaImputada (nominal _valorPresente : Int) : Int := nominal

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 6 (vigor 2014-01-21). Own-account works sold in fractions: the result of a fraction is determined
once it is concluded and delivered, even if total costs are not exactly known. -/
def fracaoDeObraApurada (concluida entregueAoAdquirente _custosTotaisConhecidos : Bool) : Bool :=
  concluida && entregueAoAdquirente

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 7 (vigor 2014-01-21). Optional allocation of multi-year forestry costs: the share of `gastos`
equal to this period's extraction over total production, if not taken before, updated by the art. 47 coefficient
(`coefMilesimos`, 1000 = no update). -/
def gastoSilvicola (gastos extracaoNoPeriodo producaoTotal coefMilesimos : Int) (jaConsiderada : Bool) : Frac :=
  ⟨if jaConsiderada then 0 else gastos * extracaoNoPeriodo * coefMilesimos, producaoTotal * 1000⟩

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 8 (vigor 2014-01-21). Equity method (or proportional consolidation of joint ventures that are
IRC taxpayers): `ajustamento` does not count; distributed profit counts in the period the right to it arises. -/
def resultadoMEP (p : Periodo) (_ajustamento lucroDistribuido : Int) (aquisicaoDoDireito : Date) : Int :=
  if p.contem aquisicaoDoDireito then lucroDistribuido else 0

/-- Who holds the shares counted for the 5 % test, under CSC art. 483 n.º 2. -/
inductive Detentor
  | proprio
  | sociedadeDependente
  | sociedadeEmRelacaoDeGrupo
  | pessoaPorContaDestas
  | terceiro
  deriving DecidableEq

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 10 (vigor 2014-01-21). Direct and indirect holding, counted as in CSC art. 483 n.º 2. -/
def participacaoTotal (l : List (Detentor × Int)) : Int :=
  somaInt ((l.filter fun x => decide (x.1 ≠ .terceiro)).map (·.2))

structure InstrumentoJustoValor where
  /-- Financial instrument recognised at fair value through profit or loss. -/
  financeiroPorResultados : Bool
  capitalProprio : Bool
  precoEmMercadoRegulamentado : Bool
  participacoes : List (Detentor × Int)
  capitalSocial : Int
  expressamentePrevistoNoCodigo : Bool

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 9 a) e b) (vigor 2014-01-21). Whether fair-value adjustments count for taxable profit as they arise.
An equity instrument needs a regulated-market price and a holding below 5 %. -/
def InstrumentoJustoValor.concorre (i : InstrumentoJustoValor) : Bool :=
  i.expressamentePrevistoNoCodigo ||
  (i.financeiroPorResultados &&
    (!i.capitalProprio ||
      (i.precoEmMercadoRegulamentado && decide (100 * participacaoTotal i.participacoes < 5 * i.capitalSocial))))

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 9 (vigor 2014-01-21). Date that fixes the period of a fair-value adjustment: its own date if it
counts, otherwise the date the item is sold, exercised, extinguished or settled. -/
def dataAjustamento (i : InstrumentoJustoValor) (ajustamento alienacaoOuLiquidacao : Date) : Date :=
  if i.concorre then ajustamento else alienacaoOuLiquidacao

inductive PagamentoEmAcoes
  | liquidadoEmDinheiro (quantia : Int)
  | instrumentosCapital (valorAtribuido precoExercicioPago : Int)

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 11 (vigor 2014-01-21). Share-based pay to workers or officers counts in the period the rights or
options are exercised, for the amount settled or the value of the shares less the exercise price paid. -/
def gastoPagamentoEmAcoes (p : Periodo) (exercicio : Date) : PagamentoEmAcoes → Int
  | .liquidadoEmDinheiro q => if p.contem exercicio then q else 0
  | .instrumentosCapital v x => if p.contem exercicio then v - x else 0

/-- Source: Lei 2/2014 [anexo] art. 18 n.º 12 (vigor 2014-01-21). Termination, retirement and other post-employment or long-term benefits that
are not employment income (CIRS art. 2 n.º 3 b) 3), first part) are taken when paid or made available, unless art. 43 covers
them; `none` means n.º 12 does not apply. -/
def dataGastoBeneficioPosEmprego (abrangidoArt43 rendimentoTrabalhoDependente : Bool)
    (pagoOuColocadoADisposicao : Date) : Option Date :=
  if abrangidoArt43 || rendimentoTrabalhoDependente then none else some pagoOuColocadoADisposicao

/-! ## Art. 22 — subsidies for non-current assets -/

inductive AtivoSubsidiado
  /-- a) Depreciable: depreciation of the period, minimum quota (art. 31-A n.º 4) and cost. -/
  | depreciavel (depreciacao quotaMinima custo : Int)
  /-- b) Intangible without defined useful life, spread over the number of periods of art. 45-A n.º 1. -/
  | intangivelSemVidaUtil (periodos45A : Nat)
  /-- c) Investment property or non-consumable biological asset at fair value: useful life implied by the minimum
  quota (art. 45-A n.ºs 2 and 3). -/
  | justoValor (vidaPelaQuotaMinima : Nat)
  /-- d) Any other: number of periods of inalienability under the law or contract of the subsidy, if any. -/
  | outro (periodosInalienavel : Option Nat)

/-- Source: Lei 2/2014 [anexo] art. 22 n.º 1 b), c) e d) (vigor 1900-01-01). Number of equal fractions; under d) ten years by default. `none`
for a), which follows the depreciation. -/
def AtivoSubsidiado.fracoes : AtivoSubsidiado → Option Nat
  | .depreciavel _ _ _ => none
  | .intangivelSemVidaUtil n => some n
  | .justoValor n => some n
  | .outro inal => some (inal.getD 10)

/-- Source: Lei 2/2014 [anexo] art. 22 n.º 1 e 2 (vigor 1900-01-01). Part of subsidy `s` included in taxable profit. In a) the share is
depreciation over cost, never below the share of the minimum quota (n.º 2). In the others `k` counts periods from 0; in d) with
the ten-year default, 0 is the period of receipt. In a) to c) receipt does not matter. -/
def inclusaoSubsidio (s : Int) (a : AtivoSubsidiado) (k : Nat) : Frac :=
  match a with
  | .depreciavel dep minima custo => ⟨s * max dep minima, custo⟩
  | _ => match a.fracoes with
    | some n => ⟨if k < n then s else 0, n⟩
    | none => ⟨0, 1⟩

theorem soma_mul (s : Int) (l : List (Int × Int)) :
    somaInt (l.map fun q => s * max q.1 q.2) = s * somaInt (l.map fun q => max q.1 q.2) := by
  induction l with
  | nil => simp [somaInt]
  | cons q l ih =>
    simp only [somaInt, List.map_cons, List.foldr_cons] at ih ⊢
    rw [ih, Int.mul_add]

/-- Practising less than the minimum quota does not defer the subsidy. Art. 31-A n.º 3 makes the unused minimum quota
non-deductible later, so the cost is used up by the yearly maxima of (depreciation, minimum quota); when they add up to
the cost, the yearly inclusions (over the common denominator `custo`) add up to exactly the subsidy. -/
theorem art22_subsidio_totalmente_incluido (s custo : Int) (anos : List (Int × Int))
    (h : somaInt (anos.map fun q => max q.1 q.2) = custo) :
    somaInt (anos.map fun q => (inclusaoSubsidio s (.depreciavel q.1 q.2 custo) 0).num) = s * custo := by
  simp only [inclusaoSubsidio]
  rw [soma_mul, h]

/-! ## Art. 23-A — non-deductible charges -/

/-- Holder of shares relevant to the 1 % test. `grau` is the degree of kinship; `doConjuge` says whose relative it is. -/
inductive TitularPartes
  | proprio
  | conjuge
  | ascendenteOuDescendente (doConjuge : Bool) (grau : Nat)
  | equiparadoPeloCSC
  | terceiro

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 6 (vigor 2022-06-28). Holdings attributed to the beneficiary: spouse, "respetivos ascendentes
ou descendentes até ao 2.º grau" and the Companies Code rules. With `soDoConjuge` "respetivos" means only the spouse's. -/
def TitularPartes.conta (soDoConjuge : Bool) : TitularPartes → Bool
  | .proprio | .conjuge | .equiparadoPeloCSC => true
  | .ascendenteOuDescendente doConj g => decide (g ≤ 2) && (doConj || !soDoConjuge)
  | .terceiro => false

/-- Holding in milli-percent of the share capital, direct and attributed. -/
def participacaoBeneficiario (soDoConjuge : Bool) (l : List (TitularPartes × Rate)) : Rate :=
  somaInt ((l.filter fun x => x.1.conta soDoConjuge).map (·.2))

structure ParticipacaoLucros where
  membroOrgaoSocial : Bool
  /-- Holding of the beneficiary (n.º 6), in milli-percent. -/
  participacao : Int
  /-- Monthly pay earned in the period whose result is shared. -/
  remuneracaoMensal : Int
  /-- Paid or made available by the end of the following tax period. -/
  pagaAteFimPeriodoSeguinte : Bool

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 1 n) e o) (vigor 2022-06-28). Non-deductible part of profit sharing `v`: all of it if not paid by
the end of the next period; otherwise, for officers holding at least 1 %, what exceeds twice the monthly pay. -/
def ParticipacaoLucros.naoDedutivel (b : ParticipacaoLucros) (v : Int) : Int :=
  if !b.pagaAteFimPeriodoSeguinte then v
  else if b.membroOrgaoSocial && decide (1000 ≤ b.participacao) then max 0 (v - 2 * b.remuneracaoMensal)
  else 0

/-- Payment linked to a preferential tax regime (LGT art. 63-D n.ºs 1 or 5). -/
structure PagamentoRegimeFavoravel where
  /-- Paid or due directly to persons resident abroad and subject there to such a regime. -/
  diretoABeneficiarioNoRegime : Bool
  /-- Paid into accounts at financial institutions resident or domiciled there. -/
  contaEmInstituicaoLa : Bool
  /-- n.º 7: paid or due indirectly to such persons. -/
  indiretoABeneficiarioNoRegime : Bool
  tinhaOuDeviaTerConhecimentoDoDestino : Bool
  /-- n.º 7: special relations with the recipients or with the agent, trustee or intermediary who pays them. -/
  relacoesEspeciais : Bool
  /-- The presumption of knowledge was rebutted. -/
  presuncaoIlidida : Bool
  provaOperacaoEfetiva : Bool
  caraterAnormal : Bool
  montanteExagerado : Bool

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 1 r) e n.º 7 (vigor 2022-06-28). Disallowed unless the taxpayer proves real operations, not
abnormal and not exaggerated. Indirect payments count if the destination was or should have been known, which special
relations make presumed. -/
def PagamentoRegimeFavoravel.recusado (p : PagamentoRegimeFavoravel) : Bool :=
  (p.diretoABeneficiarioNoRegime || p.contaEmInstituicaoLa ||
    (p.indiretoABeneficiarioNoRegime &&
      (p.tinhaOuDeviaTerConhecimentoDoDestino || (p.relacoesEspeciais && !p.presuncaoIlidida)))) &&
  !(p.provaOperacaoEfetiva && !p.caraterAnormal && !p.montanteExagerado)

/-- Charges of art. 23-A n.º 1, one constructor per paragraph, with the facts each one uses. -/
inductive Encargo
  /-- a) IRC, autonomous taxation and other taxes on profits. -/
  | impostoSobreLucros
  /-- b) -/
  | naoDocumentado
  /-- c) Documents failing art. 23 n.ºs 3 and 4, or issued by someone with a missing or invalid tax number, with
  cessation declared under art. 8 n.º 6, or without the registration declaration. -/
  | documento (incumpreArt23 nifInexistenteOuInvalido emitenteCessadoOficiosamente emitenteSemInscricao : Bool)
  /-- d) -/
  | ilicito
  /-- e) Fines and other charges, interest included. -/
  | multaOuCoima (infracaoOrigemContratual contrarioARegulamentacaoDaAtividade : Bool)
  /-- f) -/
  | tributoDeTerceiro (legalmenteObrigadoASuportar : Bool)
  /-- g) -/
  | indemnizacao (riscoSeguravel : Bool)
  /-- h) Travel allowances and own-car compensation. -/
  | ajudasDeCustoOuViaturaPropria (faturadoACliente mapaDeControlo : Bool) (parteTributadaIRS : Int)
  /-- i) Car rental: part matching depreciation not accepted under art. 34 n.º 1 c) and e). -/
  | aluguerViatura (parteDepreciacaoNaoAceite : Int)
  /-- j) Fuel: part without proof of use in own or leased goods and within normal consumption. -/
  | combustivel (parteSemProva : Int)
  /-- k) Pleasure boats and passenger aircraft. -/
  | barcoOuAeronave (servicoPublicoTransportes alugadoNaAtividadeNormal : Bool)
  /-- l) Capital losses on pleasure boats, tourism aircraft and light vehicles. -/
  | menosValiaBarcoAviaoViatura (servicoPublicoTransportes alugadoNaAtividadeNormal : Bool)
      (depreciavelAindaNaoAceite : Int)
  /-- m) Interest on shareholder loans; `aTaxaDaPortaria` is the interest at the rate set by ministerial order. -/
  | jurosDeSocios (aTaxaDaPortaria : Int) (aplicaSeArt63 : Bool)
  /-- n) and o) -/
  | participacaoNosLucros (b : ParticipacaoLucros)
  /-- p) -/
  | contribuicaoSetorBancario
  /-- q) -/
  | contribuicaoSetorEnergetico
  /-- r) -/
  | regimeFavoravel (p : PagamentoRegimeFavoravel)
  /-- s) -/
  | contribuicaoIndustriaFarmaceutica

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 1 a) a s) (vigor 2022-06-28). Part of a charge of `v` cents that is not deductible. -/
def Encargo.naoDedutivel (v : Int) : Encargo → Int
  | .impostoSobreLucros | .naoDocumentado | .ilicito
  | .contribuicaoSetorBancario | .contribuicaoSetorEnergetico | .contribuicaoIndustriaFarmaceutica => v
  | .documento a b c d => if a || b || c || d then v else 0
  | .multaOuCoima contratual regulamentacao => if !contratual || regulamentacao then v else 0
  | .tributoDeTerceiro obrigado => if obrigado then 0 else v
  | .indemnizacao seguravel => if seguravel then v else 0
  | .ajudasDeCustoOuViaturaPropria faturado mapa irs => if faturado || mapa then 0 else max 0 (v - irs)
  | .aluguerViatura parte => parte
  | .combustivel parte => parte
  | .barcoOuAeronave sp al => if sp || al then 0 else v
  | .menosValiaBarcoAviaoViatura sp al dep => if sp || al then 0 else max 0 (v - dep)
  | .jurosDeSocios taxa art63 => if art63 then 0 else max 0 (v - taxa)
  | .participacaoNosLucros b => b.naoDedutivel v
  | .regimeFavoravel p => if p.recusado then v else 0

/-- The partial amounts given as inputs are parts of the charge. -/
def Encargo.valido (v : Int) : Encargo → Prop
  | .ajudasDeCustoOuViaturaPropria _ _ irs => 0 ≤ irs
  | .aluguerViatura p | .combustivel p => 0 ≤ p ∧ p ≤ v
  | .menosValiaBarcoAviaoViatura _ _ dep => 0 ≤ dep
  | .jurosDeSocios t _ => 0 ≤ t
  | .participacaoNosLucros b => 0 ≤ b.remuneracaoMensal
  | _ => True

/-- No paragraph disallows more than the charge itself. -/
theorem art23A_entre_zero_e_total (v : Int) (hv : 0 ≤ v) (e : Encargo) (h : e.valido v) :
    0 ≤ e.naoDedutivel v ∧ e.naoDedutivel v ≤ v := by
  cases e <;> simp only [Encargo.naoDedutivel, ParticipacaoLucros.naoDedutivel, Encargo.valido] at h ⊢ <;>
    (repeat' split) <;> omega

/-- Cliff at 1 %: for an officer paid in time, reaching 1 % of the capital disallows everything above two monthly
salaries, while any lower holding disallows nothing. -/
theorem art23A_o_limiar_1pct (b : ParticipacaoLucros) (v : Int) (hm : b.membroOrgaoSocial = true)
    (hp : b.pagaAteFimPeriodoSeguinte = true) :
    0 < b.naoDedutivel v ↔ 1000 ≤ b.participacao ∧ 2 * b.remuneracaoMensal < v := by
  unfold ParticipacaoLucros.naoDedutivel
  simp only [hm, hp, Bool.not_true, Bool.true_and, decide_eq_true_eq, Bool.false_eq_true, if_false]
  split <;> omega

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 2 (vigor 2022-06-28). Part of a loss on equity instruments that does not count, for a loss in
period `t`: the profits distributed and gains on the same entity that benefited, in `t` or the four periods before, from
arts. 51, 91-A or 51-C, up to the loss. `beneficiados` lists (period, amount). -/
def perdaCapitalProprioNaoDedutivel (t : Nat) (perda : Int) (beneficiados : List (Nat × Int)) : Int :=
  min perda (somaInt ((beneficiados.filter fun b => decide (b.1 ≤ t) && decide (t ≤ b.1 + 4)).map (·.2)))

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 3 (vigor 2022-06-28). Charges borne on the transfer for consideration of equity instruments of
entities in a listed clearly more favourable regime are not accepted at all. -/
def gastoTransmissaoNaoAceite (entidadeEmRegimeListado : Bool) (gasto : Int) : Int :=
  if entidadeEmRegimeListado then gasto else 0

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 5 (vigor 2022-06-28). IRC of the following period when shared profits deducted in one period were
not paid in time: the tax saved by the deduction is added back with compensatory interest. -/
def ircPeriodoSeguinte (ircLiquidado ircPoupadoComDeducao jurosCompensatorios : Int)
    (pagaAteFimPeriodoSeguinte : Bool) : Int :=
  if pagaAteFimPeriodoSeguinte then ircLiquidado else ircLiquidado + ircPoupadoComDeducao + jurosCompensatorios

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 8 (vigor 2022-06-28). The notice asking for the proof of r) must give at least 30 days. -/
def prazoProvaValido (diasFixados : Nat) : Bool := decide (30 ≤ diasFixados)

/-- Source: Lei 2/2014 [anexo] art. 23-A n.º 9 (vigor 2022-06-28). For transparent professional companies an order may cap the number of
vehicles and their value; `none` means no cap was fixed. Gives the number and the unit value considered. -/
def veiculosConsiderados (sociedadeProfissionaisTransparente : Bool) (maxNumero : Option Nat)
    (maxValor : Option Int) (numero : Nat) (valor : Int) : Nat × Int :=
  if sociedadeProfissionaisTransparente then (min numero (maxNumero.getD numero), min valor (maxValor.getD valor))
  else (numero, valor)

/-! ## Art. 26 — inventories -/

inductive CriterioInventario
  /-- a) -/
  | custoAquisicaoOuProducao
  /-- b) -/
  | custoPadrao (tecnicasContabilisticasAdequadas : Bool)
  /-- c) `custoOnerosoOuIncerto`: in the sector, computing cost is excessively onerous or not reasonably exact (n.º 5). -/
  | precoVendaMenosMargem (custoOnerosoOuIncerto : Bool)
  /-- d) -/
  | precoVendaNaColheita (colhidoDeAtivoBiologico noMomentoDaColheita : Bool)
  /-- n.º 6: any other, with the date of the reasoned request and the authority's decision. -/
  | outro (requerimentoFundamentado : Option Date) (autorizadoPelaAT : Bool)

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 1, 5 e 6 (vigor 1900-01-01). Whether a measurement criterion is accepted. Other criteria need an
authorisation requested by the end `fimPeriodo` of the tax period. -/
def CriterioInventario.aceite (fimPeriodo : Date) : CriterioInventario → Bool
  | .custoAquisicaoOuProducao => true
  | .custoPadrao t => t
  | .precoVendaMenosMargem c => c
  | .precoVendaNaColheita b m => b && m
  | .outro (some pedido) aut => decide (pedido ≤ fimPeriodo) && aut
  | .outro none _ => false

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Acquisition or production cost, which may include borrowing costs and other
costs directly attributable under the accounting standards. -/
def custoInventario (base emprestimosAtribuiveis outrosAtribuiveis : Int) (opcaoDeIncluir : Bool) : Int :=
  if opcaoDeIncluir then base + emprestimosAtribuiveis + outrosAtribuiveis else base

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 1 c) e n.º 5 (vigor 1900-01-01). Whether deduction `d` from the selling price is admissible: the normal
profit margin or, when it is not easily determined (`none`), a deduction of at most 20 % of the price. -/
def deducaoMargemAdmissivel (preco : Int) (margemNormal : Option Int) (d : Int) : Bool :=
  match margemNormal with
  | some m => decide (d = m)
  | none => decide (0 ≤ d) && decide (100 * d ≤ 20 * preco)

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 1 d) (vigor 1900-01-01). Produce of biological assets at harvest: price less estimated costs at the
point of sale; transport and other costs of bringing it to market are not deducted. -/
def valorColheita (precoVenda custosNoPontoDeVenda _transporteEColocacaoNoMercado : Int) : Int :=
  precoVenda - custosNoPontoDeVenda

inductive PrecoVenda
  | elementosOficiais
  | ultimoPraticado (emCondicoesNormais : Bool)
  | correnteNoMercado (noTermoDoPeriodo idoneoOuControloInequivoco : Bool)

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Prices that count as selling prices. "Desde que sejam considerados idóneos ou de
controlo inequívoco" is attached to the last alternative only. -/
def PrecoVenda.atendivel : PrecoVenda → Bool
  | .elementosOficiais => true
  | .ultimoPraticado n => n
  | .correnteNoMercado t i => t && i

/-- Source: Lei 2/2014 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The authority may correct standard costs that lead to significant deviations. -/
def correcaoCustoPadraoPossivel (c : CriterioInventario) (desviosSignificativos : Bool) : Bool :=
  match c with
  | .custoPadrao _ => desviosSignificativos
  | _ => false

/-! ## Art. 31-B — exceptional impairments of non-current assets -/

/-- Scrapping, dismantling, abandonment or destruction of the asset, with the formalities of n.º 3. -/
structure Abate where
  data : Date
  comprovadoPorAuto : Bool
  testemunhasDoAuto : Nat
  factosIdentificadosEComprovados : Bool
  relacaoDiscriminativa : Bool
  /-- Notice to the tax office with place, date, time and total net tax value. -/
  comunicacao : Option Date

/-- 10 000 €, in cents. -/
def limiar31B : Cents := 1000000

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 3 c) e n.º 7 a) (vigor 2025-07-01). Notice at least 15 days before the scrapping, not required when
the net tax value before the events is 10 000 € or less. -/
def comunicacaoCumprida (valorLiquidoFiscal : Cents) (a : Abate) : Bool :=
  decide (valorLiquidoFiscal ≤ limiar31B) ||
  (match a.comunicacao with
   | some c => decide (c.toDays + 15 ≤ a.data.toDays)
   | none => false)

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 3 a) a c) e n.º 4 (vigor 2025-07-01). Formalities of the scrapping. They also apply, in the later
period when the scrapping happens, to the cases of n.º 2. -/
def formalidadesAbate (valorLiquidoFiscal : Cents) (a : Abate) : Bool :=
  a.comprovadoPorAuto && decide (2 ≤ a.testemunhasDoAuto) && a.factosIdentificadosEComprovados &&
  a.relacaoDiscriminativa && comunicacaoCumprida valorLiquidoFiscal a

structure PerdaImparidade where
  /-- Proven abnormal cause: disaster, natural phenomenon, exceptionally fast innovation, adverse legal change. -/
  causaAnormalComprovada : Bool
  ativoTangivel : Bool
  /-- Scrapping in the same tax period as the events, if it happened then. -/
  abateNoMesmoPeriodo : Option Abate
  /-- Start of the tax period after the one of the events. -/
  inicioPeriodoSeguinte : Date
  /-- Reasoned statement with its documents sent to the tax authority. -/
  exposicao : Option Date
  aceitePelaAT : Bool
  documentacaoNoProcessoFiscal : Bool
  valorLiquidoFiscal : Cents
  valoresRecuperaveis : Cents

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 2 e n.º 7 b) (vigor 2025-07-01). Route for intangibles, or when the scrapping is not in the same
period: acceptance asked by the end of the first month of the next period. Up to 10 000 € the statement is waived if the
documents are in the tax file. -/
def viaAceitacaoAT (p : PerdaImparidade) : Bool :=
  (decide (p.valorLiquidoFiscal ≤ limiar31B) && p.documentacaoNoProcessoFiscal) ||
  (match p.exposicao with
   | some d => decide (d ≤ fimPrimeiroMes p.inicioPeriodoSeguinte) && p.aceitePelaAT
   | none => false)

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 1, 2 e 3 (vigor 2025-07-01). Whether the loss may be accepted as a tax cost. Tangible assets scrapped
in the same period need only the formalities of n.º 3; every other case takes the route of n.º 2. Keeping the documents of
n.º 3 in the tax file (n.º 6) is a duty, not made here a condition of acceptance. In the cases of n.º 2, n.º 4 requires
`formalidadesAbate` in the period of the scrapping; as that may come later, it is checked apart from this decision. -/
def perdaAceite (p : PerdaImparidade) : Bool :=
  p.causaAnormalComprovada &&
  (match p.ativoTangivel, p.abateNoMesmoPeriodo with
   | true, some a => formalidadesAbate p.valorLiquidoFiscal a
   | _, _ => viaAceitacaoAT p)

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 3 (vigor 2025-07-01). Cost of the period for an accepted loss on a scrapped tangible asset: net tax
value less recoverable amounts. -/
def gastoAbate (p : PerdaImparidade) : Cents := p.valorLiquidoFiscal - p.valoresRecuperaveis

/-- Source: Lei 2/2014 [anexo] art. 31-B n.º 8 (vigor 2025-07-01). A loss on a depreciable asset that is not accepted is spread in equal parts over
the remaining useful life of `vidaRestante` periods, stopping at the period before the scrapping or transfer, if it comes in
period `saida`. `k` counts periods from 0. -/
def gastoPerdaNaoAceite (perda : Cents) (vidaRestante : Nat) (saida : Option Nat) (k : Nat) : Frac :=
  let dentro : Bool := decide (k < vidaRestante) && (match saida with | some s => decide (k < s) | none => true)
  ⟨if dentro then perda else 0, vidaRestante⟩

/-- Without any notice, a proper scrapping of a tangible asset in the same period passes exactly up to 10 000 €; one cent
more and the whole loss falls back on n.º 8. -/
theorem art31B_sem_aviso_iff (p : PerdaImparidade) (a : Abate) (hc : p.causaAnormalComprovada = true)
    (ht : p.ativoTangivel = true) (ha : p.abateNoMesmoPeriodo = some a) (h1 : a.comprovadoPorAuto = true)
    (h2 : 2 ≤ a.testemunhasDoAuto) (h3 : a.factosIdentificadosEComprovados = true)
    (h4 : a.relacaoDiscriminativa = true) (hn : a.comunicacao = none) :
    perdaAceite p = true ↔ p.valorLiquidoFiscal ≤ 1000000 := by
  simp [perdaAceite, formalidadesAbate, comunicacaoCumprida, limiar31B, hc, ht, ha, h1, h2, h3, h4, hn]

/-! ## Art. 40 — provision for environmental damage -/

/-- The closure plan: estimated charges and number of years of operation. -/
structure PlanoAmbiental where
  encargos : Int
  anos : Int

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 1 (vigor 2019-01-01). Annual allocation: estimated charges over planned years of operation. -/
def dotacaoAnual (p : PlanoAmbiental) : Frac := ⟨p.encargos, p.anos⟩

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 2 (vigor 2019-01-01). An amount other than that of n.º 1 is allowed for an irregular level of operation
when a plan that takes it into account is sent by the end of the first period in which costs of the provision are recognised. -/
def dotacaoDiferenteAdmitida (exploracaoIrregular : Bool) (comunicacaoDoPlano : Option Date)
    (fimPrimeiroPeriodoComGastos : Date) : Bool :=
  exploracaoIrregular &&
  (match comunicacaoDoPlano with
   | some d => decide (d ≤ fimPrimeiroPeriodoComGastos)
   | none => false)

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 3 e 5 (vigor 2019-01-01). Conditions of the provision: closure plan approved by the competent bodies, and a
fund of financial investments equal to the accumulated balance at the end of each period, waived when a guarantee must be given
to the body that approves the landscape recovery plan. -/
def provisaoAdmitida (planoPrevisionalAprovado caucaoExigida : Bool) (fundo saldoAcumulado : Int) : Bool :=
  planoPrevisionalAprovado && (caucaoExigida || decide (fundo = saldoAcumulado))

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 4 a) (vigor 2019-01-01). Case a): charges go up or years go down. -/
def revisaoA (velho novo : PlanoAmbiental) : Bool :=
  decide (velho.encargos < novo.encargos) || decide (novo.anos < velho.anos)

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 4 b) (vigor 2019-01-01). Case b): charges go down or years go up. -/
def revisaoB (velho novo : PlanoAmbiental) : Bool :=
  decide (novo.encargos < velho.encargos) || decide (velho.anos < novo.anos)

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 4 a) (vigor 2019-01-01). New annual allocation: charges not yet provisioned over the remaining years, the
period of the revision included. `decorridos` counts the complete years before it. -/
def dotacaoRevista (novo : PlanoAmbiental) (provisionado decorridos : Int) : Frac :=
  ⟨novo.encargos - provisionado, novo.anos - decorridos⟩

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 4 b) (vigor 2019-01-01). Excess of the provision for the years already elapsed, written back in the period of
the revision: what was provisioned above `encargos * decorridos / anos` of the new plan. -/
def reposicao (novo : PlanoAmbiental) (provisionado decorridos : Int) : Frac :=
  ⟨max 0 (provisionado * novo.anos - novo.encargos * decorridos), novo.anos⟩

/-- Cases a) and b) overlap exactly when charges and years move in the same direction. The article gives no order between
them; applying both is possible. -/
theorem art40_4_sobreposicao_iff (v n : PlanoAmbiental) :
    (revisaoA v n && revisaoB v n) = true ↔
      (v.encargos < n.encargos ∧ v.anos < n.anos) ∨ (n.encargos < v.encargos ∧ n.anos < v.anos) := by
  simp only [revisaoA, revisaoB, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  omega

/-- In the overlap the two cases pull apart exactly when b) finds an excess: that is when the allocation of a) alone is
below the uniform allocation `encargos / anos` of the new plan (fractions compared by cross-multiplication, which is
the usual order when `0 < dec < anos` and so both denominators are positive). -/
theorem art40_4_a_abaixo_da_uniforme_iff (n : PlanoAmbiental) (prov dec : Int) :
    (dotacaoRevista n prov dec).num * (dotacaoAnual n).den < (dotacaoAnual n).num * (dotacaoRevista n prov dec).den ↔
      0 < (reposicao n prov dec).num := by
  simp only [dotacaoRevista, dotacaoAnual, reposicao, Int.sub_mul, Int.mul_sub]
  omega

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 6 (vigor 2019-01-01). Number of tax periods after the one of closure in which the provision must be used:
three, or the number notified in advance, up to five in all. -/
def periodosParaAplicar (prorrogacaoComunicadaPreviamente : Option Nat) : Nat :=
  match prorrogacaoComunicadaPreviamente with
  | some n => max 3 (min n 5)
  | none => 3

/-- Source: Lei 2/2014 [anexo] art. 40 n.º 7 (vigor 2019-01-01). The part not used for its purpose is income of the last period allowed by n.º 6. Gives
the period, for a closure in period `encerramento`, and the amount. -/
def rendimentoProvisaoNaoAplicada (encerramento : Nat) (prorrogacao : Option Nat) (provisao aplicada : Int) :
    Nat × Int :=
  (encerramento + periodosParaAplicar prorrogacao, provisao - aplicada)

/-! ## Art. 42 — reconstitution of oil reserves -/

/-- Source: Lei 2/2014 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Deduction of a petroleum extraction company, scaled by 100 000: the lower of 30 % of gross
sales of oil from the concession areas and 45 % of the taxable base before this deduction (none when the base is not positive). -/
def deducaoJazidas (industriaExtrativaPetroleo : Bool) (vendasBrutas materiaColetavelSemDeducao : Int) : Int :=
  if industriaExtrativaPetroleo then min (30000 * vendasBrutas) (45000 * max 0 materiaColetavelSemDeducao) else 0

/-- Source: Lei 2/2014 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Amount, scaled by 100 000, invested in oil prospecting or research in Portugal in the
three periods after period `t`; `inv` lists (period, amount). -/
def investidoATempo (t : Nat) (inv : List (Nat × Int)) : Int :=
  100000 * somaInt ((inv.filter fun i => decide (t < i.1) && decide (i.1 ≤ t + 3)).map (·.2))

/-- Source: Lei 2/2014 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Correction in the period of the failure, scaled, if only the part not invested is
corrected. -/
def correcaoFalta (deducao investido : Int) : Int := max 0 (deducao - investido)

/-- Source: Lei 2/2014 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Correction, scaled, if the failure undoes the whole deduction. -/
def correcaoTotal (deducao investido : Int) : Int := if investido < deducao then deducao else 0

/-- Source: Lei 2/2014 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Profits equal to the amount not yet invested must stay undistributed (scaled amounts). -/
def distribuicaoPermitida (lucrosDistribuiveis distribuido deducao investido : Int) : Bool :=
  decide (distribuido ≤ lucrosDistribuiveis - max 0 (deducao - investido))

/-- The sales limit governs exactly while sales do not exceed one and a half times the taxable base. -/
theorem art42_limite_vendas_iff (v m : Int) (hm : 0 ≤ m) :
    deducaoJazidas true v m = 30000 * v ↔ 2 * v ≤ 3 * m := by
  simp only [deducaoJazidas, if_true]
  omega

/-- The two readings of the correction differ exactly when part, but not all, of the deduction was invested. -/
theorem art42_correcoes_diferem_iff (d i : Int) (hi : 0 ≤ i) :
    correcaoFalta d i ≠ correcaoTotal d i ↔ 0 < i ∧ i < d := by
  unfold correcaoFalta correcaoTotal
  split <;> omega

/-! ## Art. 44 — contributions to business associations -/

/-- Source: Lei 2/2014 [anexo] art. 44 n.º 1 e 2 (vigor 1900-01-01). Cost accepted, scaled by 100 000, for contributions paid under the statutes of the
association: 150 % of them, at most 2 per thousand of turnover. -/
def gastoQuotizacoes (conformeEstatutos : Bool) (quotizacoes volumeNegocios : Int) : Int :=
  if conformeEstatutos then min (150000 * quotizacoes) (200 * volumeNegocios) else 0

/-- The cap is on the increased amount, so above 2 per thousand of turnover this article accepts less than was paid.
Whether the rest can be deducted under the general rule of art. 23 is not said here. -/
theorem art44_menos_do_que_o_pago_iff (q v : Int) (hq : 0 < q) :
    gastoQuotizacoes true q v < 100000 * q ↔ 200 * v < 100000 * q := by
  simp only [gastoQuotizacoes, if_true]
  omega

end Law.Acts.Lei_2_2014.P001
