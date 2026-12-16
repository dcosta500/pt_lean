import Law.Common

/-!
# Portaria 238/2016 (Regulamento Específico Sustentabilidade e Eficiência no Uso de Recursos), part 13

## Articles formalized (all in the anexo)
2 (definitions: a) ARU still in delimitation, n) protected species), 5 (eligibility criteria of operations, 25 M€
expert-panel threshold), 7 (eligible expenses: price revisions ≤ 5 %, land 10 % / 15 % / uncapped, second-hand
equipment, contributions in kind, depreciation, financial costs, cash < 250 €, reconversion within 10 years),
8 (maximum co-financing rates FC / FEDER by PO, +10 pp by CIC deliberation), 12 (beneficiary deadlines: start within
180 days, final documents within 3 months of conclusion, definition of the conclusion date, cadastro obligation),
13 (revocation grounds and restitution), 15 (typologies of the renewables priority, TRL thresholds, exclusions),
20 (65 % / 85 % rates), 25, 32, 39, 46, 51 (eligible and ineligible expenses of sections 2-6: self-consumption caps,
studies and audits, painting rule), 27, 34, 41 (maximum rates by POR and for ESE), 33, 40 (form of support,
repayment ≥ 70 % of net annual savings), 37 (beneficiaries of section 4), 58 (recovery ≥ 50 % of EU support over at
least half the useful life).

## Modelling choices and readings
* Money is `Cents`; rates are `Rate` in milli-percent (85 % = 85000). A cap "x % of base" on an amount `a` is
  checked exactly as `a * 100000 ≤ base * rate` (`withinRate`); capped amounts are `min a (base * rate / 100000)`.
* Art. 2 a): the one-year delimitation period runs from the Câmara's approval of the start of the process
  (`aruStatus` returns qualifies / pending / fails). The rest of art. 2 is definitional and only feeds the other
  articles; n) is encoded because it carries a decidable exception (cork oak, holm oak, holly).
* Art. 5: every criterion that turns on judgement or on another instrument is a `Bool` input; j) applies only when
  the total eligible cost is *strictly* above 25 M€ (`painel_limiar_estrito`).
* Art. 7 n.º 4: "pode ser superior a 10 %" sets no upper bound, so the land cap is `none` (uncapped) and the n.º 2
  a)-c) conditions still apply ("ainda cumulativamente"). n.º 3 and n.º 4 are both available when both hold; the most
  favourable cap is used.
* Art. 7 n.º 11 b): "há menos de 10 anos" is measured from the date of the earlier co-financing to the date of the
  reconversion, in calendar months (120).
* Art. 8: "salvo disposições específicas" is an optional section rate that replaces the general one. n.º 3 needs the
  CIC deliberation and (n.º 4) a compensation mode in that deliberation.
* Art. 12 n.º 2: the conclusion date is the latest of the three events (works finished and delivered, functionality
  proven, expense fully paid). Periods: 180 days via `Date.addDays`; 3 months via a local `addMonths` (end on the
  corresponding day, or on the last day of the month).
* Art. 13 n.º 3 b): the ground exists when the operation has not started by the 180th day and no justification was
  accepted by the AG; it coincides with breach of art. 12 n.º 1 a) without an accepted justification
  (`revogacao_13_3b_iff_12_1a`).
* Art. 15: the TRL is a `Nat` input; the scale itself is not in the DB.
* Arts. 25 / 32 / 39 / 46 / 51, self-consumption caps. "não considerando o montante de investimento em produção de
  energia" (25, 39, 51) is read as base = total − renewable investment; 32 and 46 use the total. The two bases give
  different caps (`autoconsumo_bases_diferem`); the excluding base amounts to RE ≤ X/(100+X) of the total
  (`autoconsumo_excl_equiv`).
* Painting (25 n.º 2 c) i), 32 n.º 2 b) i), 39 n.º 2 b) i), 46 n.º 2 d) i), 51 n.º 2 b) i)): only the painting cost of
  surfaces that received thermal insulation (exterior or interior) is eligible; the caller splits the cost.
* Energy-certificate classes (32 / 39 d)) are ranks (`Nat`, higher = better); "subida em pelo menos dois níveis" is
  `after ≥ before + 2`.
* Arts. 33 / 40: the annual repayment satisfies n.º 2 if it reaches 70 % of the net annual savings or clears the
  outstanding balance. Whether the typology is the one of art. 29 c)/d) (art. 33 n.º 5) or art. 36 d) (art. 40 n.º 5)
  is an input; those articles are not read here. If a support is both for an ESE and for such a typology, the special
  ESE rule (n.º 4) is applied first: the text does not settle the order.

## Notes (not findings)
* Art. 8 n.º 3 allows "até 10 pontos percentuais" on any rate "referidas no presente diploma"; applied to the 95 %
  of art. 34 n.º 1 and art. 41 n.º 1 a)-c) the literal ceiling is 105 % (`majoracao_ultrapassa_100`). Support can never
  exceed the expense in practice, so the extra 5 pp are simply unusable; harmless.
* Art. 7 n.º 7 d) caps contributions in kind of land at "o limite estabelecido no n.º 2" (10 %), while n.º 3 raises
  "o limite de 10 % referido no n.º 2" to 15 % in degraded zones. Literal reading: in-kind land stays at 10 % where
  purchased land may reach 15 % (`especie_terreno_leituras_diferem`). The n.º 3 wording ("o limite … referido no n.º 2
  pode aumentar") supports reading the n.º 2 limit as raised; ambiguity only.
* Art. 15 a) requires TRL ≥ 9 for "projetos-piloto … desenvolvimento e teste de novas tecnologias", c) TRL ≥ 8 for
  storage pilots; a production pilot at TRL 8 is outside a) (`trl8_so_armazenamento`). Policy choice, noted.
* Arts. 33 / 40 n.º 2: with net annual savings ≤ 0 the 70 % floor is 0 (`amortizacao_sem_poupanca`); the repayment is
  then driven only by the "prazo máximo fixado" in the Orientação Técnica.
* Art. 25 n.º 1 c) and e): the 20 % (excluding) cap already keeps renewables below 1/6 of the total, so the
  "maioritariamente a eficiência energética" requirement of e) is a separate qualitative input.
* Art. 32 n.º 1 c) lists an expense category inside a list of "critérios"; read as making those expenses eligible
  subject to d).

## Findings
None.

## Left out
Definitions of art. 2 other than a) and n) (no decidable content of their own); the content of DL 159/2014 arts. 15,
18, 19, 23, 24, 26 and of Reg. (UE) 1303/2013 (reduced to `Bool` inputs); the proportional reduction of art. 13 n.º 2
(terms set by the AG); DGEG standard costs (25 b), 32 a), 39 a), 46 a), 51 a)), which are published in the avisos.
-/

namespace Law.Acts.Portaria_238_2016.P013

open Law

/-! ## Helpers -/

/-- `p` percent as a `Rate` (milli-percent). -/
def pct (p : Int) : Rate := p * 1000

/-- `a ≤ r · base`, exact. -/
def withinRate (a base : Cents) (r : Rate) : Bool := decide (a * 100000 ≤ base * r)

/-- `a` capped at `r · base` (floor of the cap). -/
def capAt (a base : Cents) (r : Rate) : Cents := if withinRate a base r then a else base * r / 100000

/-- Calendar-month addition: same day of the month, or the last day of a shorter month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 2 — definitions -/

inductive AruStatus | qualifies | pending | fails
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 2 a) (vigor 1900-01-01). An area counts as ARU if delimited under the
RJRU, or if its delimitation was started by Câmara approval and is concluded within 1 year of that approval
(pending while the year runs and the process is open). -/
def aruStatus (delimitada : Bool) (inicioAprovado conclusao : Option Date) (hoje : Date) : AruStatus :=
  if delimitada then .qualifies else
  match inicioAprovado with
  | none => .fails
  | some s =>
    let limite := addMonths s 12
    match conclusao with
    | some c => if c ≤ limite then .qualifies else .fails
    | none => if hoje ≤ limite then .pending else .fails

inductive Especie2 | sobreiro | azinheira | azevinho | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 2 n) (vigor 1900-01-01). Protected species: protection provided by a
national regime, except cork oak, holm oak and holly. -/
def especieProtegida (e : Especie2) (protecaoNacional : Bool) : Bool :=
  protecaoNacional && e == .outra

/-! ## Art. 5 — eligibility of operations -/

/-- 25 million euros in cents. -/
def limiarPainel : Cents := 2500000000

structure Operacao5 where
  tipologia : Bool            -- a)
  objetivos : Bool            -- b)
  planosAplicavel : Bool      -- c) "quando aplicável"
  conformePlanos : Bool
  maturidade : Bool           -- d) minimum maturity set in the aviso
  necessidade : Bool          -- e)
  licencasAplicavel : Bool    -- f) "quando aplicável"
  temLicencas : Bool
  caracterizacaoTecnica : Bool  -- g)
  indicadores : Bool          -- h)
  sustentabilidade : Bool     -- i)
  custoTotalElegivel : Cents  -- j)
  normasNacionaisJ : Bool     -- j) national rules incl. DL 159/2014 art. 18
  parecerPainelPositivo : Bool
  geradorReceitas : Bool      -- k)
  normasReceitas : Bool
  planoComunicacao : Bool     -- l)
  normasTecnicas : Bool       -- m)
  declaraSemSalariosAtraso : Bool  -- n)
  auxiliosAplicavel : Bool    -- o) "se aplicável"
  cumpreAuxilios : Bool

/-- Source: Portaria 238/2016 [anexo] art. 5 (vigor 1900-01-01). Operation eligible iff all of a)-o) hold; c), f), o)
only when applicable; j) only above 25 M€ of total eligible cost (positive panel opinion required); k) only for
revenue-generating projects. -/
def operacaoElegivel (o : Operacao5) : Bool :=
  o.tipologia && o.objetivos && (!o.planosAplicavel || o.conformePlanos) && o.maturidade && o.necessidade &&
  (!o.licencasAplicavel || o.temLicencas) && o.caracterizacaoTecnica && o.indicadores && o.sustentabilidade &&
  (!decide (o.custoTotalElegivel > limiarPainel) || (o.normasNacionaisJ && o.parecerPainelPositivo)) &&
  (!o.geradorReceitas || o.normasReceitas) && o.planoComunicacao && o.normasTecnicas &&
  o.declaraSemSalariosAtraso && (!o.auxiliosAplicavel || o.cumpreAuxilios)

/-- At exactly 25 M€ the expert panel is not needed: the threshold is strict ("superior a"). -/
theorem painel_limiar_estrito (o : Operacao5) (h : o.custoTotalElegivel = limiarPainel) :
    operacaoElegivel o = operacaoElegivel { o with parecerPainelPositivo := false, normasNacionaisJ := false } := by
  simp [operacaoElegivel, h, limiarPainel]

/-! ## Art. 7 — eligible expenses -/

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 1 g) (vigor 1900-01-01). Price revisions are eligible up to 5 % of
the eligible value of the works actually executed. -/
def revisaoPrecosElegivel (revisao trabalhosExecutados : Cents) : Cents :=
  capAt revisao trabalhosExecutados (pct 5)

structure Terreno7 where
  previsto : Bool               -- n.º 2 "desde que tenham sido previstas"
  relacaoDireta : Bool          -- n.º 2 a)
  declaracaoAvaliador : Bool    -- n.º 2 b)
  semAjuda7Anos : Bool          -- n.º 2 c)
  zonaDegradadaComEdificios : Bool  -- n.º 3
  conservacaoAmbiente : Bool    -- n.º 4
  excecionalJustificadoAG : Bool  -- n.º 4
  afetacaoDestino : Bool        -- n.º 4 a)
  destinoAgricola : Bool        -- n.º 4 b)
  agricolaAprovadoAG : Bool
  compraPublica : Bool          -- n.º 4 c)

/-- Source: Portaria 238/2016 [anexo] art. 7 n.os 2, 3 e 4 (vigor 1900-01-01). Land and easements (n.º 1 b)): `none`
= ineligible; `some none` = no percentage cap (n.º 4, environmental conservation, exceptional); `some (some r)` =
cap r of total eligible expense (10 %, or 15 % in degraded / former industrial zones with buildings). -/
def tetoTerreno (t : Terreno7) : Option (Option Rate) :=
  if !(t.previsto && t.relacaoDireta && t.declaracaoAvaliador && t.semAjuda7Anos) then none
  else if t.conservacaoAmbiente && t.excecionalJustificadoAG && t.afetacaoDestino &&
      (!t.destinoAgricola || t.agricolaAprovadoAG) && t.compraPublica then some none
  else if t.zonaDegradadaComEdificios then some (some (pct 15))
  else some (some (pct 10))

/-- Eligible land expense under art. 7 n.ºs 2-4. -/
def terrenoElegivel (t : Terreno7) (custo despesaTotal : Cents) : Cents :=
  match tetoTerreno t with
  | none => 0
  | some none => custo
  | some (some r) => capAt custo despesaTotal r

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Subcontracting through intermediaries or
consultants paid a percentage of the financing or of the eligible expense is not admissible. -/
def subcontratacaoAdmissivel (viaIntermediario remuneracaoPercentual : Bool) : Bool :=
  !(viaIntermediario && remuneracaoPercentual)

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Second-hand equipment: eligible only if not
previously subsidised, priced at most at market value and below a similar new item, and technically fit. -/
def segundaMaoElegivel (semSubvencao : Bool) (preco valorMercado precoNovo : Cents) (adequado : Bool) : Bool :=
  semSubvencao && decide (preco ≤ valorMercado) && decide (preco < precoNovo) && adequado

structure Especie7 where
  previstaAviso : Bool
  apoioPublico : Cents
  despesaTotal : Cents      -- total eligible expense including the contributions in kind
  valorEspecie : Cents
  dentroCustosMercado : Bool  -- b)
  verificavel : Bool          -- c)
  terreno : Bool              -- d)
  avaliadoPerito : Bool

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 7 (vigor 1900-01-01). Contributions in kind: only if foreseen in
the aviso, public support ≤ total eligible expense net of the contributions (a), market cost (b), verifiable (c),
and land / buildings assessed by an expert and within "o limite estabelecido no n.º 2" (d, read literally: 10 %). -/
def especieElegivel (e : Especie7) : Bool :=
  e.previstaAviso && decide (e.apoioPublico ≤ e.despesaTotal - e.valorEspecie) && e.dentroCustosMercado &&
  e.verificavel && (!e.terreno || (e.avaliadoPerito && withinRate e.valorEspecie e.despesaTotal (pct 10)))

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 7 e) (vigor 1900-01-01). Value of unpaid work: time actually spent
times the hourly or daily rate of equivalent work. -/
def valorTrabalhoNaoRemunerado (tempo : Nat) (taxaUnitaria : Cents) : Cents := tempo * taxaUnitaria

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 8 (vigor 1900-01-01). Depreciation of buildings or equipment
directly linked to the operation: no subsidy for the purchase, accounting rules complied with, and only the
co-financing period. -/
def amortizacaoElegivel (semSubvencao conformeContabilidade soPeriodo : Bool) : Bool :=
  semSubvencao && conformeContabilidade && soPeriodo

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 9 (vigor 1900-01-01). Financial charges are not eligible for FEDER /
FC, except guarantee costs required by national or EU law, by the Commission decision on the PO, or by the AG. -/
def encargoFinanceiroElegivel (eGarantia exigidaLeiOuDecisaoOuAG : Bool) : Bool :=
  eGarantia && exigidaLeiOuDecisaoOuAG

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 10 (vigor 1900-01-01). Cash payments are ineligible, except where
cash is the most frequent means of payment, and then only for unit amounts below 250 euros. -/
def numerarioElegivel (meioMaisFrequente : Bool) (valor : Cents) : Bool :=
  meioMaisFrequente && decide (valor < 25000)

theorem numerario_250_excluido : numerarioElegivel true 25000 = false := by decide

/-- Source: Portaria 238/2016 [anexo] art. 7 n.º 11 (vigor 1900-01-01). Also ineligible: operation, maintenance or
repair of the infrastructures (a), and reconversions changing the use of infrastructures co-financed less than
10 years before (b). -/
def naoElegivel7_11 (funcionamento reconversaoAlteraUso : Bool) (cofinanciamento intervencao : Date) : Bool :=
  funcionamento || (reconversaoAlteraUso && decide (intervencao < addMonths cofinanciamento 120))

/-- Raising the rate never lowers the capped amount (non-negative base). -/
theorem capAt_mono (a b : Cents) (r1 r2 : Rate) (hb : 0 ≤ b) (hr : r1 ≤ r2) :
    capAt a b r1 ≤ capAt a b r2 := by
  unfold Cents Rate at *
  have hm : b * r1 ≤ b * r2 := Int.mul_le_mul_of_nonneg_left hr hb
  have hd : b * r1 / 100000 ≤ b * r2 / 100000 := Int.ediv_le_ediv (by decide) hm
  unfold capAt withinRate
  by_cases h1 : a * 100000 ≤ b * r1 <;> by_cases h2 : a * 100000 ≤ b * r2 <;> simp [h1, h2]
  all_goals
    have := Int.ediv_mul_le (b * r1) (show (100000 : Int) ≠ 0 by decide)
    omega

/-- The land cap is monotone in the cases: degraded zones never get less than the general case. -/
theorem terreno_degradada_mais_favoravel (t : Terreno7) (custo total : Cents) (htot : 0 ≤ total)
    (h : t.zonaDegradadaComEdificios = true) :
    terrenoElegivel { t with zonaDegradadaComEdificios := false } custo total ≤ terrenoElegivel t custo total := by
  obtain ⟨p, r, d, s, z, c, e, a, g, ga, cp⟩ := t
  simp only at h; subst h
  unfold terrenoElegivel tetoTerreno
  by_cases A : (p && r && d && s) = true <;>
    by_cases B : (c && e && a && (!g || ga) && cp) = true <;> simp only [A, B] <;> simp
  exact capAt_mono custo total (pct 10) (pct 15) htot (by decide)

/-- Literal reading of n.º 7 d): in a degraded zone, land bought may reach 15 % but land contributed in kind is
capped at 10 %. -/
theorem especie_terreno_leituras_diferem :
    terrenoElegivel ⟨true, true, true, true, true, false, false, false, false, false, false⟩ 1500 10000 = 1500 ∧
    especieElegivel ⟨true, 0, 10000, 1500, true, true, true, true⟩ = false := by decide

/-! ## Art. 8 — general maximum rates -/

inductive Fundo | coesao | feder
  deriving DecidableEq, Repr

inductive PO | norte | centro | alentejo | lisboa | algarve | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 8 n.os 1 e 2 (vigor 1900-01-01). Maximum co-financing rate: FC 85 %;
FEDER 85 % (Norte, Centro, Alentejo), 50 % (Lisboa), 80 % (Algarve); a section-specific rate replaces it. -/
def taxaMax8 (f : Fundo) (po : PO) (taxaSecao : Option Rate) : Option Rate :=
  match taxaSecao with
  | some r => some r
  | none =>
    match f, po with
    | .coesao, _ => some (pct 85)
    | .feder, .norte | .feder, .centro | .feder, .alentejo => some (pct 85)
    | .feder, .lisboa => some (pct 50)
    | .feder, .algarve => some (pct 80)
    | .feder, .outro => none

/-- Source: Portaria 238/2016 [anexo] art. 8 n.os 3 e 4 (vigor 1900-01-01). In justified cases a CIC Portugal 2020
deliberation, which must also set the compensation mode, may raise any rate of the diploma by up to 10 pp. -/
def taxaMajorada (base : Rate) (deliberacaoCIC prevCompensacao : Bool) : Rate :=
  if deliberacaoCIC && prevCompensacao then base + pct 10 else base

/-! ## Art. 12 — beneficiary obligations (deadlines) -/

/-- Source: Portaria 238/2016 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Conclusion date: all works finished and
delivered, functionality proven, and the whole expense paid — the latest of the three. -/
def dataConclusao (entregue funcionalidade pagoIntegral : Date) : Date :=
  maxDate (maxDate entregue funcionalidade) pagoIntegral

/-- Source: Portaria 238/2016 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). Start of execution within at most 180 days
after signing the termo de aceitação. -/
def prazoInicio (termo : Date) : Date := Date.addDays termo 180

def inicioTempestivo (termo : Date) (inicio : Option Date) (hoje : Date) : Bool :=
  match inicio with
  | some i => decide (i ≤ prazoInicio termo)
  | none => decide (hoje ≤ prazoInicio termo)

/-- Source: Portaria 238/2016 [anexo] art. 12 n.º 1 i) (vigor 1900-01-01). Final balance payment claim, final report,
provisional acceptance / final accounts and accounting extracts within 3 months of the conclusion date. -/
def prazoDocumentosFinais (conclusao : Date) : Date := addMonths conclusao 3

/-- Source: Portaria 238/2016 [anexo] art. 12 n.º 1 g) e h) e n.º 3 (vigor 1900-01-01). Cadastro of the plot(s) due by
the conclusion date, only for operations on plots with territorial incidence and once the cadastro-reform diploma is
in force; annual energy communication to DGEG only for energy-efficiency / renewables projects. -/
def prazoCadastro (sobrePredios incidenciaTerritorial reformaCadastroEmVigor : Bool) (conclusao : Date) :
    Option Date :=
  if sobrePredios && incidenciaTerritorial && reformaCadastroEmVigor then some conclusao else none

def deveComunicarDGEG (eficienciaOuRenovaveis : Bool) : Bool := eficienciaOuRenovaveis

/-! ## Art. 13 — reduction or revocation -/

structure Revog13 where
  fundamentoDL : Bool          -- n.º 3: grounds of DL 159/2014 art. 23 n.º 3 (input)
  falhaRegistoContabilistico : Bool  -- n.º 3 a)
  termo : Date                 -- n.º 3 b)
  inicio : Option Date
  motivoJustificadoAceite : Bool
  usoNaoAutorizado : Bool      -- n.º 3 c) other use, lease, sale, encumbrance
  autorizadoAG : Bool

/-- Source: Portaria 238/2016 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Revocation grounds: those of the DL, missing
accounting records (a), no start within 180 days of the termo unless a justification was accepted by the AG (b),
unauthorised use, lease, sale or encumbrance of the co-financed assets (c). -/
def fundamentoRevogacao (r : Revog13) (hoje : Date) : Bool :=
  r.fundamentoDL || r.falhaRegistoContabilistico ||
  (!inicioTempestivo r.termo r.inicio hoje && !r.motivoJustificadoAceite) ||
  (r.usoNaoAutorizado && !r.autorizadoAG)

/-- Source: Portaria 238/2016 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Revocation entails resolution of the termo
and restitution of the support received. -/
def restituicao (revogado : Bool) (recebido : Cents) : Cents := if revogado then recebido else 0

/-- The 13 n.º 3 b) ground is exactly the breach of 12 n.º 1 a) without an accepted justification. -/
theorem revogacao_13_3b_iff_12_1a (r : Revog13) (hoje : Date)
    (h0 : r.fundamentoDL = false) (h1 : r.falhaRegistoContabilistico = false) (h2 : r.usoNaoAutorizado = false) :
    fundamentoRevogacao r hoje = (!inicioTempestivo r.termo r.inicio hoje && !r.motivoJustificadoAceite) := by
  simp [fundamentoRevogacao, h0, h1, h2]

/-! ## Art. 15 — typologies (renewables) -/

inductive Tec15 | barragem | solarPV | solarCPV | solarCSP | eolicoConvencional | bombagem | outra
  deriving DecidableEq, Repr

inductive Tipo15 | pilotoProducao | producaoNaoDisseminada | pilotoArmazenamento | prospecao | ram
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 15 (vigor 1900-01-01). a) production pilots: no pumped storage, TRL ≥ 9;
b) tested, not yet disseminated technologies, excluding dams, current PV / CPV / CSP and conventional wind;
c) storage pilots: no pumped storage, TRL ≥ 8; d) prospecting and studies; e) only in the RAM. -/
def tipologia15 (t : Tipo15) (tec : Tec15) (trl : Nat) (testada naoDisseminada naRAM : Bool) : Bool :=
  match t with
  | .pilotoProducao => tec != .bombagem && decide (9 ≤ trl)
  | .producaoNaoDisseminada =>
      testada && naoDisseminada &&
      !(tec == .barragem || tec == .solarPV || tec == .solarCPV || tec == .solarCSP || tec == .eolicoConvencional)
  | .pilotoArmazenamento => tec != .bombagem && decide (8 ≤ trl)
  | .prospecao => true
  | .ram => naRAM

theorem trl8_so_armazenamento :
    tipologia15 .pilotoArmazenamento .outra 8 false false false = true ∧
    tipologia15 .pilotoProducao .outra 8 false false false = false := by decide

/-- Source: Portaria 238/2016 [anexo] art. 20 (vigor 1900-01-01). Maximum rate 65 %, except studies and the Calheta
dam / extension of the Calheta hydro scheme (art. 15 e)), at 85 %. -/
def taxa20 (estudo calheta : Bool) : Rate := if estudo || calheta then pct 85 else pct 65

/-! ## Self-consumption caps and expense exclusions (sections 2-6) -/

/-- Renewable self-consumption investment `re` within `p` % of the total `total`. -/
def capIncl (p : Int) (re total : Cents) : Bool := withinRate re total (pct p)
/-- Same, with the base excluding the renewable investment itself. -/
def capExcl (p : Int) (re total : Cents) : Bool := withinRate re (total - re) (pct p)

inductive Despesa
  | producaoParaVenda | realojamento | pinturaSemIsolamento | reforcoEstrutural | redesEdificio | reparacoes
  | auditoriaObrigatoria | auditoriaIrrelevante | fracaoJaApoiada | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). Renewable self-consumption limited to
20 % of total investment not counting the renewable investment. -/
def autoconsumo25 (re total : Cents) : Bool := capExcl 20 re total

/-- Source: Portaria 238/2016 [anexo] art. 25 n.º 1 a), d), e), f) (vigor 1900-01-01). Vehicles: only the extra cost
over a similar petrol / diesel / LPG vehicle; studies, plans and audits only if the efficiency operations are carried
out, not mandatory audits, capped at 5 % of eligible investment; renewables only in integrated, mainly-efficiency
solutions. -/
def veiculoElegivel25 (custo custoReferencia : Cents) : Cents := max 0 (custo - custoReferencia)

def estudos25 (custo investimentoElegivel : Cents) (concretizado obrigatoriaPorLei : Bool) : Cents :=
  if concretizado && !obrigatoriaPorLei then capAt custo investimentoElegivel (pct 5) else 0

def renovaveis25Admitidas (solucaoIntegradaEE : Bool) : Bool := solucaoIntegradaEE

/-- Source: Portaria 238/2016 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Ineligible: production for sale, relocation,
works unrelated to energy performance (painting except on insulated surfaces, structural reinforcement, building
networks, small repairs). -/
def naoElegivel25 : Despesa → Bool
  | .producaoParaVenda | .realojamento | .pinturaSemIsolamento | .reforcoEstrutural | .redesEdificio
  | .reparacoes => true
  | _ => false

/-- Source: Portaria 238/2016 [anexo] art. 27 (vigor 1900-01-01). Maximum rates: POR Norte / Centro / Alentejo /
Algarve 70 %, Lisboa 50 %; ESE as efficiency vehicles 45 %. -/
def taxa27 (po : PO) (ese : Bool) : Option Rate :=
  if ese then some (pct 45) else
  match po with
  | .norte | .centro | .alentejo | .algarve => some (pct 70)
  | .lisboa => some (pct 50)
  | .outro => none

/-- Source: Portaria 238/2016 [anexo] art. 32 (vigor 1900-01-01). Self-consumption ≤ 30 % of total eligible
investment; audits / studies eligible only if the ex-ante measures raise the energy certificate by at least two
classes; mandatory or irrelevant audits and works unrelated to energy performance are ineligible. -/
def autoconsumo32 (re total : Cents) : Bool := capIncl 30 re total

def auditoriaElegivel32 (classeAntes classeDepois : Nat) (d : Despesa) : Bool :=
  decide (classeAntes + 2 ≤ classeDepois) && d != .auditoriaObrigatoria && d != .auditoriaIrrelevante

def naoElegivel32 : Despesa → Bool
  | .auditoriaObrigatoria | .auditoriaIrrelevante | .pinturaSemIsolamento | .reforcoEstrutural | .redesEdificio
  | .reparacoes => true
  | _ => false

/-! ## Arts. 33 / 40 — form of support -/

inductive Forma | reembolsavel | reembolsavel100 | instrumentoFinanceiro | naoReembolsavel
  deriving DecidableEq, Repr

/-- Annual repayment `pago` satisfies the 70 %-of-net-savings floor, or clears the balance. -/
def amortizacaoOk (pago poupancaLiquida saldo : Cents) : Bool :=
  decide (pago * 100 ≥ poupancaLiquida * 70) || decide (pago ≥ saldo)

/-- Source: Portaria 238/2016 [anexo] art. 33 (vigor 1900-01-01). Interest-free reimbursable grant repaid yearly by at
least 70 % of net annual energy savings (n.ºs 1-2; early repayment allowed, n.º 3); ESE: financial instrument, 100 %
reimbursable regardless of savings (n.º 4); typologies of art. 29 c) / d): non-reimbursable (n.º 5). -/
def forma33 (ese tipologia29cd : Bool) : Forma :=
  if ese then .instrumentoFinanceiro else if tipologia29cd then .naoReembolsavel else .reembolsavel

def amortizacao33Ok (f : Forma) (pago poupancaLiquida saldo : Cents) : Bool :=
  match f with
  | .reembolsavel => amortizacaoOk pago poupancaLiquida saldo
  | _ => true

/-- Source: Portaria 238/2016 [anexo] art. 34 (vigor 1900-01-01). Maximum rate 95 %; ESE as efficiency vehicles 50 %. -/
def taxa34 (ese : Bool) : Rate := if ese then pct 50 else pct 95

/-- With art. 8 n.º 3, the art. 34 rate can be literally raised to 105 %. -/
theorem majoracao_ultrapassa_100 : taxaMajorada (taxa34 false) true true = pct 105 := by decide

/-- With no net savings the 70 % floor demands nothing. -/
theorem amortizacao_sem_poupanca (s saldo : Cents) (h : s ≤ 0) : amortizacaoOk 0 s saldo = true := by
  unfold Cents at *
  have h70 : s * 70 ≤ 0 := Int.mul_nonpos_of_nonpos_of_nonneg h (by decide)
  simp [amortizacaoOk, h70]

/-! ## Arts. 37 - 41 — Administração Local -/

inductive Entidade37 | autarquia | associacaoAutarquias | empresaLocal | gestoraIF | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 37 (vigor 1900-01-01). Beneficiaries: local authorities and their
associations; local-sector companies 100 % held by public entities; managers of financial instruments for ESE,
except in the POR Algarve. -/
def beneficiario37 (e : Entidade37) (participacaoPublicaPct : Nat) (po : PO) : Bool :=
  match e with
  | .autarquia | .associacaoAutarquias => true
  | .empresaLocal => participacaoPublicaPct == 100
  | .gestoraIF => po != .algarve
  | .outra => false

/-- Source: Portaria 238/2016 [anexo] art. 39 (vigor 1900-01-01). Self-consumption ≤ 30 % of total eligible
investment not counting the renewable investment; audits only with a rise of at least two certificate classes;
ineligible: relocation, works unrelated to energy performance, mandatory or irrelevant audits. -/
def autoconsumo39 (re total : Cents) : Bool := capExcl 30 re total

def auditoriaElegivel39 (classeAntes classeDepois : Nat) (d : Despesa) : Bool :=
  decide (classeAntes + 2 ≤ classeDepois) && d != .auditoriaObrigatoria && d != .auditoriaIrrelevante

def naoElegivel39 : Despesa → Bool
  | .realojamento | .pinturaSemIsolamento | .reforcoEstrutural | .redesEdificio | .reparacoes
  | .auditoriaObrigatoria | .auditoriaIrrelevante => true
  | _ => false

/-- Source: Portaria 238/2016 [anexo] art. 40 (vigor 1900-01-01). Interest-free reimbursable grant, yearly repayment
≥ 70 % of net savings (early repayment allowed); ESE: 100 % reimbursable regardless of savings; typology of art. 36
d): non-reimbursable. -/
def forma40 (ese tipologia36d : Bool) : Forma :=
  if ese then .reembolsavel100 else if tipologia36d then .naoReembolsavel else .reembolsavel

def amortizacao40Ok (f : Forma) (pago poupancaLiquida saldo : Cents) : Bool :=
  match f with
  | .reembolsavel => amortizacaoOk pago poupancaLiquida saldo
  | _ => true

/-- Source: Portaria 238/2016 [anexo] art. 41 (vigor 1900-01-01). Maximum rates: POR Norte / Centro / Alentejo 95 %,
Lisboa 50 %, Algarve 80 %; ESE in Public Administration 50 %. -/
def taxa41 (po : PO) (ese : Bool) : Option Rate :=
  if ese then some (pct 50) else
  match po with
  | .norte | .centro | .alentejo => some (pct 95)
  | .lisboa => some (pct 50)
  | .algarve => some (pct 80)
  | .outro => none

/-- Local administration rates are never below the companies' rates of art. 27 (non-ESE). -/
theorem taxa41_ge_taxa27 (po : PO) (r27 r41 : Rate) (h27 : taxa27 po false = some r27)
    (h41 : taxa41 po false = some r41) : r27 ≤ r41 := by
  cases po <;> simp [taxa27, taxa41, pct] at h27 h41 <;> subst h27 <;> subst h41 <;> decide

/-! ## Arts. 46 / 51 -/

/-- Source: Portaria 238/2016 [anexo] art. 46 (vigor 1900-01-01). Housing: self-consumption ≤ 30 % of total eligible
investment; ineligible: units already EU-supported, relocation, mandatory or irrelevant audits, works unrelated to
energy performance. -/
def autoconsumo46 (re total : Cents) : Bool := capIncl 30 re total

def naoElegivel46 : Despesa → Bool
  | .fracaoJaApoiada | .realojamento | .auditoriaObrigatoria | .auditoriaIrrelevante | .pinturaSemIsolamento
  | .reforcoEstrutural | .redesEdificio | .reparacoes => true
  | _ => false

/-- Source: Portaria 238/2016 [anexo] art. 51 (vigor 1900-01-01). Self-consumption ≤ 30 % of total eligible
investment not counting the production investment itself; ineligible: units already EU-supported and works
unrelated to energy performance. -/
def autoconsumo51 (re total : Cents) : Bool := capExcl 30 re total

def naoElegivel51 : Despesa → Bool
  | .fracaoJaApoiada | .pinturaSemIsolamento | .reforcoEstrutural | .redesEdificio | .reparacoes => true
  | _ => false

/-- The two bases differ: 250 of renewables in a 1000 total passes art. 32 / 46 (30 % of total) but fails art. 39 /
51 (30 % of the rest, 225). -/
theorem autoconsumo_bases_diferem :
    autoconsumo32 250 1000 = true ∧ autoconsumo46 250 1000 = true ∧
    autoconsumo39 250 1000 = false ∧ autoconsumo51 250 1000 = false := by decide

/-- The excluding base is the same as a cap of p/(100+p) of the total. -/
theorem autoconsumo_excl_equiv (p re total : Int) :
    capExcl p re total = decide (re * (100 + p) * 1000 ≤ total * (p * 1000)) := by
  simp only [capExcl, withinRate, pct]
  have e1 : (total - re) * (p * 1000) = total * (p * 1000) - re * (p * 1000) := Int.sub_mul _ _ _
  have e2 : re * (100 + p) * 1000 = re * 100000 + re * (p * 1000) := by
    rw [Int.mul_add, Int.add_mul, Int.mul_assoc re p 1000]; omega
  simp only [e1, e2]
  generalize re * (p * 1000) = R
  generalize total * (p * 1000) = T
  by_cases hc : re * 100000 ≤ T - R <;> by_cases hd : re * 100000 + R ≤ T <;> simp [hc, hd] <;> omega

/-! ## Art. 58 -/

/-- Source: Portaria 238/2016 [anexo] art. 58 (vigor 1900-01-01). Reimbursable grants; the savings and benefits are
recovered over at least half the useful life, and the recovery is at least 50 % of the EU support. -/
def mecanismo58Ok (vidaUtilAnos periodoAnos : Nat) (recuperado apoioComunitario : Cents) : Bool :=
  decide (vidaUtilAnos ≤ 2 * periodoAnos) && decide (apoioComunitario ≤ 2 * recuperado)

end Law.Acts.Portaria_238_2016.P013
