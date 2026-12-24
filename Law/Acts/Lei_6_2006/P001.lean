import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 6/2006 (Novo Regime do Arrendamento Urbano, NRAU), batch 001

Unqualified article numbers are those of the act (ctx `decreto`).

## Formalized
* art. 10 (deemed communications), 13 (standing of associations), 13-B (intimation to the landlord, daily penalty),
  14 (acção de despejo), 15-B, 15-C, 15-D, 15-F, 15-H, 15-I, 15-J, 15-K, 15-LA, 15-R, 15-S (procedimento especial de
  despejo), 15-T (injunção em matéria de arrendamento), 21 (impugnação do depósito), 26 (transition of old contracts),
  30 and 50 (landlord's initiative), 32 (proof), 34 (tenant's denúncia), 36 (tenants aged 65 or disabled), 57 (death of
  the tenant, housing).

## Modelling choices and readings
* A period is counted by the regime of the act that it limits, always with `calendario`:
  - Procedimento especial de despejo (arts. 15-C to 15-S): the Código de Processo Civil, without
    dilação (art. 15-S n.º 5). The procedure is urgent (n.º 10), so the period also runs in the
    judicial holidays, and an end on a day without courts passes to the next working day
    (`limiteUrgente`). The later days that CPC art. 139 n.º 5 allows with a fine are not modelled.
  - IMA (art. 15-T n.º 2): the same, by DL 34/2021 [anexo] arts. 20 n.º 2 and 21.
  - Acção de despejo (art. 14 n.º 4): the processo comum, suspended in the judicial holidays
    (`limiteProcesso`).
  - The câmara municipal (art. 13-B n.º 3): working days (DL 4/2015 [anexo] art. 87, `limiteUteis`).
  - The other periods for an act (arts. 10, 13-B, 32, 34 and 36): Código Civil art. 279
    (`limiteCivil`). An end on a Sunday or holiday passes to the next day that is not one.
  - Art. 32 n.º 2, "15 dias": two weeks, by art. 279 d). The other reading is to the letter, 15
    days, so one day more.
  - Art. 13-B n.º 7: the injunction is asked for at the BAS (DL 34/2021 [anexo] art. 3), not between
    the parties. The judicial holidays do not count as Sundays here, because that procedure is
    urgent (art. 20 n.º 2) and runs in them. The other reading: they do, as in art. 21 n.º 1 below,
    and an end in them passes to the first working day after.
  - Art. 21 n.º 1: the deposit is challenged in court, so the judicial holidays count as Sundays
    (art. 279 e), second part, `ccEndJuizo`).
* These do not pass the end: the 30 days to wait in art. 10 n.os 3 and 5 b), the presumption of the
  10th day (n.os 4 and 5 b)) and the two months of art. 34 n.º 1, at the end of which the denúncia
  takes effect.
* An act not yet done is only missing when its last day has passed (`emFalta`), so the functions
  that ask for it receive the day of the question (`hoje`).
* Facts left to judgment or to other provisions (what the future notice must say, whether a ground of the Código Civil
  is met, the amounts of art. 35, of the taxa de justiça, of the UC, RMMG, RMNA, RABC) are `Bool` or `Cents` inputs.
* Art. 10: the first letter is "excluded" from n.º 1 when it is of one of the kinds of n.º 2 a) or b); the exception
  "salvo ... domicílio convencionado" is read as attached to b) only. A second letter is required (n.º 3) when an
  excluded letter was refused or signed by another person, or when any letter came back unclaimed.
* Art. 13-B n.º 5: the injunction and the penalty are read as open only after the 30 days of n.º 4,
  also when the situation "se mantenha" uncorrected: the penalty runs from the end of that period,
  and n.º 7 counts from it the time to ask for the injunction.
* Art. 14 n.º 2: the "exceção dos casos de sucessão mortis causa" is read as excluding a property
  acquired by succession. "Na área dos concelhos" qualifies the other residence and the property.
* Art. 15-B: n.º 2 lists what the requerente must do; art. 15-C lists the only grounds of refusal. They are different
  predicates (`conteudoObrigatorio`, `recusavel`). The DB text has two items lettered "l)" (signature, IBAN) and an
  "m)"; both are required here.
* Art. 15-F: a late response of the landlord is not a case here; the opposition is "por não
  deduzida" when the taxa or the caução is not paid. With apoio judiciário granted, or asked for and
  not finally refused, there is no taxa to pay (n.os 5 and 7).
* Art. 15-T n.º 3: the penalty of art. 13-B n.º 5 b) comes from the intimation of art. 13-B, which
  is the title of als. c) to e) only. An injunction under a) or b) gives none. A penalty that the
  tenant has from another intimation follows art. 13-B and is not part of it.
* Art. 15-LA n.º 6: the monthly cap is 1,5 RMMG and the total cap 9 RMMG; they are kept as `2 * p ≤ 3 * rmmg` to avoid
  rounding.
* Art. 34 n.º 1: the 30 days to deliver the premises run from the date the denúncia takes effect ("então").
* Art. 36 n.º 3 to 5: a reply of the landlord after the 30 days is treated as no reply. The "RABC inferior a 5 RMNA"
  qualifies alínea b) only.
* Art. 57 n.º 1 d): "menos de 1 ano de idade ou que com ele convivesse há mais de um ano e seja menor de idade ou,
  tendo idade inferior a 26 anos, frequente ..." is read as `idade < 1 ano ∨ (convivência > 1 ano ∧ (menor ∨ (< 26 ∧
  ensino)))`. The age of majority is an input.
* Arts. 36 and 57: residence, living together and união de facto are given in months, and a month
  begun counts as one. "Mais de um ano" is `> 12`: one year and 20 days are 13 months.
* Art. 57 n.º 6: "caso frequente" is read at the date of death. The text also admits the date of
  majority: a child of 10 who at 18 attends the 12th year would then pass to the NRAU only at 26.
* Art. 57 n.º 2: the tie-break "em igualdade de condições" is read as between survivors in the same alínea.
* Two references are out of date and change no result. Art. 15-S n.º 1 c) cites the taxa of "n.º 8
  do artigo 15.º-B", now n.º 9, and art. 15-B n.º 2 i) cites n.º 7, now n.º 8 (Lei 56/2023 art. 36).

## What the theorems show
* Art. 15-B / 15-C: a requerimento may lack things art. 15-B demands without being refusable
  (`recusavel_mais_estreito_que_conteudo`).
* Art. 15-LA: five months of payments at the monthly cap never exhaust the total cap (`cinco_meses_nao_esgotam`).
* Art. 13-B and 15-T: the 20 € penalty is replaced by 50 € per day once an injunction under c) to e) is decreed, and the
  50 % increase of n.º 6 applies to both (`sancao_total_monotona`, `sancao_elevada_tres_meios`).
* Art. 36 and 57: the same degree of disability (60 %) qualifies under art. 36 but not under art. 57 n.º 1 e)
  (`grau60_art36_mas_nao_art57e`); the title of art. 36 says "superior a 60 %", its text "igual ou superior".

## Findings
* **Arts. 14 n.º 2 and 26 n.º 4 b) refer to alíneas that no longer exist.** Both take a rent from
  "os critérios previstos nas alíneas a) e b) do n.º 2 do artigo 35.º". Since 7 October 2023 (Lei
  56/2023 art. 36), art. 35 n.º 2 has no alíneas: "A renda pode ser atualizada nos termos do artigo
  24.º". The same law amended art. 14 and kept the reference. Arts. 33 n.º 5 b) and 54 n.os 2 and 6
  c), outside this batch, have it too. What rent results depends on the reading
  (`LeituraRemissao35`, `remissao_vazia_do_art35`):
  - the reference is to the former text, and the former criteria still apply;
  - it is to n.º 2 as it stands, and the rent is the one updated by art. 24;
  - it is empty. Then the indemnities of art. 26 n.º 4 b) use the rent of the contract, because
    arts. 1102 n.º 1 and 1103 n.os 6 a) and 9 of the Código Civil already set them by the rent ("um
    ano de renda", "dois anos da renda", "10 anos de renda"). Only for the indemnity of art. 14 n.º
    2 is no amount left, unless what falls is just «determinada de acordo com os critérios previstos
    no n.º 2 do artigo 35.º»: «uma indemnização igual ao valor da renda» can then be read as the
    rent of the contract.

## Left out
Art. 26 n.º 4 a) keeps in force art. 107 n.º 1 a) of the RAU, a revoked act that is not in the
database. Art. 10 n.º 5 b) cites art. 9 n.º 7 (not in this batch); the lists of matters to be
regulated (15-S n.º 9) and the contents of the future decrees are not computable.
-/

namespace Law.Acts.Lei_6_2006.P001

open Law
open Law.Prazos (calendario ccEnd ccEndJuizo cpaEnd cpcEnd addMonths)

/-- The last day of a period in an urgent procedure (despejo or IMA).
Source: Lei 6/2006 [decreto] art. 15-S n.º 5 e 10 (vigor 2023-10-07); DL 34/2021 [anexo] art. 20 n.º
2 (vigor 2023-10-07) e art. 21 (vigor 1900-01-01); Lei 41/2013 [anexo] art. 138 n.º 1 e 2 (vigor
1900-01-01). -/
def limiteUrgente (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpcEnd calendario true inicio.toDays dias)

/-- The last day of a period in the acção de despejo, a processo comum.
Source: Lei 6/2006 [decreto] art. 14 n.º 1 (vigor 2023-10-07); Lei 41/2013 [anexo] art. 138 n.º 1 e
2 (vigor 1900-01-01). -/
def limiteProcesso (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpcEnd calendario false inicio.toDays dias)

/-- The last day of a period counted by the Código Civil.
Source: DL 47344/1966 [anexo] art. 279 b), d) e e) (vigor 1900-01-01). -/
def limiteCivil (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- The last day of a period of the câmara municipal, in working days.
Source: DL 4/2015 [anexo] art. 87 (vigor 1900-01-01). -/
def limiteUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- On the day `hoje`, the last day has passed and the act was not done by it. -/
def emFalta (limite hoje : Date) (ato : Option Date) : Bool :=
  decide (limite < hoje) && !(ato.any fun a => decide (a ≤ limite))

/-- Nothing is missing until the last day has passed. -/
theorem nada_em_falta_no_prazo (limite hoje : Date) (ato : Option Date) (h : ¬ limite < hoje) :
    emFalta limite hoje ato = false := by
  simp [emFalta, h]

/-! ## Art. 10 — vicissitudes of the communication -/

/-- What came back of a registered letter with aviso de receção. -/
inductive Resultado
  | entregue | recusada | assinadaPorOutro | naoLevantada | outra
  deriving DecidableEq, Repr

/-- The kind of letter, as far as art. 10 n.º 2 is concerned. -/
structure Carta where
  /-- Letter by which the landlord takes the initiative of the transition to the NRAU and the update of rent. -/
  iniciativaNRAU : Bool
  /-- Letter that forms a title for payment of rents, charges or expenses, or may found the despejo procedure. -/
  titulo : Bool
  /-- The address is the domicile agreed under art. 9 n.º 7 c). -/
  domicilioConvencionado : Bool

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 2 (vigor 2019-02-13). The letter is one of those to which n.º 1 does not apply:
the landlord's initiative, or a title / despejo basis unless sent to the agreed domicile. -/
def excluidaDoN1 (c : Carta) : Bool := c.iniciativaNRAU || (c.titulo && !c.domicilioConvencionado)

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 1 (vigor 2019-02-13). The communication is deemed made although the letter was
refused (a) or the aviso signed by someone else (b), when n.º 2 does not exclude the letter. -/
def realizadaPeloN1 (c : Carta) (r : Resultado) : Bool :=
  !excluidaDoN1 c && (r == Resultado.recusada || r == Resultado.assinadaPorOutro)

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 3 (vigor 2019-02-13). A new registered letter is required in the situations of
n.º 2: an excluded letter refused or signed by someone else, or a letter returned unclaimed (n.º 2 c). -/
def exigeNovaCarta (c : Carta) (r : Resultado) : Bool :=
  (excluidaDoN1 c && (r == Resultado.recusada || r == Resultado.assinadaPorOutro)) || r == Resultado.naoLevantada

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 3 (vigor 2019-02-13). The new letter goes 30 to 60 days
after the date of sending of the first. Only the 60th day passes to the next working day. -/
def novaCartaNoPrazo (primeira segunda : Date) : Bool :=
  decide (primeira.toDays + 30 ≤ segunda.toDays) && decide (segunda ≤ limiteCivil primeira 60)

/-- First letter of 5 March 2025: the 60th day is Sunday, 4 May. -/
example : novaCartaNoPrazo ⟨2025, 3, 5⟩ ⟨2025, 5, 5⟩ = true ∧
    novaCartaNoPrazo ⟨2025, 3, 5⟩ ⟨2025, 5, 6⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 4 (vigor 2019-02-13). If the new letter is again returned (refused, or
unclaimed) the communication is deemed received on the 10th day after its sending. -/
def recebidaSegundaCarta (envio : Date) (r : Resultado) : Option Date :=
  if r == Resultado.recusada || r == Resultado.naoLevantada then some (envio.addDays 10) else none

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 5 a) (vigor 2019-02-13). On refusal to sign the original or to receive the
duplicate, the lawyer, solicitador or agente de execução records the incident and the communication is made on the
day of the certification. -/
def recebidaRecusaN5a (certificacao : Date) : Date := certificacao

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 5 b) (vigor 2019-02-13). If the addressee cannot be located, the landlord
sends a registered letter to the premises 30 to 60 days after the failure to locate. -/
def cartaN5bNoPrazo (naoLocalizado envio : Date) : Bool := novaCartaNoPrazo naoLocalizado envio

/-- Source: Lei 6/2006 [decreto] art. 10 n.º 5 b) (vigor 2019-02-13). The communication is deemed received on the 10th day
after the sending of that letter. -/
def recebidaN5b (envio : Date) : Date := envio.addDays 10

/-- The refusal of an ordinary letter makes the communication, but the same refusal of a landlord's initiative letter
does not and requires a new letter. -/
theorem excluida_recusada_exige_nova_carta (c : Carta) (h : excluidaDoN1 c = true) :
    realizadaPeloN1 c Resultado.recusada = false ∧ exigeNovaCarta c Resultado.recusada = true := by
  simp [realizadaPeloN1, exigeNovaCarta, h]

/-- A letter returned unclaimed is never made effective by n.º 1, whatever its kind. -/
theorem nao_levantada_nunca_pelo_n1 (c : Carta) : realizadaPeloN1 c Resultado.naoLevantada = false := by
  simp [realizadaPeloN1]

/-- The new letter must wait at least 30 days. -/
theorem nova_carta_espera_30_dias (p s : Date) (h : novaCartaNoPrazo p s = true) :
    p.toDays + 30 ≤ s.toDays := by
  simp only [novaCartaNoPrazo, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- Under the literal text, a second letter of an excluded kind signed by another person is neither covered by n.º 1
(excluded) nor by n.º 4 (only refusal and unclaimed): no deemed receipt applies to it. -/
theorem segunda_carta_assinada_por_outro_sem_ficcao (c : Carta) (h : excluidaDoN1 c = true) (d : Date) :
    realizadaPeloN1 c Resultado.assinadaPorOutro = false ∧ recebidaSegundaCarta d Resultado.assinadaPorOutro = none := by
  simp [realizadaPeloN1, recebidaSegundaCarta, h]

/-! ## Art. 13 — standing of associations -/

/-- Territorial scope of an association. -/
inductive Ambito | nacional | regional | local
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 13 n.º 2 d) (vigor 1900-01-01). Minimum number of members: 3000, 500 or 100
according to national, regional or local scope. -/
def minAssociados : Ambito → Nat
  | .nacional => 3000
  | .regional => 500
  | .local => 100

/-- An association and the facts art. 13 depends on. -/
structure Associacao where
  expressamenteAutorizada : Bool
  personalidadeJuridica : Bool
  fimsLucrativos : Bool
  objetivoPrincipalProtegerDireitos : Bool
  ambito : Ambito
  associados : Nat

/-- Source: Lei 6/2006 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The cumulative conditions of n.º 2: legal personality,
no profit purpose, main aim of protecting members as landlords, tenants or traders, minimum members for its scope. -/
def reuneRequisitos (a : Associacao) : Bool :=
  a.personalidadeJuridica && !a.fimsLucrativos && a.objetivoPrincipalProtegerDireitos &&
    decide (minAssociados a.ambito ≤ a.associados)

/-- Source: Lei 6/2006 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The association may defend its members in court in
lease matters only when expressly authorised by the interested parties and when it meets n.º 2. -/
def temLegitimidade (a : Associacao) : Bool := a.expressamenteAutorizada && reuneRequisitos a

/-- Without express authorisation no association has standing. -/
theorem sem_autorizacao_sem_legitimidade (a : Associacao) (h : a.expressamenteAutorizada = false) :
    temLegitimidade a = false := by
  simp [temLegitimidade, h]

/-- An association that qualifies at a wider scope with the same members also qualifies at a narrower one. -/
theorem requisitos_alargam_para_ambito_menor (a : Associacao) (h : reuneRequisitos a = true) (h2 : a.ambito = .nacional) :
    reuneRequisitos { a with ambito := .local } = true := by
  simp only [reuneRequisitos, minAssociados, h2, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨⟨x, y⟩, z⟩, w⟩ := h
  exact ⟨⟨⟨x, y⟩, z⟩, by omega⟩

/-! ## Art. 13-B — intimation to the landlord -/

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 2 (vigor 2019-02-13). The intimation is made under art. 9 and states the
facts on which it rests. -/
def intimacaoValida (nosTermosArt9 expoeFactos : Bool) : Bool := nosTermosArt9 && expoeFactos

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 3 (vigor 2019-02-13). The inspection requested of the
câmara municipal is carried out within 20 working days of the request, and the report issued within
10 after it. -/
def vistoriaEAutoNosPrazos (requerimento realizacao emissaoAuto : Date) : Bool :=
  decide (realizacao ≤ limiteUteis requerimento 20) &&
    decide (emissaoAuto ≤ limiteUteis realizacao 10)

/-- Requested on 6 January 2025: the inspection may be on 3 February and the report on the 17th. -/
example : vistoriaEAutoNosPrazos ⟨2025, 1, 6⟩ ⟨2025, 2, 3⟩ ⟨2025, 2, 17⟩ = true ∧
    vistoriaEAutoNosPrazos ⟨2025, 1, 6⟩ ⟨2025, 2, 4⟩ ⟨2025, 2, 17⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 4 (vigor 2019-02-13). The last day for the landlord
to answer: 30 days from receipt of the intimation. -/
def limiteRespostaIntimacao (recebida : Date) : Date := limiteCivil recebida 30

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 4 (vigor 2019-02-13). The landlord answers in time,
by showing the measures taken or stating the reasons for not taking them. -/
def respostaDoSenhorioValida (recebida resposta : Date) (demonstraMedidas expoeRazoes : Bool) : Bool :=
  decide (resposta ≤ limiteRespostaIntimacao recebida) && (demonstraMedidas || expoeRazoes)

/-- Received on 1 August 2025: the 30th day is Sunday, 31 August. -/
example : respostaDoSenhorioValida ⟨2025, 8, 1⟩ ⟨2025, 9, 1⟩ true false = true ∧
    respostaDoSenhorioValida ⟨2025, 8, 1⟩ ⟨2025, 9, 2⟩ true false = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 5 (vigor 2019-02-13). The tenant may seek an
injunction and the penalty if there was no valid reply, or the situation remains unjustifiedly
uncorrected. In both cases the period of n.º 4 has ended. -/
def podeRequererInjuncaoEExigirSancao (recebida hoje : Date)
    (respostaValida situacaoPersisteInjustificadamente : Bool) : Bool :=
  decide (limiteRespostaIntimacao recebida < hoje) &&
    (!respostaValida || situacaoPersisteInjustificadamente)

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 6 (vigor 2019-02-13). The penalty is raised by 50 % when the tenant is 65
or older, or has a proven degree of disability of 60 % or more. -/
def sancaoElevada (idadeAnos grauDeficiencia : Nat) : Bool := decide (65 ≤ idadeAnos) || decide (60 ≤ grauDeficiencia)

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 5 b) (vigor 2019-02-13). Daily penalty in cents: 20 euros, plus 50 % when
n.º 6 applies. -/
def sancaoDiariaIntimacao (elevada : Bool) : Cents := if elevada then 2000 + 2000 * 50 / 100 else 2000

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 5 b) (vigor 2019-02-13). The penalty accrues per day from the end of the n.º 4
period until compliance is shown, or the injunction is decreed; `dias` is the number of such days. -/
def sancaoTotalIntimacao (dias : Nat) (elevada : Bool) : Cents := dias * sancaoDiariaIntimacao elevada

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 7 (vigor 2019-02-13). The intimation lapses, and the
penalty with it, if the injunction is refused or not requested within 30 days from the end of the
period of n.º 4. `pedido` is the date of the request, if any. -/
def intimacaoCaduca (recebida : Date) (pedido : Option Date) (indeferida : Bool) (hoje : Date) : Bool :=
  indeferida || emFalta (limiteCivil (limiteRespostaIntimacao recebida) 30) hoje pedido

/-- Received on 1 August 2025: the reply until 1 September, and the injunction until 1 October. -/
example : intimacaoCaduca ⟨2025, 8, 1⟩ (some ⟨2025, 10, 1⟩) false ⟨2025, 10, 10⟩ = false ∧
    intimacaoCaduca ⟨2025, 8, 1⟩ none false ⟨2025, 10, 1⟩ = false ∧
    intimacaoCaduca ⟨2025, 8, 1⟩ none false ⟨2025, 10, 2⟩ = true := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 13-B n.º 7 (vigor 2019-02-13). A lapsed intimation extinguishes the penalty. -/
def sancaoExigivel (caduca : Bool) (total : Cents) : Cents := if caduca then 0 else total

/-- The penalty only grows with the days of delay. -/
theorem sancao_total_monotona (a b : Nat) (e : Bool) (h : a ≤ b) :
    sancaoTotalIntimacao a e ≤ sancaoTotalIntimacao b e := by
  unfold sancaoTotalIntimacao sancaoDiariaIntimacao
  cases e <;> simp <;> omega

/-- The increase of n.º 6 makes the daily penalty three halves of the base. -/
theorem sancao_elevada_tres_meios :
    2 * sancaoDiariaIntimacao true = 3 * sancaoDiariaIntimacao false := by decide

/-- A tenant of exactly 65 years or of 60 % disability is within n.º 6; one of 64 years and 59 % is not. -/
theorem sancao_elevada_limiares :
    sancaoElevada 65 0 = true ∧ sancaoElevada 0 60 = true ∧ sancaoElevada 64 59 = false := by decide

/-! ## Art. 14 — acção de despejo -/

/-- Source: Lei 6/2006 [decreto] art. 14 n.º 2 (vigor 2023-10-07). The landlord may ask, together
with the despejo for lack of permanent residence, an indemnity equal to the rent, when the tenant
has another residence, or a dwelling bought after the start of the lease and not by succession, in
the area of the concelhos of Lisboa or Porto and neighbours (or in the concelho elsewhere). -/
def podePedirIndemnizacao (fundamentoFaltaResidenciaPermanente outraResidenciaNaArea
    imovelHabitacaoAdquiridoAposInicio imovelNaArea imovelAdquiridoPorSucessao : Bool) : Bool :=
  fundamentoFaltaResidenciaPermanente &&
    (outraResidenciaNaArea ||
      (imovelHabitacaoAdquiridoAposInicio && imovelNaArea && !imovelAdquiridoPorSucessao))

/-- A tenant of Lisboa who buys a house in the Algarve does not owe the indemnity. -/
example : podePedirIndemnizacao true false true false false = false ∧
    podePedirIndemnizacao true false true true false = true := by decide

/-- The readings of a reference to art. 35 n.º 2 a) and b) after these alíneas ceased to exist. -/
inductive LeituraRemissao35
  /-- to the former text: the former criteria still apply -/
  | textoAnterior
  /-- to n.º 2 as it stands: the rent updated by art. 24 -/
  | textoAtual
  /-- to nothing -/
  | semConteudo
  deriving DecidableEq, Repr

/-- The rents that the readings may lead to. -/
structure RendasDaRemissao where
  /-- by the former criteria of art. 35 n.º 2 a) and b) -/
  criteriosAnteriores : Cents
  atualizadaPeloArt24 : Cents
  contrato : Cents

/-- The rent that a reference to art. 35 n.º 2 a) and b) gives; `none` if it is empty.
Source: Lei 6/2006 [decreto] art. 35 n.º 2 (vigor 2023-10-07) "A renda pode ser atualizada nos
termos do artigo 24.º". -/
def rendaDaRemissao35 (l : LeituraRemissao35) (dia : Date) (r : RendasDaRemissao) : Option Cents :=
  if dia < ⟨2023, 10, 7⟩ then some r.criteriosAnteriores
  else match l with
    | .textoAnterior => some r.criteriosAnteriores
    | .textoAtual => some r.atualizadaPeloArt24
    | .semConteudo => none

/-- Source: Lei 6/2006 [decreto] art. 14 n.º 2 (vigor 2023-10-07). The indemnity for each rent
period, from the end of the time to contest until the actual delivery. -/
def indemnizacaoPorPeriodo (l : LeituraRemissao35) (dia : Date) (r : RendasDaRemissao) :
    Option Cents :=
  rendaDaRemissao35 l dia r

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 4 b) (vigor 2015-01-18). The rent for the indemnities
of art. 1102 n.º 1 and art. 1103 n.os 6 a) and 9 of the Código Civil. Without the special rule, it
is the rent of the contract. -/
def rendaParaIndemnizacaoDaDenuncia (l : LeituraRemissao35) (dia : Date) (r : RendasDaRemissao) :
    Cents :=
  (rendaDaRemissao35 l dia r).getD r.contrato

/-- **Finding.** The alíneas that arts. 14 n.º 2 and 26 n.º 4 b) refer to do not exist since 7
October 2023. This records what follows in one reading, in which the reference is empty: no amount
for art. 14 n.º 2, and the rent of the contract for art. 26 n.º 4 b). In the other two, both are
computed. -/
theorem remissao_vazia_do_art35 (dia : Date) (r : RendasDaRemissao) (h : ¬ dia < ⟨2023, 10, 7⟩) :
    indemnizacaoPorPeriodo .semConteudo dia r = none ∧
      rendaParaIndemnizacaoDaDenuncia .semConteudo dia r = r.contrato := by
  simp [indemnizacaoPorPeriodo, rendaParaIndemnizacaoDaDenuncia, rendaDaRemissao35, h]

/-- An amount is missing only in that reading, and only since that day. -/
theorem indemnizacao_sem_valor_iff (l : LeituraRemissao35) (dia : Date) (r : RendasDaRemissao) :
    indemnizacaoPorPeriodo l dia r = none ↔ l = .semConteudo ∧ ¬ dia < ⟨2023, 10, 7⟩ := by
  by_cases h : dia < ⟨2023, 10, 7⟩ <;> cases l <;>
    simp [indemnizacaoPorPeriodo, rendaDaRemissao35, h]

/-- Source: Lei 6/2006 [decreto] art. 14 n.º 4 (vigor 2023-10-07). During the action, if rents, charges or expenses
for two months or more are unpaid and undeposited, the tenant is notified to pay within 10 days (and to prove it). -/
def tenantNotificadoParaPagar (mesesEmFalta : Nat) : Bool := decide (2 ≤ mesesEmFalta)

/-- Source: Lei 6/2006 [decreto] art. 14 n.º 5 (vigor 2023-10-07). The landlord may ask for immediate despejo when the
tenant, notified under n.º 4, did not pay or deposit within the 10 days. -/
def podeRequererDespejoImediato (mesesEmFalta : Nat) (pagouNosDezDias : Bool) : Bool :=
  tenantNotificadoParaPagar mesesEmFalta && !pagouNosDezDias

/-- Source: Lei 6/2006 [decreto] art. 14 n.º 4 (vigor 2023-10-07). The payment must be made within
10 days of the notification. -/
def pagamentoNosDezDias (notificacao pagamento : Date) : Bool :=
  decide (pagamento ≤ limiteProcesso notificacao 10)

/-- Notified on 10 July 2025: five days run until the judicial holidays, and the others from 1
September. -/
example : pagamentoNosDezDias ⟨2025, 7, 10⟩ ⟨2025, 9, 5⟩ = true ∧
    pagamentoNosDezDias ⟨2025, 7, 10⟩ ⟨2025, 9, 6⟩ = false := by decide +kernel

/-- Immediate despejo needs at least two months of arrears. -/
theorem despejo_imediato_exige_dois_meses (m : Nat) (p : Bool) (h : podeRequererDespejoImediato m p = true) :
    2 ≤ m := by
  simp only [podeRequererDespejoImediato, tenantNotificadoParaPagar, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-! ## Art. 15-B / 15-C — requerimento de despejo -/

/-- The facts about a requerimento de despejo that arts. 15-B and 15-C look at. -/
structure Requerimento where
  usaModeloNoBAS : Bool
  enderecadoAoBAS : Bool
  identificaPartes : Bool
  domicilioRequerente : Bool
  numerosIdentificacao : Bool
  numeroCivilRequeridoIndicado : Bool
  requeridoPessoaSingular : Bool
  declaraDesconhecerNumeroCivil : Bool
  indicaTribunal : Bool
  lugarNotificacao : Bool
  indicaFundamento : Bool
  juntaDocumentosFundamento : Bool
  indicaValorRenda : Bool
  formulaPedido : Bool
  pedeRendasEmAtraso : Bool
  discriminaValores : Bool
  contratoMaisRecenteQueQuatroAnos : Bool
  juntaComprovativoImposto : Bool
  pretendePagarTaxa : Bool
  taxaPaga : Bool
  usaApoioJudiciario : Bool
  apoioDispensaOuFaseado : Bool
  modalidadeApoioIndicada : Bool
  comprovativoApoioJunto : Bool
  designaAgenteOuNotarioDesocupacao : Bool
  notarioDesignadoOuCompetente : Bool
  designaAgenteExecucaoRendas : Bool
  assinado : Bool
  indicaIBAN : Bool
  pedidoAjustado : Bool

/-- A requerimento that does everything asked. -/
def Requerimento.completo : Requerimento :=
  ⟨true, true, true, true, true, true, true, false, true, true, true, true, true, true, false, true, false, true, true,
    true, false, false, false, false, true, false, true, true, true, true⟩

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 9 (vigor 2023-10-07). The taxa is considered paid when really paid or, for
apoio judiciário of dispensa or pagamento faseado, when the document proving the request or the grant is joined
(art. 15-S n.º 1 c) says the request is equivalent to payment). -/
def taxaConsideradaPaga (r : Requerimento) : Bool := r.taxaPaga || (r.apoioDispensaOuFaseado && r.comprovativoApoioJunto)

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 2 (vigor 2023-10-07). What the requerente must do: items a), c) to m) (item
b), the e-mail address, is optional and has its own effect in n.º 10). -/
def conteudoObrigatorio (r : Requerimento) : Bool :=
  r.identificaPartes && r.domicilioRequerente && r.numerosIdentificacao && r.numeroCivilRequeridoIndicado &&
  r.indicaTribunal && r.lugarNotificacao &&
  r.indicaFundamento && r.juntaDocumentosFundamento &&
  r.indicaValorRenda &&
  r.formulaPedido && (!r.pedeRendasEmAtraso || r.discriminaValores) &&
  (r.contratoMaisRecenteQueQuatroAnos || r.juntaComprovativoImposto) &&
  (r.pretendePagarTaxa || (r.usaApoioJudiciario && r.modalidadeApoioIndicada && r.comprovativoApoioJunto)) &&
  r.designaAgenteOuNotarioDesocupacao &&
  (!r.notarioDesignadoOuCompetente || r.designaAgenteExecucaoRendas) &&
  r.assinado && r.indicaIBAN

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 3 (vigor 2023-10-07). With several tenants, or when the premises are the
family home, all tenants and both spouses must be named as respondents. -/
def requeridosCompletos (pluralidadeOuCasaMoradaFamilia todosIndicados : Bool) : Bool :=
  !pluralidadeOuCasaMoradaFamilia || todosIndicados

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 4 (vigor 2023-10-07). For a spouse who is not a party to the lease, the
domicile is the leased premises. -/
def domicilioConjuge (arrendamentoLocado : String) : String := arrendamentoLocado

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 5 (vigor 2023-10-07). The requerimento cannot be altered during the
procedure, except as art. 15 n.º 8 allows. -/
def alteracaoPermitida (permitidaPeloArt15n8 : Bool) : Bool := permitidaPeloArt15n8

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 6 (vigor 2023-10-07). A lawyer or solicitador files only electronically,
stating the mandate and professional domicile. -/
def entregaDeMandatarioRegular (eletronica mencionaMandatoEDomicilio : Bool) : Bool := eletronica && mencionaMandatoEDomicilio

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 7 (vigor 2023-10-07). A represented requerente who does not file
electronically pays at once a fine of 2 UC (`uc` is the value of the unidade de conta processual in cents). -/
def multaEntregaNaoEletronica (representadoPorAdvogadoOuSolicitador eletronica : Bool) (uc : Cents) : Cents :=
  if representadoPorAdvogadoOuSolicitador && !eletronica then 2 * uc else 0

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 8 (vigor 2023-10-07). If less than 30 days remain to prescription or
caducidade on the filing date, or other urgency exists, proof of the apoio judiciário request not yet granted must be
filed. -/
def exigeComprovativoPedidoApoio (diasAtePrescricaoOuCaducidade : Nat) (outraUrgencia : Bool) : Bool :=
  decide (diasAtePrescricaoOuCaducidade < 30) || outraUrgencia

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 9 (vigor 2023-10-07). The procedure starts on the date of payment of the
taxa or of joining the proof of request or grant of apoio (dispensa or pagamento faseado); if both exist, the earlier. -/
def inicioDoProcedimento (pagamentoTaxa juntadaApoio : Option Date) : Option Date :=
  match pagamentoTaxa, juntadaApoio with
  | some a, some b => if a.toDays ≤ b.toDays then some a else some b
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- Source: Lei 6/2006 [decreto] art. 15-B n.º 10 (vigor 2023-10-07). If an e-mail address was given, communications and
notifications are electronic. -/
def comunicacaoEletronica (indicouEmail : Bool) : Bool := indicouEmail

/-- Source: Lei 6/2006 [decreto] art. 15-C n.º 1 e) (vigor 2023-10-07). The identification ground: omission of the parties,
the requerente's domicile, civil or fiscal numbers, or the place of notification. Under n.º 2, the omission of the
civil number of a respondent who is a natural person is not a ground when the requerente declares not to know it. -/
def omiteIdentificacao (r : Requerimento) : Bool :=
  !r.identificaPartes || !r.domicilioRequerente || !r.numerosIdentificacao || !r.lugarNotificacao ||
    !(r.numeroCivilRequeridoIndicado || (r.requeridoPessoaSingular && r.declaraDesconhecerNumeroCivil))

/-- Source: Lei 6/2006 [decreto] art. 15-C n.º 1 (vigor 2023-10-07). The requerimento can be refused only on the listed
grounds a) to j). -/
def recusavel (r : Requerimento) : Bool :=
  !r.enderecadoAoBAS ||
  !r.indicaFundamento || !r.juntaDocumentosFundamento ||
  !r.indicaValorRenda ||
  (r.usaApoioJudiciario && (!r.modalidadeApoioIndicada || !r.comprovativoApoioJunto)) ||
  omiteIdentificacao r ||
  !r.assinado ||
  !r.usaModeloNoBAS ||
  !taxaConsideradaPaga r ||
  !(r.contratoMaisRecenteQueQuatroAnos || r.juntaComprovativoImposto) ||
  !r.pedidoAjustado

/-- Source: Lei 6/2006 [decreto] art. 15-C n.º 3 (vigor 2023-10-07). After a refusal, a new
requerimento may be filed within 10 days after the notification of the refusal. -/
def novoRequerimentoNoPrazo (notificacaoRecusa novo : Date) : Bool :=
  decide (novo ≤ limiteUrgente notificacaoRecusa 10)

/-- Source: Lei 6/2006 [decreto] art. 15-C n.º 3 (vigor 2023-10-07). The start of the procedure
after a second filing: the start date of the first if the second was in time, and otherwise its
own. -/
def inicioAposRecusa (notificacaoRecusa novo : Date) (inicioPrimeiro inicioNovo : Option Date) :
    Option Date :=
  if novoRequerimentoNoPrazo notificacaoRecusa novo then inicioPrimeiro else inicioNovo

/-- Refusal notified on 7 November 2025: a filing of Monday, the 17th, keeps the first date, and one
of 17 December does not. -/
example :
    inicioAposRecusa ⟨2025, 11, 7⟩ ⟨2025, 11, 17⟩ (some ⟨2025, 10, 1⟩) (some ⟨2025, 11, 17⟩) =
      some ⟨2025, 10, 1⟩ ∧
    inicioAposRecusa ⟨2025, 11, 7⟩ ⟨2025, 12, 17⟩ (some ⟨2025, 10, 1⟩) (some ⟨2025, 12, 17⟩) =
      some ⟨2025, 12, 17⟩ := by decide +kernel

/-- A requerimento that fulfils everything is not refusable. -/
theorem completo_nao_recusavel : recusavel Requerimento.completo = false := by decide

/-- A requerimento that fails to designate the agente de execução or notário breaks art. 15-B n.º 2 j) but is not among
the grounds of refusal of art. 15-C n.º 1: the grounds are narrower than the duties. -/
theorem recusavel_mais_estreito_que_conteudo :
    ∃ r : Requerimento, conteudoObrigatorio r = false ∧ recusavel r = false :=
  ⟨{ Requerimento.completo with designaAgenteOuNotarioDesocupacao := false }, by decide, by decide⟩

/-- The exception of n.º 2 removes only the civil number of the respondent: with it, a requerimento that is otherwise
complete is not refusable, and without the declaration it is. -/
theorem excecao_numero_civil :
    recusavel { Requerimento.completo with numeroCivilRequeridoIndicado := false, declaraDesconhecerNumeroCivil := true }
      = false ∧
    recusavel { Requerimento.completo with numeroCivilRequeridoIndicado := false, declaraDesconhecerNumeroCivil := false }
      = true := by decide

/-- A legal-person respondent never benefits from the exception. -/
theorem excecao_so_pessoa_singular (r : Requerimento) (h1 : r.numeroCivilRequeridoIndicado = false)
    (h2 : r.requeridoPessoaSingular = false) : omiteIdentificacao r = true := by
  simp [omiteIdentificacao, h1, h2]

/-! ## Art. 15-D — notification of the respondent -/

/-- Source: Lei 6/2006 [decreto] art. 15-D n.º 1 (vigor 2023-10-07). The respondent has 15 days from the notification to
vacate (and pay) or to oppose and/or ask for deferral. -/
def prazoRespostaRequerido : Nat := 15

/-- Source: Lei 6/2006 [decreto] art. 15-D n.º 1 (vigor 2023-10-07). The last day to comply or oppose, from the
notification. -/
def requeridoAtempo (notificacao resposta : Date) : Bool :=
  decide (resposta ≤ limiteUrgente notificacao prazoRespostaRequerido)

/-- What the notification must contain (art. 15-D n.º 4). -/
structure ConteudoNotificacao where
  elementosArt15BAteH : Bool
  elementosPluralidade : Bool
  prazoOposicaoEForma : Bool
  consequenciasDaFalta : Bool
  jurosDeMora : Bool
  multaPorOposicaoInfundada : Bool
  rendasVincendas : Bool
  podePorFimAMora : Bool

/-- Source: Lei 6/2006 [decreto] art. 15-D n.º 4 (vigor 2023-10-07). The notification must contain a) to g); d) only when
rents, charges or expenses in arrears are claimed, g) only in the cases of article 15 n.º 4 (where the respondent may
end the arrears), and the plurality elements of a) only when art. 15-B n.º 3 applies. -/
def notificacaoCompleta (c : ConteudoNotificacao) (pedeRendas casoArt15n4 pluralidade : Bool) : Bool :=
  c.elementosArt15BAteH && (!pluralidade || c.elementosPluralidade) && c.prazoOposicaoEForma && c.consequenciasDaFalta &&
  (!pedeRendas || c.jurosDeMora) && c.multaPorOposicaoInfundada && c.rendasVincendas &&
  (!casoArt15n4 || c.podePorFimAMora)

/-- Source: Lei 6/2006 [decreto] art. 15-D n.º 5 (vigor 2023-10-07). The notification interrupts the prescription. -/
def interrompePrescricao (notificada : Bool) : Bool := notificada

/-! ## Art. 15-F — opposition -/

/-- Source: Lei 6/2006 [decreto] art. 15-F n.º 5 (vigor 2023-10-07). The caução, due only in the cases of art. 1083 n.º 3 and 4
of the Código Civil and not to those with apoio judiciário, equals the rents, charges or expenses in arrears up to six
rents. -/
def caucaoDevida (emAtraso renda : Cents) (casoCC1083 apoioJudiciario : Bool) : Cents :=
  if casoCC1083 && !apoioJudiciario then min emAtraso (6 * renda) else 0

/-- The request for apoio judiciário (dispensa or pagamento faseado) of the respondent. -/
inductive ApoioJudiciario
  | naoPedido
  /-- Granted, or asked for and still without a final decision. -/
  | concedidoOuPendente
  /-- Finally refused, with the date of the notification. -/
  | indeferido (notificacao : Date)
  deriving DecidableEq, Repr

/-- The facts of an opposition. -/
structure Oposicao where
  apresentadaEm : Date
  viaEletronicaNoBAS : Bool
  taxaPagaComAOposicao : Bool
  /-- Amount of caução paid with the opposition. -/
  caucaoPaga : Cents
  apoio : ApoioJudiciario
  /-- Date of a payment of the taxa after the opposition. -/
  taxaPagaEm : Option Date

/-- Source: Lei 6/2006 [decreto] art. 15-F n.º 5 e 7 (vigor 2023-10-07). The taxa is paid with the
opposition, "salvo nos casos de apoio judiciário". After a final refusal of the apoio it must be
paid within 5 days from the notification. -/
def taxaRegular (o : Oposicao) (hoje : Date) : Bool :=
  o.taxaPagaComAOposicao || match o.apoio with
    | .naoPedido => false
    | .concedidoOuPendente => true
    | .indeferido n => !emFalta (limiteUrgente n 5) hoje o.taxaPagaEm

/-- Source: Lei 6/2006 [decreto] art. 15-F n.º 1, 2, 6 e 7 (vigor 2023-10-07). The respondent may
oppose within 15 days of the notification, by electronic means in the BAS; without the taxa or the
caução the opposition is deemed not lodged. -/
def oposicaoDeduzida (notificacao : Date) (o : Oposicao) (caucao : Cents) (hoje : Date) : Bool :=
  decide (o.apresentadaEm ≤ limiteUrgente notificacao 15) && o.viaEletronicaNoBAS &&
    taxaRegular o hoje && decide (caucao ≤ o.caucaoPaga)

/-- Notified on Friday, 7 November 2025: the 15th day is a Saturday, and Monday, the 24th, is in
time. -/
example :
    oposicaoDeduzida ⟨2025, 11, 7⟩ ⟨⟨2025, 11, 24⟩, true, true, 0, .naoPedido, none⟩ 0
      ⟨2025, 11, 24⟩ = true ∧
    oposicaoDeduzida ⟨2025, 11, 7⟩ ⟨⟨2025, 11, 25⟩, true, true, 0, .naoPedido, none⟩ 0
      ⟨2025, 11, 25⟩ = false := by decide +kernel

/-- With apoio judiciário the opposition stands without the taxa. If it is refused, with
notification on 3 November 2025, the taxa is due until Monday, the 10th. -/
example :
    let o : Oposicao := ⟨⟨2025, 10, 20⟩, true, false, 0, .concedidoOuPendente, none⟩
    let recusado : Oposicao := { o with apoio := .indeferido ⟨2025, 11, 3⟩ }
    taxaRegular o ⟨2025, 12, 1⟩ = true ∧ taxaRegular recusado ⟨2025, 11, 10⟩ = true ∧
      taxaRegular recusado ⟨2025, 11, 11⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 15-F n.º 3 (vigor 2023-10-07). With the opposition the tenant identifies the persons to
whom the right is communicable, the matrimonial property regime (when applicable), other lawful residents, any
situation justifying suspension or deferral (art. 15-M), and whether the premises are the family home. -/
def oposicaoIdentificaTudo (pessoasComunicaveis regimeDeBensOuNaoAplicavel outrosResidentes situacoesDeSuspensao
    casaDeMoradaDeFamilia : Bool) : Bool :=
  pessoasComunicaveis && regimeDeBensOuNaoAplicavel && outrosResidentes && situacoesDeSuspensao && casaDeMoradaDeFamilia

/-- Source: Lei 6/2006 [decreto] art. 15-F n.º 4 (vigor 2023-10-07). The respondent may raise the incident of intervenção
principal provocada within the period for the opposition (15 days from the notification). -/
def intervencaoDoRequeridoNoPrazo (notificacao pedido : Date) : Bool :=
  decide (pedido ≤ limiteUrgente notificacao 15)

/-- The caução never exceeds six rents, nor the arrears. -/
theorem caucao_limites (a r : Int) (c j : Bool) (ha : 0 ≤ a) (hr : 0 ≤ r) :
    caucaoDevida a r c j ≤ 6 * r ∧ caucaoDevida a r c j ≤ a := by
  unfold caucaoDevida
  split
  · exact ⟨Int.min_le_right .., Int.min_le_left ..⟩
  · show (0 : Int) ≤ 6 * r ∧ (0 : Int) ≤ a
    omega

/-- With apoio judiciário no caução is due. -/
theorem caucao_isento_apoio (a r : Cents) (c : Bool) : caucaoDevida a r c true = 0 := by
  simp [caucaoDevida]

/-- An opposition lodged after the last day is never deduced. -/
theorem oposicao_tardia (n : Date) (o : Oposicao) (c : Cents) (hoje : Date)
    (h : ¬ o.apresentadaEm ≤ limiteUrgente n 15) : oposicaoDeduzida n o c hoje = false := by
  simp [oposicaoDeduzida, h]

/-! ## Art. 15-H — distribution and following steps -/

/-- Kinds of invitation by the judge (art. 15-H n.º 3). -/
inductive Convite | aperfeicoar | novoArticulado
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 15-H n.º 3 (vigor 2023-10-07). The judge may invite the parties to improve their
pleadings within 5 days, or to file a new pleading within 10 days when needed to ensure the contradictory. -/
def prazoConvite : Convite → Nat
  | .aperfeicoar => 5
  | .novoArticulado => 10

/-- Source: Lei 6/2006 [decreto] art. 15-H n.º 2 (vigor 2023-10-07). The requerente may ask for intervenção principal provocada
within 10 days after being notified of the opposition. -/
def intervencaoDoRequerenteNoPrazo (notificacaoOposicao pedido : Date) : Bool :=
  decide (pedido ≤ limiteUrgente notificacaoOposicao 10)

/-- Source: Lei 6/2006 [decreto] art. 15-H n.º 4 (vigor 2023-10-07). The judge orders notification of the hearing date only if
he does not at once uphold a dilatory exception or nullity nor decide the merits. -/
def notificaDataDaAudiencia (julgaLogoExcecaoOuNulidade decideLogoMerito : Bool) : Bool :=
  !julgaLogoExcecaoOuNulidade && !decideLogoMerito

/-! ## Art. 15-I — hearing and judgment -/

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 1 (vigor 2023-10-07). The hearing takes place within 20 days from the
distribution or conclusion of the file. -/
def audienciaNoPrazo (distribuicaoOuConclusao audiencia : Date) : Bool :=
  decide (audiencia ≤ limiteUrgente distribuicaoOuConclusao 20)

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 2 (vigor 2023-10-07). The absence of a party or lawyer is no reason to adjourn,
except for justo impedimento. -/
def adiamentoAdmissivel (faltaParteOuMandatario justoImpedimento : Bool) : Bool := faltaParteOuMandatario && justoImpedimento

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 6 (vigor 2023-10-07). Each party may present up to three witnesses. -/
def testemunhasAdmissiveis (n : Nat) : Bool := decide (n ≤ 3)

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 7 (vigor 2023-10-07). Expert evidence is always by a single expert. -/
def peritosAdmissiveis (n : Nat) : Bool := decide (n = 1)

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 8 (vigor 2023-10-07). If a measure of proof is indispensable, the hearing may be
suspended with a date for continuation, and the trial must end within 10 days. -/
def julgamentoConcluidoNoPrazo (suspensao conclusao : Date) : Bool :=
  decide (conclusao ≤ limiteUrgente suspensao 10)

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 11 (vigor 2023-10-07). If the opposition is dismissed, the decision orders
delivery of the property within 30 days, and serves as authorisation to enter the domicile. -/
def prazoDeEntrega (oposicaoImprocedente : Bool) (acordado : Option Nat) : Option Nat :=
  if oposicaoImprocedente then some (acordado.getD 30) else none

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 11 (vigor 2023-10-07). The decision is an authorisation to enter the domicile
when the opposition is dismissed. -/
def autorizaEntradaNoDomicilio (oposicaoImprocedente : Bool) : Bool := oposicaoImprocedente

/-- Source: Lei 6/2006 [decreto] art. 15-I n.º 12 (vigor 2023-10-07). The parties may agree a different delivery period; the
period is the agreed one if any. -/
def prazoDeEntregaAcordado (acordado : Option Nat) : Nat := acordado.getD 30

/-- Without agreement the delivery period is 30 days; with agreement it is whatever was agreed, even longer or shorter. -/
theorem prazo_entrega_sem_acordo : prazoDeEntrega true none = some 30 ∧ prazoDeEntrega false none = none := by decide

/-- A missing party never justifies an adjournment unless there was justo impedimento. -/
theorem falta_sem_impedimento_nao_adia (f : Bool) : adiamentoAdmissivel f false = false := by
  simp [adiamentoAdmissivel]

/-! ## Art. 15-J — vacating the premises -/

/-- Source: Lei 6/2006 [decreto] art. 15-J n.º 4 (vigor 2023-10-07). When the vacating takes place in a domicile it may only
happen between 7 and 21 hours (read as inclusive; `minutos` is the time of day in minutes). -/
def desocupacaoPermitida (emDomicilio : Bool) (minutos : Nat) : Bool :=
  !emDomicilio || decide (7 * 60 ≤ minutos ∧ minutos ≤ 21 * 60)

/-- Source: Lei 6/2006 [decreto] art. 15-J n.º 5 (vigor 2023-10-07). The judgment ordering the vacating, and condemning the
respondent to pay arrears when claimed, is an enforceable title for a sum certain (for the payment part). -/
def constituiTituloExecutivoPagamento (ordenaDesocupacao condenaRendas peticionouRendas : Bool) : Bool :=
  ordenaDesocupacao && condenaRendas && peticionouRendas

/-- Source: Lei 6/2006 [decreto] art. 15-J n.º 6 (vigor 2023-10-07). In those cases there is no opposition to the execution. -/
def admiteOposicaoAExecucao (tituloDeN5 : Bool) : Bool := !tituloDeN5

/-- Outside a domicile the hour limits do not apply; at 6:59 in a domicile they do. -/
theorem desocupacao_horas :
    desocupacaoPermitida false 0 = true ∧ desocupacaoPermitida true (7 * 60 - 1) = false ∧
    desocupacaoPermitida true (7 * 60) = true ∧ desocupacaoPermitida true (21 * 60 + 1) = false := by decide

/-! ## Art. 15-K — destination of the goods -/

/-- Source: Lei 6/2006 [decreto] art. 15-K n.º 2 (vigor 2023-10-07). The tenant has 15 days after the possession is taken to
remove all movables, under pain of their being considered abandoned. -/
def limiteRemocaoDeBens (posse : Date) : Date := limiteUrgente posse 15

/-- Source: Lei 6/2006 [decreto] art. 15-K n.º 2 e 3 (vigor 2023-10-07). Goods are abandoned if
the tenant was notified (or a notice was fixed on the door) and they were not removed by the last
day. -/
def bemAbandonado (posse : Date) (notificado : Bool) (remocao : Option Date) (hoje : Date) : Bool :=
  notificado && emFalta (limiteRemocaoDeBens posse) hoje remocao

/-- Possession on 7 November 2025: nothing is abandoned until Monday, the 24th, nor without the
notification. -/
example : bemAbandonado ⟨2025, 11, 7⟩ true none ⟨2025, 11, 24⟩ = false ∧
    bemAbandonado ⟨2025, 11, 7⟩ true none ⟨2025, 11, 25⟩ = true ∧
    bemAbandonado ⟨2025, 11, 7⟩ false none ⟨2025, 11, 25⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 15-K n.º 3 (vigor 2023-10-07). When notification is not possible, a notice fixed on the
door on the date of the inventory counts as notification. -/
def consideradoNotificadoPorAfixacao (notificacaoImpossivel : Bool) (afixacao : Date) : Option Date :=
  if notificacaoImpossivel then some afixacao else none

/-! ## Art. 15-LA — payment guarantee -/

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 1 (vigor 1900-01-01). The State assumes the rents falling due after the end of the
opposition period when all four conditions a) to d) hold; c) is that the tenant has not ended the arrears under
art. 1084 n.º 3 of the Código Civil. -/
def estadoAssumeRendas (resolucaoHabitacionalPorMora usouFaculdadeArt15n6 arrendatarioPosTermoAMora mantemOcupacao : Bool) :
    Bool :=
  resolucaoHabitacionalPorMora && usouFaculdadeArt15n6 && !arrendatarioPosTermoAMora && mantemOcupacao

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 1 (vigor 1900-01-01). Only rents due after the end of the opposition period are
covered. -/
def rendaAbrangida (vencimento fimOposicao : Date) : Bool := decide (fimOposicao.toDays < vencimento.toDays)

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 2 (vigor 1900-01-01). The BAS communicates the account to the IHRU within 5 days
of the end of the opposition period. -/
def comunicacaoIHRUNoPrazo (fimOposicao comunicacao : Date) : Bool :=
  decide (comunicacao ≤ limiteUrgente fimOposicao 5)

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 6 (vigor 1900-01-01). A monthly payment `p` is within the limits if it is at
most 1,5 RMMG, and the total paid (including it) at most 9 RMMG. -/
def pagamentoDentroDosLimites (p acumuladoAnterior rmmg : Cents) : Bool :=
  decide (2 * p ≤ 3 * rmmg) && decide (acumuladoAnterior + p ≤ 9 * rmmg)

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 8 (vigor 1900-01-01). A requerente who benefited from the payment cannot
withdraw the request or the instance. -/
def podeDesistir (beneficiouDoPagamento : Bool) : Bool := !beneficiouDoPagamento

/-- Source: Lei 6/2006 [decreto] art. 15-LA n.º 5 (vigor 1900-01-01). With each payment the State is subrogated in the rights of
the requerente, to the extent of the amount paid. -/
def creditoSubrogado (pagoPeloEstado : Cents) : Cents := pagoPeloEstado

/-- Five monthly payments, each within 1,5 RMMG, never use up the total of 9 RMMG: the cap of n.º 6 binds only from the
sixth month. -/
theorem cinco_meses_nao_esgotam (p1 p2 p3 p4 p5 rmmg : Int) (hr : 0 < rmmg) (h1 : 2 * p1 ≤ 3 * rmmg)
    (h2 : 2 * p2 ≤ 3 * rmmg) (h3 : 2 * p3 ≤ 3 * rmmg) (h4 : 2 * p4 ≤ 3 * rmmg) (h5 : 2 * p5 ≤ 3 * rmmg) :
    p1 + p2 + p3 + p4 + p5 < 9 * rmmg := by omega

/-- Six payments at the monthly cap reach the total cap exactly (for an even RMMG in cents). -/
theorem seis_meses_esgotam (rmmg : Int) (h : rmmg % 2 = 0) :
    pagamentoDentroDosLimites (3 * rmmg / 2) (5 * (3 * rmmg / 2)) rmmg = true := by
  simp only [pagamentoDentroDosLimites, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · show 2 * (3 * rmmg / 2) ≤ (3 * rmmg : Int)
    omega
  · show 5 * (3 * rmmg / 2) + 3 * rmmg / 2 ≤ (9 * rmmg : Int)
    omega

/-- The State pays nothing once the premises are vacated, because condition d) fails. -/
theorem sem_ocupacao_sem_pagamento (a b c : Bool) : estadoAssumeRendas a b c false = false := by
  simp [estadoAssumeRendas]

/-! ## Art. 15-R — improper use -/

/-- Source: Lei 6/2006 [decreto] art. 15-R n.º 2 (vigor 1900-01-01). A landlord or tenant who uses means whose lack of basis they
should not ignore, or who makes manifestly reprehensible use of the procedure, answers for damages and pays a fine
of at least 10 times the taxa de justiça due. -/
def incorreEmMulta (meiosSemFundamento usoManifestamenteReprovavel : Bool) : Bool :=
  meiosSemFundamento || usoManifestamenteReprovavel

/-- Source: Lei 6/2006 [decreto] art. 15-R n.º 2 (vigor 1900-01-01). The minimum fine, in cents. -/
def multaMinima (taxaDeJustica : Cents) : Cents := 10 * taxaDeJustica

/-- Source: Lei 6/2006 [decreto] art. 15-R n.º 3 (vigor 1900-01-01). The same applies to the occupier of the premises or any other
participant who unjustifiedly obstructs the vacating. -/
def incorreEmMultaPorObstrucao (detentorOuInterveniente obstaInjustificadamente : Bool) : Bool :=
  detentorOuInterveniente && obstaInjustificadamente

/-- Source: Lei 6/2006 [decreto] art. 15-R n.º 4 (vigor 1900-01-01). Whoever infringes the judicial decision to vacate commits
the crime of desobediência qualificada. -/
def cometeDesobedienciaQualificada (infringeDecisaoDeDesocupacao : Bool) : Bool := infringeDecisaoDeDesocupacao

/-- A valid fine is at least ten taxas. -/
def multaValida (multa taxa : Cents) : Bool := decide (multaMinima taxa ≤ multa)

/-- The fine frame has a floor but no ceiling in this article. -/
theorem multa_sem_teto (taxa m : Int) (hm : 0 ≤ m) :
    multaValida (m + multaMinima taxa) taxa = true := by
  simp only [multaValida, multaMinima, decide_eq_true_eq]
  show 10 * taxa ≤ m + 10 * taxa
  omega

/-! ## Art. 15-S — final provisions -/

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 1 a) (vigor 2023-10-07). The period for bringing the action under the access to
law regime is reduced to 10 days. -/
def prazoProposituraDaAcao : Nat := 10

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 1 b) (vigor 2023-10-07). That period cannot be extended. -/
def prazoProposituraProrrogavel : Bool := false

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 1 c) (vigor 2023-10-07). When apoio judiciário (dispensa or pagamento faseado) is
requested, joining proof of the request is equivalent to paying the taxa of article 15-B n.º 8. -/
def pedidoDeApoioEquivaleAPagamento (apoioDispensaOuFaseado juntouComprovativoDoPedido : Bool) : Bool :=
  apoioDispensaOuFaseado && juntouComprovativoDoPedido

/-- Consequence of failing to pay the taxa after a final refusal of apoio. -/
inductive ConsequenciaIndeferimento
  | nenhuma
  | extincaoDoProcedimento
  | pagamentoDe10VezesATaxa (valor : Cents)
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 2 (vigor 2023-10-07). After a final refusal of
dispensa or pagamento faseado, the requerente pays the taxa within 5 days from notification, failing
which the procedure is extinguished or, if the decision to vacate was already given, he pays 10
times the taxa. -/
def consequenciaDoIndeferimento (notificacao : Date) (pagamento : Option Date) (taxa : Cents)
    (jaHaDecisaoDeDesocupacao : Bool) (hoje : Date) : ConsequenciaIndeferimento :=
  if !emFalta (limiteUrgente notificacao 5) hoje pagamento then .nenhuma
  else if jaHaDecisaoDeDesocupacao then .pagamentoDe10VezesATaxa (10 * taxa)
  else .extincaoDoProcedimento

/-- Notified on 3 November 2025: the procedure stands until Monday, the 10th. -/
example : consequenciaDoIndeferimento ⟨2025, 11, 3⟩ none 100 false ⟨2025, 11, 10⟩ = .nenhuma ∧
    consequenciaDoIndeferimento ⟨2025, 11, 3⟩ none 100 false ⟨2025, 11, 11⟩ =
      .extincaoDoProcedimento := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 3 (vigor 2023-10-07). A lawyer is compulsory to oppose the requerimento. -/
def oposicaoComAdvogado (constituiuAdvogado : Bool) : Bool := constituiuAdvogado

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 4 (vigor 2023-10-07). The parties must be represented by lawyer in the procedural
acts after distribution. -/
def atoPosteriorADistribuicaoRegular (representadoPorAdvogado : Bool) : Bool := representadoPorAdvogado

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 5 (vigor 2023-10-07). Time limits follow the Código de Processo Civil with no
dilação. -/
def dilacao : Nat := 0

/-- Source: Lei 6/2006 [decreto] art. 15-S n.º 10 (vigor 2023-10-07). The procedure is urgent. -/
def procedimentoUrgente : Bool := true

/-- Failing to pay by the last day never leaves the requerente without a consequence. -/
theorem sem_pagamento_ha_consequencia (n hoje : Date) (t : Cents) (j : Bool)
    (h : limiteUrgente n 5 < hoje) : consequenciaDoIndeferimento n none t j hoje ≠ .nenhuma := by
  cases j <;> simp [consequenciaDoIndeferimento, emFalta, h]

/-! ## Art. 15-T — injunção em matéria de arrendamento (IMA) -/

/-- Purposes of the IMA (art. 15-T n.º 1). -/
inductive FinalidadeIMA
  | compensacaoObrasRJUE | compensacaoObrasCC1036 | cessarRisco | corrigirDeficiencias | corrigirImpedimentoFruicao
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 3 (vigor 2019-02-13). The injunctions of c) to e) are those that trigger the
50 euros penalty. -/
def agravaSancao : FinalidadeIMA → Bool
  | .cessarRisco | .corrigirDeficiencias | .corrigirImpedimentoFruicao => true
  | _ => false

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 1 (vigor 2019-02-13). The title required for each purpose: for a) and b), the
lease and the communication of article 22-C n.º 3 of DL 157/2006 (a) with a copy of the intimation); for c) and e), the
intimation of art. 13-B n.º 1 a) or c) with the report of the police or the câmara; for d), the intimation of
n.º 1 b) with a report of the câmara municipal. -/
def tituloSuficiente (f : FinalidadeIMA) (contratoEComunicacao copiaIntimacaoObras intimacaoCorrespondente autoPolicia autoCamara :
    Bool) : Bool :=
  match f with
  | .compensacaoObrasRJUE => contratoEComunicacao && copiaIntimacaoObras
  | .compensacaoObrasCC1036 => contratoEComunicacao
  | .cessarRisco => intimacaoCorrespondente && (autoPolicia || autoCamara)
  | .corrigirDeficiencias => intimacaoCorrespondente && autoCamara
  | .corrigirImpedimentoFruicao => intimacaoCorrespondente && (autoPolicia || autoCamara)

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 2 (vigor 2019-02-13). If the request for the inspection of art. 13-B n.º 3 is
shown to have been made within the n.º 7 period, the câmara is notified to send the report within 20 days and the
process is suspended until it arrives. -/
def processoSuspensoAteAuto (vistoriaRequeridaNoPrazo autoRecebido : Bool) : Bool := vistoriaRequeridaNoPrazo && !autoRecebido

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 2 (vigor 2019-02-13). The câmara sends the report within 20 days of being notified. -/
def autoEnviadoNoPrazo (notificacao envio : Date) : Bool :=
  decide (envio ≤ limiteUrgente notificacao 20)

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 3 (vigor 2019-02-13). After an injunction under c) to e) is decreed, the
penalty is 50 euros per day from that date (and may be deducted from the rents falling due). With n.º 4, the 50 %
increase of art. 13-B n.º 6 applies. -/
def sancaoDiariaAposInjuncao (elevada : Bool) : Cents := if elevada then 5000 + 5000 * 50 / 100 else 5000

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 3 (vigor 2019-02-13). The total penalty in a case of
c) to e): the 20 euro rate (art. 13-B) for the days before the decree and the 50 euro rate from the
decree. An injunction under a) or b) has no penalty. -/
def sancaoTotalComInjuncao (finalidade : FinalidadeIMA) (diasAntes diasDepois : Nat)
    (elevada : Bool) : Cents :=
  if agravaSancao finalidade then
    sancaoTotalIntimacao diasAntes elevada + diasDepois * sancaoDiariaAposInjuncao elevada
  else 0

/-- Source: Lei 6/2006 [decreto] art. 15-T n.º 5 (vigor 2019-02-13). The procedure of the IMA is the object of its own diploma. -/
def processoRegidoPorDiplomaProprio : Bool := true

/-- Every day after the decree costs more than before, and the increase of n.º 6 keeps the 3/2 ratio. -/
theorem sancao_apos_injuncao_maior (e : Bool) : sancaoDiariaIntimacao e < sancaoDiariaAposInjuncao e := by
  cases e <;> decide

/-- With the increase, the post-injunction daily penalty is 75 euros, 3/2 of 50. -/
theorem sancao_apos_injuncao_tres_meios : 2 * sancaoDiariaAposInjuncao true = 3 * sancaoDiariaAposInjuncao false := by decide

/-- For purposes c) to e) the same number of days costs more after the decree than before. -/
theorem decreto_encarece (f : FinalidadeIMA) (hf : agravaSancao f = true) (n : Nat) (e : Bool) (hn : 0 < n) :
    sancaoTotalComInjuncao f n 0 e < sancaoTotalComInjuncao f 0 n e := by
  unfold sancaoTotalComInjuncao sancaoTotalIntimacao
  simp only [hf, if_true]
  have := sancao_apos_injuncao_maior e
  have hn' : (0 : Int) < (n : Int) := by omega
  exact Int.mul_lt_mul_of_pos_left this hn' |> fun h => by simpa [Int.mul_comm] using h

/-! ## Art. 21 — impugnação do depósito -/

/-- Source: Lei 6/2006 [decreto] art. 21 n.º 1 (vigor 2015-01-18). The deposit must be challenged within 20 days from the
communication. -/
def impugnacaoDoDepositoNoPrazo (comunicacao impugnacao : Date) : Bool :=
  decide (impugnacao.toDays ≤ ccEndJuizo calendario comunicacao.toDays 20)

/-- Communicated on 1 July 2025: the 20th day is in the judicial holidays, and passes to 1
September. -/
example : impugnacaoDoDepositoNoPrazo ⟨2025, 7, 1⟩ ⟨2025, 9, 1⟩ = true ∧
    impugnacaoDoDepositoNoPrazo ⟨2025, 7, 1⟩ ⟨2025, 9, 2⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 21 n.º 3 (vigor 2015-01-18). The court rules on the subsistence of the deposit in the
despacho saneador unless the decision depends on evidence not yet produced. -/
def decideNoSaneador (dependeDeProvaPorProduzir : Bool) : Bool := !dependeDeProvaPorProduzir

/-! ## Art. 26 — regime of the transition -/

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 1 (vigor 2015-01-18). Housing contracts made under the RAU, and non-housing
contracts made under DL 257/95, pass to the NRAU. -/
def passaParaNRAU (habitacional celebradoNaVigenciaRAU celebradoNaVigenciaDL257 : Bool) : Bool :=
  if habitacional then celebradoNaVigenciaRAU else celebradoNaVigenciaDL257

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 3 (vigor 2015-01-18). A contract of limited duration not denounced renews for two
years (three if non-housing), or for a longer period if one was agreed; the result is in years. -/
def anosDeRenovacao (habitacional : Bool) (prazoSuperiorPrevisto : Option Nat) : Nat :=
  let base := if habitacional then 2 else 3
  match prazoSuperiorPrevisto with
  | some p => max base p
  | none => base

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 4 c) (vigor 2015-01-18). Article 1101 c) of the Código Civil does not apply if
the tenant is 65 or older or has a proven disability of 60 % or more. -/
def art1101cAplica (idadeAnos grauDeficiencia : Nat) : Bool := !(decide (65 ≤ idadeAnos) || decide (60 ≤ grauDeficiencia))

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 5 (vigor 2015-01-18). For housing, n.º 4 a) ceases after a transmission on death
to a child or stepchild occurring after the law entered into force. -/
def alineaAcessa (habitacional transmissaoParaFilhoOuEnteado : Bool) (morte vigorDaLei : Date) : Bool :=
  habitacional && transmissaoParaFilhoOuEnteado && decide (vigorDaLei.toDays < morte.toDays)

/-- Source: Lei 6/2006 [decreto] art. 26 n.º 7 (vigor 2015-01-18). The tenant's rights in the previous numbers may be invoked
by an authorised or ratified subtenant. -/
def subarrendatarioPodeInvocar (subarrendamentoAutorizadoOuRatificado : Bool) : Bool := subarrendamentoAutorizadoOuRatificado

/-- A renewal can never be shorter than the statutory minimum. -/
theorem renovacao_minimo (h : Bool) (p : Option Nat) : (if h then 2 else 3) ≤ anosDeRenovacao h p := by
  unfold anosDeRenovacao
  cases p <;> simp <;> omega

/-! ## Arts. 30 and 50 — landlord's initiative -/

/-- What the landlord's communication states. -/
structure ComunicacaoSenhorio where
  rendaTipoDuracao : Bool
  valorDoLocadoCIMI : Bool
  copiaCadernetaPredial : Bool
  prazoRespostaIndicado : Nat
  conteudoDaResposta : Bool
  circunstanciasEDocumentos : Bool
  consequenciasDaFalta : Bool

/-- Source: Lei 6/2006 [decreto] art. 30 (vigor 2015-01-18). The communication must state a) to g) (response time of 30 days),
under pain of ineffectiveness. -/
def comunicacaoEficazArt30 (c : ComunicacaoSenhorio) : Bool :=
  c.rendaTipoDuracao && c.valorDoLocadoCIMI && c.copiaCadernetaPredial && decide (c.prazoRespostaIndicado = 30) &&
    c.conteudoDaResposta && c.circunstanciasEDocumentos && c.consequenciasDaFalta

/-- Source: Lei 6/2006 [decreto] art. 50 (vigor 2015-01-18). The communication must indicate a) to g) (response time of 30 days);
unlike art. 30, the text does not say the communication is ineffective otherwise. -/
def conteudoObrigatorioArt50 (c : ComunicacaoSenhorio) : Bool := comunicacaoEficazArt30 c

/-- A communication with a response period other than 30 days is ineffective under art. 30. -/
theorem prazo_diferente_ineficaz (c : ComunicacaoSenhorio) (h : c.prazoRespostaIndicado ≠ 30) :
    comunicacaoEficazArt30 c = false := by
  simp [comunicacaoEficazArt30, h]

/-! ## Art. 32 — proof of the tenant's allegations -/

/-- Source: Lei 6/2006 [decreto] art. 32 n.º 1 (vigor 1900-01-01). The tenant relying on low income (art. 31 n.º 4 a)) attaches the
finance office document stating the household RABC. -/
def respostaComRABCRegular (juntaDocumento : Bool) (juntaComprovativoDePedido : Bool) : Bool :=
  juntaDocumento || juntaComprovativoDePedido

/-- Source: Lei 6/2006 [decreto] art. 32 n.º 2 (vigor 1900-01-01). A tenant without the document at the time of the response
attaches proof that it was requested and joins it within 15 days after getting it. -/
def juntadaDoDocumentoNoPrazo (obtencao juntada : Date) : Bool :=
  decide (juntada ≤ limiteCivil obtencao 15)

/-- Obtained on Friday, 7 February 2025: the two weeks end on Friday, the 21st. -/
example : juntadaDoDocumentoNoPrazo ⟨2025, 2, 7⟩ ⟨2025, 2, 21⟩ = true ∧
    juntadaDoDocumentoNoPrazo ⟨2025, 2, 7⟩ ⟨2025, 2, 22⟩ = false := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 32 n.º 3 (vigor 1900-01-01). The RABC refers to the calendar year before that of the
communication. -/
def anoDoRABC (anoDaComunicacao : Nat) : Nat := anoDaComunicacao - 1

/-- Source: Lei 6/2006 [decreto] art. 32 n.º 4 (vigor 1900-01-01). A tenant invoking age (65) or disability must attach the
proof, otherwise cannot rely on those circumstances. -/
def podePrevalecerseDeIdadeOuDeficiencia (juntouDocumentoComprovativo : Bool) : Bool := juntouDocumentoComprovativo

/-! ## Art. 34 — denúncia by the tenant -/

/-- Source: Lei 6/2006 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The denúncia takes effect two months after the landlord
receives the reply of art. 31 n.º 3 d). -/
def efeitoDaDenuncia (rececaoPeloSenhorio : Date) : Date := addMonths rececaoPeloSenhorio 2

/-- Source: Lei 6/2006 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The tenant then vacates and delivers within 30 days (counted
from the date the denúncia takes effect). -/
def limiteDeEntregaDoLocado (rececaoPeloSenhorio : Date) : Date :=
  limiteCivil (efeitoDaDenuncia rececaoPeloSenhorio) 30

/-- Received on 28 January 2025, the denúncia takes effect on 28 March. The 30th day after it is
Sunday, 27 April. -/
example : limiteDeEntregaDoLocado ⟨2025, 1, 28⟩ = ⟨2025, 4, 28⟩ := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 34 n.º 2 (vigor 1900-01-01). There is no update of the rent in this case. -/
def rendaAposDenuncia (rendaAtual : Cents) : Cents := rendaAtual

/-- A denúncia received on 31 December takes effect on the last day of February, not on a non-existent 31 February. -/
theorem efeito_da_denuncia_fim_de_mes :
    efeitoDaDenuncia ⟨2024, 12, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 36 — tenants aged 65 or more, or disabled -/

/-- The personal condition tested by arts. 13-B n.º 6, 26 n.º 4 c), 36 and 57 n.º 5. -/
structure CondicaoPessoal where
  idadeAnos : Nat
  grauDeficiencia : Nat

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 1 a) (vigor 2023-10-07). Age of 65 or more, or a proven degree of disability of
60 % or more ("igual ou superior"; the title of the article says "superior a 60 %"). -/
def cumpreCondicaoDoArt36 (c : CondicaoPessoal) : Bool := decide (65 ≤ c.idadeAnos) || decide (60 ≤ c.grauDeficiencia)

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 1 (vigor 2023-10-07). The contract does not pass to the NRAU, as to the rent, if
the tenant invokes and proves a) that he is 65 or more or has a disability of 60 % or more; or b) that a spouse, unido de
facto or first-degree relative in the direct line, in one of those conditions, has lived in the premises for more than
five years (`mesesDeResidencia > 60`), the household RABC being below 5 RMNA (read as qualifying alínea b) only). -/
def arrendamentoNaoTransita (invocouEComprovou : Bool) (arrendatario : CondicaoPessoal) (coabitanteQualificado : Bool)
    (coabitante : CondicaoPessoal) (mesesDeResidencia : Nat) (rabc rmna : Cents) : Bool :=
  invocouEComprovou &&
    (cumpreCondicaoDoArt36 arrendatario ||
      (coabitanteQualificado && decide (60 < mesesDeResidencia) && cumpreCondicaoDoArt36 coabitante &&
        decide (rabc < 5 * rmna)))

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 2 (vigor 2023-10-07). Day on which a new rent is due: the 1st day of the 2nd month
following the month of the date given (the receipt by the landlord of the response, or the end of the period for it). -/
def primeiroDiaDoSegundoMesSeguinte (d : Date) : Date :=
  let total := d.y * 12 + (d.m - 1) + 2
  ⟨total / 12, total % 12 + 1, 1⟩

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 2 (vigor 2023-10-07). If the tenant accepts the rent proposed by the landlord, the
new rent is due on the 1st day of the 2nd month following receipt of the response by the landlord. -/
def vencimentoRendaAceiteDoSenhorio (rececaoDaResposta : Date) : Date := primeiroDiaDoSegundoMesSeguinte rececaoDaResposta

/-- Answer of the landlord to the rent proposed by the tenant (n.º 3). -/
inductive RespostaDoSenhorio
  | aceita | naoAceita
  deriving DecidableEq, Repr

/-- What happens to the rent after the tenant proposes a new value. -/
inductive DestinoDaRenda
  | rendaDoArrendatarioDevidaDesde (data : Date)
  /-- The landlord has not replied, and the 30 days have not ended. -/
  | aguardaResposta
  | atualizacaoNosTermosDoArt24
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 3 (vigor 2023-10-07). The last day for the landlord to
say whether he accepts the rent proposed by the tenant: 30 days from receipt of the tenant's
response. -/
def limiteRespostaDoSenhorio (rececaoDaResposta : Date) : Date := limiteCivil rececaoDaResposta 30

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 3 (vigor 2023-10-07). The reply of the landlord, if it
was given by the last day and is already known on the day `hoje`. -/
def respostaDoSenhorioNoPrazo (rececaoDaResposta hoje : Date)
    (resposta : Option (RespostaDoSenhorio × Date)) : Option RespostaDoSenhorio :=
  match resposta with
  | some (r, d) =>
    if d ≤ limiteRespostaDoSenhorio rececaoDaResposta ∧ d ≤ hoje then some r else none
  | none => none

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 4 a 6 (vigor 2023-10-07). With acceptance, or silence
until the end of the 30 days, the new rent is due on the 1st day of the 2nd month after the receipt
of the response or after that end, respectively. With a refusal, the update follows art. 24. A reply
after the 30 days is treated as no reply. -/
def destinoDaRendaAposContraproposta (rececaoDaResposta hoje : Date)
    (resposta : Option (RespostaDoSenhorio × Date)) : DestinoDaRenda :=
  match respostaDoSenhorioNoPrazo rececaoDaResposta hoje resposta with
  | some .aceita =>
    .rendaDoArrendatarioDevidaDesde (primeiroDiaDoSegundoMesSeguinte rececaoDaResposta)
  | some .naoAceita => .atualizacaoNosTermosDoArt24
  | none =>
    if limiteRespostaDoSenhorio rececaoDaResposta < hoje then
      .rendaDoArrendatarioDevidaDesde
        (primeiroDiaDoSegundoMesSeguinte (limiteRespostaDoSenhorio rececaoDaResposta))
    else .aguardaResposta

/-- Counter-proposal received on 1 August 2025: the 30th day is Sunday, 31 August, and the silence
of the landlord only counts after 1 September. The new rent is due from 1 November. -/
example : destinoDaRendaAposContraproposta ⟨2025, 8, 1⟩ ⟨2025, 9, 1⟩ none = .aguardaResposta ∧
    destinoDaRendaAposContraproposta ⟨2025, 8, 1⟩ ⟨2025, 9, 2⟩ none =
      .rendaDoArrendatarioDevidaDesde ⟨2025, 11, 1⟩ := by decide +kernel

/-- Source: Lei 6/2006 [decreto] art. 36 n.º 10 (vigor 2023-10-07). Tenant whose contract passed to the NRAU without exercising
the n.º 1 right: if he has lived in the premises for more than 15 years (`mesesDeResidencia > 180`), shown by a certificate
of the junta de freguesia, and at the date of the transition was 65 or more or had a disability of 60 % or more, the
landlord can oppose the renewal only on the ground of art. 1101 b) of the Código Civil. -/
def senhorioSoPodeOporSeArt1101b (transitouSemExercerN1 : Bool) (mesesDeResidencia : Nat) (atestadoDaJunta : Bool)
    (naTransicao : CondicaoPessoal) : Bool :=
  transitouSemExercerN1 && decide (180 < mesesDeResidencia) && atestadoDaJunta && cumpreCondicaoDoArt36 naTransicao

/-- The 1st day of the 2nd month is always on day 1 and exactly two calendar months after the month of the given date. -/
theorem segundo_mes_seguinte (d : Date) :
    (primeiroDiaDoSegundoMesSeguinte d).d = 1 ∧
    (primeiroDiaDoSegundoMesSeguinte d).y * 12 + ((primeiroDiaDoSegundoMesSeguinte d).m - 1) = d.y * 12 + (d.m - 1) + 2 := by
  unfold primeiroDiaDoSegundoMesSeguinte
  simp only
  constructor
  · trivial
  · omega

/-- A refusal communicated after the 30 days has the effect of silence: the tenant's rent is due. -/
theorem recusa_tardia_vale_silencio (r d hoje : Date) (h : ¬ d ≤ limiteRespostaDoSenhorio r) :
    destinoDaRendaAposContraproposta r hoje (some (.naoAceita, d)) =
      destinoDaRendaAposContraproposta r hoje none := by
  simp [destinoDaRendaAposContraproposta, respostaDoSenhorioNoPrazo, h]

/-- A refusal within the 30 days sends the rent to the update of art. 24. -/
theorem recusa_no_prazo_vai_para_art24 (r d hoje : Date) (h : d ≤ limiteRespostaDoSenhorio r)
    (hh : d ≤ hoje) :
    destinoDaRendaAposContraproposta r hoje (some (.naoAceita, d)) =
      .atualizacaoNosTermosDoArt24 := by
  simp [destinoDaRendaAposContraproposta, respostaDoSenhorioNoPrazo, h, hh]

/-! ## Art. 57 — death of the tenant (housing) -/

/-- Relationship of a survivor to the primitive tenant, as far as art. 57 n.º 1 is concerned. -/
inductive Parentesco
  | conjuge | unidoDeFacto | ascendente1 | filhoOuEnteado
  deriving DecidableEq, Repr

/-- A person who survives the primitive tenant. Durations are in months, a month begun counting as
one; ages are in completed months. -/
structure Sobrevivente where
  parentesco : Parentesco
  idadeMeses : Nat
  /-- Lives in the premises (alínea a)). -/
  resideNoLocado : Bool
  /-- Months of residence in the premises (alínea b)). -/
  residenciaNoLocadoMeses : Nat
  /-- Months of living together with the tenant (alíneas c) to f)). -/
  convivenciaMeses : Nat
  /-- Months of união de facto with the tenant (alínea b)). -/
  uniaoDeFactoMeses : Nat
  grauDeficiencia : Nat
  /-- Attends the 11th or 12th year, or post-secondary or higher education. -/
  frequentaEnsino : Bool
  /-- At the date of death owns or rents another house in the area of art. 57 n.º 3. -/
  outraCasaNaArea : Bool

/-- The alíneas of art. 57 n.º 1, in the order of n.º 2. -/
inductive Alinea
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Position of an alínea in the order of succession of n.º 2. -/
def Alinea.ordem : Alinea → Nat
  | .a => 0 | .b => 1 | .c => 2 | .d => 3 | .e => 4 | .f => 5

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 a) (vigor 2019-02-13). Spouse resident in the premises. -/
def cumpreAlineaA (s : Sobrevivente) : Bool := s.parentesco == .conjuge && s.resideNoLocado

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 b) (vigor 2019-02-13). Person in união de facto for more than two years, resident
in the premises for more than one year. -/
def cumpreAlineaB (s : Sobrevivente) : Bool :=
  s.parentesco == .unidoDeFacto && decide (24 < s.uniaoDeFactoMeses) && decide (12 < s.residenciaNoLocadoMeses)

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 c) (vigor 2019-02-13). First-degree ascendant who lived with the tenant for more
than one year. -/
def cumpreAlineaC (s : Sobrevivente) : Bool := s.parentesco == .ascendente1 && decide (12 < s.convivenciaMeses)

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 d) (vigor 2019-02-13). Child or stepchild under one year of age, or who lived
with the tenant for more than one year and is a minor (`maioridadeAnos` is an input) or, being under 26, attends the 11th or
12th year or post-secondary or higher education. -/
def cumpreAlineaD (maioridadeAnos : Nat) (s : Sobrevivente) : Bool :=
  s.parentesco == .filhoOuEnteado &&
    (decide (s.idadeMeses < 12) ||
      (decide (12 < s.convivenciaMeses) &&
        (decide (s.idadeMeses < 12 * maioridadeAnos) || (decide (s.idadeMeses < 12 * 26) && s.frequentaEnsino))))

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 e) (vigor 2019-02-13). Child or stepchild who lived with the tenant for more than
one year and has a proven degree of disability above 60 % ("superior"). -/
def cumpreAlineaE (s : Sobrevivente) : Bool :=
  s.parentesco == .filhoOuEnteado && decide (12 < s.convivenciaMeses) && decide (60 < s.grauDeficiencia)

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 1 f) (vigor 2019-02-13). Child or stepchild who lived with the tenant for more than
five years, aged 65 or more, the household RABC being below 5 RMNA. -/
def cumpreAlineaF (rabc rmna : Cents) (s : Sobrevivente) : Bool :=
  s.parentesco == .filhoOuEnteado && decide (60 < s.convivenciaMeses) && decide (65 * 12 ≤ s.idadeMeses) &&
    decide (rabc < 5 * rmna)

/-- The alíneas of n.º 1 that a survivor fulfils, in the order of n.º 2. -/
def alineasQueCumpre (maioridadeAnos : Nat) (rabc rmna : Cents) (s : Sobrevivente) : List Alinea :=
  ([(Alinea.a, cumpreAlineaA s), (.b, cumpreAlineaB s), (.c, cumpreAlineaC s), (.d, cumpreAlineaD maioridadeAnos s),
    (.e, cumpreAlineaE s), (.f, cumpreAlineaF rabc rmna s)].filter (·.2)).map (·.1)

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 3 (vigor 2019-02-13). The right to the transmission does not exist if, at the date of
death, the holder has another house, own or rented, in the area of the concelhos of Lisboa or Porto and neighbours or, for the
rest of the country, in the concelho; otherwise the alínea under which the survivor qualifies (the first in the order of
n.º 1) is returned. -/
def alineaDoDireito (maioridadeAnos : Nat) (rabc rmna : Cents) (s : Sobrevivente) : Option Alinea :=
  if s.outraCasaNaArea then none else (alineasQueCumpre maioridadeAnos rabc rmna s).head?

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 2 (vigor 2019-02-13). Of two candidates the one in the earlier alínea prefers; in the
same alínea the older one (read as the tie-break "em igualdade de condições"). -/
def preferido (x y : Sobrevivente × Alinea) : Sobrevivente × Alinea :=
  if x.2.ordem < y.2.ordem then x
  else if y.2.ordem < x.2.ordem then y
  else if x.1.idadeMeses < y.1.idadeMeses then y else x

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 2 (vigor 2019-02-13). The survivor to whom the position of tenant is transmitted:
the preferred one among those with the right (n.º 1 and 3), or none (the lease lapses). -/
def sucessor (maioridadeAnos : Nat) (rabc rmna : Cents) (ss : List Sobrevivente) : Option (Sobrevivente × Alinea) :=
  (ss.filterMap fun s => (alineaDoDireito maioridadeAnos rabc rmna s).map fun a => (s, a)).foldl
    (fun acc x => match acc with | none => some x | some y => some (preferido y x)) none

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 4 (vigor 2019-02-13). When more than one ascendant survives, there is transmission on
death among them. -/
def transmissaoEntreAscendentes (ascendentesSobrevivos : Nat) : Bool := decide (1 < ascendentesSobrevivos)

/-- Regime of the contract after the transmission (n.º 5 and 6). -/
inductive RegimeAposTransmissao
  | semMudanca
  /-- Submitted to the NRAU at once, for a fixed term of the given number of years (absent agreement). -/
  | nrauDeImediatoPrazoCerto (anos : Nat)
  /-- Submitted to the NRAU when the child reaches the given age in years, for a fixed term of 2 years (absent agreement). -/
  | nrauQuandoFilhoFizerIdade (anos : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 57 n.º 5 e 6 (vigor 2019-02-13). A transmission to an ascendant under 65 at the death
submits the contract to the NRAU, for 2 years absent agreement; a transmission to a child under alínea d), except where
alínea e) also applies, submits it when the child reaches majority or, if attending the 11th or 12th year or post-secondary
or higher education, 26 years of age. -/
def regimeAposTransmissao (maioridadeAnos : Nat) (s : Sobrevivente) (a : Alinea) : RegimeAposTransmissao :=
  if a = Alinea.c && decide (s.idadeMeses < 12 * 65) then .nrauDeImediatoPrazoCerto 2
  else if a = Alinea.d && !cumpreAlineaE s then .nrauQuandoFilhoFizerIdade (if s.frequentaEnsino then 26 else maioridadeAnos)
  else .semMudanca

/-- Whoever has another house in the area has no right, whatever else is true (n.º 3). -/
theorem outra_casa_exclui (m : Nat) (rabc rmna : Cents) (s : Sobrevivente) (h : s.outraCasaNaArea = true) :
    alineaDoDireito m rabc rmna s = none := by
  simp [alineaDoDireito, h]

/-- With a resident spouse (alínea a)) and a child under one year old (alínea d)) surviving, the spouse succeeds. -/
theorem conjuge_prefere_a_filho :
    let conj : Sobrevivente := ⟨.conjuge, 50 * 12, true, 0, 0, 0, 0, false, false⟩
    let filho : Sobrevivente := ⟨.filhoOuEnteado, 6, false, 0, 0, 0, 0, false, false⟩
    (sucessor 18 0 0 [filho, conj]).map (·.2) = some Alinea.a := by decide

/-- A child who is a minor and also disabled (above 60 %) is placed in alínea d) by the order of n.º 2, but art. 57 n.º 6
excludes him from the submission to the NRAU on majority: the contract continues. -/
theorem filho_deficiente_menor_nao_passa_ao_nrau :
    let filho : Sobrevivente := ⟨.filhoOuEnteado, 10 * 12, false, 0, 24, 0, 70, false, false⟩
    alineaDoDireito 18 0 0 filho = some Alinea.d ∧ regimeAposTransmissao 18 filho Alinea.d = .semMudanca := by decide

/-- The same child without the disability is submitted to the NRAU at 18. -/
theorem filho_menor_passa_ao_nrau_na_maioridade :
    let filho : Sobrevivente := ⟨.filhoOuEnteado, 10 * 12, false, 0, 24, 0, 0, false, false⟩
    regimeAposTransmissao 18 filho Alinea.d = .nrauQuandoFilhoFizerIdade 18 := by decide

/-- A degree of disability of exactly 60 % qualifies a tenant under art. 36 n.º 1 a) ("igual ou superior") but a child under
art. 57 n.º 1 e) ("superior a 60 %") only above 60 %. -/
theorem grau60_art36_mas_nao_art57e :
    cumpreCondicaoDoArt36 ⟨0, 60⟩ = true ∧
    cumpreAlineaE ⟨.filhoOuEnteado, 30 * 12, false, 0, 24, 0, 60, false, false⟩ = false ∧
    cumpreAlineaE ⟨.filhoOuEnteado, 30 * 12, false, 0, 24, 0, 61, false, false⟩ = true := by decide

end Law.Acts.Lei_6_2006.P001
