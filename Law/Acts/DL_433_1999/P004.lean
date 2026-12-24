import Law.Common
import Law.Fiscal.CPPT
import Law.IMT.Rates

/-!
# CPPT (DL 433/1999, anexo): seizure formalities, third-party embargos, creditors, sale,
# annulment of the sale, voluntary payment, reclamação against enforcement acts, appeals

Articles formalized: 229, 230, 231, 232, 235, 237, 239, 240, 241, 244, 251, 257, 267, 269, 277, 278,
284, 288, 289, 293. None triaged.

## Modelling choices
* Days are day numbers (`Date.toDays`), months and years use `Law.Fiscal.CPPT.addMonths` (CC art. 279 c)).
* These articles give lengths in days but not the counting method. Every deadline takes a counting
  function `c : Contagem` (start day, number of days ↦ last day). Art. 20 supplies two: `continua`
  (n.º 1) and `processual` (n.º 2, Código de Processo Civil). `corrida` is the raw count.
* Facts left to judgment (irreparable harm, interest of the execution, contradiction, "imediatamente")
  are named `Bool` inputs. Money is integer cents.

## Readings chosen
* 229 n.º 1 b), d): "pela melhor oferta" means no bid is higher. 229 n.º 1 e) and 231 n.º 1 a) do not say
  where the period starts: the request and the communication, respectively. The minister's silence has no
  consequence in 229, so without an authorization the mining concession is not seized.
* 232 a): where there is an administrator of the undivided goods, the preference for him is binding.
* 235 n.º 2: the conditions of 183-A are applied with the seizure in the place of the guarantee.
* 237 n.º 3: the 30 days run from the later of the act and its knowledge.
* 240 n.º 4: spontaneous claims until the transfer are for secured creditors who were not cited; a cited
  creditor keeps the 15 days of n.º 1.
* 241 n.º 3 refers to 80 n.º 4, which the DB text of art. 80 lacks although Lei 100/2017 kept it ("4 - ..."):
  an artefact of the consolidation, not reported. Its content (the citation gives the NIF of the person
  under execution) is in Lei 109-B/2001, art. 50.
* 244 n.º 5 ties the exception to 217 to the impediment "previsto no número anterior", which is the one-year
  wait of n.º 4 and not the bar of n.º 2: `leituras_217` gives the homes for which this matters. Not
  reported, as the last part of n.º 5 anyway lets the seizure and sale of other assets go on.
* 251 n.º 3: "a maior parte" is the largest share among the areas.
* 257 n.º 2: an action under n.º 3 starts the period at its res judicata; else the later of the sale and the
  proven knowledge. N.º 3 suspends only the period of n.º 1 c), not the 30 days of n.º 1 b), although b) is the
  opposition ground. Not reported: once the period starts at the res judicata nothing is left to
  suspend (`suspensao_sem_efeito_apos_transito`).
* 278 n.º 4: the eight days run after the body's period to revoke (277 n.os 2 and 3) ends without
  revocation; `subida_desde_entrega_antecede` shows why they cannot sensibly run from the filing.

## Findings
* `convocacao_e_citacao_do_estado_incompativeis`: 241 n.º 1 has the tax directors cited "Se não se
  verificarem as circunstâncias do n.º 3 do artigo anterior". Those circumstances used to be the cases
  where the body could skip the call of creditors; Lei 53-A/2006 turned 240 n.º 3 into the case where the
  call takes place and left the "não" in 241. Read literally (the circumstance being a security on file), the
  State is asked for its claims only when no creditors are called, the reverse of the earlier text
  (`redacao_2005_alinhada`). This depends on that reading: it can also be meant that the State, whose
  privileges need not show in the file, is asked precisely when the file shows no security.
* `revisao_sem_termo_inicial`: 293 n.º 3 counts 30 days "dos factos referidos no número anterior", but
  n.º 2 was repealed by Lei 118/2019, so the text in force gives no starting fact, also for the three months
  of n.º 4. This depends on reading "número anterior" literally; taking the fact behind the chosen
  CPC ground is a workable interpretation (`revisaoTempestiva`).
* `taxa_maxima_leituras_disjuntas`, `percentagem_nao_monotona`: 244 n.º 3 withdraws the protection of the home
  when its value falls in the "taxa máxima" of IMT. The highest percentage in the table is the marginal 8 %
  of a middle bracket; the last bracket has 7,5 %. The two readings never pick the same home. This is an ambiguity, not an error:
  the last bracket is a coherent reading and avoids the anomaly.

## Left out
229 n.º 1 a) and 232 b): what is recorded in the file. 230 n.º 1 (priority at the registry, 195 n.º 4), 230 n.º 3
and 231 n.º 5 (seizure may also follow the CPC). 231 n.º 1 b): content of the registry's reply. 257 n.º 8 (unjust
enrichment). 278 n.º 5 (electronic remittance). 284 n.º 4, 288 n.º 3, 289 n.º 3 and 293 n.os 1 (apenso) and 5:
internal procedure.
-/

namespace Law.Acts.DL_433_1999.P004
open Law Law.Date
open Law.Fiscal.CPPT (addMonths shiftService cpcEnd shiftService_mono shiftService_ge cpcEnd_ge
  guaranteeLapseRG)

/-! ## Counting -/

/-- A way of counting days: start day, number of days ↦ last day of the period. -/
abbrev Contagem := Nat → Nat → Nat

/-- Running days, without moving the end. -/
def corrida : Contagem := fun s k => s + k
/-- Continuous count, passed from a weekend or public holiday (art. 20 n.º 1; `shiftService`). -/
def continua : Contagem := fun s k => shiftService (s + k)
/-- Count of the Código de Processo Civil (art. 20 n.º 2): suspended in judicial holidays. -/
def processual : Contagem := fun s k => shiftService (cpcEnd s k)

/-- A longer period from the same day never ends earlier, and no period ends before its length. -/
structure Contagem.Regular (c : Contagem) : Prop where
  mono : ∀ s {k l}, k ≤ l → c s k ≤ c s l
  ge : ∀ s k, s + k ≤ c s k

theorem corrida_regular : Contagem.Regular corrida :=
  ⟨fun s _ _ h => Nat.add_le_add_left h s, fun _ _ => Nat.le_refl _⟩

theorem continua_regular : Contagem.Regular continua :=
  ⟨fun _ _ _ h => shiftService_mono (Nat.add_le_add_left h _), fun _ _ => shiftService_ge _⟩

theorem cpcEnd_mono (s : Nat) {k l : Nat} (h : k ≤ l) : cpcEnd s k ≤ cpcEnd s l := by
  induction h with
  | refl => exact Nat.le_refl _
  | @step m _ ih =>
    have := Law.Fiscal.CPPT.skip_ge Law.Fiscal.CPPT.ferias 60 (cpcEnd s m + 1)
    simp only [cpcEnd]; omega

theorem processual_regular : Contagem.Regular processual :=
  ⟨fun s _ _ h => shiftService_mono (cpcEnd_mono s h),
   fun s k => Nat.le_trans (cpcEnd_ge s k) (shiftService_ge _)⟩

/-- The act of day `dia` is within `k` days from `inicio`. -/
def emPrazo (c : Contagem) (inicio k dia : Nat) : Bool := inicio ≤ dia && dia ≤ c inicio k

/-! ## Artigo 229.º: seizure of income -/

inductive Destinatario
  | executado
  | ordemDoOrgaoDeExecucao
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 a) and n.º 2 (vigor 1900-01-01). Whether a payment discharges the debtor of the seized income: once notified, not if made to the person under execution; a deposit to the order of the enforcement body does (228 n.º 2). `none`: payment to that person before the notification, not ruled here. -/
def pagamentoDesonera (notificado : Bool) : Destinatario → Option Bool
  | .ordemDoOrgaoDeExecucao => some true
  | .executado => if notificado then some false else none

inductive BemProdutivo
  /-- `findouEntretanto`: the lease in force at the seizure has since ended. A vacant part of a building is
  treated as a separate asset. -/
  | predio (arrendadoNaPenhora findouEntretanto : Bool)
  /-- Commercial or industrial establishment whose right of exploitation was seized. -/
  | estabelecimento (paralisado : Bool)
  | concessaoMineira (paralisada : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 b) and d) (vigor 1900-01-01). When the asset must be let, or its exploitation assigned, within the proceedings. -/
def BemProdutivo.cedidoNoProcesso : BemProdutivo → Bool
  | .predio arrendado findou => !arrendado || findou
  | .estabelecimento p => p
  | .concessaoMineira p => p

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 b) and d) (vigor 1900-01-01). Valid lease or assignment: asset that must be let, best bid, term of at most one year; a renewal (a further term of at most one year) only while the execution is unpaid. -/
def cedenciaValida (b : BemProdutivo) (propostas : List Cents) (aceite : Cents) (inicio fim : Date)
    (renovacao execucaoPaga : Bool) : Bool :=
  b.cedidoNoProcesso && propostas.contains aceite && propostas.all (fun p => decide (p ≤ aceite)) &&
    decide (inicio ≤ fim) && decide (fim ≤ addMonths inicio 12) && (!renovacao || !execucaoPaga)

inductive Predio
  | rustico
  | urbano
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 c) (vigor 1900-01-01). Monthly rent attributed to an unseizable property occupied free of charge, times 720: 1/240 of the patrimonial value if rustic (3/720), 1/180 if urban (4/720); `none` outside that case. -/
def rendaMensalAtribuida720 (impenhoravel ocupadoGratuitamente : Bool) (p : Predio) (valorPatrimonial : Cents) :
    Option Cents :=
  if impenhoravel && ocupadoGratuitamente then
    some (match p with | .rustico => 3 * valorPatrimonial | .urbano => 4 * valorPatrimonial)
  else none

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 e) (vigor 1900-01-01). The right to exploit a mining concession can be seized only with the authorization of the competent minister; other establishments need none. -/
def penhoraDaExploracaoPossivel (b : BemProdutivo) (autorizacaoMinisterial : Bool) : Bool :=
  match b with
  | .concessaoMineira _ => autorizacaoMinisterial
  | _ => true

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 e) (vigor 1900-01-01). Last day for the minister to grant the authorization: 30 days, counted from the request. -/
def limiteAutorizacaoMineira (c : Contagem) (pedido : Nat) : Nat := c pedido 30

structure Rendimento where
  vencimento : Nat
  valor : Nat
  depositado : Nat

/-- Source: DL 433/1999 [anexo] art. 229 n.º 1 f) (vigor 1900-01-01). Amount for which the debtor of the seized income is executed in the same proceedings: what fell due before `hoje` and was not deposited. -/
def executadoPorNaoDeposito (rs : List Rendimento) (hoje : Nat) : Nat :=
  ((rs.filter (fun r => decide (r.vencimento < hoje))).map (fun r => r.valor - r.depositado)).sum

/-! ## Artigo 230.º: movables subject to registration -/

/-- Source: DL 433/1999 [anexo] art. 230 n.os 1 and 2 (vigor 2005-01-01). For movables subject to registration: the enforcement body requests it immediately, and within 15 days of the request the registry both registers and sends the certificate and the certificate of encumbrances. -/
def registoMovelConforme (c : Contagem) (sujeitaARegisto requeridoDeImediato : Bool)
    (pedido registo remessaDocumentos : Nat) : Bool :=
  !sujeitaARegisto || (requeridoDeImediato && emPrazo c pedido 15 registo && emPrazo c pedido 15 remessaDocumentos)

/-! ## Artigo 231.º: immovables -/

structure ComunicacaoPenhora where
  predio : Nat
  /-- All elements of the caderneta predial, or direct consultation of the computerised matriz (n.º 2). -/
  cadernetaOuConsulta : Bool
  identificacaoDevedor : Bool
  valorDivida : Bool
  numeroProcesso : Bool
  numeroPenhora : Bool
  /-- Qualified electronic signature of the head of the enforcement body (n.º 3). -/
  assinaturaQualificada : Bool

/-- Source: DL 433/1999 [anexo] art. 231 n.os 1, 2 and 3 (vigor 2016-05-24). Required content of a communication to the land registry. -/
def ComunicacaoPenhora.completa (m : ComunicacaoPenhora) : Bool :=
  m.cadernetaOuConsulta && m.identificacaoDevedor && m.valorDivida && m.numeroProcesso && m.numeroPenhora &&
    m.assinaturaQualificada

/-- Source: DL 433/1999 [anexo] art. 231 n.º 1 (vigor 2016-05-24). The seizure is made by one complete communication for each property. -/
def comunicacoesConformes (predios : List Nat) (ms : List ComunicacaoPenhora) : Bool :=
  predios.all (fun p => (ms.filter (fun m => m.predio == p)).length == 1) &&
    ms.all (fun m => predios.contains m.predio && m.completa)

/-- Source: DL 433/1999 [anexo] art. 231 n.º 1 a) (vigor 2016-05-24). Registration within at most five days, counted from the communication. -/
def registoImovelEmPrazo (c : Contagem) (comunicacao registo : Nat) : Bool := emPrazo c comunicacao 5 registo

inductive DepositarioImovel
  | funcionarioDaAT
  | proprioExecutado (pessoaColetiva : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 231 n.º 1 c) (vigor 2016-05-24). The depositary is appointed after the registration, by registered letter with acknowledgment of receipt; a tax official, the person under execution (natural or legal person) or anyone else may be chosen. -/
def nomeacaoDepositarioValida (registoEfetuado cartaRegistadaComAviso : Bool) : DepositarioImovel → Bool
  | .funcionarioDaAT | .proprioExecutado _ | .outro => registoEfetuado && cartaRegistadaComAviso

/-! ## Artigo 232.º: right to undivided goods -/

/-- Source: DL 433/1999 [anexo] art. 232 (vigor 1900-01-01). Content of the record of seizure: the share of the person under execution, the goods if determined, and the co-owners. -/
def autoBensIndivisosCompleto (indicaQuota bensDeterminados identificaBens identificaCondominos : Bool) : Bool :=
  indicaQuota && (!bensDeterminados || identificaBens) && identificaCondominos

inductive DepositarioIndiviso
  | administradorDosBens
  | proprioExecutado
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 232 a) (vigor 1900-01-01). The official must prefer the administrator of the goods if there is one; failing him, the choice is free and may fall on the person under execution. -/
def depositarioIndivisoAdmissivel (haAdministrador : Bool) : DepositarioIndiviso → Bool
  | .administradorDosBens => haAdministrador
  | .proprioExecutado | .outro => !haAdministrador

/-- Source: DL 433/1999 [anexo] art. 232 c) (vigor 1900-01-01). The execution may be suspended, for at most one year, when the right to an undivided inheritance was seized and inventory proceedings are pending. -/
def suspensaoPorInventario (direitoAHerancaIndivisa inventarioPendente : Bool) (inicio fim : Date) : Bool :=
  direitoAHerancaIndivisa && inventarioPendente && decide (inicio ≤ fim) && decide (fim ≤ addMonths inicio 12)

/-- Source: DL 433/1999 [anexo] art. 232 d) (vigor 1900-01-01). What is seized: the right until the partition, and from then on, without any further act, the goods allotted to the person under execution. -/
def objetoPenhorado {β : Type} (bensAdjudicados : Option (List β)) : Unit ⊕ List β :=
  match bensAdjudicados with
  | none => .inl ()
  | some bs => .inr bs

/-! ## Artigo 235.º: lifting of the seizure -/

inductive MeioImpugnatorio
  | reclamacaoGraciosa
  | impugnacaoOuOposicao
  deriving DecidableEq, Repr

structure MeioPendente where
  meio : MeioImpugnatorio
  apresentado : Date
  /-- Expert evidence was used. -/
  provaPericial : Bool
  /-- Date of the decision (in first instance, for judicial means), if any. -/
  decidido : Option Date
  atrasoImputavelAoInteressado : Bool
  /-- The interested party asked for the lapse in the file. -/
  requerimento : Bool
  /-- Months for which the court reasonedly kept the guarantee (183-A n.º 3). -/
  mesesDeManutencao : Nat

/-- Source: DL 433/1999 [anexo] art. 183-A n.os 1, 3 and 4 (vigor 2021-02-27). End of the period for a decision: one year for the reclamação graciosa, four for judicial means, plus six months with expert evidence; for judicial means the court may add up to two years. -/
def MeioPendente.limite (m : MeioPendente) : Date :=
  match m.meio with
  | .reclamacaoGraciosa => guaranteeLapseRG m.apresentado m.provaPericial
  | .impugnacaoOuOposicao =>
      addMonths m.apresentado (48 + (if m.provaPericial then 6 else 0) + min m.mesesDeManutencao 24)

/-- Source: DL 433/1999 [anexo] art. 235 n.º 2 (vigor 2007-01-01). The conditions of 183-A that allow the seizure to be lifted: no decision within the period, a request if the means is judicial, and a delay not attributable to the interested party (183-A n.º 5). -/
def pressupostos183A (m : MeioPendente) (hoje : Date) : Bool :=
  decide (m.limite < hoje) && m.decidido.all (fun d => decide (m.limite < d)) &&
    !m.atrasoImputavelAoInteressado && (m.meio == .reclamacaoGraciosa || m.requerimento)

inductive Requerente
  | executado
  | credor
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 235 n.º 3 (vigor 2007-01-01). The seizure may be lifted, on request of the person under execution or any creditor, when a subrogated third party paid and the proceedings have stood still for more than six months for a reason attributable to that third party. -/
def levantamentoPorInercia (pagaPorSubRogado paragemImputavelAoSubRogado : Bool) (paradoDesde hoje : Date)
    (r : Requerente) : Bool :=
  pagaPorSubRogado && paragemImputavelAoSubRogado && decide (addMonths paradoDesde 6 < hoje) && r != .outro

/-! ## Artigo 237.º: third-party embargos -/

/-- Source: DL 433/1999 [anexo] art. 237 n.os 1 and 3 (vigor 2021-02-27). Embargos can be filed by a third party whose possession, or other right incompatible with the act, is offended, within 30 days from the act or from the day the third party learned of it, and never after the goods were sold. -/
def embargosAdmissiveis (c : Contagem) (terceiro ofendePosseOuDireitoIncompativel : Bool)
    (ato conhecimento : Nat) (venda : Option Nat) (deducao : Nat) : Bool :=
  terceiro && ofendePosseOuDireitoIncompativel && emPrazo c (max ato conhecimento) 30 deducao &&
    venda.all (fun v => decide (deducao ≤ v))

/-- A third party who learns of the offence only after the sale has no day on which embargos are
possible, under any counting method: the sale bar defeats the start of the period at the knowledge. -/
theorem conhecimento_apos_venda_sem_embargos (c : Contagem) (t o : Bool) (ato conh v ded : Nat)
    (h : v < conh) : embargosAdmissiveis c t o ato conh (some v) ded = false := by
  cases hb : embargosAdmissiveis c t o ato conh (some v) ded with
  | false => rfl
  | true =>
    simp [embargosAdmissiveis, emPrazo] at hb
    omega

/-! ## Artigo 239.º: citation of secured creditors and of the spouse -/

/-- Source: DL 433/1999 [anexo] art. 239 n.º 1 (vigor 2012-01-01). The spouse must be cited in the case of 220 (fine or liability of only one spouse, common goods seized) or when immovables or movables subject to registration are seized. -/
def conjugeDeveSerCitado (casado casoDo220 imoveisOuMoveisSujeitosARegisto : Bool) : Bool :=
  casado && (casoDo220 || imoveisOuMoveisSujeitosARegisto)

/-- Source: DL 433/1999 [anexo] art. 239 n.º 1 (vigor 2012-01-01). After the seizure and once the certificate of encumbrances is on file, the execution goes on only if every creditor with a security over the seized goods, and the spouse where due, was cited. -/
def execucaoPodeProsseguir (certidaoDeOnusJunta : Bool) (credoresComGarantiaCitados : List Bool)
    (conjugeDevido conjugeCitado : Bool) : Bool :=
  certidaoDeOnusJunta && credoresComGarantiaCitados.all id && (!conjugeDevido || conjugeCitado)

inductive CredorCitando
  | conhecido
  | desconhecido
  | sucessorDePreferente
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 239 n.º 2 (vigor 2012-01-01). Day on which the citation is complete: unknown creditors and successors of preferential creditors are cited by public notice of 10 days from its posting; the others on the day of the citation itself. -/
def citacaoConcluida (c : Contagem) (cr : CredorCitando) (dia : Nat) : Nat :=
  match cr with
  | .conhecido => dia
  | .desconhecido | .sucessorDePreferente => c dia 10

/-! ## Artigos 240.º and 241.º: claims of creditors and of the State -/

/-- Source: DL 433/1999 [anexo] art. 240 n.º 3 (vigor 2007-01-01). Creditors are called only when the file shows an in rem security. -/
def convocaCredores (constaGarantiaReal : Bool) : Bool := constaGarantiaReal

/-- Source: DL 433/1999 [anexo] art. 240 n.os 1, 2 and 4 (vigor 2007-01-01). Claim in time: a creditor with a security over the seized goods has 15 days from its citation; one not cited may claim spontaneously until the goods are transferred. The debt under execution needs no claim. -/
def reclamacaoCreditoAdmissivel (c : Contagem) (garantiaRealSobreOsBens : Bool) (citacao transmissao : Option Nat)
    (dia : Nat) : Bool :=
  garantiaRealSobreOsBens &&
    match citacao with
    | some cit => emPrazo c cit 15 dia
    | none => transmissao.all (fun t => decide (dia ≤ t))

/-- Source: DL 433/1999 [anexo] art. 241 n.º 1 (vigor 2018-01-01). Literal rule: the regional tax director of the fiscal domicile, where the proceedings do not run there, is cited if the circumstances of 240 n.º 3 are NOT met. Offices are numbered. -/
def citaDiretorRegional (constaGarantiaReal : Bool) (orgaoDoDomicilio orgaoDoProcesso : Nat) : Bool :=
  !convocaCredores constaGarantiaReal && orgaoDoDomicilio != orgaoDoProcesso

/-- Source: DL 433/1999 [anexo] art. 241 n.os 1 and 2 (vigor 2018-01-01). Last day for the certificate of debts to be claimed: 15 days from the citation of another regional office; 10 days from the seizure, with no citation, if the office where the proceedings run must issue it. -/
def limiteCertidao (c : Contagem) (orgaoEmissor orgaoDoProcesso citacao penhora : Nat) : Nat :=
  if orgaoEmissor = orgaoDoProcesso then c penhora 10 else c citacao 15

inductive RespostaDoOrgao
  | certidao
  | oficioSemDividas
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 241 n.º 3 (vigor 2018-01-01), applying art. 80 n.º 2: with no debts, a simple official letter replaces the certificate. -/
def respostaDevida (haDividas : Bool) : RespostaDoOrgao := if haDividas then .certidao else .oficioSemDividas

/-- **Finding (depends on reading 241 n.º 1 literally, "circumstances of n.º 3" = a security is on file).** The two
steps then exclude each other: whenever creditors are called, no tax director is cited for the State's claims, and
whenever one is cited, no creditors are called. -/
theorem convocacao_e_citacao_do_estado_incompativeis (g : Bool) (dom proc : Nat) :
    (convocaCredores g && citaDiretorRegional g dom proc) = false := by
  cases g <;> simp [convocaCredores, citaDiretorRegional]

structure Penhora2005 where
  apenasVencimentosOuPensoes : Bool
  dinheiroOuMoveisSujeitosARegisto : Bool
  constaGarantiaReal : Bool
  dividaCents : Nat
  ucCents : Nat

/-- Source: Lei 55-B/2004 [decreto] art. 41 (vigor 1900-01-01). Former text of 240 n.º 3, replaced by Lei 53-A/2006: the body may skip the call of creditors if only salaries or pensions were seized, or if money or registrable movables were, no security is on file and the debt is under 250 UC. -/
def circunstancias240_2005 (p : Penhora2005) : Bool :=
  p.apenasVencimentosOuPensoes ||
    (p.dinheiroOuMoveisSujeitosARegisto && !p.constaGarantiaReal && decide (p.dividaCents < 250 * p.ucCents))

/-- The condition of 241 n.º 1, "Se não se verificarem as circunstâncias", applied to the former 240 n.º 3.
The "não" was already in the text of 241 n.º 1 given by Lei 109-B/2001, art. 50. -/
def citaDiretorRegional2005 (p : Penhora2005) (orgaoDoDomicilio orgaoDoProcesso : Nat) : Bool :=
  !circunstancias240_2005 p && orgaoDoDomicilio != orgaoDoProcesso

/-- Under the former text a file showing a security, unless only salaries or pensions were seized, led to both
steps: the call of creditors could not be skipped and the tax office of the domicile was cited. The text in
force calls the creditors and drops the citation in the same file. -/
theorem redacao_2005_alinhada (p : Penhora2005) (dom proc : Nat) (hd : dom ≠ proc)
    (h1 : p.apenasVencimentosOuPensoes = false) (hg : p.constaGarantiaReal = true) :
    circunstancias240_2005 p = false ∧ citaDiretorRegional2005 p dom proc = true ∧
      convocaCredores p.constaGarantiaReal = true ∧ citaDiretorRegional p.constaGarantiaReal dom proc = false := by
  simp [circunstancias240_2005, citaDiretorRegional2005, convocaCredores, citaDiretorRegional, h1, hg, hd]

/-! ## Artigo 244.º: when the sale may take place -/

/-- Which taxable values fall in the "taxa máxima" of IMT at the moment of the seizure. -/
abbrev EscalaoMaximo := Int → Bool

/-- Source: DL 287/2003 [anexo2] art. 17 n.º 1 a) and b) (vigor 2026-05-25). Reading 1 of "taxa máxima": the last bracket, 7,5 % on the whole value, above 1 150 853 €. -/
def ultimoEscalao : EscalaoMaximo := fun v => decide (Law.IMT.t75 < v)

/-- Source: DL 287/2003 [anexo2] art. 17 n.º 1 a) and b) (vigor 2026-05-25). Reading 2: the highest percentage printed in the table, the marginal 8 % from 330 539 € to 660 982 €. -/
def percentagemMaisAlta : EscalaoMaximo :=
  fun v => decide (Law.IMT.l4 < v) && decide (v ≤ Law.IMT.tableA.t6)

structure Imovel where
  destinoExclusivoHPP : Bool
  /-- The home of the debtor or of the debtor's household is actually used as such. -/
  afetacaoEfetiva : Bool
  /-- Taxable value in cents, at the moment of the seizure (n.º 3). -/
  valorTributavel : Int

/-- The home described in art. 244 n.º 2, whatever its value. -/
def Imovel.casaPropria (i : Imovel) : Bool := i.destinoExclusivoHPP && i.afetacaoEfetiva

/-- Source: DL 433/1999 [anexo] art. 244 n.os 2, 3 and 6 (vigor 2021-07-01). The home cannot be sold, unless its taxable value falls in the top IMT rate at the seizure or the person under execution asked for the impediment to end. -/
def impedimentoN2 (e : EscalaoMaximo) (i : Imovel) (renuncia : Bool) : Bool :=
  i.casaPropria && !e i.valorTributavel && !renuncia

/-- Source: DL 433/1999 [anexo] art. 244 n.º 4 (vigor 2021-07-01). A home in the top IMT rate can only be sold one year after the end of the period for voluntary payment of the oldest debt. -/
def impedimentoN4 (e : EscalaoMaximo) (i : Imovel) (fimPagamentoVoluntario dia : Date) : Bool :=
  i.casaPropria && e i.valorTributavel && !decide (addMonths fimPagamentoVoluntario 12 < dia)

/-- Source: DL 433/1999 [anexo] art. 244 n.os 1 to 4, 6 and 7 (vigor 2021-07-01). The sale may take place on `dia`: after the period for claims, with neither impediment for homes, and not suspended by a reasoned decision in the interest of the execution. -/
def vendaPossivel (e : EscalaoMaximo) (i : Imovel) (fimReclamacoes fimPagamentoVoluntario dia : Date)
    (renuncia decisaoFundamentadaDeSuspensao interesseDaExecucao : Bool) : Bool :=
  decide (fimReclamacoes < dia) && !impedimentoN2 e i renuncia && !impedimentoN4 e i fimPagamentoVoluntario dia &&
    !(decisaoFundamentadaDeSuspensao && interesseDaExecucao)

/-- **Finding.** No value falls in the "taxa máxima" under both readings. -/
theorem taxa_maxima_leituras_disjuntas (v : Int) : (ultimoEscalao v && percentagemMaisAlta v) = false := by
  simp only [ultimoEscalao, percentagemMaisAlta, Law.IMT.t75, Law.IMT.l4, Law.IMT.tableA]
  by_cases h : (115085300 : Int) < v
  · have : ¬ v ≤ 66098200 := by omega
    simp [this]
  · simp [h]

/-- **Finding.** Under reading 2 the protection is not monotone: homes above 330 539 € and up to 660 982 € lose
it, while every dearer home keeps the full bar on the sale. -/
theorem percentagem_nao_monotona (i : Imovel) (hc : i.casaPropria = true) :
    (33053900 < i.valorTributavel → i.valorTributavel ≤ 66098200 →
      impedimentoN2 percentagemMaisAlta i false = false) ∧
    (66098200 < i.valorTributavel → impedimentoN2 percentagemMaisAlta i false = true) := by
  simp only [impedimentoN2, percentagemMaisAlta, Law.IMT.l4, Law.IMT.tableA, hc]
  refine ⟨fun h1 h2 => by simp [h1, h2], fun h => ?_⟩
  have : ¬ i.valorTributavel ≤ 66098200 := by omega
  simp [this]

/-- The request of n.º 6 lifts only the bar of n.º 2. With it, a protected home may be sold as soon as the period
for claims ends, while a home in the top bracket still waits out the year of n.º 4. -/
theorem renuncia_nao_encurta_o_ano (e : EscalaoMaximo) (i : Imovel) (fr fp dia : Date) (hr : fr < dia)
    (hc : i.casaPropria = true) (hd : ¬ addMonths fp 12 < dia) :
    vendaPossivel e i fr fp dia true false false = !e i.valorTributavel := by
  cases h : e i.valorTributavel <;> simp [vendaPossivel, impedimentoN2, impedimentoN4, hr, hc, hd, h]

/-- Source: DL 433/1999 [anexo] art. 244 n.º 5 (vigor 2021-07-01). Whether the seizure of the home counts for 217 (seize only what suffices), read literally: it does not while the impediment "previsto no número anterior", n.º 4, lasts. The seizure and sale of other goods may go on in any case. -/
def releva217Literal (e : EscalaoMaximo) (i : Imovel) (fimPagamentoVoluntario dia : Date) : Bool :=
  !impedimentoN4 e i fimPagamentoVoluntario dia

/-- The same, reading the reference as covering also the bar of n.º 2. -/
def releva217Sistematica (e : EscalaoMaximo) (i : Imovel) (renuncia : Bool) (fimPagamentoVoluntario dia : Date) : Bool :=
  !impedimentoN4 e i fimPagamentoVoluntario dia && !impedimentoN2 e i renuncia

/-- The readings differ exactly for the homes that cannot be sold under n.º 2. -/
theorem leituras_217 (e : EscalaoMaximo) (i : Imovel) (r : Bool) (fp dia : Date) :
    releva217Literal e i fp dia ≠ releva217Sistematica e i r fp dia ↔ impedimentoN2 e i r = true := by
  simp only [releva217Literal, releva217Sistematica, impedimentoN2, impedimentoN4]
  cases i.casaPropria <;> cases e i.valorTributavel <;> cases r <;> simp

/-! ## Artigo 251.º: place of the bids and of the sale; mining concessions -/

inductive EntregaProposta
  | emMao (orgao : Nat)
  /-- By electronic transmission; `conformePortaria`: under the ministerial order. -/
  | eletronica (conformePortaria : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 251 n.os 1 and 2 (vigor 2007-01-01). Bids are delivered at the enforcement body where the sale takes place, or sent electronically as the ministerial order provides. -/
def entregaAdmissivel (orgaoDaVenda : Nat) : EntregaProposta → Bool
  | .emMao o => o == orgaoDaVenda
  | .eletronica conforme => conforme

/-- Source: DL 433/1999 [anexo] art. 251 n.º 3 (vigor 2007-01-01). A mining concession, treated as an immovable, that covers several municipalities is sold at the enforcement body of the area with the largest part of the exploitation. Each pair: body, share of the exploitation in its area. -/
def orgaoDaVendaDaConcessao (areas : List (Nat × Nat)) (orgao : Nat) : Bool :=
  areas.any (fun a => a.1 == orgao && areas.all (fun b => decide (b.2 ≤ a.2)))

/-- Source: DL 433/1999 [anexo] art. 251 n.º 4 (vigor 2007-01-01). The sale of a mining concession is valid only with the express authorization of the minister, requested by the buyer within 60 days after the sale. -/
def vendaDaConcessaoValida (c : Contagem) (venda : Nat) (requerimentoDoAdquirente : Option Nat)
    (autorizacaoExpressa : Bool) : Bool :=
  autorizacaoExpressa && requerimentoDoAdquirente.any (fun d => emPrazo c venda 60 d)

/-! ## Artigo 257.º: annulment of the sale -/

inductive FundamentoAnulacao
  | onusReal (tomadoEmConsideracao caducado : Bool)
  /-- Error about the object transmitted (`sobreOObjeto`), or about its qualities through non-conformity with what
  was announced (`faltaDeConformidadeComOAnunciado`). Either one gives the 90 days of n.º 1 a). -/
  | erro (sobreOObjeto faltaDeConformidadeComOAnunciado : Bool)
  /-- Ground of opposition to the execution raised by the person under execution. -/
  | oposicao (naoPodeApresentarNoPrazoDo203 : Bool)
  /-- Other cases of the CPC; `cabeNaOposicao`: the reason is also a ground of opposition. -/
  | outroDoCPC (cabeNaOposicao : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 257 n.º 1 (vigor 2012-01-01). Days to request the annulment: 90 for an in rem encumbrance not considered and not lapsed, or error from non-conformity with the notice; 30 for a ground of opposition that could not be raised in the period of 203 n.º 1 a); 15 for the other cases of the CPC. `none`: conditions of the alínea not met. -/
def FundamentoAnulacao.dias : FundamentoAnulacao → Option Nat
  | .onusReal considerado caducado => if !considerado && !caducado then some 90 else none
  | .erro objeto falta => if objeto || falta then some 90 else none
  | .oposicao naoPode => if naoPode then some 30 else none
  | .outroDoCPC _ => some 15

/-- Whether the reason is also a ground of opposition to the execution (n.º 3). -/
def FundamentoAnulacao.cabeNaOposicao : FundamentoAnulacao → Bool
  | .oposicao _ => true
  | .outroDoCPC b => b
  | _ => false

/-- Source: DL 433/1999 [anexo] art. 257 n.º 2 (vigor 2012-01-01). Start of the period: the res judicata of the action of n.º 3 if there was one; else the sale, or the later day on which the applicant proves having learned of the fact. -/
def inicioAnulacao (venda : Nat) (conhecimentoProvado transitoDaAcao : Option Nat) : Nat :=
  match transitoDaAcao with
  | some t => t
  | none => max venda (conhecimentoProvado.getD venda)

/-- Source: DL 433/1999 [anexo] art. 257 n.º 3 (vigor 2012-01-01). Days by which the action of n.º 3, pending from `acao.1` to its decision on `acao.2`, suspends the period: only that of n.º 1 c), when the reason is a ground of opposition and the action is brought before the 15 days end. -/
def diasSuspensos (c : Contagem) (f : FundamentoAnulacao) (inicio : Nat) (acao : Option (Nat × Nat)) : Nat :=
  match f, acao with
  | .outroDoCPC true, some (a, d) => if max a inicio ≤ c inicio 15 then d - max a inicio else 0
  | _, _ => 0

/-- Source: DL 433/1999 [anexo] art. 257 n.os 1, 2 and 3 (vigor 2012-01-01). Last day to request the annulment. -/
def limitePedidoAnulacao (c : Contagem) (f : FundamentoAnulacao) (venda : Nat)
    (conhecimentoProvado transitoDaAcao : Option Nat) (acao : Option (Nat × Nat)) : Option Nat :=
  let i := inicioAnulacao venda conhecimentoProvado transitoDaAcao
  f.dias.map (fun k => c i (k + diasSuspensos c f i acao))

/-- Source: DL 433/1999 [anexo] art. 257 n.º 3 (vigor 2012-01-01). If the reason is a ground of opposition, the sale can be annulled only once the right has been recognised under the Code. -/
def anulacaoPodeSerDecretada (f : FundamentoAnulacao) (direitoReconhecido : Bool) : Bool :=
  f.dias.isSome && (!f.cabeNaOposicao || direitoReconhecido)

/-- When the period starts at the res judicata of the action (n.º 2), the suspension of n.º 3 adds nothing. -/
theorem suspensao_sem_efeito_apos_transito (c : Contagem) (f : FundamentoAnulacao) (venda : Nat)
    (con : Option Nat) (a d t : Nat) (h : d ≤ t) :
    limitePedidoAnulacao c f venda con (some t) (some (a, d)) = limitePedidoAnulacao c f venda con (some t) none := by
  have hs : diasSuspensos c f t (some (a, d)) = diasSuspensos c f t none := by
    rcases f with _ | _ | _ | (_ | _) <;> simp only [diasSuspensos]
    split <;> omega
  simp [limitePedidoAnulacao, inicioAnulacao, hs]

inductive ResultadoPedido
  | pendente
  | deferido
  | indeferido
  | indeferimentoTacito
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 257 n.os 4 and 5 (vigor 2012-01-01). State of the request on `hoje`: the regional office grants or refuses it within at most 45 days; once they pass with no express decision it is deemed refused, and a later decision does not undo that here. -/
def resultadoDoPedido (c : Contagem) (pedido : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : ResultadoPedido :=
  match decisao.filter (fun d => decide (d.1 ≤ c pedido 45) && decide (d.1 ≤ hoje)) with
  | some (_, defere) => if defere then .deferido else .indeferido
  | none => if c pedido 45 < hoje then .indeferimentoTacito else .pendente

/-- Source: DL 433/1999 [anexo] art. 257 n.º 4 (vigor 2012-01-01). All those interested in the sale are heard in the period of 60 LGT: 15 days, which the administration may extend to at most 25 (DL 398/1998 [anexo] art. 60 n.º 6). -/
def audicaoDosInteressadosConforme (todosOuvidos : Bool) (diasConcedidos : Nat) : Bool :=
  todosOuvidos && decide (15 ≤ diasConcedidos) && decide (diasConcedidos ≤ 25)

/-- Source: DL 433/1999 [anexo] art. 257 n.º 6 (vigor 2012-01-01). Last day to notify an express decision to all interested parties: 10 days; a tacit refusal has no notification. -/
def limiteNotificacaoDecisao (c : Contagem) (r : ResultadoPedido) (decisao : Nat) : Option Nat :=
  match r with
  | .deferido | .indeferido => some (c decisao 10)
  | .pendente | .indeferimentoTacito => none

/-- Source: DL 433/1999 [anexo] art. 257 n.º 7 (vigor 2012-01-01). The reclamação of 276 lies against any decision on the request, express or tacit. -/
def ResultadoPedido.reclamavel : ResultadoPedido → Bool
  | .pendente => false
  | .deferido | .indeferido | .indeferimentoTacito => true

/-! ## Artigos 267.º and 269.º: voluntary payment -/

/-- Source: DL 433/1999 [anexo] art. 267 n.º 1 (vigor 1900-01-01). When payment is requested at the body that issued the carta precatória, it orders the deposit of the amount it considers enough for the debt and the additions (`quantiaReputadaSuficiente`, its own estimate). -/
def depositoOrdenado (requeridoNoDeprecante : Bool) (quantiaReputadaSuficiente : Cents) : Option Cents :=
  if requeridoNoDeprecante then some quantiaReputadaSuficiente else none

/-- Source: DL 433/1999 [anexo] art. 267 n.º 2 (vigor 1900-01-01). Once the deposit is made the return of the carta precatória is requested at once, and within 24 hours of receiving it the official counts the proceedings and issues the payment slip. Times in hours. -/
def guiaEmPrazo (depositoEfetuado devolucaoPedidaDeImediato : Bool) (recebidaACarta emissaoDaGuia : Nat) : Bool :=
  depositoEfetuado && devolucaoPedidaDeImediato && decide (recebidaACarta ≤ emissaoDaGuia) &&
    decide (emissaoDaGuia ≤ recebidaACarta + 24)

/-- Source: DL 433/1999 [anexo] art. 269 n.os 1 and 2 (vigor 2016-03-31). The execution ends with the voluntary payment of the amount owed; also when, after full payment of the debt and additions according to the document of full payment, default interest or costs turn out to be owed, if together they do not exceed 10 €. -/
def execucaoExtinta (pagamentoVoluntarioIntegral conformeDocumentoDePagamentoIntegral : Bool)
    (jurosDeMoraEmFalta custasEmFalta : Nat) : Bool :=
  pagamentoVoluntarioIntegral &&
    (decide (jurosDeMoraEmFalta + custasEmFalta = 0) ||
      (conformeDocumentoDePagamentoIntegral && decide (jurosDeMoraEmFalta + custasEmFalta ≤ 1000)))

/-- Source: DL 433/1999 [anexo] art. 269 n.º 3 (vigor 2016-03-31). Interest and costs still owed: none once the execution is extinguished under n.º 2; otherwise all of them, with no deduction of 10 €. -/
def acessoriosAindaDevidos (pagamentoVoluntarioIntegral conformeDocumento : Bool) (juros custas : Nat) : Nat :=
  if execucaoExtinta pagamentoVoluntarioIntegral conformeDocumento juros custas then 0 else juros + custas

/-! ## Artigos 277.º and 278.º: reclamação against acts of the enforcement body -/

/-- Source: DL 433/1999 [anexo] art. 277 n.º 1 (vigor 2002-01-01). The reclamação is filed within 10 days after the notification of the decision and states its grounds and conclusions. -/
def reclamacaoTempestiva (c : Contagem) (notificacao apresentacao : Nat) (indicaFundamentosEConclusoes : Bool) : Bool :=
  emPrazo c notificacao 10 apresentacao && indicaFundamentosEConclusoes

/-- Source: DL 433/1999 [anexo] art. 277 n.os 2 and 3 (vigor 2002-01-01). Last day for the act to be revoked: 10 days, or 30 if it came from a body other than the enforcement body. -/
def limiteRevogacao (c : Contagem) (apresentacao : Nat) (atoDeEntidadeDiversa : Bool) : Nat :=
  c apresentacao (if atoDeEntidadeDiversa then 30 else 10)

inductive Ilegalidade
  | penhoraInadmissivelOuExcessiva
  | penhoraImediataDeBensSubsidiarios
  | bensQueNaoRespondemPelaDivida
  | garantiaIndevidaOuSuperiorADevida
  | erroNaVerificacaoOuGraduacaoDeCreditos
  | faltaDeFundamentacaoDaApensacao
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 278 n.º 3 (vigor 2021-02-27). The reclamação goes up at once when based on irreparable harm caused by one of the illegalities of a) to f). -/
def subidaImediata (prejuizoIrreparavel : Bool) (i : Ilegalidade) : Bool := prejuizoIrreparavel && i != .outra

/-- Source: DL 433/1999 [anexo] art. 278 n.os 1 and 3 (vigor 2021-02-27). When the court may hear it: only after the seizure and the sale, when the file is finally sent to it, unless n.º 3 applies. -/
def tribunalConhece (penhoraEVendaRealizadas remetidoAFinal imediata : Bool) : Bool :=
  imediata || (penhoraEVendaRealizadas && remetidoAFinal)

/-- Source: DL 433/1999 [anexo] art. 278 n.º 2 (vigor 2021-02-27). Last days for the answer of the Fazenda Pública and the opinion of the Ministério Público: 8 days each. -/
def limitesResposta (c : Contagem) (notificacaoFazenda vistaMP : Nat) : Nat × Nat :=
  (c notificacaoFazenda 8, c vistaMP 8)

/-- Source: DL 433/1999 [anexo] art. 278 n.º 4 (vigor 2021-02-27). In the case of n.º 3 and if the act is not revoked under 277 n.os 2 and 3, last day to send the reclamação up: eight days after the period to revoke; `none` if n.º 4 does not apply. -/
def limiteSubida (c : Contagem) (apresentacao : Nat) (entidadeDiversa imediata revogado : Bool) : Option Nat :=
  if imediata && !revogado then some (c (limiteRevogacao c apresentacao entidadeDiversa) 8) else none

/-- If the eight days of 278 n.º 4 ran from the filing instead, they would never end after the period in which
the act may still be revoked, for either body and under any regular count. -/
theorem subida_desde_entrega_antecede (c : Contagem) (hc : c.Regular) (a : Nat) (ed : Bool) :
    c a 8 ≤ limiteRevogacao c a ed := by
  cases ed
  · exact hc.mono a (by decide)
  · exact hc.mono a (by decide)

/-- Source: DL 433/1999 [anexo] art. 278 n.º 6 (vigor 2021-02-27). The reclamação of n.º 3 suspends the effects of the act and follows the rules of urgent proceedings. -/
def suspendeAtoEUrgente (imediata : Bool) : Bool := imediata

/-- Source: DL 433/1999 [anexo] art. 278 n.º 7 (vigor 2021-02-27). Bad faith, for the pecuniary sanction: the request of n.º 3 without any reasonable ground. -/
def maFe (pedidoDoN3 algumFundamentoRazoavel : Bool) : Bool := pedidoDoN3 && !algumFundamentoRazoavel

inductive ObjetoReclamacao
  /-- Matter that affects the whole course of the execution. -/
  | totalidade
  /-- Matter that concerns only part of it. -/
  | parte
  deriving DecidableEq, Repr

inductive SuspensaoExecucao
  | nenhuma
  | apenasParte
  | total
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 278 n.os 8 and 9 (vigor 2021-02-27). Once sent to the tax court and until the case is decided, the execution is suspended: as a whole if the matter affects all of it, otherwise only for the part concerned. -/
def suspensaoDaExecucao (remetidaAoTribunal decidida : Bool) (o : ObjetoReclamacao) : SuspensaoExecucao :=
  if remetidaAoTribunal && !decidida then
    match o with | .totalidade => .total | .parte => .apenasParte
  else .nenhuma

/-! ## Artigo 284.º: appeal to unify case law -/

inductive TribunalSuperior
  | tca
  | sta
  deriving DecidableEq, Repr

structure Acordao where
  tribunal : TribunalSuperior
  /-- Day it was given. -/
  proferido : Nat

/-- Source: DL 433/1999 [anexo] art. 284 n.º 1 a) and b) (vigor 2019-11-16). Pairs that may be contradictory: a judgment of a TCA against an earlier one of the same or another TCA or of the STA; or two judgments of the STA. -/
def parRelevante (impugnado outro : Acordao) : Bool :=
  match impugnado.tribunal, outro.tribunal with
  | .tca, _ => decide (outro.proferido < impugnado.proferido)
  | .sta, .sta => true
  | .sta, .tca => false

/-- Source: DL 433/1999 [anexo] art. 284 n.os 1, 2 and 3 (vigor 2019-11-16). Admissibility: contradiction on the same fundamental question of law between a relevant pair, request by a party or the Ministério Público within 30 days of the res judicata, allegation identifying precisely the contradiction and the infringement, and a challenged judgment that does not follow the latest settled case law of the STA. -/
def recursoUniformizacaoAdmissivel (c : Contagem) (impugnado outro : Acordao)
    (contradicaoSobreAMesmaQuestao recorrenteParteOuMP alegacaoPrecisa deAcordoComJurisprudenciaConsolidada : Bool)
    (transito pedido : Nat) : Bool :=
  parRelevante impugnado outro && contradicaoSobreAMesmaQuestao && recorrenteParteOuMP &&
    emPrazo c transito 30 pedido && alegacaoPrecisa && !deAcordoComJurisprudenciaConsolidada

inductive EfeitoUniformizacao
  /-- The contradiction is not found. -/
  | nenhum
  /-- The judgment is annulled and replaced by a decision of the disputed question. -/
  | anulaESubstitui
  /-- Only a judgment unifying case law, with no influence on the decision of the case. -/
  | apenasUniformiza
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 284 n.os 6 and 7 (vigor 2019-11-16). Effect of the decision on the challenged judgment: when the contradiction is found it is annulled and replaced, except in the appeal the Ministério Público must bring although not a party. -/
def efeitoUniformizacao (contradicaoVerificada interpostoPeloMPNaoParte : Bool) : EfeitoUniformizacao :=
  if interpostoPeloMPNaoParte then .apenasUniformiza
  else if contradicaoVerificada then .anulaESubstitui else .nenhum

/-- Source: DL 433/1999 [anexo] art. 284 n.º 5 (vigor 2019-11-16). Decisions earlier than the challenged one, and the legal situations they created, are not affected when the appeal succeeds; `false` = not affected. -/
def podeSerAfetada (decisao impugnada : Nat) : Bool := !decide (decisao < impugnada)

/-! ## Artigos 288.º and 289.º: judgment of appeals -/

/-- Source: DL 433/1999 [anexo] art. 288 n.os 1 and 2 (vigor 2019-11-16). Day the file goes to the reporting judge: with the opinion of the Ministério Público, or when its 20 days have run out. -/
def conclusaoAoRelator (c : Contagem) (vista : Nat) (parecer : Option Nat) : Nat :=
  match parecer with
  | some p => min p (c vista 20)
  | none => c vista 20

inductive Presidente
  | doSTA
  | doTCA
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 289 n.º 1 (vigor 2019-11-16). The president of the STA or of the TCA may have all the judges of the section decide an appeal when needed or convenient for uniform case law. -/
def podeDeterminarJulgamentoAmpliado (p : Presidente) (necessarioOuConvenienteAUniformidade : Bool) : Bool :=
  p != .outro && necessarioOuConvenienteAUniformidade

/-- Source: DL 433/1999 [anexo] art. 289 n.º 1 (vigor 2019-11-16). Quorum: two thirds of the judges of the section. -/
def quorumAmpliado (juizesDaSeccao presentes : Nat) : Bool := decide (2 * juizesDaSeccao ≤ 3 * presentes)

/-- The least number of judges that forms the quorum is two thirds rounded up. -/
theorem quorum_minimo (n p : Nat) : quorumAmpliado n p = true ↔ (2 * n + 2) / 3 ≤ p := by
  simp only [quorumAmpliado, decide_eq_true_eq]; omega

inductive Proponente
  | parte
  | relator
  | adjunto
  deriving DecidableEq, Repr

inductive Iniciativa
  | faculdade
  | dever
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 289 n.º 2 (vigor 2019-11-16). Parties may ask for the enlarged judgment; the reporting judge or the adjuncts must propose it, namely when a solution opposed to earlier case law, under the same legislation and on the same fundamental question, may prevail (`casoDeProposta`). -/
def iniciativaJulgamentoAmpliado (casoDeProposta : Bool) : Proponente → Option Iniciativa
  | .parte => some .faculdade
  | .relator | .adjunto => if casoDeProposta then some .dever else none

/-- Source: DL 433/1999 [anexo] art. 289 n.º 4 (vigor 2019-11-16). Series of the Diário da República in which the judgment is published: 1.ª for the STA, 2.ª for the TCA. -/
def serieDePublicacao : TribunalSuperior → Nat
  | .sta => 1
  | .tca => 2

/-! ## Artigo 293.º: revision of a final decision -/

/-- Last day to file the request of revision counted from a given fact: 30 days through `c`, or three months for the
Ministério Público (months are counted by `addMonths`, without moving the end to a working day). -/
def limiteDesdeFacto (c : Contagem) (requeridaPeloMP : Bool) (facto : Date) : Nat :=
  if requeridaPeloMP then (addMonths facto 3).toDays else c facto.toDays 30

/-- Source: DL 433/1999 [anexo] art. 293 n.os 1, 3 and 4 (vigor 2019-11-16). Revision in time: a ground of the CPC, at most four years after the decision became final, and request, with its documents, within 30 days (three months for the Ministério Público) of the fact. N.º 3 no longer says which fact (see `factosDoN2`), so `facto`, the fact on which the chosen ground rests, is an interpretation. -/
def revisaoTempestiva (c : Contagem) (fundamentoDoCPC documentacaoJunta requeridaPeloMP : Bool)
    (transito facto pedido : Date) : Bool :=
  fundamentoDoCPC && documentacaoJunta && decide (transito < pedido) && decide (pedido ≤ addMonths transito 48) &&
    decide (facto ≤ pedido) && decide (pedido.toDays ≤ limiteDesdeFacto c requeridaPeloMP facto)

inductive FactoDeRevisao
  | falsidadeDeDocumentoDeclaradaEmJuizo
  | documentoNovo
  | faltaOuNulidadeDaNotificacao
  deriving DecidableEq, Repr

inductive Redacao
  /-- Text of Lei 3-B/2000. -/
  | de2000
  /-- Text in force since Lei 118/2019, which repealed n.º 2. -/
  | vigente
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 68 (vigor 1900-01-01); DL 433/1999 [anexo] art. 293 n.º 2 "(Revogado.)" (vigor 2019-11-16). Facts listed in art. 293 n.º 2 in each version. -/
def factosDoN2 : Redacao → List FactoDeRevisao
  | .de2000 => [.falsidadeDeDocumentoDeclaradaEmJuizo, .documentoNovo, .faltaOuNulidadeDaNotificacao]
  | .vigente => []

/-- Source: DL 433/1999 [anexo] art. 293 n.os 3 and 4 (vigor 2019-11-16). Literal last day to request the revision: it exists only if the fact is one of those "referidos no número anterior". -/
def limiteLiteral (r : Redacao) (c : Contagem) (requeridaPeloMP : Bool) (f : FactoDeRevisao) (dia : Date) : Option Nat :=
  if f ∈ factosDoN2 r then some (limiteDesdeFacto c requeridaPeloMP dia) else none

/-- **Finding.** The text in force gives no starting fact to any request of revision, whoever makes it, while
under the text of 2000 every admissible fact had one. -/
theorem revisao_sem_termo_inicial (c : Contagem) (mp : Bool) (f : FactoDeRevisao) (dia : Date) :
    limiteLiteral .vigente c mp f dia = none ∧
      limiteLiteral .de2000 c mp f dia = some (limiteDesdeFacto c mp dia) := by
  cases f <;> simp [limiteLiteral, factosDoN2]

end Law.Acts.DL_433_1999.P004
