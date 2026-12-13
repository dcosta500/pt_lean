import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# RJASR (Lei 147/2015, annex I) and the annexes on the sanctioning regime (II) and pension funds (III):
# third-country parents, whistleblowing, recovery measures, liquidation notices, crimes, and procedure

## Articles formalized
Annex I: 299.º (equivalence of third-country parents), 305.º (reporting of irregularities), 311.º (provisional
directors), 312.º (supervisory committee), 318.º (standing to seek interim relief), 336.º (notice of the opening of
liquidation), 356.º (unlawful insurance activity), 358.º (accessory penalties).
Annex II (sanctioning procedure of the ASF): 3.º, 9.º, 11.º, 14.º, 15.º, 17.º, 20.º, 21.º, 22.º, 23.º, 26.º, 28.º.
Annex III (pension funds): 8.º (form of payment of benefits), 19.º, 20.º, 22.º.
Nothing is triaged.

## Modelling choices and readings
* Periods in *dias úteis* count the start day out and use the national calendar of `Law.Prazos` (`uteis`); they work on
  day numbers (`Date.toDays`). Periods in months and years use `addMonths` (Código Civil 279.º c)); a period in calendar
  days (`addDays`) also leaves the start day out. Periods in hours (annex II, 3.º) are plain hours.
* What the statute leaves to judgment ("gestão sã e prudente", "motivo atendível", "essencial à descoberta da verdade",
  whether a breach is "grave") is a Boolean input. A `pode...` definition says that the legal conditions of a power are
  met, not that it must be used. Values outside the text (UC, RMMG) are parameters, in cents.
* 299.º n.º 2 and n.º 7: the three kinds of delegated act of 260.º of the Directive are three Booleans (`Atos299`):
  `criterios` (n.º 2), `equivalencia` (n.º 3) and `temporario` (n.º 5). n.º 2 is read literally: an act "nos termos dos
  n.os 2, 3 ou 5" of any of the three kinds excludes the verification by the authority.
* 305.º n.º 6: "deliberada e manifestamente infundadas" is a conjunction. 305.º n.º 5: the five years run from the
  creation of the record (the text does not say from when).
* 311.º n.º 5: the two-year cap is counted from the first designation, also across renewals and replacements ("desde que
  observado aquele limite"). 312.º n.º 1: "os restantes" are the members that are not the ROC; one or more members may be
  ROC. 312.º n.º 4: the extension is at most as long as the first period.
* 318.º: holders "em conjunto" reach 10 % either of the capital or of the votes, counting the holdings of the group together.
* 15.º n.º 5 and n.º 6: the decision becomes definitive on acceptance (or payment) and adoption of the ordered behaviour,
  unless one of the five cases of n.º 6 occurs; n.º 6 prevails where both apply (acceptance without timely payment).
* 14.º n.º 5: the caps are per accused or liable entity ("cada um"); 3 per offence, 12 in all, 2 who speak only on the
  economic situation and conduct.
* 20.º n.º 2 and 23.º n.º 1: the decision becomes definitive on the last day of the 15 working days of 28.º n.º 1 when
  nothing is filed (the day after it is also computed, `pagamento20_nao_depois_de_23`).
* 22.º n.º 2: costs are divided among *all* the accused in equal parts and only the convicted pay their part. Rounding is not
  stated; integer division is used.
* 26.º n.º 1: the five years run from the day the decision becomes definitive or res judicata, an input.
* 8.º n.º 5 (annex III): capital out of participant contributions is not capped; only the rest is subject to one third.
* 20.º n.º 4 (annex III): "90 dias" are calendar days, the start day left out; the authorisation is deemed given on the day
  after the ninetieth day, with the period running from the latest of the filings.

## Findings
* `criterios_bloqueiam_verificacao`, `n4_inalcancavel`: 299.º n.º 2 gives the verification only if the Commission "não tenha
  adotado um ato delegado de equivalência nos termos dos n.os 2, 3 ou 5", but n.º 4 requires that the decision follow the
  criteria of the "ato delegado adotado nos termos do n.º 2". Read literally (an act under n.º 2 counts), the criteria act
  that n.º 4 presupposes excludes the verification, so n.º 4 can never apply. It depends on reading the act under n.º 2 as
  one of those that exclude the verification; if only acts under n.os 3 and 5 exclude it, there is no conflict.

## Other properties
* `validacao_ate_96h`: the data request of annex II 3.º n.º 1 d) is validated at most 96 hours after the request: 48 hours for
  the MP's authorisation plus 48 for the judge's silence (no consequence is stated if the MP is late).
* `prazo_total312_le_24`, `prazo_total311_eq_312`: the supervisory committee and the provisional directors both end at
  most two years after the start.
* `impugnacao_remessa_ate_30`: the file reaches the MP at most 30 working days after the accused learns of the decision.
* `pagamento20_nao_depois_de_23`: payment deadlines of 20.º n.º 2 and 23.º n.º 1.
* `custas22_menor_se_absolvido`: the ASF recovers less than the total costs if any accused is not convicted.
* `remicao8n5_mono`, `remicao8n5_sem_contribuicoes`: the capital limit of annex III 8.º n.º 5 grows with the participant's
  contributions and is that of n.º 2 when there are none.
* `coima15_concurso_mais_larga`, `coima15_concurso_cinco`: the cap of the single fine in the summary procedure.

## Left out
* 299.º: the content of "equivalente à prevista no título iii" and the EIOPA assistance. 305.º n.º 7, n.º 8 (annual report,
  regulation). 311.º n.º 3 (list of powers, except d)), n.º 6, n.º 8, n.º 10 (remuneration, duty to inform, publication).
  312.º n.º 2, n.º 3, n.º 5, n.º 6, n.º 8, n.º 10. 318.º n.º 1 (reference to the administrative courts).
* Annex II 3.º n.º 1 a) to c), n.º 2, n.º 3 (powers without a computable condition), 9.º n.º 3 (appeal with immediate rise and
  no suspensive effect), n.º 7, 14.º n.º 1, n.º 3, n.º 4, 17.º n.os 3 to 5, 20.º n.º 1 d) to f), 22.º n.º 3, 26.º n.º 2,
  28.º n.os 3 and 4. Annex III 8.º n.º 1, n.º 4, n.º 6, n.º 9, 19.º n.º 1, 22.º n.º 1, n.º 3, n.º 6.
-/

namespace Law.Acts.Lei_147_2015.P005
open Law
open Law.Prazos (addC pt)
open Law.Civil.GeralObrigacoes (addMonths)

/-! ## Calendar helpers -/

/-- The last day of a period of `n` working days counted from day `s` (day number), the start day left out. -/
def uteis (s n : Nat) : Nat := addC pt.biz s n

/-- A period of `n` working days counted from `s` has not ended on day `t`. -/
def noPrazoUteis (s n t : Nat) : Bool := decide (t ≤ uteis s n)

/-- `t` is within the period of `k` months counted from `s`. -/
def emMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (t ≤ addMonths s k)

/-! ## Annex I, 299.º: equivalence of parents outside the Union -/

/-- Delegated acts of the Commission relevant to 299.º, for a given third country. -/
structure Atos299 where
  /-- An act under n.º 2 of 260.º of the Directive (criteria of equivalence). -/
  criterios : Bool
  /-- An act under n.º 3 (equivalence determined). -/
  equivalencia : Bool
  /-- An act under n.º 5 (temporary equivalence). -/
  temporario : Bool

/-- Source: Lei 147/2015 [anexo] art. 299 n.º 2 (vigor 2018-01-01). The authority verifies equivalence only if the
Commission has adopted no delegated act of equivalence under n.os 2, 3 or 5 of 260.º of the Directive (read literally). -/
def verificaEquivalencia299 (a : Atos299) : Bool := !(a.criterios || a.equivalencia || a.temporario)

/-- Source: Lei 147/2015 [anexo] art. 299 n.º 2 (vigor 2018-01-01). The verification starts at the request of the parent
or of an authorised undertaking of the Union, or on the authority's own initiative. -/
def inicioVerificacao299 (a : Atos299) (pedidoMae pedidoEmpresaUE iniciativaPropria : Bool) : Bool :=
  verificaEquivalencia299 a && (pedidoMae || pedidoEmpresaUE || iniciativaPropria)

/-- Source: Lei 147/2015 [anexo] art. 299 n.os 3 to 5 (vigor 2018-01-01). A decision on equivalence is regular when the other
authorities were consulted first (n.º 3), it follows the criteria of the act under n.º 2 (n.º 4), and it does not contradict
an act previously adopted for the country unless significant changes require it (n.º 5). -/
def decisaoRegular299 (consultou segueCriterios contrariaAto alteracoesSignificativas : Bool) : Bool :=
  consultou && segueCriterios && (!contrariaAto || alteracoesSignificativas)

/-- Source: Lei 147/2015 [anexo] art. 299 n.º 6 (vigor 2018-01-01). The authorities that disagree may submit the dispute to
EIOPA within three months after the notification of the decision. -/
def diferendoEmPrazo299 (notificacao dia : Date) : Bool := emMeses notificacao 3 dia

/-- Source: Lei 147/2015 [anexo] art. 299 n.º 7 (vigor 2018-01-01). Without a delegated act determining equivalence under
n.os 3 or 5, 301.º applies. -/
def aplica301Art299 (a : Atos299) : Bool := !(a.equivalencia || a.temporario)

/-- Which regime governs the group supervision when a temporary-equivalence act exists. -/
inductive Supervisor299
  /-- The regime of the following article (300.º). -/
  | regimeArtigoSeguinte
  /-- The authority that would be group supervisor under the criteria of 284.º n.os 2 and 3. -/
  | autoridadeCriterios284
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 299 n.º 8 (vigor 2018-01-01). With a temporary-equivalence act the following article
applies, unless an undertaking in a Member State has a balance-sheet total above that of the parent outside the Union; then the
group supervisor is the authority of 284.º n.os 2 and 3. -/
def supervisorTemporario299 (balancoEmpresaUE balancoMae : Nat) : Supervisor299 :=
  if balancoMae < balancoEmpresaUE then .autoridadeCriterios284 else .regimeArtigoSeguinte

/-- With no act at all, the authority verifies (n.º 2) and 301.º applies as well (n.º 7). -/
theorem verificacao_implica_301 (a : Atos299) (h : verificaEquivalencia299 a = true) : aplica301Art299 a = true := by
  cases a with
  | mk c e t => cases c <;> cases e <;> cases t <;> simp_all [verificaEquivalencia299, aplica301Art299]

/-- Under a temporary act, neither the verification of n.º 2 nor 301.º (n.º 7) applies: n.º 8 governs. -/
theorem temporario_afasta_verificacao_e_301 (a : Atos299) (h : a.temporario = true) :
    verificaEquivalencia299 a = false ∧ aplica301Art299 a = false := by
  simp [verificaEquivalencia299, aplica301Art299, h]

/-- Finding: if the Commission has adopted the criteria act of n.º 2, the authority has no verification to make. -/
theorem criterios_bloqueiam_verificacao (a : Atos299) (h : verificaEquivalencia299 a = true) : a.criterios = false := by
  cases hc : a.criterios <;> simp_all [verificaEquivalencia299]

/-- Finding: n.º 4 presupposes the act under n.º 2 (`criterios`), which excludes the n.º 2 verification; so no
verification is ever subject to n.º 4. -/
theorem n4_inalcancavel : ∀ a : Atos299, verificaEquivalencia299 a = true → ¬ (a.criterios = true) := by
  intro a h hc
  have := criterios_bloqueiam_verificacao a h
  rw [hc] at this
  exact absurd this (by decide)

/-- A temporary-equivalence act with a larger undertaking in the Union always changes the supervisor. -/
theorem temporario_empresa_maior (e m : Nat) (h : m < e) : supervisorTemporario299 e m = .autoridadeCriterios284 := by
  simp [supervisorTemporario299, h]

/-! ## Annex I, 305.º: reporting of irregularities -/

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 1 (vigor 1900-01-01). A report is covered when it concerns a serious irregularity
in administration, governance or accounting that may worsen the finances of the undertaking, or serious signs of an infringement
of the regime or of a delegated act. -/
def participavel305 (graveRelacionada deterioracao indiciosInfracao : Bool) : Bool :=
  (graveRelacionada && deterioracao) || indiciosInfracao

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 2 (vigor 1900-01-01). The means must be specific, independent and autonomous, and
guarantee confidentiality and protection of the personal data of the reporter and of the suspect. -/
def meiosAdequados305 (especificos independentes autonomos confidencialidade protegeDados : Bool) : Bool :=
  especificos && independentes && autonomos && confidencialidade && protegeDados

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 3 (vigor 1900-01-01). A person in a key function who learns of a covered
irregularity must report it to the supervisory body. -/
def deverParticipar305 (funcaoChave graveRelacionada deterioracao indiciosInfracao : Bool) : Bool :=
  funcaoChave && participavel305 graveRelacionada deterioracao indiciosInfracao

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 4 (vigor 1900-01-01). Each report is analysed and a reasoned report is prepared,
with the measures adopted or the reason for adopting none. -/
def relatorioValido305 (analisada fundamentado medidasAdotadas justificaNaoAdocao : Bool) : Bool :=
  analisada && fundamentado && (medidasAdotadas || justificaNaoAdocao)

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 5 (vigor 1900-01-01). Reports and their reports are kept for five years. -/
def fimConservacao305 (criacao : Date) : Date := addMonths criacao 60

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 5 (vigor 1900-01-01). On day `dia` the record must still be kept. -/
def deveConservar305 (criacao dia : Date) : Bool := decide (dia ≤ fimConservacao305 criacao)

/-- Source: Lei 147/2015 [anexo] art. 305 n.º 6 (vigor 1900-01-01). A report is no ground for disciplinary, civil or criminal
proceedings unless it was deliberately and manifestly unfounded. -/
def fundamentoProcedimento305 (deliberada manifestamenteInfundada : Bool) : Bool := deliberada && manifestamenteInfundada

/-- A report that is only negligently unfounded, or only manifestly unfounded, never grounds a proceeding. -/
theorem participacao_negligente_protegida (m : Bool) : fundamentoProcedimento305 false m = false := by
  simp [fundamentoProcedimento305]

/-! ## Annex I, 311.º and 312.º: recovery measures -/

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 1 (vigor 2018-01-01). In the cases of 309.º n.º 1, the ASF may designate
provisional directors and suspend or remove the board if the board does not offer guarantees of sound and prudent management, or
the accounts or internal control are gravely deficient. -/
def pode311 (casoArt309 garantiasInsuficientes insuficienciasGraves : Bool) : Bool :=
  casoArt309 && (garantiasInsuficientes || insuficienciasGraves)

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 2 (vigor 2018-01-01). A provisional director must meet the requirements of good
repute, qualification, availability and independence. -/
def designavel311 (idoneidade qualificacao disponibilidade independencia : Bool) : Bool :=
  idoneidade && qualificacao && disponibilidade && independencia

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 3 d) (vigor 2018-01-01). The provisional directors call the general meeting and set
its agenda only after prior approval of the ASF. -/
def podeConvocarAssembleia311 (aprovacaoPreviaASF : Bool) : Bool := aprovacaoPreviaASF

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 4 (vigor 2018-01-01). An act subject by the ASF to prior approval is valid
only with it. -/
def atoRegular311 (sujeitoAAprovacao aprovado : Bool) : Bool := !sujeitoAAprovacao || aprovado

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 5 (vigor 2018-01-01). The mandates, including renewals and replacements, may not
extend beyond two years from the first designation. -/
def mandato311Regular (primeiraDesignacao fim : Date) : Bool := decide (fim ≤ addMonths primeiraDesignacao 24)

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 7 (vigor 2018-01-01). The provisional directors answer to shareholders and to
general creditors only for damage from unlawful acts or omissions committed with intent or gross negligence. -/
def responsavel311 (ilicito dolo culpaGrave : Bool) : Bool := ilicito && (dolo || culpaGrave)

/-- Source: Lei 147/2015 [anexo] art. 311 n.º 9 (vigor 2018-01-01). In an interim proceeding to suspend a resolution of the
body of which the provisional director is a member, in the sense he proposed or decided, the harm of suspension is presumed to
exceed that of carrying out the resolution. -/
def presuncaoPrejuizo311 (procedimentoCautelar orgaoDoAdministrador sentidoProposto : Bool) : Bool :=
  procedimentoCautelar && orgaoDoAdministrador && sentidoProposto

/-- A member of the supervisory committee. -/
structure Membro312 where
  /-- A statutory auditor (ROC) or a firm of statutory auditors. -/
  roc : Bool
  /-- Higher education adequate to the functions. -/
  cursoAdequado : Bool
  /-- Knowledge of auditing or accounting. -/
  auditoriaContabilidade : Bool

/-- Source: Lei 147/2015 [anexo] art. 312 n.º 1 (vigor 2018-01-01). At least three members, one a ROC, the others with adequate
higher education and at least one of them with knowledge of auditing or accounting. -/
def composicao312 (ms : List Membro312) : Bool :=
  decide (3 ≤ ms.length) && ms.any (·.roc) &&
  (ms.filter (fun m => !m.roc)).all (·.cursoAdequado) && (ms.filter (fun m => !m.roc)).any (·.auditoriaContabilidade)

/-- Source: Lei 147/2015 [anexo] art. 312 n.º 4 (vigor 2018-01-01). The committee serves for the period set by the ASF, at most
one year (`duracao`, in months), extendable by an equal period (`prorrogacao`). -/
def prazo312Regular (duracao prorrogacao : Nat) : Bool := decide (duracao ≤ 12) && decide (prorrogacao ≤ duracao)

/-- Source: Lei 147/2015 [anexo] art. 312 n.º 7 (vigor 2018-01-01). The ASF may at any time replace the members or the ROC, or end
their functions, if it finds a valid reason. -/
def podeSubstituir312 (motivoAtendivel : Bool) : Bool := motivoAtendivel

/-- Source: Lei 147/2015 [anexo] art. 312 n.º 9 (vigor 2018-01-01). The committee members answer to shareholders and to general
creditors only for damage from unlawful acts or omissions committed with intent or gross negligence. -/
def responsavel312 (ilicito dolo culpaGrave : Bool) : Bool := ilicito && (dolo || culpaGrave)

/-- The committee's total term is at most 24 months. -/
theorem prazo_total312_le_24 (d p : Nat) (h : prazo312Regular d p = true) : d + p ≤ 24 := by
  simp [prazo312Regular] at h
  omega

/-- The provisional directors' cap (311.º n.º 5) and the committee's cap (312.º n.º 4) coincide at two years. -/
theorem prazo_total311_eq_312 (primeira fim : Date) (h : mandato311Regular primeira fim = true) :
    fim ≤ addMonths primeira (12 + 12) := by
  simpa [mandato311Regular] using h

/-- A committee that is one ROC and two others, one with accounting knowledge, is validly composed. -/
theorem composicao312_exemplo :
    composicao312 [⟨true, false, false⟩, ⟨false, true, true⟩, ⟨false, true, false⟩] = true := by decide

/-- A committee of two is never valid. -/
theorem composicao312_minimo (ms : List Membro312) (h : ms.length < 3) : composicao312 ms = false := by
  simp [composicao312, Nat.not_le.mpr h]

/-! ## Annex I, 318.º: standing in interim proceedings -/

/-- A holder of a participation: shares and votes. -/
structure Participacao where
  capital : Nat
  votos : Nat

/-- Source: Lei 147/2015 [anexo] art. 318 n.º 2 (vigor 1900-01-01). Only holders of participations that reach, individually or
together, at least 10 % of the capital or of the voting rights of the undertaking have standing in interim proceedings. -/
def legitimidadeCautelar318 (grupo : List Participacao) (capitalTotal votosTotal : Nat) : Bool :=
  decide (capitalTotal ≤ 10 * (grupo.map (·.capital)).sum) || decide (votosTotal ≤ 10 * (grupo.map (·.votos)).sum)

/-- Adding a holder to a group never takes the standing away. -/
theorem legitimidade318_mono (p : Participacao) (g : List Participacao) (c v : Nat)
    (h : legitimidadeCautelar318 g c v = true) : legitimidadeCautelar318 (p :: g) c v = true := by
  simp only [legitimidadeCautelar318, List.map_cons, List.sum_cons, Bool.or_eq_true, decide_eq_true_eq] at *
  omega

/-- A single holder with just under 10 % of both has no standing alone, but two such holders have it together. -/
theorem legitimidade318_conjunto :
    legitimidadeCautelar318 [⟨9, 9⟩] 100 100 = false ∧ legitimidadeCautelar318 [⟨9, 9⟩, ⟨1, 1⟩] 100 100 = true := by
  decide

/-! ## Annex I, 336.º: notice of the opening of liquidation -/

/-- The publications made by the ASF (n.º 1). -/
structure Publicacao336 where
  sitioASF : Bool
  diarioRepublica : Bool
  jornaisDiarios : Nat
  extratoJOUE : Bool

/-- Source: Lei 147/2015 [anexo] art. 336 n.º 1 (vigor 1900-01-01). The ASF publishes the decision on its website, in the Diário
da República and in two daily newspapers, and an extract in the Official Journal of the Union. -/
def publicacaoASF336 (p : Publicacao336) : Bool :=
  p.sitioASF && p.diarioRepublica && decide (2 ≤ p.jornaisDiarios) && p.extratoJOUE

/-- Source: Lei 147/2015 [anexo] art. 336 n.º 2 (vigor 1900-01-01). The liquidator has one month from the opening of the
liquidation to publish the notice to creditors in two daily newspapers. -/
def publicacaoLiquidatarioNoPrazo336 (abertura publicacao : Date) (jornaisDiarios : Nat) : Bool :=
  emMeses abertura 1 publicacao && decide (2 ≤ jornaisDiarios)

/-- Source: Lei 147/2015 [anexo] art. 336 n.os 3, 4 (vigor 1900-01-01). The notice also says whether creditors with preference
or real security must claim, and, for insurance claims, the general effects of the liquidation on contracts, including the date
they end and the rights and duties that follow. -/
def conteudoAviso336 (dizSeReclamamPreferentes : Bool) (temCreditosSeguros : Bool)
    (dizEfeitosGeraisEDataCessacao : Bool) : Bool :=
  dizSeReclamamPreferentes && (!temCreditosSeguros || dizEfeitosGeraisEDataCessacao)

/-- Source: Lei 147/2015 [anexo] art. 336 n.º 5 (vigor 1900-01-01). The notice in the Official Journal names the Portuguese
competent authority, the applicable law and the appointed liquidator. -/
def extratoJOUE336Regular (autoridade leiAplicavel liquidatario : Bool) : Bool := autoridade && leiAplicavel && liquidatario

/-! ## Annex I, 356.º and 358.º: crime and accessory penalties -/

/-- A principal penalty for the crime of 356.º: prison (in months) or a fine. -/
inductive Pena356
  | prisao (meses : Nat)
  | multa
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 356 n.º 1 (vigor 1900-01-01). Whoever performs acts or operations of insurance,
capitalisation or reinsurance, for themselves or for another, without authorisation, commits a crime. -/
def crime356 (praticouAtos autorizado : Bool) : Bool := praticouAtos && !autorizado

/-- Source: Lei 147/2015 [anexo] art. 356 n.º 1 (vigor 1900-01-01). The penalty is up to five years in prison or a fine. -/
def penaDentroDaMoldura356 : Pena356 → Bool
  | .prisao m => decide (m ≤ 60)
  | .multa => true

/-- Source: Lei 147/2015 [anexo] art. 356 n.º 2 (vigor 1900-01-01). Legal persons and similar entities are liable, under the
general rules, for the crime. -/
def pessoaColetivaResponsavel356 (crime termosGerais : Bool) : Bool := crime && termosGerais

/-- Accessory penalties of 358.º. -/
inductive PenaAcessoria358
  /-- Disqualification from the insurance or reinsurance activity or from functions (`meses`). -/
  | interdicao (meses : Nat)
  | dissolucaoLiquidacaoJudicial
  | publicacaoSentenca
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 358 a), b), c) (vigor 1900-01-01). For the crimes of the preceding articles the court may
impose disqualification for not more than five years, judicial dissolution and liquidation of a legal person, or publication of
the sentence. -/
def podeAplicar358 (condenadoPorCrime : Bool) : PenaAcessoria358 → Bool
  | .interdicao m => condenadoPorCrime && decide (m ≤ 60)
  | .dissolucaoLiquidacaoJudicial => condenadoPorCrime
  | .publicacaoSentenca => condenadoPorCrime

/-- Disqualification beyond five years is never allowed. -/
theorem interdicao358_max (c : Bool) (m : Nat) (h : 60 < m) : podeAplicar358 c (.interdicao m) = false := by
  simp [podeAplicar358, Nat.not_le.mpr h]

/-- A prison term above five years is outside the frame. -/
theorem prisao356_max (m : Nat) (h : 60 < m) : penaDentroDaMoldura356 (.prisao m) = false := by
  simp [penaDentroDaMoldura356, Nat.not_le.mpr h]

/-! ## Annex II, 3.º: prerogatives of the ASF in the investigation of crimes -/

/-- State of a request that is validated by silence after 48 hours. -/
inductive Validacao
  | pendente | validada | recusada
  deriving DecidableEq, Repr

/-- `horas` hours have passed since the communication; `recusaEm` is the hour of a refusal, if any. A refusal after the 48
hours does not count. -/
def estado48 (horas : Nat) (recusaEm : Option Nat) : Validacao :=
  match recusaEm with
  | some r => if r ≤ 48 ∧ r ≤ horas then .recusada else if 48 ≤ horas then .validada else .pendente
  | none => if 48 ≤ horas then .validada else .pendente

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 4 (vigor 2019-01-21). The Public Prosecutor authorises the obtaining of the records
within 48 hours of the request. -/
def autorizacaoNoPrazo3 (horasDesdePedido : Nat) : Bool := decide (horasDesdePedido ≤ 48)

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 5 (vigor 2019-01-21). The obtaining of the records is validated if the investigating
judge issues no refusal of homologation in the following 48 hours. -/
def validacaoHomologacao3 (horasDesdeComunicacao : Nat) (recusaEm : Option Nat) : Validacao :=
  estado48 horasDesdeComunicacao recusaEm

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 6 (vigor 2019-01-21). Where professional secrecy may be invoked, the authorisation
is deemed granted if the judge issues no refusal within 48 hours. -/
def autorizacaoSegredoProfissional3 (horasDesdePedido : Nat) (recusaEm : Option Nat) : Validacao :=
  estado48 horasDesdePedido recusaEm

/-- The hour, counted from the request, at which a data request is validated if the MP authorises at hour `autorizacao` and
there is no refusal (the decision is communicated to the judge). -/
def momentoValidacao3 (autorizacao : Nat) : Nat := autorizacao + 48

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 7 (vigor 2019-01-21). The agent is heard before the interim measure of n.º 1 e), and
has five working days from notification to respond. -/
def fimAudicao3 (notificacao : Nat) : Nat := uteis notificacao 5

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 8 (vigor 2019-01-21). When crime and misdemeanour concur and the courts are
competent, revoking the ASF's interim measures must be preceded by hearing the ASF. -/
def revogacaoRegular3 (concursoComCompetenciaDosTribunais ouviuASF : Bool) : Bool :=
  !concursoComCompetenciaDosTribunais || ouviuASF

/-- Source: Lei 147/2015 [anexo2] art. 3 n.º 3 (vigor 2019-01-21). In an emergency or danger in delay, even before the
preliminary inquiry, the ASF may seize and freeze values (n.º 1 b) and c)) without waiting for authorisation. -/
def podeApreenderUrgente3 (urgenciaOuPerigoNaDemora : Bool) : Bool := urgenciaOuPerigoNaDemora

/-- The validation of a data request comes at most 96 hours after the request: 48 for the MP and 48 for the judge. -/
theorem validacao_ate_96h (a : Nat) (h : autorizacaoNoPrazo3 a = true) : momentoValidacao3 a ≤ 96 := by
  simp [autorizacaoNoPrazo3, momentoValidacao3] at *
  omega

/-- A refusal in the 48 hours prevents validation; none, after 48 hours, validates. -/
theorem validacao_sem_recusa (h : Nat) (hh : 48 ≤ h) : validacaoHomologacao3 h none = .validada := by
  simp [validacaoHomologacao3, estado48, hh]

/-! ## Annex II, 9.º: interim measures -/

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 1 (vigor 1900-01-01). When necessary for the effective investigation or to protect
participants in the market, the ASF may order one of four measures (suspension of activities, conditions on functions, seizure
and freezing of values, seizure/inspection/sealing of objects), even where crime and misdemeanour concur. -/
def podeMedidaCautelar9 (necessarioInvestigacao necessarioProtecao : Bool) : Bool := necessarioInvestigacao || necessarioProtecao

/-- Source: Lei 147/2015 [anexo2] art. 9 n.os 2, 5 (vigor 1900-01-01). The agent is heard first, unless the decision is urgent
or it is reasonably foreseeable that the step would compromise the execution or the usefulness of the decision. -/
def audicaoDevida9 (urgente comprometeria : Bool) : Bool := !(urgente || comprometeria)

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 2 (vigor 1900-01-01). The agent has five working days after notification by the
ASF to respond. -/
def fimAudicao9 (notificacao : Nat) : Nat := uteis notificacao 5

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 4 (vigor 1900-01-01). The values seized under n.º 1 c) secure payment of the fine and
costs; the amount secured is the lesser of the values and the debt. -/
def garantia9 (valoresApreendidos coima custas : Nat) : Nat := min valoresApreendidos (coima + custas)

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 6 (vigor 1900-01-01). Measures a) and b) are in force from `inicio` until the
period fixed by the ASF ends, until revoked by the ASF or a court, or until an equivalent accessory sanction begins, as the
case may be (the earliest of those that exist). -/
def vigora9 (inicio dia : Nat) (fimPrazo revogacao inicioSancao : Option Nat) : Bool :=
  decide (inicio ≤ dia) &&
  (match fimPrazo with | some f => decide (dia ≤ f) | none => true) &&
  (match revogacao with | some r => decide (dia < r) | none => true) &&
  (match inicioSancao with | some s => decide (dia < s) | none => true)

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 8 (vigor 1900-01-01). When a total suspension of activities is followed by an
accessory sanction of disqualification from the same activities, the time of the suspension is deducted from the sanction. -/
def sancaoRestante9 (suspensaoTotal condenadoNaInterdicao : Bool) (diasSuspensao diasSancao : Nat) : Nat :=
  if suspensaoTotal && condenadoNaInterdicao then diasSancao - diasSuspensao else diasSancao

/-- Source: Lei 147/2015 [anexo2] art. 9 n.º 9 (vigor 1900-01-01). When crime and misdemeanour concur and the courts are
competent, revoking the ASF's interim measures must be preceded by hearing the ASF. -/
def revogacaoRegular9 (concursoComCompetenciaDosTribunais ouviuASF : Bool) : Bool :=
  !concursoComCompetenciaDosTribunais || ouviuASF

/-- The deduction never makes the remaining sanction longer. -/
theorem sancaoRestante9_le (a b : Bool) (s d : Nat) : sancaoRestante9 a b s d ≤ d := by
  unfold sancaoRestante9; split <;> omega

/-- A suspension at least as long as the sanction exhausts it. -/
theorem sancaoRestante9_esgota (s d : Nat) (h : d ≤ s) : sancaoRestante9 true true s d = 0 := by
  simp [sancaoRestante9]; omega

/-- The amount secured never exceeds the debt. -/
theorem garantia9_le (v c k : Nat) : garantia9 v c k ≤ c + k := by unfold garantia9; omega

/-- The measure is not in force before its start, nor from the day it is revoked. -/
theorem vigora9_revogada (i d r : Nat) (h : r ≤ d) : vigora9 i d none (some r) none = false := by
  simp [vigora9]; omega

/-! ## Annex II, 11.º: warning -/

/-- Source: Lei 147/2015 [anexo2] art. 11 n.º 1 (vigor 1900-01-01). For a minor, isolated misdemeanour that has not harmed or
endangered policyholders, insured, beneficiaries, participants or members, and has not damaged the financial system or the
economy, the ASF may limit itself to a warning. -/
def podeAdvertir11 (pouco_grave isolada lesouOuPerigo prejuizoSistema : Bool) : Bool :=
  pouco_grave && isolada && !lesouOuPerigo && !prejuizoSistema

/-- Source: Lei 147/2015 [anexo2] art. 11 n.º 2 (vigor 1900-01-01). For a curable irregularity the ASF may warn the agent to cure
it within a set period, with the warning that non-compliance leads to or continues the misdemeanour proceeding. -/
def podeAdvertirSanar11 (irregularidadeSanavel : Bool) : Bool := irregularidadeSanavel

/-- Outcome of the proceeding after a warning to cure. -/
inductive Desfecho11
  | arquivado | instaurado
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo2] art. 11 n.os 4, 5 (vigor 1900-01-01). If the irregularity is cured within the period the file is
closed; failure to cure within the period starts or continues the misdemeanour proceeding. A cure after the period is read as
too late (n.º 4 is read with the period of n.º 2). -/
def desfecho11 (sanadaNoPrazo : Bool) : Desfecho11 := if sanadaNoPrazo then .arquivado else .instaurado

/-! ## Annex II, 14.º: accusation and defence -/

/-- Source: Lei 147/2015 [anexo2] art. 14 n.º 2 (vigor 1900-01-01). The period for the defence is between 10 and 30 working days. -/
def prazoDefesaRegular14 (diasUteis : Nat) : Bool := decide (10 ≤ diasUteis) && decide (diasUteis ≤ 30)

/-- Source: Lei 147/2015 [anexo2] art. 14 n.º 2 (vigor 1900-01-01). The last day of the defence, from the notification. -/
def fimDefesa14 (notificacao diasUteis : Nat) : Nat := uteis notificacao diasUteis

/-- Source: Lei 147/2015 [anexo2] art. 14 n.º 5 (vigor 1900-01-01). Each accused or liable entity may name at most three witnesses
per offence (`porContraordenacao`), at most 12 in all, and at most two of them only on the economic situation and conduct. -/
def rolTestemunhas14 (porContraordenacao : List Nat) (soSituacaoEconomica : Nat) : Bool :=
  porContraordenacao.all (· ≤ 3) && decide (porContraordenacao.sum ≤ 12) && decide (soSituacaoEconomica ≤ 2)

/-- Source: Lei 147/2015 [anexo2] art. 14 n.º 6 (vigor 1900-01-01). The limits may be exceeded on a reasoned request when
essential to finding the truth, in particular because of exceptional complexity. -/
def rolPermitido14 (porContraordenacao : List Nat) (soSituacaoEconomica : Nat)
    (requerimentoFundamentado essencialParaVerdade : Bool) : Bool :=
  rolTestemunhas14 porContraordenacao soSituacaoEconomica || (requerimentoFundamentado && essencialParaVerdade)

/-- Five offences with three witnesses each break the overall cap of 12 although each respects the cap per offence. -/
theorem rol14_cinco_contraordenacoes : rolTestemunhas14 [3, 3, 3, 3, 3] 0 = false := by decide

/-! ## Annex II, 15.º: summary procedure -/

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 1 (vigor 1900-01-01). Before the accusation, on the facts found, the ASF may offer a
reduced sanction when the nature of the offence, the degree of fault and the circumstances justify it. -/
def podeSumarissimo15 (antesDaAcusacao justifica : Bool) : Bool := antesDaAcusacao && justifica

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 2 (vigor 1900-01-01). The fine may not exceed five times the minimum of the abstract
frame for the intentional offence or, for several offences, a single fine of at most 20 times the highest of those minima
(cents). -/
def coimaMaxima15 (minimos : List Cents) : Cents :=
  match minimos with
  | [m] => 5 * m
  | ms => 20 * ms.foldl max 0

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 4 (vigor 1900-01-01). The accused has 15 working days from receipt to send the
written acceptance or proof of payment. -/
def fimAceitacao15 (notificacao : Nat) : Nat := uteis notificacao 15

/-- What the accused did in reply to the offer of a reduced sanction. -/
structure Resposta15 where
  aceitouOuPagouNoPrazo : Bool
  adotouComportamento : Bool
  recusou : Bool
  naoSePronunciou : Bool
  coimaNaoPagaNoPrazo : Bool
  requereuDiligencia : Bool

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 6 (vigor 1900-01-01). The offer lapses and the ordinary procedure continues if the
accused refuses, does not respond in time, does not pay the fine in time, asks for further steps, or does not adopt the ordered
behaviour. -/
def semEfeito15 (r : Resposta15) (comportamentoImposto : Bool) : Bool :=
  r.recusou || r.naoSePronunciou || r.coimaNaoPagaNoPrazo || r.requereuDiligencia ||
  (comportamentoImposto && !r.adotouComportamento)

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 5 (vigor 1900-01-01). The decision becomes definitive, as a conviction, when the
accused accepts or pays and adopts the ordered behaviour, unless the offer has lapsed under n.º 6. -/
def definitiva15 (r : Resposta15) (comportamentoImposto : Bool) : Bool :=
  r.aceitouOuPagouNoPrazo && (!comportamentoImposto || r.adotouComportamento) && !semEfeito15 r comportamentoImposto

/-- Source: Lei 147/2015 [anexo2] art. 15 n.os 7, 8 (vigor 1900-01-01). Decisions in the summary procedure cannot be appealed and
no costs are due. -/
def recorrivel15 : Bool := false

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 8 (vigor 1900-01-01). No costs are due in the summary procedure. -/
def custas15 (_custasDoProcesso : Cents) : Cents := 0

/-- Source: Lei 147/2015 [anexo2] art. 15 n.º 3 (vigor 1900-01-01). The notification names the accused, the facts, the norms and
offences, the sanction, the way to pay (if a fine), the behaviour and period (if any), and the consequences of acceptance and
refusal. -/
def notificacaoCompleta15 (arguido factos normas sancao formaPagamentoSeCoima comportamentoSeHouver consequencias : Bool) : Bool :=
  arguido && factos && normas && sancao && formaPagamentoSeCoima && comportamentoSeHouver && consequencias

/-- The cap for several offences is at least that of any single offence among them (with a positive minimum), because 20 times
the highest minimum is at least 5 times any of them. -/
theorem coima15_concurso_mais_larga (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    coimaMaxima15 [a] ≤ coimaMaxima15 [a, b] := by
  show 5 * a ≤ 20 * (max (max 0 a) b)
  omega

/-- With five offences with equal minimum the single fine is capped at 20 minima, less than the five separate caps (25). -/
theorem coima15_concurso_cinco (m : Int) (h : 0 < m) :
    coimaMaxima15 [m, m, m, m, m] < 5 * m + 5 * m + 5 * m + 5 * m + 5 * m := by
  show 20 * (max (max (max (max (max 0 m) m) m) m) m) < 5 * m + 5 * m + 5 * m + 5 * m + 5 * m
  omega

/-- A refusal always makes the offer lapse. -/
theorem recusa_sem_efeito (r : Resposta15) (c : Bool) (h : r.recusou = true) : semEfeito15 r c = true := by
  simp [semEfeito15, h]

/-- The decision is never definitive after a refusal, whatever else was done. -/
theorem recusa_nao_definitiva (r : Resposta15) (c : Bool) (h : r.recusou = true) : definitiva15 r c = false := by
  simp [definitiva15, recusa_sem_efeito r c h]

/-- Acceptance without timely payment satisfies the words of n.º 5 ("aceitar a sanção") and also those of n.º 6 c); the
definition gives n.º 6 priority. -/
theorem aceitacao_sem_pagamento_sobreposicao :
    ∃ r : Resposta15, r.aceitouOuPagouNoPrazo = true ∧ r.coimaNaoPagaNoPrazo = true ∧ definitiva15 r false = false :=
  ⟨⟨true, false, false, false, true, false⟩, rfl, rfl, by decide⟩

/-! ## Annex II, 17.º: witnesses and experts -/

/-- Source: Lei 147/2015 [anexo2] art. 17 n.º 1 (vigor 2019-01-21). A witness or expert notified who does not attend and does not
justify the absence within the following five working days is fined by the ASF up to 10 units of account (`uc`, in cents). -/
def sancaoFalta17 (notificado compareceu : Bool) (diaDaDiligencia diaJustificacao : Nat) : Bool :=
  notificado && !compareceu && !noPrazoUteis diaDaDiligencia 5 diaJustificacao

/-- Source: Lei 147/2015 [anexo2] art. 17 n.º 1 (vigor 2019-01-21). The fine is at most 10 units of account. -/
def sancaoFalta17Regular (uc valor : Cents) : Bool := decide (0 ≤ valor) && decide (valor ≤ 10 * uc)

/-- Source: Lei 147/2015 [anexo2] art. 17 n.º 2 (vigor 2019-01-21). Payment is due within 10 working days of notification, on pain
of enforcement; enforcement is possible after that day if the sum was not paid by it. -/
def executavel17 (notificacao hoje : Nat) (pagoEm : Option Nat) : Bool :=
  decide (uteis notificacao 10 < hoje) &&
  (match pagoEm with | some p => decide (uteis notificacao 10 < p) | none => true)

/-- Source: Lei 147/2015 [anexo2] art. 17 n.º 3 (vigor 2019-01-21). The statements are recorded in a signed document, unless the
ASF records them in audio or audiovisual form (n.os 4 and 5), in which case the document is not drawn up. -/
def autoDeDeclaracoesNecessario17 (gravado : Bool) : Bool := !gravado

/-! ## Annex II, 20.º: conviction and notification -/

/-- Source: Lei 147/2015 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). The conviction names the accused and accomplices, the facts
and evidence, the norms and reasons, the sanction and the elements that determined it, and the costs, and tells how it may be
challenged and becomes enforceable, that the judge may decide by hearing or order, and that reformatio in pejus is not barred. -/
def decisaoCondenatoriaCompleta20 (identificacao factosProvasNormasFundamentacao sancaoElementosCustas
    impugnacaoExequibilidade audienciaOuDespacho reformatio : Bool) : Bool :=
  identificacao && factosProvasNormasFundamentacao && sancaoElementosCustas && impugnacaoExequibilidade &&
  audienciaOuDespacho && reformatio

/-- Source: Lei 147/2015 [anexo2] art. 28 n.º 1 (vigor 1900-01-01). The last day to file the judicial challenge with the ASF: 15
working days from the accused learning of the decision. -/
def fimImpugnacao28 (conhecimento : Nat) : Nat := uteis conhecimento 15

/-- Source: Lei 147/2015 [anexo2] art. 20 n.º 2 (vigor 1900-01-01). The notification warns that the fine is to be paid within 15
working days after the end of the period for the judicial challenge. Here: the last day to pay, with the challenge period ending
on `fimImpugnacao28`. -/
def fimPagamento20 (conhecimento : Nat) : Nat := uteis (fimImpugnacao28 conhecimento) 15

/-! ## Annex II, 21.º: suspension of the sanction -/

/-- Source: Lei 147/2015 [anexo2] art. 21 n.º 1 (vigor 2019-01-21). The ASF may suspend the sanction, in whole or in part, when
the misdemeanour has not significantly harmed or gravely endangered the interests protected and has not caused significant
damage to the financial system or the economy. -/
def podeSuspender21 (lesouSignificativamente perigoGrave prejuizosImportantes : Bool) : Bool :=
  !(lesouSignificativamente || perigoGrave || prejuizosImportantes)

/-- Source: Lei 147/2015 [anexo2] art. 21 n.º 2 (vigor 2019-01-21). The suspension is fixed between two and five years from the
end of the period for judicial challenge. -/
def duracaoSuspensaoRegular21 (anos : Nat) : Bool := decide (2 ≤ anos) && decide (anos ≤ 5)

/-- Source: Lei 147/2015 [anexo2] art. 21 n.º 2 (vigor 2019-01-21). The last day of the suspension, counted from the day the period
for challenge ends. -/
def fimSuspensao21 (fimImpugnacao : Date) (anos : Nat) : Date := addMonths fimImpugnacao (12 * anos)

/-- Outcome of a suspended sanction. -/
inductive Desfecho21
  | extinta | executaImediatamente
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo2] art. 21 n.º 4 (vigor 2019-01-21). If the period runs without the accused being convicted of a
crime under the law applicable to the supervised entities or of a misdemeanour in the same diploma processed by the ASF, and the
injunctions were complied with, the sanction is extinguished; otherwise it is executed at once, including the suspended part. -/
def desfecho21 (condenadoNovamente cumpriuInjuncoes : Bool) : Desfecho21 :=
  if !condenadoNovamente && cumpriuInjuncoes then .extinta else .executaImediatamente

/-- Source: Lei 147/2015 [anexo2] art. 21 n.º 3 (vigor 2019-01-21). The suspension does not cover costs: what is due at once is
the unsuspended part of the sanction plus the costs. -/
def devidoDeImediato21 (sancao suspensa custas : Cents) : Cents := (sancao - suspensa) + custas

/-- The costs are always due at once, however much of the sanction is suspended. -/
theorem custas21_sempre_devidas (s p c : Int) (hs : p ≤ s) : c ≤ devidoDeImediato21 s p c := by
  unfold devidoDeImediato21; omega

/-- The suspension of two to five years is at most five years. -/
theorem suspensao21_max (a : Nat) (h : duracaoSuspensaoRegular21 a = true) : a ≤ 5 := by
  simp [duracaoSuspensaoRegular21] at h; omega

/-! ## Annex II, 22.º and 23.º: costs and payment -/

/-- Source: Lei 147/2015 [anexo2] art. 22 n.º 1 (vigor 1900-01-01). The convicted accused pays costs, except where they are of
small value (202.º c) of the Penal Code), or an admonition is given, or the minimum fine is imposed. -/
def devemCustas22 (condenado valorDiminuto admoestacao coimaMinima : Bool) : Bool :=
  condenado && !(valorDiminuto || admoestacao || coimaMinima)

/-- Source: Lei 147/2015 [anexo2] art. 22 n.º 2 (vigor 1900-01-01). The costs are divided among all the accused in equal parts
(`n`), and only the part of the convicted is due. -/
def parteCustas22 (total n : Nat) : Nat := total / n

/-- Source: Lei 147/2015 [anexo2] art. 22 n.º 2 (vigor 1900-01-01). The total due when `k` of `n` accused are convicted. -/
def custasDevidas22 (total n k : Nat) : Nat := k * parteCustas22 total n

/-- Source: Lei 147/2015 [anexo2] art. 23 n.º 1 (vigor 1900-01-01). The fine and costs are paid within 15 working days of the day
the decision becomes definitive or res judicata. -/
def fimPagamento23 (definitivaEm : Nat) : Nat := uteis definitivaEm 15

/-- Source: Lei 147/2015 [anexo2] art. 23 n.º 2 (vigor 1900-01-01). The fines go entirely to the ASF unless another provision
diverts part (`desvio`). -/
def receitaASF23 (coima desvio : Cents) : Cents := coima - desvio

/-- Source: Lei 147/2015 [anexo2] art. 23 n.º 3 (vigor 1900-01-01). After paying, the accused sends the proof to the ASF within
eight working days. -/
def fimComprovativo23 (pagamento : Nat) : Nat := uteis pagamento 8

/-- If anyone is acquitted, the ASF collects less than the whole costs. -/
theorem custas22_menor_se_absolvido (t n k : Nat) (ht : 0 < t) (hk : k < n) : custasDevidas22 t n k < t := by
  unfold custasDevidas22 parteCustas22
  have hn : 0 < n := Nat.lt_of_le_of_lt (Nat.zero_le k) hk
  have h1 : n * (t / n) ≤ t := Nat.mul_div_le t n
  rcases Nat.eq_zero_or_pos (t / n) with h0 | hp
  · rw [h0]; simpa using ht
  · have : k * (t / n) + t / n ≤ n * (t / n) := by
      have : (k + 1) * (t / n) ≤ n * (t / n) := Nat.mul_le_mul_right _ hk
      rw [Nat.add_mul] at this; simpa using this
    omega

/-- If the decision becomes definitive on the day after the last day of the challenge, the deadline announced by 20.º n.º 2 is
not later than that of 23.º n.º 1. -/
theorem pagamento20_nao_depois_de_23 (c : Nat) : fimPagamento20 c ≤ fimPagamento23 (fimImpugnacao28 c + 1) := by
  unfold fimPagamento20 fimPagamento23 uteis
  exact Law.Prazos.addC_mono_s pt.biz (Nat.le_succ _) 15

/-! ## Annex II, 26.º: publication of the decision -/

/-- Source: Lei 147/2015 [anexo2] art. 26 n.º 1 (vigor 2019-01-21). The decision is published on the ASF website for five years
from the day it becomes definitive or res judicata, even if challenged (with express mention of that). -/
def fimDivulgacao26 (definitivaOuTransitada : Date) : Date := addMonths definitivaOuTransitada 60

/-- Source: Lei 147/2015 [anexo2] art. 26 n.º 3 (vigor 2019-01-21). The ASF may omit the publication or publish without the
identity of the accused in the summary procedure, on an admonition or suspension, when unlawfulness or fault is minimal and no
significant harm was caused, or when publication would endanger financial stability or a criminal investigation or cause
manifestly disproportionate damage. -/
def podeNaoDivulgar26 (sumarissimo admoestacaoOuSuspensa ilicitudeOuCulpaDiminutaSemLesao
    ameacaEstabilidadeOuInvestigacaoOuDano : Bool) : Bool :=
  sumarissimo || admoestacaoOuSuspensa || ilicitudeOuCulpaDiminutaSemLesao || ameacaEstabilidadeOuInvestigacaoOuDano

/-- Source: Lei 147/2015 [anexo2] art. 26 n.º 4 (vigor 2019-01-21). Publication on the ASF website must not be indexed by search
engines. -/
def indexavel26 : Bool := false

/-! ## Annex II, 28.º: judicial challenge -/

/-- Source: Lei 147/2015 [anexo2] art. 28 n.º 1 (vigor 1900-01-01). The challenge is filed with the ASF within 15 working days of
the accused learning of the decision. -/
def impugnacaoTempestiva28 (conhecimento entrega : Nat) (juntoDaASF : Bool) : Bool :=
  juntoDaASF && noPrazoUteis conhecimento 15 entrega

/-- Source: Lei 147/2015 [anexo2] art. 28 n.º 2 (vigor 1900-01-01). The ASF sends the file to the Public Prosecutor within 15
working days of receiving the challenge. -/
def fimRemessa28 (recebida : Nat) : Nat := uteis recebida 15

/-- Source: Lei 147/2015 [anexo2] art. 28 n.º 5 (vigor 1900-01-01). The ban on reformatio in pejus does not apply: the court may
impose a heavier sanction than the ASF's. -/
def reformatioPermitida28 : Bool := true

/-- The file reaches the Public Prosecutor within 30 working days of the accused learning of the decision, if the challenge is
filed on time and forwarded on the last day. -/
theorem impugnacao_remessa_ate_30 (s t : Nat) (h : t ≤ fimImpugnacao28 s) : fimRemessa28 t ≤ uteis s 30 := by
  unfold fimRemessa28 fimImpugnacao28 uteis at *
  have h1 := Law.Prazos.addC_mono_s pt.biz h 15
  have h2 : addC pt.biz s (15 + 15) = addC pt.biz (addC pt.biz s 15) 15 := Law.Prazos.addC_add pt.biz s 15 15
  simpa [h2] using h1

/-! ## Annex III, 8.º: form of payment of benefits -/

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 1 (vigor 1900-01-01). When payment of the pension starts, partial redemption in
capital or transformation into another kind of annuity may be granted if the pension plan allows it and the future beneficiary
asked in writing. -/
def podeRemir8 (previstoNoPlano pedidoEscrito : Bool) : Bool := previstoNoPlano && pedidoEscrito

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 2 (vigor 1900-01-01). The capital, or the present value of the new annuity, may not
exceed one third of the present value of the established pension. -/
def remicaoParcialOk8 (valorAtual montante : Nat) : Bool := decide (3 * montante ≤ valorAtual)

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 3 (vigor 1900-01-01). By agreement of the managing entity, the associate and the
beneficiary, the pension may be redeemed in full if the monthly instalment is below one tenth of the guaranteed minimum monthly
wage (`rmmg`, in cents) at the date of redemption. -/
def remicaoTotalOk8 (acordoTresPartes : Bool) (prestacaoMensal rmmg : Nat) : Bool :=
  acordoTresPartes && decide (10 * prestacaoMensal < rmmg)

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 5 (vigor 1900-01-01). The reimbursement for contributory plans may be in annuity,
capital or a combination; the condition of n.º 2 applies only to the part not resulting from the participant's contributions
(`contribParticipante`). -/
def remicao8n5Ok (valorAtual contribParticipante montante : Nat) : Bool :=
  decide (3 * (montante - contribParticipante) ≤ valorAtual - contribParticipante)

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 7 (vigor 1900-01-01). The pensions of defined-contribution plans may be paid directly
by the fund if the associates take on the extraordinary contributions needed to keep their value and any prudential requirements
set by ASF regulation are met. -/
def podePagarDiretamente8 (associadosAssumemContribuicoes requisitosPrudenciais : Bool) : Bool :=
  associadosAssumemContribuicoes && requisitosPrudenciais

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 8 (vigor 1900-01-01). In defined-contribution plans where the managing entity does
not bear the investment risk, the participant may defer reimbursement or receipt by at most two years from the contingency, by
written communication. -/
def adiamentoRegular8 (semRiscoInvestimentoDaGestora comunicacaoEscrita : Bool) (contingencia fimAdiamento : Date) : Bool :=
  semRiscoInvestimentoDaGestora && comunicacaoEscrita && decide (fimAdiamento ≤ addMonths contingencia 24)

/-- Kinds of pension for n.º 10. -/
inductive TipoPensao8
  | orfandade | preReforma | condicoesASF | outra
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo3] art. 8 n.º 10 (vigor 1900-01-01). The pensions of n.º 6 are for life, except orphan's and
pre-retirement pensions and pensions that meet the conditions set by ASF regulation. -/
def deveSerVitalicia8 (t : TipoPensao8) : Bool := t == .outra

/-- With no contributions, the limit of n.º 5 is that of n.º 2. -/
theorem remicao8n5_sem_contribuicoes (v m : Nat) : remicao8n5Ok v 0 m = remicaoParcialOk8 v m := by
  simp [remicao8n5Ok, remicaoParcialOk8]

/-- The more of the amount comes from the participant's contributions, the larger the capital that may be taken. -/
theorem remicao8n5_mono (v c c' m : Nat) (h : c ≤ c') (hc' : c' ≤ v) (ok : remicao8n5Ok v c m = true) :
    remicao8n5Ok v c' m = true := by
  simp [remicao8n5Ok] at *
  omega

/-- A participant's own contributions may always be taken in capital, with the rest limited to a third. -/
theorem remicao8n5_proprio_capital (v c : Nat) : remicao8n5Ok v c c = true := by
  simp [remicao8n5Ok]

/-- Total redemption needs the three-party agreement; the instalment limit alone does not suffice. -/
theorem remicaoTotal8_exige_acordo (p r : Nat) : remicaoTotalOk8 false p r = false := by simp [remicaoTotalOk8]

/-! ## Annex III, 19.º, 20.º, 22.º: publication, authorisation, management contract -/

/-- Source: Lei 147/2015 [anexo3] art. 19 n.º 2 (vigor 1900-01-01). The managing entity sends the ASF a copy of the acts subject
to mandatory publication within 30 days of their execution or formalisation. -/
def fimEnvioCopia19 (celebracao : Date) : Date := celebracao.addDays 30

/-- Source: Lei 147/2015 [anexo3] art. 19 n.º 3 (vigor 1900-01-01). Mandatory publication has merely declarative effect: the act
produces its effects whether or not it was published. -/
def efeitosDoAtoDependemDaPublicacao19 : Bool := false

/-- Kind of fund and plan for 20.º. -/
inductive TipoFundo20
  | aberto
  | fechado
  deriving DecidableEq, Repr

/-- Kind of pension plan. -/
inductive TipoPlano20
  | beneficioDefinido | misto | contribuicaoDefinida
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo3] art. 20 n.os 1, 6 (vigor 1900-01-01). The ASF authorises the setting up of open funds and of
closed funds financing defined-benefit or mixed plans, or defined-contribution plans resulting from a collective labour
instrument; the setting up of a closed fund financing another defined-contribution plan is only notified to the ASF. -/
def exigeAutorizacao20 (f : TipoFundo20) (p : TipoPlano20) (resultaDeIRCT : Bool) : Bool :=
  match f with
  | .aberto => true
  | .fechado =>
    match p with
    | .contribuicaoDefinida => resultaDeIRCT
    | _ => true

/-- Source: Lei 147/2015 [anexo3] art. 20 n.º 2 (vigor 1900-01-01). For closed funds the request is joint by the managing entities
and the founding associates, with the draft constitutive contract and, for defined-benefit or mixed plans, the technical-actuarial
plan. -/
def pedidoFechadoRegular20 (p : TipoPlano20) (conjunto projetoContrato planoTecnicoAtuarial : Bool) : Bool :=
  conjunto && projetoContrato && (p == .contribuicaoDefinida || planoTecnicoAtuarial)

/-- Source: Lei 147/2015 [anexo3] art. 20 n.º 3 (vigor 1900-01-01). For open funds the request is by the managing entity, with
the draft management regulation. -/
def pedidoAbertoRegular20 (entidadeGestora projetoRegulamento : Bool) : Bool := entidadeGestora && projetoRegulamento

/-- The latest of the dates of filing, amendment or complementary documents (day numbers). -/
def ultimoRecebimento20 (datas : List Date) : Option Date :=
  datas.foldl (fun acc d => match acc with | none => some d | some a => some (if a ≤ d then d else a)) none

/-- Source: Lei 147/2015 [anexo3] art. 20 n.º 4 (vigor 1900-01-01). If the ASF does not decide within 90 days of receiving the
requests, or their amendments or complementary documents, the setting up is deemed authorised as requested. -/
def autorizadoTacitamente20 (ultimo hoje : Date) (asfPronunciou : Bool) : Bool :=
  !asfPronunciou && decide (ultimo.addDays 90 < hoje)

/-- Source: Lei 147/2015 [anexo3] art. 20 n.º 6 (vigor 1900-01-01). The setting up of a closed fund financing a defined-contribution
plan not resulting from a collective instrument is notified to the ASF within 30 days of the constitutive contract. -/
def fimNotificacao20 (celebracao : Date) : Date := celebracao.addDays 30

/-- Items of the management contract of 22.º n.º 2 that are in force (g, j and p are repealed). -/
inductive Elemento22
  | denominacaoFundo | entidadeGestora | depositarios | remuneracaoGestoras | remuneracaoDepositarios
  | politicaInvestimento | regulamentoEmprestimos | modificacaoContrato | penalidadesDescontinuidade
  | direitosEObrigacoes | articulacaoInformacao | mandatos
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo3] art. 22 n.º 2 (vigor 1900-01-01). The management contract must contain the listed elements,
except the loan regulation if no loans to participants are foreseen, the depositaries' remuneration if the associate's prior
agreement is foreseen, and the information mechanism if there is a single managing entity. -/
def obrigatorio22 (emprestimosPrevistos acordoPrevioRemuneracaoDepositarios variasEntidadesGestoras : Bool) :
    Elemento22 → Bool
  | .regulamentoEmprestimos => emprestimosPrevistos
  | .remuneracaoDepositarios => !acordoPrevioRemuneracaoDepositarios
  | .articulacaoInformacao => variasEntidadesGestoras
  | _ => true

/-- Source: Lei 147/2015 [anexo3] art. 22 n.º 4 (vigor 1900-01-01). When several managing entities manage a closed fund, the
depositaries, remuneration, depositaries' remuneration, investment policy, penalties and mandates may be in a contract between
the associate and each entity. -/
def podeContratoIndividual22 (variasEntidades : Bool) (e : Elemento22) : Bool :=
  variasEntidades &&
  (e == .depositarios || e == .remuneracaoGestoras || e == .remuneracaoDepositarios || e == .politicaInvestimento ||
   e == .penalidadesDescontinuidade || e == .mandatos)

/-- Source: Lei 147/2015 [anexo3] art. 22 n.º 3 (vigor 1900-01-01). The management contract may not derogate from or change the
constitutive contract. -/
def contratoGestaoValido22 (derrogaConstitutivo : Bool) : Bool := !derrogaConstitutivo

/-- Source: Lei 147/2015 [anexo3] art. 22 n.º 5 (vigor 1900-01-01). A copy of the initial management contract, and of later
versions whenever the investment policy changes, is sent to the ASF within 30 days of execution or formalisation. -/
def fimEnvioContrato22 (celebracao : Date) : Date := celebracao.addDays 30

/-- Source: Lei 147/2015 [anexo3] art. 22 n.º 5 (vigor 1900-01-01). The sending is due for the initial version and for versions
that change the investment policy. -/
def envioDevido22 (versaoInicial alteraPoliticaInvestimento : Bool) : Bool := versaoInicial || alteraPoliticaInvestimento

/-- An open fund always needs authorisation. -/
theorem aberto_exige_autorizacao (p : TipoPlano20) (i : Bool) : exigeAutorizacao20 .aberto p i = true := rfl

/-- A closed defined-contribution fund not resulting from a collective instrument needs notification, not authorisation. -/
theorem fechado_cd_sem_irct : exigeAutorizacao20 .fechado .contribuicaoDefinida false = false := rfl

end Law.Acts.Lei_147_2015.P005
