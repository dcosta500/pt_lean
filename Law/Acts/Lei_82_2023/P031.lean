import Law.Common

/-!
# Lei 82/2023 (Orçamento do Estado para 2024), batch 031: arts. 3 to 33

## Articles formalized
art. 3 (conditioned use of appropriations: cativações of n.º 1 a) to c) at 12,5 / 15 / 25 %, the excess over 107,5 %
of the 2022 execution of n.º 3, the waiver of n.º 4, the exceptions of n.º 5, redistribution keeping the total of n.º 7,
the additional cativação of n.º 8 and who authorizes, the exclusion of n.º 11 with its 1 500 000 € threshold, the
90 % ceiling of n.º 14), 5 (allocation of the proceeds of State property: 80 / 7,5 / 7,5 / 5, up to 95 / 5, the
State when there is no affectee, short-term use of two months renewable once, 100 % of short-term use proceeds),
8 (budget alterations: no reduction of the national counterpart without prior authorization and by whom, the 25 %
FAMI and 15 % MFEEE counterparts, procedures started in 2023 concluded in 2024), 11 (retention of transfers: eligible
debts, 5 % ceiling for the regions, local authorities only under Lei 73/2013, retention until information is
supplied, reduction plan), 16 (extension of mobility to 2024-12-31, favourable parecer for cedência and who gives it),
22 (higher-education hiring: 5 % of 2023 payroll, parecer dispensed up to a 3 % increase, n.º 2 added charges,
fixed-term hiring on own revenue, exceptional parecer), 24 (retired doctors: pension plus 75 % of pay, proportional to
hours, monthly average, effects from the month after entry into force), 31 (water and sanitation workers:
transition requirements, residual staff map, candidacy right, fixed-term window, extension until the competition
ends), 33 (rail retirees: pension plus up to 75 % of pay).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent); the statute never says how to round.
* Authorizations, despachos, pareceres, "casos excecionais", "necessários" are `Bool` inputs.
* The entry into force of this law (1 January 2024) is read from art. 320 and defined locally. The limit of Lei
  73/2013 for local authorities (art. 11 n.º 3) and the maximum duration of a mobility (art. 16) are parameters.
* Art. 3 n.º 1 b) excludes the c) rubricas ("à exceção das previstas na alínea seguinte"), so the 15 % base is
  agrupamento 02 without them.
* Art. 3 n.º 3: "os valores que, após a aplicação do disposto no n.º 1, excedam em 7,5 % a execução do agrupamento
  02 ... de 2022" is read as the amount still available after the n.º 1 cativações minus 107,5 % of the 2022
  execution, when positive (`excessoN3`).
* Art. 3 n.º 11: "entidades públicas reclassificadas que apresentem ... custos médios inferiores a 1 500 000 (euro),
  ou que não recebam transferências ... e cujas receitas próprias não provenham de um direito atribuído pelo Estado"
  is read as A ∨ (B ∧ C) (`excluidaN11`); `excluidaN11Alt` reads (A ∨ B) ∧ C. `n11_leituras_diferem` gives the case.
  Not a finding: the punctuation supports the first reading.
* Art. 5 n.º 1 a) and n.º 3 a) only allocate when the money "se destine" to the listed expenses; otherwise, and for
  the part below "até 95 %", this article gives no destination: modelled as an explicit `semDestino` share.
* Art. 16 n.os 1 and 2 are read as alternatives: limit in 2024 for a mobility existing at entry into force, or term
  reached on or before entry into force.
* Art. 22 n.º 1: hiring up to 5 % of 2023 payroll is allowed; the parecer is dispensed only if the payroll increase
  does not exceed 3 %. N.º 2 charges are added to "o limite" (read: the 5 % cap, `limiteN1`); the alternative that
  also adds them to the 3 % threshold is `dispensaAlt`; `n2_leituras_diferem` gives the case.
* Art. 24 n.º 2: the 75 % is scaled by contracted hours / hours of the regime at retirement, floored (rounding not
  stated). N.º 3: monthly average of weekly hours, floored.
* Art. 31 n.º 1: "celebrado há, pelo menos, um ano" is read as qualifying both contract types.

## Notes (not findings)
* Art. 3 n.º 5 c) iv) and v) both list measure M-055 (rail transport), under PO-16 and PO-015; harmless.
* Art. 3 n.º 5 excepts "das cativações previstas nos n.os 1 a 3", but n.º 2 is not a cativação; harmless.
* Art. 3 n.º 1 b) says "serviços e fundos autónomos", c) "fundos autónomos"; harmless drafting variation.
* Art. 8 n.º 8 c) still speaks of payment "até 1 de agosto de 2012", a date long past in a 2024 budget; carried text.
* Art. 16 n.º 2 has no lower bound on when the mobility ended (`n2_sem_limite_inferior`); read with the "acordo" of
  n.º 1 and the "prorrogação" wording this is a drafting looseness, not treated as a finding.
* Art. 16: a limit on 2024-01-01 falls under both n.º 1 and n.º 2 (`n1_n2_sobrepoem`); harmless.
* Art. 33 "até 75 %" vs art. 24 a fixed 75 %: the rail maximum equals the doctors' amount (`ferroviario_max_igual_medicos`).

## Findings
None.

## Left out
Art. 3 n.os 2, 6, 9, 10, 12, 13, 15 to 17 (competences, definitions); art. 5 n.os 2, 4, 8 to 10; art. 8 n.os 1 to 4,
8 to 12, 14 to 25 (authorizations without a decidable condition); art. 16 n.º 5; art. 22 n.º 5; art. 24 n.os 5, 6, 9,
10; art. 31 n.os 3, 4, 9.
-/

namespace Law.Acts.Lei_82_2023.P031

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 82/2023 [decreto] art. 320 (vigor 1900-01-01). Entry into force of the 2024 budget law: 1 January 2024. -/
def entradaEmVigor : Date := ⟨2024, 1, 1⟩

/-! ## Art. 3 -/

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 1 a) (vigor 1900-01-01). 12,5 % of non-co-financed projects. -/
def taxaA : Rate := 12500
/-- Source: Lei 82/2023 [decreto] art. 3 n.º 1 b) (vigor 1900-01-01). 15 % of initial agrupamento 02 appropriations. -/
def taxaB : Rate := 15000
/-- Source: Lei 82/2023 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). 25 % of rubricas Papel, Deslocações, Estudos, Outros trabalhos. -/
def taxaC : Rate := 25000

/-- Bases of the n.º 1 cativações (national financing). -/
structure Bases3 where
  /-- expenditure on non-co-financed projects -/
  projetosNaoCofinanciados : Cents
  /-- initial agrupamento 02 appropriations, without the c) rubricas -/
  agrupamento02SemC : Cents
  /-- initial appropriations of the four c) rubricas -/
  rubricasC : Cents

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 1 a), b), c) (vigor 1900-01-01). Amount usable only with the sectoral
minister's authorization (cativado), exact (10⁻⁵ cent). -/
def cativoN1 (b : Bases3) : Int :=
  scaled b.projetosNaoCofinanciados taxaA + scaled b.agrupamento02SemC taxaB + scaled b.rubricasC taxaC

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Additional cativação: what remains available after
n.º 1 beyond 107,5 % of the 2022 agrupamento 02 execution (national financing), exact (10⁻⁵ cent). -/
def excessoN3 (disponivelAposN1 execucao2022 : Cents) : Int :=
  max 0 (scaled disponivelAposN1 cem - scaled execucao2022 (cem + 7500))

theorem excessoN3_zero_iff (d e : Cents) : excessoN3 d e = 0 ↔ d * 100000 ≤ e * 107500 := by
  unfold excessoN3 scaled cem; simp only [Cents, Rate] at *; omega

/-- The exceptions of n.º 5 a) to l), one flag per alínea. -/
structure Excecoes3 where
  simplex : Bool := false
  cofinanciado : Bool := false
  medidasPO : Bool := false
  receitasFCT : Bool := false
  receitasFRI : Bool := false
  apoioJudiciario : Bool := false
  passivosFinanceiros : Bool := false
  passaporte : Bool := false
  servicosSaude : Bool := false
  programacaoMilitar : Bool := false
  centrosGestaoParticipada : Bool := false
  formacaoIEFP : Bool := false

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The appropriation falls under some exception of n.º 5. -/
def excecionado (e : Excecoes3) : Bool :=
  e.simplex || e.cofinanciado || e.medidasPO || e.receitasFCT || e.receitasFRI || e.apoioJudiciario ||
  e.passivosFinanceiros || e.passaporte || e.servicosSaude || e.programacaoMilitar ||
  e.centrosGestaoParticipada || e.formacaoIEFP

/-- Entities for n.º 11. -/
inductive Entidade3 where
  | conselhoFinancasPublicas
  | sns
  | hfar
  | ensinoSuperior
  /-- reclassified public entity: average costs of the last three years, receives transfers, own revenue from a
  right granted by the State -/
  | reclassificada (custoMedio3Anos : Cents) (recebeTransferencias : Bool) (receitasDeDireitoDoEstado : Bool)
  | outra

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Threshold of average costs: 1 500 000 €. -/
def limiarCustos : Cents := 1500000 * euro

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Excluded from the article; reclassified entities
read as: costs below the threshold, OR (no transfers AND own revenue not from a State-granted right). -/
def excluidaN11 : Entidade3 → Bool
  | .conselhoFinancasPublicas | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada c t r => decide (c < limiarCustos) || (!t && !r)
  | .outra => false

/-- Alternative reading of n.º 11: (costs below threshold OR no transfers) AND own revenue not from a State right. -/
def excluidaN11Alt : Entidade3 → Bool
  | .conselhoFinancasPublicas | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada c t r => (decide (c < limiarCustos) || !t) && !r
  | .outra => false

/-- The readings differ for a small entity whose own revenue comes from a State-granted right. -/
theorem n11_leituras_diferem :
    excluidaN11 (.reclassificada (1000000 * euro) true true) = true ∧
    excluidaN11Alt (.reclassificada (1000000 * euro) true true) = false := by decide

/-- Inputs for the total cativação of one entity and appropriation. -/
structure Caso3 where
  entidade : Entidade3
  excecoes : Excecoes3 := {}
  bases : Bases3
  disponivelAposN1 : Cents
  execucao2022 : Cents
  /-- n.º 4: the sectoral minister exempted the n.º 3 cativação (exceptional, reasoned) -/
  excecionadoN4 : Bool := false

/-- Source: Lei 82/2023 [decreto] art. 3 n.os 1, 3, 4, 5, 11 (vigor 1900-01-01). Total cativado (10⁻⁵ cent):
nothing for excluded entities or excepted appropriations; otherwise n.º 1 plus n.º 3 unless waived under n.º 4. -/
def cativoTotal (c : Caso3) : Int :=
  if excluidaN11 c.entidade || excecionado c.excecoes then 0
  else cativoN1 c.bases + (if c.excecionadoN4 then 0 else excessoN3 c.disponivelAposN1 c.execucao2022)

theorem cativoTotal_nao_negativo (c : Caso3)
    (h1 : 0 ≤ c.bases.projetosNaoCofinanciados) (h2 : 0 ≤ c.bases.agrupamento02SemC)
    (h3 : 0 ≤ c.bases.rubricasC) : 0 ≤ cativoTotal c := by
  unfold cativoTotal cativoN1 excessoN3 scaled taxaA taxaB taxaC cem
  simp only [Cents, Rate] at *
  split
  · omega
  · split <;> omega

/-- Shifting one euro from a c) rubrica to the rest of agrupamento 02 frees 10 % of it (25 % → 15 %). -/
theorem deslocar_rubricaC (b : Bases3) (x : Cents) :
    cativoN1 { b with rubricasC := b.rubricasC - x, agrupamento02SemC := b.agrupamento02SemC + x } =
      cativoN1 b - scaled x 10000 := by
  unfold cativoN1 scaled taxaA taxaB taxaC; simp only [Cents, Rate] at *
  simp only [Int.sub_mul, Int.add_mul]; omega

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 7 (vigor 1900-01-01). A redistribution of cativos inside projects and
agrupamento 02 is valid if it stays within the same funding source and keeps the total cativado. -/
def redistribuicaoValida (mesmaFonte : Bool) (totalAntes totalDepois : Int) : Bool :=
  mesmaFonte && totalAntes == totalDepois

/-- Who authorizes an exceptional reinforcement of agrupamento 02 under n.º 8. -/
inductive Autoridade3 where
  | membroSetorial
  | dirigente
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 8 (vigor 1900-01-01). The head of service authorizes between co-financed
(European, international, MFEEE) appropriations; otherwise the sectoral minister. -/
def autoridadeN8 (entreCofinanciadas : Bool) : Autoridade3 :=
  if entreCofinanciadas then .dirigente else .membroSetorial

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Additional cativação on a reinforcement of
agrupamento 02: 15 % (rate of n.º 1 b)) of the reinforcement if it goes to cativable rubricas, outside the co-financed
exception (10⁻⁵ cent). -/
def cativoAdicionalN8 (reforco : Cents) (destinoCativavel entreCofinanciadas : Bool) : Int :=
  if destinoCativavel && !entreCofinanciadas then scaled reforco taxaB else 0

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 14 (vigor 1900-01-01). The initial cativações of this law and of the 2024
execution decree are below 90 % of the 2017 initial cativos. -/
def cumpreN14 (cativos2024 cativos2017 : Cents) : Bool :=
  decide (10 * cativos2024 < 9 * cativos2017)

/-- Equal to the 2017 level never complies (strict inequality, positive base). -/
theorem n14_igual_viola (c : Cents) (h : 0 < c) : cumpreN14 c c = false := by
  unfold cumpreN14; simp only [Cents] at *; simp; omega

/-! ## Art. 5 -/

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). 80 % to the service to which the property is allocated. -/
def quotaServico : Rate := 80000
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). 7,5 % to the FRCP. -/
def quotaFRCP : Rate := 7500
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). 7,5 % to the FSPC. -/
def quotaFSPC : Rate := 7500
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 d) (vigor 1900-01-01). 5 % to ESTAMO. -/
def quotaESTAMO : Rate := 5000

theorem n1_quotas_exaurem : quotaServico + quotaFRCP + quotaFSPC + quotaESTAMO = cem := by decide

/-- Allocation of a product (each field in 10⁻⁵ cent). -/
structure Afetacao5 where
  servico : Int := 0
  frcp : Int := 0
  fspc : Int := 0
  estamo : Int := 0
  estado : Int := 0
  /-- part to which this article gives no destination -/
  semDestino : Int := 0

def Afetacao5.total (a : Afetacao5) : Int := a.servico + a.frcp + a.fspc + a.estamo + a.estado + a.semDestino

/-- Source: Lei 82/2023 [decreto] art. 5 n.os 1, 5 (vigor 1900-01-01). Proceeds of sale, encumbrance, lease or
assignment of State property. The a) share goes to the service if destined to the listed expenses, or to the FSPC for
culture services by despacho; to the State if there is no affectee (n.º 5). -/
def afetacaoN1 (produto : Cents) (temAfetataria destinoElegivel culturaComDespacho : Bool) : Afetacao5 :=
  let a := scaled produto quotaServico
  let base : Afetacao5 :=
    { frcp := scaled produto quotaFRCP, fspc := scaled produto quotaFSPC, estamo := scaled produto quotaESTAMO }
  if !temAfetataria then { base with estado := a }
  else if culturaComDespacho then { base with fspc := base.fspc + a }
  else if destinoElegivel then { base with servico := a }
  else { base with semDestino := a }

theorem afetacaoN1_total (p : Cents) (t d c : Bool) :
    (afetacaoN1 p t d c).total = scaled p cem := by
  unfold afetacaoN1 Afetacao5.total scaled quotaServico quotaFRCP quotaFSPC quotaESTAMO cem
  simp only [Cents, Rate] at *
  cases t <;> cases c <;> cases d <;> simp <;> omega

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 3 a) (vigor 1900-01-01). Maximum share of the owning public body: 95 %. -/
def quotaMaxOrganismo : Rate := 95000
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 3 b) (vigor 1900-01-01). 5 % to ESTAMO. -/
def quotaESTAMON3 : Rate := 5000

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Public bodies with legal personality (not companies,
foundations or public associations): up to 95 % to the owner if destined to the listed expenses, 5 % to ESTAMO;
`quota` is the share actually taken, clamped to [0, 95 %]. -/
def afetacaoN3 (produto : Cents) (quota : Rate) (destinoElegivel : Bool) : Afetacao5 :=
  let q := if destinoElegivel then max 0 (min quota quotaMaxOrganismo) else 0
  { servico := scaled produto q, estamo := scaled produto quotaESTAMON3,
    semDestino := scaled produto (quotaMaxOrganismo - q) }

/-- Whenever the owner takes less than 95 %, part of the product has no destination in this article. -/
theorem n3_remanescente_sem_destino (p : Cents) (q : Rate) (hp : 0 < p) (hq0 : 0 ≤ q) (hq : q < quotaMaxOrganismo) :
    0 < (afetacaoN3 p q true).semDestino := by
  unfold quotaMaxOrganismo at hq
  simp only [afetacaoN3, scaled, quotaMaxOrganismo, if_true]
  simp only [Cents, Rate] at *
  have hm : max 0 (min q 95000) = q := by
    rw [Int.min_eq_left (by omega), Int.max_eq_right hq0]
  rw [hm]; exact Int.mul_pos hp (by omega)

/-- Purposes admitted for short-term use (n.º 6). -/
inductive FinalidadeCurta where
  | turisticoCultural | associativo | desportivo | acaoSocial | outra
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Short-term use by third parties: initial period of at
most two months, renewable once for the same period, for an admitted purpose, under the service's regulation. -/
def utilizacaoCurtaValida (mesesIniciais renovacoes mesesRenovacao : Nat) (f : FinalidadeCurta)
    (haRegulamento : Bool) : Bool :=
  mesesIniciais ≤ 2 && renovacoes ≤ 1 && (renovacoes = 0 || mesesRenovacao = mesesIniciais) &&
  f != .outra && haRegulamento

/-- The total duration of a valid short-term use never exceeds four months. -/
theorem utilizacaoCurta_max_4 (m r mr : Nat) (f : FinalidadeCurta) (h : Bool)
    (hv : utilizacaoCurtaValida m r mr f h = true) : m + r * mr ≤ 4 := by
  unfold utilizacaoCurtaValida at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true] at hv
  obtain ⟨⟨⟨⟨hm, hr⟩, hrm⟩, _⟩, _⟩ := hv
  rcases hrm with h0 | h1
  · subst h0; omega
  · subst h1
    have : r = 0 ∨ r = 1 := by omega
    rcases this with rfl | rfl <;> omega

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 7 (vigor 1900-01-01). The whole product of short-term use goes to the service. -/
def afetacaoN7 (produto : Cents) : Afetacao5 := { servico := scaled produto cem }

/-! ## Art. 8 -/

/-- Programmes relevant to n.os 4 and 5. -/
inductive Programa8 where
  | portugal2020ou2030
  | pdrOuPepac
  | marOuMar2030
  deriving DecidableEq

/-- Government areas that authorize. -/
inductive Area where
  | planeamento | financas | agriculturaAlimentacao | economiaMar
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Members whose prior authorization is needed to reduce
the national counterpart: planning and finance; for PDR 2020 / PEPAC / Mar 2020 / Mar 2030, finance and agriculture,
plus economy and sea "quando aplicável". -/
def autorizantesN5 (p : Programa8) (economiaMarAplicavel : Bool) : List Area :=
  match p with
  | .portugal2020ou2030 => [.planeamento, .financas]
  | _ => [.financas, .agriculturaAlimentacao] ++ (if economiaMarAplicavel then [.economiaMar] else [])

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 5 (vigor 1900-01-01). An alteration may reduce the national counterpart of
co-financed projects only with the prior authorization of every required member. -/
def alteracaoN5Permitida (p : Programa8) (economiaMarAplicavel reduzContrapartida : Bool)
    (autorizaram : List Area) : Bool :=
  !reduzContrapartida || (autorizantesN5 p economiaMarAplicavel).all (fun a => autorizaram.contains a)

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 6 (vigor 1900-01-01). FAMI national counterpart: 25 % of eligible expenses. -/
def taxaFAMI : Rate := 25000

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Counterpart for a FAMI project of a private entity,
going to AIMA, GNR or PSP, for migrants / refugees in asylum, migration flows or return (10⁻⁵ cent); 0 otherwise. -/
def contrapartidaFAMI (despesasElegiveis : Cents) (entidadePrivada finalidadeMigrantes : Bool) : Int :=
  if entidadePrivada && finalidadeMigrantes then scaled despesasElegiveis taxaFAMI else 0

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 7 (vigor 1900-01-01). CIG counterpart: 15 % of eligible expenses of
MFEEE 2014-2021 projects of the Programa Conciliação e Igualdade de Género (10⁻⁵ cent). -/
def contrapartidaCIG (despesasElegiveis : Cents) (programaConciliacao : Bool) : Int :=
  if programaConciliacao then scaled despesasElegiveis 15000 else 0

/-- Source: Lei 82/2023 [decreto] art. 8 n.º 13 (vigor 1900-01-01). Procedures started in 2023 under art. 8 n.os 4 to 7
of Lei 24-D/2022, art. 12 of DL 10/2023 or Portaria 138/2017 may be concluded in 2024 under those texts. -/
def podeConcluirEm2024 (inicio : Date) (baseListada : Bool) : Bool :=
  inicio.y == 2023 && baseListada

/-! ## Art. 11 -/

/-- Creditors listed in n.º 1. -/
inductive Credor where
  | cga | adse | sns | segurancaSocial | adc | dgtf | outro
  deriving DecidableEq

/-- Subject matter of the debt. -/
inductive Materia where
  | contribuicoesImpostos | fundosEuropeus | outra
  deriving DecidableEq

/-- Recipients of State Budget transfers. -/
inductive Destinatario where
  | organismoAutonomoAC | regiaoAutonoma | autarquia
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A debt justifies retention if due and payable, owed
to CGA, ADSE, SNS, social security, AD&C or DGTF, on contributions and taxes or misuse/non-use of European funds. -/
def debitoElegivel (vencido exigivel : Bool) (c : Credor) (m : Materia) : Bool :=
  vencido && exigivel && c != .outro && m != .outra

/-- Source: Lei 82/2023 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Ceiling of retention for the regions: 5 % of the annual transfer. -/
def tetoRegioes : Rate := 5000

/-- Source: Lei 82/2023 [decreto] art. 11 n.os 1 to 3 (vigor 1900-01-01). Amount retained (10⁻⁵ cent) from the annual
transfer for an eligible debt: the debt for autonomous bodies, at most 5 % of the transfer for the regions, and for
local authorities only what Lei 73/2013 allows (`limiteLei73`, a parameter); never more than the transfer. -/
def retencao (d : Destinatario) (elegivel : Bool) (debito transferenciaAnual limiteLei73 : Cents) : Int :=
  if !elegivel then 0
  else
    let teto : Int := match d with
      | .organismoAutonomoAC => scaled transferenciaAnual cem
      | .regiaoAutonoma => scaled transferenciaAnual tetoRegioes
      | .autarquia => scaled (min limiteLei73 transferenciaAnual) cem
    max 0 (min (scaled debito cem) teto)

theorem retencao_regioes_max (e : Bool) (deb t l : Cents) :
    retencao .regiaoAutonoma e deb t l ≤ max 0 (scaled t tetoRegioes) := by
  unfold retencao; cases e <;> simp <;> omega

/-- Source: Lei 82/2023 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused while
the required information is not supplied in time for a reason imputable to the body, until it is remedied. -/
def podeReterPorInformacao (informacaoAtempada motivoImputavel sanada : Bool) : Bool :=
  !informacaoAtempada && motivoImputavel && !sanada

/-- Source: Lei 82/2023 [decreto] art. 11 n.º 5 (vigor 1900-01-01). A reinforcement request arising from new spending
commitments or a fall in own revenue requires a sustainable spending-reduction plan in the same programme. -/
def exigePlanoReducao (novosCompromissos diminuicaoReceitasProprias : Bool) : Bool :=
  novosCompromissos || diminuicaoReceitasProprias

/-! ## Art. 16 -/

/-- Source: Lei 82/2023 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Latest date of the exceptional extension. -/
def fimProrrogacao : Date := ⟨2024, 12, 31⟩

/-- Kind of employer for the parecer of n.os 3, 4. -/
inductive Empregador16 where
  | administracaoCentral
  | autarquiaOuEntidadeIntermunicipal
  deriving DecidableEq

/-- Who gives the favourable parecer for a cedência de interesse público. -/
inductive Parecerista where
  | membroGovernoTutela
  | presidenteOrgaoExecutivo
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 16 n.os 3, 4 (vigor 1900-01-01). The member of Government with direction,
superintendence or tutelage; in local authorities, the president of the executive organ / intermunicipal council /
metropolitan executive committee. -/
def parecerista : Empregador16 → Parecerista
  | .administracaoCentral => .membroGovernoTutela
  | .autarquiaOuEntidadeIntermunicipal => .presidenteOrgaoExecutivo

/-- Source: Lei 82/2023 [decreto] art. 16 n.os 1 to 3 (vigor 1900-01-01). A mobility may be extended to 2024-12-31 by
agreement if its maximum-duration limit falls in 2024 and it existed at entry into force (n.º 1), or its term was
reached on or before entry into force (n.º 2); a cedência de interesse público also needs a favourable parecer. -/
def prorrogavel (existenteNaEntrada : Bool) (limite : Date) (acordo cedencia parecerFavoravel : Bool) : Bool :=
  let n1 := existenteNaEntrada && limite.y == 2024
  let n2 := decide (limite ≤ entradaEmVigor)
  (n1 || n2) && acordo && (!cedencia || parecerFavoravel)

/-- A limit on 2024-01-01 is covered by both n.º 1 and n.º 2. -/
theorem n1_n2_sobrepoem :
    (true && (⟨2024, 1, 1⟩ : Date).y == 2024) = true ∧ decide ((⟨2024, 1, 1⟩ : Date) ≤ entradaEmVigor) = true := by
  decide

/-- Read literally, n.º 2 has no lower bound: a mobility whose term was reached in 2020 qualifies. -/
theorem n2_sem_limite_inferior : prorrogavel false ⟨2020, 6, 30⟩ true false false = true := by decide

/-- A mobility whose limit falls in 2025 is never extended under this article. -/
theorem limite_2025_nao (e a c p : Bool) (d m : Nat) : prorrogavel e ⟨2025, m, d⟩ a c p = false := by
  have h : ¬ ((⟨2025, m, d⟩ : Date) ≤ entradaEmVigor) := by
    show ¬ (2025 * 10000 + m * 100 + d ≤ 2024 * 10000 + 1 * 100 + 1); omega
  simp [prorrogavel, h]

/-! ## Art. 22 -/

/-- Source: Lei 82/2023 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Hiring cap: 5 % of 2023 staff expenditure. -/
def taxaLimite22 : Rate := 5000
/-- Source: Lei 82/2023 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Parecer dispensed if staff expenditure grows at most 3 %. -/
def taxaDispensa22 : Rate := 3000

/-- Inputs of art. 22 for one institution. -/
structure Caso22 where
  despesas2023 : Cents
  /-- cost of the hires counted under n.º 1 -/
  contratacoes : Cents
  /-- increase of staff expenditure relative to 2023 -/
  aumento : Cents
  /-- n.º 2: PREVPAP and DL 45/2016, 57/2016 charges -/
  encargosN2 : Cents := 0

/-- Source: Lei 82/2023 [decreto] art. 22 n.os 1, 2 (vigor 1900-01-01). Hires within 5 % of 2023 payroll plus the n.º 2 charges. -/
def limiteN1 (c : Caso22) : Bool :=
  decide (scaled c.contratacoes cem ≤ scaled c.despesas2023 taxaLimite22 + scaled c.encargosN2 cem)

/-- Source: Lei 82/2023 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Parecer dispensed when the increase is at most 3 %. -/
def dispensa (c : Caso22) : Bool :=
  decide (scaled c.aumento cem ≤ scaled c.despesas2023 taxaDispensa22)

/-- Alternative reading: the n.º 2 charges are also added to the 3 % threshold. -/
def dispensaAlt (c : Caso22) : Bool :=
  decide (scaled c.aumento cem ≤ scaled c.despesas2023 taxaDispensa22 + scaled c.encargosN2 cem)

/-- Source: Lei 82/2023 [decreto] art. 22 n.os 1, 3, 4 (vigor 1900-01-01). A hire is lawful if it is fixed-term
teaching/research paid exclusively from FCT, own or EU revenue (n.º 3), or within the n.º 1 limit with the parecer
dispensed or given, or covered by an exceptional parecer fixing number and amount (n.º 4). -/
def contratacaoPermitida (c : Caso22) (termoReceitasProprias parecerN1 : Bool)
    (parecerN4 : Option (Nat × Cents)) (nContratos : Nat) : Bool :=
  termoReceitasProprias || (limiteN1 c && (dispensa c || parecerN1)) ||
  match parecerN4 with
  | some (n, m) => nContratos ≤ n && decide (c.contratacoes ≤ m)
  | none => false

/-- Between 3 % and 5 %: within the hiring cap, but the parecer is not dispensed. -/
theorem banda_3_5 : let c : Caso22 := ⟨1000000, 40000, 40000, 0⟩
    limiteN1 c = true ∧ dispensa c = false := by decide

/-- The two readings of n.º 2 differ when the added charges push the increase above 3 %. -/
theorem n2_leituras_diferem : let c : Caso22 := ⟨1000000, 40000, 40000, 20000⟩
    dispensa c = false ∧ dispensaAlt c = true := by decide

/-! ## Art. 24 -/

/-- Source: Lei 82/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Retired doctors keep the pension plus 75 % of the pay. -/
def taxaMedicos : Rate := 75000

/-- Source: Lei 82/2023 [decreto] art. 24 n.os 1, 2 (vigor 1900-01-01). The supplement (10⁻⁵ cent): 75 % of the pay of
the category held at retirement, scaled by contracted / regime hours when fewer hours are contracted (floor). -/
def suplementoMedico (remuneracao : Cents) (horasContratadas horasRegime : Nat) : Int :=
  if horasContratadas < horasRegime then scaled remuneracao taxaMedicos * horasContratadas / horasRegime
  else scaled remuneracao taxaMedicos

/-- Source: Lei 82/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Total monthly income (10⁻⁵ cent): pension plus supplement. -/
def rendimentoMedico (pensao remuneracao : Cents) (horasContratadas horasRegime : Nat) : Int :=
  scaled pensao cem + suplementoMedico remuneracao horasContratadas horasRegime

theorem suplemento_max (r : Cents) (h hr : Nat) (hr0 : 0 ≤ r) :
    suplementoMedico r h hr ≤ scaled r taxaMedicos := by
  unfold suplementoMedico
  split
  · rename_i hlt
    have hpos : (0 : Int) < hr := by omega
    apply Int.ediv_le_of_le_mul hpos
    have : 0 ≤ scaled r taxaMedicos := by unfold scaled taxaMedicos; simp only [Cents, Rate] at *; omega
    exact Int.mul_le_mul_of_nonneg_left (by omega) this
  · exact Int.le_refl _

/-- Source: Lei 82/2023 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Weekly hours varying: monthly average (floor). -/
def mediaSemanal (semanas : List Nat) : Nat :=
  if semanas.length = 0 then 0 else semanas.foldl (· + ·) 0 / semanas.length

/-- First day of the month after a date. -/
def primeiroDiaMesSeguinte (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Lei 82/2023 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Effects from the first day of the month after entry into force. -/
def efeitosArt24 : Date := primeiroDiaMesSeguinte entradaEmVigor

theorem efeitosArt24_valor : efeitosArt24 = ⟨2024, 2, 1⟩ := by decide

/-- Source: Lei 82/2023 [decreto] art. 24 n.os 7, 8 (vigor 1900-01-01). Medical boards for disability may be served
freely; work in the incapacity-verification / occupational-disease systems needs the social-security minister's
authorization on ISS proposal. -/
def atividadeIncapacidadesPermitida (sistemaVerificacao autorizacaoSS : Bool) : Bool :=
  !sistemaVerificacao || autorizacaoSS

/-- Source: Lei 82/2023 [decreto] art. 24 n.º 11 (vigor 1900-01-01). DL 89/2010 applies without the age limits of the
Estatuto da Aposentação: age never bars the regime. -/
def idadeImpede (_idade : Nat) : Bool := false

/-! ## Art. 31 -/

/-- Contract types of n.º 1. -/
inductive Contrato31 where
  | indeterminado | termoResolutivo | outro
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 31 n.º 1 (vigor 1900-01-01). A worker may transit to the local authority's staff
map, keeping pay, by written tripartite agreement, if: open-ended or fixed-term contract concluded at least one year
ago; employer in end or reversal of a water/sanitation concession; a) in 2024 in cedência de interesse público at the
internalizing authority; b) assigned directly to those services; c) deemed necessary. -/
def transicaoPermitida (k : Contrato31) (mesesDesdeCelebracao : Nat) (empresaFimConcessao acordoTripartido
    cedencia2024 afetoServicos necessario : Bool) : Bool :=
  k != .outro && decide (12 ≤ mesesDesdeCelebracao) && empresaFimConcessao && acordoTripartido &&
  cedencia2024 && afetoServicos && necessario

/-- Source: Lei 82/2023 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The residual map: a post survives only while occupied. -/
def postoResidualSubsiste (ocupado : Bool) : Bool := ocupado

/-- Source: Lei 82/2023 [decreto] art. 31 n.os 5, 6 (vigor 1900-01-01). A fixed-term public employee may apply to an
open-ended competition opened by the serviços municipalizados for the post matching the functions performed in the
internalization, when it meets permanent needs recognized by the board. -/
def direitoCandidatura (termoPublico concursoSMAS postoCorrespondente necessidadePermanente : Bool) : Bool :=
  termoPublico && concursoSMAS && postoCorrespondente && necessidadePermanente

/-- Source: Lei 82/2023 [decreto] art. 31 n.º 7 (vigor 1900-01-01). A fixed-term public contract counts for n.os 4 and 5
if concluded between the start of installation of the serviços municipalizados and the opening of the competition. -/
def contratoNaJanela (celebracao inicioInstalacao aberturaConcurso : Date) : Bool :=
  decide (inicioInstalacao ≤ celebracao) && decide (celebracao ≤ aberturaConcurso)

/-- Source: Lei 82/2023 [decreto] art. 31 n.º 8 (vigor 1900-01-01). The fixed-term contract may be extended until the
competition ends: the end date is the later of its own term and the end of the competition. -/
def termoProrrogado (termo fimConcurso : Date) : Date :=
  if termo ≤ fimConcurso then fimConcurso else termo

/-! ## Art. 33 -/

/-- Source: Lei 82/2023 [decreto] art. 33 (vigor 1900-01-01). Maximum supplement of rail retirees: up to 75 % of the pay. -/
def taxaMaxFerroviario : Rate := 75000

/-- Source: Lei 82/2023 [decreto] art. 33 (vigor 1900-01-01). Retirees with relevant experience in rolling-stock
maintenance or as train drivers, working for a public rail passenger company, keep the pension plus a supplement of
at most 75 % of the pay (`taxa` is the rate agreed). Returns `none` when not eligible or above the cap. -/
def rendimentoFerroviario (experienciaRelevante empresaPublicaPassageiros : Bool) (pensao remuneracao : Cents)
    (taxa : Rate) : Option Int :=
  if experienciaRelevante && empresaPublicaPassageiros && decide (0 ≤ taxa) && decide (taxa ≤ taxaMaxFerroviario) then
    some (scaled pensao cem + scaled remuneracao taxa)
  else none

/-- The rail maximum equals the doctors' fixed full-time amount. -/
theorem ferroviario_max_igual_medicos (p r : Cents) (h : Nat) :
    rendimentoFerroviario true true p r taxaMaxFerroviario = some (rendimentoMedico p r h h) := by
  simp only [rendimentoFerroviario, rendimentoMedico, suplementoMedico, taxaMaxFerroviario, taxaMedicos,
    Nat.lt_irrefl, if_false]
  rw [if_pos (by decide)]

end Law.Acts.Lei_82_2023.P031
