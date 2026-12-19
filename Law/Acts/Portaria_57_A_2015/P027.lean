import Law.Common

/-!
# Portaria 57-A/2015 (RECI), batch 027: Part I and the general rules of Part II, Title I

## Articles formalized
* Part I: art. 1 (objeto e âmbito: POs, territory, alternative funding, extension to 2023-12-31), art. 2 (the
  definitions that carry a decidable test: empresa em dificuldade, empreendedorismo feminino / jovem, postos altamente
  qualificados, projeto de elevada intensidade tecnológica, grande projeto, criação líquida de postos de trabalho,
  data de conclusão), art. 2-A (taxas máximas de cofinanciamento and their raise).
* Part II, Title I: art. 7 (despesas não elegíveis), art. 13 (adiantamentos), art. 14 (alterações do projeto),
  art. 18 (mérito do projeto, threshold 3, ranking, tie-break for vales).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`); percentage comparisons are exact by cross-multiplication.
* Judgment facts ("adequada ... face às condições de mercado", "circunstâncias supervenientes imprevisíveis",
  whether a change is one of those of art. 20 n.º 7 of DL 159/2014) are `Bool` inputs. Working days are naturals
  counted by the caller. Weights of the selection criteria and the budget are parameters set in the aviso.
* Art. 2-A n.º 2 "o aumento até 100 % da taxa máxima" has two readings: the raised rate may reach 100 %
  (`raisedCapReachesFull`), or the rate may be increased by up to 100 % of itself, i.e. doubled
  (`raisedCapDoubling`). They differ for every base rate strictly between 0 and 100 % (`readings_2A_differ`). The
  first reading is adopted (`maxCofinancing`); n.º 3 ("taxas máximas até 100 %") uses the same wording for an absolute
  ceiling. Not a finding: the ambiguity does not remove a rule and both readings stay within 100 % for bases ≤ 50 %.
* Art. 7 n.º 1 e): cash is eligible only when it is the most frequent means of payment for that kind of expense AND
  the unit amount is strictly below 250 euros (`cash_250_not_eligible`).
* Art. 13 n.º 4 b): "pagamentos superiores a 500.000 euros e que correspondam a mais de 25% do investimento contratado"
  is cumulative (both strict). Since a guarantee alone already satisfies a), the invoice route alone never allows such
  an advance (`invoice_route_bounded`).
* Art. 14 n.º 2 a): "derrogação máxima ... três meses" is read as a delay of the start date of at most three calendar
  months (an earlier start is not limited by the text); months are added with the last-day-of-month rule.
* Art. 18 n.º 3: MP = Σ wᵢ·sᵢ / Σ wᵢ over the criteria that are weighted; n.º 2 e) is left out of the sum when the
  opinion is not issued in time (the text says it is "não ponderado"; renormalisation over the remaining weights is
  this module's reading). n.º 4 "selecionadas até ao limite orçamental" is read as taking ranked candidates while
  the cumulative incentive fits (stopping at the first that does not fit). n.º 6: ties among vales are broken by
  more net jobs, then earlier entry date, then aviso criteria (an input comparison).
* Art. 2 hh) i)-iv) follow the DB text; ratios are in thousandths. dd): the 18-35 age band is inclusive.

## Notes (not findings)
* Art. 2: two definitions carry labels that repeat roman numerals ("ii) 'Entidade não empresarial do sistema de I&I'"
  between hh) and jj), and "iii) «Postos de trabalho altamente qualificados»"); these are the letters ii) and iii) in
  the alphabetic sequence, not sub-items.
* Art. 1 n.º 5 extends the rules to 2023-12-31; at the snapshot date that period is over, but the article is kept as a
  rule (it fixes which operations the regime covers), not triaged.
* Art. 2 y)/yy) TRL bands are introduced by "habitualmente" (indicative) and are not encoded.

## Findings
None.

## Left out
Art. 2 definitions without a decidable test (purely descriptive notions); art. 13 n.ºs 1-3, 5 (modalities, platform,
procedures defined by AD&C), kept only as the n.º 5 guarantee flag; art. 18 n.º 1 methodology "a definir no aviso".
-/

namespace Law.Acts.Portaria_57_A_2015.P027

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `a > r % of b`, exact. -/
def gtPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 > b * r)
/-- `a ≥ r % of b`, exact. -/
def geqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≥ b * r)

/-! ## Art. 1 -/

/-- Source: Portaria 57-A/2015 [anexo] art. 1 n.º 2 (vigor 2020-11-06). The financing operational programmes. -/
inductive PO
  | competitividadeInternacionalizacao | norte | centro | lisboa | alentejo | algarve
  deriving DecidableEq, Repr

/-- Funding source of an operation. -/
inductive Fonte
  | feder | fse | outra   -- `outra`: e.g. reimbursements of current or earlier programming periods
  deriving DecidableEq, Repr

/-- Support system of the regulation (n.º 1). -/
inductive Sistema
  | incentivosEmpresas | transformacaoDigitalAP | investigacaoCientifica | acoesColetivas
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 1 n.º 5 (vigor 2020-11-06). Last day of the extended validity. -/
def fimVigencia : Date := ⟨2023, 12, 31⟩

/-- Source: Portaria 57-A/2015 [anexo] art. 1 n.ºs 1, 3, 4, 5 (vigor 2020-11-06). An operation is covered by the
regulation on date `t` when it is in mainland Portugal, `t` is not after 2023-12-31, and it is financed by
FEDER/FSE, or by another source only for the business-incentive system (Part II) when FEDER/FSE are insufficient. -/
def operacaoAbrangida (t : Date) (continente : Bool) (sis : Sistema) (fonte : Fonte)
    (insuficienciaFederFse : Bool) : Bool :=
  continente && decide (t ≤ fimVigencia) &&
    (match fonte with
     | .feder | .fse => true
     | .outra => sis == .incentivosEmpresas && insuficienciaFederFse)

theorem outra_fonte_so_empresas (t : Date) (c i : Bool) (s : Sistema)
    (h : operacaoAbrangida t c s .outra i = true) : s = .incentivosEmpresas ∧ i = true := by
  cases s <;> cases c <;> cases i <;> simp_all [operacaoAbrangida]

/-! ## Art. 2 -/

/-- Inputs for «empresa em dificuldade». Ratios in thousandths (7,5 = 7500; 1,0 = 1000). -/
structure Dificuldade where
  anosExistencia : Nat
  capitalSubscrito : Cents
  /-- accumulated losses minus reserves and other own-funds items, when negative, as a positive amount -/
  montanteCumuladoNegativo : Cents
  insolvenciaOuCriterios : Bool
  auxilioEmergenciaPorReembolsar : Bool
  planoReestruturacaoEmCurso : Bool
  pme : Bool
  /-- debt/equity ratio in each of the last two years -/
  dividaFundosProprios : Nat × Nat
  /-- EBITDA interest coverage ratio in each of the last two years -/
  coberturaJuros : Nat × Nat

/-- Source: Portaria 57-A/2015 [anexo] art. 2 hh) (vigor 2020-06-16). «Empresa em dificuldade»: any of i)-iv). -/
def empresaEmDificuldade (e : Dificuldade) : Bool :=
  (decide (e.anosExistencia ≥ 3) && decide (e.montanteCumuladoNegativo * 2 > e.capitalSubscrito)) ||
  e.insolvenciaOuCriterios ||
  e.auxilioEmergenciaPorReembolsar || e.planoReestruturacaoEmCurso ||
  (!e.pme && decide (e.dividaFundosProprios.1 > 7500) && decide (e.dividaFundosProprios.2 > 7500) &&
    decide (e.coberturaJuros.1 < 1000) && decide (e.coberturaJuros.2 < 1000))

/-- A company younger than three years that is not insolvent and has no rescue/restructuring aid is never in
difficulty if it is an SME, however much capital it has lost (i) only applies from 3 years, iv) only to non-SMEs). -/
theorem jovem_pme_nunca_em_dificuldade (e : Dificuldade) (h3 : e.anosExistencia < 3) (hp : e.pme = true)
    (hi : e.insolvenciaOuCriterios = false) (ha : e.auxilioEmergenciaPorReembolsar = false)
    (hr : e.planoReestruturacaoEmCurso = false) : empresaEmDificuldade e = false := by
  have : ¬ e.anosExistencia ≥ 3 := by omega
  simp [empresaEmDificuldade, hp, hi, ha, hr, this]

/-- Inputs of cc)/dd): the qualifying participants' joint position. -/
structure Empreendedorismo where
  /-- joint share of the qualifying participants in the share capital, milli-percent -/
  participacao : Rate
  participacaoMantida2Anos : Bool
  funcoesExecutivas : Bool
  funcoesMantidas2Anos : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 2 cc) (vigor 2020-06-16). Condition i) or ii) of «empreendedorismo
feminino» / «jovem»: ≥ 50 % of capital held for 2 years after completion, or executive functions kept for 2 years. -/
def condicaoEmpreendedorismo (e : Empreendedorismo) : Bool :=
  (decide (e.participacao ≥ 50000) && e.participacaoMantida2Anos) ||
  (e.funcoesExecutivas && e.funcoesMantidas2Anos)

/-- Source: Portaria 57-A/2015 [anexo] art. 2 dd) (vigor 2020-06-16). «Empreendedorismo jovem»: every participant
counted is aged 18 to 35 and the participants jointly meet i) or ii). -/
def empreendedorismoJovem (idades : List Nat) (e : Empreendedorismo) : Bool :=
  !idades.isEmpty && idades.all (fun a => 18 ≤ a && a ≤ 35) && condicaoEmpreendedorismo e

/-- Source: Portaria 57-A/2015 [anexo] art. 2 iii) (vigor 2020-06-16). Highly qualified job: qualification level ≥ VI. -/
def postoAltamenteQualificado (nivel : Nat) : Bool := decide (nivel ≥ 6)

/-- Source: Portaria 57-A/2015 [anexo] art. 2 kkk) (vigor 2020-06-16). High technological intensity: hours of
level ≥ VII technical staff ≥ 50 % of eligible hours AND industrial research ≥ 60 % of eligible expenses. -/
def elevadaIntensidadeTecnologica (horasNivel7 horasElegiveis : Nat) (despInvIndustrial despElegiveis : Cents) :
    Bool :=
  decide (horasNivel7 * 2 ≥ horasElegiveis) && geqPct despInvIndustrial despElegiveis 60000

/-- Source: Portaria 57-A/2015 [anexo] art. 2 oo) (vigor 2020-06-16). «Grande projeto»: total eligible cost above
50 million euros. -/
def grandeProjeto (custoElegivelTotal : Cents) : Bool := decide (custoElegivelTotal > 5000000000)

/-- Source: Portaria 57-A/2015 [anexo] art. 2 v) (vigor 2020-06-16). Net job creation: monthly average of the
completion year minus that of the pre-project year (the year before the application, jjj)). Averages are passed
as totals over `mesesConclusao`/`mesesPre` months; the result is exact as a fraction `num / den`. -/
def criacaoLiquida (somaConclusao mesesConclusao somaPre mesesPre : Nat) : Int × Nat :=
  ((somaConclusao * mesesPre : Int) - (somaPre * mesesConclusao : Int), mesesConclusao * mesesPre)

/-- Source: Portaria 57-A/2015 [anexo] art. 2 x) (vigor 2020-06-16). Completion date: date of the last invoice
charged to the project, ignoring the invoices of the certified accountant / statutory auditor for validating
payment claims. -/
def dataConclusao (faturas : List (Date × Bool)) : Option Date :=
  (faturas.filter (fun f => !f.2)).foldl
    (fun acc f => match acc with
      | none => some f.1
      | some d => if d < f.1 then some f.1 else some d) none

/-! ## Art. 2-A -/

/-- Source: Portaria 57-A/2015 [anexo] art. 2-A n.ºs 1, 2, 3 (vigor 2020-06-16). Reading adopted: the maximum
co-financing rate is the typology rate, and may be raised up to 100 % when the CIC Portugal 2020 committee
authorises it (n.º 2, the axis rate being respected) or for exceptional situations under EU law (n.º 3). -/
def raisedCapReachesFull (_base : Rate) : Rate := 100000

/-- Alternative reading of n.º 2: increase by up to 100 % of the base rate (doubling), never above 100 %. -/
def raisedCapDoubling (base : Rate) : Rate := min (2 * base) 100000

def maxCofinancing (base : Rate) (autorizacaoN2 compromissosRespeitamEixo autorizacaoN3 : Bool) : Rate :=
  if (autorizacaoN2 && compromissosRespeitamEixo) || autorizacaoN3 then raisedCapReachesFull base else base

theorem readings_2A_differ (b : Rate) (h0 : 0 < b) (h1 : b < 100000) :
    raisedCapReachesFull b ≠ raisedCapDoubling b ↔ b < 50000 := by
  unfold raisedCapReachesFull raisedCapDoubling Rate at *
  constructor
  · intro h; by_cases hb : b < 50000
    · exact hb
    · exfalso; apply h; omega
  · intro h; omega

theorem raise_never_lowers (b : Rate) (hb : b ≤ 100000) (x y z : Bool) : b ≤ maxCofinancing b x y z := by
  unfold maxCofinancing raisedCapReachesFull Rate at *; split <;> omega

/-! ## Art. 7 -/

/-- Source: Portaria 57-A/2015 [anexo] art. 7 n.º 1 a)-n) (vigor 2017-04-21). Kinds of expense. -/
inductive Tipo7
  | funcionamentoManutencao     -- a)
  | investimentoEstrangeiro     -- b)
  | exportacao                  -- c)
  | trabalhosPropria            -- d)
  | comissaoPercentual          -- f)
  | imoveisTerrenos             -- g)
  | trespasse                   -- h)
  | bensUsados                  -- i)
  | ivaRecuperavel              -- j)
  | veiculos                    -- k)
  | juros                       -- l)
  | fundoManeio                 -- m)
  | estudoViabilidade           -- n)
  | outra
  deriving DecidableEq, Repr

structure Despesa7 where
  tipo : Tipo7
  /-- paid in cash, and the unit amount -/
  numerario : Bool
  montanteUnitario : Cents
  numerarioMeioMaisFrequente : Bool
  /-- k): tourism sector, typology "Inovação empresarial e empreendedorismo" -/
  turismoInovacao : Bool
  /-- n): study carried out before the application date -/
  antesCandidatura : Bool
  /-- n.º 2: adequate given market conditions -/
  razoavel : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 7 n.º 1 e) (vigor 2017-04-21). Cash payment admissible only when it is the
most frequent means for that kind of expense and the unit amount is below 250 euros. -/
def numerarioAdmitido (d : Despesa7) : Bool :=
  !d.numerario || (d.numerarioMeioMaisFrequente && decide (d.montanteUnitario < 25000))

/-- Source: Portaria 57-A/2015 [anexo] art. 7 n.ºs 1 e 2 (vigor 2017-04-21). Not excluded by the general list
(typology-specific exclusions apply on top). -/
def naoExcluida7 (d : Despesa7) : Bool :=
  numerarioAdmitido d && d.razoavel &&
  (match d.tipo with
   | .veiculos => d.turismoInovacao
   | .estudoViabilidade => !d.antesCandidatura
   | .outra => true
   | _ => false)

theorem cash_250_not_eligible (d : Despesa7) (h : d.numerario = true) (hm : d.montanteUnitario ≥ 25000) :
    naoExcluida7 d = false := by
  have : ¬ d.montanteUnitario < 25000 := by unfold Cents at *; omega
  simp [naoExcluida7, numerarioAdmitido, h, this]

/-! ## Art. 13 -/

structure Adiantamento where
  montante : Cents
  investimentoContratado : Cents
  garantia : Bool    -- bank guarantee or mutual guarantee
  faturas : Bool     -- invoices or tax-equivalent documents presented

/-- Source: Portaria 57-A/2015 [anexo] art. 13 n.º 4 b) (vigor 1900-01-01). Large payment: above 500 000 euros and
above 25 % of the contracted investment. -/
def pagamentoElevado (a : Adiantamento) : Bool :=
  decide (a.montante > 50000000) && gtPct a.montante a.investimentoContratado 25000

/-- Source: Portaria 57-A/2015 [anexo] art. 13 n.º 4 a), b) (vigor 1900-01-01). An advance may be paid on a guarantee,
or on invoices; a large payment on invoices still needs the guarantee. -/
def adiantamentoAdmitido (a : Adiantamento) : Bool :=
  a.garantia || (a.faturas && (!pagamentoElevado a || a.garantia))

/-- Source: Portaria 57-A/2015 [anexo] art. 13 n.º 4 b) (vigor 1900-01-01). On the invoice route, proof of full
payment of the underlying expense is due within 30 working days from the payment of the advance. -/
def comprovativoEmPrazo (diasUteisDesdePagamento : Nat) : Bool := decide (diasUteisDesdePagamento ≤ 30)

/-- Without a guarantee, an advance never exceeds both 500 000 euros and 25 % of the contracted investment. -/
theorem invoice_route_bounded (a : Adiantamento) (h : adiantamentoAdmitido a = true) (hg : a.garantia = false) :
    a.montante ≤ 50000000 ∨ a.montante * 100000 ≤ a.investimentoContratado * 25000 := by
  simp [adiantamentoAdmitido, pagamentoElevado, gtPct, hg] at h
  exact h.2

/-- Source: Portaria 57-A/2015 [anexo] art. 13 n.º 5 (vigor 1900-01-01). A guarantee is required while a reimbursable
incentive is outstanding. -/
def garantiaReembolsavelExigida (reembolsavelEmDivida : Cents) : Bool := decide (reembolsavelEmDivida > 0)

/-! ## Art. 14 -/

inductive Alteracao14
  | semNovaDecisao | novaDecisao | naoAdmitida
  deriving DecidableEq, Repr

structure Calendario where
  inicio : Date
  duracaoMeses : Nat

/-- Source: Portaria 57-A/2015 [anexo] art. 14 n.º 2 (vigor 2017-11-24). Calendar update before the acceptance term:
start delayed by at most three months, approved duration unchanged. -/
def atualizacaoCalendarioOk (aprovado novo : Calendario) (antesTermoAceitacao : Bool) : Bool :=
  antesTermoAceitacao && decide (novo.inicio ≤ addMonths aprovado.inicio 3) &&
    novo.duracaoMeses == aprovado.duracaoMeses

/-- Source: Portaria 57-A/2015 [anexo] art. 14 n.ºs 1, 2 (vigor 2017-11-24). Changes listed in art. 20 n.º 7 of
DL 159/2014 need a new decision, except a calendar update that meets n.º 2. -/
def regimeAlteracao (listadaArt20n7 eAtualizacaoCalendario : Bool) (aprovado novo : Calendario)
    (antesTermoAceitacao : Bool) : Alteracao14 :=
  if eAtualizacaoCalendario && atualizacaoCalendarioOk aprovado novo antesTermoAceitacao then .semNovaDecisao
  else if listadaArt20n7 || eAtualizacaoCalendario then .novaDecisao
  else .naoAdmitida

/-- Source: Portaria 57-A/2015 [anexo] art. 14 n.º 3 (vigor 2017-11-24). Results, calendar, evaluation moment and
targets may be revised only on supervening circumstances unforeseeable at approval, unavoidable and not imputable
to the beneficiary (natural calamities included). -/
def revisaoAdmitida (superveniente imprevisivel incontornavel naoImputavel : Bool) : Bool :=
  superveniente && imprevisivel && incontornavel && naoImputavel

theorem duracao_alterada_exige_decisao (a n : Calendario) (x b : Bool) (h : n.duracaoMeses ≠ a.duracaoMeses) :
    regimeAlteracao x true a n b = .novaDecisao := by
  have : (n.duracaoMeses == a.duracaoMeses) = false := by simp [h]
  simp [regimeAlteracao, atualizacaoCalendarioOk, this]

/-! ## Art. 18 -/

structure Criterio where
  peso : Nat
  /-- score on the 1..5 scale -/
  pontuacao : Nat
  /-- false for domain e) when the opinion was not issued within the selection deadlines -/
  ponderado : Bool

def somaPonderada : List Criterio → Nat
  | [] => 0
  | c :: cs => (if c.ponderado then c.peso * c.pontuacao else 0) + somaPonderada cs

def somaPesos : List Criterio → Nat
  | [] => 0
  | c :: cs => (if c.ponderado then c.peso else 0) + somaPesos cs

/-- Source: Portaria 57-A/2015 [anexo] art. 18 n.ºs 2, 3, 7 (vigor 1900-01-01). The project enters the ranking when
MP = Σ wᵢsᵢ / Σ wᵢ ≥ 3 and the aviso's minimum scores per criterion are met. -/
def hierarquizavel (cs : List Criterio) (minimosAviso : Bool) : Bool :=
  decide (somaPesos cs > 0) && decide (somaPonderada cs ≥ 3 * somaPesos cs) && minimosAviso

/-- MP always lies between 1 and 5 when every score is on the 1..5 scale. -/
theorem mp_entre_1_e_5 (cs : List Criterio) (h : ∀ c ∈ cs, 1 ≤ c.pontuacao ∧ c.pontuacao ≤ 5) :
    somaPesos cs ≤ somaPonderada cs ∧ somaPonderada cs ≤ 5 * somaPesos cs := by
  induction cs with
  | nil => simp [somaPesos, somaPonderada]
  | cons c cs ih =>
    have hc := h c (List.mem_cons_self ..)
    have ih' := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have l1 : c.peso * 1 ≤ c.peso * c.pontuacao := Nat.mul_le_mul_left _ hc.1
    have l2 : c.peso * c.pontuacao ≤ c.peso * 5 := Nat.mul_le_mul_left _ hc.2
    simp only [somaPesos, somaPonderada]
    split <;> omega

/-- Scores of 3 everywhere always reach the threshold. -/
theorem todos_3_passa (cs : List Criterio) (h : ∀ c ∈ cs, 3 ≤ c.pontuacao) :
    3 * somaPesos cs ≤ somaPonderada cs := by
  induction cs with
  | nil => simp [somaPesos, somaPonderada]
  | cons c cs ih =>
    have hc := h c (List.mem_cons_self ..)
    have ih' := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have l : c.peso * 3 ≤ c.peso * c.pontuacao := Nat.mul_le_mul_left _ hc
    simp only [somaPesos, somaPonderada]
    split <;> omega

/-- Source: Portaria 57-A/2015 [anexo] art. 18 n.ºs 4, 6 (vigor 1900-01-01). Selection of the ranked candidates
(in decreasing MP) up to the budget, possibly reinforced by the management authority. -/
def selecionar (orcamento : Cents) : List Cents → List Cents
  | [] => []
  | x :: xs => if x ≤ orcamento then x :: selecionar (orcamento - x) xs else []

theorem selecionar_no_orcamento (o : Cents) (xs : List Cents) (h : ∀ x ∈ xs, 0 ≤ x) :
    (selecionar o xs).foldr (· + ·) 0 ≤ max o 0 := by
  induction xs generalizing o with
  | nil => simp only [selecionar, List.foldr_nil]; unfold Cents at *; omega
  | cons x xs ih =>
    have hx := h x (List.mem_cons_self ..)
    have ih' := ih (o - x) (fun y hy => h y (List.mem_cons_of_mem _ hy))
    simp only [selecionar]
    split
    · simp only [List.foldr_cons]; unfold Cents at *; omega
    · simp only [List.foldr_nil]; unfold Cents at *; omega

structure Vale where
  criacaoLiquida : Int
  entrada : Date

/-- Source: Portaria 57-A/2015 [anexo] art. 18 n.ºs 5, 6 (vigor 1900-01-01). Order of tied vale applications: more
net jobs first, then earlier entry date, then the aviso's extra criteria (`extra a b`: a before b). -/
def valeAntes (extra : Vale → Vale → Bool) (a b : Vale) : Bool :=
  if a.criacaoLiquida ≠ b.criacaoLiquida then decide (a.criacaoLiquida > b.criacaoLiquida)
  else if a.entrada ≠ b.entrada then decide (a.entrada < b.entrada)
  else extra a b

end Law.Acts.Portaria_57_A_2015.P027
