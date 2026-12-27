import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 152-D/2017 (waste streams, "fluxos específicos"), batch 004: deposit-refund systems, plastic-bag
# contribution procedure, used oils, tyres, WEEE, batteries, end-of-life vehicles

## Articles formalized (source: `DL 152-D/2017`, consolidated text in `data/dre.sqlite3`)
* `[decreto]` art. 30-O (SDR financing: unclaimed deposits, funds, model), 30-P (handling value, payment term),
  30-Q (SDR managing entities: ownership, reserves, use of surplus), 30-R (licensing time limits),
  30-W (adhesion and registration lead time, registration fee), 33 n.ºs 5, 6 (tax warehouse),
  39 (DIC quarterly deadline), 40 (liquidation and payment dates), 41 (reporting dates), 45 (used-oil targets),
  51 (PCB control and 24 h notification), 52 (tyre targets), 54 (tyre prohibitions), 56 (WEEE collection targets),
  58 (WEEE deposit scheme dates), 60 n.º 1 (WEEE treatment), 69 (information for treatment plants, marking),
  71 (portable battery collection rate), 72 n.º 4 (feasibility study date), 75 n.º 3 (heavy-metal marking),
  76 (battery recycling yields, prohibitions, landfill), 80 (ELV targets), 83 n.ºs 4 and 9, 84 (ELV delivery).
* Nothing was triaged away as a whole article.

## Modelling choices and readings
* Percentage targets are compared by cross-multiplication on natural numbers (`p * total ≤ 100 * part`), so no rounding
  is involved; weights/quantities are `Nat` in whatever common unit the caller uses. Money is `Cents`.
* Periods: the rule of the act is in the header of `P001`. The licensing limits of art. 30-R run
  in working days (DL 4/2015 [anexo] art. 87 c): the procedure is administrative and the text does
  not say «consecutivos»). The plastic-bag contribution is a tax: the periods of arts. 33, 39 and
  40 are continuous, and an end on a Saturday, Sunday or holiday passes to the next working day (DL
  398/1998 [anexo] art. 57 n.º 3; DL 433/1999 [anexo] art. 20 n.º 1; `passaFimTributario`). The
  others are consecutive days, months or fixed dates, whose end passes from a Sunday or holiday
  (Código Civil, arts. 279 e) and 296). The advance notices of art. 30-W and the end of the third
  year of art. 30-O do not pass. "Prazo máximo de X dias" is read as an act no later than the end.
* 30-R n.º 7: `audicaoConforme` takes numbers of working days counted from the filing of the new
  elements.
* 40 n.º 2, second quarter: the 15 August end falls in August, so the payment may be made until 31
  August (DL 398/1998 [anexo] art. 57-A n.º 1, vigor 2022-06-28, applied here to every year).
  «Independentemente de ser útil» is read as: that day does not pass. Other reading: it passes too,
  when the services are closed (CPPT art. 20 n.º 1), for example to 1 September 2025.
* Facts left to judgment or defined elsewhere (the weight base of a collection rate, the validity of a voucher under art. 30-F,
  whether the cutting of a tyre is "técnica e economicamente inviável", "reiterado") are inputs.
* 30-O n.º 6: "no final do terceiro ano após a colocação no mercado" is read as 36 months after
  the placement date, whose last day still belongs to the third year
  (`addMonths colocacao 36 < hoje`). Other reading: the end of the third calendar year after that
  of the placement (31 December). n.º 4 b): "o valor dos depósitos não reclamados relativos àquele
  diferencial" is an input (the text does not say whether it is the whole differential or only the
  excess over the threshold); the two funds get half each, with the odd cent (if any) not allocated
  by the text.
* 30-Q n.º 6: "até 5 %" is a ceiling on the reserves; together with n.º 4 ("até ao limite estabelecido nas licenças") the
  effective ceiling is read as the smaller of the licence limit and 5 % of the previous year's expenses (floor division).
  The statement that the ownership share "represente 70 %" is read as "at least 70 %" (the entity route says "não seja
  inferior"). For the route through an entity constituted by packers the figures are those of that entity.
* 30-Q n.º 8: `usosAplicaveis` only lists the uses that apply according to their own conditions
  (reserves below the ceiling; targets not secured; targets secured), which is true in both
  readings. `allocateResult` of `P002` reads the same text, in art. 11 n.º 10, as a priority order:
  reserves first («até perfazer o limite máximo»), then b) or c).
* 33 n.º 6: the silence counts only after the last day of the period of the diploma, and a decision
  taken later does not undo the tacit approval (the text is silent). Under CPA art. 130 n.º 2 (DL
  4/2015 [anexo]) there is tacit approval only if the decision is not sent by the first working day
  after the end, so one sent on that day would still be in time.
* 54 n.º 4 c): the clause "e apenas no caso da operação de corte ou fragmentação ... ser técnica e economicamente inviável"
  is read as qualifying the exception for tyres over 1400 mm only, not the two earlier exceptions.
* 56: from 2019 the two targets a) and b) are read as succeeding each other (b replaces a); `meta56_leituras_divergem` shows
  the exact cases where reading them cumulatively gives another answer. n.º 2 "evolução gradual" is read as non-decreasing.
* 76 n.º 3: the two cases a) and b) are read as alternatives.
* 80 n.º 2: "em média, por veículo e por ano" is modelled on the total weight of the vehicles treated in the year.
* 84 n.º 8: "negativo ou nulo" is modelled literally as costs of reception and transport greater than the value of materials
  and components (equality, a nil net value, is not covered by the words "for superior").

## Findings
* `lacuna_30O_n4`: depends on the reading. Art. 30-O n.º 4 gives unclaimed deposits a destination
  when «as metas fixadas nas licenças sejam cumpridas» (alínea a)) or when the deviation is
  «superior a» 30, 25 or 10 percentage points (alínea b)). N.º 2 says that the deposits do not
  belong to the managing entities, but gives them no other destination.
  - a target missed by any amount is not met: for a deviation up to the threshold neither alínea
    applies, and the article does not say where those deposits go;
  - the two alíneas are complementary and b) sets the tolerance: a deviation within it counts as a
    target met and follows a). No defect.

## Left out
30-O n.ºs 1, 5, 7-9, 11 (list of revenue sources, purposes of fund money, procedural duties,
references to art. 14 and 15); 30-P n.ºs 1 (cost components), 2, 3, 4 (study by an independent
entity); 30-Q n.ºs 3, 10-12; 30-R n.ºs 1, 4 a)-h) (documents), 8 (contents of licences);
30-W n.º 3; 33 n.ºs 1-4, 7, 8 (warehousekeeper status and its duties); 39 n.ºs 1-3 first sentences
(form of the DIC); 40 n.º 3; 41 n.ºs 2, 3 and the AT's content in n.º 5; 45 n.º 1; 51 n.ºs 1, 2;
52 n.ºs 2-4; 54 n.ºs 1-3; 56 n.º 3; 58 n.ºs 1-5, 8; 60 n.º 1 (ban on disposing of untreated WEEE)
and n.ºs 2-5 (n.º 2 is garbled in the DB text and relies on anexo XI); 69 n.ºs 1, 3, 4; 71 n.º 2
is only the two cumulative requirements; 72 n.ºs 1-3; 75 n.ºs 1, 2; 76 n.ºs 1 a), 2 b) (ban on
landfill and incineration of industrial and automotive batteries), 2 c), 4, 5; 80 n.º 1;
83 n.ºs 1-3, 5-8; 84 n.ºs 1, 2, 4, 10.
-/

namespace Law.Acts.DL_152_D_2017.P004

open Law
open Law.Prazos (addMonths calendario emFalta fimDiasUteis fimDoPrazo passaFim roll)

/-- `part` is at least `pct` per cent of `total`, by cross-multiplication. -/
def atLeastPct (pct part total : Nat) : Bool := decide (pct * total ≤ 100 * part)

/-! ## Art. 30-O — financing of the deposit-refund managing entities -/

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 6 (vigor 2024-05-18). A deposit value is "não
reclamado" when the third year after the packaging was placed on the market has ended without
reimbursement; on the last of the 36 months it can still be claimed. -/
def depositoNaoReclamado (reembolsado : Bool) (colocacao hoje : Date) : Bool :=
  !reembolsado && decide (addMonths colocacao 36 < hoje)

/-- Placed on the market on 10 March 2026: not yet unclaimed on 10 March 2029. -/
example : [10, 11].map (fun d => depositoNaoReclamado false ⟨2026, 3, 10⟩ ⟨2029, 3, d⟩) =
    [false, true] := by
  decide

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 6 (vigor 2024-05-18). A voucher is unclaimed when not redeemed during its
validity period (the period itself comes from art. 30-F, taken as an input date). -/
def valeNaoReclamado (redimido : Bool) (fimValidade hoje : Date) : Bool :=
  !redimido && decide (fimValidade < hoje)

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 4 b) (vigor 2024-05-18). Maximum deviation of the
collection target relative to the licence before unclaimed deposits revert to the funds, in
percentage points as a `Rate` (30 points = `30000`): 30 in the first licence year, 25 in the second,
10 afterwards (`anoLicenca` counts from 1). -/
def limiarDesvio (anoLicenca : Nat) : Rate :=
  if anoLicenca ≤ 1 then 30000 else if anoLicenca = 2 then 25000 else 10000

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 4 a) (vigor 2024-05-18). Unclaimed deposits are reinvested in the managing
entity's activity whenever the targets fixed in the licence are met. -/
def reinvestidoNaAtividade (metasCumpridas : Bool) : Bool := metasCumpridas

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 4 b) (vigor 2024-05-18). The unclaimed deposits
relating to the deviation revert to the Fundo Ambiental and the Fundo para a Promoção dos Direitos
dos Consumidores when the shortfall against the licence, in percentage points, is strictly greater
than the threshold of the licence year. -/
def revertePara (desvioPontos : Rate) (anoLicenca : Nat) : Bool :=
  decide (limiarDesvio anoLicenca < desvioPontos)

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 4 b) (vigor 2024-05-18). "Em partes iguais": the amount `v` relating to the
differential is split equally between the Fundo Ambiental (first) and the Fundo para a Promoção dos Direitos dos Consumidores
(second); with an odd number of cents one cent is left unallocated by the text. -/
def repartoFundos (v : Cents) : Cents × Cents := (v / 2, v / 2)

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 2 (vigor 2024-05-18). The managing entity manages deposit amounts that are
not its own; compliance means the annual net revenue is kept separate and the amounts are not treated as its property. -/
def gestaoDepositosConforme (receitaLiquidaAutonomizada tratadoComoPropriedade : Bool) : Bool :=
  receitaLiquidaAutonomizada && !tratadoComoPropriedade

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 10 (vigor 2024-05-18). The financial-contribution model must not allow
cross-subsidisation, must not distort competition between packaging materials, and must provide differentiated amounts by
environmental impact and by waste management cost. -/
def modeloPrestacaoConforme (subsidiacaoCruzada distorceConcorrencia diferenciaPorImpacte diferenciaPorCusto : Bool) : Bool :=
  !subsidiacaoCruzada && !distorceConcorrencia && diferenciaPorImpacte && diferenciaPorCusto

/-- Source: DL 152-D/2017 [decreto] art. 30-O n.º 12 (vigor 2024-05-18). Failure to submit, or non-approval of, the model of
n.º 8 is a ground for revoking the licences. -/
def motivoDeCassacaoModelo (modeloApresentado modeloAprovado : Bool) : Bool := !modeloApresentado || !modeloAprovado

/-- The deviation threshold never rises over the licence years (30, 25, 10). -/
theorem limiarDesvio_antitono (a b : Nat) (h : a ≤ b) : limiarDesvio b ≤ limiarDesvio a := by
  unfold limiarDesvio
  repeat' split
  all_goals (unfold Rate; omega)

/-- A deviation of 30 points reverts nothing in year 1 but reverts in year 2 and later, and one of
30,5 points already reverts in year 1: the threshold is a cliff. -/
theorem desvio_trinta_pontos : revertePara 30000 1 = false ∧ revertePara 30500 1 = true ∧
    revertePara 30000 2 = true ∧ revertePara 30000 3 = true := by decide

/-- Finding that depends on the reading: when the licence targets are not met but the deviation does
not exceed the threshold, neither alínea a) nor alínea b) of n.º 4 allocates the unclaimed deposits.
No gap if a deviation within the threshold counts as a target met. -/
theorem lacuna_30O_n4 (desvio : Rate) (ano : Nat) (h : desvio ≤ limiarDesvio ano) :
    reinvestidoNaAtividade false = false ∧ revertePara desvio ano = false := by
  refine ⟨rfl, ?_⟩
  unfold revertePara
  exact decide_eq_false (Int.not_lt.mpr h)

/-- The two funds together never receive more than the amount, and lose at most one cent. -/
theorem repartoFundos_soma (v : Int) (h : 0 ≤ v) :
    (repartoFundos v).1 + (repartoFundos v).2 ≤ v ∧ v - 1 ≤ (repartoFundos v).1 + (repartoFundos v).2 := by
  unfold repartoFundos
  show (v / 2 : Int) + v / 2 ≤ v ∧ v - 1 ≤ (v / 2 : Int) + v / 2
  constructor <;> omega

/-! ## Art. 30-P — financing of collection points -/

/-- The three kinds of collection (n.º 1). -/
inductive TipoRecolha | manual | automatizadaSemCompactacao | automatizadaComCompactacao
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 30-P n.º 1 (vigor 2024-05-18). The handling value due to a collection point is paid
per returned package, at an amount that depends on the kind of collection (`valorPorTipo`, from the approved model). -/
def valorManuseamentoDevido (valorPorTipo : TipoRecolha → Cents) (t : TipoRecolha) (embalagensRetornadas : Nat) : Cents :=
  (embalagensRetornadas : Int) * valorPorTipo t

/-- Source: DL 152-D/2017 [decreto] art. 30-P n.º 6 (vigor 2024-05-18). The payment term may not
exceed 30 days from the date the packages were collected. -/
def pagamentoManuseamentoEmPrazo (recolha pagamento : Date) : Bool :=
  decide (pagamento ≤ fimDoPrazo recolha 30)

/-- Collected on 6 February 2026: day 30 is Sunday, 8 March, and Monday the 9th is in time. -/
example : [9, 10].map (fun d => pagamentoManuseamentoEmPrazo ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 30-P n.º 5 (vigor 2024-05-18). Annual update of a handling value by the factor `f`
(milli-percent) fixed in the model; exact result in units of 10⁻⁵ cent. -/
def valorManuseamentoAtualizado (v : Cents) (f : Rate) : Int := v * (100000 + f)

/-! ## Art. 30-Q — managing entities -/

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 1 (vigor 2024-05-18). The packers' holdings must represent at least 70 % of
both the share capital and the voting rights (of the entity, or of the entity they constituted), and the entity may not include
bodies whose activity may conflict with its functions (e.g. waste-management operators). -/
def constituicaoConforme (capitalEmbaladores capitalTotal votosEmbaladores votosTotal : Nat)
    (integraEntidadeComConflito : Bool) : Bool :=
  atLeastPct 70 capitalEmbaladores capitalTotal && atLeastPct 70 votosEmbaladores votosTotal && !integraEntidadeComConflito

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 2 (vigor 2024-05-18). A managing entity may not hold a financial
participation in other entities. -/
def participacoesFinanceirasAdmitidas (numeroDeParticipacoes : Nat) : Bool := numeroDeParticipacoes == 0

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 5 (vigor 2024-05-18). The reserves are equity (or fund balances) minus the
subscribed capital, the legal reserves and the statutory reserves. -/
def reservasConstituidas (capitaisProprios capitalSocial reservasLegais reservasEstatutarias : Cents) : Cents :=
  capitaisProprios - capitalSocial - reservasLegais - reservasEstatutarias

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 6 (vigor 2024-05-18). The reserves must represent up to 5 % of the previous
year's expenses (floor division, the text does not round). -/
def tetoReservas (gastosAnoAnterior : Cents) : Cents := gastosAnoAnterior * 5 / 100

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 6 (vigor 2024-05-18). Reserves need not be built in the first two years of
the licence (`anoLicenca` counts from 1). -/
def devePorReservas (anoLicenca : Nat) : Bool := decide (3 ≤ anoLicenca)

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 4 (vigor 2024-05-18). Reserves are built up to the limit set in the licence;
together with the 5 % of n.º 6 the effective ceiling is the smaller of the two (reading). -/
def limiteEfetivoReservas (limiteLicenca : Cents) (gastosAnoAnterior : Cents) : Cents :=
  min limiteLicenca (tetoReservas gastosAnoAnterior)

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 7 (vigor 2024-05-18). Distribution of results, dividends or profits to
members is forbidden; per n.º 9 this prohibition (and n.º 8) does not apply when the entity is liquidated for loss of its
object (revocation or end of the licence). -/
def proibicaoDistribuicaoAplica (liquidacaoPorPerdaDeObjeto : Bool) : Bool := !liquidacaoPorPerdaDeObjeto

/-- Uses of positive net results (n.º 8). -/
inductive UsoResultados | reforcoReservas | acoesParaMetas | reducaoPrestacaoFinanceira
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 30-Q n.º 8 (vigor 2024-05-18). The uses of positive net
results that apply: a) building the reserves, if below the ceiling; b) actions for the licence
targets where these are not secured; c) a lower financial contribution where they are. -/
def usosAplicaveis (reservas limite : Cents) (metasAsseguradas : Bool) : List UsoResultados :=
  (if reservas < limite then [UsoResultados.reforcoReservas] else []) ++
  (if metasAsseguradas then [UsoResultados.reducaoPrestacaoFinanceira] else [UsoResultados.acoesParaMetas])

/-- Exactly one of b) and c) applies, whatever the reserves. -/
theorem usos_b_ou_c (reservas limite : Cents) (m : Bool) :
    (UsoResultados.acoesParaMetas ∈ usosAplicaveis reservas limite m ↔ m = false) ∧
    (UsoResultados.reducaoPrestacaoFinanceira ∈ usosAplicaveis reservas limite m ↔ m = true) := by
  unfold usosAplicaveis
  cases m <;> split <;> simp

/-- In the first two years of the licence nothing needs to be built, from the third on the obligation exists. -/
theorem reservas_isencao_dois_anos (a : Nat) : devePorReservas a = true ↔ 3 ≤ a := by
  unfold devePorReservas; simp

/-- The effective ceiling never exceeds the 5 % ceiling. -/
theorem limiteEfetivo_le_teto (l g : Cents) : limiteEfetivoReservas l g ≤ tetoReservas g := by
  unfold limiteEfetivoReservas
  exact Int.min_le_right _ _

/-! ## Art. 30-R — licensing time limits -/

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 2 (vigor 2024-05-18). The Autonomous Regions and
ERSAR issue their prior opinion within five working days of receiving the application. -/
def parecerPrevioEmPrazo (remessa parecer : Date) : Bool :=
  decide (parecer ≤ fimDiasUteis remessa 5)

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 3 (vigor 2024-05-18). APA and DGAE decide on
granting the licences within 10 working days of the submission of the applications. -/
def decisaoAtribuicaoEmPrazo (submissao decisao : Date) : Bool :=
  decide (decisao ≤ fimDiasUteis submissao 10)

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 4 (vigor 2024-05-18). Licensed entities file their
caderno de encargos (with the documents of alíneas a) to h)) within 60 working days of the grant. -/
def cadernoEncargosEmPrazo (atribuicao juncao : Date) (documentosCompletos : Bool) : Bool :=
  documentosCompletos && decide (juncao ≤ fimDiasUteis atribuicao 60)

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 5 (vigor 2024-05-18). APA and DGAE confirm the
licences within 90 working days of the date the new elements were filed. -/
def confirmacaoLicencaEmPrazo (juncao confirmacao : Date) : Bool :=
  decide (confirmacao ≤ fimDiasUteis juncao 90)

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 7 (vigor 2024-05-18). The hearing of the other
managing entities, the SGRU and ANMP takes place within the 90 days of n.º 5 and lasts at least 10
days. `inicio` and `fim` are working days counted from the filing of the new elements. -/
def audicaoConforme (inicio fim : Nat) : Bool := decide (inicio + 10 ≤ fim ∧ fim ≤ 90)

/-- From Monday, 2 March 2026, the four limits end on 9 and 16 March, 27 May and 10 July. -/
example : [9, 10].map (fun d => parecerPrevioEmPrazo ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [16, 17].map (fun d => decisaoAtribuicaoEmPrazo ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [27, 28].map (fun d => cadernoEncargosEmPrazo ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩ true) =
      [true, false] ∧
    [10, 11].map (fun d => confirmacaoLicencaEmPrazo ⟨2026, 3, 2⟩ ⟨2026, 7, d⟩) =
      [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 30-R n.º 6 (vigor 2024-05-18). Licences granted under n.º 3 produce full effects from
the date of the decision to grant them (subject to n.º 4). -/
def licencaProduzEfeitos (atribuicao hoje : Date) : Bool := decide (atribuicao ≤ hoje)

/-- A hearing that respects n.º 7 must begin by day 80 after the filing, so it can never start later than that. -/
theorem audicao_inicio_ate_80 (i f : Nat) (h : audicaoConforme i f = true) : i ≤ 80 := by
  unfold audicaoConforme at h; simp at h; omega

/-! ## Art. 30-W — adhesion and registration -/

/-- Source: DL 152-D/2017 [decreto] art. 30-W n.º 1 (vigor 2024-05-18). Packers must join a managing entity at least 30 days
before the date beverages they packed are placed on the market. -/
def adesaoAntecipada (adesao colocacao : Date) : Bool := decide (adesao.addDays 30 ≤ colocacao)

/-- Source: DL 152-D/2017 [decreto] art. 30-W n.º 2 (vigor 2024-05-18). Each packaging reference must be registered with the
managing entities at least 30 days before it is placed on the market. -/
def registoAntecipado (registo colocacao : Date) : Bool := decide (registo.addDays 30 ≤ colocacao)

/-- Source: DL 152-D/2017 [decreto] art. 30-W n.º 4 (vigor 2024-05-18). The amount charged per registered reference must
correspond to the administrative costs of the registration. -/
def valorRegistoConforme (valorCobrado custoAdministrativo : Cents) : Bool := valorCobrado == custoAdministrativo

/-- The 30-day lead time is a cliff: adhesion on 1 January allows placing on 31 January but not on 30 January. -/
theorem adesao_30_dias_fronteira :
    adesaoAntecipada ⟨2025, 1, 1⟩ ⟨2025, 1, 31⟩ = true ∧ adesaoAntecipada ⟨2025, 1, 1⟩ ⟨2025, 1, 30⟩ = false := by decide

/-! ## Arts. 33, 39, 40, 41 — plastic-bag contribution procedure -/

/-- The end of a period of the tax procedure: continuous days, and an end on a day the services are
closed (Saturday, Sunday or holiday) passes to the next working day.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). -/
def passaFimTributario (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- Source: DL 152-D/2017 [decreto] art. 33 n.º 6 (vigor 1900-01-01). The request of n.º 4 is
tacitly approved once the last day of the 10 days has passed without a decision. `decisao` is the
date of the decision, if any, and `hoje` the date of evaluation. -/
def deferimentoTacito (apresentacao : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  emFalta (passaFimTributario (apresentacao.addDays 10)) hoje decisao

/-- Source: DL 152-D/2017 [decreto] art. 33 n.º 5 (vigor 1900-01-01). The decision on the
authorisation of the tax warehouse is communicated within 10 days at most, counted from the request
as in n.º 6. -/
def comunicacaoEntrepostoEmPrazo (apresentacao comunicacao : Date) : Bool :=
  decide (comunicacao ≤ passaFimTributario (apresentacao.addDays 10))

/-- Requested on 26 February 2026, the 10 days end on Sunday, 8 March, and pass to the 9th. -/
example : [9, 10].map (fun d => comunicacaoEntrepostoEmPrazo ⟨2026, 2, 26⟩ ⟨2026, 3, d⟩) =
      [true, false] ∧
    [9, 10].map (fun d => deferimentoTacito ⟨2026, 2, 26⟩ none ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Requested on 2 March 2026 and decided on the 20th: no tacit approval on the 5th, and one once
the 10 days have passed. A decision of the 12th, the last day, prevents it. -/
example : [5, 25].map (fun d =>
      deferimentoTacito ⟨2026, 3, 2⟩ (some ⟨2026, 3, 20⟩) ⟨2026, 3, d⟩) = [false, true] ∧
    deferimentoTacito ⟨2026, 3, 2⟩ (some ⟨2026, 3, 12⟩) ⟨2026, 3, 25⟩ = false := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 39 n.º 3 (vigor 1900-01-01). The day the statute names for
the quarterly DIC of quarter `q` (1 to 4) of `ano`: the 5th of the month after the quarter. -/
def diaDIC (ano q : Nat) : Date := if q = 4 then ⟨ano + 1, 1, 5⟩ else ⟨ano, 3 * q + 1, 5⟩

/-- Source: DL 152-D/2017 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Last day for that DIC, passed
when the services are closed. -/
def prazoDIC (ano q : Nat) : Date := passaFimTributario (diaDIC ano q)

/-- Source: DL 152-D/2017 [decreto] art. 39 n.º 3 (vigor 1900-01-01). The DIC for quarter `q` of `ano` is filed in time. -/
def dicEmPrazo (ano q : Nat) (processamento : Date) : Bool := decide (processamento ≤ prazoDIC ano q)

/-- Source: DL 152-D/2017 [decreto] art. 39 n.º 4 (vigor 1900-01-01). A DIC stating the exemption from the contribution must
be filed in the situations of art. 35 n.º 1 d) and e). -/
def dicComIsencaoObrigatoria (situacaoD situacaoE : Bool) : Bool := situacaoD || situacaoE

/-- Source: DL 152-D/2017 [decreto] art. 40 n.º 1 (vigor 1900-01-01). The day the statute names for
notifying the liquidation: the 20th of the month in which the DIC was processed. -/
def diaDUC (processamentoDIC : Date) : Date := ⟨processamentoDIC.y, processamentoDIC.m, 20⟩

/-- Source: DL 152-D/2017 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Last day to send the DUC by
post to the tax domicile, passed when the services are closed. -/
def prazoComunicacaoDUC (processamentoDIC : Date) : Date :=
  passaFimTributario (diaDUC processamentoDIC)

/-- Source: DL 152-D/2017 [decreto] art. 40 n.º 2 (vigor 1900-01-01). The day the statute names for
the payment: the 15th of the second month after the quarter `q` of `ano`. -/
def diaPagamento (ano q : Nat) : Date :=
  if q = 4 then ⟨ano + 1, 2, 15⟩ else ⟨ano, 3 * q + 2, 15⟩

/-- Last day for the payment of quarter `q` of `ano`. An end in August (second quarter) may be met
until 31 August, «independentemente de ser útil».
Source: DL 152-D/2017 [decreto] art. 40 n.º 2 (vigor 1900-01-01).
Source: DL 398/1998 [anexo] art. 57-A n.º 1 (vigor 2022-06-28). -/
def prazoPagamentoContribuicao (ano q : Nat) : Date :=
  if q = 2 then ⟨ano, 8, 31⟩ else passaFimTributario (diaPagamento ano q)

/-- Ends that pass: the DIC of the first quarter of 2026 (Easter, 5 April), the DUC of June 2026
(Saturday the 20th) and the payment of the last quarter of 2025 (Sunday, 15 February). The payment
of the second quarter of 2025 runs to Sunday, 31 August. -/
example : prazoDIC 2026 1 = ⟨2026, 4, 6⟩ ∧
    prazoComunicacaoDUC ⟨2026, 6, 3⟩ = ⟨2026, 6, 22⟩ ∧
    prazoPagamentoContribuicao 2025 4 = ⟨2026, 2, 16⟩ ∧
    prazoPagamentoContribuicao 2025 2 = ⟨2025, 8, 31⟩ := by
  decide +kernel

/-- On the statute's own days, before any passing, a DIC processed on its day has the DUC day
strictly before the payment day, for every quarter. -/
theorem diaDUC_antes_do_diaPagamento (ano q : Nat) :
    diaDUC (diaDIC ano q) < diaPagamento ano q := by
  unfold diaDUC diaDIC diaPagamento
  show Date.key _ < Date.key _
  by_cases hq : q = 4
  · simp only [if_pos hq]; unfold Date.key; dsimp only; omega
  · simp only [if_neg hq]; unfold Date.key; dsimp only; omega

/-- The last days, after passing, keep that order from 2025 to 2029. -/
example : (List.range 5).all (fun i => [1, 2, 3, 4].all fun q =>
    decide (prazoComunicacaoDUC (prazoDIC (2025 + i) q) <
      prazoPagamentoContribuicao (2025 + i) q)) = true := by
  decide +kernel

/-- In the first and third quarters, a DIC processed late, in the month in which payment is due, has
its DUC day (20th) after the payment day (15th). In the second quarter the payment runs to 31
August. -/
theorem diaDUC_depois_do_diaPagamento_se_dic_tardia (ano q d : Nat) (h : q = 1 ∨ q = 3) :
    diaPagamento ano q < diaDUC ⟨ano, 3 * q + 2, d⟩ := by
  unfold diaDUC diaPagamento
  have hq : ¬ q = 4 := by omega
  show Date.key _ < Date.key _
  simp only [if_neg hq]; unfold Date.key; dsimp only; omega

/-- Source: DL 152-D/2017 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Taxable persons report to APA by 31 March of each year
the estimate for that year and the actual quantity of the previous year. -/
def reporteSujeitoPassivoEmPrazo (ano : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨ano, 3, 31⟩)

/-- Source: DL 152-D/2017 [decreto] art. 41 n.º 4 (vigor 1900-01-01). The AT reports to APA the information of art. 43 of Lei
82-D/2014 by the end of March of the year after the one to which it relates. -/
def reporteATEmPrazo (anoReferido : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨anoReferido + 1, 3, 31⟩)

/-- 31 March 2024 was Easter Sunday: 1 April is in time. -/
example : [1, 2].map (fun d => reporteSujeitoPassivoEmPrazo 2024 ⟨2024, 4, d⟩) = [true, false] ∧
    [1, 2].map (fun d => reporteATEmPrazo 2023 ⟨2024, 4, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 45 — used oils -/

/-- Quantities for the used-oil targets of art. 45 n.º 2 (same unit throughout). -/
structure BalancoOleos where
  gerados : Nat
  recolhidos : Nat
  /-- collected oils meeting the technical specifications for regeneration -/
  regeneraveis : Nat
  regenerados : Nat
  reciclados : Nat
  /-- collected oils neither regenerated nor recycled -/
  semRegeneracaoNemReciclagem : Nat
  valorizados : Nat

/-- Source: DL 152-D/2017 [decreto] art. 45 n.º 2 a) (vigor 2020-12-15). Collection of at least 85 % of the used oils generated
annually. -/
def metaRecolhaOleos (b : BalancoOleos) : Bool := atLeastPct 85 b.recolhidos b.gerados

/-- Source: DL 152-D/2017 [decreto] art. 45 n.º 2 b) (vigor 2020-12-15). Regeneration of all collected oils that meet the
specifications and, in any case, of at least 50 % of the oils collected. -/
def metaRegeneracaoOleos (b : BalancoOleos) : Bool :=
  decide (b.regeneraveis ≤ b.regenerados) && atLeastPct 50 b.regenerados b.recolhidos

/-- Source: DL 152-D/2017 [decreto] art. 45 n.º 2 c) (vigor 2020-12-15). Recycling of at least 75 % of the used oils collected. -/
def metaReciclagemOleos (b : BalancoOleos) : Bool := atLeastPct 75 b.reciclados b.recolhidos

/-- Source: DL 152-D/2017 [decreto] art. 45 n.º 2 d) (vigor 2020-12-15). Recovery of all collected oils not subject to
regeneration or recycling. -/
def metaValorizacaoOleos (b : BalancoOleos) : Bool := decide (b.semRegeneracaoNemReciclagem ≤ b.valorizados)

/-- Source: DL 152-D/2017 [decreto] art. 45 n.º 2 (vigor 2020-12-15). All four used-oil targets are met. -/
def metasOleosCumpridas (b : BalancoOleos) : Bool :=
  metaRecolhaOleos b && metaRegeneracaoOleos b && metaReciclagemOleos b && metaValorizacaoOleos b

/-! ## Art. 51 — PCB control -/

/-- Source: DL 152-D/2017 [decreto] art. 51 n.º 3 (vigor 1900-01-01). The operator must notify APA when the used oil is
incompatible with the treatment foreseen, in particular when it exceeds the 50 ppm PCB limit. -/
def deveNotificarAPA (incompativelComTratamento : Bool) (ppmPCB : Nat) : Bool :=
  incompativelComTratamento || decide (50 < ppmPCB)

/-- Source: DL 152-D/2017 [decreto] art. 51 n.º 3 (vigor 1900-01-01). The notification must be made within 24 hours at most
(of the determination), identifying the producer and the quantities. -/
def notificacaoAPAEmPrazo (horasDesdeDeterminacao : Nat) (identificaProdutorEQuantidades : Bool) : Bool :=
  decide (horasDesdeDeterminacao ≤ 24) && identificaProdutorEQuantidades

/-! ## Arts. 52 and 54 — tyres -/

/-- Source: DL 152-D/2017 [decreto] art. 52 n.º 1 (vigor 2024-03-27). Tyre targets, by weight: a) collection of at least 96 % of
the used tyres generated; b) recovery of all those collected selectively; c) preparation for reuse and recycling of at least 65 %
of those collected. -/
def metasPneusCumpridas (gerados recolhidos recolhidosSeletivamente valorizados prepReutilizacaoReciclagem : Nat) : Bool :=
  atLeastPct 96 recolhidos gerados && decide (recolhidosSeletivamente ≤ valorizados) &&
  atLeastPct 65 prepReutilizacaoReciclagem recolhidos

/-- Operations on used tyres considered by art. 54 n.º 4. -/
inductive OperacaoPneus
  | combustao (comRecuperacaoEnergetica : Bool)
  | abandono
  | aterro (comoProtecaoEmAterro comoMaterialDeFabrico : Bool) (diametroExteriorMm : Nat) (corteInviavel : Bool)

/-- Source: DL 152-D/2017 [decreto] art. 54 n.º 4 (vigor 2020-12-15). Prohibited: a) burning without energy recovery; b)
abandonment; c) landfilling, except tyres used as protection elements in landfills or as manufacturing materials, and tyres
with an outside diameter over 1400 mm when cutting or fragmenting them is technically and economically unfeasible. -/
def operacaoProibida : OperacaoPneus → Bool
  | .combustao rec => !rec
  | .abandono => true
  | .aterro prot fab diam inviavel => !(prot || fab || (decide (1400 < diam) && inviavel))

/-- A tyre of 1500 mm may only be landfilled if cutting is unfeasible; at exactly 1400 mm the exception does not apply. -/
theorem aterro_pneu_grande :
    operacaoProibida (.aterro false false 1500 false) = true ∧ operacaoProibida (.aterro false false 1500 true) = false ∧
    operacaoProibida (.aterro false false 1400 true) = true := by decide

/-! ## Arts. 56, 58, 60, 69 — WEEE -/

/-- Source: DL 152-D/2017 [decreto] art. 56 n.º 1 (vigor 2020-12-15). National WEEE collection target for `ano`: none before
2016; from 2016, 45 % of the average weight of EEE placed on the market in the three previous years; from 2019, 65 % of that
average or alternatively 85 % of the WEEE generated in Portugal (b replaces a). -/
def metaRecolhaREEE (ano : Nat) (recolhido mediaColocada gerado : Nat) : Bool :=
  if ano < 2016 then true
  else if ano < 2019 then atLeastPct 45 recolhido mediaColocada
  else atLeastPct 65 recolhido mediaColocada || atLeastPct 85 recolhido gerado

/-- The alternative reading of n.º 1: from 2019 both alínea a) and alínea b) apply (45 % test and the 65 % / 85 % test). -/
def metaRecolhaREEECumulativa (ano : Nat) (recolhido mediaColocada gerado : Nat) : Bool :=
  if ano < 2016 then true
  else if ano < 2019 then atLeastPct 45 recolhido mediaColocada
  else atLeastPct 45 recolhido mediaColocada && (atLeastPct 65 recolhido mediaColocada || atLeastPct 85 recolhido gerado)

/-- The two readings of art. 56 n.º 1 differ exactly from 2019 on, when the 85 %-of-generated alternative is met but the
45 %-of-placed test is not (and the 65 % test, which implies the 45 %, is not met either). -/
theorem meta56_leituras_divergem (ano r m g : Nat) (h : 2019 ≤ ano) :
    metaRecolhaREEE ano r m g ≠ metaRecolhaREEECumulativa ano r m g ↔
      (atLeastPct 85 r g = true ∧ atLeastPct 45 r m = false) := by
  have h1 : ¬ ano < 2016 := by omega
  have h2 : ¬ ano < 2019 := by omega
  simp only [metaRecolhaREEE, metaRecolhaREEECumulativa, h1, h2, if_false]
  unfold atLeastPct
  simp
  omega

/-- Source: DL 152-D/2017 [decreto] art. 56 n.º 2 (vigor 2020-12-15). Between 2016 and 2019 the quantity of WEEE collected must
evolve gradually (read as: not fall from one year to the next), unless the target of n.º 1 b) was already reached. -/
def evolucaoGradualREEE (ano : Nat) (metaBAtingida : Bool) (anterior atual : Nat) : Bool :=
  !(decide (2016 ≤ ano ∧ ano ≤ 2019) && !metaBAtingida) || decide (anterior ≤ atual)

/-- Source: DL 152-D/2017 [decreto] art. 58 n.º 6 (vigor 2025-12-31). The integrated-system entities must present to APA and
DGAE by 30 June 2024 a feasibility study of an incentive or deposit scheme for WEEE, with proposals if technically feasible. -/
def estudoSistemaREEEEmPrazo (entrega : Date) (tecnicamenteViavel propostasJuntas : Bool) : Bool :=
  decide (entrega ≤ passaFim ⟨2024, 6, 30⟩) && (!tecnicamenteViavel || propostasJuntas)

/-- Source: DL 152-D/2017 [decreto] art. 58 n.º 7 (vigor 2025-12-31). From 31 December 2026 an incentive or deposit scheme for
WEEE is mandatory. -/
def sistemaIncentivoREEEObrigatorio (data : Date) : Bool := decide ((⟨2026, 12, 31⟩ : Date) ≤ data)

/-- Source: DL 152-D/2017 [decreto] art. 60 n.º 1 (vigor 2024-03-27). Adequate treatment is required unless preparation for
reuse is preferable. -/
def tratamentoAdequadoExigido (reutilizacaoPreferivel : Bool) : Bool := !reutilizacaoPreferivel

/-- Source: DL 152-D/2017 [decreto] art. 69 n.º 2 (vigor 2020-12-15). Treatment information must be provided within one year
of the date the EEE was placed on the market. -/
def informacaoTratamentoEmPrazo (colocacao disponibilizacao : Date) : Bool :=
  decide (disponibilizacao ≤ passaFim (addMonths colocacao 12))

/-- Placed on the market on 15 March 2025: the year ends on Sunday, 15 March 2026. -/
example : [16, 17].map (fun d => informacaoTratamentoEmPrazo ⟨2025, 3, 15⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Languages of n.º 2. -/
inductive Lingua | portugues | ingles | espanhol | frances | outra
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 69 n.º 2 (vigor 2020-12-15). The information must be in Portuguese or, alternatively,
English, Spanish or French. -/
def linguaAdmitida (l : Lingua) : Bool := l != .outra

/-- Source: DL 152-D/2017 [decreto] art. 69 n.º 5 (vigor 2020-12-15). EEE placed on the market after 13 August 2005 must carry
the mark (black bar under the crossed-bin symbol) distinguishing them from earlier EEE. -/
def exigeMarcaBarraPreta (colocacao : Date) : Bool := decide ((⟨2005, 8, 13⟩ : Date) < colocacao)

/-! ## Arts. 71, 72, 75, 76 — batteries and accumulators -/

/-- Source: DL 152-D/2017 [decreto] art. 71 n.º 1 (vigor 1900-01-01). The collection rate of portable battery and accumulator
waste must be at least 45 % (collected over annual sales, both in the same unit). -/
def metaRecolhaPilhas (recolhido vendas : Nat) : Bool := atLeastPct 45 recolhido vendas

/-- Source: DL 152-D/2017 [decreto] art. 71 n.º 2 (vigor 1900-01-01). The rate calculation must cumulatively follow the control
system of anexo XIV and the common methodology of Decision 2008/763/CE for annual sales. -/
def calculoTaxaPilhasConforme (segueAnexoXIV usaMetodologiaDecisao2008_763 : Bool) : Bool :=
  segueAnexoXIV && usaMetodologiaDecisao2008_763

/-- Source: DL 152-D/2017 [decreto] art. 72 n.º 4 (vigor 2024-03-27). The integrated-system entities must present to APA and
DGAE by 30 June 2024 a feasibility study of an incentive or deposit-and-refund scheme for portable batteries. -/
def estudoSistemaPilhasEmPrazo (entrega : Date) : Bool :=
  decide (entrega ≤ passaFim ⟨2024, 6, 30⟩)

/-- 30 June 2024 was a Sunday: both feasibility studies are in time on 1 July. -/
example : [1, 2].map (fun d => estudoSistemaPilhasEmPrazo ⟨2024, 7, d⟩) = [true, false] ∧
    [1, 2].map (fun d => estudoSistemaREEEEmPrazo ⟨2024, 7, d⟩ false false) = [true, false] := by
  decide +kernel

/-- Heavy metals of art. 75 n.º 3. -/
inductive Metal | mercurio | cadmio | chumbo
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Batteries, accumulators and button cells containing more
than 5 ppm of mercury, 20 ppm of cadmium or 40 ppm of lead are marked with the chemical symbol of the metal. -/
def metaisAMarcar (hg cd pb : Nat) : List Metal :=
  (if 5 < hg then [Metal.mercurio] else []) ++ (if 20 < cd then [Metal.cadmio] else []) ++ (if 40 < pb then [Metal.chumbo] else [])

/-- Source: DL 152-D/2017 [decreto] art. 75 n.º 3 (vigor 1900-01-01). The metal symbol is printed under the symbol of n.º 1 and
must cover a surface of at least a quarter of that symbol's size (areas in the same unit). -/
def simboloMetalSuficiente (areaSimboloMetal areaSimboloBase : Nat) : Bool := decide (areaSimboloBase ≤ 4 * areaSimboloMetal)

/-- Kinds of battery for the minimum recycling yields. -/
inductive TipoPilha | chumboAcido | niquelCadmio | outras
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 76 n.º 1 b) (vigor 2024-03-27). Minimum recycling yield, by mass: 65 % for lead-acid,
75 % for nickel-cadmium, 50 % for other batteries and accumulators. -/
def rendimentoMinimoPct : TipoPilha → Nat
  | .chumboAcido => 65
  | .niquelCadmio => 75
  | .outras => 50

/-- Source: DL 152-D/2017 [decreto] art. 76 n.º 1 b) (vigor 2024-03-27). The recycling process meets the minimum yield for its
kind of battery (`reciclado` and `total` masses). -/
def rendimentoReciclagemConforme (t : TipoPilha) (reciclado total : Nat) : Bool := atLeastPct (rendimentoMinimoPct t) reciclado total

/-- Source: DL 152-D/2017 [decreto] art. 76 n.º 2 a) (vigor 2024-03-27). Receiving hazardous battery waste is forbidden to waste
operators not acting under a contract with the individual or integrated management systems. -/
def rececaoResiduosPerigososAdmitida (perigoso contratoComSistema : Bool) : Bool := !perigoso || contratoComSistema

/-- Source: DL 152-D/2017 [decreto] art. 76 n.º 3 (vigor 2024-03-27). Landfill or underground storage of portable battery waste
containing mercury, cadmium or lead is admissible only if recovery is not feasible, or it results from an approved waste
management plan phasing out those metals and showing, on an environmental, economic and social assessment, that disposal is
preferable to recycling (read as alternatives). -/
def aterroPilhasPortateisAdmissivel (contemMetalPesado valorizacaoNaoViavel planoAprovadoComAvaliacaoFavoravel : Bool) : Bool :=
  !contemMetalPesado || valorizacaoNaoViavel || planoAprovadoComAvaliacaoFavoravel

/-! ## Arts. 80, 83, 84 — end-of-life vehicles (VFV) -/

/-- Source: DL 152-D/2017 [decreto] art. 80 n.º 4 (vigor 2024-03-27). The targets of n.ºs 1 and 2 do not apply to special-purpose
vehicles (motorhomes, ambulances, hearses, armoured vehicles) nor to three-wheeled motor vehicles. -/
def metasVFVAplicam (veiculoFinsEspeciais triciclo : Bool) : Bool := !(veiculoFinsEspeciais || triciclo)

/-- Source: DL 152-D/2017 [decreto] art. 80 n.º 2 (vigor 2024-03-27). Treatment operators must ensure reuse and recovery of at
least 95 % by weight, and reuse and recycling of at least 85 % by weight (modelled on the total weight treated in the year). -/
def metasVFVCumpridas (pesoTotal reutilizadoEValorizado reutilizadoEReciclado : Nat) : Bool :=
  atLeastPct 95 reutilizadoEValorizado pesoTotal && atLeastPct 85 reutilizadoEReciclado pesoTotal

/-- Source: DL 152-D/2017 [decreto] art. 80 n.º 3 (vigor 2024-03-27). To meet the targets, VFV must be handed to storage
operators or to VFV treatment operators. -/
def destinoVFVAdmitido (operadorDeArmazenagem operadorDeTratamentoVFV : Bool) : Bool := operadorDeArmazenagem || operadorDeTratamentoVFV

/-- Source: DL 152-D/2017 [decreto] art. 83 n.º 4 (vigor 2020-12-15). Vehicle producers provide dismantling information for each
new vehicle type within six months of the start of its marketing. -/
def informacaoDesmantelamentoEmPrazo (inicioComercializacao fornecimento : Date) : Bool :=
  decide (fornecimento ≤ passaFim (addMonths inicioComercializacao 6))

/-- Marketed from 15 September 2025: the six months end on Sunday, 15 March 2026. -/
example : [16, 17].map (fun d => informacaoDesmantelamentoEmPrazo ⟨2025, 9, 15⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 83 n.º 9 (vigor 2020-12-15). Art. 83 does not apply to producers that make or import
only small-series vehicles type-approved under DL 16/2010, nor to three-wheeled motor vehicles. -/
def artigo83Aplica (apenasPequenasSeries triciclo : Bool) : Bool := !(apenasPequenasSeries || triciclo)

/-- Source: DL 152-D/2017 [decreto] art. 84 n.º 3 (vigor 2024-03-27). The owner of a disabled vehicle bears the costs of sending
it to a waste treatment operator within 30 days of the date it was disabled, except in the cases of art. 1 a) and b) of DL
31/85 (`excecaoDL31_85`). -/
def encaminhamentoInutilizadoEmPrazo (inutilizacao encaminhamento : Date) (excecaoDL31_85 : Bool) : Bool :=
  excecaoDL31_85 || decide (encaminhamento ≤ fimDoPrazo inutilizacao 30)

/-- Source: DL 152-D/2017 [decreto] art. 84 n.º 5 (vigor 2024-03-27). The costs of sending vehicles for which insurers are
responsible are charged to them within 30 days of the date the vehicle is considered disabled or a total loss. -/
def encargosSeguradoraImputadosEmPrazo (perdaTotal imputacao : Date) : Bool :=
  decide (imputacao ≤ fimDoPrazo perdaTotal 30)

/-- A vehicle disabled on 6 February 2026: day 30 is Sunday, 8 March, for both periods. -/
example : [9, 10].map (fun d =>
      encaminhamentoInutilizadoEmPrazo ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩ false) = [true, false] ∧
    [9, 10].map (fun d => encargosSeguradoraImputadosEmPrazo ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) =
      [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 84 n.º 8 (vigor 2024-03-27). The market value is negative or nil when the costs of
reception and of transport from the treatment centre exceed the value of the materials and components (defined in the licence). -/
def valorMercadoNegativoOuNulo (custosRececao custosTransporte valorMateriaisEComponentes : Cents) : Bool :=
  decide (valorMateriaisEComponentes < custosRececao + custosTransporte)

/-- Source: DL 152-D/2017 [decreto] art. 84 n.º 6 (vigor 2024-03-27). Delivery of a VFV to the centre designated by the producer
is free for the owner even if market value is negative or nil; per n.º 9 it is not free if the vehicle, equipped originally with
engine, drive shafts, gearbox, catalytic converters, control units and bodywork, lacks any of them, or if waste was added. -/
def entregaSemCustos (equipadoDeOrigemComTodos temTodosOsComponentes acrescentouResiduos : Bool) : Bool :=
  !(equipadoDeOrigemComTodos && !temTodosOsComponentes) && !acrescentouResiduos

/-- Source: DL 152-D/2017 [decreto] art. 84 n.º 7 (vigor 2024-03-27). Producers bear the transport costs, from the treatment
centre, of components and materials arising from the negative or nil market value of the free delivery. -/
def produtorSuportaTransporte (valorNegativoOuNulo entregaGratuita : Bool) : Bool := valorNegativoOuNulo && entregaGratuita

/-- Whether the market value is negative never changes whether the delivery is free (n.º 6 holds "ainda que"): the free-delivery
test does not take the value as input, and a missing component or added waste are the only ways it is lost. -/
theorem entrega_gratuita_so_perde_por_n9 (a b c : Bool) :
    entregaSemCustos a b c = false ↔ ((a = true ∧ b = false) ∨ c = true) := by
  cases a <;> cases b <;> cases c <;> decide

end Law.Acts.DL_152_D_2017.P004
