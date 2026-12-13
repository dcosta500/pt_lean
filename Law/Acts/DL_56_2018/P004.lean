import Law.Common

/-!
# Regime Geral dos Organismos de Investimento Coletivo (DL 56/2018, anexo II), batch 004

## Articles formalized
148 (assets issued by related entities), 150 (reporting of transactions), 151 (exceptional situations), 159 (content of
the management regulation: the two numeric/ordering rules), 160 (annual and half-yearly reports: deadlines), 161
(contents of the reports: the conditional duties), 169 (money market instruments), 172 (eligible assets of UCITS),
174 (borrowing), 175 (acquisition caps and prohibited operations), 176 (limits per entity), 177 (limits per
collective investment undertaking), 178 (index-tracking UCITS), 179 (feeder and master UCITS), 180 (authorization of the
feeder).

## Modelling choices and readings
* Percentages are `Law.Rate` (milli-percent); `atMostPct x base r` is `x ≤ r % of base`, exactly. Amounts are cents.
  "Não pode ... em valor superior a" is read as `≤`, "mais de" the same.
* Days "úteis" (art. 150) are business-day numbers (`Nat`) supplied by the caller; the calendar is not modelled.
* "Seis meses" and "um ano" are added with `addMonths`; if the day does not exist in the target month the last day of
  that month is used (the text does not say). "Nos primeiros seis meses" (art. 151 n.º 3) is read as up to and
  including the same day six months after the start (`addMonths start 6`).
* Facts left to judgment are `Bool` inputs (prudential equivalence, adequate information, liquidity, ...).
* Art. 172 n.º 1 c): the conditions i) to v) are read as applying to every undertaking in the sub-paragraph (OICVM of
  other Member States and other OIC), as v) speaks of "tais OICVM ou outros organismos".
  Art. 172 n.º 1 d): "susceptíveis de mobilização antecipada" is read as applying to both on-demand and term deposits.
  Art. 172 n.º 1 b): admission within one year is also met when it has not yet happened but the year has not ended.
  Art. 172 n.º 2: the categories a) to d) are read as satisfying the "emissão ou emitente regulamentado" element of
  n.º 1 f) when their own requirements are met.
* Art. 174 n.º 3: the joint 15 % ceiling is applied only when the constitutive documents foresee borrowing under n.ºs 1
  and 2; the text does not say what happens otherwise (then only the two 10 % limits apply).
* Art. 175 n.º 3 is applied to all four limits of n.º 1. Art. 175 n.º 5 ("alínea c) do mesmo número") is read as the
  instruments listed in n.º 4 c).
* Art. 176: one record per entity (already consolidated by group, n.º 13). Holdings with the raised limits of n.ºs 5 and 6
  are kept apart from ordinary holdings: the ordinary part is capped at 10 %, the total at the raised limit. The 40 %
  of n.º 3 counts the ordinary part only (n.º 9); covered bonds above 5 % per issuer are capped together at 80 % (n.º 6).
  N.º 8 (20 %) does not apply to entities with n.º 5 or n.º 6 holdings ("sem prejuízo"); n.º 10 (35 % of the assets,
  not of the net asset value) applies to all.
* Art. 160: the half-yearly period is given by its end date as input; the fixed 31 December of n.º 1 a) is the
  calendar-year case.

## Findings
None.

## Left out
Art. 148 "direta ou indiretamente" (direct and indirect holdings count alike). Art. 159 n.ºs 1, 2 (except f iii),
3 (except f), 4 (lists of required content with no condition to decide). Art. 161 n.º 1, 2, 5, 7, 8, 9 (lists of
contents and audit scope). Art. 172 n.º 9, art. 174 n.º 4 (permissions without condition, encoded only as stated).
Art. 176 n.ºs 15 to 17 (CMVM, Banco de Portugal and issuers' communications). Art. 179 n.º 5 b), n.º 6 (reference to
other provisions). Art. 180 n.º 2 beyond "all requirements met" (the content of the requirements is in the section).
-/

namespace Law.Acts.DL_56_2018.P004

open Law

/-- `x` is at most `r` milli-percent of `base` (exact). -/
def atMostPct (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≤ r * base)

/-- Sum of a list of amounts. -/
def total (l : List Cents) : Cents := l.foldl (· + ·) 0

/-- Calendar months added to a date; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` lies between `start` and `start + n` (business-day or day numbers), both ends included. -/
def within (start n d : Nat) : Bool := start ≤ d && d ≤ start + n

/-! ## Art. 148 — assets not eligible (entities of art. 147 n.º 1) -/

/-- How a person holds a financial instrument (art. 148 n.º 2). -/
structure Detencao where
  titularidade : Bool
  usufruto : Bool
  poderDeAdministrarOuDispor : Bool
  realBeneficiarioDosFrutos : Bool
  poderDeFactoSobreOsFrutos : Bool

/-- Art. 148 n.º 2: holding covers ownership, usufruct, power to manage or dispose, and, failing these, being the real
beneficiary of the fruits or being able in fact to dispose of or manage them. -/
def Detencao.detem (d : Detencao) : Bool :=
  d.titularidade || d.usufruto || d.poderDeAdministrarOuDispor || d.realBeneficiarioDosFrutos || d.poderDeFactoSobreOsFrutos

/-- A position of the undertaking in an asset. -/
structure Posicao148 where
  valor : Cents
  /-- issued or guaranteed by one of the entities in alíneas a) to h) of art. 147 n.º 1 -/
  entidadeArt147 : Bool
  detencao : Detencao
  /-- component of an index underlying a derivative, excluded by art. 176 n.º 18 -/
  excluidaPorIndice : Bool

/-- Value held in assets of the entities of art. 147 n.º 1. -/
def valorDetidoArt148 (ps : List Posicao148) : Cents :=
  total ((ps.filter fun p => p.entidadeArt147 && p.detencao.detem && !p.excluidaPorIndice).map (·.valor))

/-- Source: DL 56/2018 [anexo2] art. 148 n.º 1 (vigor 1900-01-01). Holdings issued or guaranteed by the related entities of art. 147 n.º 1 may not exceed 20 % of the net asset value. -/
def art148n1Cumprido (ps : List Posicao148) (vlg : Cents) : Bool :=
  atMostPct (valorDetidoArt148 ps) vlg 20000

/-- Source: DL 56/2018 [anexo2] art. 148 n.º 2 (vigor 1900-01-01). What counts as holding an instrument for art. 148. -/
def art148n2Detem (d : Detencao) : Bool := d.detem

/-! ## Art. 150 — reporting of transactions -/

/-- Who made the transaction (art. 150 n.º 1). -/
inductive Autor150 where
  | proprio | conjuge | dependenteEconomico | sociedadeDominada | outro
  deriving DecidableEq, Repr

/-- What was traded (art. 150 n.º 1). -/
inductive Instrumento150 where
  | unidadesDeOICGeridoPelaEntidade | acoesOuValoresComDireitoAAquisicao | outro
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 150 n.º 1 (vigor 1900-01-01). A director or investment decision-maker must report acquisitions and disposals by himself, spouse, economic dependants and controlled companies of such units, shares or securities. -/
def art150n1Aplica (a : Autor150) (i : Instrumento150) : Bool := a != .outro && i != .outro

/-- Source: DL 56/2018 [anexo2] art. 150 n.º 1 (vigor 1900-01-01). The report to the manager is made within five business days of the acquisition or disposal. -/
def art150n1PrazoCumprido (diaUtilOperacao diaUtilComunicacao : Nat) : Bool :=
  within diaUtilOperacao 5 diaUtilComunicacao

/-- Source: DL 56/2018 [anexo2] art. 150 n.º 2 (vigor 1900-01-01). The manager forwards the information to the CMVM within three business days of receiving it. -/
def art150n2PrazoCumprido (diaUtilRececao diaUtilEnvio : Nat) : Bool :=
  within diaUtilRececao 3 diaUtilEnvio

/-- From the transaction to the CMVM, if both steps comply, at most eight business days pass. -/
theorem art150_cadeia_max_8 (op com rec env : Nat) (h1 : art150n1PrazoCumprido op com = true)
    (hrec : com ≤ rec) (h2 : art150n2PrazoCumprido rec env = true) : env ≤ op + 8 + (rec - com) := by
  simp [art150n1PrazoCumprido, art150n2PrazoCumprido, within] at h1 h2
  omega

/-- With same-day receipt the chain is at most eight business days. -/
theorem art150_cadeia_max_8_mesmo_dia (op com env : Nat) (h1 : art150n1PrazoCumprido op com = true)
    (h2 : art150n2PrazoCumprido com env = true) : env ≤ op + 8 := by
  simp [art150n1PrazoCumprido, art150n2PrazoCumprido, within] at h1 h2
  omega

/-! ## Art. 151 — exceptional situations -/

/-- Why a limit was exceeded (art. 151 n.º 1). -/
inductive CausaExcesso where
  | direitoDeSubscricaoOuConversao | alheiaAVontadeDaGestora | outra
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 151 n.º 1 (vigor 1900-01-01). The investment limits may be exceeded through subscription or conversion rights, or for reasons beyond the manager's will, as defined in CMVM regulation. -/
def art151n1ExcessoAdmitido (causa : CausaExcesso) (regulamentoCMVMAdmite : Bool) : Bool :=
  causa != .outra && regulamentoCMVMAdmite

/-- Source: DL 56/2018 [anexo2] art. 151 n.º 2 (vigor 1900-01-01). Regularisation of the situation must be the priority and is due within six months. -/
def art151n2PrazoRegularizacao (ocorrencia : Date) : Date := addMonths ocorrencia 6

/-- The situation is regularised within the six months. -/
def art151n2Regularizado (ocorrencia regularizacao : Date) : Bool :=
  ocorrencia ≤ regularizacao && regularizacao ≤ art151n2PrazoRegularizacao ocorrencia

/-- Source: DL 56/2018 [anexo2] art. 151 n.º 3 (vigor 1900-01-01). The limits may be exceeded during the first six months of activity of the undertaking. -/
def art151n3PrimeirosSeisMeses (inicioAtividade dia : Date) : Bool :=
  inicioAtividade ≤ dia && dia ≤ addMonths inicioAtividade 6

/-- An excess is lawful if it has an admitted cause (n.º 1) or falls in the first six months (n.º 3). -/
def art151ExcessoLicito (causa : CausaExcesso) (regulamentoCMVMAdmite : Bool) (inicioAtividade dia : Date) : Bool :=
  art151n1ExcessoAdmitido causa regulamentoCMVMAdmite || art151n3PrimeirosSeisMeses inicioAtividade dia

/-- The clamp: six months after 31 August is the last day of February. -/
theorem art151_fim_de_mes : art151n2PrazoRegularizacao ⟨2025, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 159 — management regulation (two decidable rules) -/

/-- Source: DL 56/2018 [anexo2] art. 159 n.º 2 f) iii) (vigor 1900-01-01). The investment policy must identify the entities in which the undertaking plans to invest more than 35 % of its net asset value. -/
def art159n2fiiiDeveIdentificar (maxPrevistoNumaEntidade : Rate) : Bool := decide (35000 < maxPrevistoNumaEntidade)

/-- Source: DL 56/2018 [anexo2] art. 159 n.º 3 f) (vigor 1900-01-01). In a closed-end undertaking the redemption period may not overlap the subscription period (an open-ended redemption period has no end). -/
def art159n3fSemSobreposicao (subIni subFim reembIni : Date) (reembFim : Option Date) : Bool :=
  !(reembIni ≤ subFim && (match reembFim with | none => true | some f => subIni ≤ f))

/-- An open-ended redemption period that starts on the last day of subscription overlaps. -/
theorem art159_reembolso_no_ultimo_dia :
    art159n3fSemSobreposicao ⟨2025,1,1⟩ ⟨2025,3,31⟩ ⟨2025,3,31⟩ none = false := by decide

/-! ## Art. 160 — annual and half-yearly reports: deadlines -/

/-- Source: DL 56/2018 [anexo2] art. 160 n.º 2 a) (vigor 1900-01-01). The annual report is communicated and published within four months of the end of the financial year. -/
def art160n2aPrazoAnual (fimExercicio : Date) : Date := addMonths fimExercicio 4

/-- Source: DL 56/2018 [anexo2] art. 160 n.º 2 b) (vigor 1900-01-01). The half-yearly report is communicated and published within two months of the end of the first half of the year. -/
def art160n2bPrazoSemestral (fimSemestre : Date) : Date := addMonths fimSemestre 2

/-- Communication and publication both within the deadline. -/
def art160n2Cumprido (prazo comunicacao publicacao : Date) : Bool :=
  comunicacao ≤ prazo && publicacao ≤ prazo

/-- Source: DL 56/2018 [anexo2] art. 160 n.º 1 b) and n.º 3 (vigor 1900-01-01). The half-yearly report is due, except for OIA of private subscription or aimed only at professional investors. -/
def art160n3SemestralDevido (eOIA subscricaoParticular exclusivamenteProfissionais : Bool) : Bool :=
  !(eOIA && (subscricaoParticular || exclusivamenteProfissionais))

/-- Calendar year: the annual deadline is 30 April of the next year. -/
theorem art160_anual_ano_civil (y : Nat) : art160n2aPrazoAnual ⟨y, 12, 31⟩ = ⟨y + 1, 4, 30⟩ := by
  simp only [art160n2aPrazoAnual, addMonths]
  have h1 : (y * 12 + (12 - 1) + 4) / 12 = y + 1 := by omega
  have h2 : (y * 12 + (12 - 1) + 4) % 12 = 3 := by omega
  rw [h1, h2]
  simp [Date.daysInMonth]

/-- Calendar year: the half-yearly deadline is 30 August (the day corresponding to the end of June). -/
theorem art160_semestral_ano_civil (y : Nat) : art160n2bPrazoSemestral ⟨y, 6, 30⟩ = ⟨y, 8, 30⟩ := by
  simp only [art160n2bPrazoSemestral, addMonths]
  have h1 : (y * 12 + (6 - 1) + 2) / 12 = y := by omega
  have h2 : (y * 12 + (6 - 1) + 2) % 12 = 7 := by omega
  rw [h1, h2]
  simp [Date.daysInMonth]

/-! ## Art. 161 — reports: conditional duties -/

/-- Source: DL 56/2018 [anexo2] art. 161 n.º 3 (vigor 1900-01-01). If interim income is distributed, the half-yearly report must state the result net of taxes and the income paid or payable. -/
def art161n3SemestralIndicaResultado (distribuiuRendimentoIntercalar : Bool) : Bool := distribuiuRendimentoIntercalar

/-- Source: DL 56/2018 [anexo2] art. 161 n.º 4 (vigor 1900-01-01). The annual report must identify and justify deviations from the voting policy when, over all undertakings managed, more than 1 % of the issuer's voting rights is exceeded. -/
def art161n4DeveJustificarDesvio (houveDesvio : Bool) (direitosDeVotoDosOICGeridos votosTotaisDaEmitente : Nat) : Bool :=
  houveDesvio && decide (votosTotaisDaEmitente < 100 * direitosDeVotoDosOICGeridos)

/-- Source: DL 56/2018 [anexo2] art. 161 n.º 6 (vigor 1900-01-01). An OIA that publishes the annual report of art. 245 CVM owes investors the information of n.ºs 1 and 2 only if it complements that report and they ask for it; otherwise it is owed. -/
def art161n6InformacaoDevida (publicaRelatorio245CVM complementar solicitada : Bool) : Bool :=
  if publicaRelatorio245CVM then complementar && solicitada else true

/-- Source: DL 56/2018 [anexo2] art. 161 n.º 2 c) (vigor 1900-01-01). The extra remuneration disclosures of alínea c) apply to OICVM only. -/
def art161n2cAplica (eOICVM : Bool) : Bool := eOICVM

/-! ## Art. 169 — money market instruments -/

/-- A financial instrument to be classified under art. 169. Days are calendar days. -/
structure InstrumentoMM where
  transmissivel : Bool
  vencimentoNaEmissao : Nat
  prazoResidualNaAquisicao : Nat
  /-- days between periodic yield adjustments, if there are any -/
  periodoDeAjustamento : Option Nat
  perfilDeRiscoEquivalente : Bool
  /-- n.º 4: can be sold at limited cost in a suitably short time -/
  liquidoPorJuizo : Bool
  /-- n.º 5: accurate and reliable valuation systems exist -/
  avaliacaoExataPorJuizo : Bool
  admitidoOuNegociadoEmMercadoRegulado : Bool
  gestoraTemInformacaoContraria : Bool

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 2 (vigor 1900-01-01). Normally traded on the money market: maturity at issue of at most 397 days, or less than 397 days to maturity at acquisition. -/
def art169n2NormalmenteNegociado (i : InstrumentoMM) : Bool :=
  decide (i.vencimentoNaEmissao ≤ 397) || decide (i.prazoResidualNaAquisicao < 397)

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 3 (vigor 1900-01-01). Also money market instruments: periodic yield adjustment at least every 397 days, or a risk profile matching such instruments. -/
def art169n3AindaConsiderado (i : InstrumentoMM) : Bool :=
  (match i.periodoDeAjustamento with | none => false | some p => decide (p ≤ 397)) || i.perfilDeRiscoEquivalente

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 6 (vigor 1900-01-01). Liquidity and valuation criteria are presumed met by instruments normally traded on the money market that are admitted to or traded on a regulated market, unless the manager has contrary information. -/
def art169n6Presuncao (i : InstrumentoMM) : Bool :=
  art169n2NormalmenteNegociado i && i.admitidoOuNegociadoEmMercadoRegulado && !i.gestoraTemInformacaoContraria

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 4 (vigor 1900-01-01). Liquid: can be sold at limited cost in a suitably short time (judgment, or the presumption of n.º 6). -/
def art169n4Liquido (i : InstrumentoMM) : Bool := i.liquidoPorJuizo || art169n6Presuncao i

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 5 (vigor 1900-01-01). Value accurately determinable at any time (judgment, or the presumption of n.º 6). -/
def art169n5ValorDeterminavel (i : InstrumentoMM) : Bool := i.avaliacaoExataPorJuizo || art169n6Presuncao i

/-- Source: DL 56/2018 [anexo2] art. 169 n.º 1 (vigor 1900-01-01). Money market instrument: transferable, normally traded on the money market (n.ºs 2, 3), liquid and accurately valued. -/
def art169n1InstrumentoMercadoMonetario (i : InstrumentoMM) : Bool :=
  i.transmissivel && (art169n2NormalmenteNegociado i || art169n3AindaConsiderado i)
    && art169n4Liquido i && art169n5ValorDeterminavel i

/-- The limits differ at 397 days: issued at 397 days qualifies, bought with 397 days left (issued at 400) does not. -/
theorem art169_limiar_397 :
    art169n2NormalmenteNegociado ⟨true, 397, 397, none, false, false, false, false, false⟩ = true ∧
    art169n2NormalmenteNegociado ⟨true, 400, 397, none, false, false, false, false, false⟩ = false := by decide

/-- A regulated-market instrument maturing within 397 days with no contrary information needs no judgment inputs. -/
theorem art169_presuncao_basta (v r : Nat) (hv : v ≤ 397) :
    art169n1InstrumentoMercadoMonetario ⟨true, v, r, none, false, false, false, true, false⟩ = true := by
  simp [art169n1InstrumentoMercadoMonetario, art169n4Liquido, art169n5ValorDeterminavel, art169n6Presuncao,
    art169n2NormalmenteNegociado, hv]

/-! ## Art. 172 — eligible assets of UCITS -/

/-- Art. 172 n.º 1 a): securities and money market instruments on regulated markets. -/
structure ValorMobiliarioMercado where
  /-- i) admitted to or traded on a regulated market of a Member State -/
  mercadoRegulamentadoEstadoMembro : Bool
  /-- ii) admitted to or traded on a regulated market of a third country (regular, recognised, open) -/
  mercadoRegulamentadoPaisTerceiro : Bool
  escolhaAutorizadaPelaCMVM : Bool
  escolhaPrevistaNosDocumentosConstitutivos : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 a) (vigor 1900-01-01). Securities and money market instruments on a regulated market of a Member State, or of a third country if the choice is authorised by the CMVM or foreseen in the constitutive documents. -/
def art172n1a (v : ValorMobiliarioMercado) : Bool :=
  v.mercadoRegulamentadoEstadoMembro
    || (v.mercadoRegulamentadoPaisTerceiro && (v.escolhaAutorizadaPelaCMVM || v.escolhaPrevistaNosDocumentosConstitutivos))

/-- Art. 172 n.º 1 b): recently issued securities. -/
structure ValorRecente where
  compromissoDePedirAdmissaoNasCondicoesDeEmissao : Bool
  dataDeEmissao : Date
  /-- date of admission to a market of alínea a), if it has happened -/
  dataDeAdmissao : Option Date

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 b) (vigor 1900-01-01). Recently issued securities whose issue terms include the commitment to apply for admission, obtained within one year of issue (checked at `hoje`). -/
def art172n1b (v : ValorRecente) (hoje : Date) : Bool :=
  v.compromissoDePedirAdmissaoNasCondicoesDeEmissao
    && (match v.dataDeAdmissao with
        | some d => d ≤ addMonths v.dataDeEmissao 12
        | none => hoje ≤ addMonths v.dataDeEmissao 12)

/-- Art. 172 n.º 1 c): units of other undertakings. -/
structure UnidadesDeOIC where
  /-- OICVM authorised under this regime or the UCITS Directive, or other OIC -/
  tipoAbrangido : Bool
  investeNosAtivosDaSubsecao : Bool
  supervisaoEquivalenteComCooperacao : Bool
  protecaoEquivalenteDosParticipantes : Bool
  relatorioAnualESemestral : Bool
  /-- documents forbid investing more than 10 % of assets in units of other undertakings -/
  documentosLimitamA10PctEmOutrosOIC : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 c) (vigor 1900-01-01). Units of OICVM or other OIC, provided conditions i) to v) hold. -/
def art172n1c (u : UnidadesDeOIC) : Bool :=
  u.tipoAbrangido && u.investeNosAtivosDaSubsecao && u.supervisaoEquivalenteComCooperacao
    && u.protecaoEquivalenteDosParticipantes && u.relatorioAnualESemestral && u.documentosLimitamA10PctEmOutrosOIC

/-- Art. 172 n.º 1 d): bank deposits. -/
structure DepositoBancario where
  /-- `none` for a demand deposit, `some n` for a term of `n` months -/
  prazoEmMeses : Option Nat
  suscetivelDeMobilizacaoAntecipada : Bool
  instituicaoSedeEmEstadoMembro : Bool
  instituicaoPaisTerceiroComNormasEquivalentes : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 d) (vigor 1900-01-01). Demand deposits, or term of at most 12 months, withdrawable early, with credit institutions in a Member State or in a third country with equivalent prudential rules. -/
def art172n1d (d : DepositoBancario) : Bool :=
  (match d.prazoEmMeses with | none => true | some n => decide (n ≤ 12))
    && d.suscetivelDeMobilizacaoAntecipada
    && (d.instituicaoSedeEmEstadoMembro || d.instituicaoPaisTerceiroComNormasEquivalentes)

/-- Art. 172 n.º 1 e): derivatives. -/
structure Derivado where
  negociadoEmMercadoDaAlineaA : Bool
  subjacenteAdmitido : Bool
  contraparteSupervisionada : Bool
  avaliacaoDiariaFiavelEVendaAQualquerMomento : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 e) (vigor 1900-01-01). Derivatives traded on the regulated markets of alínea a), or OTC if conditions i) to iii) hold. -/
def art172n1e (d : Derivado) : Bool :=
  d.negociadoEmMercadoDaAlineaA
    || (d.subjacenteAdmitido && d.contraparteSupervisionada && d.avaliacaoDiariaFiavelEVendaAQualquerMomento)

/-- Art. 172 n.º 2: the categories of money market instruments included in alínea f). -/
inductive CategoriaN2 where
  | a | b | c | d | nenhuma
  deriving DecidableEq, Repr

/-- Art. 172 n.º 5: a prudential-equivalence criterion for issuers. -/
structure EquivalenciaPrudencial where
  sujeitoASupervisaoPrudencial : Bool
  respeitaRegrasPrudenciais : Bool
  noEspacoEconomicoEuropeu : Bool
  paisOCDEdoG10 : Bool
  temNotacaoDeRisco : Bool
  demonstradaPorAnaliseEmProfundidade : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 5 (vigor 1900-01-01). An issuer under prudential supervision with rules at least as strict as the EU's: supervised, respects the rules, and meets one of the criteria a) to d). -/
def art172n5Equivalente (e : EquivalenciaPrudencial) : Bool :=
  e.sujeitoASupervisaoPrudencial && e.respeitaRegrasPrudenciais
    && (e.noEspacoEconomicoEuropeu || e.paisOCDEdoG10 || e.temNotacaoDeRisco || e.demonstradaPorAnaliseEmProfundidade)

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 2 a) (vigor 1900-01-01). Issued or guaranteed by central, regional or local bodies, central banks, the ECB, the EU, the EIB, a third country, a federated state or a public international institution of Member States. -/
def art172n2a (emitidoOuGarantidoPorEntidadePublicaDaLista : Bool) : Bool := emitidoOuGarantidoPorEntidadePublicaDaLista

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 2 b) (vigor 1900-01-01). Issued by an issuer of securities admitted to a regulated market of n.º 1 a). -/
def art172n2b (emitenteTemValoresAdmitidosNoMercadoDaAlineaA : Bool) : Bool := emitenteTemValoresAdmitidosNoMercadoDaAlineaA

/-- Art. 172 n.º 2 c) information requirements. -/
structure InfoN2c where
  informacaoAnteriorAEmissao : Bool
  atualizacaoPeriodicaESempreQueHaDesenvolvimento : Bool
  estatisticasFiaveis : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 2 c) (vigor 1900-01-01). Issued or guaranteed by an institution under EU-style or equivalent (n.º 5) prudential supervision, with the three information conditions i) to iii). -/
def art172n2c (supervisaoUE : Bool) (eq : EquivalenciaPrudencial) (i : InfoN2c) : Bool :=
  (supervisaoUE || art172n5Equivalente eq)
    && i.informacaoAnteriorAEmissao && i.atualizacaoPeriodicaESempreQueHaDesenvolvimento && i.estatisticasFiaveis

/-- Art. 172 n.º 2 d) and n.º 3: issuers of alínea d). -/
structure EmitenteN2d where
  sociedadeComercialOuCategoriaReconhecidaPelaCMVM : Bool
  protecaoEquivalenteAAlineasAaC : Bool
  capitalEReservas : Cents
  publicaContasConformeDiretiva2013_34 : Bool
  financiaGrupoComVariasEntidadesCotadas : Bool
  /-- n.º 3 a): securitisation vehicle (company, trust or contractual structure) for securitisation operations -/
  financiaVeiculoDeTitularizacao : Bool
  /-- n.º 3 b): with credit-line contracts with an institution meeting alínea c) -/
  contratosDeAberturaDeCreditoComInstituicaoDaAlineaC : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 2 d) (vigor 1900-01-01). Issued by companies or CMVM-recognised entities giving equivalent protection, with capital and reserves of at least 10 000 000 euro and published accounts, or a group financing entity, or a securitisation financing entity (n.º 3). -/
def art172n2d (e : EmitenteN2d) : Bool :=
  e.sociedadeComercialOuCategoriaReconhecidaPelaCMVM && e.protecaoEquivalenteAAlineasAaC
    && ((decide (1000000000 ≤ e.capitalEReservas) && e.publicaContasConformeDiretiva2013_34)
        || e.financiaGrupoComVariasEntidadesCotadas
        || (e.financiaVeiculoDeTitularizacao && e.contratosDeAberturaDeCreditoComInstituicaoDaAlineaC))

/-- Information on a money market instrument (n.ºs 4 and 6). -/
structure InfoMMI where
  informacaoSobreEmissaoOuEmitente : Bool
  atualizacoesPeriodicas : Bool
  verificacaoPorTerceirosIndependentes : Bool
  estatisticasFiaveis : Bool
  /-- adequacy judged under n.º 1 f) ii) where n.ºs 4 and 6 do not define it -/
  adequadaPorJuizo : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 6 (vigor 1900-01-01). For categories b) and d) and for local, regional or international public issuers not guaranteed by a State, adequate information is the four items a) to d). -/
def art172n6InfoAdequada (i : InfoMMI) : Bool :=
  i.informacaoSobreEmissaoOuEmitente && i.atualizacoesPeriodicas && i.verificacaoPorTerceirosIndependentes && i.estatisticasFiaveis

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 4 (vigor 1900-01-01). For category a), except the cases of n.º 6 and the ECB or a Member State's central bank, adequate information is information on the issue or programme or the issuer's legal and financial situation before issue. -/
def art172n4InfoAdequada (i : InfoMMI) : Bool := i.informacaoSobreEmissaoOuEmitente

/-- Adequate information of alínea f) ii) for each category of n.º 2. -/
def infoAdequada (cat : CategoriaN2) (autoridadeLocalOuInternacionalSemGarantiaDeEstado bancoCentralOuBCE : Bool)
    (i : InfoMMI) : Bool :=
  match cat with
  | .a => if autoridadeLocalOuInternacionalSemGarantiaDeEstado then art172n6InfoAdequada i
          else if bancoCentralOuBCE then i.adequadaPorJuizo else art172n4InfoAdequada i
  | .b | .d => art172n6InfoAdequada i
  | .c | .nenhuma => i.adequadaPorJuizo

/-- Art. 172 n.º 1 f): money market instruments not traded on a regulated market. -/
structure MMINaoNegociado where
  instrumento : InstrumentoMM
  /-- issue or issuer subject to regulation for investor or savings protection -/
  emissaoOuEmitenteRegulado : Bool
  /-- category of n.º 2 with its own requirements already met -/
  categoriaN2Cumprida : Bool
  informacaoAdequada : Bool
  livrementeTransmissivel : Bool

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 f) (vigor 1900-01-01). Unlisted money market instruments with regulated issue or issuer (or a category of n.º 2), meeting n.º 2 or 3 and n.ºs 4 and 5 of art. 169, with adequate information and freely transferable. -/
def art172n1f (m : MMINaoNegociado) : Bool :=
  (m.emissaoOuEmitenteRegulado || m.categoriaN2Cumprida)
    && (art169n2NormalmenteNegociado m.instrumento || art169n3AindaConsiderado m.instrumento)
    && m.instrumento.liquidoPorJuizo && m.instrumento.avaliacaoExataPorJuizo
    && m.informacaoAdequada && m.livrementeTransmissivel

/-- An asset of a UCITS portfolio, by the alínea of art. 172 n.º 1 it would fall under. -/
inductive AtivoOICVM where
  | a (v : ValorMobiliarioMercado)
  | b (v : ValorRecente)
  | c (u : UnidadesDeOIC)
  | d (x : DepositoBancario)
  | e (x : Derivado)
  | f (m : MMINaoNegociado)

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 1 (vigor 1900-01-01). UCITS portfolios consist of liquid assets that fall under alíneas a) to f). -/
def art172n1Elegivel (liquido : Bool) (hoje : Date) : AtivoOICVM → Bool
  | .a v => liquido && art172n1a v
  | .b v => liquido && art172n1b v hoje
  | .c u => liquido && art172n1c u
  | .d x => liquido && art172n1d x
  | .e x => liquido && art172n1e x
  | .f m => liquido && art172n1f m

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 7 (vigor 1900-01-01). Up to 10 % of net asset value may be held in other securities and money market instruments than those of n.º 1. -/
def art172n7Cumprido (outrosValoresEInstrumentos vlg : Cents) : Bool := atMostPct outrosValoresEInstrumentos vlg 10000

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 8 (vigor 1900-01-01). Precious metals and certificates representing them may not be acquired (this is not subject to the 10 % of n.º 7). -/
def art172n8Permitido (eMetalPrecioso eCertificadoDeMetalPrecioso : Bool) : Bool :=
  !(eMetalPrecioso || eCertificadoDeMetalPrecioso)

/-- Source: DL 56/2018 [anexo2] art. 172 n.º 9 (vigor 1900-01-01). Corporate-form undertakings may acquire the movable and immovable property indispensable for their direct activity. -/
def art172n9Permitido (formaSocietaria bemIndispensavelAActividadeDireta : Bool) : Bool :=
  formaSocietaria && bemIndispensavelAActividadeDireta

/-- Precious metals are excluded from the 10 % basket: no value of them makes `art172n8Permitido` true. -/
theorem art172_metais_nunca_na_cesta_de_10 (c : Bool) : art172n8Permitido true c = false := by
  simp [art172n8Permitido]

/-- A deposit with a term of 13 months is not eligible, whatever else holds. -/
theorem art172_deposito_13_meses (a b c : Bool) :
    art172n1d ⟨some 13, a, b, c⟩ = false := by
  simp [art172n1d]

/-- A demand deposit and a 12-month deposit are treated alike. -/
theorem art172_deposito_12_meses (a b c : Bool) : art172n1d ⟨some 12, a, b, c⟩ = art172n1d ⟨none, a, b, c⟩ := by
  simp [art172n1d]

/-! ## Art. 174 — borrowing -/

/-- Borrowing of an OICVM. -/
structure Endividamento where
  /-- n.º 1: loans taken by the manager on its account -/
  valorOrdinario : Cents
  /-- days, consecutive or not, in the year on which ordinary loans were outstanding -/
  diasNoAno : Nat
  /-- n.º 2: loans to acquire property indispensable to the activity -/
  valorImobiliario : Cents
  formaSocietaria : Bool
  documentosPrevemEmprestimos : Bool

/-- Source: DL 56/2018 [anexo2] art. 174 n.º 1 (vigor 1900-01-01). Loans on account of the OICVM last at most 120 days in a year, seguidos ou interpolados, and are at most 10 % of its net asset value. -/
def art174n1Cumprido (e : Endividamento) (vlg : Cents) : Bool :=
  decide (e.diasNoAno ≤ 120) && atMostPct e.valorOrdinario vlg 10000

/-- Source: DL 56/2018 [anexo2] art. 174 n.º 2 (vigor 1900-01-01). Corporate-form OICVM may also borrow, up to 10 % of net asset value, to acquire property indispensable to their direct activity. -/
def art174n2Cumprido (e : Endividamento) (vlg : Cents) : Bool :=
  decide (e.valorImobiliario = 0) || (e.formaSocietaria && atMostPct e.valorImobiliario vlg 10000)

/-- Source: DL 56/2018 [anexo2] art. 174 n.º 3 (vigor 1900-01-01). If the constitutive documents of a corporate-form OICVM provide for borrowing, the amounts under n.ºs 1 and 2 together are at most 15 % of its net asset value. -/
def art174n3Cumprido (e : Endividamento) (vlg : Cents) : Bool :=
  !(e.formaSocietaria && e.documentosPrevemEmprestimos) || atMostPct (e.valorOrdinario + e.valorImobiliario) vlg 15000

/-- Source: DL 56/2018 [anexo2] art. 174 n.º 4 (vigor 1900-01-01). OICVM may acquire foreign currency through back-to-back loans (which are not counted in the limits above). -/
def art174n4EmprestimoTriangularPermitido (eOICVM : Bool) : Bool := eOICVM

/-- All of art. 174 n.ºs 1 to 3. -/
def art174Cumprido (e : Endividamento) (vlg : Cents) : Bool :=
  art174n1Cumprido e vlg && art174n2Cumprido e vlg && art174n3Cumprido e vlg

/-- The joint 15 % is a real constraint: 10 % under n.º 1 and 10 % under n.º 2 pass each limit but fail n.º 3. -/
theorem art174_teto_conjunto_efetivo :
    let e : Endividamento := ⟨1000, 10, 1000, true, true⟩
    art174n1Cumprido e 10000 = true ∧ art174n2Cumprido e 10000 = true ∧ art174n3Cumprido e 10000 = false := by decide

/-- A non-corporate OICVM can never have property loans. -/
theorem art174_imobiliario_so_societario (e : Endividamento) (vlg : Cents) (h : e.formaSocietaria = false)
    (h2 : art174n2Cumprido e vlg = true) : e.valorImobiliario = 0 := by
  simp [art174n2Cumprido, h] at h2
  exact h2

/-! ## Art. 175 — acquisition caps and prohibited operations -/

/-- The four categories of art. 175 n.º 1. -/
inductive Categoria175 where
  | acoesSemVoto | titulosDeDivida | unidadesDeOICVMouOIAVM | instrumentosMercadoMonetario
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 1 (vigor 1900-01-01). Maximum share of the same issuer, in milli-percent: 10 % non-voting shares, 10 % debt, 25 % units of the same OICVM or OIAVM, 10 % money market instruments. -/
def art175n1Limite : Categoria175 → Rate
  | .acoesSemVoto => 10000
  | .titulosDeDivida => 10000
  | .unidadesDeOICVMouOIAVM => 25000
  | .instrumentosMercadoMonetario => 10000

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 1 (vigor 1900-01-01). The undertaking holds no more than the limit of the category in the same issuer. -/
def art175n1Cumprido (c : Categoria175) (detidos emitidos : Nat) : Bool :=
  decide (detidos * 100000 ≤ art175n1Limite c * emitidos)

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 2 (vigor 1900-01-01). The limits of alíneas b) to d) need not be respected at acquisition if the gross amount of the debt or instruments, or the net amount of the securities issued, cannot then be calculated. -/
def art175n2Dispensa (c : Categoria175) (momentoDaAquisicao montanteCalculavel : Bool) : Bool :=
  c != .acoesSemVoto && momentoDaAquisicao && !montanteCalculavel

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 3 (vigor 1900-01-01). N.º 1 does not apply to securities and money market instruments issued or guaranteed by a Member State, its local or regional authorities, public international institutions or a third country. -/
def art175n3Excecao (emitidoOuGarantidoPorEstadoOuEntidadePublica : Bool) : Bool := emitidoOuGarantidoPorEstadoOuEntidadePublica

/-- Source: DL 56/2018 [anexo2] art. 175 n.ºs 1 to 3 (vigor 1900-01-01). Whether an acquisition respects the cap, with the exceptions of n.ºs 2 and 3. -/
def art175Aquisicao (c : Categoria175) (detidos emitidos : Nat) (momentoDaAquisicao montanteCalculavel estadoOuEntidadePublica : Bool) : Bool :=
  art175n1Cumprido c detidos emitidos || art175n2Dispensa c momentoDaAquisicao montanteCalculavel
    || art175n3Excecao estadoOuEntidadePublica

/-- Instruments referred to in n.º 4 c) (art. 172 n.º 1 c), e), f), and securities and money market instruments). -/
inductive Instrumento175 where
  | valorMobiliario | mercadoMonetario | unidadesAlineaC | derivadoAlineaE | mmiAlineaF | outro
  deriving DecidableEq, Repr

/-- Operations of n.º 4. -/
inductive Operacao175 where
  | onerarAtivos (paraOperacaoDosArtigos173ou174 : Bool)
  | adquirirAtivoComGarantiaRealPenhoraOuCautelar
  | vendaADescoberto (i : Instrumento175)
  | concederCreditoOuGarantia
  | adquirirInstrumentoNaoInteiramenteRealizado (i : Instrumento175)

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 4 (vigor 1900-01-01). The manager may not, for the OICVM: encumber assets (except for operations of arts. 173 and 174), acquire assets subject to security, seizure or injunction, sell short the instruments of c), grant credit or guarantees. -/
def art175n4Permitida : Operacao175 → Bool
  | .onerarAtivos p => p
  | .adquirirAtivoComGarantiaRealPenhoraOuCautelar => false
  | .vendaADescoberto i => i == .outro
  | .concederCreditoOuGarantia => false
  | .adquirirInstrumentoNaoInteiramenteRealizado i => i != .outro

/-- Source: DL 56/2018 [anexo2] art. 175 n.º 5 (vigor 1900-01-01). The prohibition on granting credit does not prevent acquiring instruments of n.º 4 c) that are not fully paid up. -/
def art175n5NaoInteiramenteRealizadoPermitido (i : Instrumento175) : Bool := i != .outro

/-- The unlimited exemption of n.º 3 makes a 100 % holding of State debt lawful under n.º 1. -/
theorem art175_estado_sem_teto (d e : Nat) : art175Aquisicao .titulosDeDivida d e false true true = true := by
  simp [art175Aquisicao, art175n3Excecao]

/-- A market-wide opaque acquisition (amount not calculable) escapes the cap for debt but never for non-voting shares. -/
theorem art175_dispensa_nao_vale_para_acoes :
    art175n2Dispensa .acoesSemVoto true false = false ∧ art175n2Dispensa .titulosDeDivida true false = true := by decide

/-! ## Art. 176 — limits per entity -/

/-- Which raised limit applies to special holdings (n.ºs 5, 6). -/
inductive Especial where
  | nenhum | estado | obrigacoesGarantidas
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 176 n.ºs 1 a), 5, 6 (vigor 1900-01-01). Per-issuer limit of securities and money market instruments: 10 %, raised to 35 % (State-type issuers) or 25 % (covered bonds). -/
def art176LimiteVmMmi : Especial → Rate
  | .nenhum => 10000
  | .estado => 35000
  | .obrigacoesGarantidas => 25000

/-- Exposure of the OICVM to one entity (the group counts as one, n.º 13). -/
structure Entidade176 where
  /-- securities and money market instruments of ordinary kind -/
  vmGeral : Cents
  /-- securities and money market instruments under n.º 5 or n.º 6 -/
  vmEspecial : Cents
  especial : Especial
  depositos : Cents
  /-- counterparty exposure on OTC derivatives -/
  derivadosOTC : Cents
  /-- n.º 2 a): credit institution in a Member State, or in a third country with equivalent prudential rules -/
  contraparteInstituicaoDeCreditoEquivalente : Bool

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 1 a) (vigor 1900-01-01). At most 10 % of net asset value in securities and money market instruments of the same entity, raised by n.ºs 5 and 6 for the special holdings. -/
def art176n1a (e : Entidade176) (vlg : Cents) : Bool :=
  atMostPct e.vmGeral vlg 10000 && atMostPct (e.vmGeral + e.vmEspecial) vlg (art176LimiteVmMmi e.especial)

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 1 b) (vigor 1900-01-01). At most 20 % of net asset value in deposits with the same entity. -/
def art176n1b (e : Entidade176) (vlg : Cents) : Bool := atMostPct e.depositos vlg 20000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 2 (vigor 1900-01-01). OTC derivative counterparty exposure at most 10 % of net asset value (credit institution in a Member State or equivalent third country) or 5 % otherwise. -/
def art176n2 (e : Entidade176) (vlg : Cents) : Bool :=
  atMostPct e.derivadosOTC vlg (if e.contraparteInstituicaoDeCreditoEquivalente then 10000 else 5000)

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 8 (vigor 1900-01-01). Without prejudice to n.ºs 5 and 6, no more than 20 % of net asset value accumulated in securities, money market instruments, deposits and OTC derivative exposure with the same entity. -/
def art176n8 (e : Entidade176) (vlg : Cents) : Bool :=
  e.especial != .nenhum
    || atMostPct (e.vmGeral + e.vmEspecial + e.depositos + e.derivadosOTC) vlg 20000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 10 (vigor 1900-01-01). The limits do not accumulate: investments in one entity are at most 35 % of the assets of the OICVM. -/
def art176n10 (e : Entidade176) (ativoTotal : Cents) : Bool :=
  atMostPct (e.vmGeral + e.vmEspecial + e.depositos + e.derivadosOTC) ativoTotal 35000

/-- `x` exceeds 5 % of the net asset value. -/
def acimaDeCincoPct (x vlg : Cents) : Bool := !atMostPct x vlg 5000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 3 and n.º 9 (vigor 1900-01-01). Ordinary positions above 5 % per issuer total at most 40 % of net asset value; State-type and covered-bond holdings are not counted. -/
def art176n3 (es : List Entidade176) (vlg : Cents) : Bool :=
  atMostPct (total ((es.filter fun e => acimaDeCincoPct e.vmGeral vlg).map (·.vmGeral))) vlg 40000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 6 (vigor 1900-01-01). The 40 % of n.º 3 becomes 80 % for covered-bond positions above 5 % per issuer. -/
def art176n6Teto80 (es : List Entidade176) (vlg : Cents) : Bool :=
  atMostPct
    (total ((es.filter fun e => e.especial == .obrigacoesGarantidas && acimaDeCincoPct e.vmEspecial vlg).map (·.vmEspecial)))
    vlg 80000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 14 (vigor 1900-01-01). At most 20 % of net asset value in securities and money market instruments issued by entities in a group relationship. -/
def art176n14 (emitidosPorEntidadesEmRelacaoDeGrupo vlg : Cents) : Bool := atMostPct emitidosPorEntidadesEmRelacaoDeGrupo vlg 20000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 11 (vigor 1900-01-01). Up to 100 % of net asset value in State-type securities, if there are at least six issues and none exceeds 30 % of the assets. -/
def art176n11 (emissoes : List Cents) (vlg ativoTotal : Cents) : Bool :=
  atMostPct (total emissoes) vlg 100000 && decide (6 ≤ emissoes.length)
    && emissoes.all fun v => atMostPct v ativoTotal 30000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 12 (vigor 1900-01-01). Where more than 35 % of net asset value is to be invested in an issuer, the constitutive documents and promotional publications must name it and state the special nature of the policy. -/
def art176n12DeveIdentificar (valorPorEmitente : List Cents) (vlg : Cents) : Bool :=
  valorPorEmitente.any fun v => !atMostPct v vlg 35000

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 18 (vigor 1900-01-01). Components of an index underlying a derivative are not counted for these limits nor for art. 148 n.º 1, provided the index meets art. 178 n.º 3. -/
def art176n18ContaParaLimites (componenteDeIndiceDeDerivado indiceCumpreArt178n3 : Bool) : Bool :=
  !(componenteDeIndiceDeDerivado && indiceCumpreArt178n3)

/-- Source: DL 56/2018 [anexo2] art. 176 n.º 13 (vigor 1900-01-01). Entities in the same consolidation group count as one entity. -/
def art176n13UmaSoEntidade (mesmoGrupoDeConsolidacao : Bool) : Bool := mesmoGrupoDeConsolidacao

/-- The per-entity limits of n.ºs 1, 2, 8 and 10 for one entity. -/
def art176Entidade (e : Entidade176) (vlg ativoTotal : Cents) : Bool :=
  art176n1a e vlg && art176n1b e vlg && art176n2 e vlg && art176n8 e vlg && art176n10 e ativoTotal

/-- Whole-portfolio check of the ordinary regime (n.ºs 1 to 3, 6, 8, 10, 14). -/
def art176Carteira (es : List Entidade176) (vlg ativoTotal grupo : Cents) : Bool :=
  es.all (fun e => art176Entidade e vlg ativoTotal) && art176n3 es vlg && art176n6Teto80 es vlg && art176n14 grupo vlg

/-- N.º 1 does not make n.º 8 redundant: 10 % in securities and 20 % in deposits pass n.º 1 but break the 20 % total. -/
theorem art176_n8_mais_restritivo :
    let e : Entidade176 := ⟨1000, 0, .nenhum, 2000, 0, true⟩
    art176n1a e 10000 = true ∧ art176n1b e 10000 = true ∧ art176n8 e 10000 = false := by decide

/-- For an entity without special holdings, n.º 10 adds nothing to n.º 8 (net asset value never exceeds the assets). -/
theorem art176_n10_redundante_sem_especial (e : Entidade176) (vlg ativo : Int) (h0 : 0 ≤ vlg) (hle : vlg ≤ ativo)
    (hs : e.especial = .nenhum) (h8 : art176n8 e vlg = true) : art176n10 e ativo = true := by
  simp [art176n8, hs, atMostPct] at h8
  simp [art176n10, atMostPct]
  have key : ∀ s : Int, s * 100000 ≤ 20000 * vlg → s * 100000 ≤ 35000 * ativo := by
    intro s h
    omega
  exact key _ h8

/-- N.º 10 does bind when there are special holdings: 35 % State securities plus 5 % deposits (of equal NAV and assets). -/
theorem art176_n10_com_especial :
    let e : Entidade176 := ⟨0, 3500, .estado, 500, 0, true⟩
    art176n1a e 10000 = true ∧ art176n8 e 10000 = true ∧ art176n10 e 10000 = false := by decide

/-! ## Art. 177 — limits per undertaking -/

/-- Holdings of an OICVM in units of other undertakings. -/
structure Carteira177 where
  /-- value of units held in each single undertaking -/
  porOrganismo : List Cents
  /-- total in units of undertakings that are not OICVM -/
  totalEmNaoOICVM : Cents

/-- Source: DL 56/2018 [anexo2] art. 177 n.º 1 (vigor 1900-01-01). At most 20 % of net asset value in units of a single undertaking. -/
def art177n1 (c : Carteira177) (vlg : Cents) : Bool := c.porOrganismo.all fun v => atMostPct v vlg 20000

/-- Source: DL 56/2018 [anexo2] art. 177 n.º 2 (vigor 1900-01-01). At most 30 % of net asset value in total in units of undertakings other than OICVM. -/
def art177n2 (c : Carteira177) (vlg : Cents) : Bool := atMostPct c.totalEmNaoOICVM vlg 30000

/-- Source: DL 56/2018 [anexo2] art. 177 n.º 3 (vigor 1900-01-01). The assets of the undertakings whose units are held do not count for the limits of art. 176. -/
def art177n3AtivoContaParaArt176 (ativoDeOrganismoDetido : Bool) : Bool := !ativoDeOrganismoDetido

/-- N.º 1 allows 20 % in each of two non-OICVM, which n.º 2 caps at 30 % in total. -/
theorem art177_n2_efetivo :
    let c : Carteira177 := ⟨[2000, 2000], 4000⟩
    art177n1 c 10000 = true ∧ art177n2 c 10000 = false := by decide

/-! ## Art. 178 — index-tracking UCITS -/

/-- An index of art. 178 n.º 3. -/
structure Indice where
  composicaoSuficientementeDiversificada : Bool
  padraoDeReferenciaAdequado : Bool
  fornecedorIndependenteDoOICVM : Bool
  fornecedorNoMesmoGrupoEconomico : Bool
  disposicoesEfetivasDeGestaoDeConflitos : Bool

/-- Source: DL 56/2018 [anexo2] art. 178 n.º 3 (vigor 1900-01-01). The index is sufficiently diversified, an adequate benchmark, and provided by an entity independent of the OICVM; n.º 4 admits a provider in the same group if conflicts are managed effectively. -/
def art178n3IndiceValido (i : Indice) : Bool :=
  i.composicaoSuficientementeDiversificada && i.padraoDeReferenciaAdequado
    && (i.fornecedorIndependenteDoOICVM || (i.fornecedorNoMesmoGrupoEconomico && i.disposicoesEfetivasDeGestaoDeConflitos))

/-- Source: DL 56/2018 [anexo2] art. 178 n.º 1 (vigor 1900-01-01). Up to 20 % of net asset value in shares or debt of the same entity if the policy is to replicate an index recognised by the CMVM. -/
def art178n1Aplica (objetivoEReproduzirIndice indiceReconhecidoPelaCMVM : Bool) (i : Indice) : Bool :=
  objetivoEReproduzirIndice && indiceReconhecidoPelaCMVM && art178n3IndiceValido i

/-- Source: DL 56/2018 [anexo2] art. 178 n.º 5 (vigor 1900-01-01). The limit is 20 %, raised to 35 % for a single entity only, if justified by exceptional conditions in the regulated markets. -/
def art178Limite (condicoesExcecionais eAUnicaEntidade : Bool) : Rate :=
  if condicoesExcecionais && eAUnicaEntidade then 35000 else 20000

/-- Source: DL 56/2018 [anexo2] art. 178 n.ºs 1 and 5 (vigor 1900-01-01). Holdings in same-entity shares or debt, by entity, respect the index-tracking limit (35 % for at most one entity, only under exceptional conditions). -/
def art178Cumprido (porEntidade : List Cents) (vlg : Cents) (condicoesExcecionais : Bool) : Bool :=
  porEntidade.all (fun v => atMostPct v vlg 20000)
    || (condicoesExcecionais && decide ((porEntidade.filter fun v => !atMostPct v vlg 20000).length = 1)
        && porEntidade.all fun v => atMostPct v vlg 35000)

/-- Source: DL 56/2018 [anexo2] art. 178 n.º 2 (vigor 1900-01-01). Replicating the composition means replicating the underlying assets, including through derivatives and the techniques of art. 173. -/
def art178n2Reproducao (reproduzAtivosSubjacentes : Bool) : Bool := reproduzAtivosSubjacentes

/-- Two entities at 30 % cannot both use the exceptional 35 %. -/
theorem art178_so_uma_entidade :
    art178Cumprido [3000, 3000] 10000 true = false ∧ art178Cumprido [3000, 1000] 10000 true = true := by decide

/-- The raised index limit exceeds the 10 % of art. 176 n.º 1 a) for the same entity. -/
theorem art178_acima_de_176 : art176LimiteVmMmi .nenhum < art178Limite false false := by decide

/-! ## Art. 179 — feeder and master UCITS -/

/-- A feeder's portfolio, in value. -/
structure Alimentacao where
  unidadesDoPrincipal : Cents
  instrumentosLiquidos : Cents
  derivadosDeCobertura : Cents
  derivadosForaDeCobertura : Cents
  bensIndispensaveis : Cents
  outrosAtivos : Cents
  formaSocietaria : Bool

/-- Source: DL 56/2018 [anexo2] art. 179 n.º 1 (vigor 1900-01-01). A feeder invests at least 85 % of net asset value in units of its master. -/
def art179n1 (a : Alimentacao) (vlg : Cents) : Bool := decide (85000 * vlg ≤ a.unidadesDoPrincipal * 100000)

/-- Source: DL 56/2018 [anexo2] art. 179 n.º 2 (vigor 1900-01-01). The rest, at most 15 % of net asset value, is liquid instruments, hedging derivatives only, and (corporate form only) property indispensable to the activity. -/
def art179n2 (a : Alimentacao) (vlg : Cents) : Bool :=
  atMostPct (a.instrumentosLiquidos + a.derivadosDeCobertura + a.bensIndispensaveis) vlg 15000
    && decide (a.derivadosForaDeCobertura = 0) && decide (a.outrosAtivos = 0)
    && (decide (a.bensIndispensaveis = 0) || a.formaSocietaria)

/-- Source: DL 56/2018 [anexo2] art. 179 n.º 3 (vigor 1900-01-01). Global derivative exposure of the feeder: its own exposure plus the master's exposure (actual under a), or the maximum in its documents under b), pro rata to the feeder's investment in the master. Scaled by the master's net asset value (divide by it for the amount). -/
def art179n3ExposicaoGlobalEscalada (propria exposicaoDoPrincipal investimentoNoPrincipal vlgPrincipal : Cents) : Cents :=
  propria * vlgPrincipal + exposicaoDoPrincipal * investimentoNoPrincipal

/-- Source: DL 56/2018 [anexo2] art. 179 n.º 4 (vigor 1900-01-01). A master has at least one feeder among its participants, is not itself a feeder and holds no units of a feeder. -/
def art179n4EPrincipal (nAlimentacao : Nat) (eAlimentacao detemUnidadesDeAlimentacao : Bool) : Bool :=
  decide (1 ≤ nAlimentacao) && !eAlimentacao && !detemUnidadesDeAlimentacao

/-- Source: DL 56/2018 [anexo2] art. 179 n.º 5 a) (vigor 1900-01-01). The master need not raise capital from the public if it has at least two feeders as participants. -/
def art179n5aDispensaCaptacaoPublica (nAlimentacao : Nat) : Bool := decide (2 ≤ nAlimentacao)

/-- A feeder fully invested in its master with no other assets satisfies both numbers. -/
theorem art179_todo_no_principal (vlg : Int) (h : 0 ≤ vlg) :
    art179n1 ⟨vlg, 0, 0, 0, 0, 0, false⟩ vlg = true ∧ art179n2 ⟨vlg, 0, 0, 0, 0, 0, false⟩ vlg = true := by
  simp [art179n1, art179n2, atMostPct]
  change 85000 * vlg ≤ vlg * 100000 ∧ 0 ≤ 15000 * vlg
  omega

/-- The 85 % and the 15 % leave no gap: at 84 % in the master the feeder fails n.º 1 even with nothing else. -/
theorem art179_84_por_cento : art179n1 ⟨8400, 0, 0, 0, 0, 0, false⟩ 10000 = false := by decide

/-- Corporate-form-only property: a non-corporate feeder with property fails n.º 2. -/
theorem art179_bens_so_societaria (vlg : Cents) :
    art179n2 ⟨0, 0, 0, 0, 100, 0, false⟩ vlg = false := by
  simp [art179n2]

/-! ## Art. 180 — authorization of the feeder -/

/-- Art. 180 n.º 3 and 4: the documents of the application. -/
structure Pedido180 where
  documentosConstitutivosDeAmbos : Bool
  contratoOuNormasDeConduta : Bool
  /-- existing OICVM being converted -/
  eConversao : Bool
  informacaoAosParticipantesDoArt195 : Bool
  depositariosDiferentes : Bool
  contratoTrocaInformacaoDepositarios : Bool
  auditoresDiferentes : Bool
  contratoTrocaInformacaoAuditores : Bool
  principalAutorizadoEmPortugal : Bool
  certificadoDoPrincipal : Bool

/-- Source: DL 56/2018 [anexo2] art. 180 n.º 3 (vigor 1900-01-01). The application includes the constitutive documents, the contract or conduct rules, and, if applicable, the information of art. 195 for a conversion and the information-exchange contracts when depositaries or auditors differ. -/
def art180n3Instruido (p : Pedido180) : Bool :=
  p.documentosConstitutivosDeAmbos && p.contratoOuNormasDeConduta
    && (!p.eConversao || p.informacaoAosParticipantesDoArt195)
    && (!p.depositariosDiferentes || p.contratoTrocaInformacaoDepositarios)
    && (!p.auditoresDiferentes || p.contratoTrocaInformacaoAuditores)

/-- Source: DL 56/2018 [anexo2] art. 180 n.º 4 (vigor 1900-01-01). If the master is not authorised in Portugal, a certificate from its competent authorities that it is a UCITS (or sub-fund) meeting art. 179 n.º 4 b) and c) is also required. -/
def art180n4Certificado (p : Pedido180) : Bool := p.principalAutorizadoEmPortugal || p.certificadoDoPrincipal

/-- Source: DL 56/2018 [anexo2] art. 180 n.º 1 (vigor 1900-01-01). The feeder is informed of the CMVM's decision within 15 days of the complete application. -/
def art180n1PrazoCumprido (diaPedidoCompleto diaDecisaoNotificada : Nat) : Bool :=
  within diaPedidoCompleto 15 diaDecisaoNotificada

/-- Source: DL 56/2018 [anexo2] art. 180 n.º 2 (vigor 1900-01-01). The CMVM authorises the investment if the feeder, its depositary and auditor, and the master meet all the requirements of the section. -/
def art180n2Autoriza (alimentacaoCumpre depositarioCumpre auditorCumpre principalCumpre : Bool) : Bool :=
  alimentacaoCumpre && depositarioCumpre && auditorCumpre && principalCumpre

/-- Source: DL 56/2018 [anexo2] art. 180 n.º 5 (vigor 1900-01-01). Documents are supplied in Portuguese, in a language customary in international finance, or in another language authorised by the CMVM. -/
def art180n5LinguaAceite (portugues linguaFinanceiraInternacional autorizadaPelaCMVM : Bool) : Bool :=
  portugues || linguaFinanceiraInternacional || autorizadaPelaCMVM

/-- Complete application: the certificate requirement and n.º 3 are separate; a master authorised in Portugal never needs it. -/
theorem art180_certificado_dispensado (p : Pedido180) (h : p.principalAutorizadoEmPortugal = true) :
    art180n4Certificado p = true := by
  simp [art180n4Certificado, h]

end Law.Acts.DL_56_2018.P004
