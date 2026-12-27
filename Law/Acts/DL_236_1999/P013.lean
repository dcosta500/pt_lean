import Law.Common
import Law.Prazos.Counting

/-!
# DL 236/1999 (Estatuto dos Militares das Forças Armadas), Livro II: reserve, reform, promotion lists, leave, special conditions

## Validity
DL 90/2015 [decreto] art. 23 a) revoked DL 236/1999 from 2015-07-01 (art. 24), except arts. 9-A
n.ºs 1 to 3 and 5, 11 to 14, 16 and 18 to 28 of the decree. This module formalizes the text before
the revocation.
* All the articles of this module are in the annex, so all of them are revoked.
* Transitional rules of DL 90/2015 [decreto]: annex arts. 152 b), 159 n.º 2 and 206 n.º 4 stayed in
  force until 2016-12-31 for those who completed 20 years of military service between 2006-01-01
  and 2015-07-01 (art. 9 n.º 1); art. 154 n.º 1 b), for the generals in office, until the next
  promotion (art. 9 n.º 6); the minimum times of art. 217, until the next promotion (art. 14); the 8
  and 12 years of art. 170 n.º 2 a), for the pilots who joined before 2015-07-01 (art. 20 n.º 2).

## Articles formalized
152 n.º 1 (conditions to pass to the reserve), 154 (time in rank to pass to the reserve), 155 (effective service in the
reserve), 159 (reform), 170 (removal from the QP), 173 (adido ao quadro), 182 (what counts as effective service), 184
(promotion lists), 185 and 189 (exclusion from promotion), 198 n.º 1 and 3 (specialisation courses), 202 (extraordinary
evaluations), 204 (licença registada), 206 (licença ilimitada), 213 n.º 2 (seniority of ingressing officers), 217
(minimum times), 220 (generals ceasing functions), 228 n.º 2 to 5 (embarkation apprenticeship), 230 (dispensation), 239,
240, 242, 243 (Army special promotion conditions), 253 (Air Force pilots).

## Modelling choices and readings
* Facts the text leaves to judgment ("eficiência comprovada", "boas informações", "reconhecida competência", "interesse
  para o serviço", "conveniência excepcional") are `Bool` inputs. Conditions stated in other articles (art. 218 time in
  rank, art. 56 general conditions, art. 153 age limits, art. 84 n.º 3) are inputs, not re-encoded.
* Durations are `Nat` units (years, months, days); the statute states no rounding.
* Summed time with a ceiling is strict to the day (`maisDeMeses`): the input has the whole months
  and the days left over, and the caller adds up the periods «seguidos ou interpolados». It is so
  in art. 170 n.º 1 e), art. 204 n.º 1 and art. 206 n.º 7.
* 206 n.º 7 «pelo período máximo de 10 anos, seguidos ou interpolados, após o que transita»: ten
  years to the day are still within the maximum, as under «Exceda o período de 10 anos» (art. 170
  n.º 1 e)). In the other reading the militar moves as soon as the ten years are complete.
* Exceptions, read from date to date (DL 47344/1966 [anexo] art. 279 c)): «ausência superior a
  dois anos» (art. 170 n.º 1 f)) and «concedida há mais de um ano» (art. 206 n.º 5) hold from the
  day after the one on which the years end. No last day moves from a Sunday or holiday.
* 154 n.º 1 c): "nos casos em que estes postos sejam os mais elevados dos respectivos quadros especiais" is read as
  qualifying all three postos of c) (it is the complement of b) for contra-almirante/major-general).
* 159: b) is read as not applying to the militar of art. 206 n.º 4 ("sem prejuízo do disposto no n.º 2", which names that
  militar), who passes to licença ilimitada after the same five years; the literal reading without that exclusion makes
  both rules fire together (`literal159_conflita_206n4`). 159 n.º 4 refers to "o limite de idade estabelecido no artigo
  154.º", but the age limits are in art. 153 and art. 154 sets no age; the encoding takes the age limit as an input date.
* 170 n.º 1 d): "sem prejuízo do disposto no n.º 3 do artigo 199.º" is not encoded: art. 199 has a single paragraph and
  no n.º 3 in the DB text.
* 184 n.º 3: homologation by 15 December and publication by 31 December of the year before the year the list is for.
  184 n.º 1: the conditions must be met by 31 December of the year of elaboration.
* 204: "por cada período de cinco anos" is read as: the input is the time already taken in the
  relevant five-year period. The licence asked for is counted in whole months.
* 206 n.º 5: the 90 days run from the date of the declaration (the declaration day is day 0).
* 213 n.º 2: "tantos anos quantos os que ... exceder" is read as complete years of excess (course plus stage in months).
* 220: "antes do termo deste prazo" is read strictly: a nomination on day 120 itself comes too late.
* 230 n.º 2: "reduzido até metade" is read as a reduction of at most half the requirement (`2 * reducao ≤ exigido`);
  n.º 3 halves the requirement with integer division, the rounding being unspecified.
* 240 n.º 1: veterinary captains are read under d) (services); the text mentions only médicos (c). 239/240/242: the
  "dois anos ... nas unidades" requirement is read as part of the minimum time of art. 218 and counted in whole years.
* 253 n.º 6 a): the exception "salvo se necessidades da Força Aérea impuserem ..." excuses only the command/chefia
  nature of the four years, not the four years in air units themselves (same reading as DL 236/1999 art. 254).

## Findings
None. (159 n.º 1 b) versus 206 n.º 4 look conflicting but 159 n.º 2 "sem prejuízo" resolves it; 159 n.º 4 and 170 n.º 1 d)
carry dangling cross references, noted above, which depend on the DB text.)

## Left out
152 n.º 2 (indemnity fixed by the CEM: reference), 155 n.º 1, 5, 6 (functions, courses, annual portaria), 173 n.º 3 as
effect only, 184 n.º 2, 5 effect on lists beyond the size test, 198 n.º 2 (nomination factors, judgment), 213 n.º 1
(ingress by course), 228 n.º 1, 3 (definitions), 230 n.º 1 exceptional-convenience judgment (Bool).
-/

namespace Law.Acts.DL_236_1999.P013

open Law

/-! ## Art. 152 -/

structure Reserva152 where
  atingiuLimiteIdade : Bool
  anosServico : Nat
  idade : Nat
  requereu : Bool
  deferido : Bool
  declarouPorEscrito : Bool
  outrasCondicoes : Bool

/-- Source: DL 236/1999 [anexo] art. 152 n.º 1 a) b) c) d) (vigor 2007-01-01). The militar passes to the reserve on any of: age limit; 20+ years and request granted; written declaration after 36 years of service and 55 years of age; other legal conditions. -/
def transitaReserva152 (r : Reserva152) : Bool :=
  r.atingiuLimiteIdade
  || (20 ≤ r.anosServico && r.requereu && r.deferido)
  || (r.declarouPorEscrito && 36 ≤ r.anosServico && 55 ≤ r.idade)
  || r.outrasCondicoes

/-- The declaration route of c) needs no grant, but is available only with more service than b) requires. -/
theorem declaracao152_implica_20_anos (r : Reserva152)
    (h : r.declarouPorEscrito = true ∧ 36 ≤ r.anosServico ∧ 55 ≤ r.idade) :
    20 ≤ r.anosServico := by omega

/-- Route c) is the only one that needs no deferral and no age limit: it succeeds when b) fails for lack of deferral. -/
theorem declaracao152_sem_deferimento :
    transitaReserva152 ⟨false, 36, 55, true, false, true, false⟩ = true := by decide

theorem reserva152_nao_aos_19_anos :
    transitaReserva152 ⟨false, 19, 50, true, true, false, false⟩ = false := by decide

/-! ## Art. 154 -/

inductive Posto154 where
  | viceAlmTenGen      -- vice-almirante ou tenente-general
  | contraAlmMajGen    -- contra-almirante ou major-general
  | cmgCoronel         -- capitão-de-mar-e-guerra ou coronel
  | cfrTenCoronel      -- capitão-de-fragata ou tenente-coronel
  | sargentoMor
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 154 n.º 1 a) b) c) d) (vigor 1900-01-01). Years of permanence in the posto after which the militar passes to the reserve (none if the case is not covered). -/
def anosPermanencia154 (p : Posto154) (quadroDaAcessoAViceAlm postoMaisElevadoDoQuadro : Bool) : Option Nat :=
  match p with
  | .viceAlmTenGen => some 10
  | .contraAlmMajGen =>
      if quadroDaAcessoAViceAlm then some 6
      else if postoMaisElevadoDoQuadro then some 8 else none
  | .cmgCoronel | .cfrTenCoronel => if postoMaisElevadoDoQuadro then some 8 else none
  | .sargentoMor => some 8

/-- Source: DL 236/1999 [anexo] art. 154 n.º 1 and n.º 2 (vigor 1900-01-01). Passes to the reserve on completing the years of permanence, or when excluded from promotion under art. 186 n.º 2 / art. 190. -/
def transitaReserva154 (p : Posto154) (acesso maisElevado : Bool) (anosNoPosto : Nat)
    (excluidoPromocao : Bool) : Bool :=
  excluidoPromocao ||
  match anosPermanencia154 p acesso maisElevado with
  | some n => n ≤ anosNoPosto
  | none => false

/-- A contra-almirante/major-general whose quadro gives access to vice-almirante goes after 6 years; one at the top of the quadro after 8. -/
theorem contraAlm154_6_ou_8 :
    anosPermanencia154 .contraAlmMajGen true false = some 6 ∧
    anosPermanencia154 .contraAlmMajGen false true = some 8 := by decide

/-- A coronel who is not at the top of the quadro has no permanence limit in art. 154 n.º 1. -/
theorem coronel154_sem_limite_se_nao_topo :
    anosPermanencia154 .cmgCoronel false false = none := by decide

theorem transita154_monotono (p : Posto154) (a m : Bool) (x y : Nat) (e : Bool)
    (h : x ≤ y) (ht : transitaReserva154 p a m x e = true) : transitaReserva154 p a m y e = true := by
  unfold transitaReserva154 at *
  cases e <;> simp at *
  cases hp : anosPermanencia154 p a m <;> simp [hp] at *
  omega

/-! ## Art. 155 -/

inductive Modo155 where
  | decisaoCEM
  | convocacao (antecedenciaDias : Nat) (planeadaEmTempo : Bool)
  | requerimento (despachoFavoravelCEM : Bool)

/-- Source: DL 236/1999 [anexo] art. 155 n.º 2 and n.º 3 (vigor 2006-01-01). Effective service of a reserve militar: by CEM decision; by convocation planned in time and notified at least 60 days ahead; or on own request with a favourable despacho. -/
def prestacaoValida155 : Modo155 → Bool
  | .decisaoCEM => true
  | .convocacao dias planeada => planeada && 60 ≤ dias
  | .requerimento d => d

/-- Source: DL 236/1999 [anexo] art. 155 n.º 4 (vigor 2006-01-01). A militar who went to the reserve on own initiative may return to effective service only at own request, after one year (12 months) since the change of situation, and if the service has an interest. Militares who did not go on own initiative are not restricted by this number. -/
def regressoAdmitido155 (iniciativaPropria pedido : Bool) (mesesDesdeMudanca : Nat) (interesseServico : Bool) : Bool :=
  !iniciativaPropria || (pedido && 12 ≤ mesesDesdeMudanca && interesseServico)

theorem convocacao155_59_dias : prestacaoValida155 (.convocacao 59 true) = false := by decide
theorem convocacao155_60_dias : prestacaoValida155 (.convocacao 60 true) = true := by decide
theorem regresso155_11_meses : regressoAdmitido155 true true 11 true = false := by decide
theorem regresso155_12_meses : regressoAdmitido155 true true 12 true = true := by decide

/-! ## Art. 159 -/

structure Reforma159 where
  idade : Nat
  anosReservaForaEfectividade : Nat
  requereuReforma : Bool
  situacao206n4 : Bool
  tempoMinimoEstatutoAposentacao : Bool
  incapazTodoServico : Bool
  parecerJuntaHomologadoPeloCEM : Bool
  optouArt149n1a : Bool
  outrasCondicoesLegais : Bool

/-- Source: DL 236/1999 [anexo] art. 159 n.º 1 and n.º 2 (vigor 2006-01-01). Reform at 65 years of age; after five years in the reserve outside effective service (not for the militar of art. 206 n.º 4); or on request after 60 years of age. -/
def reformaN1 (r : Reforma159) : Bool :=
  65 ≤ r.idade
  || (!r.situacao206n4 && 5 ≤ r.anosReservaForaEfectividade)
  || (r.requereuReforma && 60 ≤ r.idade)

/-- Source: DL 236/1999 [anexo] art. 159 n.º 3 (vigor 2006-01-01). With the minimum service of the Estatuto da Aposentação, reform if declared incapable for all service (junta médica, homologated by the CEM), on option under art. 149 n.º 1 a), or other legal conditions. -/
def reformaN3 (r : Reforma159) : Bool :=
  r.tempoMinimoEstatutoAposentacao &&
    ((r.incapazTodoServico && r.parecerJuntaHomologadoPeloCEM) || r.optouArt149n1a || r.outrasCondicoesLegais)

/-- Source: DL 236/1999 [anexo] art. 159 n.º 1 and 3 (vigor 2006-01-01). The militar passes to reform under n.º 1 or n.º 3. -/
def passaReforma159 (r : Reforma159) : Bool := reformaN1 r || reformaN3 r

/-- Source: DL 236/1999 [anexo] art. 159 n.º 4 (vigor 2006-01-01). For a militar under art. 155 who passed to the reserve below the age limit, the five years outside effective service count from the date the age limit is reached. -/
def inicioContagem159 (art155 : Bool) (dataTransito dataLimiteIdade : Date) : Date :=
  if art155 && dataTransito < dataLimiteIdade then dataLimiteIdade else dataTransito

/-- Literal reading of n.º 1 b), without excluding the militar of art. 206 n.º 4. -/
def reformaB_literal (r : Reforma159) : Bool := 5 ≤ r.anosReservaForaEfectividade

/-- Under the literal reading, the militar of art. 206 n.º 4 with five years outside effective service would both go to reform (159 n.º 1 b)) and to licença ilimitada (206 n.º 4): the exclusion read into b) is needed. -/
theorem literal159_conflita_206n4 (r : Reforma159) (h5 : 5 ≤ r.anosReservaForaEfectividade)
    (h : r.situacao206n4 = true) :
    reformaB_literal r = true ∧ reformaN1 r = (65 ≤ r.idade || (r.requereuReforma && 60 ≤ r.idade)) := by
  unfold reformaB_literal reformaN1
  simp [h, h5]

/-- For the militar of art. 206 n.º 4, request for reform needs 60 years of age (n.º 2) and nothing else in n.º 1. -/
theorem reforma159_206n4_so_aos_60 (r : Reforma159) (h : r.situacao206n4 = true)
    (ha : r.idade < 60) : reformaN1 r = false := by
  unfold reformaN1
  simp [h]
  omega

theorem inicio159_nao_antecipa (a : Bool) (t l : Date) :
    t ≤ inicioContagem159 a t l := by
  unfold inicioContagem159
  by_cases h : (a && decide (t < l)) = true
  · simp [h]; simp at h; exact Nat.le_of_lt h.2
  · simp [h]; exact Nat.le_refl _

/-! ## Art. 170 -/

inductive Categoria170 where
  | oficiais | sargentos | pracas
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 170 n.º 2 (vigor 2007-09-16). Minimum effective service in the category after ingress in the QP: 8 years for oficiais and sargentos (12 for the quadro especial de pilotos aviadores), 4 years for praças. -/
def tempoMinimo170 (c : Categoria170) (pilotoAviador : Bool) : Nat :=
  match c with
  | .oficiais | .sargentos => if pilotoAviador then 12 else 8
  | .pracas => 4

structure Abate170 where
  categoria : Categoria170
  pilotoAviador : Bool
  incapazTodoServicoPeloCEM : Bool
  reuneCondicoesReforma : Bool
  separadoDoServico : Bool
  requereu : Bool
  autorizadoComIndemnizacao : Bool
  anosServicoEfectivoNaCategoria : Nat
  /-- whole months of the summed periods in licença ilimitada -/
  mesesLicencaIlimitada : Nat
  /-- the days left over beyond those months -/
  diasLicencaIlimitada : Nat
  reuneCondicoesReserva : Bool
  /-- absent without news since this day; `none`: not absent -/
  ausenteSemNoticiaDesde : Option Date
  penaExpulsivaDefinitiva : Bool
  /-- the day it is measured: the day the absence ended, or the current day -/
  hoje : Date

/-- Summed time of more than `limit` months. `months` are all the whole months in the sum, and
`days` what is left over, less than a month. -/
def maisDeMeses (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: DL 236/1999 [anexo] art. 170 n.º 1 a) to g) and n.º 2 (vigor 2007-09-16). Removal from
the QP: incapable without reform conditions; separated; request before the minimum service with
authorisation and indemnity (c)) or after it (d)); more than 10 years in licença ilimitada without
reserve conditions; absent more than two years without news; definitive expulsive penalty. -/
def abatido170 (a : Abate170) : Bool :=
  let min := tempoMinimo170 a.categoria a.pilotoAviador
  (a.incapazTodoServicoPeloCEM && !a.reuneCondicoesReforma)
  || a.separadoDoServico
  || (a.anosServicoEfectivoNaCategoria < min && a.requereu && a.autorizadoComIndemnizacao)
  || (min ≤ a.anosServicoEfectivoNaCategoria && a.requereu)
  || (maisDeMeses 120 a.mesesLicencaIlimitada a.diasLicencaIlimitada && !a.reuneCondicoesReserva)
  || a.ausenteSemNoticiaDesde.any (fun d => decide (Law.Prazos.addMonths d 24 < a.hoje))
  || a.penaExpulsivaDefinitiva

/-- Source: DL 236/1999 [anexo] art. 170 n.º 3 (vigor 2007-09-16). The indemnity of n.º 1 c) is fixed by the CEM taking account of course duration and cost; the encoding only fixes which request is one of c) (before the minimum time) and which of d). -/
def pedidoDaAlineaC170 (min anos : Nat) : Bool := anos < min

/-- The requests of c) and d) partition by the minimum time: exactly one of them applies to a given request. -/
theorem c_ou_d_170 (min anos : Nat) :
    (pedidoDaAlineaC170 min anos = true) ≠ (min ≤ anos) := by
  unfold pedidoDaAlineaC170
  simp
  omega

/-- A request after the minimum time needs no authorisation and no indemnity (d), unlike c). -/
theorem pedido_depois_do_minimo_basta (a : Abate170) (h1 : a.requereu = true)
    (h2 : tempoMinimo170 a.categoria a.pilotoAviador ≤ a.anosServicoEfectivoNaCategoria) :
    abatido170 a = true := by
  unfold abatido170
  simp [h1, h2]

/-- Ten years to the day in licença ilimitada do not yet exceed the period of e); ten years and
one day do. -/
theorem licenca170_10_anos :
    abatido170 ⟨.oficiais, false, false, false, false, false, false, 0, 120, 0, false, none, false,
      ⟨2027, 1, 1⟩⟩ = false ∧
    abatido170 ⟨.oficiais, false, false, false, false, false, false, 0, 120, 1, false, none, false,
      ⟨2027, 1, 1⟩⟩ = true := by decide

/-- Without news since 10 January 2025: removed from 11 January 2027 on. -/
example : [10, 11].map (fun d => abatido170 ⟨.oficiais, false, false, false, false, false, false, 0,
    0, 0, false, some ⟨2025, 1, 10⟩, false, ⟨2027, 1, d⟩⟩) = [false, true] := by
  decide

theorem minimo_pilotos_12 : tempoMinimo170 .oficiais true = 12 ∧ tempoMinimo170 .sargentos true = 12 := by decide

/-! ## Art. 173 -/

structure Adido173 where
  noActivo : Bool
  comissaoEspecial : Bool
  inactividadeTemporaria : Bool
  licencaIlimitada : Bool
  comissaoNormal : Bool
  quadrosConjuntosOuCombinados : Bool
  representaPaisOrganismoInternacional : Bool
  adidoDefesaOuServicoJuntoDeles : Bool
  cooperacaoTecnicoMilitar : Bool
  mesesCooperacao : Nat
  casaMilitarPR : Bool
  vencimentoPorOutroDepartamento : Bool
  organismoNaoMilitarOuNaoDependente : Bool
  almiranteOuGeneralNaoCEM : Bool
  aguardaExecucaoSeparacao : Bool
  aguardaPublicacaoReservaOuReforma : Bool
  sustadaTransicaoReserva : Bool
  deficienteFAOptouServicoActivo : Bool
  desertorPrisioneiroDesaparecido : Bool
  expressaDisposicaoLegal : Bool

/-- Source: DL 236/1999 [anexo] art. 173 n.º 1 (vigor 1900-01-01). A militar in the active in comissão especial, inactividade temporária or licença ilimitada is adido ao quadro. -/
def adidoN1 (a : Adido173) : Bool :=
  a.noActivo && (a.comissaoEspecial || a.inactividadeTemporaria || a.licencaIlimitada)

/-- Source: DL 236/1999 [anexo] art. 173 n.º 2 a) to o) (vigor 1900-01-01). A militar in comissão normal is also adido in any of the listed situations (cooperation posts only for at least one year, 12 months); items i) to o) are not limited to comissão normal by the text and are read as standing alone. -/
def adidoN2 (a : Adido173) : Bool :=
  (a.comissaoNormal &&
    (a.quadrosConjuntosOuCombinados || a.representaPaisOrganismoInternacional
     || a.adidoDefesaOuServicoJuntoDeles || (a.cooperacaoTecnicoMilitar && 12 ≤ a.mesesCooperacao)
     || a.casaMilitarPR || a.vencimentoPorOutroDepartamento || a.organismoNaoMilitarOuNaoDependente
     || a.almiranteOuGeneralNaoCEM))
  || a.aguardaExecucaoSeparacao || a.aguardaPublicacaoReservaOuReforma || a.sustadaTransicaoReserva
  || a.deficienteFAOptouServicoActivo || a.desertorPrisioneiroDesaparecido || a.expressaDisposicaoLegal

/-- Source: DL 236/1999 [anexo] art. 173 n.º 1, 2 and 3 (vigor 1900-01-01). Adido ao quadro under n.º 1 or n.º 2; an adido is not counted in the effectives of the quadro especial (n.º 3). -/
def contaNosEfectivos173 (a : Adido173) : Bool := !(adidoN1 a || adidoN2 a)

/-- Eleven months of cooperation in a project in comissão normal does not make the militar adido on that ground. -/
theorem cooperacao173_11_meses (a : Adido173)
    (hc : a.comissaoNormal = true) (hm : a.mesesCooperacao = 11)
    (h0 : a.quadrosConjuntosOuCombinados = false) (h1 : a.representaPaisOrganismoInternacional = false)
    (h2 : a.adidoDefesaOuServicoJuntoDeles = false) (h3 : a.casaMilitarPR = false)
    (h4 : a.vencimentoPorOutroDepartamento = false) (h5 : a.organismoNaoMilitarOuNaoDependente = false)
    (h6 : a.almiranteOuGeneralNaoCEM = false) (h7 : a.aguardaExecucaoSeparacao = false)
    (h8 : a.aguardaPublicacaoReservaOuReforma = false) (h9 : a.sustadaTransicaoReserva = false)
    (h10 : a.deficienteFAOptouServicoActivo = false) (h11 : a.desertorPrisioneiroDesaparecido = false)
    (h12 : a.expressaDisposicaoLegal = false) : adidoN2 a = false := by
  unfold adidoN2
  simp [hc, hm, h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12]

/-! ## Art. 182 -/

inductive Tempo182 where
  | frequenciaEMES
  | frequenciaEnsinoParaHabilitacaoAdmissaoEMES
  | cursoSuperiorDeIngressoPorConcurso (ingressouPorConcurso : Bool) (anosServicoEfectivoNoQuadroAoIngresso : Nat)
  | cursosTirociniosEstagiosHabilitantes
  | afastamentoCompulsivo (reintegradoPorRevisao : Bool)

/-- Source: DL 236/1999 [anexo] art. 182 a) b) c) d) e) (vigor 1900-01-01). Time counted as effective service besides art. 46: EMES attendance; higher education needed for EMES admission; course duration only if ingress by concurso after five completed years of effective service in the quadro; qualifying courses/stages; compulsory removal if reinstated after review. -/
def contaServicoEfectivo182 : Tempo182 → Bool
  | .frequenciaEMES => true
  | .frequenciaEnsinoParaHabilitacaoAdmissaoEMES => true
  | .cursoSuperiorDeIngressoPorConcurso c anos => c && 5 ≤ anos
  | .cursosTirociniosEstagiosHabilitantes => true
  | .afastamentoCompulsivo r => r

theorem curso182_4_anos : contaServicoEfectivo182 (.cursoSuperiorDeIngressoPorConcurso true 4) = false := by decide
theorem curso182_5_anos : contaServicoEfectivo182 (.cursoSuperiorDeIngressoPorConcurso true 5) = true := by decide

/-! ## Art. 184 -/

/-- Source: DL 236/1999 [anexo] art. 184 n.º 1 (vigor 1900-01-01). A militar is on the list of year `anoElaboracao` only if the promotion conditions are met by 31 December of that year. -/
def elegivelParaLista184 (anoElaboracao : Nat) (dataCondicoes : Date) : Bool :=
  decide (dataCondicoes.key ≤ anoElaboracao * 10000 + 1231)

/-- Source: DL 236/1999 [anexo] art. 184 n.º 3 (vigor 1900-01-01). The list for year `ano` is homologated by 15 December and published by 31 December of the preceding year. -/
def prazosLista184 (ano : Nat) (homologacao publicacao : Date) : Bool :=
  decide (homologacao.key ≤ (ano - 1) * 10000 + 1215) && decide (publicacao.key ≤ (ano - 1) * 10000 + 1231)

/-- Source: DL 236/1999 [anexo] art. 184 n.º 4 (vigor 1900-01-01). A list has at most twice the vacancies foreseen for the next year. -/
def tamanhoListaValido184 (militares vagasPrevistas : Nat) : Bool := militares ≤ 2 * vagasPrevistas

/-- Source: DL 236/1999 [anexo] art. 184 n.º 5 (vigor 1900-01-01). A new list for the posto is needed when the vacancies exceed the number of militares on the list. -/
def precisaNovaLista184 (vagasOcorridas militaresNaLista : Nat) : Bool := militaresNaLista < vagasOcorridas

/-- Source: DL 236/1999 [anexo] art. 184 n.º 6, 7 and 8 (vigor 1900-01-01). Validity of a list in months: one year, or six if the CEM so decides; oficiais generais are outside this article. -/
def validadeLista184Meses (cemReduziu : Bool) : Nat := if cemReduziu then 6 else 12

theorem lista184_prazos_limite :
    prazosLista184 2027 ⟨2026, 12, 15⟩ ⟨2026, 12, 31⟩ = true ∧
    prazosLista184 2027 ⟨2026, 12, 16⟩ ⟨2026, 12, 31⟩ = false ∧
    prazosLista184 2027 ⟨2026, 12, 15⟩ ⟨2027, 1, 1⟩ = false := by decide

/-- A list as long as twice the vacancies is allowed and, at that length, never needs a new list on account of n.º 5 when vacancies do not exceed the list. -/
theorem lista184_maxima_cobre_vagas (vagas : Nat) :
    tamanhoListaValido184 (2 * vagas) vagas = true ∧ precisaNovaLista184 vagas (2 * vagas) = false := by
  unfold tamanhoListaValido184 precisaNovaLista184
  simp
  omega

theorem eleg184_31_dezembro :
    elegivelParaLista184 2026 ⟨2026, 12, 31⟩ = true ∧ elegivelParaLista184 2026 ⟨2027, 1, 1⟩ = false := by decide

/-! ## Art. 185 and 189 -/

/-- Source: DL 236/1999 [anexo] art. 185 n.º 1 (vigor 1900-01-01). A militar failing any general condition of art. 56 is excluded from promotion (and must be notified in writing). -/
def excluidoDaPromocao185 (satisfazTodasCondicoesGerais : Bool) : Bool := !satisfazTodasCondicoesGerais

/-- Source: DL 236/1999 [anexo] art. 185 n.º 2 (vigor 1900-01-01). Definitively excluded if, in the same posto, in two years (consecutive or not) he fails for lack of absolute merit any of the first three general conditions. -/
def excluidoDefinitivamente185 (anosFalhaPorFaltaMeritoAbsoluto : Nat) : Bool := 2 ≤ anosFalhaPorFaltaMeritoAbsoluto

inductive Posto189 where
  | cmgCoronel | cfrTenCoronel | sargentoChefe | primeiroTenCapitao | sargentoAjudante | outro
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 189 a) b) c) (vigor 1900-01-01). Years in which being overtaken leads to exclusion from promotion by choice: 2 (CMG/coronel), 3 (CFR/tenente-coronel, sargento-chefe), 4 (1.º tenente/capitão, sargento-ajudante). -/
def anosUltrapassagem189 : Posto189 → Option Nat
  | .cmgCoronel => some 2
  | .cfrTenCoronel | .sargentoChefe => some 3
  | .primeiroTenCapitao | .sargentoAjudante => some 4
  | .outro => none

/-- Source: DL 236/1999 [anexo] art. 189 (vigor 1900-01-01). Excluded from promotion by choice if not promoted and overtaken by a less senior militar of the same posto and quadro in at least the stated number of years (consecutive or not). -/
def excluidoPorEscolha189 (p : Posto189) (naoPromovido : Bool) (anosUltrapassado : Nat) : Bool :=
  naoPromovido && match anosUltrapassagem189 p with
    | some n => n ≤ anosUltrapassado
    | none => false

theorem exclusao189_mais_curta_nos_postos_altos :
    anosUltrapassagem189 .cmgCoronel = some 2 ∧ anosUltrapassagem189 .cfrTenCoronel = some 3 ∧
    anosUltrapassagem189 .primeiroTenCapitao = some 4 := by decide

theorem exclusao189_um_ano_nao_basta (p : Posto189) : excluidoPorEscolha189 p true 1 = false := by
  cases p <;> decide

/-! ## Art. 198 -/

/-- Source: DL 236/1999 [anexo] art. 198 n.º 1 (vigor 1900-01-01). Courses of specialisation or qualification and their requirements are published in ordem de serviço at least 60 days ahead. -/
def publicacaoCurso198Valida (diasAntecedencia : Nat) : Bool := 60 ≤ diasAntecedencia

/-- Source: DL 236/1999 [anexo] art. 198 n.º 3 (vigor 1900-01-01). A militar with the course may leave effective service only after the minimum period fixed by the CEM, or, at his request, if the CEM instead fixed an indemnity to the State. -/
def podeDeixarServico198 (cumpriuPeriodoMinimo : Bool) (pediuAlternativa indemnizacaoFixada : Bool) : Bool :=
  cumpriuPeriodoMinimo || (pediuAlternativa && indemnizacaoFixada)

theorem curso198_59_dias : publicacaoCurso198Valida 59 = false := by decide
theorem curso198_sem_periodo_nem_indemnizacao : podeDeixarServico198 false true false = false := by decide

/-! ## Art. 202 -/

/-- Source: DL 236/1999 [anexo] art. 202 a) b) c) (vigor 1900-01-01). Extraordinary evaluation when the evaluated is transferred and at least six months have passed since the last evaluation; when any evaluator finds a re-evaluation justified and timely; or when so determined by a superior. -/
def avaliacaoExtraordinaria202 (transferido : Bool) (mesesDesdeUltima : Nat) (avaliadorConsidera : Bool)
    (determinadaSuperiormente : Bool) : Bool :=
  (transferido && 6 ≤ mesesDesdeUltima) || avaliadorConsidera || determinadaSuperiormente

theorem transferencia202_5_meses : avaliacaoExtraordinaria202 true 5 false false = false := by decide
theorem transferencia202_6_meses : avaliacaoExtraordinaria202 true 6 false false = true := by decide

/-! ## Art. 204 -/

/-- Source: DL 236/1999 [anexo] art. 204 n.º 1 and n.º 2 (vigor 1900-01-01). Licença registada
only on the militar's request, never for less than one month at a time, and at most six months,
summed, per five-year period.

`diasJaGozados`: the days already taken beyond the whole months. -/
def licencaRegistadaConcedivel204 (requerida : Bool)
    (mesesJaGozados diasJaGozados mesesPedidos : Nat) : Bool :=
  requerida && 1 ≤ mesesPedidos && !maisDeMeses 6 (mesesJaGozados + mesesPedidos) diasJaGozados

/-- Once more than five months were taken in the period, no licença can be granted: the remainder
is below the one-month minimum. -/
theorem licenca204_resto_inutil (g d m : Nat) (h : maisDeMeses 5 g d = true) :
    licencaRegistadaConcedivel204 true g d m = false := by
  simp [licencaRegistadaConcedivel204, maisDeMeses] at *
  omega

/-- With five months and twenty days taken, one more month would pass the six. -/
example : licencaRegistadaConcedivel204 true 5 20 1 = false ∧
    licencaRegistadaConcedivel204 true 5 0 1 = true := by decide

theorem licenca204_imposta_nunca : licencaRegistadaConcedivel204 false 0 0 1 = false := by decide

/-! ## Art. 206 -/

/-- Source: DL 236/1999 [anexo] art. 206 n.º 1 and n.º 2 (vigor 2006-01-01). Licença ilimitada may be granted by the CEM for at least one year (12 months), on request or on option for illness, and only to a militar with at least eight years of effective service after ingress in the QP. -/
def licencaIlimitadaConcedivel206 (requerida deferida optouPorDoenca : Bool) (mesesPedidos anosServicoAposIngresso : Nat) : Bool :=
  (requerida && deferida || optouPorDoenca) && 12 ≤ mesesPedidos && 8 ≤ anosServicoAposIngresso

/-- Source: DL 236/1999 [anexo] art. 206 n.º 3 (vigor 2006-01-01). The CEM may cancel the licença at any time for a militar in the active; for one in the reserve only in a state of siege or war. -/
def cancelavel206 (noActivo noReserva estadoSitioOuGuerra : Bool) : Bool :=
  noActivo || (noReserva && estadoSitioOuGuerra)

/-- Source: DL 236/1999 [anexo] art. 206 n.º 4 (vigor 2006-01-01). A militar in the reserve under art. 152 n.º 1 b) passes to licença ilimitada after five years (consecutive or not) in the reserve outside effective service. -/
def passaALicenca206n4 (reservaPorArt152b : Bool) (anosForaEfectividade : Nat) : Bool :=
  reservaPorArt152b && 5 ≤ anosForaEfectividade

/-- Source: DL 236/1999 [anexo] art. 206 n.º 5 (vigor 2006-01-01). A militar in the active or the reserve may interrupt a licença granted more than one year ago, returning 90 days after the declaration, or earlier on request if the CEM authorises. (Returns the day of return, or none if not allowed.) -/
def regresso206n5 (declaracao concessao : Date) (pedidoAntecipacaoAutorizado : Bool)
    (diasAntecipados : Nat) : Option Date :=
  if Law.Prazos.addMonths concessao 12 < declaracao then
    some (declaracao.addDays (if pedidoAntecipacaoAutorizado then 90 - min 90 diasAntecipados else 90))
  else none

/-- Source: DL 236/1999 [anexo] art. 206 n.º 7 (vigor 2006-01-01). In the active, at most 10 years (consecutive or not) in licença ilimitada, after which the militar passes to the reserve or, without that right, is removed from the QP. -/
inductive Destino206 | mantem | reserva | abatido
  deriving DecidableEq, Repr

def destino206n7 (mesesEmLicenca diasEmLicenca : Nat) (temDireitoReserva : Bool) : Destino206 :=
  if maisDeMeses 120 mesesEmLicenca diasEmLicenca then
    (if temDireitoReserva then .reserva else .abatido)
  else .mantem

/-- Source: DL 236/1999 [anexo] art. 206 n.º 8 (vigor 2006-01-01). A militar in licença ilimitada has no right to remuneration and cannot be promoted. -/
def direitoRemuneracaoOuPromocao206 (_emLicencaIlimitada : Bool) : Bool := !_emLicencaIlimitada

theorem licenca206_7_meses_nao : licencaIlimitadaConcedivel206 true true false 11 10 = false := by decide
theorem licenca206_7_anos_nao : licencaIlimitadaConcedivel206 true true false 12 7 = false := by decide
theorem licenca206_doenca_ainda_exige_8_anos : licencaIlimitadaConcedivel206 false false true 12 7 = false := by decide

/-- On the day the first year ends the licença cannot be interrupted yet ("há mais de um ano"). -/
theorem interrupcao206_um_ano_nao (declaracao concessao : Date) (b : Bool) (n : Nat)
    (h : ¬ Law.Prazos.addMonths concessao 12 < declaracao) :
    regresso206n5 declaracao concessao b n = none := by
  simp [regresso206n5, h]

/-- Declared the day after the first year ends: return 90 days later. -/
theorem interrupcao206_90_dias :
    regresso206n5 ⟨2027, 1, 1⟩ ⟨2025, 12, 31⟩ false 0 = some ⟨2027, 4, 1⟩ := by decide

theorem licenca206_dez_anos_ainda_mantem :
    destino206n7 120 0 true = .mantem ∧ destino206n7 120 1 true = .reserva ∧
      destino206n7 120 1 false = .abatido := by decide

/-- Ten years and twenty days in licença ilimitada exceed ten years: the militar no longer stays
(206 n.º 7) and, without the right to the reserve, is removed (170 n.º 1 e)). -/
example : destino206n7 120 20 false = .abatido ∧
    abatido170 ⟨.oficiais, false, false, false, false, false, false, 0, 120, 20, false, none, false,
      ⟨2027, 1, 1⟩⟩ = true := by decide

/-- Art. 170 n.º 1 e) and art. 206 n.º 7 agree on the 10-year limit: one who exceeds it without reserve rights is removed in both. -/
theorem abate170_e_206n7_coincidem (meses dias : Nat) :
    (destino206n7 meses dias false = .abatido) ↔ (maisDeMeses 120 meses dias = true) := by
  unfold destino206n7
  by_cases h : maisDeMeses 120 meses dias = true <;> simp [h]

/-! ## Art. 213 -/

inductive Formacao213 | licenciatura | bacharelato
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 213 n.º 2 (vigor 1900-01-01). Years of anticipation of the seniority: the complete years by which course plus stage/tirocínio (in months) exceeds 5 years (licenciatura) or 3 years (bacharelato). -/
def anosAntecipacao213 (f : Formacao213) (mesesCursoMaisEstagio : Nat) : Nat :=
  (mesesCursoMaisEstagio - 12 * (match f with | .licenciatura => 5 | .bacharelato => 3)) / 12

/-- Source: DL 236/1999 [anexo] art. 213 n.º 2 (vigor 1900-01-01). As a rule the seniority is 1 October of the year of conclusion of the course, anticipated by the years of n.º 2 a) or b). -/
def antiguidade213 (f : Formacao213) (anoConclusao mesesCursoMaisEstagio : Nat) : Date :=
  ⟨anoConclusao - anosAntecipacao213 f mesesCursoMaisEstagio, 10, 1⟩

theorem antecipacao213_licenciatura_5_anos : anosAntecipacao213 .licenciatura 60 = 0 := by decide
theorem antecipacao213_licenciatura_7_anos : anosAntecipacao213 .licenciatura 84 = 2 := by decide
theorem antecipacao213_bacharelato_5_anos : anosAntecipacao213 .bacharelato 60 = 2 := by decide
theorem antiguidade213_exemplo : antiguidade213 .licenciatura 2020 84 = ⟨2018, 10, 1⟩ := by decide

/-- For the same total duration a bacharelato never gets less anticipation than a licenciatura. -/
theorem bacharelato213_antecipa_mais (m : Nat) :
    anosAntecipacao213 .licenciatura m ≤ anosAntecipacao213 .bacharelato m := by
  show (m - 12 * 5) / 12 ≤ (m - 12 * 3) / 12
  apply Nat.div_le_div_right
  omega

/-! ## Art. 217 -/

inductive Posto217 where
  | guardaMarinha | segundoTen | primeiroTen | capTen | cfr | cmg
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 217 n.º 1 a) to f) (vigor 1900-01-01). Minimum years in each posto for access to the next: 1, 4, 6, 4, 4, 3. -/
def tempoMinimo217 : Posto217 → Nat
  | .guardaMarinha => 1 | .segundoTen => 4 | .primeiroTen => 6
  | .capTen => 4 | .cfr => 4 | .cmg => 3

/-- Source: DL 236/1999 [anexo] art. 217 n.º 1 and n.º 2 (vigor 1900-01-01). Access to the next posto needs the minimum time in the posto, and for access to capitão-de-mar-e-guerra/coronel (from capitão-de-fragata/tenente-coronel) also 20 years of effective service since ingress as an officer in the QP. -/
def acessoPosto217 (p : Posto217) (anosNoPosto anosServicoEfectivoDesdeIngresso : Nat) : Bool :=
  tempoMinimo217 p ≤ anosNoPosto && (p != .cfr || 20 ≤ anosServicoEfectivoDesdeIngresso)

/-- Minimum rank times alone add to 1+4+6+4 = 15 years before the 4 years as CFR; the 20-year global time of n.º 2 is a real constraint only through the other times in the career. -/
theorem soma_minimos_ate_cfr : tempoMinimo217 .guardaMarinha + tempoMinimo217 .segundoTen
    + tempoMinimo217 .primeiroTen + tempoMinimo217 .capTen + tempoMinimo217 .cfr = 19 := by decide

/-- The rank minima up to and including capitão-de-fragata total 19 years, one year less than the 20 years of n.º 2, so n.º 2 binds even for a career of minimum stays. -/
theorem global217_vincula : acessoPosto217 .cfr 4 19 = false := by decide

theorem global217_20_anos : acessoPosto217 .cfr 4 20 = true := by decide

/-! ## Art. 220 -/

/-- Source: DL 236/1999 [anexo] art. 220 (vigor 1900-01-01). An almirante or general who ceases the functions that determined his promotion passes to the reserve 120 days after the cessation, unless before the end of that period he is appointed to a post requiring that rank or to functions legally compatible with it. `nomeacaoDia` is the day after cessation on which such appointment was made. -/
def transitaReserva220 (nomeacaoDia : Option Nat) : Bool :=
  match nomeacaoDia with
  | some d => 120 ≤ d
  | none => true

def dataReserva220 (cessacao : Date) : Date := cessacao.addDays 120

theorem reserva220_dia_119 : transitaReserva220 (some 119) = false := by decide
theorem reserva220_dia_120 : transitaReserva220 (some 120) = true := by decide
theorem reserva220_data : dataReserva220 ⟨2026, 1, 1⟩ = ⟨2026, 5, 1⟩ := by decide

/-! ## Art. 228 -/

/-- Source: DL 236/1999 [anexo] art. 228 n.º 2 (vigor 1900-01-01). Embarkation time counts if served in armed ships and the officer belongs to the crew of the force or unit, or, embarked on a mission, performs the functions of the officers of the complement. -/
def contaTempoEmbarque228 (naviosArmados pertenceGuarnicao embarcadoEmDiligencia desempenhaFuncoesLotacao : Bool) : Bool :=
  naviosArmados && (pertenceGuarnicao || (embarcadoEmDiligencia && desempenhaFuncoesLotacao))

/-- Source: DL 236/1999 [anexo] art. 228 n.º 4 (vigor 1900-01-01). Navigation time is time at sea plus time inside bars, rivers or closed ports that is preliminary or complementary navigation to that at sea. -/
def contaTempoNavegacao228 (noMar : Bool) (dentroDeBarrasRiosPortos preliminarOuComplementar : Bool) : Bool :=
  noMar || (dentroDeBarrasRiosPortos && preliminarOuComplementar)

/-- Source: DL 236/1999 [anexo] art. 228 n.º 5 (vigor 1900-01-01). One hour of flight time is equivalent to four hours of navigation time. -/
def horasNavegacaoEquivalentes228 (horasNavegacao horasVoo : Nat) : Nat := horasNavegacao + 4 * horasVoo

/-- Source: DL 236/1999 [anexo] art. 228 n.º 3 (vigor 1900-01-01). Helicopter-service time counts for a militar specialised in helicopters serving in the helicopter squadron or in helicopter units or services. -/
def contaTempoHelicopteros228 (especializadoHelicopteros servicoEmUnidadesHelicopteros : Bool) : Bool :=
  especializadoHelicopteros && servicoEmUnidadesHelicopteros

theorem embarque228_em_diligencia_sem_funcoes : contaTempoEmbarque228 true false true false = false := by decide
theorem voo228_100h_valem_400h : horasNavegacaoEquivalentes228 0 100 = 400 := by decide

/-! ## Art. 230 -/

/-- Source: DL 236/1999 [anexo] art. 230 n.º 1 (vigor 1900-01-01). The CEMA may dispense from embarkation or shore apprenticeships, in one posto only, an officer prevented by exceptional service convenience. -/
def dispensaCEMA230 (impedidoPorConvenienciaExcepcional : Bool) (postosDispensados : Nat) : Bool :=
  impedidoPorConvenienciaExcepcional && postosDispensados ≤ 1

/-- Source: DL 236/1999 [anexo] art. 230 n.º 2 (vigor 1900-01-01). For junior officers in the named areas, the embarkation time required for promotion may be reduced by up to half, replaced by service time in those units (the replacement is at least the reduction). -/
def reducaoEmbarque230Valida (exigido reducao servicoSubstituto : Nat) : Bool :=
  2 * reducao ≤ exigido && reducao ≤ servicoSubstituto

/-- Source: DL 236/1999 [anexo] art. 230 n.º 3 (vigor 1900-01-01). With at least one year of service in the named units, the navigation time required for promotion is halved. -/
def navegacaoExigida230 (exigido : Nat) (anosServicoNasUnidades : Nat) : Nat :=
  if 1 ≤ anosServicoNasUnidades then exigido / 2 else exigido

theorem dispensa230_dois_postos : dispensaCEMA230 true 2 = false := by decide
theorem navegacao230_meio_ano_nao : navegacaoExigida230 100 0 = 100 := by decide
theorem navegacao230_um_ano : navegacaoExigida230 100 1 = 50 := by decide

/-! ## Arts. 239, 240, 242, 243 (Army) -/

inductive Ramo where
  | arma | medico | veterinario | servico
  deriving DecidableEq, Repr

/-- Years served in each kind of place, for the "dois anos" rules of arts. 239, 240, 242. -/
structure Locais where
  anosUnidadesCentrosEscolas : Nat
  anosHospitaisMilitares : Nat
  anosFuncoesEspecificasServico : Nat

/-- Source: DL 236/1999 [anexo] art. 239 n.º 2 a) b) c) (vigor 1900-01-01). Years that qualify for the two-year requirement: armas in units, centros de instrução or escolas práticas; médicos and veterinários in military hospitals or in units/centres/schools of any arm or service; serviços in specific functions of the service. -/
def anosQualificantes (r : Ramo) (l : Locais) : Nat :=
  match r with
  | .arma => l.anosUnidadesCentrosEscolas
  | .medico | .veterinario => l.anosUnidadesCentrosEscolas + l.anosHospitaisMilitares
  | .servico => l.anosFuncoesEspecificasServico

/-- Source: DL 236/1999 [anexo] art. 239 n.º 1 and n.º 2 (vigor 1900-01-01). Promotion to capitão: the time of art. 218 (input), the curso de promoção a capitão or equivalent, and two years of it in the places of n.º 2. -/
def promocaoCapitao239 (art218 cursoAprovado : Bool) (r : Ramo) (l : Locais) : Bool :=
  art218 && cursoAprovado && 2 ≤ anosQualificantes r l

structure Major240 where
  cursoOficialSuperior : Bool
  anosComandoComoCapitao : Nat
  informacaoFavoravel : Bool
  comandoEquivalenteDespachoCEME : Bool
  grauGeneralistaOuEspecialista : Bool
  comandoChefiaDireccaoComoCapitao : Bool

/-- Source: DL 236/1999 [anexo] art. 240 n.º 1 a) b) c) d) and n.º 2 (vigor 1900-01-01). Promotion to major: art. 218 time, officer-superior course, a branch-specific condition (arms: at least one year in command with favourable information; médicos: generalist/specialist degree; services and veterinarians: command, chefia or direction with favourable information), and two years in the places of n.º 2. -/
def promocaoMajor240 (art218 : Bool) (r : Ramo) (m : Major240) (l : Locais) : Bool :=
  art218 && m.cursoOficialSuperior && 2 ≤ anosQualificantes r l &&
    match r with
    | .arma => 1 ≤ m.anosComandoComoCapitao && m.informacaoFavoravel
    | .medico => m.grauGeneralistaOuEspecialista
    | .veterinario | .servico => m.comandoChefiaDireccaoComoCapitao && m.informacaoFavoravel

structure Coronel242 where
  anosComandoComoOficialSuperior : Nat
  informacaoFavoravel : Bool
  grauConsultor : Bool
  anosQualificantesMajorTenCor : Nat

/-- Source: DL 236/1999 [anexo] art. 242 n.º 1 a) b) c) and n.º 2 (vigor 1900-01-01). Promotion to coronel: art. 218 times, a branch condition (arms and services: at least one year in command/chefia with favourable information; médicos: grau de consultor), and two years as major and tenente-coronel in units of their arm or in service-specific functions. -/
def promocaoCoronel242 (art218 : Bool) (r : Ramo) (c : Coronel242) : Bool :=
  art218 && 2 ≤ c.anosQualificantesMajorTenCor &&
    match r with
    | .medico => c.grauConsultor
    | .arma | .veterinario | .servico => 1 ≤ c.anosComandoComoOficialSuperior && c.informacaoFavoravel

/-- Source: DL 236/1999 [anexo] art. 243 a) b) c) (vigor 1900-01-01). Promotion to major-general: art. 218 time, curso superior de comando e direcção, and for coronéis of arms and services at least one consecutive year in command as coronel or tenente-coronel with favourable information. (Medical colonels have no such condition in the text.) -/
def promocaoMajorGeneral243 (art218 cursoSuperior : Bool) (r : Ramo) (anosSeguidosComando : Nat) (informacaoFavoravel : Bool) : Bool :=
  art218 && cursoSuperior &&
    match r with
    | .medico => true
    | .arma | .veterinario | .servico => 1 ≤ anosSeguidosComando && informacaoFavoravel

theorem capitao239_arma_so_unidades :
    promocaoCapitao239 true true .arma ⟨0, 5, 5⟩ = false := by decide
theorem capitao239_medico_hospital :
    promocaoCapitao239 true true .medico ⟨0, 2, 0⟩ = true := by decide

/-- Colonel of the medical branch is exempt from the command condition of art. 243 b)/c), the text mentioning only arms and services. -/
theorem mg243_medico_sem_comando :
    promocaoMajorGeneral243 true true .medico 0 false = true := by decide

/-! ## Art. 253 (Air Force pilots) -/

structure Piloto253 where
  eficienciaComprovada : Bool
  boasInformacoes : Bool
  reconhecidaCompetencia : Bool
  servicoUnidadesAereasComoAlferes : Bool
  anosUnidadesAereasComoTenente : Nat
  horasVooAlferesETenente : Nat
  cursoBasicoComando : Bool
  anosUnidadesAereasComoCapitao : Nat
  horasVooCapitao : Nat
  mesesFuncoesEspecialidadeSubalternoOuCapitao : Nat
  cursoGeralGuerraAerea : Bool
  anosUnidadesComoMajor : Nat
  horasVooMajor : Nat
  anosComandoOuChefiaComoOficialSuperior : Nat
  anosUnidadesComoOficialSuperior : Nat
  necessidadesFAImpuseramOutrasFuncoes : Bool
  anosComandanteGrupoOuEsquadra : Nat
  horasVooOficialSuperior : Nat
  anosComandoUnidadeBaseComoCoronelOuTenCor : Nat
  cursoSuperiorGuerraAerea : Bool

inductive PostoPiloto | tenente | capitao | major | tenenteCoronel | coronel | majorGeneral
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 253 n.º 2 to n.º 7 (vigor 1900-01-01). Special conditions for promotion of Air Force pilot officers to the given posto (the first of the cumulative conditions of art. 218, `art218`, is an input, n.º 1): service in air units, hours of flight, courses, command periods. -/
def promocaoPiloto253 (art218 : Bool) (p : PostoPiloto) (f : Piloto253) : Bool :=
  art218 &&
  match p with
  | .tenente => f.servicoUnidadesAereasComoAlferes && f.eficienciaComprovada
  | .capitao =>
      3 ≤ f.anosUnidadesAereasComoTenente && f.eficienciaComprovada
      && 500 ≤ f.horasVooAlferesETenente && f.cursoBasicoComando
  | .major =>
      2 ≤ f.anosUnidadesAereasComoCapitao && f.eficienciaComprovada
      && 400 ≤ f.horasVooCapitao
      && 12 ≤ f.mesesFuncoesEspecialidadeSubalternoOuCapitao && f.boasInformacoes
      && f.cursoGeralGuerraAerea
  | .tenenteCoronel =>
      2 ≤ f.anosUnidadesComoMajor && f.reconhecidaCompetencia && 250 ≤ f.horasVooMajor
  | .coronel =>
      4 ≤ f.anosUnidadesComoOficialSuperior && f.reconhecidaCompetencia
      && (4 ≤ f.anosComandoOuChefiaComoOficialSuperior || f.necessidadesFAImpuseramOutrasFuncoes)
      && 1 ≤ f.anosComandanteGrupoOuEsquadra && f.boasInformacoes
      && 400 ≤ f.horasVooOficialSuperior
  | .majorGeneral =>
      1 ≤ f.anosComandoUnidadeBaseComoCoronelOuTenCor && f.reconhecidaCompetencia && f.cursoSuperiorGuerraAerea

end Law.Acts.DL_236_1999.P013
