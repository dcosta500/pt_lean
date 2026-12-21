import Law.Common

/-!
# Lei 87-B/1998 (State Budget for 1999): real estate, cativações, reserve clause, transfers, local
# finance transitional rules, tobacco and car tax, microenterprise and interior incentives, IVA coima,
# Treasury operations

## Articles formalized (ctx `decreto`)
3, 4, 5, 7, 8, 10, 11, 12, 14, 19, 20, 27, 36, 38, 45, 46, 49, 50, 52, 57, 60, 62, 63.
Triaged: 6 (`superseded`, limited to the execution of the 1999 Budget).

## Modelling choices
* Amounts are in whole **escudos** (`Escudos := Int`, 1 conto = 1 000 escudos), as in the text; no euro
  conversion. Rates use `Law.Rate` (milli-percent). Percent-of-amount products are kept exact by
  cross-multiplying (the statute gives no rounding).
* Facts left to judgment ("devidamente fundamentados", "manifesta incapacidade financeira", ministerial
  authorizations, "urgência, objectivamente verificável", effective activity in the zones of the portaria)
  are `Bool` inputs.
* Values defined outside the batch (the annual transfer of Lei 13/98 art. 30, the rendimento mínimo
  garantido, the general IRC rate of CIRC art. 69 n.º 1, the HCC maximum values, the unused part of the
  authorization of Lei 127-B/97 art. 66) are parameters. The 250 million contos limit of art. 74 of this
  law, to which art. 63 refers, was read from the DB and is defined locally (`limiteArt74`).
* Art. 38 n.º 1 (tables I, III, IV of DL 40/93) is "ver tabela no documento original" in the DB: not
  formalized; only n.º 2 is.

## Readings chosen
* 4/5: a line can be hit by art. 4 n.º 1 or n.º 2 but not both. Art. 5 freezes 6 % of chapter 50 (national
  financing) and the LPM, both excluded from the 10 % of art. 4 n.º 1; the two articles cumulate only on an
  LPM current transfer to an autonomous fund outside chapter 50 and the SNS (`retencao_cumulada_so_lpm_transferencia`).
* 10: bands read literally (strict inequalities); the additional amount brings the 1999 FEF+IVA-Turismo
  participation up to the guaranteed growth over 1998.
* 45 n.º 2: "volume de negócios médio superior a 30000 contos" over 1997 and 1998 is the arithmetic mean of
  the two years. N.º 4 governs companies created after 1 Jan 1999 (own annualized turnover).
* 45 n.º 3 c): growth of the matéria colectável of at least 5 % over the previous exercise, cross-multiplied.
* 46 n.º 2 "majoradas em 5%": two readings, +5 percentage points (15 → 20 %, 35 → 40 %) or ×1,05
  (15 → 15,75 %, 35 → 36,75 %); both modelled, they differ for every positive investment
  (`majoracao46_leituras_diferem`).
* 46 n.º 7: "acrescido de 1% por cada mês" read as 1 % of the recomputed tax per month or fraction.
* 52 n.º 2: the minima (2 000$00 / 10 000$00) raise both ends of the frame when the proportional bounds
  fall below them.

## Findings
* `escalao10_lacuna_40000`: gap in the population bands of art. 10 n.º 1: b) «mais de 20000 e menos
  de 40000», c) «mais de 40000 e menos de 100000». A municipality with exactly 40 000 inhabitants is
  in no band and gets no additional amount under art. 10, while those at 39 999 and 40 001 do. It
  still has the general guarantee of art. 9 n.º 3 (read from the DB): «é assegurado a todos os
  municípios um crescimento mínimo equivalente à taxa de inflação esperada». Both rules are for one
  year only («No ano de 1999»), which has passed, so they no longer have effects.

## Notes (not findings)
* 46 n.º 3 a) refers to "zonas referidas no número anterior", but n.º 2 names no zones; the zones are those
  of n.º 1 (as b) says). Obvious slip; modelled with the zones of n.º 1.
* 46 n.º 7: when the residence is not fixed within six months (n.º 6 a)), three year-fractions remain, so
  the whole tax plus the monthly surcharge is due: more than the tax exempted (`perda46_pode_exceder_imposto`).
  A surcharge, consistent with the text.
* 52 n.º 2: the maximum negligence coima is never above the minimum wilful coima (`coima52_negligencia_abaixo_dolo`).
* 45: n.º 3 c) applies to new microenterprises (n.º 4, and expressly n.º 5) although they have no previous
  exercise in their first year; with a zero previous base, any non-negative matéria colectável passes.
* 8 n.º 3 and 11 n.º 2 point to Lei 42/98 arts. 8 and 31; those rules are inputs, not read.

## Left out
* Art. 6 (list of transfers authorized "Na execução do Orçamento do Estado para 1999") is triaged.
  Purely procedural parts (despachos, portarias, quarterly reports to the AR, delegation powers, the
  legislative-authorization headings of art. 52 n.º 1) carry no decidable condition.
-/

namespace Law.Acts.Lei_87_B_1998.P013

open Law

/-- Whole escudos (1 conto = 1 000 escudos). -/
abbrev Escudos := Int

/-- Contos to escudos. -/
def contos (c : Int) : Escudos := 1000 * c

/-! ## Art. 3 — acquisition and sale of real estate -/

/-- Source: Lei 87-B/1998 [decreto] art. 3 n.º 1-2 (vigor 1900-01-01). The chapter-60 allocation for buying
property may be reinforced only against revenue from selling other public property (n.º 1); an acquisition
by a body with financial autonomy needs the authorization of the Finance Minister and of the supervising
minister (n.º 2). -/
def reforcoCap60Permitido (contrapartidaAlienacaoPatrimonioPublico : Bool) : Bool :=
  contrapartidaAlienacaoPatrimonioPublico

/-- Source: Lei 87-B/1998 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Acquisition of property by a service
with financial autonomy: both ministers must authorize. -/
def aquisicaoImovelPermitida (autonomiaFinanceira autorizacaoMF autorizacaoTutela : Bool) : Bool :=
  !autonomiaFinanceira || (autorizacaoMF && autorizacaoTutela)

/-- Source: Lei 87-B/1998 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Definitive cessions under DL 97/70
are onerous, with the appraised value as reference: the price is the appraisal. -/
def precoCessaoDefinitiva (valorAvaliacao : Escudos) : Escudos := valorAvaliacao

/-- Source: Lei 87-B/1998 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Proceeds from selling Armed Forces
property: 25 % is State revenue, the rest goes to the military pension fund, defence infrastructure and
equipment. Returns (State share, remainder), each ×100. -/
def reparticaoFA (total : Escudos) : Int × Int := (25 * total, 100 * total - 25 * total)

theorem reparticaoFA_soma (t : Escudos) :
    (reparticaoFA t).1 + (reparticaoFA t).2 = 100 * t := by
  simp only [reparticaoFA, Escudos] at *; omega

/-- Source: Lei 87-B/1998 [decreto] art. 3 n.º 5 (vigor 1900-01-01). On reassignment of Armed Forces
property to another ministry, the whole value goes to the pension fund, defence infrastructure and
equipment (no State share, unlike n.º 4). -/
def afectacaoDefesaReafectacao (valorAtribuido : Escudos) : Escudos := valorAtribuido

/-! ## Art. 4 and 5 — cativações and reserve clause -/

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

/-- Source: Lei 87-B/1998 [decreto] art. 4 n.º 1-2 (vigor 1900-01-01). Cativação rate: 10 % on the four
headings of n.º 1 except chapter 50, LPM, lines with revenue counterpart and the pay supplement; 5 % on
current transfers to autonomous funds except SNS, chapter 50 and lines with revenue counterpart. -/
def taxaCativacao (v : Verba) : Rate :=
  match v.rubrica with
  | .abonosVariaveis | .aquisicaoBensServicos | .outrasDespesasCorrentes | .aquisicaoBensCapital =>
      if v.capitulo50 || v.lpm || v.compensacaoReceita || v.adicionalRemuneracao then 0 else 10000
  | .transferenciaCorrenteSFA =>
      if v.sns || v.capitulo50 || v.compensacaoReceita then 0 else 5000
  | .outra => 0

/-- Source: Lei 87-B/1998 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Exceptional use of cativated funds:
reasoned proposal of the service, agreement of the supervising minister, authorization of the Finance
Minister. -/
def utilizacaoCativos (propostaFundamentada concordanciaTutela autorizacaoMF : Bool) : Bool :=
  propostaFundamentada && concordanciaTutela && autorizacaoMF

/-- Source: Lei 87-B/1998 [decreto] art. 5 n.º 1, 3 (vigor 1900-01-01). 6 % frozen on the national
financing of chapter 50 of each ministry, and on the Defence LPM allocation; released by Government
decision (n.º 2). -/
def taxaCongelamento (v : Verba) : Rate :=
  if (v.capitulo50 && v.financiamentoNacional) || v.lpm then 6000 else 0

/-- Art. 4 and 5 both bite only on an LPM current transfer to an autonomous fund outside chapter 50. -/
theorem retencao_cumulada_so_lpm_transferencia (v : Verba)
    (h4 : taxaCativacao v ≠ 0) (h5 : taxaCongelamento v ≠ 0) :
    v.lpm = true ∧ v.rubrica = .transferenciaCorrenteSFA ∧ v.capitulo50 = false := by
  rcases v with ⟨r, c, l, cr, ad, s, f⟩
  cases r <;> cases c <;> cases l <;> cases cr <;> cases ad <;> cases s <;> cases f <;>
    simp_all [taxaCativacao, taxaCongelamento]

/-- No line is retained above 11 % in total (5 % + 6 % in the case above). -/
theorem retencao_total_maxima (v : Verba) : taxaCativacao v + taxaCongelamento v ≤ 11000 := by
  rcases v with ⟨r, c, l, cr, ad, s, f⟩
  cases r <;> cases c <;> cases l <;> cases cr <;> cases ad <;> cases s <;> cases f <;>
    decide

/-! ## Art. 7, 27 — ceilings of authorizations -/

/-- Source: Lei 87-B/1998 [decreto] art. 7 (vigor 1900-01-01). The roads board may apply to its investment
programme up to 28 million contos from the new motorway concessions. -/
def aplicacaoJAEPermitida (provenienteNovasConcessoes : Bool) (montante : Escudos) : Bool :=
  provenienteNovasConcessoes && decide (montante ≤ contos 28000000)

/-- Source: Lei 87-B/1998 [decreto] art. 27 (vigor 1900-01-01). Transfer from the social-security budget
for the reform process, to the three named bodies: at most 120 000 contos. -/
def transferenciaReformaSSPermitida (destinatarioListado : Bool) (montante : Escudos) : Bool :=
  destinatarioListado && decide (montante ≤ contos 120000)

/-! ## Art. 8 — retention of transfers -/

/-- Recipient of State transfers. -/
inductive Destinatario | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). A retention is lawful for due and
payable debts to CGA, ADSE, social security, taxes, or misuse of EU funds; for the Regions at most 5 % of
the annual transfer of Lei 13/98 art. 30 (parameter); for local authorities only under Lei 42/98 art. 8
(input). -/
def retencaoPermitida (d : Destinatario) (debitoVencidoExigivelElegivel : Bool) (retido : Escudos)
    (transferenciaAnualLFR : Escudos) (termosArt8Lei42_98 : Bool) : Bool :=
  debitoVencidoExigivelElegivel &&
  match d with
  | .organismoAutonomo => true
  | .regiaoAutonoma => decide (100 * retido ≤ 5 * transferenciaAnualLFR)
  | .autarquia => termosArt8Lei42_98

/-! ## Art. 10 — transitional guarantee for municipalities in 1999 -/

/-- Population bands of art. 10 n.º 1. -/
inductive Escalao10 | ate20mil | de20a40mil | de40a100mil
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Band of a municipality, read
literally ("20000 ou menos", "mais de 20000 e menos de 40000", "mais de 40000 e menos de 100000"). -/
def escalao10 (pop : Nat) : Option Escalao10 :=
  if pop ≤ 20000 then some .ate20mil
  else if pop < 40000 then some .de20a40mil
  else if 40000 < pop ∧ pop < 100000 then some .de40a100mil
  else none

/-- Source: Lei 87-B/1998 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Guaranteed growth over the 1998
FEF + IVA-Turismo participation: 12,4 %, 10,7 %, 9,7 %. -/
def crescimentoGarantido10 : Escalao10 → Rate
  | .ate20mil => 12400
  | .de20a40mil => 10700
  | .de40a100mil => 9700

/-- Source: Lei 87-B/1998 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Additional amount for 1999 (×100 000
scale): what is missing for the participation computed under the general rules (`calculado`) to reach the
1998 participation (`base98`) grown by the band rate; zero outside the bands. -/
def montanteAdicional10 (pop : Nat) (base98 calculado : Escudos) : Int :=
  match escalao10 pop with
  | none => 0
  | some e => max 0 (base98 * (100000 + crescimentoGarantido10 e) - 100000 * calculado)

/-- Source: Lei 87-B/1998 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The guarantee is funded by an
additional allocation of 2,348 million contos. -/
def verbaAdicional10 : Escudos := contos 2348000

/-- Finding: a municipality of exactly 40 000 inhabitants falls in no band of art. 10 n.º 1. It
keeps the general minimum growth of art. 9 n.º 3. -/
theorem escalao10_lacuna_40000 :
    escalao10 40000 = none ∧ escalao10 39999 = some .de20a40mil ∧
    escalao10 40001 = some .de40a100mil := by
  decide

/-- With the guarantee, the 1999 participation reaches the guaranteed growth (×100 000 scale). -/
theorem montanteAdicional10_garante (pop : Nat) (e : Escalao10) (h : escalao10 pop = some e)
    (b c : Escudos) :
    b * (100000 + crescimentoGarantido10 e) ≤ 100000 * c + montanteAdicional10 pop b c := by
  simp only [montanteAdicional10, h]
  simp only [Escudos, Rate] at *
  omega

/-! ## Art. 11 — parish fund -/

/-- Source: Lei 87-B/1998 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Global FFF: 25,194 million contos. -/
def montanteFFF : Escudos := contos 25194000

/-- Source: Lei 87-B/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Every parish gets at least 2 % growth
over its 1998 transfers (the cap of Lei 42/98 art. 31 n.º 2 that funds it is not modelled). -/
def crescimentoMinimoFFF (t98 t99 : Escudos) : Prop := 102 * t98 ≤ 100 * t99

/-! ## Art. 12 — new municipalities of 1998 -/

/-- Source: Lei 87-B/1998 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Population-based FGM indicators of a
new municipality: the origin's indicator in proportion to the population of the parishes that moved
(`novo / x = popTransferida / popOrigem`, cross-multiplied). -/
def indicadorProporcional (x novo popTransferida popOrigem : Int) : Prop :=
  novo * popOrigem = x * popTransferida

/-- Source: Lei 87-B/1998 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Weighted area: the origin loses the
area of the parishes that moved and the new municipality gets it. Returns (origin, new). -/
def areaCorrigida (areaOrigem areaFreguesiasTransferidas : Int) : Int × Int :=
  (areaOrigem - areaFreguesiasTransferidas, areaFreguesiasTransferidas)

theorem areaCorrigida_conserva (a t : Int) : (areaCorrigida a t).1 + (areaCorrigida a t).2 = a := by
  simp [areaCorrigida]

/-- Source: Lei 87-B/1998 [decreto] art. 12 n.º 4-5 (vigor 1900-01-01). IDS (and municipal tax per capita)
of a new municipality: the origins' values weighted by the population each contributed; the origins keep
theirs. Given as (Σ valor·pop, Σ pop). -/
def mediaPonderada : List (Int × Int) → Int × Int
  | [] => (0, 0)
  | (v, p) :: r => let s := mediaPonderada r; (v * p + s.1, p + s.2)

/-- If all origins have the same IDS, the new municipality gets that IDS. -/
theorem mediaPonderada_constante (v : Int) (l : List Int) :
    (mediaPonderada (l.map (fun p => (v, p)))).1 = v * (mediaPonderada (l.map (fun p => (v, p)))).2 := by
  induction l with
  | nil => simp [mediaPonderada]
  | cons p r ih =>
    simp only [List.map, mediaPonderada]
    rw [ih, Int.mul_add]

/-! ## Art. 14 and 19 — metropolitan areas and technical offices -/

/-- Source: Lei 87-B/1998 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Allocations to the metropolitan
boards: 220 000 contos Lisbon, 180 000 contos Porto, 400 000 contos in total. -/
def verbaAML : Escudos := contos 220000
/-- Source: Lei 87-B/1998 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Porto share. -/
def verbaAMP : Escudos := contos 180000
/-- Source: Lei 87-B/1998 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Total. -/
def verbaAMTotal : Escudos := contos 400000

/-- The two shares add up to the total stated. -/
theorem verbaAM_soma : verbaAML + verbaAMP = verbaAMTotal := by decide

/-- Source: Lei 87-B/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Quarterly payment of quarter `q`
(1-4) of year `y`: by the 15th day of the quarter's first month. -/
def prazoTrimestreAM (y q : Nat) : Date := ⟨y, 3 * q - 2, 15⟩

/-- Source: Lei 87-B/1998 [decreto] art. 19 (vigor 1900-01-01). 0,2 % of each mainland municipality's FGM
and FCM is retained for the technical-support offices (×100 000 scale). -/
def retencaoGAT (fgmMaisFcm : Escudos) : Int := scaled fgmMaisFcm 200

inductive DestinoGAT | areaMetropolitana | comissaoCoordenacaoRegional
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 19 (vigor 1900-01-01). Destination of the retention: the
metropolitan area for municipalities of the Lisbon/Porto areas, else the regional coordination commission. -/
def destinoGAT (integraAMLouAMP : Bool) : DestinoGAT :=
  if integraAMLouAMP then .areaMetropolitana else .comissaoCoordenacaoRegional

/-! ## Art. 20 — authorization to legislate on local spending powers -/

/-- Spending powers covered by art. 20. -/
inductive Competencia20
  | presidenteCamaraOuCASM          -- a) own competence
  | delegCamaraNoPresidente         -- c)
  | delegJuntaNoPresidente          -- c)
  | delegCASMNoPresidente           -- c)
  | delegDirigentesMunicipais       -- d)
  | administracaoDirectaCamara      -- e)
  | administracaoDirectaJunta       -- e)
  | ajusteDirectoCamara             -- f)
  | ajusteDirectoJunta              -- f)
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 20 a), c)-f) (vigor 1900-01-01). Ceilings (contos) the
authorized decree-law may set. -/
def tecto20 : Competencia20 → Int
  | .presidenteCamaraOuCASM => 30000
  | .delegCamaraNoPresidente => 150000
  | .delegJuntaNoPresidente => 20000
  | .delegCASMNoPresidente => 50000
  | .delegDirigentesMunicipais => 10000
  | .administracaoDirectaCamara => 30000
  | .administracaoDirectaJunta => 10000
  | .ajusteDirectoCamara => 50000
  | .ajusteDirectoJunta => 20000

/-- Source: Lei 87-B/1998 [decreto] art. 20 e), g) (vigor 1900-01-01). Effective ceiling (escudos): direct
award may be raised up to three times in objectively verifiable urgency (g); direct administration may be
raised by the deliberative assembly (e), given as `aumentoAssembleia`. -/
def tectoEfectivo20 (c : Competencia20) (urgencia : Bool) (aumentoAssembleia : Option Int) : Escudos :=
  match c with
  | .ajusteDirectoCamara | .ajusteDirectoJunta =>
      contos (if urgencia then 3 * tecto20 c else tecto20 c)
  | .administracaoDirectaCamara | .administracaoDirectaJunta =>
      contos (max (aumentoAssembleia.getD (tecto20 c)) (tecto20 c))
  | _ => contos (tecto20 c)

/-- Source: Lei 87-B/1998 [decreto] art. 20 h) (vigor 1900-01-01). Multi-year commitments not in the
multi-year plans need the deliberative organ's authorization. -/
def despesaPlurianualExigeOrgaoDeliberativo (encargosMaisDeUmAno previstaPlanoPlurianual : Bool) : Bool :=
  encargosMaisDeUmAno && !previstaPlanoPlurianual

/-- In urgency a câmara's direct-award ceiling reaches the delegation ceiling of its president. -/
theorem ajusteDirectoUrgente_igual_delegacao :
    tectoEfectivo20 .ajusteDirectoCamara true none = contos (tecto20 .delegCamaraNoPresidente) := by
  decide

/-! ## Art. 36 — tobacco tax -/

/-- Source: Lei 87-B/1998 [decreto] art. 36 n.º 1 a)-c) (vigor 1900-01-01). Authorized changes: ad valorem
rate on cigarettes set to 32 %; specific element raised up to 5 973$00; reduced specific element for
Azores/Madeira raised to 255$00. -/
def alteracaoTabacoAutorizada (adValorem : Rate) (especificoActual especificoNovo reduzidoRA : Escudos) :
    Bool :=
  adValorem == 32000 && decide (especificoActual < especificoNovo ∧ especificoNovo ≤ 5973) &&
  reduzidoRA == 255

/-- Source: Lei 87-B/1998 [decreto] art. 36 n.º 2 (vigor 1900-01-01). 1 % of total tobacco tax revenue is
earmarked to the Health Ministry for cancer actions (×100 000 scale). -/
def consignacaoSaude (receitaTabaco : Escudos) : Int := scaled receitaTabaco 1000

/-- Source: Lei 87-B/1998 [decreto] art. 36 n.º 3 (vigor 1900-01-01). The earmarked sum may fund projects
of other entities if approved by the Health Ministry and the promoter is public or non-profit in the field. -/
def projetoTabacoElegivel (aprovacaoSaude entidadePublicaOuSemFinsLucrativos areaPrevencao : Bool) : Bool :=
  aprovacaoSaude && entidadePublicaOuSemFinsLucrativos && areaPrevencao

/-! ## Art. 38 — car tax -/

/-- Energy source of a vehicle. -/
inductive Energia | gpl | electrica | solar | outraRenovavel | outra
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The authorized reduction of IA for
vehicles using exclusively LPG or electric/solar/renewable energy is at least 15 %: an IA `iaReduzido` is
within the authorization if it is at most 85 % of the normal IA (other vehicles: no reduction). -/
def reducaoIAAutorizada (e : Energia) (exclusivamente : Bool) (ia iaReduzido : Escudos) : Bool :=
  match e with
  | .outra => iaReduzido == ia
  | _ => if exclusivamente then decide (100 * iaReduzido ≤ 85 * ia) else iaReduzido == ia

/-! ## Art. 45 — microenterprises -/

/-- Data of an IRC taxpayer for art. 45. -/
structure Micro where
  sociedadeAnonima : Bool
  criadaApos1Jan1999 : Bool
  vn1997 : Escudos
  vn1998 : Escudos
  vnAnualizadoConstituicao : Escudos
  capitalPessoasSingularesPct : Nat   -- percent of share capital held by individuals
  resultaCisaoPosPublicacao : Bool
  mcAnterior : Int
  mcActual : Int
  metodosDirectos : Bool
  situacaoRegularizada : Bool
  salariosEmAtraso : Bool
  assinadaTOC : Bool
  deriving Repr

/-- Source: Lei 87-B/1998 [decreto] art. 45 n.º 2, 4 (vigor 1900-01-01). Microenterprise: not an SA and
average 1997/1998 turnover not above 30 000 contos; or, if created after 1 Jan 1999, annualized turnover
in the year of constitution not above 30 000 contos. -/
def eMicroempresa (m : Micro) : Bool :=
  !m.sociedadeAnonima &&
  if m.criadaApos1Jan1999 then decide (m.vnAnualizadoConstituicao ≤ contos 30000)
  else decide (m.vn1997 + m.vn1998 ≤ 2 * contos 30000)

/-- Source: Lei 87-B/1998 [decreto] art. 45 n.º 3 a)-g) (vigor 1900-01-01). Conditions checked in each
exercise. -/
def condicoes45 (m : Micro) : Bool :=
  decide (75 ≤ m.capitalPessoasSingularesPct) && !m.resultaCisaoPosPublicacao &&
  decide (105 * m.mcAnterior ≤ 100 * m.mcActual) && m.metodosDirectos && m.situacaoRegularizada &&
  !m.salariosEmAtraso && m.assinadaTOC

/-- Source: Lei 87-B/1998 [decreto] art. 45 n.º 5 (vigor 1900-01-01). IRC exemption in 1999-2001: created
after 1 Jan 1999, net job creation, n.º 3 met, annualized turnover not above 30 000 contos, at least 75 %
of capital held by young people aged 18-35. -/
def isencao45 (m : Micro) (ano : Nat) (criacaoLiquidaEmprego : Bool) (capitalJovensPct : Nat) : Bool :=
  decide (1999 ≤ ano ∧ ano ≤ 2001) && m.criadaApos1Jan1999 && criacaoLiquidaEmprego && condicoes45 m &&
  decide (m.vnAnualizadoConstituicao ≤ contos 30000) && decide (75 ≤ capitalJovensPct)

/-- Source: Lei 87-B/1998 [decreto] art. 45 n.º 1, 5-6 (vigor 1900-01-01). IRC rate for exercise `ano`:
0 if exempt (n.º 5), 20 % for a microenterprise meeting n.º 3 in 1999-2001 (n.º 1), else the general rate;
a more favourable benefit may be opted for instead (n.º 6), never cumulated. -/
def taxaIRC45 (m : Micro) (ano : Nat) (criacaoLiquidaEmprego : Bool) (capitalJovensPct : Nat)
    (taxaGeral : Rate) (opcaoOutroBeneficio : Option Rate) : Rate :=
  match opcaoOutroBeneficio with
  | some t => t
  | none =>
    if isencao45 m ano criacaoLiquidaEmprego capitalJovensPct then 0
    else if decide (1999 ≤ ano ∧ ano ≤ 2001) && eMicroempresa m && condicoes45 m then min 20000 taxaGeral
    else taxaGeral

/-- Outside 1999-2001 and without an option, the general rate applies. -/
theorem taxaIRC45_fora_periodo (m : Micro) (ano : Nat) (c : Bool) (j : Nat) (t : Rate)
    (h : ano < 1999 ∨ 2001 < ano) : taxaIRC45 m ano c j t none = t := by
  have h1 : decide (1999 ≤ ano ∧ ano ≤ 2001) = false := by simp; omega
  simp [taxaIRC45, isencao45, h1]

/-! ## Art. 46 — interior incentives -/

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 1 a), c) (vigor 1900-01-01). For art. 45 taxpayers active
in the zones of the portaria, in 1999-2001: IRC rate 15 % and exemption from fees on capital increases. -/
def interioridade46Aplicavel (microempresa atividadeEfetivaNaZona : Bool) (ano : Nat) : Bool :=
  microempresa && atividadeEfetivaNaZona && decide (1999 ≤ ano ∧ ano ≤ 2001)

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 1 a) (vigor 1900-01-01). Reduced IRC rate. -/
def taxaIRCInterioridade : Rate := 15000

/-- Reading of "majoradas em 5%" in n.º 2. -/
inductive Majoracao | pontosPercentuais | relativa
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 1 b), 2 (vigor 1900-01-01). Deduction from the IRC
colecta (×10 000 scale): 15 % of the additional relevant investment, capped at 35 % of the colecta; both
percentages raised by 5 % when at least 75 % of the capital is held by young people (18-35) during the
three exercises. -/
def percentagens46 (leitura : Majoracao) (jovens : Bool) : Int × Int :=
  if !jovens then (1500, 3500)
  else match leitura with
    | .pontosPercentuais => (2000, 4000)
    | .relativa => (1575, 3675)

/-- Deduction (×10 000 scale) with the percentages above. -/
def deducao46 (leitura : Majoracao) (jovens : Bool) (investimento colecta : Escudos) : Int :=
  max 0 (min ((percentagens46 leitura jovens).1 * investimento)
    ((percentagens46 leitura jovens).2 * colecta))

/-- The two readings of n.º 2 differ whenever the investment cap binds (small investment, large colecta). -/
theorem majoracao46_leituras_diferem (i c : Escudos) (hi : 0 < i) (hc : 4000 * c ≥ 2000 * i) :
    deducao46 .pontosPercentuais true i c ≠ deducao46 .relativa true i c := by
  simp only [deducao46, percentagens46, Bool.not_true, Bool.false_eq_true, if_false, Escudos] at *
  omega

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 3 a)-b), 4 (vigor 1900-01-01). Sisa and stamp-duty
exemption: (a) young buyer (18-35) of a home in the zones, exclusively own permanent first home, value not
above the HCC maximum + 50 %; (b) urban property in the zones lastingly used by the business; in both
cases only if duly declared to the tax office with no previous use of the benefit. -/
def isencaoSisa46 (idade : Nat) (naZona primeiraHabitacaoPropria afectoActividade participada
    beneficioAnterior : Bool) (valor valorMaxHCC : Escudos) : Bool :=
  participada && !beneficioAnterior && naZona &&
  ((decide (18 ≤ idade ∧ idade ≤ 35) && primeiraHabitacaoPropria &&
      decide (2 * valor ≤ 3 * valorMaxHCC)) || afectoActividade)

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 6 (vigor 1900-01-01). The exemption lapses if residence /
business use is not established within six months, or not kept for three years, from acquisition. -/
def isencaoSisaCaduca (mesesAteFixacao : Option Nat) (mesesMantida : Nat) : Bool :=
  match mesesAteFixacao with
  | none => true
  | some k => decide (6 < k) || decide (mesesMantida < 36)

/-- Source: Lei 87-B/1998 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Tax due on loss of the exemption
(×300 scale): one third of the sisa+stamp duty per year or fraction between the event and the end of the
three years, plus 1 % per calendar month or fraction from acquisition to the event. -/
def perdaIsencao46 (impostoDevido : Escudos) (anosOuFraccoesRestantes mesesDesdeAquisicao : Nat) : Int :=
  let base := impostoDevido * (min anosOuFraccoesRestantes 3 : Nat)   -- ×3
  base * (100 + mesesDesdeAquisicao)                                   -- ×100

/-- Note: failing n.º 6 a) at month 7 leaves three year-fractions, so more than the exempted tax is due. -/
theorem perda46_pode_exceder_imposto (t : Escudos) (ht : 0 < t) :
    300 * t < perdaIsencao46 t 3 7 := by
  simp only [perdaIsencao46, Nat.min_self, Escudos] at *
  omega

/-! ## Art. 49, 50 — Porto 2001 and Euro 2004 -/

/-- Source: Lei 87-B/1998 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Cultural patronage regime for
Porto 2001: eligible donations count for 140 % (×100 scale). -/
def donativoPorto2001_100 (elegivel : Bool) (donativo : Escudos) : Int :=
  if elegivel then 140 * donativo else 0

/-- Taxes covered by the authorized Porto 2001 regime. -/
inductive ImpostoPorto2001 | irc | contribuicaoAutarquica | sisa | sucessoesDoacoes | selo | outro
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 49 n.º 1 a)-d) (vigor 1900-01-01). Exemptions the Government may
grant to Porto 2001: IRC (as the State), contribuição autárquica, sisa and inheritance/gift tax, and
stamp duty on the listed items of the TGIS (given as the item label). -/
def isencaoPorto2001Autorizada : ImpostoPorto2001 → Option String → Bool
  | .irc, _ | .contribuicaoAutarquica, _ | .sisa, _ | .sucessoesDoacoes, _ => true
  | .selo, some n => ["1", "50", "54", "92", "93", "94", "99", "100", "101", "102", "114", "120-A", "136", "149",
      "167"].contains n
  | _, _ => false

/-- Source: Lei 87-B/1998 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Authorized IRS/IRC exemption for
Euro 2004: only if Portugal organizes it, for six months, for non-resident organizers, associations,
federations, players, coaches and other agents. -/
def isencaoEuro2004Autorizada (portugalOrganizador naoResidente agenteEnvolvido : Bool)
    (mesesDuracao : Nat) : Bool :=
  portugalOrganizador && naoResidente && agenteEnvolvido && decide (mesesDuracao ≤ 6)

/-- Source: Lei 87-B/1998 [decreto] art. 50 n.º 2 (vigor 1900-01-01). Donations to the Portuguese Football
Federation in 1999-2003 for Euro 2004 count as cost at 140 % if Portugal organizes it (×100 scale). -/
def custoDonativoEuro2004_100 (portugalOrganizador : Bool) (ano : Nat) (donativo : Escudos) : Int :=
  if portugalOrganizador && decide (1999 ≤ ano ∧ ano ≤ 2003) then 140 * donativo else 0

/-! ## Art. 52 — IVA omission coima -/

/-- Fault of the offender. -/
inductive Culpa | negligencia | dolo
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Coima frame (×10 scale) for omitting
IVA due to the State in periodic returns from 1 Jan 1999 (even if a credit results): negligence 1/10 to 1/2
of the tax, minimum 2 000$00; wilful 2× to 4× the tax, minimum 10 000$00. `none` before 1999. -/
def coima52 (c : Culpa) (data : Date) (imposto : Escudos) : Option (Int × Int) :=
  if data < Date.mk 1999 1 1 then none
  else some <| match c with
    | .negligencia => (max imposto 20000, max (5 * imposto) 20000)
    | .dolo => (max (20 * imposto) 100000, max (40 * imposto) 100000)

/-- The negligence maximum never exceeds the wilful minimum. -/
theorem coima52_negligencia_abaixo_dolo (d : Date) (t : Escudos) (p q : Int × Int)
    (hn : coima52 .negligencia d t = some p) (hd : coima52 .dolo d t = some q) : p.2 ≤ q.1 := by
  unfold coima52 at hn hd
  by_cases h : d < Date.mk 1999 1 1
  · simp [h] at hn
  · simp only [h, if_false, Option.some.injEq] at hn hd
    subst hn hd
    simp only [Escudos] at *
    omega

/-! ## Art. 57, 60 — report deadline, registry fees -/

/-- Source: Lei 87-B/1998 [decreto] art. 57 (vigor 1900-01-01). The report on excise-tax evasion is due to
the Assembleia da República by 31 March 1999. -/
def relatorioIECTempestivo (entrega : Date) : Bool := decide (entrega ≤ Date.mk 1999 3 31)

/-- Source: Lei 87-B/1998 [decreto] art. 60 (vigor 1900-01-01). Fees for capital increases made in 1999 in
cash or by converting shareholder loans, and for capital reductions covering losses, are halved (×2
scale: returns twice the amount due). -/
def emolumentosAumentoCapital2 (ano : Nat) (numerarioSuprimentosOuCoberturaPerdas : Bool)
    (emolumento : Escudos) : Int :=
  if ano = 1999 ∧ numerarioSuprimentosOuCoberturaPerdas = true then emolumento else 2 * emolumento

/-! ## Art. 62 and 63 — Treasury operations -/

/-- Source: Lei 87-B/1998 [decreto] art. 62 n.º 1 b) (vigor 1900-01-01). PRID / self-construction loans:
reduction or remission possible, in duly reasoned cases, for borrowers with per-capita household income
not above the guaranteed minimum income, or manifestly unable to pay. -/
def remissaoPRIDPermitida (fundamentado incapacidade : Bool) (rendimentoPerCapita rmg : Escudos) : Bool :=
  fundamentado && (decide (rendimentoPerCapita ≤ rmg) || incapacidade)

/-- Source: Lei 87-B/1998 [decreto] art. 62 n.º 1 a) (vigor 1900-01-01). Rescheduling: on default the
original conditions apply again. Returns which conditions govern. -/
def condicoesAplicaveis62 (reescalonado incumprimento : Bool) : Bool × Bool :=
  -- (new conditions apply, original conditions apply)
  (reescalonado && !incumprimento, !reescalonado || incumprimento)

/-- Source: Lei 87-B/1998 [decreto] art. 62 n.º 3 c) (vigor 1900-01-01). Cancellation of claims on
Siderurgia Nacional and Companhias Reunidas de Congelados e Bacalhau: at most 30 million contos, after the
transfer of their assets to the State. -/
def anulacaoSiderurgiaPermitida (patrimonioTransferido : Bool) (montante : Escudos) : Bool :=
  patrimonioTransferido && decide (montante ≤ contos 30000000)

/-- Source: Lei 87-B/1998 [decreto] art. 62 n.º 4 (vigor 1900-01-01). In 1999 the claims-sale regime of
DL 124/96 art. 10 may apply to any claim of the State or other public legal persons. -/
def alienacaoCreditosRegimeAlargado (ano : Nat) (titularPublico : Bool) : Bool :=
  ano == 1999 && titularPublico

/-- Source: Lei 87-B/1998 [decreto] art. 62 n.º 5 (vigor 1900-01-01). Proceeds of a claims sale are split in
proportion to nominal value, unless the contract says otherwise: share of a holder ×(total nominal). -/
def quotaAlienacaoCreditos (estipulacaoContratual : Option Int) (produto nominal : Int) : Int :=
  match estipulacaoContratual with
  | some q => q
  | none => produto * nominal

/-- Source: Lei 87-B/1998 [decreto] art. 74 (vigor 1900-01-01). Limit for financing the operations of
art. 63 and 64: 250 million contos plus the unused part of Lei 127-B/97 art. 66 (parameter). -/
def limiteArt74 (naoUtilizadoLei127B_97 : Escudos) : Escudos := contos 250000000 + naoUtilizadoLei127B_97

/-- Source: Lei 87-B/1998 [decreto] art. 63 a)-b) (vigor 1900-01-01). Acquisition of claims / assumption
of liabilities of public companies, Armed Forces factories and the listed entities, through the Finance
Minister, within the art. 74 limit (shared with art. 64 operations, given as `jaUtilizado`). -/
def assuncaoPassivosPermitida (entidadeAbrangida : Bool) (montante jaUtilizado naoUtilizado : Escudos) :
    Bool :=
  entidadeAbrangida && decide (jaUtilizado + montante ≤ limiteArt74 naoUtilizado)

end Law.Acts.Lei_87_B_1998.P013
