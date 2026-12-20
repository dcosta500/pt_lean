import Law.Common

/-!
# DL 74-A/2017 (crédito aos consumidores para imóveis), batch 001

## Articles formalized
* art. 6 (conhecimentos e competências): n.º 1, 2, 3, 4, 6 (as part of 3 a)), 9.
* art. 11 (vendas associadas): n.º 1 to 5 and 7 to 9.
* art. 13 (informação pré-contratual personalizada): n.º 2 to 10 (the 30-day / 7-day window is the core).
* art. 15 (TAEG): n.º 2, 4 to 8 (the formula of n.º 1 and the assumptions of n.º 9 are in anexo II, not in this batch).
* art. 17 (verificação da informação): n.º 3 and 4 (individual file and five-year retention); n.º 1 and 2 are not decidable.
* art. 18 (avaliação dos imóveis): n.º 1 to 11.
* art. 20 (moeda estrangeira): n.º 2 to 6.
* art. 22 (informação durante a vigência): n.º 1 to 3, 5, 6.
* art. 23 (reembolso antecipado): n.º 2, 3, 5 to 11.
* art. 24 (transferência de crédito): n.º 1 to 3.
* art. 25 (renegociação): n.º 1, 2, 4, 5.
* art. 27 (incumprimento): n.º 1 and 2.
* art. 28-A (limitação de comissões): n.º 1 and 2.
* art. 32 (tentativa e negligência): n.º 1 and 2, on an abstract coima frame.
* art. 38 (resolução alternativa de litígios): n.º 1 to 4.
* art. 45 (regulamentação): n.º 1 and 2, the two 90-day deadlines.

## Modelling choices and readings
* Facts the text leaves to judgment or that are mere compliance facts ("informação adequada", "explicações adequadas",
  "meios eficazes e adequados") are `Bool` inputs. Where a duty is a bundle of such facts the definition is the
  conjunction the article asks for.
* Days. "Dias" are calendar days (`Law.Date.toDays` differences), "dias úteis" are plain naturals given as input, or,
  where a comparison of the two kinds of period is the point (art. 22 n.º 5 against art. 28-A n.º 1 b)), counted as
  Monday to Friday with no holidays (`workingDaysBetween`). A period "de N dias contados" from an event ends N days
  after it and the event day is not counted (so "os primeiros sete dias" are days 1 to 7).
* Months and years: same day n months/years later, the last day of the month if that day does not exist.
* Rates in milli-percent (`Law.Rate`): 0,5 % = 500, 55 % = 55000. Commission ceilings stay in units of 10^-5 cent
  (`Law.scaled`).
* Art. 6 n.º 2: "consideram-se ... o domínio das seguintes matérias" is read as all nine matters (`dominioCompleto`).
  Art. 6 n.º 3 a): the training must come from a body recognised in the SNQ (n.º 6), so that is part of a). Art. 6 n.º 4:
  "Após 21 de março de 2019" is read as strictly later than that date; "exclusivamente" means a worker with c) and a)
  or b) is still adequate.
* Art. 11 n.º 2 b): the lender must accept the outside policy when it gives an equivalent guarantee; whether it does is
  an input (`seguroExternoEquivalente`). Art. 11 n.º 5: the condition cannot be demanded "depois de decorrido um ano" of
  the decision, so it is still demandable up to and including the anniversary.
* Art. 13 n.º 4: the text says "30 dias contados" without saying from what; this module counts from delivery of the
  proposal. Art. 13 n.º 5: the consumer cannot accept in the first seven days, so the earliest day is day 8.
* Art. 20 n.º 2: "a) ... ou b)" is read as alternatives: at least one of the two proposals, the first only when
  applicable. Art. 20 n.º 4: "depreciação de 20 %" is modelled as the value of the national currency in the loan
  currency falling by 20 % (the exchange rate national-per-foreign rises by 25 %, `forteFlutuacao`); the other reading,
  exchange rate up 20 %, is `forteFlutuacaoLeituraB`, and `leituras_n4_diferem` shows they differ. Art. 20 n.º 5 is
  read as: amount (debt or instalment) in national currency more than 20 % above the amount at the contract-date rate.
* Art. 18 n.º 8 to 11: report age is measured against the date of the consumer's proposal. Art. 18 n.º 11 read
  literally gives the cost to the lender whenever it does not accept the proposal and n.º 9 is not the ground, even if
  the n.º 8 requirements are not met.
* Art. 23 n.º 5: the cap depends on the regime applicable in the period in which the repayment happens. Art. 23 n.º 9
  to 11 give the exempting reasons; the proof (declaração do IEFP, contrato de trabalho) is one Bool each. The
  reference of "quando o contrato de crédito" etc. to who the "agregado" includes is not modelled.
* Art. 27: three "successive" instalments are three consecutive entries of the repayment schedule that count as
  unpaid; a partial payment counts as non-payment unless the shortfall and default interest are paid before the next
  instalment (n.º 2). The text does not say whether the 30-day period may start before the third instalment is missed.
* Art. 32: the attenuation of an attempt is not given by the text ("especialmente atenuada", the general rules are in
  another act), so it is a parameter. The coima frames of this decree are in art. 29 of the RGICSF reference, not here.
* Art. 25 n.º 3 points to art. 23 n.º 10 and 11 (unemployment, professional relocation) for the proof of the situations
  of n.º 2 (lease, divorce, death), which are different situations. That is an oddity of the reference, read here as
  "same kind of documentary proof"; it is not modelled and is not claimed as a finding.
* Left out inside formalized articles: art. 6 n.º 5, 7, 8, 10; art. 11 n.º 6; art. 13 n.º 1; art. 15 n.º 1, 3, 9;
  art. 17 n.º 1, 2; art. 18 n.º 6; art. 20 n.º 1; art. 22 n.º 4; art. 25 n.º 3 (competence, regulation by
  portaria/aviso, references to annexes, or duties with no decidable content beyond "does it").

## Findings
* `prazo28A_implica_prazo22` and `prazos_distrate_divergem`: depends on the reading. Art. 22 n.º 5
  gives the creditor «14 dias úteis após o termo do contrato» to issue and send the distrate, free
  of charge; art. 28-A n.º 1 b) forbids any commission for the distrate, «sendo este fornecido ou
  disponibilizado automática e gratuitamente ao consumidor no prazo máximo de quatorze (14) dias».
  - 28-A b) is a delivery deadline in calendar days (it says «dias», not «dias úteis»): there are
    two deadlines for the same act. A distrate issued on working day 14 (up to 18 calendar days,
    `exemplo_distrate`) complies with art. 22 and not with art. 28-A, which is always at least as
    strict;
  - 28-A b) only states the condition of the commission ban, and the delivery deadline is the one of
    art. 22. No defect. Nor is there one if «dias» in 28-A means working days: the two coincide.

## Left out
See "Modelling choices". No triage file: every article of the batch has a rule.
-/

namespace Law.Acts.DL_74_A_2017.P001

open Law

/-! ## Helpers -/

/-- Calendar days from `a` to `b` (0 if `b` is not after `a`). -/
def elapsed (a b : Date) : Nat := b.toDays - a.toDays

/-- Same day `n` years later (last day of the month when it does not exist). -/
def addYears (d : Date) (n : Nat) : Date :=
  ⟨d.y + n, d.m, min d.d (Date.daysInMonth (d.y + n) d.m)⟩

/-- Same day `n` months later (last day of the month when it does not exist). -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  ⟨t / 12, t % 12 + 1, min d.d (Date.daysInMonth (t / 12) (t % 12 + 1))⟩

/-- Monday-to-Friday days in the interval after `a` up to and including `b`; no holidays. -/
def workingDaysBetween (a b : Date) : Nat :=
  ((List.range (elapsed a b)).filter (fun k => (a.addDays (k + 1)).weekday < 5)).length

theorem workingDaysBetween_le (a b : Date) : workingDaysBetween a b ≤ elapsed a b := by
  unfold workingDaysBetween
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-! ## Art. 6 -/

/-- The nine matters of art. 6 n.º 2 a) to i): true when the worker masters the matter. -/
structure Materias where
  caracteristicasProdutos : Bool
  legislacaoConsumidor : Bool
  aquisicaoImoveis : Bool
  avaliacaoGarantias : Bool
  registosImoveis : Bool
  mercadoHipotecario : Bool
  solvabilidade : Bool
  etica : Bool
  economiaFinancas : Bool

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 2 (vigor 1900-01-01). All nine matters a) to i) mastered. -/
def dominioCompleto (m : Materias) : Bool :=
  m.caracteristicasProdutos && m.legislacaoConsumidor && m.aquisicaoImoveis && m.avaliacaoGarantias &&
  m.registosImoveis && m.mercadoHipotecario && m.solvabilidade && m.etica && m.economiaFinancas

/-- What the worker has, for art. 6 n.º 3. -/
structure Trabalhador where
  escolaridadeObrigatoria : Bool
  certificacaoProfissional : Bool
  formacaoPorEntidadeSNQ : Bool
  grauOuDiplomaComConteudos : Bool
  anosExperienciaCredito : Nat

/-- Last day on which experience alone could suffice (art. 6 n.º 4). -/
def dataLimiteExperiencia : Date := ⟨2019, 3, 21⟩

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 3 a) (vigor 1900-01-01). Compulsory schooling plus professional certification, the training coming from a body recognised in the SNQ (n.º 6 as a condition). -/
def alineaA (t : Trabalhador) : Bool :=
  t.escolaridadeObrigatoria && t.certificacaoProfissional && t.formacaoPorEntidadeSNQ

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 3 b) (vigor 1900-01-01). Academic degree or diploma whose study plan includes the minimum contents. -/
def alineaB (t : Trabalhador) : Bool := t.grauOuDiplomaComConteudos

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 3 c) (vigor 1900-01-01). At least three years, consecutive or not, in functions related to the credit contracts. -/
def alineaC (t : Trabalhador) : Bool := decide (3 ≤ t.anosExperienciaCredito)

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 4 (vigor 1900-01-01). After 21 March 2019 the determination cannot rest on c) alone. -/
def conhecimentoAdequado (t : Trabalhador) (data : Date) : Bool :=
  alineaA t || alineaB t || (alineaC t && !decide (dataLimiteExperiencia < data))

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A lender with seat or branch in Portugal has only adequately qualified workers. -/
def mutuanteCumpreN1 (sedeOuSucursalEmPortugal : Bool) (trabalhadores : List Trabalhador) (data : Date) : Bool :=
  !sedeOuSucursalEmPortugal || trabalhadores.all (conhecimentoAdequado · data)

/-- Source: DL 74-A/2017 [decreto] art. 6 n.º 9 (vigor 1900-01-01). Cross-border lender: workers meet the home-State requirements and know matters b), c), e) and f) of n.º 2. -/
def livrePrestacaoConforme (cumpreRequisitosEstadoOrigem : Bool) (m : Materias) : Bool :=
  cumpreRequisitosEstadoOrigem && m.legislacaoConsumidor && m.aquisicaoImoveis && m.registosImoveis && m.mercadoHipotecario

/-- After the cut-off date, experience alone never makes a worker adequate. -/
theorem experiencia_so_nao_basta (t : Trabalhador) (d : Date) (h : dataLimiteExperiencia < d)
    (ha : alineaA t = false) (hb : alineaB t = false) : conhecimentoAdequado t d = false := by
  simp [conhecimentoAdequado, ha, hb, h]

/-- Up to the cut-off date, three years of experience alone make a worker adequate. -/
theorem experiencia_so_basta_ate_data (t : Trabalhador) (d : Date) (h : ¬ dataLimiteExperiencia < d)
    (hc : alineaC t = true) : conhecimentoAdequado t d = true := by
  simp [conhecimentoAdequado, hc, h]

/-- A worker who is adequate through a) or b) is adequate at every date. -/
theorem ab_sempre_adequado (t : Trabalhador) (d : Date) (h : alineaA t = true ∨ alineaB t = true) :
    conhecimentoAdequado t d = true := by
  rcases h with h | h <;> simp [conhecimentoAdequado, h]

/-! ## Art. 11 -/

/-- What the lender demands or accepts, for art. 11 n.º 1 and 2. -/
structure ExigenciasMutuante where
  exigeContaDepositoOrdem : Bool
  aceitaContaOutraInstituicao : Bool
  exigeSeguro : Bool
  seguroExternoEquivalente : Bool
  aceitaSeguroOutroPrestador : Bool
  exigeOutraVendaAssociada : Bool

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 1 (vigor 2026-05-02). No tied sale other than those of n.º 2 may be demanded. -/
def semOutrasVendasAssociadas (e : ExigenciasMutuante) : Bool := !e.exigeOutraVendaAssociada

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 2 a) (vigor 2026-05-02). A current account may be demanded only if an account at another institution is accepted. -/
def contaDepositoLicita (e : ExigenciasMutuante) : Bool :=
  !e.exigeContaDepositoOrdem || e.aceitaContaOutraInstituicao

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 2 b) (vigor 2026-05-02). Insurance may be demanded only if an outside policy of equivalent guarantee is accepted. -/
def seguroLicito (e : ExigenciasMutuante) : Bool :=
  !(e.exigeSeguro && e.seguroExternoEquivalente) || e.aceitaSeguroOutroPrestador

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 1 (vigor 2026-05-02). The conditions the lender sets for concluding or renegotiating comply with n.º 1 and 2. -/
def vendasAssociadasLicitas (e : ExigenciasMutuante) : Bool :=
  semOutrasVendasAssociadas e && contaDepositoLicita e && seguroLicito e

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 3 (vigor 2026-05-02). A package that is offered to reduce costs requires a TAEG reflecting the reduction, with express statement that it is conditional. -/
def apresentacaoTAEGConforme (propostosProdutosParaReduzirCustos taegReflecteReducao indicaCondicionalidade : Bool) : Bool :=
  !propostosProdutosParaReduzirCustos || (taegReflecteReducao && indicaCondicionalidade)

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 4 (vigor 2026-05-02). Simulation of the instalment for each discount item, at contracting and, if asked, later. -/
def simulacaoDescontosConforme (propostosProdutosParaReduzirCustos simulacaoNaContratacao simulacaoAPedidoDadaSePedida : Bool) : Bool :=
  !propostosProdutosParaReduzirCustos || (simulacaoNaContratacao && simulacaoAPedidoDadaSePedida)

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 5 (vigor 2026-05-02). The reduced-rate condition is still demandable up to one year after the decision not to take the rate. -/
def condicaoAindaExigivel (decisaoNaoContratacao hoje : Date) : Bool :=
  decide (hoje ≤ addYears decisaoNaoContratacao 1)

/-- Covers a life insurance may include. -/
inductive Cobertura | morte | invalidez | incapacidade | outra
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 7 (vigor 2026-05-02). Only death cover may be demanded; others may only be proposed to reduce costs. -/
def coberturaExigivel : Cobertura → Bool
  | .morte => true
  | _ => false

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 7 (vigor 2026-05-02). A demanded life insurance complies if every cover demanded is death cover. -/
def seguroVidaExigidoConforme (coberturasExigidas : List Cobertura) : Bool :=
  coberturasExigidas.all coberturaExigivel

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 8 (vigor 2026-05-02). The borrower may replace life insurance on a housing loan by mortgage, surety or another guarantee provided by law; the lender must accept. -/
def mutuanteDeveAceitarSubstituicao (emprestimoHabitacao opcaoMutuario garantiaPrevistaNaLei : Bool) : Bool :=
  emprestimoHabitacao && opcaoMutuario && garantiaPrevistaNaLei

/-- Source: DL 74-A/2017 [decreto] art. 11 n.º 9 (vigor 2026-05-02). Married or de facto couple, one member above 60 % incapacity: on the borrower's option life insurance is demanded only from the other member. -/
def seguroApenasAoNaoIncapacitado (emprestimoHabitacao casadosOuUniaoDeFacto : Bool) (grauIncapacidadePercent : Nat)
    (opcaoMutuario : Bool) : Bool :=
  emprestimoHabitacao && casadosOuUniaoDeFacto && decide (60 < grauIncapacidadePercent) && opcaoMutuario

/-- The only cover that can be demanded is death cover. -/
theorem so_morte_exigivel (l : List Cobertura) (h : seguroVidaExigidoConforme l = true) :
    ∀ c ∈ l, c = Cobertura.morte := by
  intro c hc
  have := List.all_eq_true.mp h c hc
  cases c <;> simp_all [coberturaExigivel]

/-- At exactly 60 % incapacity the n.º 9 option does not exist. -/
theorem incapacidade_sessenta_exclui (a b c : Bool) :
    seguroApenasAoNaoIncapacitado a b 60 c = false := by
  simp [seguroApenasAoNaoIncapacitado]

/-! ## Art. 13 -/

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 2 (vigor 2023-03-23). The FINE with the approved conditions and the draft contract are delivered on the same day as the approval is communicated. -/
def aprovacaoConforme (comunicacaoAprovacao fineEntregueEm minutaEntregueEm : Date) (fineIncorporaCondicoesAprovadas : Bool) : Bool :=
  decide (fineEntregueEm = comunicacaoAprovacao) && decide (minutaEntregueEm = comunicacaoAprovacao) && fineIncorporaCondicoesAprovadas

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 3 (vigor 2023-03-23). Information in paper or another durable medium, through the FINE in the model of anexo I. -/
def suporteEModeloConforme (papelOuSuporteDuradouro modeloFINEAnexoI : Bool) : Bool :=
  papelOuSuporteDuradouro && modeloFINEAnexoI

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 4 (vigor 2023-03-23). The proposal must stay open for at least 30 days. -/
def validadePropostaConforme (validadeDias : Nat) : Bool := decide (30 ≤ validadeDias)

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 4 (vigor 2023-03-23). The lender is still bound by the proposal until `validadeDias` after delivery. -/
def mutuanteVinculado (entrega hoje : Date) (validadeDias : Nat) : Bool := decide (elapsed entrega hoje ≤ validadeDias)

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 5 (vigor 2023-03-23). The consumer may not accept in the first seven days of the period; afterwards only while the lender is bound. -/
def consumidorPodeAceitar (entrega hoje : Date) (validadeDias : Nat) : Bool :=
  decide (7 < elapsed entrega hoje) && decide (elapsed entrega hoje ≤ validadeDias)

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 5 (vigor 2023-03-23). The lender must tell the consumer that the first seven days are a reflection period. -/
def informouPeriodoReflexao (informou : Bool) : Bool := informou

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 6 (vigor 2023-03-23). With a surety: FINE copy and draft delivered to the guarantor at once, explanations given, and at least the same seven days of reflection. -/
def fiadorConforme (creditoComFianca : Bool) (fineEMinutaEntreguesSimultaneamente explicacoesAdequadas : Bool)
    (diasReflexaoAssegurados : Nat) : Bool :=
  !creditoComFianca || (fineEMinutaEntreguesSimultaneamente && explicacoesAdequadas && decide (7 ≤ diasReflexaoAssegurados))

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 7 (vigor 2023-03-23). For a distance contract, the pre-contractual duty is met only if FINE and draft contract were made available before the contract. -/
def contratoADistanciaConforme (fineDisponibilizada minutaDisponibilizada antesDaCelebracao : Bool) : Bool :=
  fineDisponibilizada && minutaDisponibilizada && antesDaCelebracao

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 8 (vigor 2023-03-23). By voice telephony the description includes at least sections 3 to 6 of part I of anexo I. -/
def telefoniaVocalConforme (seccoesIncluidas : List Nat) : Bool :=
  [3, 4, 5, 6].all (fun s => seccoesIncluidas.contains s)

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 9 (vigor 2023-03-23). Additional information goes in a separate document annexed to the FINE. -/
def informacaoAdicionalConforme (haInformacaoAdicional documentoSeparadoAnexo : Bool) : Bool :=
  !haInformacaoAdicional || documentoSeparadoAnexo

/-- Interest-rate modalities. -/
inductive Modalidade | variavel | fixa | mista
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 10 a) (vigor 2023-03-23). For a permanent-home loan the simulations cover variable, fixed and mixed rates. -/
def simulacoesHabitacaoConformes (habitacaoPropriaPermanente : Bool) (simuladas : List Modalidade) : Bool :=
  !habitacaoPropriaPermanente ||
    (simuladas.contains .variavel && simuladas.contains .fixa && simuladas.contains .mista)

/-- Source: DL 74-A/2017 [decreto] art. 13 n.º 10 b) (vigor 2023-03-23). The contract proposal uses the modality the consumer chose after the simulation. -/
def propostaNaModalidadeEscolhida (habitacaoPropriaPermanente : Bool) (escolhida proposta : Modalidade) : Bool :=
  !habitacaoPropriaPermanente || decide (proposta = escolhida)

/-- The consumer's acceptance window has at least 23 days when the proposal is valid for 30. -/
theorem janela_aceitacao (entrega hoje : Date) (v : Nat) (hv : validadePropostaConforme v = true)
    (ha : consumidorPodeAceitar entrega hoje v = true) :
    7 < elapsed entrega hoje ∧ elapsed entrega hoje ≤ v ∧ 23 ≤ v - 7 := by
  simp only [validadePropostaConforme, consumidorPodeAceitar, decide_eq_true_eq, Bool.and_eq_true] at hv ha
  omega

/-- On the minimum validity the consumer can accept on exactly the days 8 to 30. -/
theorem aceitacao_dias_8_a_30 (entrega hoje : Date) :
    consumidorPodeAceitar entrega hoje 30 = true ↔ 8 ≤ elapsed entrega hoje ∧ elapsed entrega hoje ≤ 30 := by
  simp only [consumidorPodeAceitar, decide_eq_true_eq, Bool.and_eq_true]
  omega

/-! ## Art. 15 -/

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Account-opening, payment-instrument and other payment costs enter the TAEG unless the account is not compulsory to obtain the credit (as marketed). -/
def custoDeContaNaTAEG (contaObrigatoria : Bool) : Bool := contaObrigatoria

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 4 (vigor 1900-01-01). With non-quantifiable variation of TAN, the TAEG is computed with the TAN at conclusion held fixed in every period. -/
def tanParaCalculoTAEG (tanNaCelebracao : Rate) : Nat → Rate := fun _ => tanNaCelebracao

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 5 (vigor 1900-01-01). Contract with a fixed TAN for an initial period of at least five years, then a new fixed TAN to be negotiated. -/
def contratoDeTanFixaInicial (anosTanFixaInicial : Nat) (novaTanFixaNegociadaDepois : Bool) : Bool :=
  decide (5 ≤ anosTanFixaInicial) && novaTanFixaNegociadaDepois

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 5 (vigor 1900-01-01). The additional indicative TAEG covers only the initial fixed period. -/
def horizonteTAEGAdicional (anosTanFixaInicial anosContrato : Nat) : Nat := min anosTanFixaInicial anosContrato

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 5 (vigor 1900-01-01). At the end of the initial period the outstanding capital is assumed repaid. -/
def ultimoFluxoTAEGAdicional (prestacao capitalEmDivida : Cents) : Cents := prestacao + capitalEmDivida

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 6 e 8 (vigor 1900-01-01). When the TAN may vary (and the contract is not that of n.º 5) the consumer is informed of the impacts and given an additional TAEG illustrating a significant rise. -/
def deveInformarImpactoEAdicional (permiteVariacaoTAN contratoDeTanFixaInicial : Bool) : Bool :=
  permiteVariacaoTAN && !contratoDeTanFixaInicial

/-- Source: DL 74-A/2017 [decreto] art. 15 n.º 7 e 8 (vigor 1900-01-01). Where there is no ceiling on the TAN the information must carry the warning that the TAEG may change. -/
def deveAdvertirSemLimite (permiteVariacaoTAN contratoDeTanFixaInicial haLimiteMaximoTAN : Bool) : Bool :=
  deveInformarImpactoEAdicional permiteVariacaoTAN contratoDeTanFixaInicial && !haLimiteMaximoTAN

/-- Art. 15 n.º 8: a n.º 5 contract never owes the n.º 6 and 7 information. -/
theorem n5_dispensa_n6_n7 (p l : Bool) (h : contratoDeTanFixaInicial 5 true = true) :
    deveInformarImpactoEAdicional p (contratoDeTanFixaInicial 5 true) = false ∧
    deveAdvertirSemLimite p (contratoDeTanFixaInicial 5 true) l = false := by
  simp [deveAdvertirSemLimite, deveInformarImpactoEAdicional, h]

/-! ## Art. 17 -/

/-- The content the individual file must hold under art. 17 n.º 3. -/
structure ProcessoIndividual where
  emSuporteDuradouro : Bool
  relatorioAvaliacaoImovel : Bool
  comunicacoesEntrePartes : Bool
  relatorioCapacidadeFinanceira : Bool
  propostasApresentadas : Bool

/-- Source: DL 74-A/2017 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The file for a consumer whose solvency was assessed is on a durable medium and holds the valuation report, communications, financial-capacity report and proposals. -/
def processoCompleto (p : ProcessoIndividual) : Bool :=
  p.emSuporteDuradouro && p.relatorioAvaliacaoImovel && p.comunicacoesEntrePartes &&
  p.relatorioCapacidadeFinanceira && p.propostasApresentadas

/-- Source: DL 74-A/2017 [decreto] art. 17 n.º 4 (vigor 1900-01-01). The file must be kept for the life of the contract and five years after its end (up to the anniversary). -/
def deveConservarProcesso (termoContrato hoje : Date) : Bool :=
  decide (hoje ≤ addYears termoContrato 5)

/-! ## Art. 18 -/

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 1 (vigor 2023-06-28). The valuer is independent and registered with the CMVM. -/
def peritoConforme (independente registadoCMVM : Bool) : Bool := independente && registadoCMVM

/-- What the lender hands over. -/
inductive Entrega | original | duplicado
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 2 a 4 (vigor 2023-06-28). If the consumer paid for the valuation he holds the documents and gets the original; otherwise he gets a duplicate. -/
def documentosAEntregar (avaliacaoAExpensasDoConsumidor : Bool) : Entrega :=
  if avaliacaoAExpensasDoConsumidor then .original else .duplicado

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 4 (vigor 2023-06-28). Delivery within 10 days of receipt of the documents. -/
def entregaNoPrazo (recebidosEm entreguesEm : Date) : Bool := decide (elapsed recebidosEm entreguesEm ≤ 10)

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 5 (vigor 2023-06-28). A written complaint about the result or grounds of the valuation gets a reasoned reply. -/
def reclamacaoRespondida (houveReclamacaoEscrita respostaFundamentada : Bool) : Bool :=
  !houveReclamacaoEscrita || respostaFundamentada

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 7 (vigor 2023-06-28). No charge for a revaluation the lender starts to comply with legal or regulatory rules. -/
def podeCobrarReavaliacao (iniciativaDoMutuante emCumprimentoDeNormas : Bool) : Bool :=
  !(iniciativaDoMutuante && emCumprimentoDeNormas)

/-- A valuation report the consumer wants the lender to use (art. 18 n.º 8). -/
structure Relatorio where
  emitidoEm : Date
  porIniciativaDeMutuante : Bool
  peritoVinculadoAoMutuante : Bool
  peritoSemIncompatibilidade : Bool

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 8 (vigor 2023-06-28). The consumer may propose a report issued under six months ago, at a lender's initiative, by a tied valuer with no incompatibility. -/
def podeSerProposto (r : Relatorio) (hoje : Date) : Bool :=
  decide (hoje < addMonths r.emitidoEm 6) && r.porIniciativaDeMutuante && r.peritoVinculadoAoMutuante &&
  r.peritoSemIncompatibilidade

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 9 (vigor 2023-06-28). The lender may object to a report over three months old if it shows with reasons relevant market changes. -/
def mutuantePodeOporse (r : Relatorio) (hoje : Date) (alteracoesDeMercadoDemonstradas : Bool) : Bool :=
  decide (addMonths r.emitidoEm 3 < hoje) && alteracoesDeMercadoDemonstradas

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 10 (vigor 2023-06-28). The lender must tell the consumer, on a durable medium, if n.º 8 is not met or it objects under n.º 9. -/
def deveInformarConsumidor (requisitosN8Cumpridos oposicaoN9 : Bool) : Bool := !requisitosN8Cumpridos || oposicaoN9

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 10 (vigor 2023-06-28). The information is given within five working days of receiving the proposal, on a durable medium. -/
def informacaoNoPrazo (diasUteisDecorridos : Nat) (suporteDuradouro : Bool) : Bool :=
  decide (diasUteisDecorridos ≤ 5) && suporteDuradouro

/-- Source: DL 74-A/2017 [decreto] art. 18 n.º 11 (vigor 2023-06-28). The lender bears the valuation cost when it does not accept the proposal, unless it relied on n.º 9. -/
def mutuanteSuportaCusto (aceitouProposta fundadaNoN9 : Bool) : Bool := !aceitouProposta && !fundadaNoN9

/-- Art. 18 n.º 8 and 9: objection is possible only for reports between three and six months old. -/
theorem oposicao_so_entre_3_e_6_meses (r : Relatorio) (hoje : Date) (m : Bool)
    (h8 : podeSerProposto r hoje = true) (h9 : mutuantePodeOporse r hoje m = true) :
    addMonths r.emitidoEm 3 < hoje ∧ hoje < addMonths r.emitidoEm 6 := by
  simp only [podeSerProposto, mutuantePodeOporse, Bool.and_eq_true, decide_eq_true_eq] at h8 h9
  exact ⟨h9.1, h8.1.1.1⟩

/-- A report no more than three months old can never be objected to under n.º 9. -/
theorem relatorio_recente_sem_oposicao (r : Relatorio) (hoje : Date) (m : Bool)
    (h : ¬ addMonths r.emitidoEm 3 < hoje) : mutuantePodeOporse r hoje m = false := by
  simp [mutuantePodeOporse, h]

/-! ## Art. 20 -/

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 2 (vigor 1900-01-01). For a foreign-currency loan the lender proposes a national-currency loan (if applicable) or autonomous hedging instruments. -/
def propostasMoedaEstrangeiraConformes (emprestimoMoedaNacionalAplicavel propostoMoedaNacional propostoInstrumentoCobertura : Bool) : Bool :=
  (emprestimoMoedaNacionalAplicavel && propostoMoedaNacional) || propostoInstrumentoCobertura

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Without a hedging instrument, the FINE carries examples of a strong depreciation, and of a strong depreciation together with a rise of the loan rate. -/
def exemplosNaFINEConformes (haInstrumentoCobertura exemploDepreciacao exemploDepreciacaoEJuros : Bool) : Bool :=
  haInstrumentoCobertura || (exemploDepreciacao && exemploDepreciacaoEJuros)

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Strong fluctuation: national currency loses 20 % of its value in the loan currency; the exchange rate (national per foreign, any common scale) rises to at least 125 %. -/
def forteFlutuacao (cambioNaCelebracao cambioAtual : Int) : Bool :=
  decide (125 * cambioNaCelebracao ≤ 100 * cambioAtual)

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Other reading of n.º 4: the exchange rate (national per foreign) rises by 20 %. -/
def forteFlutuacaoLeituraB (cambioNaCelebracao cambioAtual : Int) : Bool :=
  decide (120 * cambioNaCelebracao ≤ 100 * cambioAtual)

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). An amount (debt or instalment) in national currency exceeds by more than 20 % the amount at the contract-date rate. -/
def excedeVintePorCento (montanteAtual montanteAoCambioInicial : Cents) : Bool :=
  decide (6 * montanteAoCambioInicial < 5 * montanteAtual)

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). The holder must be warned, periodically and on paper or durable medium, at least when the total debt or the instalment passes that 20 % threshold. -/
def alertaDevido (dividaAtual dividaAoCambioInicial prestacaoAtual prestacaoAoCambioInicial : Cents) : Bool :=
  excedeVintePorCento dividaAtual dividaAoCambioInicial || excedeVintePorCento prestacaoAtual prestacaoAoCambioInicial

/-- Source: DL 74-A/2017 [decreto] art. 20 n.º 6 (vigor 1900-01-01). The warning states the increase of the total debt and explains any mechanism that limits the exchange risk. -/
def conteudoAlertaConforme (indicaAumentoDividaTotal explicaMecanismosDeLimitacao : Bool) : Bool :=
  indicaAumentoDividaTotal && explicaMecanismosDeLimitacao

/-- The two readings of art. 20 n.º 4 differ: a 22 % rise is a strong fluctuation only on reading B. -/
theorem leituras_n4_diferem :
    forteFlutuacaoLeituraB 1000 1220 = true ∧ forteFlutuacao 1000 1220 = false := by decide

/-- The depreciation reading is the stricter one. -/
theorem leitura_A_implica_B (c0 c1 : Int) (h : 0 ≤ c0) (hA : forteFlutuacao c0 c1 = true) :
    forteFlutuacaoLeituraB c0 c1 = true := by
  simp only [forteFlutuacao, forteFlutuacaoLeituraB, decide_eq_true_eq] at *
  omega

/-! ## Art. 22 -/

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 1 (vigor 2025-12-10). Any change of TAN is notified on paper or durable medium before it takes effect. -/
def alteracaoTANNotificada (notificadoEm produzEfeitosEm : Date) (suporteDuradouro : Bool) : Bool :=
  suporteDuradouro && decide (notificadoEm < produzEfeitosEm)

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 2 (vigor 2025-12-10). The notice gives the payments after the new TAN and, if their number or frequency changes, the details. -/
def conteudoAlteracaoTANConforme (indicaMontantes mudouNumeroOuFrequencia detalhaMudancas : Bool) : Bool :=
  indicaMontantes && (!mudouNumeroOuFrequencia || detalhaMudancas)

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 3 (vigor 2025-12-10). Before any other modification: description of the change, time limit and need for consent, and the right to complain with the authority's contacts, on paper or durable medium. -/
def outraModificacaoConforme (suporte descricaoEPrazo exigeConsentimentoIndicado indicaReclamacaoEContactos : Bool) : Bool :=
  suporte && descricaoEPrazo && exigeConsentimentoIndicado && indicaReclamacaoEContactos

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 5 (vigor 2025-12-10). The distrate is issued and sent within 14 working days of the end of the contract, free of charge, once all obligations are met. -/
def prazoDistrate22 (diasUteisDesdeTermo : Nat) : Bool := decide (diasUteisDesdeTermo ≤ 14)

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 5 (vigor 2025-12-10). No commission may be charged for the distrate once the obligations were fully met. -/
def comissaoDistrateLicita22 (obrigacoesIntegralmenteCumpridas : Bool) (comissao : Cents) : Bool :=
  !obrigacoesIntegralmenteCumpridas || decide (comissao = 0)

/-- Source: DL 74-A/2017 [decreto] art. 22 n.º 6 (vigor 2025-12-10). The extra expense of issuing the mortgage-cancellation document in another way than the Código do Registo Predial's cannot be passed to the consumer. -/
def despesaAdicionalCancelamentoLicita (formaDistintaDaDoCRP : Bool) (imputadoAoConsumidor : Cents) : Bool :=
  !formaDistintaDaDoCRP || decide (imputadoAoConsumidor = 0)

/-! ## Art. 28-A -/

/-- Commissions the lender might charge, as art. 28-A n.º 1 distinguishes them. -/
inductive Comissao
  | processamentoPrestacao (porCredorOuEntidadeRelacionada : Bool)
  | emissaoDistrate
  | declaracaoDivida (paraApoiosOuServicosPublicos : Bool) (ordemNoAno : Nat)
  | outra

/-- Source: DL 74-A/2017 [decreto] art. 28-A n.º 1 (vigor 2023-06-28). The commissions of a), b) and c) (up to six declarations a year) are forbidden. -/
def cobrancaProibida : Comissao → Bool
  | .processamentoPrestacao p => p
  | .emissaoDistrate => true
  | .declaracaoDivida social n => social && decide (n ≤ 6)
  | .outra => false

/-- Source: DL 74-A/2017 [decreto] art. 28-A n.º 1 b) (vigor 2023-06-28). The distrate is provided automatically and free within 14 days (read as calendar days) of the end of the contract. -/
def prazoDistrate28A (diasDesdeTermo : Nat) : Bool := decide (diasDesdeTermo ≤ 14)

/-- Source: DL 74-A/2017 [decreto] art. 28-A n.º 2 (vigor 2023-06-28). Only one commission for the analysis and decision on the credit (valuation charges apart). -/
def comissaoAnaliseConforme (numeroDeComissoesDeAnalise : Nat) : Bool := decide (numeroDeComissoesDeAnalise ≤ 1)

/-- The seventh debt declaration of a year for social purposes may be charged, the sixth may not. -/
theorem sexta_gratuita_setima_nao : cobrancaProibida (.declaracaoDivida true 6) = true ∧
    cobrancaProibida (.declaracaoDivida true 7) = false := by decide

/-- If the distrate is within 14 calendar days it is within 14 working days: the 28-A deadline is never laxer. -/
theorem prazo28A_implica_prazo22 (termo entrega : Date) (h : prazoDistrate28A (elapsed termo entrega) = true) :
    prazoDistrate22 (workingDaysBetween termo entrega) = true := by
  simp only [prazoDistrate28A, prazoDistrate22, decide_eq_true_eq] at *
  exact Nat.le_trans (workingDaysBetween_le termo entrega) h

/-- A contract ending on Monday 2024-01-01 and a distrate on Friday 2024-01-19: 14 working days, 18 calendar days. -/
theorem exemplo_distrate :
    let termo : Date := ⟨2024, 1, 1⟩
    let entrega : Date := ⟨2024, 1, 19⟩
    workingDaysBetween termo entrega = 14 ∧ elapsed termo entrega = 18 := by decide

/-- Finding that depends on the reading: the two deadlines for the distrate are not equivalent if
art. 28-A n.º 1 b) is a delivery deadline in calendar days. No defect if it is only the condition of
the commission ban, or if its 14 days are working days. -/
theorem prazos_distrate_divergem :
    ∃ termo entrega : Date, prazoDistrate22 (workingDaysBetween termo entrega) = true ∧
      prazoDistrate28A (elapsed termo entrega) = false :=
  ⟨⟨2024, 1, 1⟩, ⟨2024, 1, 19⟩, by decide⟩

/-! ## Art. 23 -/

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The consumer may prepay partially at any time, any amount, on an instalment date with seven working days' notice. -/
def reembolsoParcialPermitido (dataCoincideComVencimento : Bool) (preavisoDiasUteis : Nat) : Bool :=
  dataCoincideComVencimento && decide (7 ≤ preavisoDiasUteis)

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Total prepayment at any time with ten working days' notice. -/
def reembolsoTotalPermitido (preavisoDiasUteis : Nat) : Bool := decide (10 ≤ preavisoDiasUteis)

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 4 (vigor 1900-01-01). On a request for prepayment the lender gives without delay, on paper or durable medium, the impact and the assumptions used. -/
def informacaoReembolsoConforme (semDemora suporte descreveHipoteses : Bool) : Bool :=
  semDemora && suporte && descreveHipoteses

/-- Rate regime applicable in the period in which prepayment occurs. -/
inductive Regime | variavel | fixa
  deriving DecidableEq

/-- Kind of credit, for art. 23 n.º 7. -/
inductive TipoCredito | normal | descobertoComGarantiaHipotecaria
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Commission ceiling in milli-percent of the capital repaid: 0,5 % variable regime, 2 % fixed regime. -/
def percentagemMaxima : Regime → Rate
  | .variavel => 500
  | .fixa => 2000

/-- Reasons that bar any prepayment commission (n.º 9) and their proofs. -/
structure MotivoIsentante where
  morte : Bool
  desempregoComprovado : Bool
  deslocacaoProfissionalComprovada : Bool

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 9 (vigor 1900-01-01). Death, unemployment or professional relocation: no prepayment commission. -/
def temMotivoIsentante (m : MotivoIsentante) : Bool :=
  m.morte || m.desempregoComprovado || m.deslocacaoProfissionalComprovada

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 5 a 9 (vigor 1900-01-01). Ceiling of the prepayment commission, in 10^-5 cent: none for an overdraft facility with mortgage (n.º 7) or for the n.º 9 reasons, otherwise 0,5 % / 2 % of the capital repaid. -/
def comissaoMaxima (regime : Regime) (tipo : TipoCredito) (m : MotivoIsentante) (capitalReembolsado : Cents) : Int :=
  if tipo = .descobertoComGarantiaHipotecaria || temMotivoIsentante m then 0
  else scaled capitalReembolsado (percentagemMaxima regime)

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 6 (vigor 1900-01-01). A commission is valid if the contract states it and it does not exceed the ceiling; exemption or a lower amount is allowed. -/
def comissaoValida (regime : Regime) (tipo : TipoCredito) (m : MotivoIsentante) (capital : Cents)
    (constaClaramenteDoContrato : Bool) (comissao : Int) : Bool :=
  constaClaramenteDoContrato && decide (0 ≤ comissao) && decide (comissao ≤ comissaoMaxima regime tipo m capital)

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 8 (vigor 1900-01-01). Besides the commission, only third-party costs (registries, notaries, tax) that are passable to the consumer, with documentary justification, may be charged. -/
def encargoAdicionalLicito (exigidoPorTerceiros repercutivel justificadoDocumentalmente : Bool) : Bool :=
  exigidoPorTerceiros && repercutivel && justificadoDocumentalmente

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 10 (vigor 1900-01-01). Unemployed: was employed or self-employed and has been registered at the employment centre for more than three months, proved by an IEFP declaration. -/
def desempregoComprovado (foiTrabalhador : Bool) (inscritoDesde hoje : Date) (declaracaoIEFP : Bool) : Bool :=
  foiTrabalhador && decide (addMonths inscritoDesde 3 < hoje) && declaracaoIEFP

/-- Who moves or changes workplace, for art. 23 n.º 11. -/
inductive Pessoa | consumidor | outroMembroDoAgregado | descendente
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 23 n.º 11 (vigor 1900-01-01). Professional relocation of the consumer or another household member (not a descendant) to a place more than 50 km in a straight line from the property, forcing a change of permanent home, proved by contract or employer's declaration. -/
def deslocacaoProfissional (quem : Pessoa) (distanciaLinhaRetaMetros : Nat) (implicaMudarHabitacaoPermanente provaDocumental : Bool) : Bool :=
  decide (quem ≠ .descendente) && decide (50000 < distanciaLinhaRetaMetros) && implicaMudarHabitacaoPermanente && provaDocumental

/-- The ceiling never gets higher with the capital repaid. -/
theorem teto_monotono (r : Regime) (t : TipoCredito) (m : MotivoIsentante) (c1 c2 : Cents) (h : c1 ≤ c2) :
    comissaoMaxima r t m c1 ≤ comissaoMaxima r t m c2 := by
  unfold comissaoMaxima scaled
  split
  · exact Int.le_refl _
  · cases r <;> simp only [percentagemMaxima] <;> (unfold Cents Rate at *; omega)

/-- For the same repaid capital the fixed-rate ceiling is at least the variable-rate ceiling. -/
theorem teto_fixa_ge_variavel (t : TipoCredito) (m : MotivoIsentante) (c : Cents) (h : 0 ≤ c) :
    comissaoMaxima .variavel t m c ≤ comissaoMaxima .fixa t m c := by
  unfold comissaoMaxima scaled
  split
  · exact Int.le_refl _
  · simp [percentagemMaxima]; unfold Cents Rate at *; omega

/-- With a n.º 9 reason or an overdraft facility, only a zero commission is valid. -/
theorem isencao_so_zero (r : Regime) (t : TipoCredito) (m : MotivoIsentante) (c : Cents) (k : Bool) (x : Int)
    (h : t = .descobertoComGarantiaHipotecaria ∨ temMotivoIsentante m = true)
    (hv : comissaoValida r t m c k x = true) : x = 0 := by
  have hm : comissaoMaxima r t m c = 0 := by
    unfold comissaoMaxima
    rcases h with h | h <;> simp [h]
  simp only [comissaoValida, hm, Bool.and_eq_true, decide_eq_true_eq] at hv
  omega

/-! ## Art. 24 -/

/-- Source: DL 74-A/2017 [decreto] art. 24 n.º 1 (vigor 1900-01-01). The old lender gives the new lender the information (capital outstanding, time elapsed) within ten working days. -/
def informacaoAoNovoMutuanteNoPrazo (diasUteis : Nat) : Bool := decide (diasUteis ≤ 10)

/-- Source: DL 74-A/2017 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Total prepayment for transfer does not invalidate the insurance contracts; only the beneficiary changes, without affecting covered risks. -/
def seguroMantemValidade (reembolsoTotalParaTransferencia substituiBeneficiarioPeloNovoMutuante afetaRiscosCobertos : Bool) : Bool :=
  !reembolsoTotalParaTransferencia || (substituiBeneficiarioPeloNovoMutuante && !afetaRiscosCobertos)

/-- Source: DL 74-A/2017 [decreto] art. 24 n.º 3 (vigor 1900-01-01). A clause contrary to n.º 2, or that worsens the position of the insured or consumer because of the transfer, is ineffective. -/
def clausulaProduzEfeitos (contrariaAoN2 agravaPosicaoPorCausaDaTransferencia : Bool) : Bool :=
  !contrariaAoN2 && !agravaPosicaoPorCausaDaTransferencia

/-! ## Art. 25 -/

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 1 (vigor 2019-02-13). No commission for analysing a renegotiation. -/
def comissaoAnaliseRenegociacaoLicita (comissao : Cents) : Bool := decide (comissao = 0)

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 2 b) (vigor 2019-02-13). Household effort-rate ceiling in milli-percent: 55 %, or 60 % with two or more dependants. -/
def limiteTaxaEsforco (dependentes : Nat) : Rate := if 2 ≤ dependentes then 60000 else 55000

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 4 (vigor 2019-02-13). A lease qualifies only if it states that the property is mortgaged for a home loan and obliges the tenant to pay the rent into the loan account. -/
def arrendamentoQualificado (mencionaHipotecaDeHabitacao rendaNaContaDoEmprestimo : Bool) : Bool :=
  mencionaHipotecaDeHabitacao && rendaNaContaDoEmprestimo

/-- Reasons for the renegotiation (n.º 2). -/
inductive Motivo
  | arrendamento (qualificado : Bool)
  | rupturaOuFalecimento (titularUnico : Bool) (taxaEsforco : Rate) (dependentes : Nat)
  | outro

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 2 (vigor 2019-02-13). The renegotiation is protected: home loan, and a lease of the property that qualifies, or a break-up/death where the remaining borrower's household effort rate is under the ceiling. -/
def protegidoContraAgravamento (finalidadeHabitacaoPropria : Bool) : Motivo → Bool
  | .arrendamento q => finalidadeHabitacaoPropria && q
  | .rupturaOuFalecimento unico taxa dep => finalidadeHabitacaoPropria && unico && decide (taxa < limiteTaxaEsforco dep)
  | .outro => false

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 2 (vigor 2019-02-13). In a protected renegotiation the charges (e.g. spreads) may not rise. -/
def renegociacaoLicita (protegido : Bool) (encargosAntes encargosDepois : Cents) : Bool :=
  !protegido || decide (encargosDepois ≤ encargosAntes)

/-- Source: DL 74-A/2017 [decreto] art. 25 n.º 5 (vigor 2019-02-13). The lease lapses on foreclosure sale or dation in payment for the consumer's default, unless lender and consumer agreed new credit terms because of the lease. -/
def arrendamentoCaduca (vendaExecutivaOuDacao fundadaEmIncumprimentoDoConsumidor acordoAlteracaoFundadoNoArrendamento : Bool) : Bool :=
  vendaExecutivaOuDacao && fundadaEmIncumprimentoDoConsumidor && !acordoAlteracaoFundadoNoArrendamento

/-- Having more dependants never takes the n.º 2 b) protection away. -/
theorem mais_dependentes_mais_protecao (h : Bool) (u : Bool) (t : Rate) (d d' : Nat) (hd : d ≤ d')
    (hp : protegidoContraAgravamento h (.rupturaOuFalecimento u t d) = true) :
    protegidoContraAgravamento h (.rupturaOuFalecimento u t d') = true := by
  simp only [protegidoContraAgravamento, limiteTaxaEsforco, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨h1, h2⟩, h3⟩ := hp
  refine ⟨⟨h1, h2⟩, ?_⟩
  unfold Rate at *
  split at h3 <;> split <;> simp_all <;> omega

/-- The cliff: with one dependant 56 % is not protected, with two it is. -/
theorem degrau_taxa_esforco :
    protegidoContraAgravamento true (.rupturaOuFalecimento true 56000 1) = false ∧
    protegidoContraAgravamento true (.rupturaOuFalecimento true 56000 2) = true := by decide

/-! ## Art. 27 -/

/-- State of an instalment of the schedule. -/
inductive EstadoPrestacao | paga | naoPaga | parcialRegularizada | parcialNaoRegularizada
  deriving DecidableEq

/-- Source: DL 74-A/2017 [decreto] art. 27 n.º 2 (vigor 1900-01-01). A partial payment is disregarded if shortfall and default interest are paid by the next instalment; otherwise, like non-payment, it counts as default. -/
def contaComoFalta : EstadoPrestacao → Bool
  | .naoPaga => true
  | .parcialNaoRegularizada => true
  | _ => false

/-- Source: DL 74-A/2017 [decreto] art. 27 n.º 1 a) (vigor 1900-01-01). Three successive instalments counted as unpaid. -/
def temTresSucessivasEmFalta : List EstadoPrestacao → Bool
  | a :: b :: c :: rest => (contaComoFalta a && contaComoFalta b && contaComoFalta c) || temTresSucessivasEmFalta (b :: c :: rest)
  | _ => false

/-- Source: DL 74-A/2017 [decreto] art. 27 n.º 1 b) (vigor 1900-01-01). Cumulatively: a supplementary period of at least 30 days with express warning was granted, and the consumer did not pay within it. -/
def prazoSuplementarCumprido (diasConcedidos : Nat) (comAdvertenciaExpressa consumidorPagou : Bool) : Bool :=
  decide (30 ≤ diasConcedidos) && comAdvertenciaExpressa && !consumidorPagou

/-- Source: DL 74-A/2017 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The lender may invoke loss of the benefit of the term or resolution only if a) and b) both hold. -/
def podeInvocarPerdaBeneficioOuResolucao (calendario : List EstadoPrestacao) (diasConcedidos : Nat)
    (comAdvertenciaExpressa consumidorPagou : Bool) : Bool :=
  temTresSucessivasEmFalta calendario && prazoSuplementarCumprido diasConcedidos comAdvertenciaExpressa consumidorPagou

/-- If no instalment counts as a default there are no three successive ones. -/
theorem sem_faltas_sem_tres (l : List EstadoPrestacao) (h : ∀ e ∈ l, contaComoFalta e = false) :
    temTresSucessivasEmFalta l = false := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    match t with
    | [] => rfl
    | [b] => rfl
    | b :: c :: rest =>
      have ha := h a (by simp)
      simp [temTresSucessivasEmFalta, ha, ih (fun e he => h e (by simp_all))]

/-- A regularised partial payment in the middle breaks the run of three. -/
theorem parcial_regularizada_quebra_sequencia :
    temTresSucessivasEmFalta [.naoPaga, .parcialRegularizada, .naoPaga, .naoPaga] = false ∧
    temTresSucessivasEmFalta [.naoPaga, .parcialNaoRegularizada, .naoPaga] = true := by decide

/-- A 29-day period never suffices. -/
theorem vinte_nove_dias_nao_basta (l : List EstadoPrestacao) (a p : Bool) :
    podeInvocarPerdaBeneficioOuResolucao l 29 a p = false := by
  simp [podeInvocarPerdaBeneficioOuResolucao, prazoSuplementarCumprido]

/-! ## Art. 32 -/

/-- A coima frame, in cents. -/
structure Quadro where
  minimo : Cents
  maximo : Cents

/-- A frame is usable only if its minimum does not exceed its maximum. -/
def Quadro.valido (q : Quadro) : Bool := decide (q.minimo ≤ q.maximo)

/-- Source: DL 74-A/2017 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Negligence is punishable and the maximum limit is reduced to half; the text is silent on the minimum. -/
def quadroNegligencia (q : Quadro) : Quadro := { q with maximo := q.maximo / 2 }

/-- Source: DL 74-A/2017 [decreto] art. 32 n.º 1 (vigor 1900-01-01). An attempt is punished with the frame of the consummated offence, specially attenuated; the attenuation is a parameter because the text does not define it. -/
def quadroTentativa (atenuacaoEspecial : Quadro → Quadro) (q : Quadro) : Quadro := atenuacaoEspecial q

/-- The negligence maximum never exceeds the full maximum (for a non-negative maximum). -/
theorem negligencia_nao_excede (q : Quadro) (h : 0 ≤ q.maximo) : (quadroNegligencia q).maximo ≤ q.maximo := by
  simp [quadroNegligencia]; unfold Cents at *; omega

/-- Halving only the maximum leaves a usable frame exactly when twice the minimum is at most the maximum. -/
theorem negligencia_valida_sse (q : Quadro) :
    (quadroNegligencia q).valido = true ↔ 2 * q.minimo ≤ q.maximo := by
  simp [quadroNegligencia, Quadro.valido]; unfold Cents at *; omega

/-! ## Art. 38 -/

/-- Source: DL 74-A/2017 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The offer of out-of-court means is made by joining at least two ADR entities under Lei 144/2015. -/
def adesaoADRConforme (entidadesAderidas : Nat) : Bool := decide (2 ≤ entidadesAderidas)

/-- Source: DL 74-A/2017 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Within 15 days of joining, the lender tells the Banco de Portugal which entities it joined. -/
def comunicacaoAoBdPNoPrazo (adesao comunicacao : Date) : Bool := decide (elapsed adesao comunicacao ≤ 15)

/-- Source: DL 74-A/2017 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Cross-border disputes are routed to an entity that signed the FIN-NET protocol. -/
def litigioTransfronteiricoEncaminhado (encaminhadoParaSignatarioFINNET : Bool) : Bool := encaminhadoParaSignatarioFINNET

/-- Source: DL 74-A/2017 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The lender offers effective and adequate extrajudicial means of complaint and dispute resolution, access to the courts unaffected. -/
def ofertaMeiosExtrajudiciais (adesaoConforme meiosEficazesEAdequados : Bool) : Bool := adesaoConforme && meiosEficazesEAdequados

/-! ## Art. 45 -/

/-- Source: DL 74-A/2017 [decreto] art. 45 n.º 1 (vigor 2023-06-28). The portarias of art. 6 n.º 5 and 7 and art. 11 n.º 6 were due 90 days after publication. -/
def prazoPortarias (publicacao : Date) : Date := publicacao.addDays 90

/-- Source: DL 74-A/2017 [decreto] art. 45 n.º 2 (vigor 2023-06-28). The Banco de Portugal's implementing avisos were due 90 days after publication. -/
def prazoAvisosBdP (publicacao : Date) : Date := publicacao.addDays 90

/-- Published on 2017-06-23 (Diário da República n.º 120/2017), the deadline fell on 2017-09-21. -/
theorem prazo_regulamentacao_2017 :
    prazoPortarias ⟨2017, 6, 23⟩ = ⟨2017, 9, 21⟩ ∧ prazoAvisosBdP ⟨2017, 6, 23⟩ = ⟨2017, 9, 21⟩ := by decide

end Law.Acts.DL_74_A_2017.P001
