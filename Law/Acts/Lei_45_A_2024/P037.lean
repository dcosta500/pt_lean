import Law.Common

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 037: arts. 3, 5, 6, 8, 9, 13, 14, 15

## Articles formalized
* art. 3 (conditioned use of appropriations): cativações of n.º 1 a) to c) at 12,5 / 15 / 25 %, the excess over
  107,5 % of the 2023 execution of n.º 3, the n.º 4 waiver (n.º 3 only), the n.º 5 dispensation by sectoral despacho,
  the n.º 7 exclusion of the military programming / infrastructure laws, redistribution keeping the total (n.º 9),
  the additional 15 % cativação on reinforcements and who authorizes (n.º 10), redistribution between SI and SFA
  (n.º 11), the n.º 13 exclusions with the 1 500 000 € threshold, and the n.º 15 competence condition.
* art. 5 (proceeds of State property): 80 / 7,5 / 7,5 / 5 (n.º 1, culture share to the FSPC "total ou parcialmente"),
  up to 95 / 5 (n.º 3), the State when there is no affectee (n.º 6), short-term use of at most two months renewable
  once (n.º 7) with 100 % to the service (n.º 8), valuation commission of three experts (n.º 9), the whole product of
  property freed by the central-administration reform to the housing programme (n.º 11).
* art. 6 (transfer of housing stock): who may transfer to whom (n.º 1), exclusion of Lei 50/2018 art. 17 stock
  (n.º 8), demolition only with rehousing (n.º 5), routing of idle IGFSS property after two years (n.º 14), FEFSS
  revenue net of costs (n.º 15).
* art. 8 (budget alterations): no reduction of the national counterpart without prior authorization and by whom
  (n.º 5), FAMI 25 % and CIG 15 % counterparts (n.os 6, 7), procedures started in 2024 concluded in 2025 (n.º 13),
  the 54 500 000 € sport appropriation (n.º 28).
* art. 9 (retention of transfers): eligible debts, 5 % ceiling for the regions, local authorities only under
  Lei 73/2013 (parameter), retention until information is supplied, reduction plan.
* art. 13 (treasury unity): who is bound (n.os 1, 3 to 6), sanctions of n.º 9 (cativação up to 5 %, retention up to
  one twelfth from the second month after the DGO verification and while it lasts).
* arts. 14, 15 (balances of chapters 60 and 70): use for payments up to 17 / 16 February 2026 of obligations
  constituted by 31 December 2025, special account closed by 27 / 23 February 2026.

Triaged: none.

## Year-to-year comparison (block 1 pitfall)
Read from the DB in this session: Lei 82/2023 (2024 budget) arts. 3, 105, 108, 109.
* art. 3: the 2024 closed list of twelve exceptions (n.º 5 a) to l)) is replaced in 2025 by an open dispensation by
  sectoral despacho (n.º 5) plus a single fixed exclusion (n.º 7, military laws); the 2024 90 % ceiling (n.º 14) is
  gone. `dispensa_anula_cativos` shows the 2025 dispensation zeroes the cativação for any bases.
* art. 13: Fundo REVITA is newly excluded (n.º 3 c)); `revita_novo_excluido`.
* arts. 14, 15: in 2024 both special accounts closed 7 days after the payment deadline; in 2025 chapter 60 has 10 days
  and chapter 70 keeps 7 (`janelas_2025`, `janelas_2024`).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent. Percentages kept exact with `Law.scaled` (10⁻⁵ cent); no rounding stated.
* Authorizations, despachos, "casos excecionais", "capacidade para gerir", "aptidão habitacional" are `Bool` inputs.
* Art. 3 n.º 1 b) excludes the c) rubricas, so the 15 % base is agrupamento 02 without them.
* Art. 3 n.º 3 "valores que, após a aplicação do disposto no n.º 1, excedam em 7,5 % a execução ... de 2023": what
  remains available after n.º 1 minus 107,5 % of the 2023 execution, when positive (`excessoN3`).
* Art. 3 n.º 13 read as A ∨ (B ∧ C) (`excluidaN13`); the alternative (A ∨ B) ∧ C is `excluidaN13Alt`;
  `n13_leituras_diferem`. Not a finding: the punctuation supports the first reading; same text as 2024 art. 3 n.º 11.
* Art. 5 n.º 1 a) / n.º 3 a) only allocate when the money "se destine" to the listed expenses; otherwise the article
  gives no destination: explicit `semDestino` share. N.º 11 (specific) displaces n.º 1 for freed property.
* Art. 13 n.º 9 b): months counted as `12*y + m`; retention allowed from verification month + 2 while non-compliance
  lasts.

## Notes (not findings)
* Art. 3 n.º 1 opens "Sem prejuízo do disposto nos n.os 4 e 5", but n.º 4 only concerns the n.º 3 cativação; harmless.
* Art. 3 n.º 7 excludes from "cativações previstas nos n.os 1 a 3", but n.º 2 is not a cativação; harmless.
* Art. 3 n.º 6 communication of the n.º 5 despacho is not stated as a condition of validity; modelled as not one.
* Art. 8 n.º 4 says "da economia e da agricultura e pescas" after already naming agriculture; harmless repetition.
* Art. 8 n.º 8 c) still speaks of payment "até 1 de agosto de 2012"; carried text.

## Findings
None.

## Left out
Art. 3 n.os 2, 6, 8, 12, 14, 16 (competences, definitions); art. 5 n.os 2, 4, 5, 10, 12; art. 6 n.os 2 to 4, 6, 7,
9 to 13 (procedural form, rental regime); art. 8 n.os 1 to 4, 8 to 12, 14 to 27, 29 (authorizations without a
decidable condition); art. 13 n.os 2, 7, 8, 10, 11.
-/

namespace Law.Acts.Lei_45_A_2024.P037

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 45-A/2024 [decreto] art. 335 (vigor 1900-01-01). Entry into force of the 2025 budget law: 1 January 2025. -/
def entradaEmVigor : Date := ⟨2025, 1, 1⟩

/-! ## Art. 3 -/

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 1 a) (vigor 1900-01-01). 12,5 % of non-co-financed projects. -/
def taxaA : Rate := 12500
/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 1 b) (vigor 1900-01-01). 15 % of initial agrupamento 02 appropriations. -/
def taxaB : Rate := 15000
/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). 25 % of rubricas Papel, Deslocações, Estudos, Outros trabalhos. -/
def taxaC : Rate := 25000

/-- Bases of the n.º 1 cativações (national financing). -/
structure Bases3 where
  projetosNaoCofinanciados : Cents
  /-- initial agrupamento 02 appropriations, without the c) rubricas -/
  agrupamento02SemC : Cents
  /-- initial appropriations of the four c) rubricas -/
  rubricasC : Cents

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Amount usable only with the sectoral minister's
authorization (cativado), exact (10⁻⁵ cent). -/
def cativoN1 (b : Bases3) : Int :=
  scaled b.projetosNaoCofinanciados taxaA + scaled b.agrupamento02SemC taxaB + scaled b.rubricasC taxaC

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Additional cativação: what remains available after
n.º 1 beyond 107,5 % of the 2023 agrupamento 02 execution (national financing), exact (10⁻⁵ cent). -/
def excessoN3 (disponivelAposN1 execucao2023 : Cents) : Int :=
  max 0 (scaled disponivelAposN1 cem - scaled execucao2023 (cem + 7500))

theorem excessoN3_zero_iff (d e : Cents) : excessoN3 d e = 0 ↔ d * 100000 ≤ e * 107500 := by
  unfold excessoN3 scaled cem; simp only [Cents, Rate] at *; omega

/-- Entities for n.º 13. -/
inductive Entidade3 where
  | conselhoFinancasPublicas
  | sns
  | hfar
  | ensinoSuperior
  /-- reclassified public entity: average costs of the last three years, receives transfers (n.º 14 sense),
  own revenue from a right granted by the State -/
  | reclassificada (custoMedio3Anos : Cents) (recebeTransferencias : Bool) (receitasDeDireitoDoEstado : Bool)
  | outra

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 13 (vigor 1900-01-01). Threshold of average costs: 1 500 000 €. -/
def limiarCustos : Cents := 1500000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 13 (vigor 1900-01-01). Excluded from the article; reclassified entities
read as: costs below the threshold, OR (no transfers AND own revenue not from a State-granted right). -/
def excluidaN13 : Entidade3 → Bool
  | .conselhoFinancasPublicas | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada c t r => decide (c < limiarCustos) || (!t && !r)
  | .outra => false

/-- Alternative reading of n.º 13: (costs below threshold OR no transfers) AND own revenue not from a State right. -/
def excluidaN13Alt : Entidade3 → Bool
  | .conselhoFinancasPublicas | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada c t r => (decide (c < limiarCustos) || !t) && !r
  | .outra => false

/-- The readings differ for a small entity whose own revenue comes from a State-granted right. -/
theorem n13_leituras_diferem :
    excluidaN13 (.reclassificada (1000000 * euro) true true) = true ∧
    excluidaN13Alt (.reclassificada (1000000 * euro) true true) = false := by decide

/-- The threshold is strict: average costs of exactly 1 500 000 € with transfers do not exclude. -/
theorem n13_limiar_estrito (r : Bool) : excluidaN13 (.reclassificada limiarCustos true r) = false := by
  cases r <;> decide

/-- Inputs for the total cativação of one entity and appropriation. -/
structure Caso3 where
  entidade : Entidade3
  bases : Bases3
  disponivelAposN1 : Cents
  execucao2023 : Cents
  /-- n.º 7: appropriation provided for in the military programming law or the military infrastructure law -/
  programacaoMilitar : Bool := false
  /-- n.º 5: the service was dispensed from n.os 1 and 3 by despacho of the sectoral minister -/
  dispensadoN5 : Bool := false
  /-- n.º 4: the sectoral minister exempted the n.º 3 cativação (exceptional, reasoned) -/
  excecionadoN4 : Bool := false

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.os 1, 3, 4, 5, 7, 13 (vigor 1900-01-01). Total cativado (10⁻⁵ cent):
nothing for excluded entities (n.º 13), military-law appropriations (n.º 7) or dispensed services (n.º 5);
otherwise n.º 1 plus n.º 3 unless waived under n.º 4. -/
def cativoTotal (c : Caso3) : Int :=
  if excluidaN13 c.entidade || c.programacaoMilitar || c.dispensadoN5 then 0
  else cativoN1 c.bases + (if c.excecionadoN4 then 0 else excessoN3 c.disponivelAposN1 c.execucao2023)

/-- The n.º 5 dispensation, which needs no stated criterion, removes every cativação whatever the bases
(in 2024 only the closed list of art. 3 n.º 5 a) to l) of Lei 82/2023 did so). -/
theorem dispensa_anula_cativos (c : Caso3) (h : c.dispensadoN5 = true) : cativoTotal c = 0 := by
  unfold cativoTotal; simp [h]

/-- The n.º 4 waiver never touches the n.º 1 cativação. -/
theorem n4_preserva_n1 (c : Caso3) (h : c.excecionadoN4 = true)
    (hx : (excluidaN13 c.entidade || c.programacaoMilitar || c.dispensadoN5) = false) :
    cativoTotal c = cativoN1 c.bases := by
  unfold cativoTotal; simp only [hx, h]; simp

theorem cativoTotal_nao_negativo (c : Caso3)
    (h1 : 0 ≤ c.bases.projetosNaoCofinanciados) (h2 : 0 ≤ c.bases.agrupamento02SemC)
    (h3 : 0 ≤ c.bases.rubricasC) : 0 ≤ cativoTotal c := by
  unfold cativoTotal cativoN1 excessoN3 scaled taxaA taxaB taxaC cem
  simp only [Cents, Rate] at *
  split
  · omega
  · split
    · have := Int.mul_nonneg h1 (show (0:Int) ≤ 12500 by decide)
      have := Int.mul_nonneg h2 (show (0:Int) ≤ 15000 by decide)
      have := Int.mul_nonneg h3 (show (0:Int) ≤ 25000 by decide)
      omega
    · have := Int.mul_nonneg h1 (show (0:Int) ≤ 12500 by decide)
      have := Int.mul_nonneg h2 (show (0:Int) ≤ 15000 by decide)
      have := Int.mul_nonneg h3 (show (0:Int) ≤ 25000 by decide)
      omega

/-- Shifting an amount from a c) rubrica to the rest of agrupamento 02 frees 10 % of it (25 % → 15 %). -/
theorem deslocar_rubricaC (b : Bases3) (x : Cents) :
    cativoN1 { b with rubricasC := b.rubricasC - x, agrupamento02SemC := b.agrupamento02SemC + x } =
      cativoN1 b - scaled x 10000 := by
  unfold cativoN1 scaled taxaA taxaB taxaC; simp only [Cents, Rate] at *
  simp only [Int.sub_mul, Int.add_mul]; omega

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 9 (vigor 1900-01-01). A redistribution of cativos inside projects and
agrupamento 02 is valid if it stays within the same funding source and keeps the total cativado. -/
def redistribuicaoValida (mesmaFonte : Bool) (totalAntes totalDepois : Int) : Bool :=
  mesmaFonte && totalAntes == totalDepois

/-- Who authorizes an exceptional reinforcement of agrupamento 02 under n.º 10. -/
inductive Autoridade3 where
  | membroSetorial
  | dirigente
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 10 (vigor 1900-01-01). The head of service authorizes between
co-financed (European, international, MFEEE) appropriations; otherwise the sectoral minister. -/
def autoridadeN10 (entreCofinanciadas : Bool) : Autoridade3 :=
  if entreCofinanciadas then .dirigente else .membroSetorial

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 10 (vigor 1900-01-01). Additional cativação on a reinforcement of
agrupamento 02: the n.º 1 b) rate (15 %) on the reinforcement if it goes to cativable rubricas, outside the
co-financed exception (10⁻⁵ cent). -/
def cativoAdicionalN10 (reforco : Cents) (destinoCativavel entreCofinanciadas : Bool) : Int :=
  if destinoCativavel && !entreCofinanciadas then scaled reforco taxaB else 0

/-- Which cativos n.º 11 lets move between SI and SFA. -/
inductive Alinea3 where
  | a | b | c
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Cativos of n.º 1 a) and b) (not c)) may be
redistributed between integrated services and autonomous services and funds, in the same funding source, by
despacho of the sectoral minister. -/
def redistribuicaoN11Valida (al : Alinea3) (mesmaFonte despacho : Bool) : Bool :=
  al != .c && mesmaFonte && despacho

/-- Source: Lei 45-A/2024 [decreto] art. 3 n.º 15 (vigor 1900-01-01). The sectoral minister is competent for
reinforcing / entering cativable rubricas between services, within the programme, if the counterpart comes from the
same economic agrupamento. -/
def competenciaSetorialN15 (mesmoPrograma contrapartidaMesmoAgrupamento : Bool) : Bool :=
  mesmoPrograma && contrapartidaMesmoAgrupamento

/-! ## Art. 5 -/

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). 80 % to the service to which the property is allocated. -/
def quotaServico : Rate := 80000
/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). 7,5 % to the FRCP. -/
def quotaFRCP : Rate := 7500
/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). 7,5 % to the FSPC. -/
def quotaFSPC : Rate := 7500
/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 1 d) (vigor 1900-01-01). 5 % to ESTAMO. -/
def quotaESTAMO : Rate := 5000

theorem n1_quotas_exaurem : quotaServico + quotaFRCP + quotaFSPC + quotaESTAMO = cem := by decide

/-- Allocation of a product (each field in 10⁻⁵ cent). -/
structure Afetacao5 where
  servico : Int := 0
  frcp : Int := 0
  fspc : Int := 0
  estamo : Int := 0
  estado : Int := 0
  habitacao : Int := 0
  /-- part to which this article gives no destination -/
  semDestino : Int := 0

def Afetacao5.total (a : Afetacao5) : Int :=
  a.servico + a.frcp + a.fspc + a.estamo + a.estado + a.habitacao + a.semDestino

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.os 1, 6, 11 (vigor 1900-01-01). Proceeds of sale, encumbrance, lease or
assignment of State property. Property freed by the central-administration reform: everything to the housing
programme (n.º 11). Otherwise 80 / 7,5 / 7,5 / 5; the a) share goes to the State with no affectee (n.º 6); for culture
services a despacho may send a part `parteFSPC` (clamped to [0, 100 %]) of it to the FSPC; the rest goes to the
service if destined to the listed expenses, else has no destination here. -/
def afetacaoN1 (produto : Cents) (libertoReforma temAfetataria destinoElegivel : Bool) (parteFSPC : Rate) :
    Afetacao5 :=
  if libertoReforma then { habitacao := scaled produto cem }
  else
    let a := scaled produto quotaServico
    let base : Afetacao5 :=
      { frcp := scaled produto quotaFRCP, fspc := scaled produto quotaFSPC, estamo := scaled produto quotaESTAMO }
    if !temAfetataria then { base with estado := a }
    else
      let p := max 0 (min parteFSPC cem)
      let paraFSPC := scaled produto quotaServico * p / cem
      let resto := a - paraFSPC
      if destinoElegivel then { base with fspc := base.fspc + paraFSPC, servico := resto }
      else { base with fspc := base.fspc + paraFSPC, semDestino := resto }

theorem afetacaoN1_total (p : Cents) (l t d : Bool) (q : Rate) :
    (afetacaoN1 p l t d q).total = scaled p cem := by
  unfold afetacaoN1 Afetacao5.total scaled quotaServico quotaFRCP quotaFSPC quotaESTAMO cem
  simp only [Cents, Rate] at *
  cases l <;> cases t <;> cases d <;> simp <;> omega

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 3 a) (vigor 1900-01-01). Maximum share of the owning public body: 95 %. -/
def quotaMaxOrganismo : Rate := 95000
/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 3 b) (vigor 1900-01-01). 5 % to ESTAMO. -/
def quotaESTAMON3 : Rate := 5000

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Public bodies with legal personality (not companies,
foundations or public associations): up to 95 % to the owner if destined to acquisition or lease of property or the
listed expenses, 5 % to ESTAMO; `quota` is the share actually taken, clamped to [0, 95 %]. -/
def afetacaoN3 (produto : Cents) (quota : Rate) (destinoElegivel : Bool) : Afetacao5 :=
  let q := if destinoElegivel then max 0 (min quota quotaMaxOrganismo) else 0
  { servico := scaled produto q, estamo := scaled produto quotaESTAMON3,
    semDestino := scaled produto (quotaMaxOrganismo - q) }

theorem afetacaoN3_total (p : Cents) (q : Rate) (d : Bool) : (afetacaoN3 p q d).total = scaled p cem := by
  unfold afetacaoN3 Afetacao5.total scaled quotaMaxOrganismo quotaESTAMON3 cem
  simp only [Cents, Rate] at *
  simp only [Int.mul_sub]; omega

/-- Purposes admitted for short-term use (n.º 7). -/
inductive FinalidadeCurta where
  | turisticoCultural | associativo | desportivo | acaoSocial | outra
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Short-term use by third parties: initial period of
at most two months, renewable once for the same period, for an admitted purpose, under the service's regulation. -/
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

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 8 (vigor 1900-01-01). The whole product of short-term use goes to the service. -/
def afetacaoN8 (produto : Cents) : Afetacao5 := { servico := scaled produto cem }

/-- Source: Lei 45-A/2024 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Real-estate operations of art. 2 of DL 5/2021 are
always onerous, at the value set by a commission of three expert valuers appointed by ESTAMO (no homologation). -/
def operacaoN9Valida (onerosa : Bool) (peritos : Nat) (nomeadaPelaESTAMO : Bool) (valor valorAvaliado : Cents) :
    Bool :=
  onerosa && peritos == 3 && nomeadaPelaESTAMO && decide (0 < valor) && valor == valorAvaliado

/-! ## Art. 6 -/

/-- Transferors under n.º 1. -/
inductive Cedente6 where
  /-- IGFSS or IHRU, for housing stock received from the extinct IGAPHE -/
  | igfssOuIhruExIgaphe
  | casaPia
  | outro
  deriving DecidableEq

/-- Recipients under n.º 1. -/
inductive Cessionario6 where
  | municipio | empresaLocal | ipss
  /-- public-utility collective person with welfare purposes -/
  | utilidadePublicaAssistencial
  | outro
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 6 n.os 1, 8 (vigor 1900-01-01). A free transfer of housing estates is allowed
from IGFSS / IHRU (ex-IGAPHE stock) or Casa Pia to a municipality, local company, IPSS or welfare public-utility body
that shows capacity to manage it, except stock covered by art. 17 of Lei 50/2018. -/
def transferenciaN1Permitida (c : Cedente6) (d : Cessionario6) (capacidadeGestao abrangidoArt17Lei50 : Bool) : Bool :=
  c != .outro && d != .outro && capacidadeGestao && !abrangidoArt17Lei50

/-- Source: Lei 45-A/2024 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Stock transferred to municipalities or local
companies may be demolished in urban renewal / rehabilitation operations, on the terms of the auto de cessão, only if
the municipality ensures rehousing of the residents. -/
def demolicaoPermitida (d : Cessionario6) (operacaoRenovacao previstaNoAuto realojamento : Bool) : Bool :=
  (d == .municipio || d == .empresaLocal) && operacaoRenovacao && previstaNoAuto && realojamento

/-- Destination of idle IGFSS property under n.º 14. -/
inductive Destino6 where
  | ihru
  | estadoGestaoESTAMO
  | nenhum
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 6 n.º 14 (vigor 1900-01-01). IGFSS property not used for social security for
more than two years may go to IHRU if fit for housing, otherwise to the State under ESTAMO management. -/
def destinoN14 (anosSemAfetacaoSS : Nat) (aptidaoHabitacional : Bool) : Destino6 :=
  if 2 < anosSemAfetacaoSS then (if aptidaoHabitacional then .ihru else .estadoGestaoESTAMO) else .nenhum

/-- Exactly two years idle is not enough ("há mais de dois anos"). -/
theorem n14_dois_anos_nao_basta (a : Bool) : destinoN14 2 a = .nenhum := by
  cases a <;> rfl

/-- Source: Lei 45-A/2024 [decreto] art. 6 n.º 15 (vigor 1900-01-01). Revenue from that property goes to the FEFSS,
net of the managers' conservation and management costs (never negative). -/
def receitaFEFSS (receita custosConservacaoGestao : Cents) : Cents :=
  max 0 (receita - custosConservacaoGestao)

/-! ## Art. 8 -/

/-- Programmes relevant to n.º 5. -/
inductive Programa8 where
  | portugal2020ou2030
  /-- PDR 2020, PEPAC 23.27, Mar 2020 or Mar 2030 -/
  | agricolaOuMar
  deriving DecidableEq

/-- Government areas that authorize. -/
inductive Area where
  | coesaoTerritorial | financas | agriculturaPescas | economia
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Members whose prior authorization is needed to
reduce the national counterpart: finance and territorial cohesion; for PDR 2020, PEPAC 23.27, Mar 2020 or Mar 2030,
finance and agriculture and fisheries, plus economy "quando aplicável". -/
def autorizantesN5 (p : Programa8) (economiaAplicavel : Bool) : List Area :=
  match p with
  | .portugal2020ou2030 => [.financas, .coesaoTerritorial]
  | .agricolaOuMar => [.financas, .agriculturaPescas] ++ (if economiaAplicavel then [.economia] else [])

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 5 (vigor 1900-01-01). An alteration may reduce the national counterpart
of co-financed projects only with the prior authorization of every required member. -/
def alteracaoN5Permitida (p : Programa8) (economiaAplicavel reduzContrapartida : Bool)
    (autorizaram : List Area) : Bool :=
  !reduzContrapartida || (autorizantesN5 p economiaAplicavel).all (fun a => autorizaram.contains a)

/-- Finance alone never suffices to reduce the counterpart. -/
theorem n5_financas_nao_basta (p : Programa8) (e : Bool) :
    alteracaoN5Permitida p e true [.financas] = false := by
  cases p <;> cases e <;> decide

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 6 (vigor 1900-01-01). FAMI national counterpart: 25 % of eligible expenses. -/
def taxaFAMI : Rate := 25000

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Counterpart for a FAMI project of a private entity,
to AIMA, GNR or PSP, for migrants / refugees in asylum, migration flows or return (10⁻⁵ cent); 0 otherwise. -/
def contrapartidaFAMI (despesasElegiveis : Cents) (entidadePrivada finalidadeMigrantes : Bool) : Int :=
  if entidadePrivada && finalidadeMigrantes then scaled despesasElegiveis taxaFAMI else 0

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 7 (vigor 1900-01-01). CIG counterpart: 15 % of eligible expenses of
MFEEE 2014-2021 projects of the Programa Conciliação e Igualdade de Género (10⁻⁵ cent). -/
def contrapartidaCIG (despesasElegiveis : Cents) (programaConciliacao : Bool) : Int :=
  if programaConciliacao then scaled despesasElegiveis 15000 else 0

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 13 (vigor 1900-01-01). Procedures started during 2024 under art. 8
n.os 4 to 7 of Lei 82/2023, art. 12 of DL 17/2024 or Portaria 138/2017 may be concluded in 2025 under those texts. -/
def podeConcluirEm2025 (inicio : Date) (baseListada : Bool) : Bool :=
  inicio.y == 2024 && baseListada

/-- Source: Lei 45-A/2024 [decreto] art. 8 n.º 28 (vigor 1900-01-01). Appropriation for sport policies: 54 500 000 €. -/
def dotacaoDesporto : Cents := 54500000 * euro

/-! ## Art. 9 -/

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

/-- Source: Lei 45-A/2024 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A debt justifies retention if due and payable, owed
to CGA, ADSE, SNS, social security, AD&C or DGTF, on contributions and taxes or misuse/non-use of European funds. -/
def debitoElegivel (vencido exigivel : Bool) (c : Credor) (m : Materia) : Bool :=
  vencido && exigivel && c != .outro && m != .outra

/-- Source: Lei 45-A/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Ceiling of retention for the regions: 5 % of the annual transfer. -/
def tetoRegioes : Rate := 5000

/-- Source: Lei 45-A/2024 [decreto] art. 9 n.os 1 to 3 (vigor 1900-01-01). Amount retained (10⁻⁵ cent) from the annual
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

/-- Source: Lei 45-A/2024 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused
while the required information is not supplied in time for a reason imputable to the body, until it is remedied. -/
def podeReterPorInformacao (informacaoAtempada motivoImputavel sanada : Bool) : Bool :=
  !informacaoAtempada && motivoImputavel && !sanada

/-- Source: Lei 45-A/2024 [decreto] art. 9 n.º 5 (vigor 1900-01-01). A reinforcement request arising from new spending
commitments or a fall in own revenue requires a sustainable spending-reduction plan in the same programme. -/
def exigePlanoReducao (novosCompromissos diminuicaoReceitasProprias : Bool) : Bool :=
  novosCompromissos || diminuicaoReceitasProprias

/-! ## Art. 13 -/

/-- Entities for the treasury-unity principle. -/
inductive Entidade13 where
  /-- integrated service or autonomous service and fund (incl. LEO art. 2 n.º 4) -/
  | servicoIntegradoOuSFA
  | igfss
  | fundoRevita
  | instituicaoEnsinoSuperior
  | empresaPublicaNaoFinanceira
  | valora
  | outra
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 13 n.os 1, 3 to 6 (vigor 1900-01-01). Bound by treasury unity: integrated
services and SFA, higher-education institutions and non-financial public companies, except IGFSS, Fundo REVITA,
bodies excepted by a separate legal provision, Valora, and those dispensed by the Government under the execution
decree. -/
def obrigadoUnidade (e : Entidade13) (excecaoLegalAvulsa dispensadoGoverno : Bool) : Bool :=
  !dispensadoGoverno &&
  match e with
  | .servicoIntegradoOuSFA => !excecaoLegalAvulsa
  | .instituicaoEnsinoSuperior | .empresaPublicaNaoFinanceira => true
  | .igfss | .fundoRevita | .valora | .outra => false

/-- Source: Lei 82/2023 [decreto] art. 105 n.º 3 (vigor 1900-01-01). 2024 version: excluded only IGFSS and bodies
excepted by a separate legal provision (no Fundo REVITA); a fund treated as an autonomous fund is bound. -/
def obrigadoUnidade2024 (e : Entidade13) (excecaoLegalAvulsa dispensadoGoverno : Bool) : Bool :=
  !dispensadoGoverno &&
  match e with
  | .servicoIntegradoOuSFA | .fundoRevita => !excecaoLegalAvulsa
  | .instituicaoEnsinoSuperior | .empresaPublicaNaoFinanceira => true
  | .igfss | .valora | .outra => false

/-- Fundo REVITA is newly excluded in 2025 (read as an autonomous fund in 2024). -/
theorem revita_novo_excluido :
    obrigadoUnidade2024 .fundoRevita false false = true ∧ obrigadoUnidade .fundoRevita false false = false := by
  decide

/-- Source: Lei 45-A/2024 [decreto] art. 13 n.º 9 a) (vigor 1900-01-01). Ceiling of the additional cativação: 5 % of
the goods-and-services appropriation. -/
def tetoCativacaoAdicional : Rate := 5000

/-- Month index for counting "segundo mês seguinte". -/
def mesIndice (t : Date) : Nat := 12 * t.y + t.m

/-- Source: Lei 45-A/2024 [decreto] art. 13 n.º 9 (vigor 1900-01-01). Sanctions the finance minister may apply, on DGO
proposal, for non-compliance (cumulatively or alternatively): an additional cativação `cativacao` within 5 % of the
goods-and-services appropriation; a retention `retencao` (personnel expenses excluded) up to one twelfth of the
appropriation / transfer, only from the second month after the DGO verification and while non-compliance lasts. -/
def sancaoN9Valida (propostaDGO : Bool) (dotacaoBensServicos : Cents) (cativacao : Cents)
    (baseSemPessoal : Cents) (retencao : Cents) (verificacao mes : Date) (incumprimentoPersiste : Bool) : Bool :=
  propostaDGO &&
  decide (0 ≤ cativacao) && decide (scaled cativacao cem ≤ scaled dotacaoBensServicos tetoCativacaoAdicional) &&
  decide (0 ≤ retencao) && decide (12 * retencao ≤ baseSemPessoal) &&
  (retencao == 0 || (decide (mesIndice verificacao + 2 ≤ mesIndice mes) && incumprimentoPersiste))

/-- A retention is never valid in the month right after verification. -/
theorem n9_retencao_nao_no_mes_seguinte (p : Bool) (d c b r : Cents) (hr : r ≠ 0) (i : Bool) :
    sancaoN9Valida p d c b r ⟨2025, 3, 10⟩ ⟨2025, 4, 30⟩ i = false := by
  unfold sancaoN9Valida
  have : (r == 0) = false := by simp [hr]
  simp [this, mesIndice]

/-- Across a year end: verification in November allows retention from January. -/
theorem n9_virada_de_ano :
    sancaoN9Valida true 1000 0 1200 100 ⟨2025, 11, 5⟩ ⟨2026, 1, 1⟩ true = true := by decide

/-! ## Arts. 14 and 15 -/

/-- Source: Lei 45-A/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Chapter 60 balances: payment deadline. -/
def pagamentoCap60 : Date := ⟨2026, 2, 17⟩
/-- Source: Lei 45-A/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Obligation must be constituted by this date. -/
def obrigacaoCap60 : Date := ⟨2025, 12, 31⟩
/-- Source: Lei 45-A/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The special account is closed by this date. -/
def encerramentoCap60 : Date := ⟨2026, 2, 27⟩

/-- Source: Lei 45-A/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Chapter 70 balances: payment deadline. -/
def pagamentoCap70 : Date := ⟨2026, 2, 16⟩
/-- Source: Lei 45-A/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Obligation must be constituted by this date. -/
def obrigacaoCap70 : Date := ⟨2025, 12, 31⟩
/-- Source: Lei 45-A/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The special account is closed by this date. -/
def encerramentoCap70 : Date := ⟨2026, 2, 23⟩

/-- Economic classes of chapter 60 / 70 balances. -/
inductive Rubrica where
  | transferenciasCorrentes | transferenciasCapital | subsidios | ativosFinanceiros | outrasDespesasCorrentes
  | outra
  deriving DecidableEq

/-- Chapters of the Ministry of Finance budget. -/
inductive Capitulo where
  | c60 | c70
  deriving DecidableEq

/-- Source: Lei 45-A/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Admitted rubricas of chapter 60. -/
def rubricaAdmitida60 (r : Rubrica) : Bool := r != .outra

/-- Source: Lei 45-A/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Only current transfers in chapter 70. -/
def rubricaAdmitida70 (r : Rubrica) : Bool := r == .transferenciasCorrentes

/-- Source: Lei 45-A/2024 [decreto] arts. 14 n.º 1, 15 n.º 1 (vigor 1900-01-01). A balance may be used for an expense if
the rubrica is admitted, payment falls by the chapter's deadline, the obligation was constituted by 31-12-2025 and the
amount was then known or estimable. -/
def saldoUtilizavel (c : Capitulo) (r : Rubrica) (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  match c with
  | .c60 => rubricaAdmitida60 r && decide (pagamento ≤ pagamentoCap60) && decide (constituicao ≤ obrigacaoCap60) &&
      quantiaConhecida
  | .c70 => rubricaAdmitida70 r && decide (pagamento ≤ pagamentoCap70) && decide (constituicao ≤ obrigacaoCap70) &&
      quantiaConhecida

/-- Source: Lei 45-A/2024 [decreto] arts. 14 n.º 2, 15 n.º 2 (vigor 1900-01-01). The special account closure complies. -/
def encerramentoAtempado (c : Capitulo) (data : Date) : Bool :=
  match c with
  | .c60 => decide (data ≤ encerramentoCap60)
  | .c70 => decide (data ≤ encerramentoCap70)

/-- A chapter 70 payment on 17 February 2026 is late, while the same payment from chapter 60 is in time. -/
theorem cap70_um_dia_antes :
    saldoUtilizavel .c70 .transferenciasCorrentes ⟨2026, 2, 17⟩ ⟨2025, 12, 1⟩ true = false ∧
    saldoUtilizavel .c60 .transferenciasCorrentes ⟨2026, 2, 17⟩ ⟨2025, 12, 1⟩ true = true := by decide

/-- An obligation constituted on 1 January 2026 never qualifies, whatever the payment date. -/
theorem obrigacao_2026_excluida (c : Capitulo) (r : Rubrica) (p : Date) (q : Bool) :
    saldoUtilizavel c r p ⟨2026, 1, 1⟩ q = false := by
  have h60 : decide ((⟨2026, 1, 1⟩ : Date) ≤ obrigacaoCap60) = false := by decide
  have h70 : decide ((⟨2026, 1, 1⟩ : Date) ≤ obrigacaoCap70) = false := by decide
  cases c
  · simp only [saldoUtilizavel, h60, Bool.and_false, Bool.false_and]
  · simp only [saldoUtilizavel, h70, Bool.and_false, Bool.false_and]

/-- Source: Lei 82/2023 [decreto] art. 108 n.os 1, 2 (vigor 1900-01-01). 2024 chapter 60: payment by 17-02-2025, account
closed by 24-02-2025 (payment, closure). -/
def cap60_2024 : Date × Date := (⟨2025, 2, 17⟩, ⟨2025, 2, 24⟩)
/-- Source: Lei 82/2023 [decreto] art. 109 n.os 1, 2 (vigor 1900-01-01). 2024 chapter 70: payment by 14-02-2025, account
closed by 21-02-2025 (payment, closure). -/
def cap70_2024 : Date × Date := (⟨2025, 2, 14⟩, ⟨2025, 2, 21⟩)

/-- Days between payment deadline and account closure. -/
def janela (p e : Date) : Nat := e.toDays - p.toDays

/-- 2025: chapter 60 keeps the account open 10 days after the payment deadline, chapter 70 only 7. -/
theorem janelas_2025 : janela pagamentoCap60 encerramentoCap60 = 10 ∧ janela pagamentoCap70 encerramentoCap70 = 7 := by
  decide

/-- 2024: both chapters had a 7-day window. -/
theorem janelas_2024 : janela cap60_2024.1 cap60_2024.2 = 7 ∧ janela cap70_2024.1 cap70_2024.2 = 7 := by
  decide

end Law.Acts.Lei_45_A_2024.P037
