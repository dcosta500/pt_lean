import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 72/2008 (Regime Jurídico do Contrato de Seguro, anexo) — batch 002

## Formalized
Arts. 113 (contract shorter than five years), 114 (limits on denúncia), 115 (aviso prévio), 117 (resolução após
sinistro), 118 (livre resolução), 121 (prescrição), 132 (sobresseguro), 164 (seguro-caução, communication to the
segurado), 188 (incontestabilidade), 191 (suicide exclusion), 202 (payment of premium), 204 (irrevocable beneficiary),
206 (instrumentos de captação de aforro estruturados), 208 (capitalização: documento escrito), 216 (doenças
preexistentes), 217 (cessação do contrato, health insurance).

## Modelling choices and readings
* Day periods are counted with `Date.toDays`; a period of `n` days that starts on `inicio` ends on `inicio + n`
  (inclusive). Periods in months or years end on the corresponding day (`somaMeses`, day clipped to the end of the
  month), inclusive, as in art. 279 of the Código Civil. "Decorridos dois anos" is read as: strictly after that day.
* Art. 113/114: the initial period is counted in months; "cinco anos" = 60 months. The limits of art. 114 apply to
  contracts without determined duration (n.º 1) and to the denúncia that prevents the prorrogação of an
  automatically renewed contract whose initial period is five years or more (n.º 5). For a contract with a fixed
  term and no automatic prorrogação there is nothing to denounce, so they do not apply. What the statute leaves to
  judgment (natureza do vínculo, finalidade, atitude abusiva) are `Bool` inputs; n.º 2 to 4 only add cases to them.
* Art. 115: a contract without determined duration has no "data da prorrogação", so n.º 1 is then vacuous
  (`dataProrrogacao = none`); the date of termo is the date the denunciant aims at. Art. 115 n.º 3 "decorrido o prazo
  do aviso prévio" is read as the 90 days of n.º 2 counted from sending the declaration.
* Art. 117 n.º 2: for an annual contract the "anuidade" replaces the 12-month window (not both). Art. 117 n.º 5
  ("as limitações previstas no presente artigo não se aplicam aos seguros de grandes riscos") clearly lifts the n.º 3
  ban; whether it also lifts the form and the 30 days of n.º 4 is a parameter (`n5AbrangeN4`).
* Art. 118: a contract without a fixed end is treated as lasting at least six months and at least one month. A
  resolution before the start of the count (e.g. before the apólice was received) is not "nos 30 dias imediatos" and
  is not counted as in time. n.º 4 is applied literally: it removes the right to free resolution of any distance
  contract that is shorter than one month or is a travel/baggage insurance, whichever paragraph of n.º 1 would
  otherwise give it. The right belongs to the tomador singular only (n.º 1); n.º 3 is then already implied. The pro
  rata premium of n.º 6 a) is rounded down to a whole cent.
* Art. 121 n.º 2: the "prescrição ordinária" has a length that is not stated in this article; it is a parameter.
* Art. 121: the end of each prescription, and of both limits of n.º 2, passes from a Sunday or
  holiday (Código Civil arts. 279 e) and 296). The other reading: a prescription is a duration, and
  its end does not pass.
* Art. 132 n.º 2: "custos de aquisição calculados proporcionalmente" is an input per payment; the sum of costs is
  deducted from the sum of over-premiums, and the restitution is not negative.
* Art. 191: capital is modelled as segments with a start date (celebração, an increase of capital, or the
  reinstatement); each segment carries its own one-year exclusion.
* Art. 216 n.º 2: a carência longer than one year is not allowed; the function returns `none` for it rather than
  deciding what happens to the clause.
* Art. 217: the "capital seguro no último período de vigência" is checked against the total already paid.
* Art. 206 n.º 1 (definition by characteristics) is the input `caracteristicasN1`; arts. 208 and 206 n.º 3 are
  checklists of what the written documents must contain.

## Findings
None.

## Left out
Art. 208 n.º 3 (revoked). The cross-references of art. 164 n.º 1 to arts. 91 n.º 2 and 108 n.º 3 and 4 (duties of
communication to third parties) are independent duties and are not modelled here.
-/

namespace Law.Acts.DL_72_2008.P002

open Law Law.Date
open Law.Prazos (passaFim)

/-! ## Shared helpers -/

/-- Date `k` months after `t`, on the corresponding day, clipped to the last day of the month. -/
def somaMeses (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Whole days from `a` to `b` (negative when `b` is before `a`). -/
def dias (a b : Date) : Int := (b.toDays : Int) - (a.toDays : Int)

/-- `data` lies on or before the last day of a period of `n` days that starts on `inicio`. -/
def ateDias (inicio data : Date) (n : Nat) : Bool := decide (dias inicio data ≤ (n : Int))

/-- `data` is not later than the last day of a period of `k` months that starts on `inicio`. -/
def ateMeses (inicio data : Date) (k : Nat) : Bool := decide (data.toDays ≤ (somaMeses inicio k).toDays)

/-! ## Arts. 113 to 115: denúncia -/

/-- Duration of the contract: without determined duration, or with an initial period (in months) and whether it is
renewed automatically. -/
inductive Duracao
  | indeterminada
  | determinada (periodoInicialMeses : Nat) (prorrogacaoAutomatica : Bool)

/-- Source: DL 72/2008 [anexo] art. 113 (vigor 1900-01-01). A contract with an initial period under five years
(60 months) and automatic prorrogação: the freedom to denounce is not affected by the limits of art. 114. -/
def liberdadeDenunciaIntacta113 : Duracao → Bool
  | .determinada m true => decide (m < 60)
  | _ => false

/-- Source: DL 72/2008 [anexo] art. 114 n.º 1 (vigor 1900-01-01). The limits of art. 114 apply to a contract without
determined duration. Source: DL 72/2008 [anexo] art. 114 n.º 5 (vigor 1900-01-01). They also apply to the denúncia
that prevents the prorrogação of an automatically renewed contract with an initial period of five years or more. -/
def limitesDenunciaAplicam114 : Duracao → Bool
  | .indeterminada => true
  | .determinada m true => decide (60 ≤ m)
  | .determinada _ false => false

/-- Facts that decide whether the denúncia is barred by art. 114. The four judgment inputs are the statute's
open-textured conditions; the others are the cases that n.º 2 to 4 name. -/
structure CircunstanciasDenuncia where
  /-- the nature of the bond is against free denúncia (judgment) -/
  naturezaOpoeSe : Bool
  /-- the purpose of the contract makes denúncia unviable (judgment) -/
  finalidadeInviabiliza : Bool
  /-- the denúncia is an abusive attitude (judgment, beyond the presumption) -/
  atitudeAbusiva : Bool
  /-- n.º 2: the contract was made to last until a certain fact happens -/
  contratoAteFacto : Bool
  /-- n.º 3: the passing of time aggravates the risk -/
  tempoAgravaRisco : Bool
  /-- n.º 4: the denúncia is made when the sinistro is imminent -/
  iminenciaSinistro : Bool
  /-- n.º 4: the denúncia is made after a fact that may trigger liability of the segurador -/
  aposFactoGeradorDeResponsabilidade : Bool
  /-- n.º 4: the presumption of abuse was rebutted -/
  presuncaoIlidida : Bool

/-- Source: DL 72/2008 [anexo] art. 114 n.º 2 (vigor 1900-01-01). The nature of the bond is against denúncia: the
judgment input, or a contract made to last until a certain fact. -/
def natureza114 (c : CircunstanciasDenuncia) : Bool := c.naturezaOpoeSe || c.contratoAteFacto

/-- Source: DL 72/2008 [anexo] art. 114 n.º 3 (vigor 1900-01-01). The purpose makes denúncia unviable: the judgment
input, or a contract where the passing of time aggravates the risk. -/
def finalidade114 (c : CircunstanciasDenuncia) : Bool := c.finalidadeInviabiliza || c.tempoAgravaRisco

/-- Source: DL 72/2008 [anexo] art. 114 n.º 4 (vigor 1900-01-01). The denúncia is abusive: the judgment input, or the
presumed case (imminent sinistro, or after a liability-generating fact) that was not rebutted. -/
def abusiva114 (c : CircunstanciasDenuncia) : Bool :=
  c.atitudeAbusiva || ((c.iminenciaSinistro || c.aposFactoGeradorDeResponsabilidade) && !c.presuncaoIlidida)

/-- Source: DL 72/2008 [anexo] art. 114 n.º 1 (vigor 1900-01-01). The denúncia is allowed unless the limits apply and
the nature of the bond, the purpose of the contract or abuse is against it. -/
def denunciaPermitida114 (d : Duracao) (c : CircunstanciasDenuncia) : Bool :=
  !(limitesDenunciaAplicam114 d && (natureza114 c || finalidade114 c || abusiva114 c))

/-- Source: DL 72/2008 [anexo] art. 115 n.º 1 (vigor 1900-01-01). The declaration is written and sent at least 30 days
before the date of the prorrogação (no date when the contract has no prorrogação). -/
def avisoPrevio115n1 (escrita : Bool) (envio : Date) (dataProrrogacao : Option Date) : Bool :=
  escrita && match dataProrrogacao with
    | some p => decide (30 ≤ dias envio p)
    | none => true

/-- Source: DL 72/2008 [anexo] art. 115 n.º 2 (vigor 1900-01-01). A contract without determined duration, or with an
initial period of five years or more, also needs 90 days before the date of termo. -/
def avisoPrevio115n2 (d : Duracao) (envio dataTermo : Date) : Bool :=
  match d with
  | .determinada m _ => !decide (60 ≤ m) || decide (90 ≤ dias envio dataTermo)
  | .indeterminada => decide (90 ≤ dias envio dataTermo)

/-- Source: DL 72/2008 [anexo] art. 115 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 115 n.º 2
(vigor 1900-01-01). The denúncia is in time when both the 30-day and, where it applies, the 90-day notice are met. -/
def denunciaEmTempo115 (d : Duracao) (escrita : Bool) (envio : Date) (dataProrrogacao : Option Date)
    (dataTermo : Date) : Bool :=
  avisoPrevio115n1 escrita envio dataProrrogacao && avisoPrevio115n2 d envio dataTermo

/-- Source: DL 72/2008 [anexo] art. 115 n.º 3 (vigor 1900-01-01). Date on which the contract ceases after a denúncia
under n.º 2: the date agreed by the parties, else the end of the period covered by an advance premium payment, else
the end of the 90 days of aviso prévio. -/
def cessacaoAposDenuncia115 (envio : Date) (convencao premioAntecipadoAte : Option Date) : Date :=
  match convencao with
  | some c => c
  | none =>
    match premioAntecipadoAte with
    | some p => p
    | none => addDays envio 90

/-! ## Art. 117: resolução após sinistro -/

/-- Branch of insurance, as far as art. 117 n.º 3 distinguishes them. -/
inductive RamoSeguro
  | vida | saude | creditoECaucao | responsabilidadeCivilObrigatoria | outro
  deriving DecidableEq

/-- Party that would exercise the resolution. -/
inductive Parte | segurador | tomador
  deriving DecidableEq

/-- The branches in which the segurador may not agree a resolução after sinistro. -/
def ramoVedado117 : RamoSeguro → Bool
  | .outro => false
  | _ => true

/-- Source: DL 72/2008 [anexo] art. 117 n.º 3 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 117 n.º 5
(vigor 1900-01-01). The segurador's resolução after sinistro may be agreed unless the branch is life, health, credit
and caução or compulsory civil liability, which is lifted by a contrary legal provision or by grandes riscos. The
tomador's is not restricted by n.º 3. -/
def convencionavel117 (parte : Parte) (ramo : RamoSeguro) (grandesRiscos disposicaoLegalContraria : Bool) : Bool :=
  match parte with
  | .tomador => true
  | .segurador => !ramoVedado117 ramo || grandesRiscos || disposicaoLegalContraria

/-- Source: DL 72/2008 [anexo] art. 117 n.º 2 (vigor 1900-01-01). Two sinistros on `d1 ≤ d2` are a "sucessão de
sinistros": within 12 months, or, for an annual contract, within the same anuidade (starting on `inicioAnuidade`), or
as defined by a special regime stipulated for the modality (`regimeEspecial`, which then decides). -/
def presumeSucessaoSinistros117 (anual : Bool) (d1 d2 inicioAnuidade : Date) (regimeEspecial : Option Bool) : Bool :=
  match regimeEspecial with
  | some r => r
  | none =>
    if anual then
      decide (inicioAnuidade.toDays ≤ d1.toDays) && decide (d1.toDays ≤ d2.toDays) &&
        decide (d2.toDays < (somaMeses inicioAnuidade 12).toDays)
    else
      decide (d1.toDays ≤ d2.toDays) && ateMeses d1 d2 12

/-- Source: DL 72/2008 [anexo] art. 117 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 117 n.º 3
(vigor 1900-01-01). A party may resolve the contract after sinistros when the possibility was agreed, there is a
succession of sinistros and the agreement is allowed for that party and branch. -/
def resolucaoAposSinistroPossivel117 (parte : Parte) (ramo : RamoSeguro)
    (grandesRiscos disposicaoLegalContraria clausulaPrevista sucessao : Bool) : Bool :=
  clausulaPrevista && sucessao && convencionavel117 parte ramo grandesRiscos disposicaoLegalContraria

/-- Source: DL 72/2008 [anexo] art. 117 n.º 4 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 117 n.º 5
(vigor 1900-01-01). The resolução is exercised by written declaration within 30 days after the payment or refusal
of payment of the sinistro (`evento`), without retroactive effect. For grandes riscos the form and period do not
apply if `n5AbrangeN4`. -/
def exercicioResolucao117 (grandesRiscos n5AbrangeN4 porEscrito : Bool) (evento declaracao : Date) : Bool :=
  (grandesRiscos && n5AbrangeN4) ||
    (porEscrito && decide (0 ≤ dias evento declaracao) && ateDias evento declaracao 30)

/-! ## Art. 118: livre resolução -/

/-- Who asks for the free resolution. -/
inductive Requerente | tomadorPessoaSingular | tomadorOutro | seguradoDeSeguroDeGrupo
  deriving DecidableEq

/-- Branch of the contract for art. 118 n.º 1 a). -/
inductive RamoLivreResolucao | vida | acidentesPessoais | saude | outro
  deriving DecidableEq

/-- Facts about the contract needed by art. 118. `termo = none` means that it has no fixed end. -/
structure SeguroLR where
  ramo : RamoLivreResolucao
  captacaoAforroEstruturado : Bool
  aDistancia : Bool
  viagemOuBagagem : Bool
  celebracao : Date
  termo : Option Date

/-- Duration of at least six months (a contract without fixed end is treated as lasting that long). -/
def duracaoSeisMesesOuMais (s : SeguroLR) : Bool :=
  match s.termo with
  | none => true
  | some t => decide ((somaMeses s.celebracao 6).toDays ≤ t.toDays)

/-- Duration under one month (a contract without fixed end is not). -/
def duracaoInferiorUmMes (s : SeguroLR) : Bool :=
  match s.termo with
  | none => false
  | some t => decide (t.toDays < (somaMeses s.celebracao 1).toDays)

/-- Source: DL 72/2008 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 118 n.º 3
(vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 118 n.º 4 (vigor 1900-01-01). Days of free resolution, `none`
when there is no right: 30 for life, personal accident and health contracts of six months or more and for structured
savings instruments, otherwise 14 for contracts made at a distance; only the tomador pessoa singular has it, and a
distance contract under one month, or travel or baggage, has none. -/
def prazoLivreResolucao118 (r : Requerente) (s : SeguroLR) : Option Nat :=
  match r with
  | .tomadorPessoaSingular =>
    if s.aDistancia && (s.viagemOuBagagem || duracaoInferiorUmMes s) then none
    else if s.ramo != .outro && duracaoSeisMesesOuMais s then some 30
    else if s.captacaoAforroEstruturado then some 30
    else if s.aDistancia then some 14
    else none
  | _ => none

/-- Source: DL 72/2008 [anexo] art. 118 n.º 2 (vigor 1900-01-01). The days count from the celebration when the tomador
then had all relevant information on paper or another durable medium, otherwise from the reception of the apólice. -/
def inicioContagem118 (informadoNaCelebracao : Bool) (celebracao recepcaoApolice : Date) : Date :=
  if informadoNaCelebracao then celebracao else recepcaoApolice

/-- Source: DL 72/2008 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 118 n.º 5
(vigor 1900-01-01). The resolução is valid when there is a right, it is communicated in writing (paper or other
durable medium) and falls within the days counted from `inicio`. -/
def resolucaoLivreValida118 (prazo : Option Nat) (inicio data : Date) (porEscrito : Bool) : Bool :=
  match prazo with
  | none => false
  | some p => porEscrito && decide (0 ≤ dias inicio data) && ateDias inicio data p

/-- Whole-cent pro rata temporis premium: `premio * min diasRisco diasPeriodo / diasPeriodo`, rounded down. -/
def premioProRata (premio : Cents) (diasPeriodo diasRisco : Nat) : Cents :=
  if diasPeriodo = 0 then 0 else premio * (min diasRisco diasPeriodo : Nat) / (diasPeriodo : Int)

/-- Source: DL 72/2008 [anexo] art. 118 n.º 7 (vigor 1900-01-01). For a contract made at a distance the segurador
has no right to the n.º 6 sums, unless cover began, at the tomador's request, before the end of the period. -/
def temDireitoAPrestacoes118 (aDistancia coberturaIniciadaAPedidoAntesDoTermo : Bool) : Bool :=
  !aDistancia || coberturaIniciadaAPedidoAntesDoTermo

/-- Source: DL 72/2008 [anexo] art. 118 n.º 6 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 118 n.º 7
(vigor 1900-01-01). What the segurador may claim after a free resolution (retroactive): the pro rata premium for the
risk borne, the reasonable medical-exam expenses if the contract charges them to the tomador, and proven
disinvestment costs; nothing if n.º 7 excludes it. -/
def prestacoesSegurador118 (direito : Bool) (premio : Cents) (diasPeriodo diasRisco : Nat)
    (despesasExames : Cents) (examesImputadosAoTomador : Bool) (custosDesinvestimento : Cents) : Cents :=
  if direito then
    premioProRata premio diasPeriodo diasRisco + (if examesImputadosAoTomador then despesasExames else 0) +
      custosDesinvestimento
  else 0

/-! ## Art. 121: prescrição -/

/-- Source: DL 72/2008 [anexo] art. 121 n.º 1 (vigor 1900-01-01). The segurador's right to the
premium is prescribed when `hoje` is after two years from the due date, the end passed from a Sunday
or holiday. -/
def premioPrescrito121 (vencimento hoje : Date) : Bool :=
  decide ((passaFim (somaMeses vencimento 24)).toDays < hoje.toDays)

/-- Source: DL 72/2008 [anexo] art. 121 n.º 2 (vigor 1900-01-01). Other rights are prescribed five years after the
holder knew of the right, or, if earlier, when the ordinary prescription counted from the fact has run
(`prazoOrdinarioMeses` is not in this text). Both ends pass from a Sunday or holiday. -/
def outrosDireitosPrescritos121 (conhecimento facto hoje : Date) (prazoOrdinarioMeses : Nat) : Bool :=
  decide ((passaFim (somaMeses conhecimento 60)).toDays < hoje.toDays) ||
    decide ((passaFim (somaMeses facto prazoOrdinarioMeses)).toDays < hoje.toDays)

/-- Both periods end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : [9, 10].map (fun d => premioPrescrito121 ⟨2024, 3, 8⟩ ⟨2026, 3, d⟩) = [false, true] ∧
    [9, 10].map (fun d =>
      outrosDireitosPrescritos121 ⟨2021, 3, 8⟩ ⟨2020, 1, 1⟩ ⟨2026, 3, d⟩ 240) = [false, true] ∧
    [9, 10].map (fun d =>
      outrosDireitosPrescritos121 ⟨2025, 1, 1⟩ ⟨2006, 3, 8⟩ ⟨2026, 3, d⟩ 240) =
        [false, true] := by
  decide +kernel

/-! ## Art. 132: sobresseguro -/

/-- Source: DL 72/2008 [anexo] art. 132 n.º 1 (vigor 1900-01-01). There is sobresseguro (and the parties may ask for
the reduction of the contract) when the insured capital exceeds the value of the insured interest. -/
def sobresseguro132 (capitalSeguro valorInteresse : Cents) : Bool := decide (valorInteresse < capitalSeguro)

/-- An over-premium paid, with the acquisition cost attributed to it proportionally. -/
structure SobrepremioPago where
  data : Date
  sobrepremio : Cents
  custoAquisicaoProporcional : Cents

/-- The payment was made in the two years before the request. -/
def naJanela132 (pedido : Date) (p : SobrepremioPago) : Bool :=
  decide (p.data.toDays ≤ pedido.toDays) && ateMeses p.data pedido 24

/-- Source: DL 72/2008 [anexo] art. 132 n.º 2 (vigor 1900-01-01). If the tomador or the segurado is in good faith, the
segurador returns the over-premiums paid in the two years before the request, minus the proportional acquisition
costs (not below zero). Nothing when there is no sobresseguro. -/
def restituicaoSobrepremios132 (boaFeTomador boaFeSegurado : Bool) (capitalSeguro valorInteresse : Cents)
    (pedido : Date) (pagos : List SobrepremioPago) : Cents :=
  if (boaFeTomador || boaFeSegurado) && sobresseguro132 capitalSeguro valorInteresse then
    let naJ := pagos.filter (naJanela132 pedido)
    max 0 (naJ.foldr (fun p a => p.sobrepremio - p.custoAquisicaoProporcional + a) 0)
  else 0

/-! ## Art. 164: seguro-caução -/

/-- Source: DL 72/2008 [anexo] art. 164 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 164 n.º 2
(vigor 1900-01-01). In a seguro-caução without a cláusula de inoponibilidade (a clause that stops the segurador from
opposing the invalidity or resolution of the contract for some time), the segurador must tell the segurado that the
premium, or an instalment, was not paid. -/
def deveComunicarFaltaPagamento164 (seguroCaucao haClausulaInoponibilidade faltaPagamento : Bool) : Bool :=
  seguroCaucao && !haClausulaInoponibilidade && faltaPagamento

/-- Source: DL 72/2008 [anexo] art. 164 n.º 1 (vigor 1900-01-01). The period given to the segurado to pay and avoid
the resolution may not exceed 30 days from the due date: `limite` is the last day given. -/
def prazoPagamentoSegurado164Valido (vencimento limite : Date) : Bool := ateDias vencimento limite 30

/-! ## Art. 188: incontestabilidade -/

/-- Source: DL 72/2008 [anexo] art. 188 n.º 1 (vigor 1900-01-01). The period in months after which the segurador may
not rely on negligent omissions: two years, or a shorter agreed period (a longer one has no effect). -/
def prazoIncontestabilidadeMeses188 (convencionadoMeses : Option Nat) : Nat :=
  match convencionadoMeses with
  | some m => min m 24
  | none => 24

/-- Source: DL 72/2008 [anexo] art. 188 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 188 n.º 2
(vigor 1900-01-01). The segurador may not rely on a negligent omission or inexactness in the initial risk declaration
once the period has run after the celebration; for supplementary accident and invalidity cover of a life insurance
this applies only if the contract so provides. -/
def seguradorImpedidoDeInvocar188 (negligente coberturaComplementarAcidenteOuInvalidez previsaoContratualAplica : Bool)
    (celebracao hoje : Date) (convencionadoMeses : Option Nat) : Bool :=
  negligente && (!coberturaComplementarAcidenteOuInvalidez || previsaoContratualAplica) &&
    !ateMeses celebracao hoje (prazoIncontestabilidadeMeses188 convencionadoMeses)

/-! ## Art. 191: suicídio -/

/-- A slice of death capital and when its cover started: the celebration, an increase of capital, or a reinstatement
(the amount is then the cover that is restored). -/
structure Segmento191 where
  inicio : Date
  capital : Cents

/-- Source: DL 72/2008 [anexo] art. 191 n.º 1 (vigor 2009-01-01). Source: DL 72/2008 [anexo] art. 191 n.º 2
(vigor 2009-01-01). A segment is excluded when the suicide happened up to one year after its start (the celebration,
an increase of capital, or the reinstatement) and there is no contrary agreement; the exclusion covers only that
segment. -/
def segmentoExcluido191 (convencaoEmContrario : Bool) (dataSuicidio : Date) (s : Segmento191) : Bool :=
  !convencaoEmContrario && decide (s.inicio.toDays ≤ dataSuicidio.toDays) && ateMeses s.inicio dataSuicidio 12

/-- Source: DL 72/2008 [anexo] art. 191 n.º 2 (vigor 2009-01-01). Death capital payable after a suicide: the
segments already in force on the date, except those excluded. -/
def capitalPagavelSuicidio191 (convencaoEmContrario : Bool) (dataSuicidio : Date) (segs : List Segmento191) : Cents :=
  segs.foldr (fun s a =>
    (if decide (s.inicio.toDays ≤ dataSuicidio.toDays) && !segmentoExcluido191 convencaoEmContrario dataSuicidio s
     then s.capital else 0) + a) 0

/-! ## Arts. 202 and 204: premium -/

/-- What the segurador's notice of the premium indicates. -/
structure AvisoPremio where
  indicaMontante : Bool
  indicaForma : Bool
  indicaLugar : Bool

/-- Source: DL 72/2008 [anexo] art. 202 n.º 2 (vigor 1900-01-01). The segurador's notice is valid when it states the
amount, form and place of payment and is sent at least 30 days before the due date. -/
def avisoPremioValido202 (a : AvisoPremio) (envio vencimento : Date) : Bool :=
  a.indicaMontante && a.indicaForma && a.indicaLugar && decide (30 ≤ dias envio vencimento)

/-- Source: DL 72/2008 [anexo] art. 202 n.º 1 (vigor 1900-01-01). The tomador pays on the agreed date: read as paid on
or before the due date. -/
def pagamentoNaData202 (pagamento vencimento : Date) : Bool := decide (pagamento.toDays ≤ vencimento.toDays)

/-- Source: DL 72/2008 [anexo] art. 204 n.º 1 (vigor 1900-01-01). The segurador's call to the irrevocable beneficiary
to pay in place of the tomador is in time when made within 30 days of `inicio` (the statute does not say from
when; the due date is the natural reading). -/
def interpelacaoBeneficiarioEmTempo204 (inicio interpelacao : Date) : Bool :=
  decide (0 ≤ dias inicio interpelacao) && ateDias inicio interpelacao 30

/-- Source: DL 72/2008 [anexo] art. 204 n.º 2 (vigor 1900-01-01). The segurador may oppose to the irrevocable
beneficiary the consequences agreed for non-payment unless it did not call the beneficiary in time. -/
def podeOporFaltaPagamentoAoBeneficiario204 (beneficioIrrevogavel premioPago interpelouEmTempo : Bool) : Bool :=
  !(beneficioIrrevogavel && !premioPago && !interpelouEmTempo)

/-! ## Art. 206: instrumentos de captação de aforro estruturados -/

/-- Source: DL 72/2008 [anexo] art. 206 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 206 n.º 2
(vigor 1900-01-01). A contract is a structured savings instrument if it is linked to investment funds, or if a
regulatory norm of the supervisor qualifies it and it has the n.º 1 characteristics (`caracteristicasN1`). -/
def eInstrumentoAforroEstruturado206 (ligadoAFundosInvestimento normaRegulamentarQualifica caracteristicasN1 : Bool) :
    Bool :=
  ligadoAFundosInvestimento || (normaRegulamentarQualifica && caracteristicasN1)

/-- The contents n.º 3 requires of the apólice. -/
structure Clausulas206 where
  valorReferencia : Bool
  direitosLiquidacaoFundoOuEliminacaoUnidadeConta : Bool
  informacaoSobreEvolucaoValorReferencia : Bool
  condicoesLiquidacaoResgate : Bool
  periodicidadeInformacaoCarteira : Bool

/-- Source: DL 72/2008 [anexo] art. 206 n.º 3 (vigor 1900-01-01). The apólice of an investment-fund-linked insurance
contains all five clauses a) to e). -/
def clausulas206Completas (c : Clausulas206) : Bool :=
  c.valorReferencia && c.direitosLiquidacaoFundoOuEliminacaoUnidadeConta && c.informacaoSobreEvolucaoValorReferencia &&
    c.condicoesLiquidacaoResgate && c.periodicidadeInformacaoCarteira

/-! ## Art. 208: capitalização, documento escrito -/

/-- Whether the operation is a single-payment one, and whether it shares in results. -/
structure OperacaoCapitalizacao where
  prestacaoUnica : Bool
  participacaoNosResultados : Bool
  expressaEmUnidadesConta : Bool
  titulosNominativos : Bool

/-- The items of n.º 1 present in the general and special conditions. -/
structure CondicoesGerais208 where
  identificacaoPartes : Bool
  capitalGarantidoEValoresResgate : Bool
  prestacoesDoSubscritor : Bool
  encargos : Bool
  indicacaoParticipacaoResultados : Bool
  formaCalculoDistribuicaoResultados : Bool
  direitoAInformacao : Bool
  inicioEDuracao : Bool
  condicoesResgate : Bool
  formaTransmissao : Bool
  regimeDestruicaoPerdaExtravio : Bool
  condicoesCessacaoPorIniciativa : Bool
  leiAplicavelEArbitragem : Bool

/-- Source: DL 72/2008 [anexo] art. 208 n.º 1 (vigor 2016-01-01). Source: DL 72/2008 [anexo] art. 208 n.º 2
(vigor 2016-01-01). The general and special conditions contain items a) to m); the form of calculation is required
only if the contract shares in results; the right to information in f) is required for single-payment contracts with
participation and for periodic ones; unit-linked contracts also carry the clauses of art. 206 n.º 3. -/
def condicoesGeraisCompletas208 (op : OperacaoCapitalizacao) (c : CondicoesGerais208) (c206 : Clausulas206) : Bool :=
  c.identificacaoPartes && c.capitalGarantidoEValoresResgate && c.prestacoesDoSubscritor && c.encargos &&
  c.indicacaoParticipacaoResultados && (!op.participacaoNosResultados || c.formaCalculoDistribuicaoResultados) &&
  (!((op.prestacaoUnica && op.participacaoNosResultados) || !op.prestacaoUnica) || c.direitoAInformacao) &&
  c.inicioEDuracao && c.condicoesResgate && c.formaTransmissao && c.regimeDestruicaoPerdaExtravio &&
  c.condicoesCessacaoPorIniciativa && c.leiAplicavelEArbitragem &&
  (!op.expressaEmUnidadesConta || clausulas206Completas c206)

/-- The items n.º 4 requires in the particular conditions of the título. -/
structure CondicoesParticulares208 where
  numero : Bool
  capitalContratado : Bool
  datasInicioETermo : Bool
  montanteEDatasPrestacoes : Bool
  taxaTecnicaJuroGarantido : Bool
  participacaoNosResultados : Bool
  subscritorOuDetentor : Bool

/-- Source: DL 72/2008 [anexo] art. 208 n.º 4 (vigor 2016-01-01). The título states items a) to g): the amounts and
dates of the instalments only when periodic, the participation only if there is one, and the subscriber or holder
only for nominative titles. -/
def condicoesParticularesCompletas208 (op : OperacaoCapitalizacao) (p : CondicoesParticulares208) : Bool :=
  p.numero && p.capitalContratado && p.datasInicioETermo && (op.prestacaoUnica || p.montanteEDatasPrestacoes) &&
  p.taxaTecnicaJuroGarantido && (!op.participacaoNosResultados || p.participacaoNosResultados) &&
  (!op.titulosNominativos || p.subscritorOuDetentor)

/-- Source: DL 72/2008 [anexo] art. 208 n.º 5 (vigor 2016-01-01). Source: DL 72/2008 [anexo] art. 208 n.º 6
(vigor 2016-01-01). The conditions are identified on the título issued at celebration, which may be in book-entry
form when regulated by the supervisors. -/
def tituloValido208 (condicoesIdentificadasNoTitulo escritural regulamentadaPelasAutoridades : Bool) : Bool :=
  condicoesIdentificadasNoTitulo && (!escritural || regulamentadaPelasAutoridades)

/-! ## Arts. 216 and 217: health insurance -/

/-- Source: DL 72/2008 [anexo] art. 216 n.º 1 (vigor 1900-01-01). Source: DL 72/2008 [anexo] art. 216 n.º 2
(vigor 1900-01-01). Whether a pre-existing disease known to the insured at celebration is covered at `evento`: it is,
unless excluded by agreement (generically or specifically) or inside an agreed carência of at most 12 months. `none`
when the carência exceeds one year. A disease not known at celebration is outside this article. -/
def doencaPreexistenteCoberta216 (conhecida excluidaPorAcordo : Bool) (carenciaMeses : Nat) (celebracao evento : Date) :
    Option Bool :=
  if 12 < carenciaMeses then none
  else if !conhecida then some true
  else some (!excluidaPorAcordo && !ateMeses celebracao evento carenciaMeses)

/-- Source: DL 72/2008 [anexo] art. 217 n.º 2 (vigor 2022-01-01). The segurador was informed of the disease within 30
days after the end of the contract, unless there was a justo impedimento. -/
def informadoEmTempo217 (fimContrato informacao : Date) (justoImpedimento : Bool) : Bool :=
  justoImpedimento || decide (dias fimContrato informacao ≤ 30)

/-- Source: DL 72/2008 [anexo] art. 217 n.º 1 (vigor 2022-01-01). After a non-renewal of the contract or cover, if a
later contract does not cover the risk proportionally, the segurador may not refuse, in the next two years and until
the capital insured in the last period is used up, benefits for a disease manifested, or another fact that happened,
during the contract and that the insurance covers, provided it was informed in time. Returns the most it must pay now
(`capital - jaPago`, not below zero), or `none` if the rule does not bind it. -/
def prestacaoDevida217 (naoRenovado riscoCobertoPorContratoPosterior factoNaVigencia coberto informado : Bool)
    (fimContrato pedido : Date) (capitalSeguro jaPago : Cents) : Option Cents :=
  if naoRenovado && !riscoCobertoPorContratoPosterior && factoNaVigencia && coberto && informado &&
      decide (fimContrato.toDays ≤ pedido.toDays) && ateMeses fimContrato pedido 24 && decide (jaPago < capitalSeguro)
  then some (capitalSeguro - jaPago) else none

/-! ## Theorems -/

/-- Art. 113 and art. 114 n.º 5 partition the automatically renewed contracts: below five years the limits never
apply, from five years they always do. -/
theorem prorrogacaoAutomatica_particao (m : Nat) :
    liberdadeDenunciaIntacta113 (.determinada m true) = !limitesDenunciaAplicam114 (.determinada m true) := by
  by_cases h : m < 60
  · have h' : ¬ 60 ≤ m := by omega
    simp [liberdadeDenunciaIntacta113, limitesDenunciaAplicam114, h, h']
  · have h' : 60 ≤ m := by omega
    simp [liberdadeDenunciaIntacta113, limitesDenunciaAplicam114, h, h']

/-- A contract with a short initial period and automatic renewal can always be denounced, whatever the
circumstances (art. 113). -/
theorem contratoCurto_sempreDenunciavel (m : Nat) (h : m < 60) (c : CircunstanciasDenuncia) :
    denunciaPermitida114 (.determinada m true) c = true := by
  simp [denunciaPermitida114, limitesDenunciaAplicam114]
  omega

/-- A contract without determined duration that was made to last until a fact can never be denounced. -/
theorem ateFacto_naoDenunciavel (c : CircunstanciasDenuncia) (h : c.contratoAteFacto = true) :
    denunciaPermitida114 .indeterminada c = false := by
  simp [denunciaPermitida114, limitesDenunciaAplicam114, natureza114, h]

/-- The presumption of abuse bars the denúncia of a contract without determined duration unless it is rebutted. -/
theorem presuncaoAbuso_impede (c : CircunstanciasDenuncia) (h : c.iminenciaSinistro = true)
    (h2 : c.presuncaoIlidida = false) : denunciaPermitida114 .indeterminada c = false := by
  simp [denunciaPermitida114, limitesDenunciaAplicam114, abusiva114, h, h2]

/-- In a contract of five years or more, 90 days of notice (art. 115 n.º 2) contain the 30 days of n.º 1 when the date
of the prorrogação is the date of termo: n.º 1 is then redundant. -/
theorem aviso90_implica_aviso30 (m : Nat) (a : Bool) (escrita : Bool) (envio termo : Date)
    (h : avisoPrevio115n2 (.determinada m a) envio termo = true) (hm : 60 ≤ m) :
    denunciaEmTempo115 (.determinada m a) escrita envio (some termo) termo = escrita := by
  simp [denunciaEmTempo115, avisoPrevio115n1, avisoPrevio115n2, hm] at *
  have h1 : (30 : Int) ≤ dias envio termo := by omega
  simp [h, h1]

/-- The segurador's resolução after sinistro is never allowed in a life, health, credit and caução or compulsory
civil liability insurance, unless it is a grande risco or the law says otherwise. -/
theorem seguradorRamoVedado (ramo : RamoSeguro) (h : ramoVedado117 ramo = true) :
    convencionavel117 .segurador ramo false false = false := by
  simp [convencionavel117, h]

/-- The two readings of art. 117 n.º 5 differ: for grandes riscos a declaration sent long after the 30 days is valid
only if n.º 5 also lifts the period of n.º 4. -/
theorem n5_duas_leituras :
    exercicioResolucao117 true true true ⟨2024, 1, 1⟩ ⟨2024, 6, 1⟩ = true ∧
    exercicioResolucao117 true false true ⟨2024, 1, 1⟩ ⟨2024, 6, 1⟩ = false := by decide

/-- Outside grandes riscos the declaration must be in writing and within 30 days, whatever the reading. -/
theorem fora_grandesRiscos_prazo30 (b : Bool) (escrita : Bool) (e d : Date) :
    exercicioResolucao117 false b escrita e d = (escrita && decide (0 ≤ dias e d) && ateDias e d 30) := by
  simp [exercicioResolucao117]

/-- Only the tomador pessoa singular has a right of free resolution; an insured person in a group insurance never has
one (art. 118 n.º 1 and 3). -/
theorem seguradoGrupo_semLivreResolucao (s : SeguroLR) : prazoLivreResolucao118 .seguradoDeSeguroDeGrupo s = none := rfl

/-- A distance contract of a life, accident or health branch lasting six months or more has 30 days, not 14: alínea a)
takes precedence over alínea c). -/
theorem distancia_vida_30dias (s : SeguroLR) (hd : s.aDistancia = true) (hr : s.ramo = .vida)
    (hv : s.viagemOuBagagem = false) (h6 : duracaoSeisMesesOuMais s = true) (h1 : duracaoInferiorUmMes s = false) :
    prazoLivreResolucao118 .tomadorPessoaSingular s = some 30 := by
  simp [prazoLivreResolucao118, hd, hr, hv, h6, h1]

/-- A distance contract of travel or baggage has no free resolution, even if it is also a contract of one of the
branches of alínea a) (art. 118 n.º 4, read literally). -/
theorem viagem_aDistancia_semLivreResolucao (s : SeguroLR) (hd : s.aDistancia = true) (hv : s.viagemOuBagagem = true) :
    prazoLivreResolucao118 .tomadorPessoaSingular s = none := by
  simp [prazoLivreResolucao118, hd, hv]

/-- Being informed on paper at the celebration can only shorten the time to resolve, when the apólice is received on or
after the celebration: the window then ends earlier than if counted from reception (art. 118 n.º 2). -/
theorem informado_encurta_janela (c r : Date) (h : c.toDays ≤ r.toDays) (n : Nat) :
    (inicioContagem118 true c r).toDays + n ≤ (inicioContagem118 false c r).toDays + n := by
  simp [inicioContagem118]
  omega

/-- A distance contract without cover started at the tomador's request gives the segurador nothing (art. 118 n.º 7). -/
theorem distancia_sem_cobertura_nada (premio : Cents) (dp dr : Nat) (ex : Cents) (b : Bool) (cd : Cents) :
    prestacoesSegurador118 (temDireitoAPrestacoes118 true false) premio dp dr ex b cd = 0 := by
  simp [temDireitoAPrestacoes118, prestacoesSegurador118]

/-- The pro rata premium never exceeds the premium for the period. -/
theorem premioProRata_le (premio : Cents) (dp dr : Nat) (h : 0 ≤ premio) : premioProRata premio dp dr ≤ premio := by
  unfold premioProRata
  split
  · exact h
  · rename_i hdp
    have hp : (0 : Int) < dp := by omega
    have hm : ((min dr dp : Nat) : Int) ≤ dp := by omega
    apply Int.ediv_le_of_le_mul hp
    exact Int.mul_le_mul_of_nonneg_left hm h

/-- A convention longer than two years has no effect on the period of incontestabilidade (art. 188 n.º 1). -/
theorem incontestabilidade_nunca_mais_de_24 (c : Option Nat) : prazoIncontestabilidadeMeses188 c ≤ 24 := by
  cases c <;> simp [prazoIncontestabilidadeMeses188, Nat.min_le_right]

/-- The supplementary accident and invalidity cover of a life insurance is not protected by incontestabilidade unless
the contract says so (art. 188 n.º 2). -/
theorem complementar_sem_previsao (n : Bool) (c h : Date) (p : Option Nat) :
    seguradorImpedidoDeInvocar188 n true false c h p = false := by
  simp [seguradorImpedidoDeInvocar188]

/-- The suicide exclusion never pays more than the capital in force, when no capital is negative. -/
theorem suicidio_nao_excede_total (conv : Bool) (d : Date) (segs : List Segmento191)
    (h : ∀ s ∈ segs, 0 ≤ s.capital) :
    capitalPagavelSuicidio191 conv d segs ≤ segs.foldr (fun s a => s.capital + a) 0 := by
  induction segs with
  | nil => simp [capitalPagavelSuicidio191]
  | cons s t ih =>
    have hs := h s (by simp)
    have ih' := ih (fun x hx => h x (by simp [hx]))
    simp only [capitalPagavelSuicidio191, List.foldr_cons] at ih' ⊢
    split <;> simp_all
    all_goals exact Int.le_trans ih' (Int.le_add_of_nonneg_left hs)

/-- Example for art. 191 n.º 2: a death by suicide eleven months after an increase of capital, but three years after
the celebration, pays the original capital (100 000 cents) and not the increase (50 000 cents). -/
theorem suicidio_so_exclui_o_acrescimo :
    capitalPagavelSuicidio191 false ⟨2027, 5, 1⟩ [⟨⟨2024, 5, 1⟩, 100000⟩, ⟨⟨2026, 6, 1⟩, 50000⟩] = 100000 := by decide

/-- With a contrary agreement the whole capital in force is paid. -/
theorem suicidio_convencao_paga_tudo :
    capitalPagavelSuicidio191 true ⟨2024, 6, 1⟩ [⟨⟨2024, 5, 1⟩, 100000⟩] = 100000 := by decide

/-- A carência of more than one year is not allowed (art. 216 n.º 2). -/
theorem carencia_acima_de_um_ano (conhecida excl : Bool) (m : Nat) (h : 12 < m) (c e : Date) :
    doencaPreexistenteCoberta216 conhecida excl m c e = none := by
  simp [doencaPreexistenteCoberta216, h]

/-- Inside an agreed carência (at most one year) a known pre-existing disease is not covered (art. 216 n.º 2). -/
theorem dentro_da_carencia_nao_coberta (m : Nat) (hm : m ≤ 12) (c e : Date) (h : ateMeses c e m = true) :
    doencaPreexistenteCoberta216 true false m c e = some false := by
  simp [doencaPreexistenteCoberta216, Nat.not_lt.mpr hm, h]

end Law.Acts.DL_72_2008.P002
