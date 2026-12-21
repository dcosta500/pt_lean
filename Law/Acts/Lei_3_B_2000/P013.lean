import Law.Common

/-!
# Lei 3-B/2000 (State Budget for 2000): real estate, cativações, reserve clause, local finance
# transitional rules, tax incentives, health-product fee, litigation incentives, Treasury operations

## Articles formalized
[decreto] arts. 4, 5, 6, 9, 12, 14, 16, 17, 19, 21, 27, 34, 39, 50, 64, 66, 67, 72, 73, 74, 76, 78.
Triaged: 7 (`superseded`, limited to the execution of the 2000 Budget), 77 (`organisational`).

## Modelling choices
* Amounts are in whole **escudos** (`Escudos := Int`, 1 conto = 1 000 escudos), as in the text; no euro
  conversion. Rates use `Law.Rate` (milli-percent). Percent-of-amount products are kept exact by
  comparing cross-multiplied values (no rounding: the statute gives none).
* Facts left to judgment ("devidamente fundamentados", "manifesta incapacidade financeira", the minister's
  authorization, effective activity in the zones of the portaria) are `Bool` inputs.
* Values defined outside the batch (the annual transfer of Lei 13/98 art. 30, the rendimento mínimo
  garantido, the national average growth of FGM/FCM/FFF, the property of art. 30 of this law, the limit of
  art. 86) are parameters; nothing about those articles is stated here.

## Readings chosen
* 5: a line can be hit by n.º 1 or n.º 2 but not both (disjoint headings). Art. 6 n.º 1 freezes 8 % of
  chapter 50 (national financing) and n.º 3 extends it to the LPM, both excluded from the 15 % of art. 5
  n.º 1; the only line where both articles bite is an LPM transfer to an autonomous fund outside chapter 50
  and outside the SNS (`retencao_cumulada_so_lpm_transferencia`). Noted, not reported.
* 16 n.º 3: municipalities above 100 000 inhabitants have growth capped at the national average.
* 39: n.º 2 gives 2 × 2 750$00 = 5 500$00, below the "pelo menos 7000$00" of n.º 1. If the ordinary
  December 2000 update counts toward n.º 1, it must give at least 1 500$00 (`ressaa_ordinaria_necessaria`);
  if "sem prejuízo" keeps it apart, n.º 2 alone does not deliver n.º 1. N.º 1 is a commitment of the
  Government ("pelo menos"), so this is noted, not reported.
* 66 n.º 1: "não tenham tido nos dois últimos exercícios um volume de negócios superior a 30000 contos" is
  read as: in neither of the two years.
* 73 n.º 1: the three percentages are marginal (applied to the part of the value in each band).
* 16 n.º 4: "O crescimento de 9,25 %" relative to a) and b) (11,1 % and 9,5 %) is the part of the minimum
  assured by deduction; the remainder comes from the 817 000 contos. Funding mechanics, not modelled.

## Findings
Both concern transitional rules («No ano 2000»), of the State Budget for 2000, which no longer have
effects.
* `escalao16_lacuna_fronteiras`: art. 16 n.º 1 b) «mais de 10000 e menos de 20000 habitantes», c)
  «mais de 20000 habitantes e menos de 40000 habitantes», d) «mais de 40000 e menos de 100000
  habitantes». A municipality with exactly 20 000 or exactly 40 000 inhabitants is in no band and
  gets no guaranteed minimum growth, while its neighbours at 19 999 / 20 001 and 39 999 / 40 001 do.
  Both "mais de" and "menos de" exclude the number itself; where the law includes it, it says so
  («10000 ou menos», a)).
* `minimo16_e_tecto_incompativeis` vs `fff19_sempre_exequivel`: depends on the reading, and on a
  national average that the text does not give. Art. 16 n.º 1 says that «é garantido um crescimento
  mínimo»; n.º 2 says that the growth «não poderá exceder, em cada município, o equivalente a 1,5
  vezes o acréscimo médio nacional».
  - The cap of n.º 2 binds the minimum too, because it lacks the «sem prejuízo do disposto no número
    anterior» of art. 19 n.º 2: if the national average growth is below 7,4 %, no growth satisfies
    both the 11,1 % minimum of n.º 1 a) and the cap (likewise below about 6,33 % for b), 4,67 % for
    c), 3,33 % for d)).
  - The guarantee of n.º 1 prevails over the cap, as art. 19 n.º 2 says for the parishes and as
    art. 16 n.ºs 3 and 4 suggest, which say how the minimums are assured. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* 67 n.º 2 excludes "os contribuintes de IRS titulares de rendimentos da categoria B com volume de negócios
  anual inferior a 30000 contos" from the optional IVA regime: an authorization only, formalized as written.
* 4 n.º 6, 14 n.º 2/3, 77: the referenced provisions are inputs, not read.

## Left out
* Art. 7 (list of budget transfers authorized for the execution of the 2000 Budget) and 77 (authorization
  subject to art. 86) are triaged. Procedural parts (despachos normativos, quarterly reports to the AR,
  delegation powers) carry no decidable condition.
-/

namespace Law.Acts.Lei_3_B_2000.P013

open Law

/-- Whole escudos (1 conto = 1 000 escudos). -/
abbrev Escudos := Int

/-- Contos to escudos. -/
def contos (c : Int) : Escudos := 1000 * c

/-! ## Art. 4 — acquisition and sale of real estate -/

/-- Source: Lei 3-B/2000 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The chapter-60 allocation for buying
property may be reinforced only against revenue from selling other public property. -/
def reforcoCap60Permitido (contrapartidaAlienacaoPatrimonioPublico : Bool) : Bool :=
  contrapartidaAlienacaoPatrimonioPublico

/-- How a sale of State property is carried out. -/
inductive ModoAlienacao | hastaPublica | ajusteDirecto
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 4 n.º 2-4, 6 (vigor 1900-01-01). Lawfulness of a sale: property of
art. 30 is outside the article (n.º 6); autonomous bodies need the Finance Minister's authorization
(n.º 2); public auction is the default (n.º 3); direct sale needs a deserted auction and the Minister's
authorization (n.º 4). -/
def alienacaoPermitida (patrimonioArt30 autonomoComPersonalidade autorizacaoMF hastaDeserta : Bool)
    (modo : ModoAlienacao) : Bool :=
  if patrimonioArt30 then true
  else
    (!autonomoComPersonalidade || autorizacaoMF) &&
    match modo with
    | .hastaPublica => true
    | .ajusteDirecto => hastaDeserta && autorizacaoMF

/-- Without a deserted auction no direct sale of non-art.-30 property is lawful. -/
theorem ajuste_directo_exige_hasta_deserta (a m : Bool) :
    alienacaoPermitida false a m false .ajusteDirecto = false := by
  cases a <;> cases m <;> rfl

/-- Source: Lei 3-B/2000 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Proceeds from selling Armed Forces
property: 25 % is State revenue, the rest goes to the military pension fund, defence infrastructure and
equipment. Returns (State share, remainder), each ×100. -/
def reparticaoFA (total : Escudos) : Int × Int := (25 * total, 100 * total - 25 * total)

theorem reparticaoFA_soma (t : Escudos) :
    (reparticaoFA t).1 + (reparticaoFA t).2 = 100 * t := by
  simp only [reparticaoFA, Escudos] at *; omega

/-- Source: Lei 3-B/2000 [decreto] art. 4 n.º 8 (vigor 1900-01-01). On reassignment of Armed Forces
property to another ministry, the whole compensation goes to defence infrastructure and equipment
(no State share, unlike n.º 7). -/
def afectacaoDefesaReafectacao (compensacao : Escudos) : Escudos := compensacao

/-! ## Art. 5 and 6 — cativações and reserve clause -/

/-- Budget heading of a line. -/
inductive Rubrica
  | abonosVariaveis | aquisicaoBensServicos | outrasDespesasCorrentes | aquisicaoBensCapital
  | transferenciaCorrenteSFA | outra
  deriving DecidableEq, Repr

/-- A budget line with the features the two articles look at. -/
structure Verba where
  rubrica : Rubrica
  capitulo50 : Bool
  lpm : Bool
  compensacaoReceita : Bool
  adicionalRemuneracao : Bool
  sns : Bool
  financiamentoNacional : Bool
  deriving Repr

/-- Source: Lei 3-B/2000 [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). Cativação rate: 15 % on the four
headings of n.º 1 except chapter 50, LPM, lines with revenue counterpart and the pay supplement; 10 % on
current transfers to autonomous funds except SNS, chapter 50 and lines with revenue counterpart. -/
def taxaCativacao (v : Verba) : Rate :=
  match v.rubrica with
  | .abonosVariaveis | .aquisicaoBensServicos | .outrasDespesasCorrentes | .aquisicaoBensCapital =>
      if v.capitulo50 || v.lpm || v.compensacaoReceita || v.adicionalRemuneracao then 0 else 15000
  | .transferenciaCorrenteSFA =>
      if v.sns || v.capitulo50 || v.compensacaoReceita then 0 else 10000
  | .outra => 0

/-- Who may release cativated funds. -/
inductive Ministerio | defesa | outro
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 5 n.º 4-5 (vigor 1900-01-01). Release of cativated funds:
for Defence, by its minister on a reasoned proposal; elsewhere, by the Finance Minister on a reasoned
proposal with the supervising minister's agreement. -/
def libertacaoCativos (m : Ministerio) (propostaFundamentada despachoMinistroDefesa autorizacaoMF
    concordanciaTutela : Bool) : Bool :=
  match m with
  | .defesa => propostaFundamentada && despachoMinistroDefesa
  | .outro => propostaFundamentada && autorizacaoMF && concordanciaTutela

/-- Source: Lei 3-B/2000 [decreto] art. 6 n.º 1, 3 (vigor 1900-01-01). 8 % frozen on the national
financing of chapter 50 of each ministry, and on the Defence LPM allocation; released by Government
decision (n.º 2). -/
def taxaCongelamento (v : Verba) : Rate :=
  if (v.capitulo50 && v.financiamentoNacional) || v.lpm then 8000 else 0

/-- Art. 5 and 6 both bite only on an LPM current transfer to an autonomous fund outside chapter 50. -/
theorem retencao_cumulada_so_lpm_transferencia (v : Verba)
    (h5 : taxaCativacao v ≠ 0) (h6 : taxaCongelamento v ≠ 0) :
    v.lpm = true ∧ v.rubrica = .transferenciaCorrenteSFA ∧ v.capitulo50 = false := by
  rcases v with ⟨r, c, l, cr, ad, s, f⟩
  cases r <;> cases c <;> cases l <;> cases cr <;> cases ad <;> cases s <;> cases f <;>
    simp_all [taxaCativacao, taxaCongelamento]

/-- No line is retained above 18 % in total (10 % + 8 % in the case above), and above 15 % only then. -/
theorem retencao_total_maxima (v : Verba) : taxaCativacao v + taxaCongelamento v ≤ 18000 := by
  rcases v with ⟨r, c, l, cr, ad, s, f⟩
  cases r <;> cases c <;> cases l <;> cases cr <;> cases ad <;> cases s <;> cases f <;>
    decide

/-! ## Art. 9, 12, 34 — ceilings of authorizations -/

/-- Source: Lei 3-B/2000 [decreto] art. 9 (vigor 1900-01-01). The roads institute may apply to its
investment programme up to 5 million contos from the new motorway/IP/IC concessions. -/
def aplicacaoIEPPermitida (montante : Escudos) : Bool := montante ≤ contos 5000000

/-- Source: Lei 3-B/2000 [decreto] art. 12 (vigor 1900-01-01). The Government may, by decree-law, extend
the preventive land-use measures for the new airport by up to three years. -/
def prorrogacaoAeroportoPermitida (porDecretoLei : Bool) (anos : Nat) : Bool := porDecretoLei && anos ≤ 3

/-- Source: Lei 3-B/2000 [decreto] art. 34 (vigor 1900-01-01). Transfer from the social-security budget
for the reform process: at most 120 000 contos. -/
def transferenciaReformaSSPermitida (montante : Escudos) : Bool := montante ≤ contos 120000

/-! ## Art. 14 — retention of transfers -/

/-- Recipient of State transfers. -/
inductive Destinatario | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 14 n.º 1-3 (vigor 1900-01-01). A retention is lawful for due and
payable debts to the listed creditors; for the Regions at most 5 % of the annual transfer of Lei 13/98
art. 30 (parameter); for local authorities only under Lei 42/98 art. 8 (input). -/
def retencaoPermitida (d : Destinatario) (debitoVencidoExigivelElegivel : Bool) (retido : Escudos)
    (transferenciaAnualLFR : Escudos) (termosArt8Lei42_98 : Bool) : Bool :=
  debitoVencidoExigivelElegivel &&
  match d with
  | .organismoAutonomo => true
  | .regiaoAutonoma => decide (100 * retido ≤ 5 * transferenciaAnualLFR)
  | .autarquia => termosArt8Lei42_98

/-! ## Art. 16 — FGM/FCM in 2000 -/

/-- Population bands of art. 16 n.º 1. -/
inductive Escalao16 | ate10mil | de10a20mil | de20a40mil | de40a100mil
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Band of a municipality, read
literally ("10000 ou menos", "mais de 10000 e menos de 20000", "mais de 20000 ... e menos de 40000",
"mais de 40000 e menos de 100000"). -/
def escalao16 (pop : Nat) : Option Escalao16 :=
  if pop ≤ 10000 then some .ate10mil
  else if pop < 20000 then some .de10a20mil
  else if 20000 < pop ∧ pop < 40000 then some .de20a40mil
  else if 40000 < pop ∧ pop < 100000 then some .de40a100mil
  else none

/-- Source: Lei 3-B/2000 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Guaranteed minimum growth over the
1999 FGM+FCM participation per band: 11,1 %, 9,5 %, 7 %, 5 %. -/
def crescimentoMinimo16 : Escalao16 → Rate
  | .ate10mil => 11100
  | .de10a20mil => 9500
  | .de20a40mil => 7000
  | .de40a100mil => 5000

/-- Minimum growth for a population, if any. -/
def minimo16 (pop : Nat) : Rate := ((escalao16 pop).map crescimentoMinimo16).getD 0

/-- Source: Lei 3-B/2000 [decreto] art. 16 n.º 1-3 (vigor 1900-01-01). A 2000 growth rate `g` is
admissible: at least the band minimum (n.º 1), at most 1,5 × the national average `media` (n.º 2), and at
most the average itself above 100 000 inhabitants (n.º 3). -/
def crescimento16Admissivel (pop : Nat) (media g : Rate) : Prop :=
  minimo16 pop ≤ g ∧ 2 * g ≤ 3 * media ∧ (100000 < pop → g ≤ media)

/-- Finding: municipalities of exactly 20 000 or 40 000 inhabitants fall in no band. Rule of the
2000 budget, which no longer has effects. -/
theorem escalao16_lacuna_fronteiras :
    escalao16 20000 = none ∧ escalao16 40000 = none ∧
    escalao16 19999 = some .de10a20mil ∧ escalao16 20001 = some .de20a40mil ∧
    escalao16 39999 = some .de20a40mil ∧ escalao16 40001 = some .de40a100mil := by
  decide

/-- Finding that depends on the reading: if the cap of n.º 2 also binds the guaranteed minimum, with
a national average growth below 7,4 % the minimum of n.º 1 a) and the cap cannot both hold for a
municipality of 10 000 or fewer inhabitants. If the guarantee prevails, there is no defect. -/
theorem minimo16_e_tecto_incompativeis (pop : Nat) (media g : Rate) (hp : pop ≤ 10000)
    (hm : media < 7400) : ¬ crescimento16Admissivel pop media g := by
  intro ⟨h1, h2, _⟩
  have : minimo16 pop = 11100 := by simp [minimo16, escalao16, hp, crescimentoMinimo16]
  simp only [Rate] at *
  omega

/-- Source: Lei 3-B/2000 [decreto] art. 16 n.º 5 (vigor 1900-01-01). The rate of Lei 42/98 art. 12 n.º 4
is 2 % in 2000. -/
def taxaArt12n4Lei42_98_2000 : Rate := 2000

/-! ## Art. 17 — new municipalities of 1998 -/

/-- Source: Lei 3-B/2000 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Population-based indicators of a new
municipality: the origin's indicator in proportion to the population of the parishes that moved
(`novo / x = popTransferida / popOrigem`, cross-multiplied). -/
def indicadorProporcional (x novo popTransferida popOrigem : Int) : Prop :=
  novo * popOrigem = x * popTransferida

/-- Source: Lei 3-B/2000 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Weighted area: the origin loses
the area of the parishes that moved and the new municipality gets it. Returns (origin, new). -/
def areaCorrigida (areaOrigem areaFreguesiasTransferidas : Int) : Int × Int :=
  (areaOrigem - areaFreguesiasTransferidas, areaFreguesiasTransferidas)

theorem areaCorrigida_conserva (a t : Int) : (areaCorrigida a t).1 + (areaCorrigida a t).2 = a := by
  simp [areaCorrigida]

/-- Source: Lei 3-B/2000 [decreto] art. 17 n.º 4-5 (vigor 1900-01-01). IDS (and tax per capita) of a new
municipality: average of the origins' values weighted by the population each contributed; the origins
keep theirs. Given as (Σ valor·pop, Σ pop). -/
def mediaPonderada : List (Int × Int) → Int × Int
  | [] => (0, 0)
  | (v, p) :: r => let s := mediaPonderada r; (v * p + s.1, p + s.2)

/-- If all origins have the same IDS, the new municipality gets that IDS. -/
theorem mediaPonderada_constante (v : Int) (l : List Int) :
    mediaPonderada (l.map (fun p => (v, p))) = (v * (mediaPonderada (l.map (fun p => (v, p)))).2,
      (mediaPonderada (l.map (fun p => (v, p)))).2) := by
  induction l with
  | nil => simp [mediaPonderada]
  | cons p r ih =>
    simp only [List.map, mediaPonderada]
    rw [ih]
    simp [Int.mul_add]

/-! ## Art. 19 — FFF in 2000 -/

/-- Source: Lei 3-B/2000 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Floor of a parish's 2000 FFF:
1 750 contos up to 200 inhabitants, 2 500 contos above. -/
def pisoFFF (pop : Nat) : Escudos := if pop ≤ 200 then contos 1750 else contos 2500

/-- Source: Lei 3-B/2000 [decreto] art. 19 n.º 1-3 (vigor 1900-01-01). A 2000 FFF amount `p00` given the
1999 amount `p99` and growth rate `g` (milli-percent) of `p00` over `p99`: minimum growth 5 % and the floor
(n.º 1); growth at most 1,5 × the national average "sem prejuízo" of n.º 1, so the cap yields to the
minimum (n.º 2); above 10 000 inhabitants at most the average (n.º 3), with the same priority. -/
def fff19Admissivel (pop : Nat) (p00 : Escudos) (media g : Rate) : Prop :=
  5000 ≤ g ∧ pisoFFF pop ≤ p00 ∧
  (2 * g ≤ 3 * media ∨ g = 5000) ∧ (10000 < pop → g ≤ media ∨ g = 5000)

/-- Art. 19 is always satisfiable, because its n.º 2 leaves the minimum untouched (art. 16 n.º 2
does not say so): 5 % growth to at least the floor. -/
theorem fff19_sempre_exequivel (pop : Nat) (media : Rate) :
    fff19Admissivel pop (pisoFFF pop) media 5000 := by
  simp [fff19Admissivel]

/-- Source: Lei 3-B/2000 [decreto] art. 19 n.º 4 (vigor 1900-01-01). The rate of Lei 42/98 art. 15 n.º 4
is 2 % in 2000. -/
def taxaArt15n4Lei42_98_2000 : Rate := 2000

/-! ## Art. 21 and 27 — metropolitan areas and technical offices -/

/-- Source: Lei 3-B/2000 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Allocations to the metropolitan
boards: 220 000 contos Lisbon, 180 000 contos Porto, 400 000 contos in total. -/
def verbaAML : Escudos := contos 220000
/-- Source: Lei 3-B/2000 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Porto share and total. -/
def verbaAMP : Escudos := contos 180000
def verbaAMTotal : Escudos := contos 400000

theorem verbaAM_soma : verbaAML + verbaAMP = verbaAMTotal := by decide

/-- Source: Lei 3-B/2000 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Quarterly payment of quarter `q`
(1-4) of year `y`: by the 15th day of the quarter's first month. -/
def prazoTrimestreAM (y q : Nat) : Date := ⟨y, 3 * q - 2, 15⟩

/-- Source: Lei 3-B/2000 [decreto] art. 27 (vigor 1900-01-01). 0,2 % of each mainland municipality's FGM
and FCM is retained (×100 000 scale) and goes to the metropolitan area for Lisbon/Porto municipalities,
otherwise to the regional coordination commission. -/
def retencaoGAT (fgmMaisFcm : Escudos) : Int := scaled fgmMaisFcm 200

inductive DestinoGAT | areaMetropolitana | comissaoCoordenacaoRegional
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 27 (vigor 1900-01-01). Destination of the retention. -/
def destinoGAT (integraAMLouAMP : Bool) : DestinoGAT :=
  if integraAMLouAMP then .areaMetropolitana else .comissaoCoordenacaoRegional

/-! ## Art. 39 — RESSAA pensions -/

/-- Source: Lei 3-B/2000 [decreto] art. 39 n.º 1-2 (vigor 1900-01-01). Total increase by 1 July 2001:
two extraordinary increases of 2 750$00 (1 July 2000, 1 July 2001) plus the ordinary December 2000 update
when counted; n.º 1 requires at least 7 000$00. -/
def aumentoRESSAA (ordinariaConta : Bool) (ordinaria : Escudos) : Escudos :=
  2750 + 2750 + (if ordinariaConta then ordinaria else 0)

/-- Source: Lei 3-B/2000 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The target of n.º 1 is met. -/
def cumpreRESSAA (aumento : Escudos) : Prop := 7000 ≤ aumento

theorem ressaa_ordinaria_necessaria (o : Escudos) :
    cumpreRESSAA (aumentoRESSAA true o) ↔ 1500 ≤ o := by
  simp only [cumpreRESSAA, aumentoRESSAA, Escudos, if_true] at *; omega

theorem ressaa_extraordinarios_insuficientes (o : Escudos) :
    ¬ cumpreRESSAA (aumentoRESSAA false o) := by
  simp [cumpreRESSAA, aumentoRESSAA]

/-! ## Art. 50, 72, 74 — earmarking, health-product fee, registry fees -/

/-- Source: Lei 3-B/2000 [decreto] art. 50 n.º 1 (vigor 1900-01-01). 1 % of total tobacco tax revenue is
earmarked to the Health Ministry (×100 000 scale). -/
def consignacaoSaude (receitaTabaco : Escudos) : Int := scaled receitaTabaco 1000

/-- Product classes of art. 72. -/
inductive ProdutoSaude | homeopaticoOuDispositivoMedico | cosmeticoHigiene | outro
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Marketing fee: 0,4 % for homeopathic
products, non-active and in-vitro medical devices; 2 % for cosmetics and body-hygiene products. -/
def taxaComercializacao : ProdutoSaude → Rate
  | .homeopaticoOuDispositivoMedico => 400
  | .cosmeticoHigiene => 2000
  | .outro => 0

/-- Source: Lei 3-B/2000 [decreto] art. 72 n.º 3 (vigor 1900-01-01). Fee on sales volume at the final
consumer price, paid monthly (×100 000 scale). -/
def taxaComercializacaoDevida (p : ProdutoSaude) (unidades : Nat) (pvp : Escudos) : Int :=
  scaled (unidades * pvp) (taxaComercializacao p)

/-- Source: Lei 3-B/2000 [decreto] art. 74 (vigor 1900-01-01). Registry fees for capital increases made
in 2000 in cash or by converting shareholder loans, and for capital reductions to cover losses, are
halved (×2 scale: returns twice the amount due). -/
def emolumentosAumentoCapital2 (ano : Nat) (numerarioSuprimentosOuCoberturaPerdas : Bool)
    (emolumento : Escudos) : Int :=
  if ano = 2000 ∧ numerarioSuprimentosOuCoberturaPerdas = true then emolumento else 2 * emolumento

/-! ## Art. 64 — Jubilee donations -/

/-- Source: Lei 3-B/2000 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Donations covered: made between
1 January 2000 and 31 July 2001. -/
def donativoJubileuNoPeriodo (d : Date) : Bool :=
  decide (Date.mk 2000 1 1 ≤ d) && decide (d ≤ Date.mk 2001 7 31)

/-- Source: Lei 3-B/2000 [decreto] art. 64 n.º 1 (vigor 1900-01-01). IRC / IRS cat. C-D cost: 140 % of
the donation to the Diocese of Porto (×100 scale). -/
def custoDonativoJubileu100 (d : Date) (donativo : Escudos) : Int :=
  if donativoJubileuNoPeriodo d then 140 * donativo else 0

/-- Source: Lei 3-B/2000 [decreto] art. 64 n.º 2 (vigor 1900-01-01). IRS credit for resident individuals:
25 % of the donation, at most 15 % of the colecta, if not booked as a cost (×100 scale). -/
def deducaoColectaJubileu100 (d : Date) (contabilizadoComoCusto : Bool) (donativo colecta : Escudos) :
    Int :=
  if donativoJubileuNoPeriodo d && !contabilizadoComoCusto then min (25 * donativo) (15 * colecta) else 0

theorem deducaoJubileu_limite (d : Date) (c : Bool) (x col : Escudos) :
    deducaoColectaJubileu100 d c x col ≤ max 0 (15 * col) := by
  unfold deducaoColectaJubileu100
  split <;> omega

/-! ## Art. 66 — interior tax incentives -/

/-- Source: Lei 3-B/2000 [decreto] art. 66 n.º 1 (vigor 1900-01-01). IRC taxpayer eligible for the
benefits of Lei 87-B/98 in exercise `ano`: not a sociedade anónima, turnover not above 30 000 contos in
either of the last two exercises, effective activity in the zones of the portaria, exercise 2000-2002. -/
def interioridadeElegivel (sociedadeAnonima atividadeEfetivaNaZona : Bool) (vn1 vn2 : Escudos)
    (ano : Nat) : Bool :=
  !sociedadeAnonima && decide (vn1 ≤ contos 30000) && decide (vn2 ≤ contos 30000) &&
  atividadeEfetivaNaZona && decide (2000 ≤ ano ∧ ano ≤ 2002)

/-- Source: Lei 3-B/2000 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Deadline of the portaria: three
months after the law enters into force (date given as a parameter, months added naively). -/
def prazoPortariaInterioridade (vigor : Date) : Date :=
  if vigor.m + 3 ≤ 12 then { vigor with m := vigor.m + 3 } else ⟨vigor.y + 1, vigor.m + 3 - 12, vigor.d⟩

/-! ## Art. 67 — simplified regime (authorization) -/

/-- Source: Lei 3-B/2000 [decreto] art. 67 1) (vigor 1900-01-01). Scope: annual proceeds below
30 000 000$00. -/
def regimeSimplificadoElegivel (proveitos : Escudos) : Bool := proveitos < 30000000

/-- Source: Lei 3-B/2000 [decreto] art. 67 1) a), c) (vigor 1900-01-01). Colecta: 1,5 % of proceeds with a
minimum of 75 000$00 (IRS) or 150 000$00 (IRC); ×1 000 scale. -/
def colectaSimplificada1000 (irc : Bool) (proveitos : Escudos) : Int :=
  max (15 * proveitos) (1000 * (if irc then 150000 else 75000))

/-- The minimum binds up to 5 000 000$00 of proceeds for IRS and 10 000 000$00 for IRC. -/
theorem colectaSimplificada_minimo (irc : Bool) (p : Escudos) :
    colectaSimplificada1000 irc p = 1000 * (if irc then 150000 else 75000) ↔
      p ≤ (if irc then 10000000 else 5000000) := by
  simp only [colectaSimplificada1000, Escudos] at *
  cases irc <;> simp only [Bool.false_eq_true, if_true, if_false] <;> omega

/-- Source: Lei 3-B/2000 [decreto] art. 67 1) d) (vigor 1900-01-01). The option lasts at least three years
unless the proceeds limit is exceeded. -/
def podeSairRegime (anosNoRegime : Nat) (limiteUltrapassado : Bool) : Bool :=
  limiteUltrapassado || decide (3 ≤ anosNoRegime)

/-! ## Art. 73 — litigation incentives -/

/-- How a case ended. -/
inductive Extincao | desistenciaPedido | confissao | transaccao | compromissoArbitral | outra
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 73 corpo (vigor 1900-01-01). Scope: civil actions (or damages
claims) filed by 31 Dec 1999 ending by withdrawal, confession, settlement or arbitration agreement lodged
by 31 Dec 2000. -/
def incentivo73Aplicavel (proposta apresentacao : Date) (e : Extincao) : Bool :=
  decide (proposta ≤ Date.mk 1999 12 31) && decide (apresentacao ≤ Date.mk 2000 12 31) && e != .outra

/-- Source: Lei 3-B/2000 [decreto] art. 73 n.º 1 a)-c) (vigor 1900-01-01). Deductible cost ×100: 120 %
of the part up to 750 000$00, 110 % of the part between 750 000$00 and 3 000 000$00, 100 % above. -/
def custo73 (v : Nat) : Nat :=
  if v ≤ 750000 then 120 * v
  else if v ≤ 3000000 then 120 * 750000 + 110 * (v - 750000)
  else 120 * 750000 + 110 * 2250000 + 100 * (v - 3000000)

theorem custo73_monotono (v w : Nat) (h : v ≤ w) : custo73 v ≤ custo73 w := by
  unfold custo73; repeat' split
  all_goals omega

theorem custo73_entre (v : Nat) : 100 * v ≤ custo73 v ∧ custo73 v ≤ 120 * v := by
  unfold custo73; repeat' split
  all_goals omega

/-- Source: Lei 3-B/2000 [decreto] art. 73 n.º 2-3 (vigor 1900-01-01). Base: the sums paid plus default
interest, or the value of the case when no fixed sum results or the loss is not quantifiable. -/
def base73 (quantiaCerta : Option Nat) (jurosMora valorCausa : Nat) : Nat :=
  match quantiaCerta with
  | some q => q + jurosMora
  | none => valorCausa

/-- Source: Lei 3-B/2000 [decreto] art. 73 n.º 5 (vigor 1900-01-01). IVA paid is deductible in cases of
value up to 1 000 000$00. -/
def deducaoIVA73 (valorCausa : Nat) : Bool := valorCausa ≤ 1000000

/-- Source: Lei 3-B/2000 [decreto] art. 73 n.º 6 (vigor 1900-01-01). The State withdraws enforcement of
court costs below 56 000$00 during 2000. -/
def desistenciaExecucaoCustas (valor : Nat) : Bool := valor < 56000

/-! ## Art. 76 and 78 — Treasury operations -/

/-- Source: Lei 3-B/2000 [decreto] art. 76 n.º 1 b) (vigor 1900-01-01). PRID / self-construction loans:
reduction or remission possible, in duly reasoned cases, for borrowers with per-capita household income
not above the guaranteed minimum income, or manifestly unable to pay. -/
def remissaoPRIDPermitida (fundamentado incapacidade : Bool) (rendimentoPerCapita rmg : Escudos) : Bool :=
  fundamentado && (decide (rendimentoPerCapita ≤ rmg) || incapacidade)

/-- Source: Lei 3-B/2000 [decreto] art. 76 n.º 3 c) (vigor 1900-01-01). Cancellation of claims on
Siderurgia Nacional and Companhias Reunidas de Congelados e Bacalhau: at most 30 million contos, after the
transfer of their assets to the State. -/
def anulacaoSiderurgiaPermitida (patrimonioTransferido : Bool) (montante : Escudos) : Bool :=
  patrimonioTransferido && decide (montante ≤ contos 30000000)

/-- Source: Lei 3-B/2000 [decreto] art. 76 n.º 5 (vigor 1900-01-01). Proceeds of a claims sale are split
in proportion to nominal value, unless the contract says otherwise: share of a holder ×(total nominal). -/
def quotaAlienacaoCreditos (estipulacaoContratual : Option Int) (produto nominal : Int) : Int :=
  match estipulacaoContratual with
  | some q => q
  | none => produto * nominal

/-- Source: Lei 3-B/2000 [decreto] art. 78 f) (vigor 1900-01-01). Payment under Lei 19/93 art. 1 with
effect from 1 Jan 1991: amounts due less those received between 1 Jan 1991 and 1 Jan 1993. -/
def pagamentoRetroactivoLei19_93 (devido recebido : Escudos) : Escudos := devido - recebido

/-- Source: Lei 3-B/2000 [decreto] art. 78 g) (vigor 1900-01-01). Regularization of the 1981-1988
financing of the Fundação Ricardo Espírito Santo Silva: at most 150 000 000$00. -/
def regularizacaoFRESSPermitida (montante : Escudos) : Bool := montante ≤ 150000000

end Law.Acts.Lei_3_B_2000.P013
