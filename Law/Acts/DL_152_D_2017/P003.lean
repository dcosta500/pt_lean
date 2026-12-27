import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 152-D/2017 (produtos e embalagens, SIRER, SDR) — batch 003: registration, authorised representatives, reusable packaging, targets, deposit-refund system

## Formalized
Articles 19 (registration and SIRER deadlines), 20 (authorised representative), 23 (reusable packaging systems),
24 (own collection network of the entidades gestoras), 25-A (reusable packaging in HORECA), 26 (essential
requirements), 28 (marking), 29 (recovery and recycling targets), 29-A (self-regulation and reuse deadlines),
30 (sampling of lots, n.º 6), 30-B (scope of the SDR), 30-D (SDR collection targets), 30-F (refund of the deposit),
30-G (collection point network, tacit authorisation), 30-H (retail collection points), 30-J (collection, transport
and treatment).

## Modelling choices
* Dates use `Law.Date`. A deadline "até ao dia D", or "no prazo de N dias", includes its last day.
* Percentages are `Rate` (milli-percent): 22,5 % is `22500`. A target is met when `recycled * 100000 >= rate * total`.
* Areas of shops are natural numbers in hundredths of a square metre (400 m2 is `40000`).
* Facts the statute leaves to judgment ("motivo", "dúvidas fundadas", "comprovada falta de condições", "densidade
  mínima suficiente") are `Bool` inputs. Terms to be agreed between the parties, set by licence, by ERSAR or by the APA
  (prazo "a acordar", contrapartidas, methods of calculation) are not decided here.
* Where a rule is a permission ("pode") the function says whether the act is permitted; where a duty ("deve"), whether
  the duty is complied with or arises.

## Readings
* Periods: the rule of the act is in the header of `P001`. Those of arts. 19, 23, 24, 28 n.º 7 and
  30-F n.º 6 are for an act or a report: consecutive days, months or a fixed date, whose end passes
  from a Sunday or holiday (Código Civil, arts. 279 e) and 296). Other reading of the «30 dias» of
  art. 19 n.º 10, told to the APA: a period of the procedure, in working days (DL 4/2015 [anexo]
  art. 87 c)).
* 30-F n.º 6: «não pode ser superior a 30 dias seguidos» is read as a period, so its end moves.
  Other reading: a ceiling that never moves.
* 30-G n.ºs 5 and 6: «60 dias consecutivos» of an administrative procedure; the end also passes
  from a Saturday, when the service is closed (DL 4/2015 [anexo] art. 87 f)).
* 30-G n.º 6: the silence only counts after the last day. Other reading, of DL 4/2015 [anexo] art.
  130 n.º 2: a notification sent on the first working day after it is still in time.
* 30-J n.º 7: both periods of 60 days are consecutive and their end passes from a Sunday or
  holiday: the text does not say «consecutivos», as art. 30-G n.º 5 does, but the one who notifies
  is the entidade gestora and the pronouncement is not a step of an administrative procedure.
  Other reading: working days.
* 29-A n.º 6: «até 1 de janeiro de 2025», a holiday, does not pass: it is a result to have on that
  date more than an act before someone. Other reading: it passes to 2 January.
* The advance of 15 days of art. 20 n.º 4 is counted back and does not pass, nor do the targets of
  31 December (arts. 29 and 30-D).
* 30-D n.º 1 fixes no minimum for 2028 nor after 2029, so `cumpreMetaSDR` asks nothing then, even
  with nothing collected. The 2028 target comes from the licences (n.º 2).
* 30-F n.º 1 a): «designadamente» opens the list, so a manual point may use any form, at the exact
  value of the deposit (the value is not an input). The list of b) is read as closed.
* 30-F n.º 7: «de modo a impedir a correta identificação» is read with the label only, so a damaged
  packaging is never refunded. Other reading: the words also cover the damage, and a damaged
  packaging that can still be identified is refunded.
* 30-H n.ºs 2 and 3: the dispensation of n.º 2 is from the duty of n.º 1, so a dispensed shop that
  still opts for an automatic point accepts all SDR packaging (n.º 3). Other reading: n.º 3 only
  reaches shops bound by n.º 1. The exemption of n.º 4 is read as prevailing over n.º 3.
* 19 n.º 2: the year `n` is the year of submission; both declarations have the same deadline, 31 March of `n`.
* 19 n.º 3: the two prohibitions are cumulative: delegation needs a contract, may not go to an entidade gestora de
  sistemas integrados, and is never possible for the inscrição.
* 20 n.º 1 only lets a producer established in another EU Member State appoint a representative voluntarily; a producer
  from a third country can only appoint one through n.º 2 (distance selling), see `terceiro_sem_venda_distancia`.
* 23 n.º 3: the merchant need not accept packaging when the type, or the format, or the brand is not sold by him;
  he must accept it only if he sells all three.
* 24 n.º 8 refers to "os objetivos referidos no n.º 5"; n.º 5 sets no objectives (the objectives are those of n.º 6, set
  by APA under artigo 30.º n.º 4). It is read as n.º 6; the model uses the failure of the n.º 6 objectives.
* 25-A n.º 2 does not say again that it concerns HORECA; it is read as the means of complying with n.º 1, hence as
  concerning supplies for immediate on-site consumption in HORECA (`destinadoHoreca`).
* 28 n.º 1 (non-reusable packaging not marked) gives way to n.º 4 (SDR packaging is marked), which is the special
  rule (`sdr_embalagem_marcada_apesar_n1`).
* 29 n.º 1 b): "entre, no mínimo, 55 % e, no máximo, 80 %" is read as an interval that the overall recycled share has to
  lie in. n.º 8 (predominant material) concerns n.º 1 a) to c); n.º 9 (by constituent material) concerns n.os 3 and 5.
* 30-B n.º 1: "inferior a 3 litros" is strict; n.º 3 "mais de 25 %" is strict; "após a data" is strict.
* 30-D n.º 2: "evolução anual crescente" is read as strictly increasing year on year, from 2026 to 2029.
* 30-G / 30-J: silence after the period gives the tacit result (authorised / the entidade gestora assumes); a decision
  that arrives after the period does not undo it.
* 30-G / 30-J: a decision or pronouncement only counts from its date (`≤ hoje`).
* 30-H n.º 4: the exemptions apply "independentemente da área", so they also lift the n.º 1 a) duty of a large shop
  with little food trade (`grande_sem_alimentar_isenta`).

## Findings
None. The cross-reference slip in 24 n.º 8 is a drafting matter, not a conflict that a theorem can show. The gap for
non-separable ECAL packaging in 29 n.º 8 (`ecal_fora_do_n8`) is read as leaving them to the general rule of reporting
by the packaging as a whole, not as a defect.

## Left out
* Administrative cooperation and competences (19 n.os 4, 5, 8, 9, 11; 20 n.º 6; 23 n.os 5, 6, 7, 10, 12, 14 to 18; 25-A n.º 4 (study due 31 December 2022, spent);
  24 n.os 1 to 5, 7, 9; 26 n.os 1, 4; 28 n.os 2, 3, 6, 8; 29 n.º 6 is modelled, n.º 10 revoked;
  30 n.os 1 to 5;
  30-B n.º 5; 30-D n.os 3 to 5; 30-G n.os 1, 3, 4; 30-J n.os 1 to 4, 9 to 12) where there is no decidable condition
  beyond what is modelled.
* Art. 23-A (pilot incentive project to 31 December 2019) is triaged as spent.
* Rules that are a single fact: the producer states the registration number on invoices and
  transport documents (19 n.º 6); the six intervenientes of 19 n.º 7 b) are subject to
  registration; the deposit of consumer products is mandatory, optional for the others, and
  refunded only on return (23 n.º 2); reusable packaging waste stays out of the municipal circuits
  (23 n.º 9); only packaging meeting anexo VIII is placed on the market (26 n.º 2); the marking of
  rented packaging attests its inclusion in the reuse system (28 n.º 9); only the points of 30-G
  n.º 1 c) need authorisation (30-G n.º 2).
-/

namespace Law.Acts.DL_152_D_2017.P003

open Law
open Law.Prazos (addMonths calendario cpaEnd fimDoPrazo passaFim)

/-- A percentage target `alvo` (milli-percent) is met when `valor` is at least that share of `total` (weights). -/
def atinge (valor total : Nat) (alvo : Rate) : Bool :=
  decide (alvo * (total : Int) ≤ (valor : Int) * 100000)

/-! ## 19 — registration and SIRER -/

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 2 (vigor 2024-03-27). Last day in
year `n` for the two yearly declarations: 31 March of `n`, passed from a Sunday or holiday. -/
def prazoDeclaracoes19 (n : Nat) : Date := passaFim ⟨n, 3, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 2 (vigor 2024-03-27). Both the correction declaration for `n-1` and the estimate declaration for `n` were submitted (`none`: not submitted) by 31 March of year `n`. -/
def declaracoesTempestivas (n : Nat) (correcao estimativa : Option Date) : Bool :=
  (match correcao with | some d => decide (d ≤ prazoDeclaracoes19 n) | none => false) &&
  (match estimativa with | some d => decide (d ≤ prazoDeclaracoes19 n) | none => false)

/-- 31 March 2024 was Easter Sunday: the declarations of 1 April are in time. -/
example : [1, 2].map (fun d =>
    declaracoesTempestivas 2024 (some ⟨2024, 4, d⟩) (some ⟨2024, 4, d⟩)) = [true, false] := by
  decide +kernel

/-- What a responsibility may concern under artigo 19.º n.º 3. -/
inductive ObjetoResponsabilidade | inscricao | submissaoDeDados
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 3 (vigor 2024-03-27). The responsibility may be delegated only if the contract provides it, not to an entidade gestora de sistemas integrados, and never the inscrição. -/
def podeDelegar (previstoEmContrato : Bool) (delegadoEmEntidadeGestora : Bool) (objeto : ObjetoResponsabilidade) : Bool :=
  previstoEmContrato && !delegadoEmEntidadeGestora && decide (objeto = .submissaoDeDados)

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 7 c) (vigor 2024-03-27). The chronological records are kept for at least five years (`anos`). -/
def registosPreservadosREEE (anos : Nat) : Bool := decide (5 ≤ anos)

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 10 (vigor 2024-03-27). A change in the registered information is communicated to the APA within 30 days after it occurs. -/
def alteracaoComunicadaATempo (ocorrencia comunicacao : Date) : Bool :=
  decide (comunicacao ≤ fimDoPrazo ocorrencia 30)

/-- Source: DL 152-D/2017 [decreto] art. 19 n.º 12 (vigor 2024-03-27). The APA publishes the list of registered producers by 15 January of the year (`ano`). -/
def listaPublicadaATempo (ano : Nat) (publicacao : Date) : Bool :=
  decide (publicacao ≤ passaFim ⟨ano, 1, 15⟩)

/-- The 30th day after 6 February 2026 is Sunday, 8 March; 15 January 2034 is a Sunday. -/
example : [9, 10].map (fun d => alteracaoComunicadaATempo ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) =
      [true, false] ∧
    [16, 17].map (fun d => listaPublicadaATempo 2034 ⟨2034, 1, d⟩) = [true, false] := by
  decide +kernel

/-- A deadline is the same for both declarations (19 n.º 2). -/
theorem declaracoes_mesmo_prazo (n : Nat) (a b : Date) :
    declaracoesTempestivas n (some a) (some b) = true ↔ a ≤ prazoDeclaracoes19 n ∧ b ≤ prazoDeclaracoes19 n := by
  simp [declaracoesTempestivas]

/-- The inscrição can never be delegated, whatever the contract says (19 n.º 3). -/
theorem inscricao_nunca_delegavel (c e : Bool) : podeDelegar c e .inscricao = false := by
  simp [podeDelegar]

/-- No delegation to an entidade gestora de sistemas integrados (19 n.º 3). -/
theorem delegacao_nao_a_entidade_gestora (c : Bool) (o : ObjetoResponsabilidade) :
    podeDelegar c true o = false := by
  simp [podeDelegar]

/-! ## 20 — authorised representative -/

/-- Where an economic agent is established. -/
inductive Estabelecimento | portugal | outroEstadoMembro | paisTerceiro
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 1 (vigor 2024-03-27). A producer established in another Member State may appoint a representative established in Portugal. -/
def podeNomearRepresentanteEmPortugal (estab : Estabelecimento) : Bool :=
  decide (estab = .outroEstadoMembro)

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 2 (vigor 2024-03-27). A producer established in another Member State or in a third country that sells by distance directly to end users in Portugal must appoint a representative established in Portugal. -/
def deveNomearRepresentanteEmPortugal (estab : Estabelecimento) (vendaADistanciaParaPortugal : Bool) : Bool :=
  (decide (estab = .outroEstadoMembro) || decide (estab = .paisTerceiro)) && vendaADistanciaParaPortugal

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 3 (vigor 2024-03-27). A producer established in Portugal that sells by distance to end users in a Member State where it is not established must appoint a representative there. -/
def deveNomearRepresentanteNoutroEstado (estab : Estabelecimento) (vendaADistanciaParaEstadoOndeNaoEstabelecido : Bool) : Bool :=
  decide (estab = .portugal) && vendaADistanciaParaEstadoOndeNaoEstabelecido

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 4 (vigor 2024-03-27). The appointment is by written mandate with the supporting documents, presented through the SIRER at least 15 days before it takes effect. -/
def nomeacaoRegular (mandatoEscrito documentosComprovativos : Bool) (apresentacao efeito : Date) : Bool :=
  mandatoEscrito && documentosComprovativos && decide (apresentacao.addDays 15 ≤ efeito)

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 5 (vigor 2024-03-27). The documents are in Portuguese, or accompanied by a translation if in another language. -/
def documentosEmPortugues (emPortugues comTraducao : Bool) : Bool := emPortugues || comTraducao

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 7 (vigor 2024-03-27). The agent is relieved of the obligations as producer when it proves having an authorised representative in Portugal for those products, while the mandate is effectively complied with. -/
def desonerado (temRepresentanteEmPortugal mandatoEfetivamenteCumprido : Bool) : Bool :=
  temRepresentanteEmPortugal && mandatoEfetivamenteCumprido

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 8 (vigor 2024-03-27). The representative, to control the relief, supplies the information on the national distributors and quantities, and gives the relieved agents a declaration. -/
def representanteCumpreControlo (informaDistribuidoresEQuantidades entregaDeclaracaoDesoneracao : Bool) : Bool :=
  informaDistribuidoresEQuantidades && entregaDeclaracaoDesoneracao

/-- Source: DL 152-D/2017 [decreto] art. 20 n.º 9 (vigor 2024-03-27). An entidade gestora of integrated systems, or any entity with a conflict of interest, may not be representative. -/
def podeSerRepresentante (eEntidadeGestora conflitoDeInteresses : Bool) : Bool :=
  !eEntidadeGestora && !conflitoDeInteresses

/-- The duty of n.º 2 sits inside the permission of n.º 1 for a producer from another Member State. -/
theorem dever_implica_permissao_se_UE (v : Bool) :
    deveNomearRepresentanteEmPortugal .outroEstadoMembro v = true →
      podeNomearRepresentanteEmPortugal .outroEstadoMembro = true := by
  intro _; rfl

/-- A third-country producer who does not sell at a distance has no way to appoint a representative under 20 n.os 1 and 2. -/
theorem terceiro_sem_venda_distancia :
    podeNomearRepresentanteEmPortugal .paisTerceiro = false ∧
    deveNomearRepresentanteEmPortugal .paisTerceiro false = false := by
  decide

/-- A Portuguese producer is never bound by n.º 2 (only by n.º 3). -/
theorem portugues_nao_n2 (v : Bool) : deveNomearRepresentanteEmPortugal .portugal v = false := by
  simp [deveNomearRepresentanteEmPortugal]

/-- The 15 days of n.º 4: appointment on day D requires presentation on or before D minus 15. -/
theorem nomeacao_antecedencia (a e : Date) :
    nomeacaoRegular true true a e = true ↔ a.addDays 15 ≤ e := by
  simp [nomeacaoRegular]

/-! ## 23 — reusable packaging systems -/

/-- Source: DL 152-D/2017 [decreto] art. 23 n.º 3 (vigor 2024-03-27). The merchant must accept and store used packaging only if it sells that type, that format and that brand of product. -/
def comercianteObrigadoAReceber (vendeOTipo vendeOFormato vendeAMarca : Bool) : Bool :=
  vendeOTipo && vendeOFormato && vendeAMarca

/-- The facts about a deposit under artigo 23.º n.º 4. -/
structure Deposito where
  naoTributado : Bool
  estimulaDevolucao : Bool
  transmitidoAteConsumidorFinal : Bool
  discriminadoNaFaturaAoConsumidor : Bool
  identificadoNaEmbalagemOuPreco : Bool

/-- Source: DL 152-D/2017 [decreto] art. 23 n.º 4 (vigor 2024-03-27). The deposit is not taxed and must stimulate return, be passed along the chain, be itemised on the invoice to the consumer and be identified on the packaging or the price tag. -/
def depositoConforme (d : Deposito) : Bool :=
  d.naoTributado && d.estimulaDevolucao && d.transmitidoAteConsumidorFinal &&
    d.discriminadoNaFaturaAoConsumidor && d.identificadoNaEmbalagemOuPreco

/-- Who is responsible for the waste of a reusable packaging at the end of its cycle. -/
inductive ResponsavelResiduo | embalador | produtorDoResiduo
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 23 n.º 8 (vigor 2024-03-27). At the end of the cycle the packager is responsible for the waste, unless agreed with the waste producer that the responsibility passes to him. -/
def responsavelPeloResiduo (acordadaTransferenciaParaProdutor : Bool) : ResponsavelResiduo :=
  if acordadaTransferenciaParaProdutor then .produtorDoResiduo else .embalador

/-- Source: DL 152-D/2017 [decreto] art. 23 n.º 11 (vigor 2024-03-27). The packager informs APA, DGAE (and ERSAR) on the system by 30 April of the year after the one the information concerns. -/
def informacaoSistemaReutilizacaoATempo (anoReferencia : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨anoReferencia + 1, 4, 30⟩)

/-- 30 April 2028 is a Sunday and 1 May a holiday: the last day for the data of 2027 is 2 May. -/
example : [2, 3].map (fun d => informacaoSistemaReutilizacaoATempo 2027 ⟨2028, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 23 n.º 13 (vigor 2024-03-27). The reuse system ensures the take-back of all packaging placed on the market (`retomaveis` is what the system can take back). -/
def retomaAssegurada (colocadas retomaveis : Nat) : Bool := decide (colocadas ≤ retomaveis)

/-- A merchant who does not sell the brand is not obliged to receive, even if he sells the type and format. -/
theorem outra_marca_nao_obriga (t f : Bool) : comercianteObrigadoAReceber t f false = false := by
  simp [comercianteObrigadoAReceber]

/-! ## 24 — own collection network -/

/-- Source: DL 152-D/2017 [decreto] art. 24 n.º 10 (vigor 2024-03-27). The article does not apply to packaging and packaging waste of medicines. -/
def artigo24Aplicavel (embalagemDeMedicamentos : Bool) : Bool := !embalagemDeMedicamentos

/-- Source: DL 152-D/2017 [decreto] art. 24 n.º 6 (vigor 2024-03-27). A SGRU that fails for two consecutive years the objectives set by the APA for a material, putting the Community targets at risk, must liaise with the entidades gestoras. -/
def sgruDeveArticularCom (incumpriuAnoUm incumpriuAnoSeguinte poeEmCausaMetasComunitarias : Bool) : Bool :=
  incumpriuAnoUm && incumpriuAnoSeguinte && poeEmCausaMetasComunitarias

/-- Source: DL 152-D/2017 [decreto] art. 24 n.º 8 (vigor 2024-03-27). The proposal for the contract is presented to the SGRU by 30 April of the year after the failure (read as the n.º 6 objectives). -/
def propostaContratoATempo (anoIncumprimento : Nat) (apresentacao : Date) : Bool :=
  decide (apresentacao ≤ passaFim ⟨anoIncumprimento + 1, 4, 30⟩)

/-- For the failure of 2027 the proposal of 2 May 2028 is in time. -/
example : [2, 3].map (fun d => propostaContratoATempo 2027 ⟨2028, 5, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 24 n.º 9 (vigor 2024-03-27). The proposal comes with the structure of the network, the forecast costs and the plan, and a copy goes to APA and DGAE. -/
def propostaInstruida (estruturaRede custosPrevisionais planoCumprimentoMeta copiaAPAeDGAE : Bool) : Bool :=
  estruturaRede && custosPrevisionais && planoCumprimentoMeta && copiaAPAeDGAE

/-- One year of failure is not enough for n.º 6. -/
theorem um_ano_nao_basta (b : Bool) : sgruDeveArticularCom true false b = false := by
  simp [sgruDeveArticularCom]

/-! ## 25-A — reusable packaging in HORECA -/

/-- The beverages of artigo 25.º-A. -/
inductive Bebida | refrigerante | sumo | cerveja | vinhoDeMesa | aguaEmbalada
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 25-A n.º 3 (vigor 2024-03-27). The duties of n.os 1 and 2 do not apply to table wines that are regional wines or quality wines of a determined region with PGI or PDO. -/
def excecaoVinho (b : Bebida) (regionalOuIGPouDOP : Bool) : Bool :=
  decide (b = .vinhoDeMesa) && regionalOuIGPouDOP

/-- Source: DL 152-D/2017 [decreto] art. 25-A n.º 1 (vigor 2024-03-27). Beverages for immediate on-site consumption in HORECA must be served in reusable primary packaging whenever the market offers it, save the wines of n.º 3. -/
def obrigatorioReutilizavelHoreca (b : Bebida) (vinhoRegionalOuIGPouDOP : Bool)
    (setorHoreca consumoImediatoNoLocal ofertaReutilizavelNoMercado : Bool) : Bool :=
  setorHoreca && consumoImediatoNoLocal && ofertaReutilizavelNoMercado && !excecaoVinho b vinhoRegionalOuIGPouDOP

/-- Source: DL 152-D/2017 [decreto] art. 25-A n.º 2 (vigor 2024-03-27). Distributors and retailers selling these beverages in non-reusable packaging must also offer them in reusable, identified packaging when the market offers it (read as for HORECA supplies), save the wines of n.º 3. -/
def deveDisponibilizarReutilizavel (b : Bebida) (vinhoRegionalOuIGPouDOP : Bool)
    (comercializaNaoReutilizavel destinadoHoreca ofertaReutilizavelNoMercado : Bool) : Bool :=
  comercializaNaoReutilizavel && destinadoHoreca && ofertaReutilizavelNoMercado && !excecaoVinho b vinhoRegionalOuIGPouDOP

/-- Source: DL 152-D/2017 [decreto] art. 25-A n.º 5 (vigor 2024-03-27). HORECA establishments must keep available, free, a container of tap water and clean non-disposable glasses. -/
def aguaDaTorneiraConforme (setorHoreca : Bool) (recipienteComAgua copoNaoDescartavel gratuito : Bool) : Bool :=
  !setorHoreca || (recipienteComAgua && copoNaoDescartavel && gratuito)

/-- The wine exemption lifts the duty only for table wines; a regional beer or water is not exempt. -/
theorem excecao_so_vinho (b : Bebida) (r : Bool) : excecaoVinho b r = true → b = .vinhoDeMesa := by
  cases b <;> simp [excecaoVinho]

/-- With a reusable offer available, the HORECA duty falls on every other beverage. -/
theorem horeca_cerveja_obrigada (r : Bool) :
    obrigatorioReutilizavelHoreca .cerveja r true true true = true := by
  simp [obrigatorioReutilizavelHoreca, excecaoVinho]

/-- Without an offer on the market there is no duty. -/
theorem sem_oferta_sem_dever (b : Bebida) (r h c : Bool) :
    obrigatorioReutilizavelHoreca b r h c false = false := by
  simp [obrigatorioReutilizavelHoreca]

/-! ## 26 — essential requirements -/

/-- Source: DL 152-D/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Packaging in the national market is presumed to meet the anexo VIII requirements if it follows the harmonised EU standards or, failing those, the applicable national ones. -/
def presumeConforme (existemNormasHarmonizadas respeitaHarmonizadas respeitaNacionais : Bool) : Bool :=
  if existemNormasHarmonizadas then respeitaHarmonizadas else respeitaNacionais

/-- The presumption turns on the harmonised standard when there is one: respecting only the national one does not suffice. -/
theorem nacional_nao_basta_com_harmonizada (n : Bool) : presumeConforme true false n = false := by
  simp [presumeConforme]

/-! ## 28 — marking -/

/-- Source: DL 152-D/2017 [decreto] art. 28 n.º 7 (vigor 2024-05-18). Marking is required for reusable packaging; non-reusable packaging is not subject to it (n.º 1), except the packaging managed in the SDR (n.º 4). -/
def sujeitaAMarcacao (reutilizavel geridaNoSDR : Bool) : Bool :=
  reutilizavel || geridaNoSDR

/-- Source: DL 152-D/2017 [decreto] art. 28 n.º 1 (vigor 2024-05-18). Non-reusable packaging not managed in the SDR is not subject to marking. -/
def naoReutilizavelIsentaDeMarcacao (reutilizavel geridaNoSDR : Bool) : Bool :=
  !reutilizavel && !geridaNoSDR

/-- Source: DL 152-D/2017 [decreto] art. 28 n.º 5 (vigor 2024-05-18). A packager whose packaging is managed in the SIGRE adopts one of two measures: marking primary and secondary non-reusable packaging with its destination, or giving that information by another suitable means. -/
def cumpreInformacaoDestino (geridaNoSIGRE : Bool) (marcaComDestino informaPorOutroMeio : Bool) : Bool :=
  !geridaNoSIGRE || marcaComDestino || informaPorOutroMeio

/-- Source: DL 152-D/2017 [decreto] art. 28 n.º 2 (vigor 2024-05-18). A non-reusable primary packaging from another Member State or third country, or marked at origin, may be placed with its specific symbol. -/
def podeColocarComSimboloDeOrigem (naoReutilizavelPrimaria origemOutroEMOuTerceiroOuMarcadaNaOrigem : Bool) : Bool :=
  naoReutilizavelPrimaria && origemOutroEMOuTerceiroOuMarcadaNaOrigem

/-- Source: DL 152-D/2017 [decreto] art. 28 n.º 7 (vigor 2024-05-18). The APA and
the DGAE define and publish the symbol and the rules for marking reusable packaging within six
months of the consultation of the associations of the sectors. -/
def simboloReutilizaveisPublicitadoATempo (consulta publicitacao : Date) : Bool :=
  decide (publicitacao ≤ passaFim (addMonths consulta 6))

/-- Six months from 15 September 2025 end on Sunday, 15 March 2026. -/
example : [16, 17].map (fun d =>
    simboloReutilizaveisPublicitadoATempo ⟨2025, 9, 15⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Packaging in the SDR is marked although it is non-reusable: n.º 4 prevails over n.º 1. -/
theorem sdr_embalagem_marcada_apesar_n1 :
    sujeitaAMarcacao false true = true ∧ naoReutilizavelIsentaDeMarcacao false true = false := by
  decide

/-- The two rules cover every case exactly once: marked or exempt. -/
theorem marcacao_ou_isenta (r s : Bool) :
    sujeitaAMarcacao r s = !naoReutilizavelIsentaDeMarcacao r s := by
  cases r <;> cases s <;> rfl

/-! ## 29 — recovery and recycling targets -/

/-- The packaging materials of artigo 29.º. -/
inductive Material | vidro | papelECartao | metaisFerrosos | aluminio | plastico | madeira
  deriving DecidableEq, Repr

/-- Packaging waste of one reporting entity: total weight, weight recovered (incl. incineration with energy
recovery), weight recycled, and weights per material (for plastic only material recycled as plastic counts). -/
structure Fluxo where
  gerado : Nat
  valorizado : Nat
  reciclado : Nat
  geradoMat : Material → Nat
  recicladoMat : Material → Nat

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 1 a) (vigor 2024-03-27). At least 60 % by weight of the packaging waste is recovered or incinerated with energy recovery. -/
def cumpreValorizacao (f : Fluxo) : Bool := atinge f.valorizado f.gerado 60000

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 1 b) (vigor 2024-03-27). Recycling is between 55 % (minimum) and 80 % (maximum) by weight of the packaging waste. -/
def cumpreReciclagemGlobalN1 (f : Fluxo) : Bool :=
  atinge f.reciclado f.gerado 55000 && decide ((f.reciclado : Int) * 100000 ≤ 80000 * (f.gerado : Int))

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 1 c) (vigor 2024-03-27). Minimum recycling by material: glass 60 %, paper and cardboard 60 %, metals 50 %, plastics 22,5 %, wood 15 %. -/
def metaMateriaN1 (m : Material) : Rate :=
  match m with
  | .vidro => 60000
  | .papelECartao => 60000
  | .metaisFerrosos => 50000
  | .aluminio => 50000
  | .plastico => 22500
  | .madeira => 15000

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 1 c) (vigor 2024-03-27). The n.º 1 c) targets are met; the metals target applies to ferrous metals and aluminium together. -/
def cumpreMateriaisN1 (f : Fluxo) : Bool :=
  atinge (f.recicladoMat .vidro) (f.geradoMat .vidro) (metaMateriaN1 .vidro) &&
  atinge (f.recicladoMat .papelECartao) (f.geradoMat .papelECartao) (metaMateriaN1 .papelECartao) &&
  atinge (f.recicladoMat .metaisFerrosos + f.recicladoMat .aluminio)
    (f.geradoMat .metaisFerrosos + f.geradoMat .aluminio) 50000 &&
  atinge (f.recicladoMat .plastico) (f.geradoMat .plastico) (metaMateriaN1 .plastico) &&
  atinge (f.recicladoMat .madeira) (f.geradoMat .madeira) (metaMateriaN1 .madeira)

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 3 (vigor 2024-03-27). Deadline for the 2025 recycling objectives: 31 December 2025. -/
def prazoMetas2025 : Date := ⟨2025, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 3 (vigor 2024-03-27). Overall recycling objective until 2025: at least 65 % by weight. -/
def metaGlobal2025 : Rate := 65000

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 3 (vigor 2024-03-27). Material recycling objectives until 2025: glass 70 %, paper and cardboard 75 %, ferrous metals 70 %, aluminium 50 %, plastic 50 %, wood 25 %. -/
def metaMaterial2025 (m : Material) : Rate :=
  match m with
  | .vidro => 70000
  | .papelECartao => 75000
  | .metaisFerrosos => 70000
  | .aluminio => 50000
  | .plastico => 50000
  | .madeira => 25000

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 5 (vigor 2024-03-27). Deadline for the 2030 recycling objectives: 31 December 2030. -/
def prazoMetas2030 : Date := ⟨2030, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 5 (vigor 2024-03-27). Overall recycling objective until 2030: at least 70 % by weight. -/
def metaGlobal2030 : Rate := 70000

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 5 (vigor 2024-03-27). Material recycling objectives until 2030: glass 75 %, paper and cardboard 85 %, ferrous metals 80 %, aluminium 60 %, plastic 55 %, wood 30 %. -/
def metaMaterial2030 (m : Material) : Rate :=
  match m with
  | .vidro => 75000
  | .papelECartao => 85000
  | .metaisFerrosos => 80000
  | .aluminio => 60000
  | .plastico => 55000
  | .madeira => 30000

/-- The material and global targets of n.º 3 (`ano2030 = false`) or n.º 5 (`ano2030 = true`) are all met. -/
def cumpreMetasReciclagem (ano2030 : Bool) (f : Fluxo) : Bool :=
  let g := if ano2030 then metaGlobal2030 else metaGlobal2025
  let mm := if ano2030 then metaMaterial2030 else metaMaterial2025
  atinge f.reciclado f.gerado g &&
  [Material.vidro, .papelECartao, .metaisFerrosos, .aluminio, .plastico, .madeira].all
    (fun m => atinge (f.recicladoMat m) (f.geradoMat m) (mm m))

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 6 (vigor 2024-03-27). Waste exported outside the EU counts towards the targets only if it is shown that the recovery or recycling took place in conditions equivalent to the European ones (when the export falls under the regime described). -/
def exportacaoContaParaMetas (exportadaForaDaUE nasCondicoesDoRegime demonstradaEquivalencia : Bool) : Bool :=
  !(exportadaForaDaUE && nasCondicoesDoRegime) || demonstradaEquivalencia

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 7 (vigor 2024-03-27). The quantity of wood packaging repaired for reuse is the mass of the units repaired and then reused, excluding those (or components) intended for waste treatment; each unit is (mass, destined for treatment). -/
def massaMadeiraReparada (unidades : List (Nat × Bool)) : Nat :=
  (unidades.filter (fun u => !u.2)).foldl (fun a u => a + u.1) 0

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 8 (vigor 2024-03-27). For the n.º 1 a) to c) targets, multi-material packaging that cannot be separated by hand, other than ECAL, is reported under its predominant material by weight. -/
def comunicaPorMaterialPredominante (ecal separavelManualmente : Bool) : Bool :=
  !ecal && !separavelManualmente

/-- Source: DL 152-D/2017 [decreto] art. 29 n.º 9 (vigor 2024-03-27). For the n.os 3 and 5 targets, composite packaging is reported by constituent material, except a material that in no case exceeds 5 % of the total mass (masses in grams). -/
def comunicaMaterialConstituinte (massaDoMaterial massaTotal : Nat) : Bool :=
  decide (massaTotal < 20 * massaDoMaterial)

/-- Every target of 2030 is at least that of 2025, and the latter at least that of n.º 1 c): the targets only rise. -/
theorem metas_crescentes (m : Material) :
    metaMaterial2025 m ≤ metaMaterial2030 m ∧ metaGlobal2025 ≤ metaGlobal2030 := by
  cases m <;> decide

/-- The n.º 1 c) minima never exceed the 2025 minima (metals: ferrous metals compared with the n.º 1 c) 50 %). -/
theorem n1c_abaixo_de_2025 (m : Material) : metaMateriaN1 m ≤ metaMaterial2025 m := by
  cases m <;> decide

/-- A flow that recycles 85 % overall fails n.º 1 b) because of the 80 % cap, even though it exceeds every other overall target. -/
theorem teto_80_literal (f : Fluxo) (h : f.gerado = 100) (hr : f.reciclado = 85) :
    cumpreReciclagemGlobalN1 f = false ∧ atinge f.reciclado f.gerado metaGlobal2030 = true := by
  simp [cumpreReciclagemGlobalN1, atinge, h, hr, metaGlobal2030]

/-- ECAL packaging that cannot be separated is outside the predominant-material rule of n.º 8. -/
theorem ecal_fora_do_n8 (s : Bool) : comunicaPorMaterialPredominante true s = false := by
  simp [comunicaPorMaterialPredominante]

/-- Exactly 5 % of the mass is not reported separately; just above 5 % it is. -/
theorem limiar_5_por_cento :
    comunicaMaterialConstituinte 5 100 = false ∧ comunicaMaterialConstituinte 6 100 = true := by
  decide

/-- Wood intended for treatment never adds to the repaired mass. -/
theorem madeira_para_tratamento_nao_conta (l : List (Nat × Bool)) (m : Nat) :
    massaMadeiraReparada ((m, true) :: l) = massaMadeiraReparada l := by
  simp [massaMadeiraReparada, List.filter]

/-- Exports outside the EU without proof of equivalence do not count (when the regime applies). -/
theorem exportacao_sem_prova_nao_conta :
    exportacaoContaParaMetas true true false = false := rfl

/-! ## 29-A — reusable beverage packaging -/

/-- Source: DL 152-D/2017 [decreto] art. 29-A n.º 1 (vigor 2024-03-27). The representative structures adopt self-regulation instruments for a reusable beverage packaging system by 31 December 2024. -/
def autorregulacaoAdotadaATempo (adocao : Date) : Bool :=
  decide (adocao ≤ (⟨2024, 12, 31⟩ : Date))

/-- Source: DL 152-D/2017 [decreto] art. 29-A n.º 3 (vigor 2024-03-27). The instruments are submitted for homologation to the members of the Government by 15 October 2024. -/
def instrumentoApresentadoParaHomologacaoATempo (apresentacao : Date) : Bool :=
  decide (apresentacao ≤ (⟨2024, 10, 15⟩ : Date))

/-- Source: DL 152-D/2017 [decreto] art. 29-A n.º 6 (vigor 2024-03-27). Packagers establish reuse systems for beverage packaging by 1 January 2025. -/
def sistemaReutilizacaoEstabelecidoATempo (data : Date) : Bool :=
  decide (data ≤ (⟨2025, 1, 1⟩ : Date))

/-- The homologation submission date falls before the adoption date, so an instrument submitted on time can still be adopted on time. -/
theorem homologacao_antes_da_adocao :
    (⟨2024, 10, 15⟩ : Date) < ⟨2024, 12, 31⟩ ∧ (⟨2024, 12, 31⟩ : Date) < ⟨2025, 1, 1⟩ := by
  decide

/-! ## 30 — sampling of lots -/

/-- Source: DL 152-D/2017 [decreto] art. 30 n.º 6 (vigor 2024-03-27). The SGRU together with the entidades gestoras of the SIGRE characterise lots representative of the system, at least 10 % by weight of the material taken back the previous year. -/
def caracterizacaoSuficiente (retomadoAnoAnterior caracterizado : Nat) : Bool :=
  decide (retomadoAnoAnterior ≤ 10 * caracterizado)

/-- Exactly 10 % is enough; one unit less is not (weights in kg). -/
theorem dez_por_cento_exato :
    caracterizacaoSuficiente 1000 100 = true ∧ caracterizacaoSuficiente 1000 99 = false := by
  decide

/-! ## 30-B — scope of the SDR -/

/-- The beverage categories of artigo 30.º-B n.º 2. -/
inductive CategoriaBebida
  | aguas | sumosENectares | concentrados | refrigerantes | energeticasEIsotonicas | cervejaSidraSangria
  deriving DecidableEq, Repr

/-- Packaging materials in the scope of the SDR. -/
inductive MaterialSDR | plastico | metalFerroso | aluminio | outro
  deriving DecidableEq, Repr

/-- A packaging presented to the scope test of artigo 30.º-B. -/
structure EmbalagemSDR where
  primariaNaoReutilizavel : Bool
  material : MaterialSDR
  volumeMl : Nat
  categoria : Option CategoriaBebida
  marcada : Bool
  colocacao : Date
  embalagemDeServico : Bool
  ingredientesLacteos : Rate
  excluidaPorMotivoExcecionalFundamentado : Bool

/-- Source: DL 152-D/2017 [decreto] art. 30-B n.º 1 (vigor 1900-01-01). Primary non-reusable beverage packaging of plastic, ferrous metal or aluminium under 3 litres, in one of the listed categories, placed on the market duly marked after the SDR operational start date. -/
def noAmbitoBase (inicioOperacional : Date) (e : EmbalagemSDR) : Bool :=
  e.primariaNaoReutilizavel &&
  (decide (e.material = .plastico) || decide (e.material = .metalFerroso) || decide (e.material = .aluminio)) &&
  decide (e.volumeMl < 3000) && e.categoria.isSome && e.marcada && decide (inicioOperacional < e.colocacao)

/-- Source: DL 152-D/2017 [decreto] art. 30-B n.º 3 (vigor 1900-01-01). Service packaging and primary packaging with more than 25 % of dairy ingredients are excluded. -/
def excluidaN3 (e : EmbalagemSDR) : Bool :=
  e.embalagemDeServico || decide (25000 < e.ingredientesLacteos)

/-- Source: DL 152-D/2017 [decreto] art. 30-B n.º 4 (vigor 1900-01-01). Packaging that for exceptional, duly justified reasons is not compatible with the deposit-refund system is also excluded. -/
def excluidaN4 (e : EmbalagemSDR) : Bool := e.excluidaPorMotivoExcecionalFundamentado

/-- Source: DL 152-D/2017 [decreto] art. 30-B n.º 2 (vigor 1900-01-01). The packaging is in the SDR when it is within the scope of n.º 1 (with its list of categories) and no exclusion of n.os 3 or 4 applies. -/
def abrangidaPeloSDR (inicioOperacional : Date) (e : EmbalagemSDR) : Bool :=
  noAmbitoBase inicioOperacional e && !excluidaN3 e && !excluidaN4 e

/-- A packaging of 3 litres or more is never in the SDR. -/
theorem tres_litros_fora (i : Date) (e : EmbalagemSDR) (h : 3000 ≤ e.volumeMl) :
    abrangidaPeloSDR i e = false := by
  simp [abrangidaPeloSDR, noAmbitoBase, Nat.not_lt.mpr h]

/-- Exactly 25 % of dairy ingredients is not excluded by n.º 3; more than 25 % is. -/
theorem lacteos_limiar (e : EmbalagemSDR) (h : e.embalagemDeServico = false) :
    excluidaN3 { e with ingredientesLacteos := 25000 } = false ∧
    excluidaN3 { e with ingredientesLacteos := 25001 } = true := by
  simp [excluidaN3, h]

/-- Service packaging is never in the SDR. -/
theorem servico_fora (i : Date) (e : EmbalagemSDR) (h : e.embalagemDeServico = true) :
    abrangidaPeloSDR i e = false := by
  simp [abrangidaPeloSDR, excluidaN3, h]

/-! ## 30-D — SDR targets -/

/-- Source: DL 152-D/2017 [decreto] art. 30-D n.º 1 (vigor 2024-05-18). Statutory minimum collection (milli-percent of the weight placed on the market) to be assured through the SDR by 31 December of the year: 70 % in 2026, 80 % in 2027, 90 % in 2029 (none stated for other years). -/
def metaMinimaSDR (ano : Nat) : Option Rate :=
  if ano = 2026 then some 70000 else if ano = 2027 then some 80000 else if ano = 2029 then some 90000 else none

/-- Source: DL 152-D/2017 [decreto] art. 30-D n.º 1 (vigor 2024-05-18). The collected weight reaches the target of the year (no target stated: no constraint). -/
def cumpreMetaSDR (ano : Nat) (recolhido colocado : Nat) : Bool :=
  match metaMinimaSDR ano with
  | some r => atinge recolhido colocado r
  | none => true

/-- Source: DL 152-D/2017 [decreto] art. 30-D n.º 2 (vigor 2024-05-18). The yearly targets for 2026 to 2029 fixed in the licences respect the statutory minima and increase each year. -/
def licencaConforme (metas : Nat → Rate) : Bool :=
  decide (70000 ≤ metas 2026) && decide (80000 ≤ metas 2027) && decide (90000 ≤ metas 2029) &&
  decide (metas 2026 < metas 2027) && decide (metas 2027 < metas 2028) && decide (metas 2028 < metas 2029)

/-- Source: DL 152-D/2017 [decreto] art. 30-D n.º 3 (vigor 2024-05-18). The targets may be revised on technological or market grounds or following EU law; `revista` is the revised statutory minimum. -/
def metaRevista (ano : Nat) (revista : Option Rate) : Option Rate :=
  match revista with | some r => some r | none => metaMinimaSDR ano

/-- A licence exists: 70, 80, 85, 90 per cent. -/
theorem existe_licenca_conforme :
    licencaConforme (fun a => if a = 2026 then 70000 else if a = 2027 then 80000 else if a = 2028 then 85000 else 90000) = true := by
  decide

/-- Whatever the licence, the 2028 target must exceed 80 %: the 2027 minimum is 80 % and the target must rise strictly
each year, so the statute forces a figure for 2028 that it does not state (and the 2029 target must exceed it). -/
theorem meta2028_acima_de_80 (metas : Nat → Int) (h : licencaConforme metas = true) :
    80000 < metas 2028 ∧ metas 2028 < metas 2029 := by
  unfold licencaConforme at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨_, h2⟩, _⟩, h4⟩, h5⟩, h6⟩ := h
  exact ⟨Int.lt_of_le_of_lt h2 h5, h6⟩

/-- A licence cannot keep the 2026 target unchanged in 2027: the increase is strict. -/
theorem licenca_sem_estagnar (metas : Nat → Int) (h : licencaConforme metas = true) :
    metas 2026 < metas 2027 := by
  unfold licencaConforme at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨_, h2⟩, _⟩, h4⟩, h5⟩, h6⟩ := h
  omega

/-! ## 30-F — refund of the deposit -/

/-- Kinds of collection point. -/
inductive TipoPonto | manual | automatico
  deriving DecidableEq, Repr

/-- Forms of refund mentioned in artigo 30.º-F n.º 1. -/
inductive FormaReembolso
  | numerario | trocaPorTroca | valeDeCompras | formaDesmaterializada | donativo | valeComprovativo
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 1 (vigor 2024-05-18). Manual points
refund in cash or in any other form, at the exact deposit; automatic points through dematerialised
payment, donations or a voucher redeemable in cash or in other forms. -/
def formaPermitida (p : TipoPonto) (f : FormaReembolso) : Bool :=
  match p with
  | .manual => true
  | .automatico => decide (f = .formaDesmaterializada) || decide (f = .donativo) || decide (f = .valeComprovativo)

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 2 (vigor 2024-05-18). The cash option (at a manual point, cash; at an automatic point, redemption of the voucher in cash) cannot be withdrawn or made conditional. -/
def opcaoNumerarioGarantida (p : TipoPonto) (numerarioDisponivel valeRedimivelEmNumerario : Bool) (condicionada : Bool) : Bool :=
  !condicionada && (match p with | .manual => numerarioDisponivel | .automatico => valeRedimivelEmNumerario)

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 7 (vigor 2024-05-18). Damaged packaging, or with an illegible label that prevents correct identification, is not refundable. -/
def embalagemReembolsavel (danificada rotuloIlegivel : Bool) : Bool := !(danificada || rotuloIlegivel)

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 3 (vigor 2024-05-18). The consumer who asks for it is refunded at once on delivering the packaging or voucher, unless n.º 4 (well-founded doubts on the voucher) or n.º 7 applies. -/
def reembolsoImediatoDevido (consumidorQuerReceber : Bool) (embalagemOk : Bool) (valeComDuvidaFundada : Bool) : Bool :=
  consumidorQuerReceber && embalagemOk && !valeComDuvidaFundada

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 5 (vigor 2024-05-18). The validity of the vouchers set by the entidades gestoras may not be less than 12 months. -/
def validadeValeConforme (meses : Nat) : Bool := decide (12 ≤ meses)

/-- Source: DL 152-D/2017 [decreto] art. 30-F n.º 6 (vigor 2024-05-18). The entidades gestoras pay the deposits to the points and HORECA establishments within 30 consecutive days of delivery of the waste at the consolidation or counting centres. -/
def pagamentoATempo (entregaNoCentro pagamento : Date) : Bool :=
  decide (pagamento ≤ fimDoPrazo entregaNoCentro 30)

/-- Delivered on 6 February 2026: the 30th day is Sunday, 8 March. -/
example : [9, 10].map (fun d => pagamentoATempo ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- The only refusals of a form are the three that only a manual point names, at an automatic one:
the list of b) is closed and that of a) is open. -/
theorem forma_recusada_iff (p : TipoPonto) (f : FormaReembolso) :
    formaPermitida p f = false ↔
      p = .automatico ∧ (f = .numerario ∨ f = .trocaPorTroca ∨ f = .valeDeCompras) := by
  cases p <;> cases f <;> decide

/-- A manual point may refund by electronic means. -/
example : formaPermitida .manual .formaDesmaterializada = true := by decide

/-- A voucher that is valid for 11 months does not comply, 12 does. -/
theorem vale_12_meses : validadeValeConforme 11 = false ∧ validadeValeConforme 12 = true := by decide

/-! ## 30-G — collection point network -/

/-- Outcome of a request for authorisation of collection points. -/
inductive EstadoPedido | pendente | deferido | indeferido | deferidoTacitamente
  deriving DecidableEq, Repr

/-- Last of `n` consecutive days of a period of the administrative procedure. If the service is
closed on it, it passes to the next working day.
Source: DL 4/2015 [anexo] art. 87 b), f) (vigor 1900-01-01). -/
def fimConsecutivos (inicio : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays n)

/-- Source: DL 152-D/2017 [decreto] art. 30-G n.º 5 (vigor 2024-05-18). The decision on the authorisation must be given within 60 consecutive days of the request. -/
def decisaoNoPrazo (apresentacao decisao : Date) : Bool :=
  decide (decisao ≤ fimConsecutivos apresentacao 60)

/-- Source: DL 152-D/2017 [decreto] art. 30-G n.º 6 (vigor 2024-05-18). State of the
request on `hoje`: a decision (date communicated, favourable) given by then and in time stands;
after the last day with none, the installation is deemed authorised. -/
def estadoDoPedido (apresentacao hoje : Date) (decisao : Option (Date × Bool)) : EstadoPedido :=
  match decisao.filter (fun r => decide (r.1 ≤ hoje) && decisaoNoPrazo apresentacao r.1) with
  | some (_, favoravel) => if favoravel then .deferido else .indeferido
  | none => if fimConsecutivos apresentacao 60 < hoje then .deferidoTacitamente else .pendente

/-- With no decision, once the period is over the request is deemed approved. -/
theorem silencio_defere (a h : Date) (hh : fimConsecutivos a 60 < h) :
    estadoDoPedido a h none = .deferidoTacitamente := by
  simp [estadoDoPedido, Option.filter, hh]

/-- A refusal arriving after the period does not undo the tacit authorisation. -/
theorem recusa_tardia_nao_vale (a h d : Date) (hd : ¬ d ≤ fimConsecutivos a 60)
    (hh : fimConsecutivos a 60 < h) :
    estadoDoPedido a h (some (d, false)) = .deferidoTacitamente := by
  have : decisaoNoPrazo a d = false := by simp [decisaoNoPrazo, hd]
  simp [estadoDoPedido, Option.filter, this, hh]

/-- Before the period is over, with no decision, the request is still pending. -/
theorem antes_do_prazo_pendente (a h : Date) (hh : ¬ fimConsecutivos a 60 < h) :
    estadoDoPedido a h none = .pendente := by
  simp [estadoDoPedido, Option.filter, hh]

/-- A decision dated after `hoje` does not exist yet. -/
theorem decisao_futura_nao_conta (a h d : Date) (f : Bool) (hd : ¬ d ≤ h) :
    estadoDoPedido a h (some (d, f)) = estadoDoPedido a h none := by
  simp [estadoDoPedido, Option.filter, hd]

/-- Request of 14 January 2026: the 60th day is Sunday, 15 March, so a refusal of Monday the 16th
is in time and silence only authorises on the 17th. -/
example : estadoDoPedido ⟨2026, 1, 14⟩ ⟨2026, 3, 16⟩ (some (⟨2026, 3, 16⟩, false)) =
      .indeferido ∧
    [16, 17].map (fun d => estadoDoPedido ⟨2026, 1, 14⟩ ⟨2026, 3, d⟩ none) =
      [.pendente, .deferidoTacitamente] := by
  decide +kernel

/-- A refusal of 20 April is not known on 5 March. -/
example : estadoDoPedido ⟨2026, 3, 2⟩ ⟨2026, 3, 5⟩ (some (⟨2026, 4, 20⟩, false)) =
    .pendente := by
  decide +kernel

/-! ## 30-H — collection points in retail -/

/-- What a retail establishment must receive. -/
inductive DeverRecolha | nenhum | todasAsEmbalagensSDR | soAsQueComercializa
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 30-H n.º 4 (vigor 2024-05-18). Establishments of 50 m2 or less, and those whose food trade is under 10 % of total sales whatever their area, are exempt (area in hundredths of m2, food share in milli-percent). -/
def isentoDeRecolha (areaCentesimosM2 : Nat) (quotaAlimentar : Rate) : Bool :=
  decide (areaCentesimosM2 ≤ 5000) || decide (quotaAlimentar < 10000)

/-- Source: DL 152-D/2017 [decreto] art. 30-H n.º 1 (vigor 2024-05-18). Shops selling SDR beverages receive the packaging: all SDR packaging from 400 m2 of continuous exhibition and sale area; only the beverages they sell between 50 m2 (exclusive) and 400 m2 (exclusive); with the n.os 2 to 4 exemptions and the n.º 3 automatic-point rule. -/
def deverDeRecolha (vendeBebidasSDR : Bool) (areaCentesimosM2 : Nat) (quotaAlimentar : Rate)
    (faltaDeCondicoesComprovada densidadeMinimaSuficiente : Bool) (pontoAutomatico : Bool) : DeverRecolha :=
  if !vendeBebidasSDR then .nenhum
  else if isentoDeRecolha areaCentesimosM2 quotaAlimentar then .nenhum
  else if 40000 ≤ areaCentesimosM2 then .todasAsEmbalagensSDR
  else if pontoAutomatico then .todasAsEmbalagensSDR
  else if faltaDeCondicoesComprovada && densidadeMinimaSuficiente then .nenhum
  else .soAsQueComercializa

/-- Source: DL 152-D/2017 [decreto] art. 30-H n.º 5 (vigor 2024-05-18). The manual or automatic character is chosen by the responsible for the point; the entidades gestoras fix the technical specifications of automatic equipment. -/
def tipoDePonto (escolheAutomatico : Bool) : TipoPonto := if escolheAutomatico then .automatico else .manual

/-- A shop of 400 m2 or more with at least 10 % food trade must receive all SDR packaging. -/
theorem grande_recebe_tudo (area : Nat) (q : Int) (c d p : Bool) (ha : 40000 ≤ area) (hq : 10000 ≤ q) :
    deverDeRecolha true area q c d p = .todasAsEmbalagensSDR := by
  have h1 : ¬ area ≤ 5000 := by omega
  have h2 : ¬ q < 10000 := by omega
  simp [deverDeRecolha, isentoDeRecolha, h1, h2, ha]

/-- A large shop with little food trade is exempt despite n.º 1 a): n.º 4 applies "independentemente da área". -/
theorem grande_sem_alimentar_isenta (area : Nat) (q : Int) (c d p : Bool) (hq : q < 10000) :
    deverDeRecolha true area q c d p = .nenhum := by
  simp [deverDeRecolha, isentoDeRecolha, hq]

/-- At exactly 50 m2 there is an exemption; just above, there is a duty (for a food shop, manual point). -/
theorem limiar_50 :
    deverDeRecolha true 5000 100000 false false false = .nenhum ∧
    deverDeRecolha true 5001 100000 false false false = .soAsQueComercializa := by
  decide

/-- At exactly 400 m2 the duty widens from the beverages sold to all (n.º 1 a) vs b)). -/
theorem limiar_400 :
    deverDeRecolha true 39999 100000 false false false = .soAsQueComercializa ∧
    deverDeRecolha true 40000 100000 false false false = .todasAsEmbalagensSDR := by
  decide

/-- A medium shop that opts for an automatic point must receive all packaging (n.º 3). -/
theorem media_automatica_recebe_tudo :
    deverDeRecolha true 20000 100000 false false true = .todasAsEmbalagensSDR := by decide

/-- A medium shop that could be dispensed and still opts for an automatic point accepts all. -/
example : deverDeRecolha true 20000 100000 true true true = .todasAsEmbalagensSDR ∧
    deverDeRecolha true 20000 100000 true true false = .nenhum := by
  decide

/-- The dispensation for lack of conditions needs both facts: lack of conditions and enough density nearby. -/
theorem dispensa_precisa_de_densidade :
    deverDeRecolha true 20000 100000 true false false = .soAsQueComercializa := by decide

/-! ## 30-J — collection, transport and treatment -/

/-- Who carries out the collection and treatment of the SDR packaging waste. -/
inductive ResponsavelRecolha | municipioOuSistema | entidadeGestoraSDR
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 5 (vigor 2024-05-18). The four service conditions: total segregation, efficient segregated collection, an information system, and measures against diversion and fraud. -/
def condicoesDeServico (segregacaoTotal recolhaSegregadaEficiente sistemaDeInformacao medidasAntiFraude : Bool) : Bool :=
  segregacaoTotal && recolhaSegregadaEficiente && sistemaDeInformacao && medidasAntiFraude

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 6 (vigor 2024-05-18). The municipalities and systems must renounce, wholly or partly, the collection and/or treatment when they cannot provide the service under the n.º 5 conditions. -/
def deveRenunciar (condicoesCumpridas : Bool) : Bool := !condicoesCumpridas

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 7 (vigor 2024-05-18). The entidades gestoras notify the municipalities and systems within 60 days after the licences are issued. -/
def notificacaoATempo (emissaoLicenca notificacao : Date) : Bool :=
  decide (notificacao ≤ fimDoPrazo emissaoLicenca 60)

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 7 (vigor 2024-05-18). The municipality or system pronounces within 60 days of the notification. -/
def pronunciaATempo (notificacao resposta : Date) : Bool :=
  decide (resposta ≤ fimDoPrazo notificacao 60)

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 8 (vigor 2024-05-18). On `hoje`: with no
pronouncement after the last day, the entidades gestoras take over; a timely one that renounces
gives them the task too, else it stays with the municipality or system. `resposta` is (date,
renounces). -/
def responsavelRecolhaETratamento (notificacao hoje : Date) (resposta : Option (Date × Bool)) :
    ResponsavelRecolha :=
  match resposta.filter (fun r => decide (r.1 ≤ hoje) && pronunciaATempo notificacao r.1) with
  | some (_, renuncia) => if renuncia then .entidadeGestoraSDR else .municipioOuSistema
  | none =>
      if fimDoPrazo notificacao 60 < hoje then .entidadeGestoraSDR else .municipioOuSistema

/-- Source: DL 152-D/2017 [decreto] art. 30-J n.º 11 (vigor 2024-05-18). Packaging waste collected through the SDR counts towards the targets of the municipal and multimunicipal systems; the share of the SGRU target met by it. -/
def contaParaMetasSGRU (recolhidoViaSDR : Nat) (recolhidoSGRU : Nat) : Nat := recolhidoSGRU + recolhidoViaSDR

/-- Silence past the last day is the same as renunciation: the entidade gestora takes over. -/
theorem silencio_equivale_renuncia (n h : Date) (hh : fimDoPrazo n 60 < h) :
    responsavelRecolhaETratamento n h none = .entidadeGestoraSDR := by
  simp [responsavelRecolhaETratamento, Option.filter, hh]

/-- A late pronouncement that refuses to renounce does not bring the task back. -/
theorem resposta_tardia_nao_recupera (n h d : Date) (hd : ¬ d ≤ fimDoPrazo n 60)
    (hh : fimDoPrazo n 60 < h) :
    responsavelRecolhaETratamento n h (some (d, false)) = .entidadeGestoraSDR := by
  have : pronunciaATempo n d = false := by simp [pronunciaATempo, hd]
  simp [responsavelRecolhaETratamento, Option.filter, this, hh]

/-- A pronouncement dated after `hoje` does not exist yet. -/
theorem pronuncia_futura_nao_conta (n h d : Date) (r : Bool) (hd : ¬ d ≤ h) :
    responsavelRecolhaETratamento n h (some (d, r)) = responsavelRecolhaETratamento n h none := by
  simp [responsavelRecolhaETratamento, Option.filter, hd]

/-- From 14 January 2026 the 60th day is Sunday, 15 March: Monday the 16th is still in time to
notify and to answer. -/
example : notificacaoATempo ⟨2026, 1, 14⟩ ⟨2026, 3, 16⟩ = true ∧
    pronunciaATempo ⟨2026, 1, 14⟩ ⟨2026, 3, 16⟩ = true ∧
    [16, 17].map (fun d => responsavelRecolhaETratamento ⟨2026, 1, 14⟩ ⟨2026, 3, d⟩ none) =
      [.municipioOuSistema, .entidadeGestoraSDR] := by
  decide +kernel

/-- A renunciation of 20 April does not move the service on 5 March. -/
example : responsavelRecolhaETratamento ⟨2026, 3, 2⟩ ⟨2026, 3, 5⟩ (some (⟨2026, 4, 20⟩, true)) =
    .municipioOuSistema := by
  decide +kernel

/-- A municipality that cannot meet one of the conditions must renounce. -/
theorem falha_condicao_obriga_renunciar (a b c : Bool) : deveRenunciar (condicoesDeServico a b c false) = true := by
  simp [deveRenunciar, condicoesDeServico]

end Law.Acts.DL_152_D_2017.P003
