import Law.Common
import Law.Publico.Contratos

/-!
# Decreto-Lei n.º 40-A/2026 (regime excecional pós-tempestade «Kristin») — batch 007

## Articles formalized
All `corpo`: 3, 4, 5, 7, 10, 11, 12, 13, 15, 16, 18, 19, 20, 21, 24, 25, 26, 28,
28-D, 28-E, 28-F, 28-H, 29. Nothing triaged.

## Modelling choices and readings
* Money in cents (`Nat`), prices without VAT. Contract types reuse `Law.Publico.Contratos.Tipo`
  (`obras` = empreitada de obras públicas, `bens _` = locação/aquisição de bens móveis or aquisição de
  serviços); the CCP art. 128 n.º 1 ceilings are `Contratos.simplifiedCap` (read again from the DB).
* Periods "de N dias" are passed as the number of days already elapsed (`Nat`), so the counting method
  of general law is left to the caller. Fixed dates ("até 31 de dezembro de 2026") use `Law.Date`.
  Month periods use `addMonths` (same day N months later, clamped to the month's last day).
* Entry into force: day after publication (DR of 2026-02-13), i.e. 2026-02-14 (art. 29 n.º 1).
  Art. 29 n.º 2 "cessa a sua vigência no prazo de um ano": the act ceases on `fimVigencia` = 2027-02-14.
* Judgment facts (urgency "absolutamente inadiável", "imperiosa necessidade pública", "atividade
  relevante", "comprovada insuficiência de mão-de-obra", "devidamente justificados", ...) are `Bool`
  inputs.
* The date of the calamity declaration is a parameter (`declaracao`). The preamble says that it
  was made by RCM 15-B/2026, «de 30 de janeiro», extended by RCM 15-C/2026, «de 1 de fevereiro»,
  and 24-A/2026, «de 5 de fevereiro», and that the storm was on 28 January. The resolutions are
  not in the DB; 30 and 28 January are tested.
* Art. 7 n.º 2 "informam ... sobre o início dos trabalhos no prazo de um mês" is read as one month from
  the start of works. Art. 18 n.º 1 windows are taken inclusively at both ends (the most generous
  reading), which only makes the gap of the finding smaller.
* Art. 26: CT art. 305 n.º 4 (30 % employer / 70 % social security, read from the DB) is defined locally.
  Shares are milli-percent (`Law.Rate` convention, as `Nat`).
* Art. 24: maxima only. The RGCO art. 17 (read from the DB) supplies the minimum for natural persons
  (€ 3,74) and, through n.º 4 (the act does not distinguish negligence), negligence is capped at half
  of the maximum (compared doubled, to avoid half cents).

## Theorems
* `simplificado_sub_ajusteDireto`, `publicitado_implica_escrito` (art. 3 n.ºs 2–4, 6: every simplified
  contract that must be published on the portal also needs the written stipulation of n.º 4).
* `adiantamento_total_sem_caucao` (art. 3 n.ºs 8–9 vs CCP art. 292 n.º 1).
* `cap5_implicado_por_cap4`, `cap4_mais_restrito` (art. 4 n.º 2 vs art. 5 n.º 2).
* `dl_coima_igual_rgco` (art. 24 repeats the general RGCO maxima).
* `atraso_combinado_9_meses` (arts. 19 + 20 together can delay another contract by 9 months).
* `decisao_28F_pode_preceder_parecer` (arts. 28-F n.º 3 / 28-H).
* `salvaguardas_29_caducam_antes` (art. 29 n.º 2).
* `art18_lacuna`, `art18_lacuna_geral` (finding).

## Findings
* Art. 18 n.º 1: «consideram-se válidos os documentos cuja validade tenha expirado nos 90 dias
  imediatamente anteriores à declaração da situação de calamidade ou que expirem nos 90 dias
  subsequentes à data de entrada em vigor do presente decreto-lei». The first window ends at the
  declaration (30 January 2026, by the preamble) and the second begins at the entry into force (14
  February 2026, art. 29 n.º 1), so documents that expired in between are left out: one expired on
  2026-02-05 is not valid, while one that expired earlier (2026-01-20) or later (2026-02-20) is
  (`art18_lacuna`; `art18_lacuna_geral` for every declaration date at least two days before the
  entry into force). Counting from the last extension in the preamble, 5 February, still leaves a
  gap, from 6 to 13 February. No other rule in the DB covers those days: art. 18 n.os 2 and 3 only
  soften the effects, and art. 29 gives art. 18 no retroactive effect. The Resoluções do Conselho
  de Ministros that made and extended the declaration are not in the DB; their dates come from the
  preamble.

## Notes (not findings)
* Art. 4 n.º 1 e) "A autorização prevista no número anterior" sits inside n.º 1 and can only mean
  alínea d); read so. Art. 4 n.º 1 a) "logo que decorridas cinco dias" is a grammar slip.
* Art. 4 n.º 2 (€ 20 000 000 per ministry) and art. 5 n.º 2 (€ 20 000 000 per budget programme) both
  bind; when a programme lies within one ministry the art. 5 cap adds nothing (`cap5_implicado_por_cap4`).
* Art. 24 coima maxima are exactly the RGCO general maxima (`dl_coima_igual_rgco`).
* Art. 3 n.º 4 uses "igual ou superior" to the CCP art. 128 n.º 1 ceilings, which are themselves
  inclusive ("não seja superior a"): at exactly € 5 000 / € 10 000 the invoice-based award and the
  written stipulation both apply; harmless.
* Art. 28-E n.º 3 sanctions only the absence or insufficiency of the communication, not its lateness:
  a communication after the 5 days leaves the act effective under the literal text (`atrasada_eficaz`).
* Art. 28-F n.º 3 / 28-H: the act does not say from when the CCDR's 30 days run; counted from the
  request, the câmara may lawfully use 30 + 5 days, after the CCDR's deadline
  (`decisao_28F_pode_preceder_parecer`). 28-H n.º 2 requires only favourable opinions to be communicated.
* Art. 29 n.º 2 saves art. 7 n.º 3, 10 n.º 1, 11 n.º 1 and 21 n.º 2, but all of them end before the act
  ceases (absent the prorogations arts. 10/11 allow): the saving matters only for those prorogations and
  for art. 24 (`salvaguardas_29_caducam_antes`).

## Left out
* Pure scope/competence content: art. 3 n.º 1 purpose test (an input), art. 11 n.º 2 record keeping,
  art. 12 n.º 2 identification of users, art. 16 n.ºs 2–3, art. 18 n.ºs 2–3, art. 28 n.ºs 3–4
  (eligible types; proportional split among condóminos, whose shares the act does not fix),
  art. 28-D n.ºs 1, 3, art. 28-F n.º 4.
-/

namespace Law.Acts.DL_40_A_2026.P007
open Law
open Law.Publico.Contratos (Tipo simplifiedCap)

/-! ## Helpers and dates -/

/-- Same day `n` months after `t`, clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + n
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of the month after the month of `t`. -/
def fimMesSeguinte (t : Date) : Date :=
  let idx := t.y * 12 + (t.m - 1) + 1
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 40-A/2026 [corpo] art. 29 n.º 1 (vigor 2026-09-23). Entry into force on the day after publication (DR n.º 31/2026, Suplemento, 2026-02-13). -/
def entradaEmVigor : Date := Date.addDays ⟨2026, 2, 13⟩ 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2026, 2, 14⟩ := by decide

/-- Source: DL 40-A/2026 [corpo] art. 29 n.º 2 (vigor 2026-09-23). The act ceases one year after its entry into force (save for the provisions listed in n.º 2). -/
def fimVigencia : Date := addMonths entradaEmVigor 12

/-- Is the act (outside the provisions saved by art. 29 n.º 2) in force on `t`? -/
def emVigor (t : Date) : Bool := decide (entradaEmVigor ≤ t) && decide (t < fimVigencia)

/-- Source: DL 40-A/2026 [corpo] Diploma (vigor 2026-02-14), the preamble: calamity declared by
RCM 15-B/2026, «de 30 de janeiro», after the storm of 28 January. The two candidate declaration
dates. -/
def declaracaoRCM : Date := ⟨2026, 1, 30⟩
def inicioPeriodoCalamidade : Date := ⟨2026, 1, 28⟩

/-! ## Art. 3 — public procurement -/

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 3 a) b) (vigor 1900-01-01). Price ceilings (without VAT, inclusive) for the simplified direct award: works € 500 000; goods/services € 100 000. -/
def tetoSimplificadoDL : Tipo → Nat
  | .obras => 50000000
  | .bens _ => 10000000
  | .outros => 0

structure Contrato where
  tipo : Tipo
  preco : Nat                 -- contract price without VAT, cents
  abrangido : Bool            -- n.º 1: for the reconstruction / rehabilitation / support of populations
  urgenciaInadiavel : Bool    -- n.º 3: "urgência absolutamente inadiável"

/-- Source: DL 40-A/2026 [corpo] art. 3 n.ºs 1-2 (vigor 1900-01-01). Direct award (DL 18/2008 [anexo] arts. 112-127) open to any covered contract, whatever its value and the nature of the awarding entity. -/
def podeAjusteDireto (c : Contrato) : Bool := c.abrangido

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Simplified direct award (DL 18/2008 [anexo] arts. 128-129) only on urgency and within the ceilings. -/
def podeAjusteSimplificado (c : Contrato) : Bool :=
  c.abrangido && c.urgenciaInadiavel && decide (c.preco ≤ tetoSimplificadoDL c.tipo)

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 4 (vigor 1900-01-01). In a simplified award with price ≥ the DL 18/2008 [anexo] art. 128 n.º 1 ceilings, object, term and price must be stipulated in writing before execution starts. -/
def exigeEstipulacaoEscrita (c : Contrato) : Bool :=
  podeAjusteSimplificado c && decide (simplifiedCap c.tipo ≤ c.preco)

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 5 (vigor 1900-01-01). DL 18/2008 [anexo] art. 113 n.ºs 2-4 and 6 (limits on whom to invite) do not apply to covered procedures. -/
def aplicaLimitesConvite113 (c : Contrato) : Bool := !c.abrangido

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Contracts with price ≥ € 10 000 (without VAT) are published on the public contracts portal. -/
def publicitaPortal (c : Contrato) : Bool := c.abrangido && decide (1000000 ≤ c.preco)

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 7 (vigor 1900-01-01). A public-works alvará of class k allows works of class k + 1 under the regime. -/
def classeMaximaObrasPublicas (classeAlvara : Nat) : Nat := classeAlvara + 1

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 8 (vigor 1900-01-01). No caução is required from the successful bidder under the regime. -/
def caucaoExigida (c : Contrato) : Bool := !c.abrangido

/-- Source: DL 18/2008 [anexo] art. 292 n.º 1 (vigor 1900-01-01). Ordinary advance: at most 30 % of the price and a caução ≥ the advance. -/
def adiantamentoCCP (preco adiantamento caucao : Nat) : Bool :=
  decide (adiantamento * 100 ≤ preco * 30) && decide (adiantamento ≤ caucao)

/-- Source: DL 40-A/2026 [corpo] art. 3 n.º 9 (vigor 1900-01-01). Advances may be made without the DL 18/2008 [anexo] art. 292 n.ºs 1-3 conditions; the regime itself sets no cap (the imputation formula is agreed per advance). -/
def adiantamentoPermitido (c : Contrato) (adiantamento caucao : Nat) : Bool :=
  if c.abrangido then true else adiantamentoCCP c.preco adiantamento caucao

theorem simplificado_sub_ajusteDireto (c : Contrato) (h : podeAjusteSimplificado c = true) :
    podeAjusteDireto c = true := by
  simp [podeAjusteSimplificado, podeAjusteDireto] at *; exact h.1.1

/-- Every simplified contract that must be published on the portal (≥ € 10 000) also needs the
written stipulation of n.º 4, because € 10 000 is at least each CCP art. 128 n.º 1 ceiling. -/
theorem publicitado_implica_escrito (c : Contrato) (hs : podeAjusteSimplificado c = true)
    (hp : publicitaPortal c = true) : exigeEstipulacaoEscrita c = true := by
  obtain ⟨t, p, a, u⟩ := c
  simp only [publicitaPortal, exigeEstipulacaoEscrita, hs, Bool.true_and, Bool.and_eq_true,
    decide_eq_true_eq] at *
  cases t <;> simp [simplifiedCap] at * <;> omega

/-- Under the regime the whole price may be advanced with no caução, which CCP art. 292 n.º 1 forbids. -/
theorem adiantamento_total_sem_caucao (t : Tipo) (p : Nat) (hp : 0 < p) (u : Bool) :
    adiantamentoPermitido ⟨t, p, true, u⟩ p 0 = true ∧ adiantamentoCCP p p 0 = false := by
  simp [adiantamentoPermitido, adiantamentoCCP]; omega

/-! ## Art. 4 — spending authorisation -/

/-- Source: DL 40-A/2026 [corpo] art. 4 n.º 1 a) c) e) f) (vigor 1900-01-01). Tacit approvals: a) authorisation requests 5 days after electronic sending; c) multi-year expenses 8 days without refusal; e) budget changes of d) 5 days; f) sectoral reserve 5 days (if duly justified). -/
inductive PedidoAut | tutela | plurianual | alteracaoOrcamental | reservaSetorial
  deriving DecidableEq, Repr

def prazoTacito : PedidoAut → Nat
  | .tutela => 5 | .plurianual => 8 | .alteracaoOrcamental => 5 | .reservaSetorial => 5

/-- Source: DL 40-A/2026 [corpo] art. 4 n.º 1 a) c) f) (vigor 1900-01-01). Request deemed granted once the period has run with no decision (for c), no refusal), and for f) only in duly justified cases. -/
def deferidoTacitamente (p : PedidoAut) (diasDecorridos : Nat) (pronuncia justificado : Bool) : Bool :=
  !pronuncia && decide (prazoTacito p ≤ diasDecorridos) && (p != .reservaSetorial || justificado)

inductive Agrupamento | ag01 | ag02 | outro
  deriving DecidableEq, Repr

/-- Source: DL 40-A/2026 [corpo] art. 4 n.º 1 d) e) (vigor 1900-01-01). A budget reinforcement against other agrupamento 02 headings is authorised by the sectoral minister; not when the counterpart is agrupamento 01 (personnel). -/
def autorizaMinistroSetorial (contrapartida : Agrupamento) : Bool := contrapartida == .ag02

/-- Source: DL 40-A/2026 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Global value of contracts ≤ € 20 000 000 per ministry, unless the finance minister authorises more. -/
def dentroCapMinisterio (totalMinisterio : Nat) (autorizFinancas : Bool) : Bool :=
  autorizFinancas || decide (totalMinisterio ≤ 2000000000)

/-! ## Art. 5 — dispensation of administrative authorisation -/

/-- Source: DL 40-A/2026 [corpo] art. 5 n.º 1 (vigor 2026-02-14). Studies, opinions, projects, consultancy or specialised work supporting reconstruction need no authorisation under Lei 73-A/2025 art. 16. -/
def precisaAutorizacaoLOE (estudoOuConsultoria paraReconstrucao : Bool) : Bool :=
  !(estudoOuConsultoria && paraReconstrucao)

/-- Source: DL 40-A/2026 [corpo] art. 5 n.º 2 (vigor 2026-02-14). Global value of contracts ≤ € 20 000 000 per budget programme, unless the finance minister authorises more. -/
def dentroCapPrograma (totalPrograma : Nat) (autorizFinancas : Bool) : Bool :=
  autorizFinancas || decide (totalPrograma ≤ 2000000000)

/-- When a programme's contracts are part of one ministry's, the art. 4 cap already implies art. 5's. -/
theorem cap5_implicado_por_cap4 (prog min : Nat) (a : Bool) (h : prog ≤ min)
    (h4 : dentroCapMinisterio min a = true) : dentroCapPrograma prog a = true := by
  cases a <;> simp [dentroCapMinisterio, dentroCapPrograma] at * <;> omega

/-- A ministry with two programmes of € 15 M each passes art. 5 but not art. 4. -/
theorem cap4_mais_restrito :
    dentroCapPrograma 1500000000 false = true ∧ dentroCapMinisterio (1500000000 + 1500000000) false = false := by
  decide

/-! ## Art. 7 — urban operations -/

/-- Source: DL 40-A/2026 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Reconstruction, alteration, conservation and demolition of buildings damaged by the events need no licence or prior communication. -/
def obraIsentaControloPrevio (danificadoPelosEventos : Bool) : Bool := danificadoPelosEventos

/-- Source: DL 40-A/2026 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The promoter informs the câmara electronically within one month (read: of the start of works). -/
def informacaoTempestiva (inicioTrabalhos comunicacao : Date) : Bool :=
  decide (comunicacao ≤ addMonths inicioTrabalhos 1)

/-- Source: DL 40-A/2026 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Occupation of public space for those works needs no licence for three months after entry into force, if for the safety of persons and goods or imperative public need. -/
def ocupacaoEspacoPublicoIsenta (t : Date) (salvaguarda necessidadeImperiosa : Bool) : Bool :=
  (salvaguarda || necessidadeImperiosa) && decide (entradaEmVigor ≤ t) &&
    decide (t ≤ addMonths entradaEmVigor 3)

/-- Source: DL 40-A/2026 [corpo] art. 7 n.º 5 (vigor 1900-01-01). A private-works alvará of class k allows the n.º 1 works of class k + 1. -/
def classeMaximaObrasParticulares (classeAlvara : Nat) : Nat := classeAlvara + 1

/-! ## Art. 10 — asbestos -/

/-- Source: DL 40-A/2026 [corpo] art. 10 n.º 1 (vigor 2026-10-21). Prior ACT authorisation (DL 266/2007 arts. 11 and 24) is suspended until 2026-12-31, unless prorogued (`prorrogadoAte`). -/
def exigeAutorizacaoACT (t : Date) (prorrogadoAte : Option Date := none) : Bool :=
  let fim := (prorrogadoAte.getD ⟨2026, 12, 31⟩)
  !decide (t ≤ fim)

/-- Source: DL 40-A/2026 [corpo] art. 10 n.º 2 (vigor 2026-10-21). During the suspension the ACT notification (DL 266/2007 art. 3) is due by the start of works. -/
def notificacaoACTTempestiva (notificacao inicioTrabalhos : Date) : Bool :=
  decide (notificacao ≤ inicioTrabalhos)

/-! ## Art. 11 — waste management (RGGR) -/

inductive ObrigacaoRGGR
  | licencArmazenagem | licencAumentoCapacidade | guiasEletronicas | limiteRececao | taxaGestao
  deriving DecidableEq, Repr

/-- Source: DL 40-A/2026 [corpo] art. 11 n.ºs 1 and 4 (vigor 2026-10-21). For waste from the destruction, until 2026-12-31 (or a prorogation): a)-b) suspended if safety and health conditions are ensured; c) if the producer is not registered in SILA; d), e) unconditionally. -/
def obrigacaoSuspensa (o : ObrigacaoRGGR) (t : Date) (residuoDestruicao segurancaSalubridade inscritoSILA : Bool)
    (prorrogadoAte : Option Date := none) : Bool :=
  residuoDestruicao && decide (t ≤ prorrogadoAte.getD ⟨2026, 12, 31⟩) &&
  match o with
  | .licencArmazenagem | .licencAumentoCapacidade => segurancaSalubridade
  | .guiasEletronicas => !inscritoSILA
  | .limiteRececao | .taxaGestao => true

/-- Source: DL 40-A/2026 [corpo] art. 11 n.º 3 (vigor 2026-10-21). For the 2026 waste-management fee, the quantities from the storm are communicated to the APA by 2027-01-31. -/
def comunicacaoTaxa2026Tempestiva (t : Date) : Bool := decide (t ≤ ⟨2027, 1, 31⟩)

/-! ## Art. 12 — essential public services -/

/-- Source: DL 40-A/2026 [corpo] art. 12 n.º 1 (vigor 2026-03-21). Until 2026-04-30, no interruption, suspension or limitation of service for non-payment to users in the calamity concelhos. -/
def podeInterromperPorFaltaPagamento (t : Date) (utenteConcelhoCalamidade : Bool) : Bool :=
  !(utenteConcelhoCalamidade && decide (t ≤ ⟨2026, 4, 30⟩))

/-- Source: DL 40-A/2026 [corpo] art. 12 n.º 3 (vigor 2026-03-21). Electronic-communications contracts are suspended without penalty for three months, or a shorter period if the user asks for it. -/
def mesesSuspensaoComunicacoes (pedidoMeses : Option Nat) : Nat :=
  match pedidoMeses with
  | some k => if k < 3 then k else 3
  | none => 3

/-- Source: DL 40-A/2026 [corpo] art. 12 n.º 4 (vigor 2026-03-21). On debts, a payment agreement is promoted and no late-payment interest may be charged. -/
def jurosMoraDevidos (utenteAbrangido : Bool) : Bool := !utenteAbrangido

theorem suspensao_max_3 (p : Option Nat) : mesesSuspensaoComunicacoes p ≤ 3 := by
  cases p with
  | none => simp [mesesSuspensaoComunicacoes]
  | some k => simp only [mesesSuspensaoComunicacoes]; split <;> omega

/-! ## Art. 13 — fees -/

/-- Source: DL 40-A/2026 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Producers/sellers of vegetative propagation material with sites in the affected concelhos are exempt from the Portaria 298/2017 fees in 2026. -/
def isentoTaxasPortaria298 (ano : Nat) (localConcelhoAfetado : Bool) : Bool :=
  localConcelhoAfetado && ano == 2026

/-- Source: DL 40-A/2026 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Fees due to central administration on property or licensed activities in the concelhos are deferred three months, without interest. -/
def prazoTaxaDiferido (vencimento : Date) : Date := addMonths vencimento 3

/-- Source: DL 40-A/2026 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The Taxa Ambiental Única of licensing requests in the affected concelhos is deferred six months. -/
def prazoTAUDiferido (vencimento : Date) : Date := addMonths vencimento 6

/-! ## Art. 15 — deferral of reimbursable subsidies -/

/-- Source: DL 40-A/2026 [corpo] art. 15 n.ºs 1-2 (vigor 1900-01-01). Instalments of QREN / Portugal 2020 reimbursable subsidies falling due on or after 2026-01-28 may be deferred, for companies with seat in, or relevant activity in, the affected concelhos. -/
def prestacaoDiferivel (vencimento : Date) (sedeConcelhoAfetado atividadeRelevante : Bool) : Bool :=
  (sedeConcelhoAfetado || atividadeRelevante) && decide ((⟨2026, 1, 28⟩ : Date) ≤ vencimento)

/-- Source: DL 40-A/2026 [corpo] art. 15 n.ºs 3-4 (vigor 1900-01-01). The request, with the CCDR / municipality loss statement, is due within 30 days of the due date of the first instalment after the deferral period starts. -/
def requerimentoTempestivo (diasDesdePrimeiroVencimento : Nat) (comDeclaracaoPrejuizos : Bool) : Bool :=
  comDeclaracaoPrejuizos && decide (diasDesdePrimeiroVencimento ≤ 30)

/-- Source: DL 40-A/2026 [corpo] art. 15 n.º 5 (vigor 1900-01-01). The managing entity decides within 20 days of receipt. -/
def decisaoDiferimentoTempestiva (diasDesdeRececao : Nat) : Bool := decide (diasDesdeRececao ≤ 20)

/-- Source: DL 40-A/2026 [corpo] art. 15 n.ºs 1 and 6 (vigor 1900-01-01). Full rescheduling: number, amount and periodicity unchanged, every due date moved 24 months, no interest. -/
def recalendarizar (plano : List (Date × Nat)) : List (Date × Nat) :=
  plano.map fun (d, v) => (addMonths d 24, v)

theorem recalendarizar_preserva (plano : List (Date × Nat)) :
    (recalendarizar plano).length = plano.length ∧
    (recalendarizar plano).map Prod.snd = plano.map Prod.snd := by
  induction plano with
  | nil => simp [recalendarizar]
  | cons x xs ih => simp_all [recalendarizar]

/-! ## Art. 16 — retail by wholesalers -/

/-- Source: DL 40-A/2026 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Food wholesalers in the covered concelhos may sell retail for 30 days from entry into force. -/
def vendaRetalhoPermitida (diasDesdeEntradaEmVigor : Nat) (grossistaAlimentarConcelho : Bool) : Bool :=
  grossistaAlimentarConcelho && decide (diasDesdeEntradaEmVigor ≤ 30)

/-! ## Art. 18 — documents (finding) -/

/-- Source: DL 40-A/2026 [corpo] art. 18 n.º 1 (vigor 1900-01-01). A document is valid for support procedures if it expired in the 90 days before the declaration of calamity or expires in the 90 days after entry into force (day numbers; both windows inclusive). -/
def docValidoDias (declaracao vigor expiracao : Nat) : Bool :=
  (decide (declaracao ≤ expiracao + 90) && decide (expiracao ≤ declaracao)) ||
  (decide (vigor ≤ expiracao) && decide (expiracao ≤ vigor + 90))

def docValido (declaracao expiracao : Date) : Bool :=
  docValidoDias declaracao.toDays entradaEmVigor.toDays expiracao.toDays

/-- Finding: a document that expired on 2026-02-05 is not deemed valid, though older (2026-01-20) and
newer (2026-02-20) ones are, whichever candidate declaration date is used. -/
theorem art18_lacuna :
    (docValido declaracaoRCM ⟨2026, 2, 5⟩ = false ∧ docValido inicioPeriodoCalamidade ⟨2026, 2, 5⟩ = false) ∧
    (docValido declaracaoRCM ⟨2026, 1, 20⟩ = true ∧ docValido inicioPeriodoCalamidade ⟨2026, 1, 20⟩ = true) ∧
    docValido declaracaoRCM ⟨2026, 2, 20⟩ = true := by decide

/-- Finding, general form: every expiry strictly between the declaration and entry into force is
outside both windows. -/
theorem art18_lacuna_geral (d v e : Nat) (h1 : d < e) (h2 : e < v) : docValidoDias d v e = false := by
  simp [docValidoDias]; omega

/-! ## Arts. 19–20 — extension and suspension of other works contracts -/

/-- Source: DL 40-A/2026 [corpo] art. 19 n.ºs 1-4 (vigor 1900-01-01). The contractor of a contract under the act may extend the work plan of its other public works contracts: proven impossibility, ≥ 5 days' written notice with modified plans, no price increase, ≤ 3 months per contract, no loss of EU funds or safety; no compensation. -/
def prorrogacaoValida (impossibilidadeComprovada : Bool) (diasAviso mesesProrrogacao : Nat)
    (aumentaPreco perdeFundosUE prejudicaSeguranca : Bool) : Bool :=
  impossibilidadeComprovada && decide (5 ≤ diasAviso) && !aumentaPreco &&
  decide (mesesProrrogacao ≤ 3) && !perdeFundosUE && !prejudicaSeguranca

/-- Source: DL 40-A/2026 [corpo] art. 20 n.ºs 1-4 (vigor 2026-02-14). If the contract under the act concerns critical equipment, health, education, social, road, rail or military works, the contractor may suspend other contracts: proven impossibility, ≥ 5 days' notice with grounds, ≤ 6 months per contract, no loss of EU funds or safety; no compensation. -/
def suspensaoValida (objetoCritico impossibilidadeComprovada : Bool) (diasAviso mesesSuspensao : Nat)
    (perdeFundosUE prejudicaSeguranca : Bool) : Bool :=
  objetoCritico && impossibilidadeComprovada && decide (5 ≤ diasAviso) &&
  decide (mesesSuspensao ≤ 6) && !perdeFundosUE && !prejudicaSeguranca

/-- Source: DL 40-A/2026 [corpo] art. 19 n.º 4 (vigor 1900-01-01). No compensation (e.g. for longer stay on site) for an extension or (art. 20 n.º 4) a suspension. -/
def compensacaoDevida : Bool := false

/-- Arts. 19 and 20 are cumulative ("pode ainda suspender"): another contract may be put back
3 + 6 = 9 months, with no compensation. -/
theorem atraso_combinado_9_meses :
    prorrogacaoValida true 5 3 false false false = true ∧ suspensaoValida true true 5 6 false false = true ∧
    3 + 6 = 9 := by decide

/-! ## Art. 21 — registry fees -/

/-- Source: DL 40-A/2026 [corpo] art. 21 n.ºs 1-2 (vigor 1900-01-01). Registry certificates for support applications are free; a second registration certificate asked for by 2026-03-31, lost or destroyed because of the events in the concelhos, is free. -/
def isentoEmolumentos (certidaoParaCandidatura : Bool) (segundaVia : Option (Date × Bool)) : Bool :=
  certidaoParaCandidatura ||
  match segundaVia with
  | some (pedido, causaFenomenos) => causaFenomenos && decide (pedido ≤ ⟨2026, 3, 31⟩)
  | none => false

/-! ## Art. 24 — contraordenações -/

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1-2 (vigor 2002-01-01). RGCO general maxima: € 3 740,98 (natural persons), € 44 891,81 (legal persons); minimum € 3,74 (natural persons). -/
def rgcoMaxSingular : Nat := 374098
def rgcoMaxColetiva : Nat := 4489181
def rgcoMinSingular : Nat := 374

/-- Source: DL 40-A/2026 [corpo] art. 24 (vigor 1900-01-01). Breach of art. 7 n.º 2 or art. 10 n.º 2 duties: maximum coima € 3 740,98 (natural persons) / € 44 891,81 (legal persons). -/
def coimaMaxima (pessoaColetiva : Bool) : Nat := if pessoaColetiva then 4489181 else 374098

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). Art. 24 does not distinguish negligence, so a negligent breach is capped at half the maximum; the minimum for natural persons is the RGCO's. -/
def coimaAdmissivel (pessoaColetiva negligente : Bool) (coima : Nat) : Bool :=
  decide (!pessoaColetiva → rgcoMinSingular ≤ coima) &&
  (if negligente then decide (2 * coima ≤ coimaMaxima pessoaColetiva) else decide (coima ≤ coimaMaxima pessoaColetiva))

theorem dl_coima_igual_rgco : coimaMaxima false = rgcoMaxSingular ∧ coimaMaxima true = rgcoMaxColetiva := by
  decide

/-! ## Art. 25 — overtime -/

/-- Source: DL 40-A/2026 [corpo] art. 25 n.ºs 1-2 (vigor 2026-09-23). Public-sector overtime caused by the calamity counts as force majeure, outside the LTFP / CT limits, from the declaration until 2026-06-30. -/
def trabalhoSuplementarSemLimites (declaracao t : Date) (setorPublico decorrenteCalamidade : Bool) : Bool :=
  setorPublico && decorrenteCalamidade && decide (declaracao ≤ t) && decide (t ≤ ⟨2026, 6, 30⟩)

/-! ## Art. 26 — lay-off compensation split -/

/-- Source: Lei 7/2009 [anexo] art. 305 n.º 4 (vigor 2023-05-01). Ordinary split of the compensação retributiva: 30 % employer, 70 % social security. -/
def quotaEmpregadorCT : Nat := 30000

/-- Source: DL 40-A/2026 [corpo] art. 26 n.ºs 1-2 (vigor 2026-02-14). If support was requested by the end of the month after the calamity ends, in the first 60 days of reduction/suspension the employer pays 20 % (social security 80 %); afterwards the CT split applies. -/
def quotaEmpregador (fimCalamidade pedido : Date) (diaDoPeriodo : Nat) : Nat :=
  if decide (pedido ≤ fimMesSeguinte fimCalamidade) && decide (diaDoPeriodo ≤ 60) then 20000
  else quotaEmpregadorCT

/-- Employer's part of a compensation of `c` cents, in units of 10⁻⁵ cent. -/
def parteEmpregador (fimCalamidade pedido : Date) (dia c : Nat) : Nat := c * quotaEmpregador fimCalamidade pedido dia

theorem quota_reduzida_dois_tercos (f p : Date) (dia c : Nat) (h1 : p ≤ fimMesSeguinte f) (h2 : dia ≤ 60) :
    3 * parteEmpregador f p dia c = 2 * (c * quotaEmpregadorCT) := by
  simp [parteEmpregador, quotaEmpregador, quotaEmpregadorCT, h1, h2]; omega

theorem quota_normal_apos_60 (f p : Date) (dia : Nat) (h : 60 < dia) :
    quotaEmpregador f p dia = quotaEmpregadorCT := by
  simp [quotaEmpregador]; intro _; omega

/-! ## Art. 28 — condominiums -/

/-- Source: DL 40-A/2026 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Public support = 100 % of the eligible expense left after insurance and other support, capped per building at € 10 000, or € 5 000 when the estimate rests on photographs (no site inspection). -/
def comparticipacaoCondominio (elegivel seguro outrosApoios : Nat) (baseFotografias : Bool) : Nat :=
  min (elegivel - seguro - outrosApoios) (if baseFotografias then 500000 else 1000000)

theorem comparticipacao_le_remanescente (e s o : Nat) (b : Bool) :
    comparticipacaoCondominio e s o b ≤ e - s - o ∧ comparticipacaoCondominio e s o b ≤ 1000000 := by
  cases b <;> simp [comparticipacaoCondominio] <;> omega

/-! ## Arts. 28-D, 28-E, 28-F, 28-H — extension of the regime -/

/-- Source: DL 40-A/2026 [corpo] art. 28-D n.ºs 2, 4, 5 (vigor 2026-03-21). Applications to the CCDR (extended territorial scope) need the câmara's opinion, except when the municipality is the beneficiary; the CCDR decides within 30 days. -/
def candidatura28DInstruida (municipioBeneficiario temParecer : Bool) : Bool :=
  municipioBeneficiario || temParecer

def decisao28DTempestiva (dias : Nat) : Bool := decide (dias ≤ 30)

/-- Source: DL 40-A/2026 [corpo] art. 28-E n.ºs 1-3 (vigor 2026-03-21). Outside the calamity area and the Despacho 2389-A/2026 concelhos, use of the simplification tools needs express reasoning (else the act is invalid) and communication to the CCDR within 5 days (absence or insufficiency makes it ineffective). -/
structure Ato28E where
  foraAreaCalamidade : Bool
  fundamentacaoExpressa : Bool
  comunicado : Bool
  comunicacaoSuficiente : Bool
  diasAteComunicacao : Nat

def ato28EValido (a : Ato28E) : Bool := !a.foraAreaCalamidade || a.fundamentacaoExpressa

def ato28EEficaz (a : Ato28E) : Bool := !a.foraAreaCalamidade || (a.comunicado && a.comunicacaoSuficiente)

def comunicacao28ETempestiva (a : Ato28E) : Bool := a.comunicado && decide (a.diasAteComunicacao ≤ 5)

/-- Note: a late communication breaks the 5-day rule but leaves the act effective under n.º 3. -/
theorem atrasada_eficaz :
    let a : Ato28E := ⟨true, true, true, true, 40⟩
    comunicacao28ETempestiva a = false ∧ ato28EEficaz a = true := by decide

/-- Source: DL 40-A/2026 [corpo] art. 28-F n.ºs 1-3 (vigor 2026-03-21). On a private party's request, the CCDR certifies the extension criteria (special and abnormal damage) after the câmara's mandatory opinion, within 30 days. -/
def certificacao28FTempestiva (diasDesdePedido : Nat) : Bool := decide (diasDesdePedido ≤ 30)

/-- Source: DL 40-A/2026 [corpo] art. 28-H n.ºs 1-2 (vigor 2026-03-21). The câmara's opinion is issued within 30 days; favourable opinions are communicated to the CCDR within 5 days. -/
def parecerTempestivo (diasParecer diasComunicacao : Nat) (favoravel : Bool) : Bool :=
  decide (diasParecer ≤ 30) && (!favoravel || decide (diasComunicacao ≤ 5))

/-- Note: counted from the request, a câmara using its full 30 + 5 days delivers the opinion after
the CCDR's 30-day deadline. -/
theorem decisao_28F_pode_preceder_parecer :
    parecerTempestivo 30 5 true = true ∧ certificacao28FTempestiva (30 + 5) = false := by decide

/-! ## Art. 29 — end of the regime -/

/-- Source: DL 40-A/2026 [corpo] art. 29 n.º 2 (vigor 2026-09-23). The provisions saved from the one-year cessation (art. 7 n.º 3, 10 n.º 1, 11 n.º 1, 21 n.º 2) end, without prorogation, on these dates. -/
def fimSalvaguardas : List Date :=
  [addMonths entradaEmVigor 3, ⟨2026, 12, 31⟩, ⟨2026, 12, 31⟩, ⟨2026, 3, 31⟩]

theorem salvaguardas_29_caducam_antes :
    fimVigencia = ⟨2027, 2, 14⟩ ∧ ∀ d ∈ fimSalvaguardas, d < fimVigencia := by decide

end Law.Acts.DL_40_A_2026.P007
