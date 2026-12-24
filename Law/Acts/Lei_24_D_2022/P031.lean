import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 24-D/2022 (Orçamento do Estado para 2023), batch 031: arts. 3 to 41

## Articles formalized
art. 3 (conditioned use of appropriations: art. 4 of Lei 71/2018 kept in force, with the n.º 2 cativação of what
exceeds 107,5 % (instead of 102 %) of the 2021 agrupamento 02 execution, the n.º 1 b) to d) rates 12,5 / 15 / 25 %,
the exceptions of n.º 4 plus the subalínea v) added by Lei 2/2020 art. 3 b), the n.º 3 waiver, and the n.º 13 ceiling
of 90 % of the 2017 initial cativos), 5 (allocation of the proceeds of State property: up to 85 % / 10 % FRCP or up to
95 % FSPC / 5 % DGTF, up to 95 % / 5 % for public bodies, the remainder to the State, short-term use of two months
renewable once, its 50 / 20 / 10-or-80 / 10 / 10 split, the reversion of n.º 8, the transfer to DGTF by the 10th working
day of the next semester), 8 (budget alterations: no reduction of the national counterpart for Mar 2020 / PDR 2020
without prior authorization and by whom, the 25 % FAMI counterpart and its recipient, the 15 % CIG counterpart,
procedures started in 2022 concluded in 2023), 10 (retention of transfers: eligible debts, 5 % ceiling for the
regions, local authorities only under Lei 73/2013, retention until information is supplied, reduction plan),
15 (extension of mobility to 2023-12-31, favourable parecer for cedência and who gives it), 18 (QUAR weights: at least
50 %, at least half of it for citizen evaluation), 24 (higher-education hiring: 5 % of 2022 payroll, parecer dispensed
up to a 3 % increase, n.º 2 added charges, fixed-term hiring on own revenue, exceptional parecer), 25 (SNS pay capped
at the public-function levels for contracts after entry into force, unless authorized; INEM overtime limit raised by
20 % in a calamity recognized by RCM), 26 (retired doctors: pension plus 75 % of pay, proportional to hours, monthly
average, effects from the month after entry into force), 31 (water and sanitation workers: transition requirements,
residual staff map, candidacy right, fixed-term window, extension until the competition ends), 35 (global growth of
public-company debt at most 2 %), 37 (aggravation of arrears in public companies, reporting / decision / contraditório
deadlines and consequences), 39 (art. 64 of Lei 2/2020 kept in force: 2022 charges plus 2 %, identical-object
renewals, new-object authorization, exclusions), 41 (tarefa / avença contracts: binding parecer and its conditions,
who gives it, exemptions, 30-day communication and 2022 cap for n.º 5 f), nullity).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent); the statute never says how to round.
* Authorizations, despachos, pareceres, "casos excecionais", "necessários" are `Bool` inputs.
* Entry into force (1 January 2023) is read from art. 284. Texts from other acts that this batch applies (Lei 71/2018
  art. 4, Lei 2/2020 arts. 3 and 64, Lei 35/2014 art. 120 n.º 3) are defined locally, each with
  its source.
  The Lei 73/2013 limit (art. 10 n.º 3), the maximum duration of a mobility (art. 15), the working-day calendar
  (art. 5 n.º 11) and the debt computation method of the execution decree (art. 35) are parameters.
* Art. 3 applies Lei 71/2018 art. 4 n.º 2 with "2021" for "2017" and "7,5 %" for "2 %": the cativação is the amount
  still available after n.º 1 b) to d) minus 107,5 % of the 2021 execution, when positive (`excessoN2`).
* Art. 5 n.º 1 b) "10 % para o FRCP, ou até 95 % para o FSPC" and n.º 7 c) "10 % para o FRCP, ou até 80 % para o FSPC":
  95 = 85 + 10 and 80 = 50 + 20 + 10, so the FSPC share is read as replacing a) and b) (n.º 1) and a) to c) (n.º 7)
  (`afetacaoN1`, `afetacaoN7`). Read as replacing only the FRCP share, the maxima add up to 185 % and 170 %
  (`n1_leitura_literal_excede`, `n7_leitura_literal_excede`). Not a finding: all those shares are "até" and fixed by
  despacho, so the law can be applied within 100 %. Whatever is not allocated goes to the State (n.º 5), so the
  allocation always exhausts the product (`afetacaoN1_total`, `afetacaoN3_total`, `afetacaoN7_total`).
* Art. 5 n.º 11 "até ao 10.º dia útil do semestre seguinte" is the 10th working day counted from the first day of the
  next semester, with the working-day calendar as an input.
* Art. 15 n.os 1 and 2 are read as alternatives (limit in 2023 for a mobility existing at entry into force, or term
  reached on or before entry into force).
* Art. 18 n.º 2 "um peso relativo ... igual ou superior a 50 %, do qual pelo menos metade corresponde à alínea c)":
  "metade" is read as half of the actual weight of the set (`quarConforme`); `quarConformeAlt` reads it as half of
  50 %. `n2_leituras_diferem` gives the case. Not a finding.
* Art. 25 n.º 5 "pode ser aumentado em 20 %": the 60 % limit of LTFP art. 120 n.º 3 grows by 20 % of itself, to 72 %
  (`limiteINEM`); `limiteINEMAlt` reads 20 percentage points (80 %). `n5_leituras_diferem`. Not a finding.
* Art. 26 n.º 2: the 75 % is scaled by contracted / regime hours, floored (rounding not stated).
* Art. 37. The report (n.º 2) is a duty: consecutive days, and an end on a Sunday
  or holiday passes to the next working day (Código Civil, art. 279 e)). The decision of the member
  of the Government (n.º 3) and the hearing of the board (n.º 4) are part of a procedure: working
  days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`). The other reading:
  consecutive days in both. Until the period to decide ends, the n.º 3 effects do not arise.
* Art. 41 n.º 7: the communication "no prazo de 30 dias contados da assinatura" that ends on a
  Sunday or a holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`). The
  other reading: working days, if it is taken as an act of the contracting procedure (Código do
  Procedimento Administrativo, art. 87).
* Art. 39 n.º 1 b), c): "2022 acrescidos de 2 %" is read as 102 % of the 2022 amount.

## Year-on-year comparison (from Lei 82/2023, read in this session)
* Art. 5 n.º 1 a): up to 85 % in 2023 vs a fixed 80 % in 2024 (`servico_2023_vs_2024`); FRCP 10 % vs 7,5 %.
* Art. 5 n.º 7: in 2023 the service keeps at most 50 % of short-term-use proceeds, in 2024 all of it
  (`curta_2023_vs_2024`).
* Art. 3 / art. 3 n.º 3 of Lei 82/2023: same 7,5 % margin, base year 2021 vs 2022 (`margem_igual_2023_2024`).
* Art. 39: Lei 75-B/2020 art. 69 n.º 1 b) adapted both years of n.º 14 of art. 64 (previous year and current year);
  this law adapts only «2020» (`n14_2021_vs_2023`).

## Notes (not findings)
* Art. 8 n.º 8 c) still speaks of payment "até 1 de agosto de 2012", a date long past; carried text.
* Art. 15 n.º 2 has no lower bound on when the mobility ended (`n2_sem_limite_inferior`); drafting looseness.
* Art. 15: a limit on 2023-01-01 falls under both n.º 1 and n.º 2; harmless.
* Art. 37 n.º 1: additional appropriations are added to the arrears, so a company whose arrears fell can still be in
  "agravamento" (`agravamento_com_atrasos_em_queda`); read as intended (extra funding must not mask arrears).
* Art. 37: a report on its last day leaves the 20-day contraditório inside the 60-day decision
  window (`contraditorio_cabe_no_prazo_2024`, verified only for certifications on the 1st of January
  to June 2024), a late report does not (`reporte_tardio_excede_2024`); the
  late case is a breach of n.º 2.
* Art. 41 n.º 4 gives local-administration services a parecer by their own organs, but n.º 6 exempts local authorities
  and intermunicipal entities from the whole article (`n4_autarquia_inalcancavel`); harmless overlap.
* Art. 41 n.º 1 "... e, nos termos e segundo a tramitação a regular por portaria ..." has a dangling "e"; harmless.
* Art. 41 n.º 7 caps n.º 5 f) contracts at the 2022 charges without the 2 % of art. 39 (`f_sem_margem_2pct`); different
  scope, not a conflict.

## Findings
* Art. 39 n.º 1 a) (`n14_lacuna`, `n14_2021_vs_2023`): depends on the reading. «Nos n.os 2 e 14,
  onde se lê «2020» deve ler-se «2023»», while art. 64 n.º 14 of Lei 2/2020 exempts the «novas
  entidades da administração central criadas em 2019 ou a criar em 2020». This is a rule of the 2023
  budget.
  - The list of adaptations («com as seguintes adaptações») is exhaustive and is the only rule:
    entities created in 2019 stay exempt in 2023 while those created in 2020 to 2022 are subject,
    unlike the 2021 version, which adapted both years.
  - The entities created in 2020 to 2022 are left in on purpose, because their 2022 charges serve as
    the reference of n.ºs 1 to 3 as adapted; and DL 10/2023 art. 49 n.º 8 takes out of art. 64 the
    «novas entidades» and those for which «não exista referencial anual para efeitos de comparação».
    No defect. No theorem encodes this reading.

## Left out
Art. 5 n.os 2, 4 (only "não prejudica", modelled as an `regimeEspecial` flag), 9, 10, 12; art. 8 n.os 1 to 4, 8 to 13,
15 to 22 (authorizations without a decidable condition); art. 15 n.º 5; art. 18 n.os 1, 3, 4; art. 24 n.º 5;
art. 25 n.os 3, 6; art. 26 n.os 5, 6, 9, 10; art. 31 n.os 3, 4, 9; art. 35 n.º 2; art. 39 n.º 1 e), f).
-/

namespace Law.Acts.Lei_24_D_2022.P031

open Law
open Law.Prazos (calendario ccEnd cpaEnd emFalta passaFim)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 24-D/2022 [decreto] art. 284 (vigor 1900-01-01). Entry into force of the 2023 budget law: 1 January 2023. -/
def entradaEmVigor : Date := ⟨2023, 1, 1⟩

/-! ## Art. 3 (Lei 71/2018 art. 4, as kept in force) -/

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). 12,5 % of non-co-financed projects. -/
def taxaB : Rate := 12500
/-- Source: Lei 71/2018 [corpo] art. 4 n.º 1 c) (vigor 1900-01-01). 15 % of initial agrupamento 02 appropriations. -/
def taxaC : Rate := 15000
/-- Source: Lei 71/2018 [corpo] art. 4 n.º 1 d) (vigor 1900-01-01). 25 % of rubricas Papel, Deslocações, Estudos, Outros trabalhos. -/
def taxaD : Rate := 25000

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Original margin over the base-year execution: 2 %. -/
def margemOriginal : Rate := 2000

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) i) (vigor 1900-01-01). For 2023, «2 %» reads «7,5 %». -/
def margem2023 : Rate := 7500

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) i) (vigor 1900-01-01). Base year of the n.º 2 execution: «2017» reads «2021». -/
def anoBaseN2 : Nat := 2021

/-- Bases of the n.º 1 b) to d) cativações (national financing). -/
structure Bases3 where
  projetosNaoCofinanciados : Cents
  /-- initial agrupamento 02 appropriations, without the d) rubricas -/
  agrupamento02SemD : Cents
  /-- initial appropriations of the four d) rubricas -/
  rubricasD : Cents

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) (vigor 1900-01-01). Lei 71/2018 art. 4 n.º 1 b) to d) kept in force:
amount usable only exceptionally with the finance minister's authorization, exact (10⁻⁵ cent). -/
def cativoN1 (b : Bases3) : Int :=
  scaled b.projetosNaoCofinanciados taxaB + scaled b.agrupamento02SemD taxaC + scaled b.rubricasD taxaD

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) i) (vigor 1900-01-01). Lei 71/2018 art. 4 n.º 2 as adapted: what
remains available after n.º 1 b) to d) beyond 107,5 % of the 2021 agrupamento 02 execution (10⁻⁵ cent). -/
def excessoN2 (disponivelAposN1 execucao2021 : Cents) : Int :=
  max 0 (scaled disponivelAposN1 cem - scaled execucao2021 (cem + margem2023))

theorem excessoN2_zero_iff (d e : Cents) : excessoN2 d e = 0 ↔ d * 100000 ≤ e * 107500 := by
  unfold excessoN2 scaled cem margem2023; simp only [Cents, Rate] at *; omega

/-- With the original 2 % margin the cativação would bite earlier: every euro of execution adds 5,5 cents of room. -/
theorem margem_2023_mais_folgada (d e : Cents) (he : 0 ≤ e) :
    excessoN2 d e ≤ max 0 (scaled d cem - scaled e (cem + margemOriginal)) := by
  unfold excessoN2 scaled cem margem2023 margemOriginal; simp only [Cents, Rate] at *; omega

/-- The exceptions of Lei 71/2018 art. 4 n.º 4 a) to m), plus subalínea v) of c) added by Lei 2/2020 art. 3 b). -/
structure Excecoes3 where
  simplex : Bool := false
  cofinanciado : Bool := false
  medidasC : Bool := false
  /-- c) v): P.013 measure M-004 (FCT), from Lei 2/2020 art. 3 b) -/
  medidaFCTv : Bool := false
  receitasFCT : Bool := false
  receitasFRI : Bool := false
  apoioJudiciario : Bool := false
  passivosFinanceiros : Bool := false
  passaporte : Bool := false
  servicosSaude : Bool := false
  programacaoMilitar : Bool := false
  infraestruturasMAI : Bool := false
  centrosGestaoParticipada : Bool := false
  formacaoIEFP : Bool := false

/-- Source: Lei 24-D/2022 [decreto] art. 3 b) (vigor 1900-01-01). With Lei 71/2018 art. 4 n.º 4 and Lei 2/2020 art. 3 b):
the appropriation falls under some exception to the cativações of n.os 1 and 2. -/
def excecionado (e : Excecoes3) : Bool :=
  e.simplex || e.cofinanciado || e.medidasC || e.medidaFCTv || e.receitasFCT || e.receitasFRI ||
  e.apoioJudiciario || e.passivosFinanceiros || e.passaporte || e.servicosSaude || e.programacaoMilitar ||
  e.infraestruturasMAI || e.centrosGestaoParticipada || e.formacaoIEFP

/-- Inputs for the total cativação of one entity and appropriation. -/
structure Caso3 where
  /-- Lei 71/2018 art. 4 n.º 10: CFP, SNS, HFAR, higher education, small reclassified entities -/
  entidadeExcluida : Bool := false
  excecoes : Excecoes3 := {}
  bases : Bases3
  disponivelAposN1 : Cents
  execucao2021 : Cents
  /-- Lei 71/2018 art. 4 n.º 3: exception authorized by the finance and sectoral ministers -/
  excecaoN3 : Bool := false

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) (vigor 1900-01-01). Total cativado in 2023 (10⁻⁵ cent): nothing for an
excluded entity or excepted appropriation; otherwise n.º 1 b) to d) plus the adapted n.º 2 unless waived (n.º 3). -/
def cativoTotal (c : Caso3) : Int :=
  if c.entidadeExcluida || excecionado c.excecoes then 0
  else cativoN1 c.bases + (if c.excecaoN3 then 0 else excessoN2 c.disponivelAposN1 c.execucao2021)

theorem cativoTotal_nao_negativo (c : Caso3)
    (h1 : 0 ≤ c.bases.projetosNaoCofinanciados) (h2 : 0 ≤ c.bases.agrupamento02SemD)
    (h3 : 0 ≤ c.bases.rubricasD) : 0 ≤ cativoTotal c := by
  unfold cativoTotal cativoN1 excessoN2 scaled taxaB taxaC taxaD cem margem2023
  simp only [Cents, Rate] at *
  split
  · omega
  · split <;> omega

/-- Source: Lei 24-D/2022 [decreto] art. 3 a) ii) (vigor 1900-01-01). Lei 71/2018 art. 4 n.º 13 with «2023» for «2019»:
the initial cativações of this law and of the 2023 execution decree are below 90 % of the 2017 initial cativos. -/
def cumpreN13 (cativos2023 cativos2017 : Cents) : Bool :=
  decide (10 * cativos2023 < 9 * cativos2017)

/-- Source: Lei 82/2023 [decreto] art. 3 n.º 3 (vigor 1900-01-01). 2024 margin over the 2022 execution: 7,5 %. -/
def margem2024 : Rate := 7500

/-- Same 7,5 % margin in 2023 and 2024; only the base year moves (2021 → 2022). -/
theorem margem_igual_2023_2024 : margem2023 = margem2024 ∧ anoBaseN2 + 1 = 2022 := by decide

/-! ## Art. 5 -/

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Up to 85 % to the service to which the property is allocated. -/
def quotaMaxServico : Rate := 85000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). 10 % to the FRCP. -/
def quotaFRCP : Rate := 10000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Up to 95 % to the FSPC (classified or culture property). -/
def quotaMaxFSPC : Rate := 95000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). 5 % to the DGTF. -/
def quotaDGTF : Rate := 5000

/-- Allocation of a product (each field in 10⁻⁵ cent). -/
structure Afetacao5 where
  servico : Int := 0
  frcp : Int := 0
  fspc : Int := 0
  dgtf : Int := 0
  programaMinisterio : Int := 0
  entidadeN8 : Int := 0
  estado : Int := 0

def Afetacao5.total (a : Afetacao5) : Int :=
  a.servico + a.frcp + a.fspc + a.dgtf + a.programaMinisterio + a.entidadeN8 + a.estado

/-- Clamp a share to `[0, hi]`. -/
def clamp (q hi : Rate) : Rate := max 0 (min q hi)

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.os 1, 5 (vigor 1900-01-01). Proceeds of sale, encumbrance, lease or
assignment of State property. Culture / classified property with joint despacho: up to 95 % to the FSPC (replacing a)
and b)); otherwise up to 85 % to the service if destined to the listed expenses, 10 % to the FRCP; always 5 % to the
DGTF; the remainder is State revenue (n.º 5). `quota` is the share fixed by despacho. -/
def afetacaoN1 (produto : Cents) (quota : Rate) (destinoElegivel culturaComDespacho : Bool) : Afetacao5 :=
  if culturaComDespacho then
    let f := clamp quota quotaMaxFSPC
    { fspc := scaled produto f, dgtf := scaled produto quotaDGTF,
      estado := scaled produto (cem - quotaDGTF - f) }
  else
    let s := if destinoElegivel then clamp quota quotaMaxServico else 0
    { servico := scaled produto s, frcp := scaled produto quotaFRCP, dgtf := scaled produto quotaDGTF,
      estado := scaled produto (cem - quotaFRCP - quotaDGTF - s) }

theorem afetacaoN1_total (p : Cents) (q : Rate) (d c : Bool) :
    (afetacaoN1 p q d c).total = scaled p cem := by
  unfold afetacaoN1 Afetacao5.total scaled
  cases c <;> cases d <;> simp only [Cents, Rate, ite_true, ite_false, Bool.false_eq_true] <;>
    simp only [Int.mul_sub] <;> omega

/-- The State's share under n.º 1 is never negative (the shares never exceed 100 %). -/
theorem afetacaoN1_estado_nao_negativo (p : Cents) (q : Rate) (d c : Bool) (hp : 0 ≤ p) :
    0 ≤ (afetacaoN1 p q d c).estado := by
  unfold afetacaoN1 clamp scaled cem quotaDGTF quotaFRCP quotaMaxFSPC quotaMaxServico
  simp only [Cents, Rate] at *
  cases c <;> cases d <;> simp only [ite_true, ite_false, Bool.false_eq_true] <;>
    apply Int.mul_nonneg hp <;> omega

/-- Read as replacing only the FRCP share, the maxima of n.º 1 add up to 185 %. -/
theorem n1_leitura_literal_excede : quotaMaxServico + quotaMaxFSPC + quotaDGTF = 185000 := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 3 a) (vigor 1900-01-01). Maximum share of the owning public body: 95 %. -/
def quotaMaxOrganismo : Rate := 95000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 3 b) (vigor 1900-01-01). 5 % to the DGTF. -/
def quotaDGTFN3 : Rate := 5000

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.os 3, 5 (vigor 1900-01-01). Public bodies with legal personality (not
companies, foundations or public associations): up to 95 % to the owner if destined to the listed expenses, 5 % to the
DGTF, the remainder State revenue. -/
def afetacaoN3 (produto : Cents) (quota : Rate) (destinoElegivel : Bool) : Afetacao5 :=
  let q := if destinoElegivel then clamp quota quotaMaxOrganismo else 0
  { servico := scaled produto q, dgtf := scaled produto quotaDGTFN3,
    estado := scaled produto (cem - quotaDGTFN3 - q) }

theorem afetacaoN3_total (p : Cents) (q : Rate) (d : Bool) :
    (afetacaoN3 p q d).total = scaled p cem := by
  unfold afetacaoN3 Afetacao5.total scaled
  cases d <;> simp only [Cents, Rate, ite_true, ite_false, Bool.false_eq_true] <;>
    simp only [Int.mul_sub] <;> omega

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The special regimes saved by n.º 4 (higher education,
DL 54/2022, LO 3/2019, justice infrastructure, DL 193/2015, donations and legacies) displace n.os 1 to 3. -/
def aplicaN1aN3 (regimeEspecial : Bool) : Bool := !regimeEspecial

/-- Purposes admitted for short-term use (n.º 6). -/
inductive FinalidadeCurta where
  | turisticoCultural | associativo | desportivo | acaoSocial | outra
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Short-term use by third parties: at most two
months, renewable once for the same period, for an admitted purpose, under the service's regulation. -/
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

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 7 a) (vigor 1900-01-01). Up to 50 % to the service. -/
def curtaMaxServico : Rate := 50000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 7 b) (vigor 1900-01-01). Up to 20 % to the ministry's budget programme. -/
def curtaMaxPrograma : Rate := 20000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 7 c) (vigor 1900-01-01). 10 % to the FRCP, or up to 80 % to the FSPC. -/
def curtaFRCP : Rate := 10000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 7 c) (vigor 1900-01-01). Up to 80 % to the FSPC (classified or culture property). -/
def curtaMaxFSPC : Rate := 80000
/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 7 d), e) (vigor 1900-01-01). 10 % to the DGTF and 10 % to the State. -/
def curtaDGTF : Rate := 10000

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.os 5, 7, 8 (vigor 1900-01-01). Proceeds of short-term use. Culture /
classified with despacho: up to 80 % to the FSPC (replacing a) to c)). Otherwise up to 50 % service, up to 20 %
programme, 10 % FRCP, which reverts to the entity itself for higher-education, research and cultural entities (n.º 8).
Always 10 % DGTF; 10 % plus any unallocated remainder to the State. -/
def afetacaoN7 (produto : Cents) (qServico qPrograma qFSPC : Rate) (culturaComDespacho entidadeN8 : Bool) :
    Afetacao5 :=
  if culturaComDespacho then
    let f := clamp qFSPC curtaMaxFSPC
    { fspc := scaled produto f, dgtf := scaled produto curtaDGTF,
      estado := scaled produto (cem - curtaDGTF - f) }
  else
    let s := clamp qServico curtaMaxServico
    let g := clamp qPrograma curtaMaxPrograma
    let base : Afetacao5 :=
      { servico := scaled produto s, programaMinisterio := scaled produto g, dgtf := scaled produto curtaDGTF,
        estado := scaled produto (cem - curtaDGTF - curtaFRCP - s - g) }
    if entidadeN8 then { base with entidadeN8 := scaled produto curtaFRCP }
    else { base with frcp := scaled produto curtaFRCP }

theorem afetacaoN7_total (p : Cents) (a b f : Rate) (c e : Bool) :
    (afetacaoN7 p a b f c e).total = scaled p cem := by
  unfold afetacaoN7 Afetacao5.total scaled
  cases c <;> cases e <;> simp only [Cents, Rate, ite_true, ite_false, Bool.false_eq_true] <;>
    simp only [Int.mul_sub] <;> omega

/-- The State always receives at least the 10 % of n.º 7 e). -/
theorem afetacaoN7_estado_min (p : Cents) (a b f : Rate) (c e : Bool) (hp : 0 ≤ p) :
    scaled p 10000 ≤ (afetacaoN7 p a b f c e).estado := by
  unfold afetacaoN7 clamp scaled cem curtaDGTF curtaFRCP curtaMaxFSPC curtaMaxServico curtaMaxPrograma
  simp only [Cents, Rate] at *
  cases c <;> cases e <;> simp only [ite_true, ite_false, Bool.false_eq_true] <;>
    apply Int.mul_le_mul_of_nonneg_left _ hp <;> omega

/-- Read as replacing only the FRCP share, the maxima of n.º 7 add up to 170 %. -/
theorem n7_leitura_literal_excede :
    curtaMaxServico + curtaMaxPrograma + curtaMaxFSPC + curtaDGTF + curtaDGTF = 170000 := by decide

/-- First day of the semester following the one containing `t`. -/
def inicioSemestreSeguinte (t : Date) : Date :=
  if t.m ≤ 6 then ⟨t.y, 7, 1⟩ else ⟨t.y + 1, 1, 1⟩

/-- The `n`-th working day (n ≥ 1) on or after `inicio + k`, searching at most `fuel` days. -/
def nEsimoDiaUtil (util : Date → Bool) (inicio : Date) : Nat → Nat → Nat → Date
  | 0, _, k => inicio.addDays k
  | fuel + 1, n, k =>
    if util (inicio.addDays k) then
      (if n ≤ 1 then inicio.addDays k else nEsimoDiaUtil util inicio fuel (n - 1) (k + 1))
    else nEsimoDiaUtil util inicio fuel n (k + 1)

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 11 (vigor 1900-01-01). The b) to e) shares of short-term-use proceeds are
transferred to the DGTF by the 10th working day of the semester after the use (calendar `util` is an input). -/
def prazoTransferenciaDGTF (util : Date → Bool) (dataUtilizacao : Date) : Date :=
  nEsimoDiaUtil util (inicioSemestreSeguinte dataUtilizacao) 60 10 0

/-- Source: Lei 24-D/2022 [decreto] art. 5 n.º 11 (vigor 1900-01-01). The transfer is on time. -/
def transferenciaAtempada (util : Date → Bool) (dataUtilizacao dataTransferencia : Date) : Bool :=
  decide (dataTransferencia ≤ prazoTransferenciaDGTF util dataUtilizacao)

/-- Mon-Fri calendar without holidays, for illustration. -/
def semanaUtil (t : Date) : Bool := t.weekday < 5

/-- A use in March 2023: the transfer is due by 14 July 2023 (1 July 2023 is a Saturday). -/
theorem prazo_uso_marco_2023 : prazoTransferenciaDGTF semanaUtil ⟨2023, 3, 15⟩ = ⟨2023, 7, 14⟩ := by
  decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). 2024: 80 % to the service. -/
def quotaServico2024 : Rate := 80000
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). 2024: 7,5 % to the FRCP. -/
def quotaFRCP2024 : Rate := 7500
/-- Source: Lei 82/2023 [decreto] art. 5 n.º 7 (vigor 1900-01-01). 2024: short-term-use proceeds revert wholly to the service. -/
def curtaServico2024 : Rate := 100000

/-- 2023 allows the service up to 5 points more than 2024's fixed share, and gives the FRCP 2,5 points more. -/
theorem servico_2023_vs_2024 :
    quotaMaxServico = quotaServico2024 + 5000 ∧ quotaFRCP = quotaFRCP2024 + 2500 := by decide

/-- Short-term use: the service keeps at most half in 2023 and everything in 2024. -/
theorem curta_2023_vs_2024 (p : Cents) (a b f : Rate) (e : Bool) (hp : 0 ≤ p) :
    (afetacaoN7 p a b f false e).servico ≤ scaled p curtaMaxServico ∧
    2 * scaled p curtaMaxServico = scaled p curtaServico2024 := by
  unfold afetacaoN7 clamp scaled curtaMaxServico curtaServico2024
  simp only [Cents, Rate] at *
  cases e <;> simp only [ite_true, ite_false, Bool.false_eq_true] <;>
    exact ⟨Int.mul_le_mul_of_nonneg_left (by omega) hp, by omega⟩

/-! ## Art. 8 -/

/-- Government areas that authorize under n.º 5. -/
inductive Area where
  | planeamento | financas | agriculturaAlimentacao | economiaMar
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Members whose prior authorization is needed to
reduce the national counterpart when Mar 2020 or PDR 2020 is at stake: planning, finance, agriculture and food, and,
when applicable, economy and sea. -/
def autorizantesN5 (economiaMarAplicavel : Bool) : List Area :=
  [.planeamento, .financas, .agriculturaAlimentacao] ++ (if economiaMarAplicavel then [.economiaMar] else [])

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 5 (vigor 1900-01-01). For Mar 2020 / PDR 2020, an alteration that
reduces the national counterpart of Portugal 2020 / 2030 projects needs every required prior authorization. -/
def alteracaoN5Permitida (marOuPDR economiaMarAplicavel reduzContrapartida : Bool) (autorizaram : List Area) : Bool :=
  !marOuPDR || !reduzContrapartida || (autorizantesN5 economiaMarAplicavel).all (fun a => autorizaram.contains a)

/-- Finance alone never suffices to reduce the counterpart. -/
theorem n5_financas_nao_basta (e : Bool) : alteracaoN5Permitida true e true [.financas] = false := by
  cases e <;> decide

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 6 (vigor 1900-01-01). FAMI national counterpart: 25 % of eligible expenses. -/
def taxaFAMI : Rate := 25000

/-- FAMI projects by purpose (n.º 6). -/
inductive ProjetoFAMI where
  /-- improving migrants' conditions or receiving refugees -/
  | migrantesRefugiados
  /-- asylum, migration flows (relocation, resettlement), return -/
  | asiloFluxosRetorno
  | outro
  deriving DecidableEq

/-- Recipient budget of the FAMI counterpart. -/
inductive DestinoFAMI where
  | acm | sef
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Counterpart for a FAMI-co-financed project of a
private entity: 25 % of eligible expenses (10⁻⁵ cent) to the ACM (migrants / refugees) or the SEF (asylum, flows,
return); none otherwise. -/
def contrapartidaFAMI (despesasElegiveis : Cents) (entidadePrivada : Bool) (p : ProjetoFAMI) :
    Option (DestinoFAMI × Int) :=
  if !entidadePrivada then none
  else match p with
    | .migrantesRefugiados => some (.acm, scaled despesasElegiveis taxaFAMI)
    | .asiloFluxosRetorno => some (.sef, scaled despesasElegiveis taxaFAMI)
    | .outro => none

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 7 (vigor 1900-01-01). CIG counterpart: 15 % of eligible expenses of
MFEEE 2014-2021 projects of the Programa Conciliação e Igualdade de Género (10⁻⁵ cent). -/
def contrapartidaCIG (despesasElegiveis : Cents) (programaConciliacao : Bool) : Int :=
  if programaConciliacao then scaled despesasElegiveis 15000 else 0

/-- Source: Lei 24-D/2022 [decreto] art. 8 n.º 14 (vigor 1900-01-01). Procedures started in 2022 under art. 8 n.os 4 to 7
of Lei 12/2022, art. 12 of DL 53/2022 or Portaria 138/2017 may be concluded in 2023 under those texts. -/
def podeConcluirEm2023 (inicio : Date) (baseListada : Bool) : Bool :=
  inicio.y == 2022 && baseListada

/-! ## Art. 10 -/

/-- Creditors listed in n.º 1. -/
inductive Credor where
  | cga | adse | sns | segurancaSocial | dgtf | outro
  deriving DecidableEq

/-- Subject matter of the debt. -/
inductive Materia where
  | contribuicoesImpostos | fundosEuropeus | outra
  deriving DecidableEq

/-- Recipients of State Budget transfers. -/
inductive Destinatario where
  | organismoAutonomoAC | regiaoAutonoma | autarquia
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A debt justifies retention if due and payable,
owed to CGA, ADSE, SNS, social security or DGTF, on contributions and taxes or misuse/non-use of European funds. -/
def debitoElegivel (vencido exigivel : Bool) (c : Credor) (m : Materia) : Bool :=
  vencido && exigivel && c != .outro && m != .outra

/-- Source: Lei 24-D/2022 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Retention ceiling for the regions: 5 % of the annual transfer. -/
def tetoRegioes : Rate := 5000

/-- Source: Lei 24-D/2022 [decreto] art. 10 n.os 1 to 3 (vigor 1900-01-01). Amount retained (10⁻⁵ cent) for an eligible
debt: the debt for autonomous bodies, at most 5 % of the annual transfer for the regions, for local authorities only
what Lei 73/2013 allows (`limiteLei73`, a parameter); never more than the transfer. -/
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

/-- Source: Lei 24-D/2022 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused
while the required information is not supplied in time for a reason imputable to the body, until remedied. -/
def podeReterPorInformacao (informacaoAtempada motivoImputavel sanada : Bool) : Bool :=
  !informacaoAtempada && motivoImputavel && !sanada

/-- Source: Lei 24-D/2022 [decreto] art. 10 n.º 5 (vigor 1900-01-01). A reinforcement request arising from new spending
commitments or a fall in own revenue requires a sustainable spending-reduction plan in the same programme. -/
def exigePlanoReducao (novosCompromissos diminuicaoReceitasProprias : Bool) : Bool :=
  novosCompromissos || diminuicaoReceitasProprias

/-! ## Art. 15 -/

/-- Source: Lei 24-D/2022 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Latest date of the exceptional extension. -/
def fimProrrogacao : Date := ⟨2023, 12, 31⟩

/-- Kind of employer for the parecer of n.os 3, 4. -/
inductive Empregador15 where
  | administracaoCentral
  | autarquia
  deriving DecidableEq

/-- Who gives the favourable parecer for a cedência de interesse público. -/
inductive Parecerista where
  | membroGovernoTutela
  | presidenteOrgaoExecutivo
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 15 n.os 3, 4 (vigor 1900-01-01). The member of Government with direction,
superintendence or tutelage; in local authorities, the president of the executive organ. -/
def parecerista : Empregador15 → Parecerista
  | .administracaoCentral => .membroGovernoTutela
  | .autarquia => .presidenteOrgaoExecutivo

/-- Source: Lei 24-D/2022 [decreto] art. 15 n.os 1 to 3 (vigor 1900-01-01). A mobility may be extended to 2023-12-31 by
agreement if its maximum-duration limit falls in 2023 and it existed at entry into force (n.º 1), or its term was
reached on or before entry into force (n.º 2); a cedência de interesse público (LTFP art. 243) also needs a
favourable parecer (n.º 3). -/
def prorrogavel (existenteNaEntrada : Bool) (limite : Date) (acordo cedencia parecerFavoravel : Bool) : Bool :=
  let n1 := existenteNaEntrada && limite.y == 2023
  let n2 := decide (limite ≤ entradaEmVigor)
  (n1 || n2) && acordo && (!cedencia || parecerFavoravel)

/-- Read literally, n.º 2 has no lower bound: a mobility whose term was reached in 2019 qualifies. -/
theorem n2_sem_limite_inferior : prorrogavel false ⟨2019, 6, 30⟩ true false false = true := by decide

/-- A mobility whose limit falls in 2024 is never extended under this article. -/
theorem limite_2024_nao (e a c p : Bool) (d m : Nat) : prorrogavel e ⟨2024, m, d⟩ a c p = false := by
  have h : ¬ ((⟨2024, m, d⟩ : Date) ≤ entradaEmVigor) := by
    show ¬ (2024 * 10000 + m * 100 + d ≤ 2023 * 10000 + 1 * 100 + 1); omega
  simp [prorrogavel, h]

/-! ## Art. 18 -/

/-- Source: Lei 24-D/2022 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Minimum weight in the QUAR of the n.º 1 objectives: 50 %. -/
def pesoMinimoQUAR : Rate := 50000

/-- Source: Lei 24-D/2022 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The QUAR complies: the objectives of n.º 1 a), b),
c) weigh together at least 50 %, and c) (citizen evaluation) at least half of that joint weight. -/
def quarConforme (pesoA pesoB pesoC : Rate) : Bool :=
  decide (pesoMinimoQUAR ≤ pesoA + pesoB + pesoC) && decide (pesoA + pesoB + pesoC ≤ 2 * pesoC)

/-- Alternative reading: c) weighs at least half of the 50 % minimum (25 %). -/
def quarConformeAlt (pesoA pesoB pesoC : Rate) : Bool :=
  decide (pesoMinimoQUAR ≤ pesoA + pesoB + pesoC) && decide (pesoMinimoQUAR ≤ 2 * pesoC)

/-- The first reading is always at least as demanding. -/
theorem quar_leitura_mais_exigente (a b c : Rate) (h : quarConforme a b c = true) : quarConformeAlt a b c = true := by
  unfold quarConforme quarConformeAlt pesoMinimoQUAR at *
  simp only [Rate, Bool.and_eq_true, decide_eq_true_eq] at *; omega

/-- They differ when the set weighs more than 50 %: 30 / 30 / 30. -/
theorem n2_leituras_diferem : quarConforme 30000 30000 30000 = false ∧ quarConformeAlt 30000 30000 30000 = true := by
  decide

/-! ## Art. 24 -/

/-- Source: Lei 24-D/2022 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Hiring cap: 5 % of 2022 staff expenditure. -/
def taxaLimite24 : Rate := 5000
/-- Source: Lei 24-D/2022 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Parecer dispensed if staff expenditure grows at most 3 %. -/
def taxaDispensa24 : Rate := 3000

/-- Inputs of art. 24 for one institution. -/
structure Caso24 where
  despesas2022 : Cents
  /-- cost of the hires counted under n.º 1 -/
  contratacoes : Cents
  /-- increase of staff expenditure relative to 2022 -/
  aumento : Cents
  /-- n.º 2: PREVPAP and DL 45/2016, 57/2016 charges -/
  encargosN2 : Cents := 0

/-- Source: Lei 24-D/2022 [decreto] art. 24 n.os 1, 2 (vigor 1900-01-01). Hires within 5 % of 2022 payroll plus the n.º 2 charges. -/
def limiteN1 (c : Caso24) : Bool :=
  decide (scaled c.contratacoes cem ≤ scaled c.despesas2022 taxaLimite24 + scaled c.encargosN2 cem)

/-- Source: Lei 24-D/2022 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Parecer dispensed when the increase is at most 3 %. -/
def dispensa (c : Caso24) : Bool :=
  decide (scaled c.aumento cem ≤ scaled c.despesas2022 taxaDispensa24)

/-- Source: Lei 24-D/2022 [decreto] art. 24 n.os 1, 3, 4 (vigor 1900-01-01). A hire is lawful if it is fixed-term
teaching/research paid exclusively from FCT, own or EU revenue (n.º 3), or within the n.º 1 limit with the parecer
dispensed or given, or covered by an exceptional parecer fixing number and amount (n.º 4). -/
def contratacaoPermitida (c : Caso24) (termoReceitasProprias parecerN1 : Bool)
    (parecerN4 : Option (Nat × Cents)) (nContratos : Nat) : Bool :=
  termoReceitasProprias || (limiteN1 c && (dispensa c || parecerN1)) ||
  match parecerN4 with
  | some (n, m) => nContratos ≤ n && decide (c.contratacoes ≤ m)
  | none => false

/-- Between 3 % and 5 %: within the hiring cap, but the parecer is not dispensed. -/
theorem banda_3_5 : let c : Caso24 := ⟨1000000, 40000, 40000, 0⟩
    limiteN1 c = true ∧ dispensa c = false := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 24 n.os 5, 6 (vigor 1900-01-01). DL 239/2007 needs no parecer, and the
recruitment of teachers and researchers skips the prior procedure of art. 34 of the Lei 25/2017 regime. -/
def exigeProcedimentoPrevioArt34 (docenteOuInvestigador : Bool) : Bool := !docenteOuInvestigador

/-! ## Art. 25 -/

/-- Source: Lei 24-D/2022 [decreto] art. 25 n.os 1, 2, 4 (vigor 1900-01-01). Pay (levels, supplements, night / rest-day /
holiday premia) of an SNS EPE employment contract concluded after entry into force may not exceed the public-function
equivalent, unless the health minister authorized it. -/
def remuneracaoSNSPermitida (celebracao : Date) (remuneracao equivalenteFuncaoPublica : Cents)
    (autorizacaoSaude : Bool) : Bool :=
  !decide (entradaEmVigor < celebracao) || decide (remuneracao ≤ equivalenteFuncaoPublica) || autorizacaoSaude

/-- Source: Lei 35/2014 [anexo] art. 120 n.º 3 (vigor 1900-01-01). Overtime beyond the n.º 2 limits may not mean overtime
pay above 60 % of base pay. -/
def limiteSuplementarLTFP : Rate := 60000

/-- Source: Lei 24-D/2022 [decreto] art. 25 n.º 5 (vigor 1900-01-01). For INEM workers, in exceptional time-limited
situations recognized by RCM, the LTFP art. 120 n.º 3 limit may be raised by 20 % (read: of itself, 72 %). -/
def limiteINEM (situacaoExcecionalRCM : Bool) : Rate :=
  if situacaoExcecionalRCM then limiteSuplementarLTFP + limiteSuplementarLTFP / 5 else limiteSuplementarLTFP

/-- Alternative reading of n.º 5: 20 percentage points (80 %). -/
def limiteINEMAlt (situacaoExcecionalRCM : Bool) : Rate :=
  if situacaoExcecionalRCM then limiteSuplementarLTFP + 20000 else limiteSuplementarLTFP

theorem n5_leituras_diferem : limiteINEM true = 72000 ∧ limiteINEMAlt true = 80000 := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 25 n.º 5 (vigor 1900-01-01). INEM overtime pay within the applicable limit. -/
def suplementarINEMPermitido (remuneracaoBase pagoSuplementar : Cents) (situacaoExcecionalRCM : Bool) : Bool :=
  decide (scaled pagoSuplementar cem ≤ scaled remuneracaoBase (limiteINEM situacaoExcecionalRCM))

/-! ## Art. 26 -/

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Retired doctors keep the pension plus 75 % of the pay. -/
def taxaMedicos : Rate := 75000

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.os 1, 2 (vigor 1900-01-01). The supplement (10⁻⁵ cent): 75 % of the pay of
the category held at retirement, scaled by contracted / regime hours when fewer hours are contracted (floor). -/
def suplementoMedico (remuneracao : Cents) (horasContratadas horasRegime : Nat) : Int :=
  if horasContratadas < horasRegime then scaled remuneracao taxaMedicos * horasContratadas / horasRegime
  else scaled remuneracao taxaMedicos

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Total income (10⁻⁵ cent): pension plus supplement. -/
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

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Weekly hours varying: monthly average (floor). -/
def mediaSemanal (semanas : List Nat) : Nat :=
  if semanas.length = 0 then 0 else semanas.foldl (· + ·) 0 / semanas.length

/-- First day of the month after a date. -/
def primeiroDiaMesSeguinte (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Effects from the first day of the month after entry into force. -/
def efeitosArt26 : Date := primeiroDiaMesSeguinte entradaEmVigor

theorem efeitosArt26_valor : efeitosArt26 = ⟨2023, 2, 1⟩ := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.os 7, 8 (vigor 1900-01-01). Medical boards for disability may be served
freely; work in the incapacity-verification / occupational-disease systems needs the social-security minister's
authorization on ISS proposal. -/
def atividadeIncapacidadesPermitida (sistemaVerificacao autorizacaoSS : Bool) : Bool :=
  !sistemaVerificacao || autorizacaoSS

/-- Source: Lei 24-D/2022 [decreto] art. 26 n.º 11 (vigor 1900-01-01). DL 89/2010 applies without the age limits of the
Estatuto da Aposentação: age never bars the regime. -/
def idadeImpede (_idade : Nat) : Bool := false

/-! ## Art. 31 -/

/-- Contract types of n.º 1. -/
inductive Contrato31 where
  | indeterminado | termoResolutivo | outro
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 31 n.º 1 (vigor 1900-01-01). A worker may transit to the local authority's
staff map, keeping pay, by written tripartite agreement, if: open-ended or fixed-term contract concluded at least one
year ago; employer in end or reversal of a water/sanitation concession; a) in 2023 in cedência de interesse público at
the internalizing authority; b) assigned directly to those services; c) deemed necessary. -/
def transicaoPermitida (k : Contrato31) (mesesDesdeCelebracao : Nat) (empresaFimConcessao acordoTripartido
    cedencia2023 afetoServicos necessario : Bool) : Bool :=
  k != .outro && decide (12 ≤ mesesDesdeCelebracao) && empresaFimConcessao && acordoTripartido &&
  cedencia2023 && afetoServicos && necessario

/-- Source: Lei 24-D/2022 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The residual map: a post survives only while occupied. -/
def postoResidualSubsiste (ocupado : Bool) : Bool := ocupado

/-- Source: Lei 24-D/2022 [decreto] art. 31 n.os 5, 6 (vigor 1900-01-01). A fixed-term public employee may apply to an
open-ended competition opened by the serviços municipalizados for the post matching the functions performed in the
internalization, when it meets permanent needs recognized by the board. -/
def direitoCandidatura (termoPublico concursoSMAS postoCorrespondente necessidadePermanente : Bool) : Bool :=
  termoPublico && concursoSMAS && postoCorrespondente && necessidadePermanente

/-- Source: Lei 24-D/2022 [decreto] art. 31 n.º 7 (vigor 1900-01-01). A fixed-term public contract counts for n.os 4 and 5
if concluded between the start of installation of the serviços municipalizados and the opening of the competition. -/
def contratoNaJanela (celebracao inicioInstalacao aberturaConcurso : Date) : Bool :=
  decide (inicioInstalacao ≤ celebracao) && decide (celebracao ≤ aberturaConcurso)

/-- Source: Lei 24-D/2022 [decreto] art. 31 n.º 8 (vigor 1900-01-01). The fixed-term contract may be extended until the
competition ends: the end date is the later of its own term and the end of the competition. -/
def termoProrrogado (termo fimConcurso : Date) : Date :=
  if termo ≤ fimConcurso then fimConcurso else termo

/-! ## Art. 35 -/

/-- Source: Lei 24-D/2022 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Ceiling on the global growth of public-company debt: 2 %. -/
def taxaCrescimentoDivida : Rate := 2000

/-- Source: Lei 24-D/2022 [decreto] art. 35 n.º 1 (vigor 1900-01-01). The global debt of public companies (pairs of
previous and current debt, as computed under the execution decree) grows at most 2 %. -/
def endividamentoConforme (empresas : List (Cents × Cents)) : Bool :=
  let antes := (empresas.map Prod.fst).foldl (· + ·) 0
  let depois := (empresas.map Prod.snd).foldl (· + ·) 0
  decide (scaled depois cem ≤ scaled antes (cem + taxaCrescimentoDivida))

/-- The limit is global: one company may double its debt if another reduces its own. -/
theorem limite_global_nao_individual :
    endividamentoConforme [(100, 200), (1000, 900)] = true := by decide

/-! ## Art. 37 -/

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Arrears are aggravated when payments overdue more
than 90 days at year end, plus additional appropriations over the initial budget, exceed last year's arrears. -/
def agravamento (atrasosMais90Dias dotacoesAdicionais atrasosAnoAnterior : Cents) : Bool :=
  decide (atrasosAnoAnterior < atrasosMais90Dias + dotacoesAdicionais)

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Only debts overdue more than 90 days count. -/
def contaComoAtraso (diasEmDivida : Nat) : Bool := decide (90 < diasEmDivida)

theorem agravamento_com_atrasos_em_queda : agravamento 90 20 100 = true := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Last day to report, after the
legal certification of accounts. -/
def fimReporte37 (certificacao : Date) : Date :=
  Date.ofDays (ccEnd calendario certificacao.toDays 10)

/-- The 10th day, 31 March 2024, is Easter Sunday. -/
example : fimReporte37 ⟨2024, 3, 21⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Last day for a contrary
decision of the finance minister. -/
def fimDecisao37 (certificacao : Date) : Date := fimDiasUteis certificacao 60

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Last day of the board's
contraditório, after the communication of n.º 2. -/
def fimContraditorio (comunicacao : Date) : Date := fimDiasUteis comunicacao 20

/-- Consequences of an aggravation. -/
structure Consequencias37 where
  semIncentivosGestao : Bool
  dissolucaoOrgaos : Bool
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 37 n.º 3 (vigor 1900-01-01). On the day `hoje`, an
aggravation means no management incentives and dissolution of the board: the period to decide is
over and the finance minister did not decide otherwise within it. -/
def consequencias (agravado : Bool) (certificacao hoje : Date) (decisaoContraria : Option Date) :
    Consequencias37 :=
  let semDecisao := agravado && emFalta (fimDecisao37 certificacao) hoje decisaoContraria
  ⟨semDecisao, semDecisao⟩

/-- Accounts certified on 1 March 2024: the effects arise from 30 May, and not on 1 May. -/
example : [⟨2024, 5, 1⟩, ⟨2024, 5, 29⟩, ⟨2024, 5, 30⟩].map (fun hoje =>
    (consequencias true ⟨2024, 3, 1⟩ hoje none).dissolucaoOrgaos) = [false, false, true] := by
  decide +kernel

/-- A contrary decision after the period does not save the board. -/
theorem decisao_tardia_ineficaz (certificacao hoje decisao : Date)
    (hh : fimDecisao37 certificacao < hoje) (hd : ¬ decisao ≤ fimDecisao37 certificacao) :
    consequencias true certificacao hoje (some decisao) = ⟨true, true⟩ := by
  simp [consequencias, emFalta, hh, hd]

/-- Accounts certified on the first day of any month from January to June 2024: the contraditório
that follows a report made on its last day ends before the period to decide. -/
theorem contraditorio_cabe_no_prazo_2024 : ∀ m ∈ [1, 2, 3, 4, 5, 6],
    fimContraditorio (fimReporte37 ⟨2024, m, 1⟩) < fimDecisao37 ⟨2024, m, 1⟩ := by
  decide +kernel

/-- Accounts certified on 1 March 2024: a report on the 41st working day, 2 May, leaves the
contraditório running after the period to decide. -/
theorem reporte_tardio_excede_2024 :
    fimDecisao37 ⟨2024, 3, 1⟩ < fimContraditorio ⟨2024, 5, 2⟩ := by
  decide +kernel

/-! ## Art. 39 (Lei 2/2020 art. 64, as kept in force) -/

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.º 1 b), c) (vigor 1900-01-01). Margin over the 2022 amounts: 2 %. -/
def margem39 : Rate := 2000

/-- Entities for the scope of art. 39 n.º 3. -/
inductive Entidade39 where
  | autarquiaOuEntidadeIntermunicipal
  /-- public company with its 2023 activity plan and budget approved -/
  | empresaPublicaComPAO2023
  | outra
  deriving DecidableEq

/-- Source: Lei 2/2020 [decreto] art. 64 n.º 14 (vigor 1900-01-01). New central-administration entities created in 2019 or
to be created in 2020 are outside the article. -/
def novaEntidadeIsentaOriginal (anoCriacao : Nat) : Bool := anoCriacao == 2019 || anoCriacao == 2020

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.º 1 a) (vigor 1900-01-01). In n.º 14 «2020» reads «2023» (and «2019» is
left as is): new entities created in 2019 or to be created in 2023 are outside the article. -/
def novaEntidadeIsenta (anoCriacao : Nat) : Bool := anoCriacao == 2019 || anoCriacao == 2023

/-- Source: Lei 75-B/2020 [decreto] art. 69 n.º 1 b) (vigor 1900-01-01). The 2021 version of n.º 14 («2019» → «2020»,
«2020» → «2021»): entities created in the previous year or to be created in the current year. -/
def novaEntidadeIsenta2021 (anoCriacao : Nat) : Bool := anoCriacao == 2020 || anoCriacao == 2021

/-- Finding that depends on the reading: if the adaptations of art. 39 n.º 1 are the only rule, in
2023 an entity created in 2019 is exempt, while one created in 2020, 2021 or 2022 is not. If these
were left in on purpose, or DL 10/2023 art. 49 n.º 8 covers them, there is no defect. -/
theorem n14_lacuna :
    novaEntidadeIsenta 2019 = true ∧ novaEntidadeIsenta 2020 = false ∧ novaEntidadeIsenta 2021 = false ∧
    novaEntidadeIsenta 2022 = false := by decide

/-- The 2021 version exempted the previous year's entities; the 2023 version, as adapted by art. 39
n.º 1 a) alone, does not. -/
theorem n14_2021_vs_2023 :
    novaEntidadeIsenta2021 (2021 - 1) = true ∧ novaEntidadeIsenta (2023 - 1) = false := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.os 1, 3 (vigor 1900-01-01). Art. 64 applies to the entity in 2023:
not local authorities / intermunicipal entities, not public companies with an approved 2023 PAO, not the new
entities of n.º 14 as adapted. -/
def art64Aplica (e : Entidade39) (anoCriacao : Option Nat) : Bool :=
  e == .outra && (match anoCriacao with | some a => !novaEntidadeIsenta a | none => true)

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.º 1 b) (vigor 1900-01-01). Lei 2/2020 art. 64 n.º 1 as adapted: global
charges paid (excluding EU / international / MFEEE co-financed contracts) at most the 2022 charges plus 2 %. -/
def cumpreN1 (encargos2022 encargos2023 : Cents) : Bool :=
  decide (scaled encargos2023 cem ≤ scaled encargos2022 (cem + margem39))

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.os 1 a), c), 2 (vigor 1900-01-01). Lei 2/2020 art. 64 n.º 2 as adapted:
amounts for contracts renewed or concluded in 2023 with the same object as a contract in force in 2022 at most the
amount paid in 2022 plus 2 %; not applicable to contracts financed by LO 2/2019 or LO 3/2019. -/
def cumpreN2 (pago2022 valores2023 : Cents) (financiadoLO : Bool) : Bool :=
  financiadoLO || decide (scaled valores2023 cem ≤ scaled pago2022 (cem + margem39))

/-- Source: Lei 24-D/2022 [decreto] art. 39 n.os 1 d), 2 (vigor 1900-01-01). Lei 2/2020 art. 64 n.º 3 as adapted: a new
contract with an object different from any contract in force in 2022 needs the sectoral minister's prior
authorization; not for LO 2/2019 / LO 3/2019 financing. -/
def novoContratoPermitido (objetoDiferente2022 autorizacaoSetorial financiadoLO : Bool) : Bool :=
  !objetoDiferente2022 || financiadoLO || autorizacaoSetorial

/-! ## Art. 41 -/

/-- Source: Lei 24-D/2022 [decreto] art. 41 n.º 2 (vigor 1900-01-01). The parecer depends on the non-subordinate nature
of the service (no public-employment bond being convenient) and a declaration of budget cover. -/
def parecerPossivel (naoSubordinado declaracaoCabimento : Bool) : Bool := naoSubordinado && declaracaoCabimento

/-- Contracting bodies for art. 41. -/
inductive Orgao41 where
  | administracaoCentral
  | administracaoLocalOuRegional
  | ensinoSuperior
  | autarquiaOuEntidadeIntermunicipal
  deriving DecidableEq

/-- Who gives the binding parecer. -/
inductive Parecer41 where
  | membrosAPFinancas
  | orgaosGovernoProprio
  | naoSujeito
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 41 n.os 1, 4, 6 (vigor 1900-01-01). Who gives the binding prior parecer:
the Public Administration and finance ministers; the own governing organs for local and regional administration and
higher education; nobody for local authorities and intermunicipal entities (n.º 6). -/
def quemEmiteParecer : Orgao41 → Parecer41
  | .autarquiaOuEntidadeIntermunicipal => .naoSujeito
  | .administracaoLocalOuRegional | .ensinoSuperior => .orgaosGovernoProprio
  | .administracaoCentral => .membrosAPFinancas

/-- The n.º 4 rule for local administration is never reached for a local authority. -/
theorem n4_autarquia_inalcancavel : quemEmiteParecer .autarquiaOuEntidadeIntermunicipal = .naoSujeito := rfl

/-- Source: Lei 24-D/2022 [decreto] art. 41 n.os 1, 2, 5, 6, 8 (vigor 1900-01-01). A tarefa / avença contract
(conclusion or renewal) is valid if exempt (n.º 5 a) to f), n.º 6), or the binding parecer was given on a
non-subordinate service with budget cover, or covered by a prior authorization for a maximum number of contracts
(n.º 3); otherwise null (n.º 8). -/
def contratoValido (o : Orgao41) (isentoN5 parecerFavoravel naoSubordinado declaracaoCabimento
    autorizacaoNumeroMaximo : Bool) : Bool :=
  quemEmiteParecer o == .naoSujeito || isentoN5 || autorizacaoNumeroMaximo ||
  (parecerFavoravel && parecerPossivel naoSubordinado declaracaoCabimento)

/-- Source: Lei 24-D/2022 [decreto] art. 41 n.º 7 (vigor 1900-01-01). Days after signature to communicate an n.º 5 f) contract. -/
def prazoComunicacaoF : Nat := 30

/-- Source: Lei 24-D/2022 [decreto] art. 41 n.º 7 (vigor 1900-01-01). An n.º 5 f) contract must be communicated to the
finance minister within 30 days of signature, and may never exceed the global charges paid in 2022. -/
def contratoFConforme (assinatura comunicacao : Date) (encargos2022 encargos : Cents) : Bool :=
  decide (comunicacao ≤ passaFim (assinatura.addDays prazoComunicacaoF)) &&
    decide (encargos ≤ encargos2022)

/-- Signed on 3 March 2023: the 30th day, 2 April, is a Sunday. -/
example : [⟨2023, 4, 3⟩, ⟨2023, 4, 4⟩].map (fun d => contratoFConforme ⟨2023, 3, 3⟩ d 0 0) =
    [true, false] := by
  decide +kernel

/-- 101 % of the 2022 charges passes art. 39 n.º 1 but not art. 41 n.º 7. -/
theorem f_sem_margem_2pct : cumpreN1 10000 10100 = true ∧
    contratoFConforme ⟨2023, 3, 1⟩ ⟨2023, 3, 2⟩ 10000 10100 = false := by decide +kernel

end Law.Acts.Lei_24_D_2022.P031
