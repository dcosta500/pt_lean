import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Lei n.º 22-A/2007 — Código do ISV (ctx `anexo`) and Código do IUC (ctx `anexo2`), batch 003

## Formalized
* CISV arts. 57-A and 57-B (large families: 50 % exemption, household, dependants), 58, 59 and 60 (transfer of
  residence), 62 (diplomatic and consular staff), 63 (staff of the European Communities), 63-A (vehicles inherited
  abroad), 66 (proof of a união de facto).
* CIUC arts. 5 (exemptions), 6 (chargeable event), 16 (assessment), 17 (deadlines and instalments), 17-A (late
  registration of a verbal sale), 18 (ex officio assessment), 23 (immediate payment).
* DL 161/2026 [decreto] art. 6 n.º 1 (how IUC is paid in 2027), because it displaces CIUC art. 17 n.º 3 that year.

## Modelling choices
* Money is integer cents. Nothing in these articles says how to round, so a half or a twelfth is kept exact by
  multiplying the amount by 2 or by 12; the docstring says so.
* Periods in days are `Date.addDays`, in months or years `Civil.GeralObrigacoes.addMonths`/`addYears` (Código Civil
  art. 279). The move of a deadline to the next working day (CPPT art. 20 n.º 1) is not applied.
* Ages are completed years; lengths of ownership, residence or service given in months are completed months.
* Facts to be proved or judged are `Bool` inputs.

## Readings
* "maiores de 18 anos" (CISV art. 58 n.º 1) is 18 or more; "não tendo mais de 25 anos" (art. 57-B) is at most 25.
* CISV art. 59 n.º 3: "até dois anos" qualifies only the "execução de funções de duração determinada".
* CISV art. 59 n.º 5 ("sempre que") is taken as the full definition of those duties: without a work contract with a
  person resident in Portugal, pay and income declared here, a job abroad does not fall under n.º 3 whatever its length.
* CISV art. 59 n.º 2: "não podendo cada período ser inferior a 183 dias por ano civil" is read both ways, stay by
  stay (`leituraPorPeriodo`) and as a yearly total (`leituraPorAno`).
* CISV art. 62 n.º 1: the two-vehicle case covers an accompanying unido de facto, whom the text names twice, although
  it also says "no caso de serem casados".
* CIUC art. 5 n.º 10: a registration on any day of month m has m − 1 complete months behind it.
* CIUC art. 17 n.º 3 does not say that instalments are equal, so only their number and months are given.

## Findings
1. CIUC art. 16 n.º 7 a) sends to the tax office "os casos previstos nos n.os 5 e 7 do artigo 17.º". After DL 161/2026
   n.º 5 only says that the payment slips of the later instalments are obtained on the portal; it is not a case of
   assessment. The reactivated registration (n.º 6) and the F-category engine change (n.º 8), which have the
   same 30-day deadline as n.º 7, are left out (`art16_n7_remissao`, `art16_n7_reativacao_sem_balcao`). In Lei
   82-B/2014 [corpo] art. 214, n.º 5 was the case that is now n.º 7.
2. CIUC art. 16 n.º 8 c) copies the list of art. 5 n.º 1 e) but omits "veículos dedicados ao transporte de doentes":
   alone in that alínea, they must prove the exemption every year by the end of February (`art16_n8_transporte_doentes`).
3. CISV art. 59 n.º 2, read stay by stay, undoes the relief of n.º 1 a) for countries with limits on stay: each
   stay must already last 183 days, about the whole six months (`art59_interpolacao_inutil`,
   `art59_interpolacao_184`). Read as a yearly total the relief works (`art59_leituras_diferem`).
4. DL 161/2026 art. 6 n.º 1 b) applies to the 2027 instalments "o disposto no n.º 8 do artigo 17.º", which is the
   engine-change deadline; payment in full is n.º 4 and acceleration of the instalments is n.º 9
   (`dl161_art6_remissao`).

## Observations that are not findings
* CISV art. 63 wants 12 months of ownership, the general art. 58 n.º 1 only six; whoever meets art. 58 is not
  stopped by failing art. 63 (`art58_aberto_quando_art63_fechado`).
* CIUC art. 6 n.º 2 counts days per calendar year, so 366 days in a row may stay below it (`art6_366_dias_sem_facto`).
* CISV art. 57-B n.º 1 does not list the união de facto, although art. 66 rules its proof for the whole code.

## Left out
* Conditions of other articles: request deadlines, one vehicle per beneficiary, five and ten year limits (CISV arts.
  45, 47, 48, 50); the additional IUC on diesel; the definition of normal residence (CISV art. 30 n.os 6 to 8, input).
* CIUC art. 16 n.os 1 and 10, art. 23 n.os 4 and 5 (competence and internal handling of receipts).
* DL 161/2026 takes effect on 1 January 2027 (its art. 7): the CIUC arts. 5, 16 and 17 below are for taxes from 2027 on.
-/

namespace Law.Acts.Lei_22_A_2007.P003
open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## CISV arts. 57-A and 57-B — large families -/

/-- How a person is linked to those who head the household. -/
inductive Vinculo | filho | adotado | enteado | tutela
  deriving DecidableEq, Repr

/-- A candidate dependant. `tutela` is guardianship by one of the heads of the household: current for a minor; for an
adult, in force until majority (n.º 2 b)) or still in force (n.º 2 c), `tutelaAtual`). -/
structure Pessoa where
  vinculo : Vinculo
  idade : Nat
  emancipado : Bool
  /-- "devidamente identificados pelo número fiscal de contribuinte na declaração de rendimentos" -/
  nifNaDeclaracao : Bool
  /-- attended in the tax year the 11th or 12th grade, or a middle or higher education establishment -/
  frequentouEnsino : Bool
  rendimentoAnual : Cents
  /-- "inaptos para o trabalho e para angariar meios de subsistência" -/
  inapto : Bool
  tutelaAtual : Bool
  deriving Repr

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 2 a) (vigor 2015-07-13). Minors: not emancipated, or under guardianship. -/
def dependenteMenor (p : Pessoa) : Bool :=
  decide (p.idade < 18) && (decide (p.vinculo = .tutela) || !p.emancipado)

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 2 b) (vigor 2015-07-13). Adults up to 25, in education, whose annual
income does not exceed one *monthly* minimum wage `rmmg`, as the text says ("anualmente … retribuição mínima mensal"). -/
def dependenteEstudante (rmmg : Cents) (p : Pessoa) : Bool :=
  decide (18 ≤ p.idade) && decide (p.idade ≤ 25) && decide (p.rendimentoAnual ≤ rmmg) && p.frequentouEnsino

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 2 c) (vigor 2015-07-13). Adults unfit for work, of any age, with
income not above the highest national minimum wage. The text gives no period for that income: `rendimento` and `smn`
must be given for the same one. -/
def dependenteInapto (smn rendimento : Cents) (p : Pessoa) : Bool :=
  decide (18 ≤ p.idade) && p.inapto && decide (rendimento ≤ smn) && (decide (p.vinculo ≠ .tutela) || p.tutelaAtual)

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 2 (vigor 2015-07-13). Dependant: identified by tax number in the
income tax return and within one of a), b), c). `rendInapto` is the income compared in c). -/
def dependente (rmmg smn rendInapto : Cents) (p : Pessoa) : Bool :=
  p.nifNaDeclaracao && (dependenteMenor p || dependenteEstudante rmmg p || dependenteInapto smn rendInapto p)

/-- The situation of the adult(s) heading the household. -/
inductive Situacao
  | conjuges (separadosJudicialmente : Bool)
  /-- one spouse or ex-spouse after judicial separation, nullity, annulment or dissolution of the marriage -/
  | conjugeOuExConjuge (separacaoJudicialOuFimDoCasamento : Bool)
  | paiOuMae (solteiro : Bool)
  | adotante (solteiro : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 1 a) a d) (vigor 2015-07-13). Which heads, with their dependants, are a household. -/
def agregadoFamiliar : Situacao → Bool
  | .conjuges sep => !sep
  | .conjugeOuExConjuge s => s
  | .paiOuMae s => s
  | .adotante s => s
  | .outra => false

/-- An emancipated child of 17 is no dependant under any alínea, and becomes one at 18 if studying on a low income. -/
theorem emancipado_so_aos_18 (rmmg smn r : Cents) (p : Pessoa) (hv : p.vinculo ≠ .tutela) (he : p.emancipado = true)
    (hn : p.nifNaDeclaracao = true) (hf : p.frequentouEnsino = true) (hr : p.rendimentoAnual ≤ rmmg) :
    dependente rmmg smn r { p with idade := 17 } = false ∧ dependente rmmg smn r { p with idade := 18 } = true := by
  simp [dependente, dependenteMenor, dependenteEstudante, dependenteInapto, hv, he, hn, hf, hr]

/-- The income of a minor is irrelevant, whereas at 18 (if fit for work) one cent above a monthly wage in the whole
year excludes the same person. -/
theorem rendimento_so_conta_aos_18 (rmmg smn r : Cents) (p : Pessoa) (he : p.emancipado = false)
    (hn : p.nifNaDeclaracao = true) (hi : p.inapto = false) (hr : rmmg < p.rendimentoAnual) :
    dependente rmmg smn r { p with idade := 17 } = true ∧ dependente rmmg smn r { p with idade := 18 } = false := by
  have : ¬ p.rendimentoAnual ≤ rmmg := Int.not_le.mpr hr
  simp [dependente, dependenteMenor, dependenteEstudante, dependenteInapto, he, hn, hi, this]

/-- Source: Lei 22-A/2007 [anexo] art. 57-A n.º 1 a) e b) (vigor 2020-04-01). `idades` are the ages of the
dependants (art. 57-B): more than three, or exactly three with at least two under 8. -/
def familiaNumerosa (idades : List Nat) : Bool :=
  decide (3 < idades.length) || (decide (idades.length = 3) && decide (2 ≤ idades.countP (· < 8)))

/-- Source: Lei 22-A/2007 [anexo] art. 57-B n.º 2 (vigor 2015-07-13). Ages of those in the household who are dependants;
each person comes with the income compared in c). -/
def idadesDependentes (rmmg smn : Cents) (pessoas : List (Pessoa × Cents)) : List Nat :=
  (pessoas.filter (fun x => dependente rmmg smn x.2 x.1)).map (·.1.idade)

/-- Specific CO2 emissions in g/km under each test cycle, when there is a value for it. -/
structure CO2 where
  nedc : Option Nat
  wltp : Option Nat
  deriving DecidableEq, Repr

/-- Emissions within the NEDC limit `n` or within the WLTP limit `w`. -/
def CO2.ate (c : CO2) (n w : Nat) : Bool := c.nedc.any (· ≤ n) || c.wltp.any (· ≤ w)

/-- Source: Lei 22-A/2007 [anexo] art. 57-A n.os 1, 2 e 3 (vigor 2020-04-01). Right to the exemption: a household
(art. 57-B) with the required dependants among `pessoas`, a passenger car with more than five seats, emissions up to 150 g/km NEDC or 173 g/km
WLTP, and a request to the tax authority. -/
def direito57A (rmmg smn : Cents) (s : Situacao) (pessoas : List (Pessoa × Cents)) (ligeiroPassageiros : Bool) (lugares : Nat) (co2 : CO2)
    (pedidoAT : Bool) : Bool :=
  agregadoFamiliar s && familiaNumerosa (idadesDependentes rmmg smn pessoas) && ligeiroPassageiros && decide (5 < lugares) && co2.ate 150 173 && pedidoAT

/-- Source: Lei 22-A/2007 [anexo] art. 57-A n.os 1 e 2 (vigor 2020-04-01). *Twice* the amount exempted on a tax of
`isv` cents: 50 % of the tax, at most 7 800 €. Zero without the right. -/
def isencao57Ax2 (direito : Bool) (isv : Cents) : Int := if direito then min isv (2 * 780000) else 0

/-- One more dependant never removes the right. -/
theorem familiaNumerosa_cons (a : Nat) (l : List Nat) (h : familiaNumerosa l = true) :
    familiaNumerosa (a :: l) = true := by
  simp [familiaNumerosa] at h ⊢; omega

/-- The 7 800 € ceiling reduces the benefit exactly when the tax exceeds 15 600 €. -/
theorem teto57A_iff (isv : Cents) : isencao57Ax2 true isv < isv ↔ 1560000 < isv := by
  simp only [isencao57Ax2, if_true]; delta Cents at *; omega

/-! ## CISV arts. 58 to 60 — transfer of residence -/

/-- Why someone was abroad, for art. 59 n.os 3 to 5. -/
inductive MotivoEstada
  /-- course of a university or other educational institution, or practical training related to it -/
  | estudos (investigacaoIndependente : Bool)
  | estagio
  /-- work abroad of fixed duration in months; the three facts are those of n.º 5 -/
  | funcoes (meses : Nat) (contratoComResidentePT remuneracaoAuferida declarouRendimentosPT : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 59 n.os 3, 4 e 5 (vigor 2018-01-01). Stays that do not make one a resident
abroad: studies (not independent research), traineeships, and fixed-term duties of up to two years, i.e. under a work
contract with a person resident in Portugal, paid, with the income declared in Portugal. -/
def naoResidenteNoEstrangeiro : MotivoEstada → Bool
  | .estudos inv => !inv
  | .estagio => true
  | .funcoes m c r d => c && r && d && decide (m ≤ 24)
  | .outro => false

/-- A stay in the country of origin within one calendar year; a stay across New Year is entered once per year. -/
structure Estada where
  ano : Nat
  dias : Nat
  deriving DecidableEq, Repr

def totalDias (l : List Estada) : Nat := (l.map (·.dias)).sum
def diasNoAno (l : List Estada) (a : Nat) : Nat := totalDias (l.filter (·.ano = a))

/-- Source: Lei 22-A/2007 [anexo] art. 59 n.º 2 (vigor 2018-01-01). "não podendo cada período ser inferior a 183 dias
por ano civil", reading 1: every single stay lasts at least 183 days. -/
def leituraPorPeriodo (l : List Estada) : Bool := l.all (fun e => decide (183 ≤ e.dias))

/-- Source: Lei 22-A/2007 [anexo] art. 59 n.º 2 (vigor 2018-01-01). Reading 2: the stays of each calendar year add up
to at least 183 days. -/
def leituraPorAno (l : List Estada) : Bool := l.all (fun e => decide (183 ≤ diasNoAno l e.ano))

/-- Source: Lei 22-A/2007 [anexo] art. 59 n.os 1 a) e 2 (vigor 2018-01-01). Residence abroad for six months, `seis`
days long: one unbroken period (`maiorSeguido` days), or, only if the country limits stays, separate stays counted
together, on a consular certificate, and subject to the minimum of n.º 2 in the chosen `leitura`. -/
def residenciaSeisMeses (leitura : List Estada → Bool) (seis maiorSeguido : Nat) (restricoesEstada certificadoConsular : Bool)
    (l : List Estada) : Bool :=
  decide (seis ≤ maiorSeguido) ||
    (restricoesEstada && certificadoConsular && leitura l && decide (seis ≤ totalDias l))

/-- Six calendar months last 181 to 184 days (for start days up to the 28th, where no month end is cut). -/
theorem seisMeses_dias (y m d : Nat) (hy : 1 ≤ y) (hm : 1 ≤ m ∧ m ≤ 12) (hd : 1 ≤ d ∧ d ≤ 28) :
    (Date.toDays ⟨y, m, d⟩) + 181 ≤ (addMonths ⟨y, m, d⟩ 6).toDays ∧
    (addMonths ⟨y, m, d⟩ 6).toDays ≤ (Date.toDays ⟨y, m, d⟩) + 184 := by
  have hmin : ∀ a b, min d (Date.daysInMonth a b) = d := fun a b => by
    have := Law.Civil.GeralObrigacoes.dim_ge a b; omega
  have hc : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega
  simp only [addMonths, hmin, Law.Civil.GeralObrigacoes.monthIndex]
  rcases hc with h | h | h | h | h | h | h | h | h | h | h | h <;> subst h
  all_goals
    first
      | (have h1 : (y * 12 + (1 - 1) + 6) / 12 = y ∧ (y * 12 + (1 - 1) + 6) % 12 = 6 := by omega
         simp only [h1.1, h1.2, Date.toDays]; simp; omega)
      | (simp only [Date.toDays]
         split <;> split <;> omega)

/-- Finding 3, reading 1: whenever six months are 183 days or fewer, separate stays that each satisfy n.º 2 contain
one stay that is already six months long, so being allowed to add stays up gives nothing. -/
theorem art59_interpolacao_inutil (seis : Nat) (l : List Estada) (h0 : 0 < seis) (hs : seis ≤ 183)
    (hl : leituraPorPeriodo l = true) (ht : seis ≤ totalDias l) : ∃ e ∈ l, seis ≤ e.dias := by
  cases l with
  | nil => simp [totalDias] at ht; omega
  | cons e l => exact ⟨e, by simp, by simp [leituraPorPeriodo] at hl; omega⟩

/-- Finding 3, reading 1, when the six months are 184 days: if no stay is long enough by itself, every stay is of
exactly 183 days and there are at least two of them. -/
theorem art59_interpolacao_184 (l : List Estada) (hl : leituraPorPeriodo l = true) (ht : 184 ≤ totalDias l)
    (hn : ∀ e ∈ l, e.dias < 184) : (∀ e ∈ l, e.dias = 183) ∧ 2 ≤ l.length := by
  have h : ∀ e ∈ l, e.dias = 183 := fun e he => by
    have h1 : 183 ≤ e.dias := by simpa using List.all_eq_true.mp hl e he
    have := hn e he; omega
  refine ⟨h, ?_⟩
  match l, ht, h with
  | [], ht, _ => simp [totalDias] at ht
  | [e], ht, h => have := h e (by simp); simp [totalDias] at ht; omega
  | _ :: _ :: _, _, _ => simp

/-- The two readings differ: two stays of 92 days in one year are enough under reading 2 and not under reading 1. -/
theorem art59_leituras_diferem :
    residenciaSeisMeses leituraPorAno 184 92 true true [⟨2025, 92⟩, ⟨2025, 92⟩] = true ∧
    residenciaSeisMeses leituraPorPeriodo 184 92 true true [⟨2025, 92⟩, ⟨2025, 92⟩] = false := by decide

/-- Facts about the vehicle for art. 60. -/
structure Veiculo60 where
  /-- to be released for consumption on the occasion of the transfer of residence -/
  porOcasiaoDaTransferencia : Bool
  /-- bought in the country of origin or in one where the owner also lived before -/
  adquiridoOndeResidiu : Bool
  /-- what was proved about purchase under general tax conditions and no relief on dispatch or export, if anything -/
  provaTributacaoNormal : Option Bool
  /-- number plate of a normal series, not temporary -/
  placaSerieNormal : Bool
  /-- complete months of ownership in the country of origin before the transfer, counted from the ownership document or
  from the date of the financial lease -/
  mesesPropriedade : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 60 n.º 1 b) (vigor 2018-01-01). Bought where the owner lived, under general tax
conditions and without relief on export; this last fact is presumed from a normal-series plate unless proved otherwise. -/
def condicaoB (v : Veiculo60) : Bool := v.adquiridoOndeResidiu && v.provaTributacaoNormal.getD v.placaSerieNormal

/-- The persons of art. 60 n.º 2. -/
inductive Titular60
  | membroOrganizacaoInternacional
  | forcasArmadasNATOouFuncionarioCivil
  /-- art. 58 n.º 2 c): staff hired abroad for Portuguese posts or services -/
  | contratadoNoEstrangeiro
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 60 n.º 2 (vigor 2018-01-01). Alínea b) is waived for these persons once they have
ceased their duties. For members of international organisations the conditions agreed by convention are an input. -/
def dispensaB (t : Titular60) (cessouFuncoes condicoesConvencionadas : Bool) : Bool :=
  cessouFuncoes && match t with
    | .membroOrganizacaoInternacional => condicoesConvencionadas
    | .forcasArmadasNATOouFuncionarioCivil | .contratadoNoEstrangeiro => true
    | .outro => false

/-- Source: Lei 22-A/2007 [anexo] art. 60 n.º 1 (vigor 2018-01-01). The cumulative conditions on the vehicle, with the
six months of ownership of c) and `dispensa` for b) from n.º 2. -/
def condicoes60 (dispensa : Bool) (v : Veiculo60) : Bool :=
  v.porOcasiaoDaTransferencia && (dispensa || condicaoB v) && decide (6 ≤ v.mesesPropriedade)

/-- Source: Lei 22-A/2007 [anexo] art. 59 n.º 6 (vigor 2018-01-01). The move required by art. 58 n.º 1 means fixing normal
residence in Portugal under art. 30 n.os 6 to 8, whose outcome is `normalPT`. -/
def transferenciaRelevante (saiuDoPaisDeOrigem normalPT : Bool) : Bool := saiuDoPaisDeOrigem && normalPT

/-- Source: Lei 22-A/2007 [anexo] art. 58 n.º 1 (vigor 2018-01-01). General case: an adult who owns the vehicle and moves
residence to Portugal, with six months of residence abroad (`residencia`, art. 59 n.os 1 and 2) not excluded by art. 59
n.º 3, a relevant move (`transferencia`, see `transferenciaRelevante`), a request and the vehicle conditions of art. 60. -/
def isento58n1 (idade : Nat) (proprietario residencia : Bool) (motivo : MotivoEstada) (transferencia pedido veiculoOk : Bool) : Bool :=
  decide (18 ≤ idade) && proprietario && residencia && !naoResidenteNoEstrangeiro motivo && transferencia && pedido && veiculoOk

/-- The four professional situations of art. 58 n.º 2. -/
inductive Atividade58
  | cooperante
  /-- teacher abroad in courses in Portuguese or on Portuguese culture, on the published lists -/
  | professor (constaDasListas : Bool)
  /-- hired abroad to serve in Portuguese diplomatic or consular posts or to represent Portuguese public services -/
  | contratadoNoEstrangeiro
  | organizacaoInternacional (portugalParteContratante : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 58 n.º 2 a) a d) (vigor 2018-01-01). Whether the activity is one of those listed. -/
def atividadeAbrangida : Atividade58 → Bool
  | .cooperante | .contratadoNoEstrangeiro => true
  | .professor l => l
  | .organizacaoInternacional p => p
  | .outra => false

/-- Source: Lei 22-A/2007 [anexo] art. 58 n.º 2 (vigor 2018-01-01). Portuguese or EU nationals who worked 24 months in
another country in a listed activity, with income effectively taxed in Portugal, on request with the documents of
art. 59 n.º 1 b), for a vehicle that meets art. 60. -/
def isento58n2 (nacionalPTouUE : Bool) (mesesAtividade : Nat) (rendimentosTributadosPT : Bool) (a : Atividade58)
    (pedidoDocumentado veiculoOk : Bool) : Bool :=
  nacionalPTouUE && decide (24 ≤ mesesAtividade) && rendimentosTributadosPT && atividadeAbrangida a && pedidoDocumentado && veiculoOk

/-! ## CISV arts. 62, 63, 63-A, 66 -/

/-- Source: Lei 22-A/2007 [anexo] art. 62 n.os 1 e 3 (vigor 1900-01-01). Months of ownership needed before the end of the
duties: 12, or six after an unforeseeable transfer beyond the applicant's control that makes the 12 impossible. -/
def mesesPropriedade62 (transferenciaImprevisivel : Bool) : Nat := if transferenciaImprevisivel then 6 else 12

/-- Source: Lei 22-A/2007 [anexo] art. 62 (vigor 1900-01-01). Career diplomats, consular staff and equivalent
(`estatuto`) returning after their duties end, with the DAV and the certificate of the foreign ministry (n.º 2). Each
vehicle is (months owned, engine cm³). One vehicle has no engine limit; two need a spouse or unido de facto who went along,
at most 3500 cm³ together, and one registered in that person's name. -/
def isento62 (estatuto regressaAposCessacao docsN2 imprevisivel conjugeAcompanhou umEmNomeDoConjuge : Bool) : List (Nat × Nat) → Bool
  | [v] => estatuto && regressaAposCessacao && docsN2 && decide (mesesPropriedade62 imprevisivel ≤ v.1)
  | [v, w] => estatuto && regressaAposCessacao && docsN2 && decide (mesesPropriedade62 imprevisivel ≤ v.1)
      && decide (mesesPropriedade62 imprevisivel ≤ w.1) && conjugeAcompanhou && decide (v.2 + w.2 ≤ 3500) && umEmNomeDoConjuge
  | _ => false

/-- The engine limit applies only to a pair: if the two vehicles exceed 3500 cm³ together the pair is refused, while
each of them alone, however large, would be exempt. -/
theorem art62_limite_so_para_dois (imp c n : Bool) (v w : Nat × Nat) (hv : 12 ≤ v.1) (hw : 12 ≤ w.1) (h : 3500 < v.2 + w.2) :
    isento62 true true true imp c n [v, w] = false ∧ isento62 true true true imp c n [v] = true ∧
    isento62 true true true imp c n [w] = true := by
  have : ¬ v.2 + w.2 ≤ 3500 := by omega
  cases imp <;> simp [isento62, mesesPropriedade62, this] <;> omega

/-- Source: Lei 22-A/2007 [anexo] art. 63 (vigor 2022-06-28). Staff of the European Communities with at least 12 months of
actual service who settle (again) in Portugal after their duties definitively end: one vehicle, bought in the State of last
or earlier residence and owned for at least 12 months before the transfer; DAV and certificate of the institution (n.º 2). -/
def isento63 (funcionarioOuAgenteCE : Bool) (mesesFuncoes : Nat) (cessacaoDefinitiva residenciaPT adquiridoOndeResidiu : Bool)
    (mesesPropriedade : Nat) (docsN2 : Bool) : Bool :=
  funcionarioOuAgenteCE && decide (12 ≤ mesesFuncoes) && cessacaoDefinitiva && residenciaPT && adquiridoOndeResidiu
    && decide (12 ≤ mesesPropriedade) && docsN2

/-- With 6 to 11 months of ownership art. 63 is closed, but the general exemption of art. 58 n.º 1 is open to an adult
who meets its other conditions. -/
theorem art58_aberto_quando_art63_fechado (idade mf : Nat) (v : Veiculo60) (a b c d e : Bool) (hi : 18 ≤ idade)
    (h6 : 6 ≤ v.mesesPropriedade) (h12 : v.mesesPropriedade < 12) (ho : v.porOcasiaoDaTransferencia = true)
    (hB : condicaoB v = true) :
    isento63 a mf b c d v.mesesPropriedade e = false ∧
    isento58n1 idade true true .outro true true (condicoes60 false v) = true := by
  have : ¬ 12 ≤ v.mesesPropriedade := by omega
  simp [isento63, isento58n1, condicoes60, naoResidenteNoEstrangeiro, hi, h6, ho, hB, this]

/-- Source: Lei 22-A/2007 [anexo] art. 63-A (vigor 1900-01-01). Vehicle of a person resident abroad inherited by a
resident in Portugal: exempt if requested within 24 months of the death, with a certificate of a notary or other competent
authority of the State of origin proving the succession. -/
def isento63A (proprietarioResidiaFora herdeiroResidentePT certificadoSucessao : Bool) (obito pedido : Date) : Bool :=
  proprietarioResidiaFora && herdeiroResidentePT && certificadoSucessao && decide (pedido ≤ addMonths obito 24)

/-- Source: Lei 22-A/2007 [anexo] art. 66 (vigor 1900-01-01). Proof of a união de facto under the CISV needs all of:
a) parish declaration of more than two years in a shared household; b) the same tax domicile over the last two years;
c) declaration of both, on their honour, that they accept the union and that it has lasted more than two years. -/
def provaUniaoDeFacto (declaracaoJuntaMaisDe2Anos domicilioFiscalComum2Anos declaracaoDeAmbosMaisDe2Anos : Bool) : Bool :=
  declaracaoJuntaMaisDe2Anos && domicilioFiscalComum2Anos && declaracaoDeAmbosMaisDe2Anos

/-! ## CIUC art. 5 — exemptions -/

/-- IUC vehicle categories (CIUC art. 2 n.º 1). -/
inductive Cat | A | B | C | D | E | F | G
  deriving DecidableEq, Repr

/-- More than 30 years old at `hoje`. The text does not say from when age is counted: `origem` is that date. -/
def maisDe30Anos (origem hoje : Date) : Bool := decide (addYears origem 30 < hoje)

/-- The vehicle kinds of art. 5 n.º 1 e). -/
inductive TipoE
  | naoMotorizado | exclusivamenteEletrico | renovavelNaoCombustivel | especialMercadoriasSemCapacidade
  | ambulancia
  /-- "veículos dedicados ao transporte de doentes nos termos da regulamentação aplicável" -/
  | transporteDoentes
  | funerario | tratorAgricola
  deriving DecidableEq, Repr

/-- The grounds of art. 5 n.º 1, one per alínea (split where the text has distinct cases), with their facts. -/
inductive Fundamento
  /-- a), first part: central, regional or local administration, armed and security forces -/
  | aAdministracao
  /-- a), second part: bought by fire brigade associations or municipalities for the missions of their fire brigades -/
  | aBombeiros (paraMissoesDoCorpoDeBombeiros : Bool)
  /-- b): foreign States, missions, international organisations, European agencies and their staff -/
  | bEstadosEstrangeiros (automovelOuMotociclo obrigatorioPorDireitoInternacional despachoN3 : Bool)
  | cMuseuPublico (automovelOuMotociclo : Bool) (origem hoje : Date) (usoOcasional : Bool) (kmAno : Nat)
  | dInteresseHistorico (cat : Cat) (origem hoje : Date) (reconhecido usoOcasional : Bool) (kmAno : Nat)
  | eEspeciais (t : TipoE)
  | fTaxi (cat : Cat) (co2 : CO2) (aluguerTouTaxi : Bool)
  | gApreendido (apreensaoEmProcessoCrimeEmCurso : Bool)
  /-- h): abandoned vehicles once acquired by occupation, and abandoned ships that are State property -/
  | hAbandonado (adquiridoPorOcupacaoOuPatrimonioDoEstado : Bool)
  | iPerdidoAFavorDoEstado
  | jSapadoresFlorestais (equipaIntegraSistemaDefesaFloresta : Bool)
  deriving Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.os 1 e 3 (vigor 2026-08-05). Whether the facts of the alínea are met; b)
also needs the recognition order of n.º 3, given on a request with a declaration of the foreign ministry. -/
def Fundamento.verificado : Fundamento → Bool
  | .aAdministracao => true
  | .aBombeiros m => m
  | .bEstadosEstrangeiros v o d => v && o && d
  | .cMuseuPublico v o h u km => v && maisDe30Anos o h && u && decide (km ≤ 500)
  | .dInteresseHistorico c o h r u km =>
      decide (c = .A ∨ c = .C ∨ c = .D ∨ c = .E) && maisDe30Anos o h && r && u && decide (km ≤ 500)
  | .eEspeciais _ => true
  | .fTaxi c co2 t => t && (decide (c = .A) || (decide (c = .B) && co2.ate 180 205))
  | .gApreendido a => a
  | .hAbandonado a => a
  | .iPerdidoAFavorDoEstado => true
  | .jSapadoresFlorestais e => e

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 2 a) (vigor 2026-08-05). Disability of 60 % or more, for a vehicle of
category A or E, or of category B up to 180 g/km NEDC or 205 g/km WLTP. The reference to n.º 6 is spent (revoked). -/
def direitoDeficiencia (grauIncapacidade : Nat) (cat : Cat) (co2 : CO2) : Bool :=
  decide (60 ≤ grauIncapacidade) && (decide (cat = .A ∨ cat = .E) || (decide (cat = .B) && co2.ate 180 205))

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 5 (vigor 2026-08-05). Tax left for the disabled owner: the exemption
covers one vehicle per year (`jaUsadaNoutroVeiculo` is false) and at most 240 € a year. -/
def impostoDeficiencia (direito jaUsadaNoutroVeiculo : Bool) (coleta : Cents) : Cents :=
  if direito && !jaUsadaNoutroVeiculo then max 0 (coleta - 24000) else coleta

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.os 2 b) e 7 (vigor 2026-08-05). Private social solidarity institutions, once
recognised by the tax office of their seat on a documented request; no ceiling. -/
def isentaIPSS (ehIPSS requerimentoDocumentado reconhecida : Bool) : Bool := ehIPSS && requerimentoDocumentado && reconhecida

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 8 b) e c) (vigor 2026-08-05). The 50 % exemption: C or D transporting only
within one autonomous region; C above 3500 kg used only for the owner's main activity of travelling entertainment or
performing arts. -/
def direitoMetade (cat : Cat) (pesoBrutoKg : Nat) (soNumaRegiaoAutonoma diversaoOuEspetaculoATituloPrincipal afetacaoExclusiva : Bool) : Bool :=
  (decide (cat = .C ∨ cat = .D) && soNumaRegiaoAutonoma) ||
  (decide (cat = .C) && decide (3500 < pesoBrutoKg) && diversaoOuEspetaculoATituloPrincipal && afetacaoExclusiva)

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 8 (vigor 2026-08-05). *Twice* the tax due after the 50 % exemption. -/
def impostoMetadeX2 (direito : Bool) (coleta : Cents) : Int := if direito then coleta else 2 * coleta

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 9 (vigor 2026-08-05). Vehicles that stay more than 183 days but have a
normal-series plate of another Member State and qualify for the temporary admission of CISV art. 34 (`admissao34`). -/
def isento5n9 (serieNormalDeOutroEstadoMembro admissao34 : Bool) : Bool := serieNormalDeOutroEstadoMembro && admissao34

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 10 (vigor 2026-08-05). In the year of registration the exempt share is
this number of twelfths: the complete months from 1 January to the registration. -/
def mesesIsentos (matricula : Date) : Nat := matricula.m - 1

/-- Source: Lei 22-A/2007 [anexo2] art. 5 n.º 10 (vigor 2026-08-05). *Twelve times* the tax of the year of
registration, from the full-year amount `coleta`. -/
def impostoPrimeiroAnoX12 (coleta : Cents) (matricula : Date) : Int := coleta * (12 - (mesesIsentos matricula : Int))

/-- A disabled owner pays nothing exactly when the yearly tax is at most 240 €. -/
theorem deficiencia_zero_iff (c : Cents) : impostoDeficiencia true false c = 0 ↔ c ≤ 24000 := by
  simp only [impostoDeficiencia, Bool.not_false, Bool.and_self, if_true]; delta Cents at *; omega

/-- Registration in January brings no reduction; in December one twelfth is still due. -/
theorem primeiroAno_extremos (c : Cents) (y d : Nat) :
    impostoPrimeiroAnoX12 c ⟨y, 1, d⟩ = 12 * c ∧ impostoPrimeiroAnoX12 c ⟨y, 12, d⟩ = c := by
  simp [impostoPrimeiroAnoX12, mesesIsentos]; omega

/-! ## CIUC art. 6 — chargeable event -/

/-- Facts for the chargeable event in one calendar year. -/
structure Situacao6 where
  /-- ownership attested by registration in Portugal -/
  propriedadeRegistadaPT : Bool
  sujeitoAMatriculaPT : Bool
  /-- days in Portugal in the calendar year, consecutive or not -/
  diasNoAnoCivil : Nat
  mercadorias : Bool
  pesoBrutoKg : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 6 n.os 1 e 2 (vigor 2015-01-01). Ownership as registered in Portugal; or more than
183 days here in the calendar year for a vehicle not subject to Portuguese registration, except goods vehicles of 12 t or
more. -/
def factoGerador (s : Situacao6) : Bool :=
  s.propriedadeRegistadaPT ||
  (!s.sujeitoAMatriculaPT && decide (183 < s.diasNoAnoCivil) && !(s.mercadorias && decide (12000 ≤ s.pesoBrutoKg)))

/-- Source: Lei 22-A/2007 [anexo2] art. 6 n.º 3 (vigor 2015-01-01). The tax falls due on the first day of the tax period
of art. 4 n.º 2: 1 January, or the date of registration in the year of registration (`ano` is not before that year). -/
def exigivelEm (ano : Nat) (matricula : Date) : Date := if matricula.y = ano then matricula else ⟨ano, 1, 1⟩

/-- Source: Lei 22-A/2007 [anexo2] art. 6 n.º 4 (vigor 2015-01-01). Fitting a motor or raising the power of a category F
vessel makes the tax due within the 30 days after the change; other categories have no such event. -/
def exigivelAposAlteracao (cat : Cat) (motorAcopladoOuPotenciaAumentada : Bool) (alteracao : Date) : Option Date :=
  if cat = .F ∧ motorAcopladoOuPotenciaAumentada = true then some (alteracao.addDays 30) else none

/-- Days from `a` to `b`, both counted. -/
def diasInclusive (a b : Date) : Nat := b.toDays + 1 - a.toDays

/-- A foreign vehicle here without a break from 2 July of any year to 2 July of the next (a common year) stays 366 days,
183 in each calendar year, and no chargeable event occurs in either. -/
theorem art6_366_dias_sem_facto (y : Nat) (hy : (y + 1) % 4 ≠ 0) (g : Bool) (kg : Nat) :
    diasInclusive ⟨y, 7, 2⟩ ⟨y + 1, 7, 2⟩ = 366 ∧
    factoGerador ⟨false, false, diasInclusive ⟨y, 7, 2⟩ ⟨y, 12, 31⟩, g, kg⟩ = false ∧
    factoGerador ⟨false, false, diasInclusive ⟨y + 1, 1, 1⟩ ⟨y + 1, 7, 2⟩, g, kg⟩ = false := by
  have h1 : diasInclusive ⟨y, 7, 2⟩ ⟨y, 12, 31⟩ = 183 := by simp [diasInclusive, Date.toDays]
  have e1 : (y + 1) / 4 = y / 4 := by omega
  have e2 : (y + 1) / 100 = y / 100 := by omega
  have e3 : (y + 1) / 400 = y / 400 := by omega
  have e4 : y / 100 ≤ y := Nat.div_le_self _ _
  have h2 : diasInclusive ⟨y + 1, 1, 1⟩ ⟨y + 1, 7, 2⟩ = 183 := by
    simp [diasInclusive, Date.toDays, e1, e2, e3]; omega
  refine ⟨?_, ?_, ?_⟩
  · simp [diasInclusive, Date.toDays, e1, e2, e3]; omega
  · rw [h1]; simp [factoGerador]
  · rw [h2]; simp [factoGerador]

/-! ## CIUC art. 16 — assessment -/

/-- Last day of a month. -/
def ultimoDia (ano mes : Nat) : Date := ⟨ano, mes, Date.daysInMonth ano mes⟩

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.os 2 e 9 (vigor 2026-08-05). The yearly assessment of a taxpayer covers the
vehicles registered on 1 January, if the tax authority has their data by the last day of February. -/
def abrangidoNaLiquidacaoAnual (ano : Nat) (matricula : Date) (cancelamento : Option Date) (informacaoNaAT : Date) : Bool :=
  decide (matricula ≤ ⟨ano, 1, 1⟩) && !(cancelamento.any (fun c => decide (c < ⟨ano, 1, 1⟩)))
    && decide (informacaoNaAT ≤ ultimoDia ano 2)

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 4 (vigor 2026-08-05). In the year of registration the assessment is obtained
at the taxpayer's own request. -/
def liquidacaoAPedido (ano : Nat) (matricula : Date) : Bool := decide (matricula.y = ano)

/-- What each paragraph of art. 17 is about. -/
inductive Assunto17
  | anoDaMatricula | anosSubsequentes | numeroDePrestacoes | pagamentoIntegral
  /-- the payment slips of the second and third instalments are obtained on the portal -/
  | documentosDasPrestacoes
  | reativacaoDeMatricula
  /-- vehicles that stayed more than 183 days (art. 6 n.º 2) -/
  | permanencia183
  /-- motor or power change, category F (art. 6 n.º 4) -/
  | alteracaoMotor
  | vencimentoImediato
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.os 1 a 9 (vigor 2026-08-05). Subject of each paragraph, used to check the
cross-references to it. -/
def assunto17 : Nat → Option Assunto17
  | 1 => some .anoDaMatricula | 2 => some .anosSubsequentes | 3 => some .numeroDePrestacoes
  | 4 => some .pagamentoIntegral | 5 => some .documentosDasPrestacoes | 6 => some .reativacaoDeMatricula
  | 7 => some .permanencia183 | 8 => some .alteracaoMotor | 9 => some .vencimentoImediato
  | _ => none

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 7 a) (vigor 2026-08-05). "os casos previstos nos n.os 5 e 7 do artigo 17.º" -/
def casosRemetidos16n7 : List Nat := [5, 7]

/-- Facts that decide where an assessment can be obtained. -/
structure Pedido16 where
  matriculadoPT : Bool
  /-- the paragraph of art. 17 that governs the case -/
  n17 : Nat
  /-- error or omission in the database that prevents the assessment -/
  erroOuOmissaoNaBase : Bool
  /-- covered by the electronic notifications of CPPT art. 38-A -/
  notificacoesEletronicas : Bool
  /-- subject to the duty of LGT art. 19 n.º 12 -/
  obrigacaoLGT19n12 : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 7 (vigor 2026-08-05). Cases assessed at any tax office whoever the taxpayer is. -/
def balcaoN7 (p : Pedido16) : Bool := !p.matriculadoPT || casosRemetidos16n7.contains p.n17 || p.erroOuOmissaoNaBase

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.os 3, 6 e 7 (vigor 2026-08-05). Whether the assessment can be obtained at a tax
office and not only on the portal: by request of a taxpayer outside both electronic duties, or under n.º 7. -/
def podeIrAoBalcao (p : Pedido16) : Bool := (!p.notificacoesEletronicas && !p.obrigacaoLGT19n12) || balcaoN7 p

/-- Finding 1: the two paragraphs art. 16 n.º 7 a) refers to are the payment slips of later instalments and the 183-day
stay; reactivation and the engine change are not among them. -/
theorem art16_n7_remissao :
    casosRemetidos16n7.filterMap assunto17 = [.documentosDasPrestacoes, .permanencia183] ∧
    .reativacaoDeMatricula ∉ casosRemetidos16n7.filterMap assunto17 ∧
    .alteracaoMotor ∉ casosRemetidos16n7.filterMap assunto17 := by decide

/-- Finding 1, effect: for a Portuguese-registered vehicle with correct data, a taxpayer bound to electronic channels can
use a tax office in the case of n.º 5 and not in those of n.º 6 and n.º 8. -/
theorem art16_n7_reativacao_sem_balcao (e l : Bool) (h : e = true ∨ l = true) :
    podeIrAoBalcao ⟨true, 5, false, e, l⟩ = true ∧ podeIrAoBalcao ⟨true, 6, false, e, l⟩ = false ∧
    podeIrAoBalcao ⟨true, 8, false, e, l⟩ = false := by
  revert h; cases e <;> cases l <;> decide

/-- The benefits whose grounds art. 16 n.º 8 deals with. -/
inductive Beneficio
  | veiculo (f : Fundamento)
  /-- art. 5 n.º 2 a): first year of the request, or choice of another vehicle -/
  | deficiencia (primeiroAno outroVeiculo : Bool)
  | ipss
  /-- art. 5 n.os 8, 9 and 10 -/
  | outro
  deriving Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 8 c) (vigor 2026-08-05). The kinds of art. 5 n.º 1 e) that c) lists. -/
def listadoEm16n8c : TipoE → Bool
  | .transporteDoentes => false
  | _ => true

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 8 (vigor 2026-08-05). Whether the taxpayer must prove the grounds of the
exemption to the tax authority by the end of February (`comunicado`: the responsible public body already reported them). -/
def temDeComprovar (comunicado : Bool) : Beneficio → Bool
  | .veiculo f => match f with
    | .aAdministracao => false
    | .bEstadosEstrangeiros .. => false
    | .eEspeciais t => !listadoEm16n8c t
    | .fTaxi .. | .gApreendido _ | .iPerdidoAFavorDoEstado => !comunicado
    | .aBombeiros _ | .cMuseuPublico .. | .dInteresseHistorico .. | .hAbandonado _ | .jSapadoresFlorestais _ => true
  | .deficiencia p o => p || o
  | .ipss => false
  | .outro => true

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 8 (vigor 2026-08-05). Last day for that proof. -/
def prazoComprovacao (ano : Nat) : Date := ultimoDia ano 2

/-- Finding 2: among the vehicles of art. 5 n.º 1 e), those dedicated to transporting patients are the only ones that must
prove the exemption every year; nothing the public body reports changes that. -/
theorem art16_n8_transporte_doentes (t : TipoE) (comunicado : Bool) :
    temDeComprovar comunicado (.veiculo (.eEspeciais t)) = true ↔ t = .transporteDoentes := by
  cases t <;> simp [temDeComprovar, listadoEm16n8c]

/-- Source: Lei 22-A/2007 [anexo2] art. 16 n.º 11 (vigor 2026-08-05). Nothing is paid or collected when the assessed tax is
below 10 €. -/
def aCobrar (liquidado : Cents) : Cents := if liquidado < 1000 then 0 else liquidado

/-- With the twelfths of art. 5 n.º 10, a vehicle registered in December pays nothing that year exactly when its
full-year tax is below 120 €. -/
theorem dezembro_sem_cobranca (c : Cents) (y d : Nat) : impostoPrimeiroAnoX12 c ⟨y, 12, d⟩ < 12 * 1000 ↔ c < 12000 := by
  rw [(primeiroAno_extremos c y d).2]; delta Cents at *; omega

/-! ## CIUC art. 17 — deadlines and instalments -/

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.º 1 (vigor 2026-08-05). Year of registration: assess and pay within 30 days of
the end of the legal period for that registration. -/
def prazoAnoMatricula (fimPrazoRegisto : Date) : Date := fimPrazoRegisto.addDays 30

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.º 2 (vigor 2026-08-05). Later years: assessment by the last day of April. -/
def prazoLiquidacaoAnual (ano : Nat) : Date := ultimoDia ano 4

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.º 3 (vigor 2026-08-05). Months in which the tax is paid, from the taxpayer's
whole assessment for the year: up to 100 € April; up to 500 € April and October; above, April, July and October. -/
def mesesPagamento (global : Cents) : List Nat :=
  if global ≤ 10000 then [4] else if global ≤ 50000 then [4, 10] else [4, 7, 10]

/-- Source: DL 161/2026 [decreto] art. 6 n.º 1 (vigor 2026-08-04). In 2027 instead: up to 500 € October; above, July and
October, or everything in July. -/
def mesesPagamento2027 (global : Cents) : List Nat := if global ≤ 50000 then [10] else [7, 10]

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.os 3 e 4 (vigor 2026-08-05). Months of payment in a year from 2027 on, with the
taxpayer's option to pay everything in the first month; 2027 follows DL 161/2026 art. 6 n.º 1. -/
def planoPagamento (ano : Nat) (global : Cents) (opcaoIntegral : Bool) : List Nat :=
  let p := if ano = 2027 then mesesPagamento2027 global else mesesPagamento global
  if opcaoIntegral then p.take 1 else p

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.os 3 e 9 (vigor 2026-08-05). When each instalment falls due, from the pairs
(deadline, paid on time): after the first missed one all the others are due at once, at that deadline. -/
def vencimentos : List (Date × Bool) → List Date
  | [] => []
  | (d, true) :: r => d :: vencimentos r
  | (d, false) :: r => d :: r.map (fun _ => d)

/-- Source: Lei 22-A/2007 [anexo2] art. 17 n.os 6, 7 e 8 (vigor 2026-08-05). Assess and pay within 30 days of: the
reactivation (n.º 6), the end of the 183-day period of art. 6 n.º 2 (n.º 7), the engine change of art. 6 n.º 4 (n.º 8). The
argument is the date of that event. -/
def prazo30Dias (evento : Date) : Date := evento.addDays 30

/-- The number of instalments never falls when the tax rises, neither under art. 17 n.º 3 nor in 2027. -/
theorem prestacoes_mono {a b : Cents} (h : a ≤ b) : (mesesPagamento a).length ≤ (mesesPagamento b).length ∧
    (mesesPagamento2027 a).length ≤ (mesesPagamento2027 b).length := by
  constructor
  · unfold mesesPagamento; delta Cents at *
    split <;> split <;> (try split) <;> (try split) <;> first | decide | omega
  · unfold mesesPagamento2027; delta Cents at *
    split <;> split <;> first | decide | omega

/-- Missing the first of three instalments makes the whole tax due at the end of April. -/
theorem falta_primeira_vence_tudo (ano : Nat) (b c : Bool) :
    vencimentos [(ultimoDia ano 4, false), (ultimoDia ano 7, b), (ultimoDia ano 10, c)]
      = [ultimoDia ano 4, ultimoDia ano 4, ultimoDia ano 4] := rfl

/-- Source: DL 161/2026 [decreto] art. 6 n.º 1 b) (vigor 2026-08-04). "aplicando-se, nesse caso, o disposto no n.º 8 do
artigo 17.º do Código do IUC" -/
def remissaoDL161art6 : Nat := 8

/-- Finding 4: the paragraph DL 161/2026 art. 6 n.º 1 b) applies to the 2027 payments is the engine-change deadline; the
rules on payment in full and on acceleration are n.º 4 and n.º 9. -/
theorem dl161_art6_remissao : assunto17 remissaoDL161art6 = some .alteracaoMotor ∧
    assunto17 4 = some .pagamentoIntegral ∧ assunto17 9 = some .vencimentoImediato := by decide

/-! ## CIUC arts. 17-A, 18 and 23 -/

/-- Source: Lei 22-A/2007 [anexo2] art. 17-A (vigor 2015-01-01). A change of owner registered under the special procedure
for verbal sales (DL 177/2014) counts for IUC from the date of the sale if the *seller* asked for it within one year of the
end of the mandatory registration period; `none` means no such effect, so art. 3 (registered owner) alone applies. The request is
possible only after that period (DL 177/2014 [decreto] art. 2 n.º 1), and only sales from 2015-01-01 count (Lei 82-B/2014
[corpo] art. 215 n.º 2). -/
def relevaDesde (transmissao fimPrazoRegisto pedido : Date) (pedidoPeloVendedor registoEfetuado : Bool) : Option Date :=
  if (pedidoPeloVendedor && registoEfetuado && decide (fimPrazoRegisto < pedido) && decide (pedido ≤ addYears fimPrazoRegisto 1)
      && decide ((⟨2015, 1, 1⟩ : Date) ≤ transmissao)) = true
  then some transmissao else none

/-- Who is assessed when ownership was not registered in time. -/
inductive Devedor18
  /-- a): the ISV taxpayer, from the customs declaration behind the ISV assessment -/
  | sujeitoPassivoISV
  /-- b): who would be the ISV taxpayer, from the declaration of CISV art. 17 n.º 3 -/
  | quemSeriaSujeitoPassivoISV
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 18 n.º 1 (vigor 2019-10-01). Person assessed when registration of ownership is missing
at the end of the legal period: a) applies even if no ISV is due; b) to vehicles excluded from ISV. -/
def devedor18 (registadoNoPrazo veiculoExcluidoDoISV : Bool) : Option Devedor18 :=
  if registadoNoPrazo then none
  else some (if veiculoExcluidoDoISV then .quemSeriaSujeitoPassivoISV else .sujeitoPassivoISV)

/-- Source: Lei 22-A/2007 [anexo2] art. 18 n.º 2 (vigor 2019-10-01). When the tax authority assesses ex officio. -/
def liquidacaoOficiosa (faltaOuAtrasoImputavel irregularidadeQuePrejudicaCobranca : Bool) : Bool :=
  faltaOuAtrasoImputavel || irregularidadeQuePrejudicaCobranca

/-- Source: Lei 22-A/2007 [anexo2] art. 18 n.º 2 (vigor 2019-10-01). Payment on day `pag` is within 10 working days of the
notification on day `notif` (day numbers; `util` says which are working days): fewer than 10 working days passed strictly between. -/
def pagoEm10DiasUteis (util : Nat → Bool) (notif pag : Nat) : Bool :=
  decide (((List.range (pag - notif - 1)).countP (fun i => util (notif + 1 + i))) < 10)

/-- Source: Lei 22-A/2007 [anexo2] art. 18 n.º 3 (vigor 2019-10-01). At day `hoje` a certificate of debt is issued if the 10
working days are over and nothing was paid in that period. -/
def extraiCertidao (util : Nat → Bool) (notif hoje : Nat) (pagamento : Option Nat) : Bool :=
  !pagoEm10DiasUteis util notif hoje && !(pagamento.any (fun p => pagoEm10DiasUteis util notif p))

/-- Source: Lei 22-A/2007 [anexo2] art. 18 n.º 4 (vigor 2019-10-01). No annulment when the refund would be below 10 €. -/
def restituido (excesso : Cents) : Cents := if excesso < 1000 then 0 else excesso

/-- Paying on the day of notification or on any of the ten next days is always in time, whatever the holidays. -/
theorem dez_dias_corridos_chegam (util : Nat → Bool) (notif pag : Nat) (h : pag ≤ notif + 10) :
    pagoEm10DiasUteis util notif pag = true := by
  have : (List.range (pag - notif - 1)).countP (fun i => util (notif + 1 + i)) ≤ (List.range (pag - notif - 1)).length :=
    List.countP_le_length
  simp [pagoEm10DiasUteis] at this ⊢; omega

/-- Where the officer may deliver the report, the duplicate receipt and the money. -/
inductive Servico23 | competente | qualquerOutro
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo2] art. 23 n.os 1 a 3 (vigor 1900-01-01). The offender may pay the missing tax and the fine on
the spot against a provisional receipt; the officer then has three days to send the papers and the money to the competent tax
office, or, when convenient, to hand them in at any other one. `none`: the offender did not pay on the spot. -/
def entregaDoAutuante (pagouNoActo conveniente : Bool) (verificacao : Date) : Option (Date × List Servico23) :=
  if pagouNoActo then some (verificacao.addDays 3, if conveniente then [.competente, .qualquerOutro] else [.competente]) else none

end Law.Acts.Lei_22_A_2007.P003
