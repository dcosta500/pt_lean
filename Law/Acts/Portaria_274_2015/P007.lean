import Law.Common

/-!
# Portaria 274/2015 (PDR 2020, ação 8.1 «Silvicultura sustentável»), batch 007

## Articles formalized
* Art. 3 (definições): the numeric thresholds of «área agrupada» (100 ha, two holders or an OIC), «bosquetes»
  (6 trees > 5 m, cover >= 10 %), «povoamento florestal» (cover >= 10 %, height > 5 m, 0,50 ha, width >= 20 m),
  «povoamento em subprodução» (< 50 %), «sistema agroflorestal» (densities), «intervenções com escala territorial
  relevante» (750 ha), «entidade gestora de área agrupada» (10 years).
* Art. 5 (cumulação): ceilings of 4/4/2 million euros, proportional reduction, the progressive 10/20 p.p. cut for
  individual/collective forest producers (n.ºs 3, 4) and the single-beneficiary rule (50 % of capital, n.º 5).
* Art. 7, 13 (tipologias e prémios), art. 9, 15 (eligibility, chapters II and III), art. 20 (typologies of territorial
  scale), art. 22, 23, 29 (eligibility, chapters IV and V).
* Art. 33 (obrigações: lock-in periods, document retention, start of execution), art. 37 (deadlines and site visits),
  art. 39 (termo de aceitação), art. 40 (execution deadlines), art. 41 (payment requests), art. 47 (reductions),
  art. 49 (entry into force).

## Modelling choices and readings
* Areas are natural numbers of m² (1 ha = 10 000 m²), heights in cm, widths in m, money in `Cents`, percentages
  in milli-percent (`Rate`). Percentage comparisons are exact (cross-multiplied).
* Judgments («coerência técnica», «características edafoclimáticas ... justifiquem», «casos excecionais e devidamente
  justificados», authority decisions) are `Bool` inputs. Amounts of annexes I, V, VI, IX, XIV are not in this batch and
  are parameters.
* Contiguity (art. 3 n.º 2, art. 9/15/22/23/29 n.º 4): fuel-management strips do not break contiguity; the caller
  computes `areaContigua` accordingly.
* Art. 5 n.º 3/4: read together, the cut is progressive by bracket (0 p.p. up to 250 000 €, 10 p.p. on the part up to
  500 000 €, 20 p.p. above); `apoioProgressivo` gives the aid, whose ratio to the investment is the weighted average
  level of n.º 4. The literal n.º 3 alone (flat cut on the whole amount) is `apoioPlano`; the two readings differ
  (`leituras_n3_n4_diferem`): only the progressive one has no cliff at 250 000 €. n.º 2 «reduzido proporcionalmente»
  is applied to each cumulated component as `parcela * limite / total` (floored; no rounding is stated).
* Art. 7 n.º 3 (class of the income-loss premium, adjusted yearly) is the input `ativouDPB` per year.
* Art. 20 a) «há mais de três anos» is measured at the application date (no reference date is stated).
* Art. 22 c) / 23 b): the exclusion of fast-growing species (rotations < 20 years), Christmas trees and energy trees is
  read as applying to every species used, PROF species included.
* Art. 22/23/29 n.º 3 b): in «a situação prevista no número anterior» (PGF delivered or consonance analysis requested),
  the approved PGF must be delivered by the date of the last payment request.
* Art. 29 n.º 5: «dentro da RNAP e Rede Natura 2000» is read as inside either network (40 %); otherwise 20 %.
* Art. 33 g), h): periods are 5 years, or 3 for SME investments, from the final payment; the lock-in ends on the
  anniversary date. k): retention until the later of 3 years after closure and any longer national/state-aid period.
* Art. 37/39: «dias úteis» are naturals counted by the caller from the stated trigger.
* Art. 41 n.º 10 appears twice in the DB (one text, one «(Revogado.)»); `n10Aplica` takes as input whether n.º 10 is
  in force, and n.º 12 matters only through it.
* Art. 47 n.º 5: the 25 % reduction is applied to the payments after removing the associated majoração
  («incluindo a perda de majoração»).
* Art. 49: «12 dias após a sua publicação» counts from the day after publication (2015-09-08), giving 2015-09-20.

## Findings
None. Notes: art. 3 n.º 1 e)/f) and j)/k) are duplicated in the DB text, v) is a placeholder, and j) refers to
n.ºs 3 and 4, which are revoked (k) refers to the next article instead); art. 9/15/22/23/29 n.º 4 repeat art. 3 n.º 2.
Art. 7 n.º 4 excludes public owners only from the premia of chapter II; the chapter III maintenance premium (art. 13
n.º 2) has no such exclusion (`premio13_sem_exclusao_publica`). Art. 22/23 n.º 2 repeats the «comprovativo da
entrega» option already in n.º 1 e)/d). Art. 23 has no minimum area or cost (the 750 ha of art. 3 replaces them).

## Left out
Definitions without a decidable element (c, d, g, h, i, l, m, p–t, w); art. 5 apportionment across operations other
than by proportion; art. 33 n.º 1 a)–f), i), j), l)–n) as flags only; art. 47 n.ºs 1, 2, 6 (point to EU regulations,
DL 159/2014 and annex XIV).
-/

namespace Law.Acts.Portaria_274_2015.P007

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `n` months before `d` (same clamping). -/
def subMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) - n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def leD (a b : Date) : Bool := decide (a ≤ b)
def ltD (a b : Date) : Bool := decide (a < b)

/-- `a >= r % of b`, exact. -/
def geqPct (a b : Int) (r : Rate) : Bool := decide (a * 100000 ≥ b * r)

/-- One hectare in m². -/
def ha : Nat := 10000

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 a) (vigor 2019-07-20). «Área agrupada»: forest land under single
management, at least 100 ha, owned by a forestry OIC or by at least two distinct holders. -/
def areaAgrupada (area : Nat) (gestaoUnica oicFlorestal : Bool) (nDetentores : Nat) : Bool :=
  gestaoUnica && decide (area ≥ 100 * ha) && (oicFlorestal || decide (nDetentores ≥ 2))

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 b) (vigor 2019-07-20). «Bosquetes»: at least six trees taller than
5 m (500 cm) with cover >= 10 %, or trees able to reach those thresholds in situ, inside land of another use. -/
def bosquete (nArvores : Nat) (alturaCm : Nat) (coberto : Rate) (capazesLimiares inseridoOutraOcupacao : Bool) :
    Bool :=
  inseridoOutraOcupacao &&
    ((decide (nArvores ≥ 6) && decide (alturaCm > 500) && decide (coberto ≥ 10000)) || capazesLimiares)

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 n) (vigor 2019-07-20). «Povoamento florestal»: cover >= 10 %,
height > 5 m at maturity, area >= 0,50 ha and mean width >= 20 m. -/
def povoamentoFlorestal (coberto : Rate) (alturaMaturidadeCm area larguraMediaM : Nat) : Bool :=
  decide (coberto ≥ 10000) && decide (alturaMaturidadeCm > 500) && decide (area ≥ ha / 2)
    && decide (larguraMediaM ≥ 20)

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 o) (vigor 2019-07-20). «Povoamento em subprodução»: production
below 50 % of the estimated production for the site, age and phase. -/
def subproducao (producao estimada : Int) : Bool := decide (producao * 100 < estimada * 50)

/-- Species group for the minimum density of art. 3 n.º 1 u). -/
inductive GrupoAgroflorestal
  | folhosasOuPinheiroManso  -- pure or mixed stands of broadleaves and stone pine
  | restantes
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 u) (vigor 2019-07-20). «Sistema agroflorestal»: agriculture
combined with woody species, at most 250 trees or 500 shrubs per ha, and at least 80 trees per ha (broadleaves / stone
pine) or 150 trees or shrubs per ha (other species). -/
def sistemaAgroflorestal (g : GrupoAgroflorestal) (arvoresHa arbustosHa : Nat) : Bool :=
  decide (arvoresHa ≤ 250) && decide (arbustosHa ≤ 500) &&
    match g with
    | .folhosasOuPinheiroManso => decide (arvoresHa ≥ 80)
    | .restantes => decide (arvoresHa + arbustosHa ≥ 150)

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 k) (vigor 2019-07-20). «Intervenções com escala territorial
relevante»: covering at least 750 ha. -/
def escalaTerritorialRelevante (area : Nat) : Bool := decide (area ≥ 750 * ha)

/-- Source: Portaria 274/2015 [decreto] art. 3 n.º 1 x) (vigor 2019-07-20). «Entidade gestora de área agrupada»: a
legal person or forestry OIC managing the grouped area for at least ten years. -/
def entidadeGestoraAreaAgrupada (pessoaColetivaOuOIC : Bool) (anosGestao : Nat) : Bool :=
  pessoaColetivaOuOIC && decide (anosGestao ≥ 10)

/-- The stone-pine/broadleaf band [80, 250] trees/ha contains the 150 floor of the other species: a density of 100
trees/ha qualifies only for the first group. -/
theorem agroflorestal_100 :
    sistemaAgroflorestal .folhosasOuPinheiroManso 100 0 = true ∧
    sistemaAgroflorestal .restantes 100 0 = false := by decide

/-! ## Art. 5 — cumulation -/

/-- Scope of the ceiling in art. 5 n.º 1. -/
inductive Ambito5
  | zifOuBaldio                 -- a) per ZIF or per baldio
  | ecgfOuPublicaMataPerimetro  -- b) ECGF / public collective, per national forest or ICNF perimeter
  | restantes                   -- c)
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 1 (vigor 2023-06-08). Ceiling of cumulated eligible investment:
4 million euros (a, b) or 2 million euros (c). -/
def limite5 : Ambito5 → Cents
  | .zifOuBaldio => 400000000
  | .ecgfOuPublicaMataPerimetro => 400000000
  | .restantes => 200000000

/-- A component of cumulated support under action 8.1: the operation (8.1.x) and its eligible investment. -/
structure Componente where
  operacao : Nat   -- x in 8.1.x
  investimento : Cents

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 1 (vigor 2023-06-08). Cumulated eligible investment, not counting
operation 8.1.4. -/
def cumulado (cs : List Componente) : Cents :=
  (cs.filter (fun c => c.operacao != 4)).foldl (fun s c => s + c.investimento) 0

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 2 (vigor 2023-06-08). When the cumulated amount exceeds the
ceiling, each component is reduced proportionally (floored). -/
def reduzido (amb : Ambito5) (cs : List Componente) (c : Componente) : Cents :=
  let t := cumulado cs
  if c.operacao = 4 then c.investimento
  else if t > limite5 amb then c.investimento * limite5 amb / t else c.investimento

/-- 250 000 € and 500 000 €. -/
def escalao1 : Cents := 25000000
def escalao2 : Cents := 50000000

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 3, n.º 4 (vigor 2023-06-08). Aid (units of 10^-5 cent) for forest
producers/owners: the support level `base` on the first 250 000 €, `base` - 10 p.p. on the part up to 500 000 €,
`base` - 20 p.p. above; the ratio to the investment is the weighted average level of n.º 4. -/
def apoioProgressivo (base : Rate) (inv : Cents) : Int :=
  let a := max 0 (min inv escalao1)
  let b := max 0 (min inv escalao2 - escalao1)
  let c := max 0 (inv - escalao2)
  a * base + b * (base - 10000) + c * (base - 20000)

/-- Literal reading of n.º 3 alone: the cut applies to the whole investment once its bracket is reached. -/
def apoioPlano (base : Rate) (inv : Cents) : Int :=
  if inv ≤ escalao1 then inv * base
  else if inv ≤ escalao2 then inv * (base - 10000)
  else inv * (base - 20000)

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 3 (vigor 2023-06-08). The cut applies only to forest
producers/owners (individual or collective); other beneficiaries keep the full level. -/
def apoio5 (produtorFlorestal : Bool) (base : Rate) (inv : Cents) : Int :=
  if produtorFlorestal then apoioProgressivo base inv else inv * base

theorem apoioProgressivo_eq (base : Rate) (inv : Cents) (h : 0 ≤ inv) :
    apoioProgressivo base inv =
      inv * base - (max 0 (min inv escalao2 - escalao1) * 10000 + max 0 (inv - escalao2) * 20000) := by
  unfold Cents Rate at *
  unfold apoioProgressivo
  have hs : max 0 (min inv escalao1) + max 0 (min inv escalao2 - escalao1) + max 0 (inv - escalao2) = inv := by
    unfold escalao1 escalao2; omega
  generalize max 0 (min inv escalao1) = a at hs ⊢
  generalize max 0 (min inv escalao2 - escalao1) = b at hs ⊢
  generalize max 0 (inv - escalao2) = c at hs ⊢
  subst hs
  simp only [Int.mul_sub, Int.add_mul]
  omega

/-- The progressive cut never gives more than the uncut level. -/
theorem apoioProgressivo_le (base : Rate) (inv : Cents) (h : 0 ≤ inv) :
    apoioProgressivo base inv ≤ inv * base := by
  rw [apoioProgressivo_eq base inv h]
  unfold Cents Rate at *
  omega

/-- With a support level of at least 20 %, more eligible investment never yields less aid (no cliff). -/
theorem apoioProgressivo_mono (base : Rate) (hb : 20000 ≤ base) (i j : Cents) (hi : 0 ≤ i) (hij : i ≤ j) :
    apoioProgressivo base i ≤ apoioProgressivo base j := by
  unfold Cents Rate at *
  rw [apoioProgressivo_eq base i hi, apoioProgressivo_eq base j (Int.le_trans hi hij)]
  have : (j - i) * 20000 ≤ (j - i) * base := Int.mul_le_mul_of_nonneg_left hb (by omega)
  simp only [Int.sub_mul] at this
  unfold escalao1 escalao2
  omega

/-- The two readings of n.º 3/4 differ: at a 50 % level, under the flat reading one more cent above 250 000 € loses
25 000 € of aid; the progressive reading (n.º 4) loses nothing. -/
theorem leituras_n3_n4_diferem :
    apoioPlano 50000 (escalao1 + 1) < apoioPlano 50000 escalao1 ∧
    apoioProgressivo 50000 escalao1 ≤ apoioProgressivo 50000 (escalao1 + 1) := by decide

/-- Capital links relevant for art. 5 n.º 5 (percentages in milli-percent, direct or indirect). -/
structure Ligacao where
  aDetemB : Rate
  bDetemA : Rate
  /-- share of A and of B held by the same group of persons -/
  mesmoSubstratoEmA : Rate
  mesmoSubstratoEmB : Rate

/-- Source: Portaria 274/2015 [decreto] art. 5 n.º 5 (vigor 2023-06-08). Two applicants count as one beneficiary when
one holds, or is held by, the other in at least 50 % of the capital, or both are held at least 50 % by the same
persons (even if those persons are not applicants). -/
def umSoBeneficiario (l : Ligacao) : Bool :=
  decide (l.aDetemB ≥ 50000) || decide (l.bDetemA ≥ 50000) ||
    (decide (l.mesmoSubstratoEmA ≥ 50000) && decide (l.mesmoSubstratoEmB ≥ 50000))

/-! ## Art. 7 and 13 — typologies and premia -/

inductive Tipologia7 | instalacaoAgricola | instalacaoNaoAgricola | imateriais
  deriving DecidableEq, Repr

inductive Premio7 | manutencao | perdaRendimento
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2015 [decreto] art. 7 n.º 2, n.º 4 (vigor 2019-07-20). Premium `p` is due in year `ano`
(1-based from installation) of an operation of typology `t` when: the operation installs stands, the year is within
the 10-year period, the income-loss premium only for agricultural land, and the land is not owned by central/local
public administration or state/local public enterprises. -/
def premio7Devido (p : Premio7) (t : Tipologia7) (ano : Nat) (titularPublico : Bool) : Bool :=
  !titularPublico && decide (1 ≤ ano) && decide (ano ≤ 10) &&
    match p with
    | .manutencao => t != .imateriais
    | .perdaRendimento => t == .instalacaoAgricola

/-- Source: Portaria 274/2015 [decreto] art. 7 n.º 3 (vigor 2019-07-20). Amount of the income-loss premium in a year:
the annex I value for the class (with or without base payment) given by the activation of base-payment entitlements
in that year. -/
def premioPerdaAno (valorAnexo : Bool → Cents) (ativouDPB : Bool) : Cents := valorAnexo ativouDPB

inductive Tipologia13 | silvopastoril | pomarNogueiraCastanheiro | bosquetesCortinas | imateriais
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2015 [decreto] art. 13 n.º 1, n.º 2 (vigor 2019-07-20). The maintenance premium of chapter III
is due for five years for an installed agroforestry system (not for immaterial investments). -/
def premio13Devido (t : Tipologia13) (ano : Nat) : Bool :=
  t != .imateriais && decide (1 ≤ ano) && decide (ano ≤ 5)

/-- Art. 7 n.º 4 excludes public owners from the chapter II premia only; the chapter III premium has no such
exclusion and lasts half as long. -/
theorem premio13_sem_exclusao_publica :
    premio7Devido .manutencao .instalacaoNaoAgricola 3 true = false ∧ premio13Devido .silvopastoril 3 = true ∧
    premio7Devido .manutencao .instalacaoNaoAgricola 7 false = true ∧ premio13Devido .silvopastoril 7 = false := by
  decide

/-! ## Common eligibility conditions (art. 9, 15, 22, 23, 29) -/

inductive EstadoPGF | aprovado | entregue | consonanciaRequerida | nenhum
  deriving DecidableEq, Repr

/-- Facts shared by the eligibility articles. -/
structure Op where
  areaContigua : Nat           -- m², fuel strips not breaking contiguity
  custoElegivel : Cents        -- as established in the analysis
  especiesPROF : Bool          -- all species used are in the PROF
  outrasJustificadas : Bool    -- other species justified by local edaphoclimatic conditions
  /-- species excluded by art. 22 c)/23 b): rotation (years) when fast-growing, Christmas trees, energy trees -/
  rotacaoRapidoCrescimento : Option Nat
  arvoresNatal : Bool
  arvoresEnergia : Bool
  rjaarAutorizada : Bool
  rjaarPedidoApresentado : Bool
  rjaarComunicacaoPrevia : Bool
  pgfObrigatorio : Bool
  pgf : EstadoPGF
  coerenciaTecnica : Bool
  incompativelCompromissos : Bool
  enquadraTipologiaEObjetivo : Bool

def Op.especiesOk (o : Op) : Bool := o.especiesPROF || o.outrasJustificadas

def Op.rjaarOk (o : Op) : Bool := o.rjaarAutorizada || o.rjaarPedidoApresentado || o.rjaarComunicacaoPrevia

/-- PGF condition of art. 9/15 n.º 1 e): approved or delivered, when mandatory. -/
def Op.pgfOk (o : Op) : Bool := !o.pgfObrigatorio || o.pgf == .aprovado || o.pgf == .entregue

/-- PGF condition of art. 22/29 n.º 1 e), 23 n.º 1 d) with n.ºs 2 and 3 a): also met by a consonance analysis
requested on the ICNF form at submission. -/
def Op.pgfOkIV (o : Op) : Bool := o.pgfOk || (o.pgfObrigatorio && o.pgf == .consonanciaRequerida)

/-- Art. 22 c) / 23 b): no fast-growing species in rotations under 20 years, no Christmas or energy trees. -/
def Op.semEspeciesExcluidas (o : Op) : Bool :=
  (match o.rotacaoRapidoCrescimento with
   | some r => decide (r ≥ 20)
   | none => true) && !o.arvoresNatal && !o.arvoresEnergia

/-- Minimum area 0,50 ha and minimum eligible cost 3 000 €. -/
def Op.minimosOk (o : Op) : Bool := decide (o.areaContigua ≥ ha / 2) && decide (o.custoElegivel ≥ 300000)

/-! ## Art. 9 -/

/-- Facts for art. 9 n.º 5 (continuous afforestation of agricultural land over 50 ha). -/
structure Florestacao where
  areaAgricolaContinua : Nat
  soEspeciesAPrivilegiar : Bool
  misturaPrivilegiar : Bool
  pctFolhosasAutoctones : Rate
  nEspecies : Nat
  pctMenosAbundante : Rate

/-- Source: Portaria 274/2015 [decreto] art. 9 n.º 5 (vigor 2023-06-08). Above 50 ha of continuous agricultural
afforestation: only PROF species to favour, or a mix of them with >= 10 % native broadleaves or >= 3 species, the
least abundant on >= 10 % of the area. -/
def n5Ok (f : Florestacao) : Bool :=
  decide (f.areaAgricolaContinua ≤ 50 * ha) || f.soEspeciesAPrivilegiar ||
    (f.misturaPrivilegiar &&
      (decide (f.pctFolhosasAutoctones ≥ 10000) ||
        (decide (f.nEspecies ≥ 3) && decide (f.pctMenosAbundante ≥ 10000))))

/-- Source: Portaria 274/2015 [decreto] art. 9 n.º 1, n.º 4, n.º 6 (vigor 2023-06-08). Eligibility of a chapter II
(afforestation) operation. -/
def elegivel9 (o : Op) (f : Florestacao) : Bool :=
  o.enquadraTipologiaEObjetivo && o.minimosOk && o.especiesOk && o.rjaarOk && o.pgfOk && o.coerenciaTecnica
    && n5Ok f && !o.incompativelCompromissos

/-! ## Art. 15 -/

/-- Source: Portaria 274/2015 [decreto] art. 15 n.º 1 c), n.º 6 (vigor 2023-06-08). Density within the annex VI bounds;
shelterbelts («cortinas de abrigo») need only respect the minimum. -/
def densidade15Ok (cortina : Bool) (densidade dMin dMax : Nat) : Bool :=
  decide (dMin ≤ densidade) && (cortina || decide (densidade ≤ dMax))

/-- Source: Portaria 274/2015 [decreto] art. 15 n.º 1, n.º 4, n.º 5 (vigor 2023-06-08). Eligibility of a chapter III
(agroforestry) operation. -/
def elegivel15 (o : Op) (cortina : Bool) (densidade dMin dMax : Nat) : Bool :=
  o.enquadraTipologiaEObjetivo && o.minimosOk && densidade15Ok cortina densidade dMin dMax && o.rjaarOk && o.pgfOk
    && o.coerenciaTecnica && !o.incompativelCompromissos

/-! ## Art. 20 -/

inductive Tipologia20
  | reabilitacaoPosIncendio (dataIncendio : Date)
  | rejuvenescimento (quercineasOuAnexoIX objetivosAmbientais : Bool)
  | reconversaoDesajustados
  | imateriais

/-- Source: Portaria 274/2015 [decreto] art. 20 (vigor 2019-07-20). A territorial-scale investment (>= 750 ha, art. 3)
qualifies: rehabilitation only of over-dense natural regeneration after a fire more than three years before the
application; rejuvenation only of native oaks or annex IX species with environmental objectives. -/
def tipologia20Ok (t : Tipologia20) (area : Nat) (dataCandidatura : Date) : Bool :=
  escalaTerritorialRelevante area &&
    match t with
    | .reabilitacaoPosIncendio di => ltD (addMonths di 36) dataCandidatura
    | .rejuvenescimento q amb => q && amb
    | .reconversaoDesajustados => true
    | .imateriais => true

/-! ## Art. 22, 23, 29 -/

/-- Source: Portaria 274/2015 [decreto] art. 22 n.º 3 b) (vigor 2026-03-03). Where the PGF condition was met by delivery
or consonance analysis, the approved PGF must be delivered by the date of the last payment request. -/
def pgfFinalOk (o : Op) (entregaAprovado : Option Date) (ultimoPedido : Date) : Bool :=
  if o.pgfObrigatorio && (o.pgf == .entregue || o.pgf == .consonanciaRequerida) then
    match entregaAprovado with
    | some d => leD d ultimoPedido
    | none => false
  else true

/-- Source: Portaria 274/2015 [decreto] art. 23 n.º 3 b) (vigor 2026-03-03). Same follow-up PGF obligation for
territorial-scale operations. -/
def pgfFinalOk23 := pgfFinalOk

/-- Source: Portaria 274/2015 [decreto] art. 29 n.º 3 b) (vigor 2026-03-03). Same follow-up PGF obligation for
chapter V operations. -/
def pgfFinalOk29 := pgfFinalOk

/-- Facts on replanting after felling (art. 22/23/29 n.º 5). -/
structure Rearborizacao where
  aposCorte : Bool
  melhoraDesempenhoAmbiental : Bool   -- 22/23
  aumentaValorEconomico : Bool        -- 29
  monoespecifico : Bool
  emRNAPouRN2000 : Bool
  pctFolhosasAutoctones : Rate        -- of the area to reconvert

/-- Source: Portaria 274/2015 [decreto] art. 22 n.º 5 (vigor 2026-03-03). Replanting after felling is eligible only
with a structural/compositional change improving environmental performance and native broadleaves on >= 10 % of the
area to reconvert. -/
def rearb22Ok (r : Rearborizacao) : Bool :=
  !r.aposCorte || (r.melhoraDesempenhoAmbiental && decide (r.pctFolhosasAutoctones ≥ 10000))

/-- Source: Portaria 274/2015 [decreto] art. 23 n.º 5 (vigor 2026-03-03). Same rule for territorial-scale
operations. -/
def rearb23Ok := rearb22Ok

/-- Source: Portaria 274/2015 [decreto] art. 29 n.º 5 (vigor 2026-03-03). Replanting after felling is eligible only if
it raises the economic value and, for single-species stands, introduces native broadleaves on >= 20 % (outside) or
>= 40 % (inside RNAP / Rede Natura 2000) of the area to reconvert. -/
def rearb29Ok (r : Rearborizacao) : Bool :=
  !r.aposCorte ||
    (r.aumentaValorEconomico &&
      (!r.monoespecifico || decide (r.pctFolhosasAutoctones ≥ (if r.emRNAPouRN2000 then 40000 else 20000))))

/-- Source: Portaria 274/2015 [decreto] art. 22 n.º 1, n.º 2, n.º 4, n.º 6 (vigor 2026-03-03). Eligibility of a
chapter IV operation at the level of forest holdings (typologies of art. 19). -/
def elegivel22 (o : Op) (r : Rearborizacao) : Bool :=
  o.enquadraTipologiaEObjetivo && o.minimosOk && o.especiesOk && o.semEspeciesExcluidas && o.rjaarOk && o.pgfOkIV
    && o.coerenciaTecnica && rearb22Ok r && !o.incompativelCompromissos

/-- Source: Portaria 274/2015 [decreto] art. 23 n.º 1, n.º 2, n.º 4, n.º 6 (vigor 2026-03-03). Eligibility of a
territorial-scale operation (typologies of art. 20): priority under the ICNF criteria, no minimum area or cost. -/
def elegivel23 (o : Op) (r : Rearborizacao) (prioritario : Bool) : Bool :=
  o.enquadraTipologiaEObjetivo && prioritario && o.especiesOk && o.semEspeciesExcluidas && o.rjaarOk && o.pgfOkIV
    && o.coerenciaTecnica && rearb23Ok r && !o.incompativelCompromissos

/-- Source: Portaria 274/2015 [decreto] art. 29 n.º 1, n.º 2, n.º 4, n.º 6 (vigor 2026-03-03). Eligibility of a
chapter V operation (typologies of art. 27); g) replanting must improve the economic value. -/
def elegivel29 (o : Op) (r : Rearborizacao) (rearborizacao melhoraValorEconomico : Bool) : Bool :=
  o.enquadraTipologiaEObjetivo && o.minimosOk && o.especiesOk && o.rjaarOk && o.pgfOkIV && o.coerenciaTecnica
    && (!rearborizacao || melhoraValorEconomico) && rearb29Ok r && !o.incompativelCompromissos

/-- Chapter V is stricter on replanting after felling: a single-species stand with 15 % native broadleaves passes
art. 22 but fails art. 29, outside and inside protected networks alike. -/
theorem rearb_22_vs_29 :
    let r : Rearborizacao := ⟨true, true, true, true, false, 15000⟩
    rearb22Ok r = true ∧ rearb29Ok r = false ∧ rearb29Ok { r with emRNAPouRN2000 := true } = false := by decide

/-- Art. 22 rejects any operation below 3 000 € of eligible cost; art. 23 has no such floor. -/
theorem art22_exige_custo_minimo (o : Op) (r : Rearborizacao) (h : o.custoElegivel < 300000) :
    elegivel22 o r = false := by
  have hc : decide (o.custoElegivel ≥ 300000) = false := by
    unfold Cents at *
    simp only [decide_eq_false_iff_not]
    omega
  unfold elegivel22 Op.minimosOk
  simp [hc]

/-! ## Art. 33 — obligations -/

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 1 g), h) (vigor 2019-07-20). Years of the maintenance and
non-disposal periods from the final payment: 5, or 3 for SME investments. -/
def anosManutencao (pme : Bool) : Nat := if pme then 3 else 5

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 1 h) (vigor 2019-07-20). Leasing or selling cofinanced equipment,
stands or facilities on date `d` is allowed only after the period, or with prior authorisation of the managing
authority. -/
def alienacaoPermitida (pagamentoFinal d : Date) (pme autorizacaoPrevia : Bool) : Bool :=
  leD (addMonths pagamentoFinal (12 * anosManutencao pme)) d || autorizacaoPrevia

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 1 g) (vigor 2019-07-20). The activity must be kept up to the end of
the same period. -/
def fimManutencaoAtividade (pagamentoFinal : Date) (pme : Bool) : Date :=
  addMonths pagamentoFinal (12 * anosManutencao pme)

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 1 k) (vigor 2019-07-20). Documents are kept for three years from
the closure (or the Commission's acceptance of the closure declaration), or until a later date fixed by national or
state-aid law. -/
def fimConservacao (encerramento : Date) (prazoSuperior : Option Date) : Date :=
  let base := addMonths encerramento 36
  match prazoSuperior with
  | some p => if base < p then p else base
  | none => base

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 1 o), n.º 2 (vigor 2019-07-20). Start of physical execution is
proven by a (non-advance) payment request by the deadline, possibly extended by the manager; not required when the
application has only unit-cost expenses. -/
def inicioComprovado (soCustosUnitarios : Bool) (pedidoNaoAdiantamento : Option Date) (prazo : Date)
    (prorrogacao : Option Date) : Bool :=
  soCustosUnitarios ||
    match pedidoNaoAdiantamento with
    | some d => leD d (prorrogacao.getD prazo)
    | none => false

/-- Source: Portaria 274/2015 [decreto] art. 33 n.º 3 (vigor 2019-07-20). Beneficiaries of operations 8.1.1 and 8.1.2
must register the intervention areas in the SIP in their name. -/
def obrigaRegistoSIP (operacao : Nat) : Bool := operacao == 1 || operacao == 2

/-! ## Art. 37, 39, 40 — procedure and deadlines -/

/-- Source: Portaria 274/2015 [decreto] art. 37 n.º 2 (vigor 2019-07-20). Site visits before the decision are due for
applications of at least 500 000 € or with standard unit-cost expenses, unless waived under the OTE. -/
def visitaObrigatoria (montanteProposto : Cents) (custosUnitarios dispensaOTE : Bool) : Bool :=
  (decide (montanteProposto ≥ 50000000) || custosUnitarios) && !dispensaOTE

/-- Source: Portaria 274/2015 [decreto] art. 37 n.º 4 (vigor 2019-07-20). The opinion is due within 45 working days of
the application deadline. -/
def parecerNoPrazo (diasUteisDesdeLimite : Nat) : Bool := decide (diasUteisDesdeLimite ≤ 45)

/-- Source: Portaria 274/2015 [decreto] art. 37 n.º 7 (vigor 2019-07-20). Decision within 60 working days of the
application deadline; communication within 5 working days of the decision. -/
def decisaoNoPrazo (diasUteisDecisao diasUteisComunicacao : Nat) : Bool :=
  decide (diasUteisDecisao ≤ 60) && decide (diasUteisComunicacao ≤ 5)

/-- Source: Portaria 274/2015 [decreto] art. 37 n.º 3 (vigor 2019-07-20). Not delivering the requested documents, or
not answering, is a ground for not approving the application. -/
def fundamentoNaoAprovacao (solicitado entregue : Bool) : Bool := solicitado && !entregue

/-- The decision deadline leaves 15 working days after the latest opinion for selection and the prior hearing; the
applicant learns the decision at most 65 working days after the application deadline. -/
theorem art37_folgas (p d c : Nat) (hp : parecerNoPrazo p = true) (hd : decisaoNoPrazo d c = true) :
    d + c ≤ 65 ∧ 60 - p ≥ 15 := by
  unfold parecerNoPrazo decisaoNoPrazo at *
  simp at hp hd
  omega

/-- Source: Portaria 274/2015 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term is
not submitted within 30 working days, unless for a justified reason not attributable to the beneficiary and accepted
by the managing authority. -/
def aprovacaoCaduca (diasUteisSubmissao : Option Nat) (motivoJustificadoAceite : Bool) : Bool :=
  !motivoJustificadoAceite &&
    match diasUteisSubmissao with
    | some n => decide (n > 30)
    | none => true

/-- Source: Portaria 274/2015 [decreto] art. 40 n.º 1, n.º 2 (vigor 1900-01-01). Execution must start within 6 months
and be completed within 24 months of the authenticated submission of the acceptance term, unless the manager extends
the deadlines. -/
def execucaoNoPrazo (aceitacao inicio conclusao : Date) (prorrogInicio prorrogConclusao : Option Date) : Bool :=
  leD inicio (prorrogInicio.getD (addMonths aceitacao 6)) &&
    leD conclusao (prorrogConclusao.getD (addMonths aceitacao 24))

/-! ## Art. 41 — payment requests -/

/-- Source: Portaria 274/2015 [decreto] art. 41 n.º 4 (vigor 2025-06-18). An advance is allowed up to 50 % of the
approved public expenditure, against a guarantee to IFAP of 100 % of the advance. -/
def adiantamentoOk (adiantamento despesaPublicaAprovada garantia : Cents) : Bool :=
  decide (adiantamento * 100 ≤ despesaPublicaAprovada * 50) && decide (garantia ≥ adiantamento)

/-- Source: Portaria 274/2015 [decreto] art. 41 n.º 5 (vigor 2025-06-18). The last instalment must be at least 10 % of
the total eligible expenditure of the operation. -/
def ultimaPrestacaoOk (ultima despesaTotalElegivel : Cents) : Bool :=
  geqPct ultima despesaTotalElegivel 10000

/-- Source: Portaria 274/2015 [decreto] art. 41 n.º 6 (vigor 2025-06-18). At most four payment requests per approved
application, the advance not counted. -/
def nPedidosOk (nPedidosNaoAdiantamento : Nat) : Bool := decide (nPedidosNaoAdiantamento ≤ 4)

/-- Source: Portaria 274/2015 [decreto] art. 41 n.º 7, n.º 8, n.º 10, n.º 12 (vigor 2025-06-18). The last payment
request is submitted within 90 days of completion (IFAP may extend), else it is rejected; in the closing year of PDR
2020, while n.º 10 applies, also at least three months before the closing date, except for operations 8.1.2, 8.1.5 and
8.1.6. -/
def ultimoPedidoOk (conclusao submissao : Date) (prorrogacaoIFAP : Option Date)
    (n10Aplica : Bool) (encerramentoPDR : Option Date) (operacao : Nat) : Bool :=
  leD submissao (prorrogacaoIFAP.getD (Date.addDays conclusao 90)) &&
    (!n10Aplica || operacao == 2 || operacao == 5 || operacao == 6 ||
      match encerramentoPDR with
      | some e => leD submissao (subMonths e 3)
      | none => true)

/-- Source: Portaria 274/2015 [decreto] art. 41 n.º 3, n.º 11 (vigor 2025-06-18). Only expenses paid by bank transfer,
direct debit or cheque, shown on a bank statement, are accepted, except for unit-cost expenses. -/
def despesaAceite (custoUnitario meioBancario extrato : Bool) : Bool :=
  custoUnitario || (meioBancario && extrato)

/-! ## Art. 47 — reductions -/

/-- Source: Portaria 274/2015 [decreto] art. 47 n.º 5 (vigor 2018-11-27). Missing a mandatory selection criterion at
the last payment request reduces the payments by 25 %, the associated majoração being lost (units of 10^-5 cent). -/
def pagamentoAposReducao (pagamento majoracao : Cents) : Int := (pagamento - majoracao) * 75000

/-- Consequences in art. 47: «suscetível de determinar» (discretionary) vs «determina» (mandatory). -/
inductive Consequencia47
  | devolucaoTotalPossivel           -- n.º 3
  | exclusaoOuAnulacaoComDevolucao   -- n.º 4
  | reducao25                        -- n.º 5
  | revogacaoPossivel                -- n.º 7
  deriving DecidableEq, Repr

/-- Facts that trigger art. 47 n.ºs 3, 4, 5, 7. -/
structure Incumprimento where
  criteriosElegibilidade : Bool
  informacaoFalsaOuOmitidaSelecao : Bool
  criterioSelecaoObrigatorioUltimoPedido : Bool
  inicioNaoComprovado : Bool

/-- Source: Portaria 274/2015 [decreto] art. 47 n.º 3, n.º 4, n.º 5, n.º 7 (vigor 2018-11-27). The consequences
attached to each failure. -/
def consequencias47 (i : Incumprimento) : List Consequencia47 :=
  (if i.criteriosElegibilidade then [.devolucaoTotalPossivel] else []) ++
  (if i.informacaoFalsaOuOmitidaSelecao then [.exclusaoOuAnulacaoComDevolucao] else []) ++
  (if i.criterioSelecaoObrigatorioUltimoPedido then [.reducao25] else []) ++
  (if i.inicioNaoComprovado then [.revogacaoPossivel] else [])

/-- The n.º 5 reduction is at least 25 % of the payments whenever there is a (non-negative) majoração. -/
theorem reducao_pelo_menos_25 (p m : Cents) (hm : 0 ≤ m) :
    pagamentoAposReducao p m ≤ p * 75000 := by
  unfold Cents at *
  unfold pagamentoAposReducao
  simp only [Int.sub_mul]
  omega

/-! ## Art. 49 — entry into force -/

def publicacao : Date := ⟨2015, 9, 8⟩

/-- Source: Portaria 274/2015 [decreto] art. 49 (vigor 1900-01-01). Entry into force 12 days after publication
(DR of 2015-09-08). -/
def entradaEmVigor : Date := Date.addDays publicacao 12

theorem entradaEmVigor_20150920 : entradaEmVigor = ⟨2015, 9, 20⟩ := by
  unfold entradaEmVigor publicacao; decide

end Law.Acts.Portaria_274_2015.P007
