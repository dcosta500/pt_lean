import Law.Common

/-!
# Lei da Televisão (Lei n.º 27/2007) — batch 002: exclusive rights, programming quotas, public service, antena, reply, penalties

## Formalized
Articles 32, 33, 34-A (n.º 6), 36, 39, 40, 43, 44, 45, 46, 47, 52, 57, 59, 60, 61, 66, 67, 68, 69, 71, 72, 74, 75.

## Modelling choices
* Times of day and durations are `Nat` seconds, minutes or hours as each definition says; "dias" in the rules on the
  right of reply are counted in whole hours from the moment of the emission (`24 * dias`). Judgments of fact
  ("estritamente indispensável", "manifestamente sem fundamento") are `Bool` inputs.
* Percentages are compared by cross-multiplication (`100 * parte ≥ pct * base`), so no rounding is chosen.
* A reduction or increase "de um terço", "a metade" or "para um terço" is expressed in exact fractions of the
  original unit (thirds, sixths); the statute does not say how to round.
* Periods suspended by art. 66 n.º 2 and art. 67 n.º 2 are a list of disjoint intervals `(start, end)` in hours;
  `prazoFinal` pushes the expiry out by the length of each interval that begins before it.
* Working days (art. 68 n.º 4) are counted over the calendar of `Law.Date`, with the holidays as an input predicate.
* Articles 32 n.º 8, 34-A n.os 1 to 5 and 7, 36 n.º 4, 47 n.º 1, 52 n.os 5 to 7, 57 n.os 1, 2, 4 and 7, 59 n.os 6 and 7,
  61 n.º 4 and 71 n.os 4 to 6 are organisational or open-textured paragraphs and only appear where an input is needed.

## Readings
* 32 n.º 2: "outros acontecimentos" means events other than the political ones of n.º 1 (which cannot be acquired
  at all); the obligation falls on the holder when the acquirer has conditional access OR has no national coverage.
* 36 n.º 3: the statute does not say from when the 60 days run for an amendment; `estatutoEntregueEmTempo` takes the
  starting point as an input (the start of broadcasts for n.º 2, the amendment for n.º 3).
* 40 n.º 1: the 10 % / 20 % are of the broadcasting time of each of the two periods (6-18 h and 18-24 h) taken
  separately; the excluded items of n.º 2 are subtracted from the time counted.
* 44 n.º 3: the 20 % is of the whole broadcasting time (unlike n.º 2, no exclusions are listed).
* 44 n.º 5: "até um máximo de 25 %" has two readings: `sobreQuota` (other Lusophone programmes may fill at most 25 %
  of the quota itself) and `sobreEmissao` (they may fill the quota up to 25 % of the broadcasting time).
* 45 n.º 2: the quota is measured by number of titles in the catalogue; the "metade dessa percentagem" is 15 %.
* 59 n.º 3 b): "por cada 15 000 votos" counts whole blocks. n.º 5: "mais de uma vez em cada 15 dias" is read as a
  minimum gap of 15 days between two uses; the final exception ("globalmente inferior") lifts only the minimum
  duration, when the holder's whole annual time is below it.
* 60 n.º 1: the suspension runs from the day one calendar month before the first day of the campaign (clamped to the
  last day of the shorter month) up to the day before that campaign; the electoral law governs from then on.
* 66 n.º 2: the suspension runs from the request until 24 hours after the material was made available.
* 67 n.º 1 and 68 n.º 3: days are counted as consecutive days (24 hours each).
* 69 n.º 3 b): the response stays accessible for the longer of the programme's stay in the catalogue and 7 days.
* 71 n.º 3: the reduction is taken from the penalties of the "correspondentes tipos legais", not from the penalties
  already increased by n.º 2.
* 74 n.os 2 and 3: they speak of "contra-ordenações" and "coimas" although n.º 1 only has prison and multa; the
  reading `reducoesSobrePenasDoN1` applies the reductions to the limits of n.º 1, `soCoimas` takes the words literally.

## Findings
* `n2_implicado_por_n1_46`: depends on the reading. Art. 46 n.º 1 asks for 10 % and n.º 2 for half
  of that percentage, of the same category of works.
  - both are measured on the same programme service: n.º 2 is implied by n.º 1 and adds nothing;
  - n.º 1 binds «Os operadores de televisão» for their programming as a whole, and n.º 2 each of «Os
    serviços de programas […] classificados como generalistas»: an operator may reach the 10 % with
    another service, and n.º 2 then still asks for 5 % in the generalist one. No defect.
* `literal_sem_efeito_util_74`: depends on the reading. Art. 74 n.º 1 provides a crime («prisão até
  2 anos ou com multa até 240 dias») and no coima, but n.º 2 reduces the limits «das
  contra-ordenações previstas no número anterior» and n.º 3 those «das coimas previstos nos números
  anteriores». The two numbers have the same words as art. 75 n.ºs 2 and 3, where n.º 1 does provide
  coimas.
  - literal: they touch only coimas, and there is none in n.º 1 to reduce;
  - they apply to the penalties of n.º 1, the reading encoded as the other case of `maximos74`: the
    reductions are real. No such defect, only an inexact word.
* `leitura_sobreEmissao_nao_exige_portugal` and `leitura_sobreQuota_exige_portugal`: art. 44 n.º 5
  has two readings that decide whether the 20 % quota of n.º 3 may be met without any Portuguese programme.

## Left out
* The detail of the lists of art. 32 n.os 4 and 8, the duty of art. 32 n.º 5 beyond its conditions, the plan of
  art. 34-A, the contract content of art. 52 n.os 6 and 7, the contributions of art. 45 n.os 3, 4 and 6, and the
  penalties for the crimes of art. 71 n.º 2 (which depend on other statutes).
-/

namespace Law.Acts.Lei_27_2007.P002

open Law

/-! ## Art. 32 — exclusive rights -/

/-- An acquisition of exclusive television rights, with the facts art. 32 turns on. -/
structure Aquisicao where
  operadorDeTelevisao : Bool
  direitosExclusivos : Bool
  acontecimentoPolitico : Bool
  interesseGeneralizado : Bool
  acessoCondicionado : Bool
  semCoberturaNacional : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 1 (vigor 1900-01-01). The acquisition by any television operator of exclusive rights to broadcast events of a political nature is null. -/
def aquisicaoNula (a : Aquisicao) : Bool :=
  a.operadorDeTelevisao && a.direitosExclusivos && a.acontecimentoPolitico

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The holder must give access to the event, on non-discriminatory normal market terms, when the acquirer has conditional access or no national coverage and the event is of generalised public interest (and not political). -/
def obrigadoAFacultarAcesso (a : Aquisicao) : Bool :=
  a.operadorDeTelevisao && a.direitosExclusivos && !a.acontecimentoPolitico && a.interesseGeneralizado &&
    (a.acessoCondicionado || a.semCoberturaNacional)

/-- An operator that asks for access. -/
structure Interessado where
  interessadoNaTransmissao : Bool
  hertzianaTerrestre : Bool
  coberturaNacional : Bool
  acessoNaoCondicionado : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The beneficiary must be interested and broadcast over terrestrial radio waves, with national coverage and unconditional access. -/
def podeExigirAcesso (a : Aquisicao) (i : Interessado) : Bool :=
  obrigadoAFacultarAcesso a && i.interessadoNaTransmissao && i.hertzianaTerrestre && i.coberturaNacional &&
    i.acessoNaoCondicionado

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Binding arbitration by the ERC takes place without agreement, at the request of either party. -/
def haArbitragemERC (haAcordo requerimentoDeUmaParte : Bool) : Bool := !haAcordo && requerimentoDeUmaParte

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 4 (vigor 1900-01-01). The list of events is published by 31 October of each year, except for exceptional additions due to a supervening and unforeseeable event. -/
def listaPublicadaEmTempo (ano : Nat) (publicacao : Date) (aditamentoExcepcional : Bool) : Bool :=
  aditamentoExcepcional || decide (publicacao ≤ ⟨ano, 10, 31⟩)

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 5 (vigor 1900-01-01). Holders of exclusive rights must hand the signal to operators with international broadcasts, for use restricted to them; absent agreement the ERC arbitrates. -/
def deveCederSinalInternacional (titularDeExclusivos operadorComEmissoesInternacionais : Bool) : Bool :=
  titularDeExclusivos && operadorComEmissoesInternacionais

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 6 (vigor 1900-01-01). An exclusive right may not be exercised so as to prevent a substantial part of the public of another Member State from following, on unconditional-access television, an event on the lists of n.º 8 under the conditions fixed there. -/
def exercicioVedado (eventoDasListasDoN8 impedeParteSubstancialDoPublicoDeOutroEstado : Bool) : Bool :=
  eventoDasListasDoN8 && impedeParteSubstancialDoPublicoDeOutroEstado

/-- Source: Lei 27/2007 [corpo] art. 32 n.º 7 (vigor 1900-01-01). Breach of n.º 2 or n.º 6 is sanctioned unless the holder shows it was impossible to comply. -/
def sancionavel (inobservanciaDoN2OuN6 demonstrouImpossibilidade : Bool) : Bool :=
  inobservanciaDoN2OuN6 && !demonstrouImpossibilidade

/-- Where the acquisition is null (n.º 1) there is no n.º 2 duty: the two cases are disjoint. -/
theorem nula_exclui_dever_n2 (a : Aquisicao) : aquisicaoNula a = true → obrigadoAFacultarAcesso a = false := by
  unfold aquisicaoNula obrigadoAFacultarAcesso
  cases a with | mk a b c d e f => cases a <;> cases b <;> cases c <;> simp

/-- A national unconditional-access acquirer is never bound by n.º 2. -/
theorem sem_dever_se_acesso_livre_nacional (a : Aquisicao) (h1 : a.acessoCondicionado = false)
    (h2 : a.semCoberturaNacional = false) : obrigadoAFacultarAcesso a = false := by
  simp [obrigadoAFacultarAcesso, h1, h2]

/-! ## Art. 33 — short news extracts -/

/-- Source: Lei 27/2007 [corpo] art. 33 n.º 1 (vigor 2011-05-11). Organisers and holders of exclusive rights may not oppose the broadcast of brief informative extracts by any television operator. -/
def oposicaoPermitida (breveExtractoInformativo : Bool) : Bool := !breveExtractoInformativo

/-- Source: Lei 27/2007 [corpo] art. 33 n.º 2 (vigor 2011-05-11). Using the holder's signal, the operator bears only the costs of making it available. -/
def custoSuportado (usaSinalDoTitular : Bool) (custoDeDisponibilizacao : Cents) : Cents :=
  if usaSinalDoTitular then custoDeDisponibilizacao else 0

/-- Source: Lei 27/2007 [corpo] art. 33 n.º 3 (vigor 2011-05-11). An operator under Portuguese jurisdiction holding exclusive rights to events in another Member State must give access to the signal to interested national operators for brief informative extracts. -/
def deveFacultarSinalNacional (operadorSobJurisdicaoPortuguesa detemExclusivos eventoEmOutroEstadoMembro : Bool) : Bool :=
  operadorSobJurisdicaoPortuguesa && detemExclusivos && eventoEmOutroEstadoMembro

/-- A broadcast extract and the facts of art. 33 n.º 4. -/
structure Extracto where
  duracaoSegundos : Nat
  limitadoAoEstritamenteIndispensavel : Bool
  programaRegularInformativoGeral : Bool
  horasAposFimDoEvento : Nat
  inclusaoPosteriorJustificada : Bool
  usaSinalDoTitular : Bool
  fonteIdentificada : Bool
  acordoDeUtilizacaoDiversa : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 33 n.º 4 (vigor 2011-05-11). Unless otherwise agreed, an extract lasts no more than strictly needed and at most 90 seconds, is in a regular general news programme, within 36 hours of the end of the event (or later if justified by the information purpose), and names the source when the holder's signal is used. -/
def extractoConforme (e : Extracto) : Bool :=
  e.acordoDeUtilizacaoDiversa ||
    (e.limitadoAoEstritamenteIndispensavel && decide (e.duracaoSegundos ≤ 90) &&
     e.programaRegularInformativoGeral &&
     (decide (e.horasAposFimDoEvento ≤ 36) || e.inclusaoPosteriorJustificada) &&
     (!e.usaSinalDoTitular || e.fonteIdentificada))

/-- Source: Lei 27/2007 [corpo] art. 33 n.º 5 (vigor 2011-05-11). On-demand services may use short extracts of events under exclusive rights only when included in programmes previously broadcast by the same operator on television, unless agreed otherwise. -/
def usoSobPedidoPermitido (acordo incluidoEmProgramaJaDifundidoPeloMesmoOperador extractoCurto : Bool) : Bool :=
  acordo || (extractoCurto && incluidoEmProgramaJaDifundidoPeloMesmoOperador)

/-- No extract of more than 90 seconds is conforming without an agreement, however indispensable. -/
theorem extracto_acima_de_90s (e : Extracto) (h : 90 < e.duracaoSegundos) (hn : e.acordoDeUtilizacaoDiversa = false) :
    extractoConforme e = false := by
  have : ¬ e.duracaoSegundos ≤ 90 := by omega
  simp [extractoConforme, hn, this]

/-- The 36-hour window is closed unless the later inclusion is justified. -/
theorem extracto_apos_36h (e : Extracto) (h : 36 < e.horasAposFimDoEvento) (hn : e.acordoDeUtilizacaoDiversa = false)
    (hj : e.inclusaoPosteriorJustificada = false) : extractoConforme e = false := by
  have : ¬ e.horasAposFimDoEvento ≤ 36 := by omega
  simp [extractoConforme, hn, hj, this]

/-! ## Art. 34-A — accessibility reports -/

/-- Source: Lei 27/2007 [corpo] art. 34-A n.º 6 (vigor 2021-02-17). The k-th report of the ERC on accessibility (k = 0, 1, ...) is due by 19 December 2022 and then every three years. -/
def dataRelatorioAcessibilidade (k : Nat) : Date := ⟨2022 + 3 * k, 12, 19⟩

/-- Source: Lei 27/2007 [corpo] art. 34-A n.º 6 (vigor 2021-02-17). The k-th report is on time when published on or before its due date. -/
def relatorioAcessibilidadeEmTempo (k : Nat) (publicacao : Date) : Bool :=
  decide (publicacao ≤ dataRelatorioAcessibilidade k)

theorem relatorios_acessibilidade_crescentes (k : Nat) :
    dataRelatorioAcessibilidade k < dataRelatorioAcessibilidade (k + 1) := by
  show Date.key _ < Date.key _
  simp only [dataRelatorioAcessibilidade, Date.key]
  omega

/-! ## Art. 36 — editorial statute -/

/-- Source: Lei 27/2007 [corpo] art. 36 n.os 2 and 3 (vigor 1900-01-01). The editorial statute (or an amendment) is drafted by the person responsible after hearing the editorial board, approved by the owner, and sent to the ERC within 60 days of the starting point (start of broadcasts; for amendments the starting point is an input). -/
def estatutoEntregueEmTempo (ouviuConselhoDeRedaccao aprovadoPelaProprietaria : Bool) (marco entrega : Date) : Bool :=
  ouviuConselhoDeRedaccao && aprovadoPelaProprietaria && decide (entrega.toDays ≤ marco.toDays + 60)

/-- Source: Lei 27/2007 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Each television programme service must adopt a binding editorial statute that includes the commitment to respect viewers' rights and journalistic ethics. -/
def estatutoAdoptado (adoptado compromissoComDireitosEEtica : Bool) : Bool := adoptado && compromissoComDireitosEEtica

/-! ## Art. 39 — hours of broadcasting -/

/-- Source: Lei 27/2007 [corpo] art. 39 n.os 1 and 2 (vigor 1900-01-01). A licensed service must broadcast programmes for at least six hours a day, not counting advertising, teleshopping, and still or merely repetitive images. -/
def cumpreHorasMinimas (emissaoTotalMin publicidadeETelevendaMin imagensFixasOuRepetitivasMin : Nat) : Bool :=
  decide (360 ≤ emissaoTotalMin - publicidadeETelevendaMin - imagensFixasOuRepetitivasMin)

/-! ## Art. 40 — advertising time -/

/-- Kinds of access of a television programme service. -/
inductive Acesso
  | condicionado
  | naoCondicionadoLivre
  | naoCondicionadoComAssinatura
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 1 (vigor 2021-02-17). The cap, in percent: 10 % for conditional access, 20 % for free or subscription unconditional access. -/
def limiteDePublicidadePct : Acesso → Nat
  | .condicionado => 10
  | .naoCondicionadoLivre => 20
  | .naoCondicionadoComAssinatura => 20

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 2 (vigor 2021-02-17). Time of a period (6-18 h or 18-24 h) that counts against the cap: advertising and teleshopping minus the excluded items (teleshopping blocks, own-programme messages, public-interest and charity announcements, sponsorship, product placement, neutral frames). -/
def tempoContado (publicidadeETelevendaMin excluidosMin : Nat) : Nat := publicidadeETelevendaMin - excluidosMin

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 1 (vigor 2021-02-17). Within one period, the counted time may not exceed the cap as a share of the broadcasting time of that period. -/
def periodoDentroDoLimite (a : Acesso) (emissaoDoPeriodoMin publicidadeETelevendaMin excluidosMin : Nat) : Bool :=
  decide (100 * tempoContado publicidadeETelevendaMin excluidosMin ≤ limiteDePublicidadePct a * emissaoDoPeriodoMin)

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 1 (vigor 2021-02-17). Both periods (6-18 h and 18-24 h) must respect the cap, each on its own. -/
def cumpreLimite40 (a : Acesso) (emissao1 pub1 excl1 emissao2 pub2 excl2 : Nat) : Bool :=
  periodoDentroDoLimite a emissao1 pub1 excl1 && periodoDentroDoLimite a emissao2 pub2 excl2

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 3 (vigor 2021-02-17). A teleshopping block lasts at least fifteen minutes without interruption. -/
def blocoDeTelevendaValido (duracaoSemInterrupcaoMin : Nat) : Bool := decide (15 ≤ duracaoSemInterrupcaoMin)

/-- Source: Lei 27/2007 [corpo] art. 40 n.º 4 (vigor 2021-02-17). Continuous or massive advertising or teleshopping at the expense of programming, equivalent to a commercial concession of the space to third parties, is forbidden. -/
def emissaoPublicitariaPermitida (continuaOuMassivaEmDetrimentoDaProgramacao : Bool) : Bool :=
  !continuaOuMassivaEmDetrimentoDaProgramacao

/-- Whatever respects the conditional-access cap respects the (double) cap of free access. -/
theorem condicionado_implica_livre (e p x : Nat) :
    periodoDentroDoLimite .condicionado e p x = true → periodoDentroDoLimite .naoCondicionadoLivre e p x = true := by
  simp only [periodoDentroDoLimite, limiteDePublicidadePct, decide_eq_true_eq]
  omega

/-- In a full 6-hour period (360 min) the cap is 36 minutes for conditional access and 72 for the others. -/
theorem teto_periodo_18_24 :
    (∀ n, periodoDentroDoLimite .condicionado 360 n 0 = true ↔ n ≤ 36) ∧
    (∀ n, periodoDentroDoLimite .naoCondicionadoLivre 360 n 0 = true ↔ n ≤ 72) := by
  constructor <;> intro n <;> simp [periodoDentroDoLimite, limiteDePublicidadePct, tempoContado] <;> omega

/-! ## Art. 43 — recordings -/

/-- Source: Lei 27/2007 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Broadcasts are recorded and kept for at least 90 days, or longer if another law or a court so determines (the argument is that longer period, if any). -/
def conservacaoMinimaDias (prazoMaisLongo : Option Nat) : Nat :=
  match prazoMaisLongo with
  | none => 90
  | some d => max 90 d

/-- Source: Lei 27/2007 [corpo] art. 43 n.º 2 (vigor 1900-01-01). On the ERC's request the recordings are sent; in a duly grounded urgent case, within at most 48 hours (the argument is the time, in hours, they took). -/
def envioUrgenteEmTempo (urgenciaFundamentada : Bool) (horasAteEnvio : Nat) : Bool :=
  !urgenciaFundamentada || decide (horasAteEnvio ≤ 48)

/-! ## Art. 44 — Portuguese language and programmes -/

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 4 (vigor 2014-07-10). Only the first five exhibitions of each work count (the list is the durations of the exhibitions, in chronological order). -/
def exibicoesContabilizaveis (duracoes : List Nat) : Nat := (duracoes.take 5).sum

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 2 (vigor 2014-07-10). The base for the 50 % quota: broadcasting time without advertising, teleshopping and teletext. -/
def baseQuota50 (emissaoTotalMin publicidadeMin televendaMin teletextoMin : Nat) : Nat :=
  emissaoTotalMin - publicidadeMin - televendaMin - teletextoMin

/-- Readings of the cap of art. 44 n.º 5. -/
inductive Leitura25
  | sobreQuota
  | sobreEmissao
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 5 (vigor 2014-07-10). Cap on what other Lusophone programmes may contribute, scaled by 400 (so that no division is needed): 25 % of the quota, or 25 % of the broadcasting time. -/
def tectoLusofono400 : Leitura25 → (quotaPct base : Nat) → Nat
  | .sobreQuota, q, b => q * b
  | .sobreEmissao, _, b => 100 * b

/-- Source: Lei 27/2007 [corpo] art. 44 n.os 2, 3 and 5 (vigor 2014-07-10). The quota of `quotaPct` % of `base` minutes is met by Portuguese programme time `p` plus other Lusophone programme time `l` counted up to the cap (everything times 400). -/
def cumpreQuotaLinguistica (leitura : Leitura25) (quotaPct base p l : Nat) : Bool :=
  decide (4 * quotaPct * base ≤ 400 * p + min (400 * l) (tectoLusofono400 leitura quotaPct base))

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 2 (vigor 2014-07-10). National-coverage services, except where their nature and theme oppose it, devote at least 50 % of the base to programmes originally in Portuguese. -/
def cumpre44n2 (leitura : Leitura25) (coberturaNacional naturezaOpoe : Bool) (base p l : Nat) : Bool :=
  !coberturaNacional || naturezaOpoe || cumpreQuotaLinguistica leitura 50 base p l

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 3 (vigor 2014-07-10). The same services devote at least 20 % of their broadcasting time to creative works originally produced in Portuguese. -/
def cumpre44n3 (leitura : Leitura25) (coberturaNacional naturezaOpoe : Bool) (emissaoTotalMin p l : Nat) : Bool :=
  !coberturaNacional || naturezaOpoe || cumpreQuotaLinguistica leitura 20 emissaoTotalMin p l

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 6 (vigor 2014-07-10). The quotas may not be met in periods of reduced audience. -/
def cumprimentoForaDeAudienciaReduzida (cumpridoSoEmAudienciaReduzida : Bool) : Bool := !cumpridoSoEmAudienciaReduzida

/-- Source: Lei 27/2007 [corpo] art. 44 n.º 1 (vigor 2014-07-10). Broadcasts are spoken or subtitled in Portuguese, except for the listed special programmes. -/
def lingua44Conforme (falada_ou_legendadaEmPortugues programaInformativoPontual ensinoDeIdiomas dirigidoAComunidadesMigrantes : Bool) : Bool :=
  falada_ou_legendadaEmPortugues || programaInformativoPontual || ensinoDeIdiomas || dirigidoAComunidadesMigrantes

/-- Under the reading "25 % of the broadcasting time", the 20 % quota can be met entirely by other Lusophone programmes (no Portuguese programme at all). -/
theorem leitura_sobreEmissao_nao_exige_portugal (b l : Nat) (h : b ≤ 5 * l) :
    cumpreQuotaLinguistica .sobreEmissao 20 b 0 l = true := by
  simp only [cumpreQuotaLinguistica, tectoLusofono400, decide_eq_true_eq]
  omega

/-- Under the reading "25 % of the quota", a 20 % quota can never be met without some Portuguese programme time. -/
theorem leitura_sobreQuota_exige_portugal (b l : Nat) (h : 0 < b) :
    cumpreQuotaLinguistica .sobreQuota 20 b 0 l = false := by
  simp only [cumpreQuotaLinguistica, tectoLusofono400, decide_eq_false_iff_not, Nat.not_le]
  omega

/-- The two readings give different answers on the same facts: 1000 minutes, 200 of them Lusophone, none Portuguese. -/
theorem leituras_25_diferem :
    cumpreQuotaLinguistica .sobreEmissao 20 1000 0 200 = true ∧
    cumpreQuotaLinguistica .sobreQuota 20 1000 0 200 = false := by decide

/-! ## Art. 45 — European production -/

/-- Source: Lei 27/2007 [corpo] art. 45 n.º 1 (vigor 2021-02-17). National-coverage operators must have a majority of European works in their programming, after deducting news, sport, contests, advertising, teleshopping and teletext (the argument `base` is the time after deduction). -/
def cumpre45n1 (coberturaNacional : Bool) (europeiasMin baseMin : Nat) : Bool :=
  !coberturaNacional || decide (baseMin < 2 * europeiasMin)

/-- Source: Lei 27/2007 [corpo] art. 45 n.º 2 (vigor 2021-02-17). On-demand catalogues have at least 30 % European works, prominently placed, and at least half of that percentage (15 %) independent European creative works originally in Portuguese produced less than five years ago (counted in titles). -/
def cumpre45n2 (totalTitulos europeus independentesPortuguesesRecentes : Nat) (posicaoProeminente : Bool) : Bool :=
  decide (30 * totalTitulos ≤ 100 * europeus) && decide (15 * totalTitulos ≤ 100 * independentesPortuguesesRecentes) &&
    posicaoProeminente

/-- Source: Lei 27/2007 [corpo] art. 45 n.º 5 (vigor 2021-02-17). The previous paragraphs do not apply to operators with a low turnover or low audiences. -/
def isentoDe45 (baixoVolumeDeNegocios baixasAudiencias : Bool) : Bool := baixoVolumeDeNegocios || baixasAudiencias

/-- Source: Lei 27/2007 [corpo] art. 45 n.º 7 (vigor 2021-02-17). The ERC publishes its report on the execution of the obligations by 19 December 2021 and every two years after; this is the due date of the k-th report. -/
def dataRelatorio45 (k : Nat) : Date := ⟨2021 + 2 * k, 12, 19⟩

/-! ## Art. 46 — independent production -/

/-- Source: Lei 27/2007 [corpo] art. 46 n.º 1 (vigor 2021-02-17). At least 10 % of the programming (base: without news, sport, contests, advertising, teleshopping and teletext) must be independent European creative works originally in Portuguese produced less than five years ago. -/
def cumpre46n1 (coberturaNacional : Bool) (baseMin obrasMin : Nat) : Bool :=
  !coberturaNacional || decide (10 * baseMin ≤ 100 * obrasMin)

/-- Source: Lei 27/2007 [corpo] art. 46 n.º 2 (vigor 2021-02-17). The services of n.º 1 (national coverage) that are classified as general-interest devote at least half the time of that percentage (5 % of the base) to independent European creative works originally in Portuguese produced less than five years ago. -/
def cumpre46n2 (coberturaNacional generalista : Bool) (baseMin obrasMin : Nat) : Bool :=
  !coberturaNacional || !generalista || decide (5 * baseMin ≤ 100 * obrasMin)

/-- Source: Lei 27/2007 [corpo] art. 46 n.º 3 (vigor 2021-02-17). Only the first five exhibitions of each work count (same rule as art. 44 n.º 4). -/
def exibicoesContabilizaveis46 (duracoes : List Nat) : Nat := (duracoes.take 5).sum

/-- Finding that depends on the reading. When n.º 2 names the same category of works as n.º 1 (as
the text of 2021 does) and both are measured on the same service, a service that meets n.º 1 meets
n.º 2: n.º 2 adds nothing. No defect if n.º 1 is measured on all the services of the operator. -/
theorem n2_implicado_por_n1_46 (c g : Bool) (b x : Nat) (h : cumpre46n1 c b x = true) :
    cumpre46n2 c g b x = true := by
  cases c <;> cases g <;> simp_all [cumpre46n1, cumpre46n2] <;> omega

/-! ## Art. 47 — assessment -/

/-- Source: Lei 27/2007 [corpo] art. 47 n.º 2 (vigor 2011-05-11). The reports of the annual assessment are made public by 30 June of the year after the one assessed. -/
def prazoRelatorioAvaliacao (anoAvaliado : Nat) : Date := ⟨anoAvaliado + 1, 6, 30⟩

/-- Source: Lei 27/2007 [corpo] art. 47 n.º 2 (vigor 2011-05-11). The report is on time when published on or before the deadline. -/
def relatorioAvaliacaoEmTempo (anoAvaliado : Nat) (publicacao : Date) : Bool :=
  decide (publicacao ≤ prazoRelatorioAvaliacao anoAvaliado)

/-! ## Art. 52 — public-service concession -/

/-- The services a public-service concession must include, and how they are provided. -/
inductive Servico52
  | generalistaA
  | generalistaB
  | regionais
  | exterior
  | programasE
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 52 n.os 2 and 4 (vigor 2014-07-10). Whether a type of access is allowed for a service: services a), b), c) and the programmes of e) must be free; others may use subscription unconditional access only if technology or finance require it. -/
def acessoAdmitido (s : Servico52) (a : Acesso) (razaoTecnologicaOuFinanceira : Bool) : Bool :=
  match s, a with
  | _, .condicionado => false
  | .exterior, .naoCondicionadoComAssinatura => razaoTecnologicaOuFinanceira
  | _, .naoCondicionadoComAssinatura => false
  | _, .naoCondicionadoLivre => true

/-- Source: Lei 27/2007 [corpo] art. 52 n.º 1 (vigor 2014-07-10). The concession is granted for periods of 16 years. -/
def duracaoConcessaoAnos : Nat := 16

/-- A concession as written in the contract. -/
structure Concessao where
  anos : Nat
  generalistaA : Bool
  generalistaB : Bool
  servicoAcores : Bool
  servicoMadeira : Bool
  servicosExterior : Nat
  programasE : Bool
  programasEEmServicoNacionalLivre : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 52 n.os 1 and 3 (vigor 2014-07-10). The concession lasts 16 years and necessarily includes two national general-interest services, one service for each of the Azores and Madeira, one or more services for Portuguese speakers abroad, and the programmes of e), which must be carried in some national free-access service (n.º 4). -/
def concessaoValida (c : Concessao) : Bool :=
  decide (c.anos = duracaoConcessaoAnos) && c.generalistaA && c.generalistaB && c.servicoAcores && c.servicoMadeira &&
    decide (1 ≤ c.servicosExterior) && c.programasE && c.programasEEmServicoNacionalLivre

/-- Source: Lei 27/2007 [corpo] art. 52 n.º 8 (vigor 2014-07-10). The contract is reviewed at the end of each four-year period (the argument is the number of years elapsed since the start). -/
def revisaoDevida (anosDecorridos : Nat) : Bool := decide (0 < anosDecorridos ∧ anosDecorridos % 4 = 0)

/-- Source: Lei 27/2007 [corpo] art. 52 n.º 9 (vigor 2014-07-10). The review considers the assessment of public-service compliance and includes a public consultation on objectives and criteria for the next four years. -/
def processoDeRevisaoValido (considerouAvaliacao consultaPublica : Bool) : Bool := considerouAvaliacao && consultaPublica

/-- For services a), b), c) and e), no access other than free is ever admitted, whatever the reasons. -/
theorem servicos_obrigatoriamente_livres (s : Servico52) (hs : s ≠ .exterior) (a : Acesso) (r : Bool) :
    acessoAdmitido s a r = true → a = .naoCondicionadoLivre := by
  cases s <;> cases a <;> simp_all [acessoAdmitido]

/-- A 16-year concession has four review points; the last coincides with the end of the concession. -/
theorem revisoes_na_concessao :
    ((List.range 17).filter (fun n => revisaoDevida n)) = [4, 8, 12, 16] := by decide

/-! ## Art. 57 — financing -/

/-- Source: Lei 27/2007 [corpo] art. 57 n.º 3 (vigor 1900-01-01). The part of the compensation received that exceeds the net cost of the public service (overcompensation), which the contract must make reimbursable. -/
def sobrecompensacao (recebido custoLiquido : Cents) : Cents := max 0 (recebido - custoLiquido)

/-- Source: Lei 27/2007 [corpo] art. 57 n.os 5 and 6 (vigor 1900-01-01). The financing charges are forecast over four years, identifying the total cost and the annual instalments (which must add up to the total). -/
def previsaoPlurianualValida (parcelasAnuais : List Cents) (total : Cents) : Bool :=
  decide (parcelasAnuais.length = 4) && decide (parcelasAnuais.sum = total)

/-! ## Art. 59-61 — right of antena -/

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 a) (vigor 2011-05-11). Annual antena time, in seconds, of a party represented in a parliament: ten minutes plus thirty seconds per elected member. -/
def antenaPartidoRepresentado (deputados : Nat) : Nat := 600 + 30 * deputados

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 b) (vigor 2011-05-11). Annual antena time, in seconds, of a party not represented that took part in the latest legislative elections: five minutes plus thirty seconds per whole 15 000 votes (0 if it did not take part: n.º 3 gives it no time). -/
def antenaPartidoNaoRepresentado (participouNasUltimasLegislativas : Bool) (votos : Nat) : Nat :=
  if participouNasUltimasLegislativas then 300 + 30 * (votos / 15000) else 0

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 c) (vigor 2011-05-11). Sixty minutes for the Government and sixty for the parties in the Assembly outside the Government, shared out by representativity (here: in proportion to the weights, rounding down). -/
def ratear (totalSegundos : Nat) (pesos : List Nat) : List Nat :=
  pesos.map (fun w => if pesos.sum = 0 then 0 else totalSegundos * w / pesos.sum)

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 c) (vigor 2011-05-11). Seconds for the Government and, separately, for the opposition parties in the Assembly. -/
def antenaGoverno : Nat := 3600

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 c) (vigor 2011-05-11). Seconds shared among the opposition parties represented in the Assembly. -/
def antenaOposicao : Nat := 3600

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 d) (vigor 2011-05-11). Seconds for trade unions (90 min), professional and economic organisations (90 min) and environment, consumer and human-rights associations (50 min), each shared by representativity. -/
inductive Entidade59
  | sindical
  | profissionalOuEconomica
  | ambienteConsumidorDireitosHumanos
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 d) (vigor 2011-05-11). The annual total of each category, in seconds. -/
def antenaCategoria : Entidade59 → Nat
  | .sindical => 5400
  | .profissionalOuEconomica => 5400
  | .ambienteConsumidorDireitosHumanos => 3000

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 3 e) (vigor 2011-05-11). Fifteen minutes (seconds) for other entities with a right of antena given by law. -/
def antenaOutrasEntidades : Nat := 900

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 4 (vigor 2011-05-11). In the Autonomous Regions, the right is exercised by the parties that stood in the regional elections, on the services made for that Region. -/
def exerceDireitoRegional (candidatouNasRegionais servicoDestinadoAARegiao : Bool) : Bool :=
  candidatouNasRegionais && servicoDestinadoAARegiao

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 5 (vigor 2011-05-11). A holder may not use the right more than once in 15 days, nor in a broadcast longer than ten or shorter than three minutes, unless its whole time is below that (then the minimum does not apply). Times in seconds. -/
def utilizacaoAdmitida (diasDesdeUltimaUtilizacao duracaoSegundos tempoTotalDoTitular : Nat) : Bool :=
  decide (15 ≤ diasDesdeUltimaUtilizacao) && decide (duracaoSegundos ≤ 600) &&
    (decide (180 ≤ duracaoSegundos) || decide (tempoTotalDoTitular < 180))

/-- Source: Lei 27/2007 [corpo] art. 59 n.º 2 (vigor 2011-05-11). The antena space is the holder's own programming and must say so at the start and end of each programme. -/
def mencaoDeAntenaCorrecta (mencionadoNoInicio mencionadoNoTermo : Bool) : Bool := mencionadoNoInicio && mencionadoNoTermo

/-- The last day of the month before `d`, clamped to the shorter month. -/
def umMesAntes (d : Date) : Date :=
  if d.m ≤ 1 then ⟨d.y - 1, 12, d.d⟩ else ⟨d.y, d.m - 1, min d.d (Date.daysInMonth d.y (d.m - 1))⟩

/-- Source: Lei 27/2007 [corpo] art. 60 n.º 1 (vigor 1900-01-01). The right of antena is suspended from one month before the start of the campaign of any election or referendum, up to the day before it. -/
def suspensoPorCampanha (dia inicioDeCampanha : Date) : Bool :=
  decide (umMesAntes inicioDeCampanha ≤ dia) && decide (dia < inicioDeCampanha)

/-- Source: Lei 27/2007 [corpo] art. 60 n.os 1 and 2 (vigor 1900-01-01). The right may be exercised only on a day that is not a Saturday, Sunday or national holiday and is not in a suspension period, and is not transferable. -/
def antenaPodeSerExercida (dia : Date) (feriadoNacional : Bool) (inicioDeCampanhas : List Date) (transmitido : Bool) : Bool :=
  decide (dia.weekday < 5) && !feriadoNacional && !(inicioDeCampanhas.any (suspensoPorCampanha dia)) && !transmitido

/-- Source: Lei 27/2007 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Antena is broadcast on the national-coverage service with the largest audience, immediately before or after the main national news, which is broadcast between 19:00 and 22:00 (minutes of the day: 1140 to 1320). -/
def lugarDeEmissaoValido (servicoNacionalDeMaiorAudiencia imediatamenteAntesOuAposJornal : Bool) (inicioJornalMin fimJornalMin : Nat) : Bool :=
  servicoNacionalDeMaiorAudiencia && imediatamenteAntesOuAposJornal && decide (1140 ≤ inicioJornalMin) && decide (fimJornalMin ≤ 1320)

/-- Source: Lei 27/2007 [corpo] art. 61 n.os 2 and 3 (vigor 1900-01-01). The slot is reserved at least 15 days before the broadcast, and the recording is made or the pre-recorded material delivered at least 40 hours before (24 hours for a programme ready for broadcast). Both arguments are hours before the broadcast. -/
def reservaEntregaEmTempo (programaPronto : Bool) (horasAntesDaReserva horasAntesDaEntrega : Nat) : Bool :=
  decide (15 * 24 ≤ horasAntesDaReserva) && decide ((if programaPronto then 24 else 40) ≤ horasAntesDaEntrega)

/-- A ready programme can be delivered later than a pre-recorded one, never earlier. -/
theorem pronto_entrega_mais_tarde (r h : Nat) :
    reservaEntregaEmTempo false r h = true → reservaEntregaEmTempo true r h = true := by
  simp only [reservaEntregaEmTempo, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, ↓reduceIte]
  omega

/-! ## Art. 66-69 — right of reply and rectification -/

/-- Hours in `n` days. -/
def dias (n : Nat) : Nat := 24 * n

/-- Source: Lei 27/2007 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Viewing of the material must be given within 24 hours of the request (hours since the request). -/
def visionamentoEmTempo (horasDesdeOPedido : Nat) : Bool := decide (horasDesdeOPedido ≤ 24)

/-- Source: Lei 27/2007 [corpo] art. 66 n.º 2 (vigor 1900-01-01). The request suspends the period for reply; it resumes 24 hours after the viewing was made available. As an interval of hours since the emission: from the request until the viewing plus 24 hours. -/
def suspensaoVisionamento (pedido facultadoEm : Nat) : Nat × Nat := (pedido, facultadoEm + 24)

/-- Source: Lei 27/2007 [corpo] art. 66 n.º 3 (vigor 1900-01-01). A recording of the broadcast may be obtained by paying the cost of the medium used. -/
def custoDoRegisto (custoDoSuporte : Cents) : Cents := custoDoSuporte

/-- Source: Lei 27/2007 [corpo] art. 67 n.os 1 and 2 (vigor 2011-05-11). The 20-day period from the emission, pushed out by each suspension interval that starts before the current expiry (intervals disjoint and sorted by start; hours since the emission). -/
def prazoFinal (suspensoes : List (Nat × Nat)) : Nat :=
  suspensoes.foldl (fun atual s => if s.1 < atual then atual + (s.2 - s.1) else atual) (dias 20)

/-- The facts of a reply or rectification that arts. 67 and 68 look at. -/
structure Resposta where
  titularRepresentanteOuHerdeiro : Bool
  entregaEmHoras : Nat
  assinaturaEIdentificacao : Bool
  comprovativoDeRecepcao : Bool
  invocaODireito : Bool
  palavras : Nat
  palavrasDoTextoOriginal : Nat
  relacaoDirectaEUtil : Bool
  desprimorosaOuComResponsabilidade : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 67 n.os 1 to 3 (vigor 2011-05-11). The reply is by the holder, legal representative or heirs, delivered within the period, signed and identified, with proof of receipt, expressly invoking the right. -/
def exercicioRegular (r : Resposta) (suspensoes : List (Nat × Nat)) : Bool :=
  r.titularRepresentanteOuHerdeiro && decide (r.entregaEmHoras ≤ prazoFinal suspensoes) && r.assinaturaEIdentificacao &&
    r.comprovativoDeRecepcao && r.invocaODireito

/-- Source: Lei 27/2007 [corpo] art. 67 n.º 4 (vigor 2011-05-11). The content is limited by a direct and useful relation with the references and may not exceed the number of words of the original text. -/
def conteudoDentroDoLimite (r : Resposta) : Bool := r.relacaoDirectaEUtil && decide (r.palavras ≤ r.palavrasDoTextoOriginal)

/-- Source: Lei 27/2007 [corpo] art. 67 n.º 5 (vigor 2011-05-11). The reply may not contain disproportionately offensive expressions or ones involving criminal or civil liability. -/
def conteudoSemExcessos (r : Resposta) : Bool := !r.desprimorosaOuComResponsabilidade

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 1 (vigor 2011-05-11). The operator may refuse the reply if it is late, from a person without standing, manifestly unfounded, or breaches n.os 4 or 5 of art. 67. -/
def podeRecusar (r : Resposta) (suspensoes : List (Nat × Nat)) (manifestamenteSemFundamento : Bool) : Bool :=
  !(decide (r.entregaEmHoras ≤ prazoFinal suspensoes)) || !r.titularRepresentanteOuHerdeiro || manifestamenteSemFundamento ||
    !conteudoDentroDoLimite r || !conteudoSemExcessos r

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 1 (vigor 2011-05-11). The refusal is communicated in writing, with reasons, within 24 hours of receipt (hours between receipt and the notice). -/
def recusaComunicadaEmTempo (porEscrito comFundamentacao : Bool) (horasAposRecepcao : Nat) : Bool :=
  porEscrito && comFundamentacao && decide (horasAposRecepcao ≤ 24)

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 2 (vigor 2011-05-11). When the only defect is a breach of n.os 4 or 5 of art. 67, the operator must invite the interested party to remove the passages within 48 hours; only if that is not done may it refuse the whole text. -/
def podeRecusarTodoOTexto (soViolaN4ouN5 : Bool) (convidouAEliminar eliminouEmTempo : Bool) : Bool :=
  !soViolaN4ouN5 || (convidouAEliminar && !eliminouEmTempo)

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 2 (vigor 2011-05-11). The interested party has 48 hours from the invitation to remove the passages. -/
def eliminacaoEmTempo (horasAposConvite : Nat) : Bool := decide (horasAposConvite ≤ 48)

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 3 (vigor 2011-05-11). The 10 days (in hours) to go to court run from the refusal or, if there was none, from the end of the legal period (24 hours after delivery), counted in hours since the emission. -/
def inicioDoPrazoDeRecurso (recusaEm : Option Nat) (entregaEm : Nat) : Nat :=
  match recusaEm with
  | some r => r
  | none => entregaEm + 24

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 3 (vigor 2011-05-11). The recourse is on time when made within 10 days of the starting point. -/
def recursoEmTempo (recusaEm : Option Nat) (entregaEm recursoEm : Nat) : Bool :=
  decide (recursoEm ≤ inicioDoPrazoDeRecurso recusaEm entregaEm + dias 10)

/-- Number of working days after `a` up to and including `b`, with `feriado` the holidays. -/
def diasUteisEntre (feriado : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => decide ((a.addDays (i + 1)).weekday < 5) && !feriado (a.addDays (i + 1)))).length

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 4 (vigor 2011-05-11). The operator is notified by post at once and has two working days to contest. -/
def contestacaoEmTempo (feriado : Date → Bool) (notificacao contestacao : Date) : Bool :=
  decide (notificacao ≤ contestacao) && decide (diasUteisEntre feriado notificacao contestacao ≤ 2)

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 4 (vigor 2011-05-11). The decision is given within the same period of two working days after the contestation. -/
def decisaoEmTempo (feriado : Date → Bool) (contestacao decisao : Date) : Bool :=
  decide (contestacao ≤ decisao) && decide (diasUteisEntre feriado contestacao decisao ≤ 2)

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 5 (vigor 2011-05-11). Only documentary evidence is admitted, all documents attached to the initial request and to the contestation. -/
def provaAdmitida (documental juntaComRequerimentoOuContestacao : Bool) : Bool := documental && juntaComRequerimentoOuContestacao

/-- Source: Lei 27/2007 [corpo] art. 68 n.º 6 (vigor 2011-05-11). After a successful claim, the operator broadcasts within the 24 hours of art. 69 n.º 1, stating that it is by court or ERC decision. -/
def emissaoPorDecisaoConforme (horasAteEmissao : Nat) (mencionaDecisao : Bool) : Bool :=
  decide (horasAteEmissao ≤ 24) && mencionaDecisao

/-- Source: Lei 27/2007 [corpo] art. 69 n.º 1 (vigor 2011-05-11). Transmission within 24 hours of delivery of the text, unless the operator refuses or invites correction under art. 68 n.os 1 and 2. -/
def transmissaoEmTempo (suspensaPorRecusaOuConvite : Bool) (horasAposEntrega : Nat) : Bool :=
  suspensaPorRecusaOuConvite || decide (horasAposEntrega ≤ 24)

/-- Source: Lei 27/2007 [corpo] art. 69 n.º 3 (vigor 2011-05-11). On television: as many times as the reference was broadcast; on demand: while the programme stays in the catalogue, or at least 7 days, whichever is longer (hours). -/
def vezesATransmitir (emissoesDaReferencia : Nat) : Nat := emissoesDaReferencia

/-- Source: Lei 27/2007 [corpo] art. 69 n.º 3 b) (vigor 2011-05-11). The hours an on-demand reply stays accessible. -/
def horasAcessiveisSobPedido (horasDoProgramaEmCatalogo : Nat) : Nat := max horasDoProgramaEmCatalogo (dias 7)

/-- Source: Lei 27/2007 [corpo] art. 69 n.º 2 (vigor 2011-05-11). The reply is transmitted free of charge, in the same programme or an equivalent slot (television), or associated in the catalogue with the programme concerned, with equal prominence and identified (on demand). -/
def transmissaoGratuita (gratuita noMesmoProgramaOuHoraEquivalente : Bool) (servicoSobPedido associadaNoCatalogoComMesmoDestaque : Bool) : Bool :=
  gratuita && (if servicoSobPedido then associadaNoCatalogoComMesmoDestaque else noMesmoProgramaOuHoraEquivalente)

/-- Source: Lei 27/2007 [corpo] art. 69 n.º 5 (vigor 2011-05-11). The transmission may not be preceded or followed by comments, except those needed to point out an inaccuracy or factual error. -/
def comentarioAdmitido (haComentario apontaInexactidaoOuErroDeFacto : Bool) : Bool :=
  !haComentario || apontaInexactidaoOuErroDeFacto

/-- A suspension never shortens the period. -/
theorem prazoFinal_ge (s : List (Nat × Nat)) : dias 20 ≤ prazoFinal s := by
  have h : ∀ (l : List (Nat × Nat)) (a : Nat),
      a ≤ l.foldl (fun atual s => if s.1 < atual then atual + (s.2 - s.1) else atual) a := by
    intro l
    induction l with
    | nil => intro a; simp
    | cons x xs ih =>
      intro a
      simp only [List.foldl]
      refine Nat.le_trans ?_ (ih _)
      split <;> omega
  exact h s (dias 20)

/-- A viewing made available as late as allowed (24 hours after the request) suspends the period for 48 hours. -/
theorem visionamento_suspende_no_maximo_48h (pedido g : Nat) (h : g ≤ pedido + 24) :
    (suspensaoVisionamento pedido g).2 - (suspensaoVisionamento pedido g).1 ≤ 48 := by
  simp only [suspensaoVisionamento]
  omega

/-- Worked example: a request on the 10th day, answered in the last hour, moves the end of the period from day 20 to day 22. -/
theorem exemplo_visionamento : prazoFinal [suspensaoVisionamento 240 264] = dias 22 := by decide

/-- Two working days: from a Friday, a Tuesday is in time and a Wednesday is not. -/
theorem exemplo_dias_uteis :
    contestacaoEmTempo (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 15⟩ = true ∧
    contestacaoEmTempo (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 16⟩ = false := by decide

/-- Without a refusal at all, the reply is out of time for broadcasting once 24 hours have passed. -/
theorem sem_recusa_depois_de_24h (h : Nat) (hh : 24 < h) : transmissaoEmTempo false h = false := by
  simp only [transmissaoEmTempo, Bool.false_or, decide_eq_false_iff_not]
  omega

/-- When the only defect is in n.os 4 or 5, the operator cannot refuse the whole text without first inviting the correction. -/
theorem sem_convite_nao_recusa_tudo (eliminou : Bool) : podeRecusarTodoOTexto true false eliminou = false := by
  simp [podeRecusarTodoOTexto]

/-! ## Art. 71, 72, 74, 75 — crimes and coimas -/

/-- A penalty frame in some unit chosen by the caller (months, days). -/
structure Moldura where
  minimo : Nat
  maximo : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 71 n.º 2 (vigor 2011-05-11). Crimes committed through television or on-demand services that the law does not already aggravate for the medium: the limits are raised by one third. The result is in thirds of the original unit (no rounding is chosen). -/
def molduraAgravada71 (m : Moldura) : Moldura := ⟨4 * m.minimo, 4 * m.maximo⟩

/-- Source: Lei 27/2007 [corpo] art. 71 n.º 3 (vigor 2011-05-11). The director who, being able to, does not oppose the crime answers with the penalties of the corresponding legal types reduced by one third. The result is in thirds of the original unit. -/
def molduraDirector71 (m : Moldura) : Moldura := ⟨2 * m.minimo, 2 * m.maximo⟩

/-- Source: Lei 27/2007 [corpo] art. 71 n.º 3 (vigor 2011-05-11). The director is liable only when he does not oppose, being able to. -/
def directorResponde (opoeSePodendo : Bool) : Bool := !opoeSePodendo

/-- Source: Lei 27/2007 [corpo] art. 71 n.º 4 (vigor 2011-05-11). Only the speaker answers for correctly reproduced statements or opinions by identified persons, unless they incite hatred or a crime and their transmission is not justified by journalistic criteria. -/
def soOAutorResponde (declaracaoOuOpiniaoDePessoaIdentificada incitamento transmissaoJustificadaPorCriteriosJornalisticos : Bool) : Bool :=
  declaracaoOuOpiniaoDePessoaIdentificada && !(incitamento && !transmissaoJustificadaPorCriteriosJornalisticos)

/-- Source: Lei 27/2007 [corpo] art. 71 n.º 6 (vigor 2011-05-11). Technicians are not liable for broadcasts they contributed to if they could not be expected to realise the criminal nature of the act. -/
def tecnicoResponsavel (eraExigivelConsciencia : Bool) : Bool := eraExigivelConsciencia

/-- Source: Lei 27/2007 [corpo] art. 72 n.º 1 (vigor 1900-01-01). Carrying on television activity without legal authorisation is punished by imprisonment of up to 3 years (36 months) or a fine of up to 320 days; the maxima are given. -/
def penaAtividadeIlegal72 (habilitado : Bool) : Option (Nat × Nat) :=
  if habilitado then none else some (36, 320)

/-- Source: Lei 27/2007 [corpo] art. 72 n.º 3 (vigor 1900-01-01). Also covered: activity by an entity other than the one licensed or authorised, and failure to comply with a revocation decision or a ban on retransmission. -/
def exerceSemHabilitacao (habilitado entidadeDiversaDaLicenciada incumprimentoDeRevogacaoOuInterdicao : Bool) : Bool :=
  !habilitado || entidadeDiversaDaLicenciada || incumprimentoDeRevogacaoOuInterdicao

/-- Source: Lei 27/2007 [corpo] art. 72 n.º 2 (vigor 1900-01-01). The goods used in the unauthorised activity are forfeited to the State, without prejudice to the rights of third parties in good faith. -/
def bemPerdidoAFavorDoEstado (usadoNaActividadeSemHabilitacao terceiroDeBoaFe : Bool) : Bool :=
  usadoNaActividadeSemHabilitacao && !terceiroDeBoaFe

/-- Readings of art. 74 n.os 2 and 3. -/
inductive Leitura74
  | reducoesSobrePenasDoN1
  | soCoimas
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 74 n.os 1 to 3 (vigor 2011-05-11). Upper limits in sixths of a unit: prison up to 2 years (24 months), multa up to 240 days; for local services the limits are cut to one third, for negligence to half (both cumulate). The pair is (months, days) times 6. -/
def maximos74 (l : Leitura74) (cobLocal negligencia : Bool) : Nat × Nat :=
  let fator :=
    match l with
    | .soCoimas => 6
    | .reducoesSobrePenasDoN1 =>
      match cobLocal, negligencia with
      | false, false => 6
      | true, false => 2
      | false, true => 3
      | true, true => 1
  (24 * fator, 240 * fator)

/-- Source: Lei 27/2007 [corpo] art. 74 n.º 1 (vigor 2011-05-11). The conduct: impeding or disturbing television activity, or seizing or damaging the material it needs, outside the cases the law allows and intending to attack the freedom of programming and information; subsidiary to a graver penalty. -/
def crimeDeAtentado74 (impedeOuPerturba apreendeOuDanifica foraDosCasosLegais intuito : Bool) : Bool :=
  (impedeOuPerturba || apreendeOuDanifica) && foraDosCasosLegais && intuito

/-- Source: Lei 27/2007 [corpo] art. 75 n.º 1 (vigor 2021-02-17). Frame of the light contra-ordenações, in cents: 7 500 to 37 500 euros. -/
def coimaLeve : Moldura := ⟨7500 * 100, 37500 * 100⟩

/-- Source: Lei 27/2007 [corpo] art. 75 n.os 2 and 3 (vigor 2021-02-17). Local-coverage services: both limits cut to one third; negligence: both limits halved (the two cumulate). -/
def coimaAplicavel (cobLocal negligencia : Bool) : Moldura :=
  let a := if cobLocal then ⟨coimaLeve.minimo / 3, coimaLeve.maximo / 3⟩ else coimaLeve
  if negligencia then ⟨a.minimo / 2, a.maximo / 2⟩ else a

/-- Source: Lei 27/2007 [corpo] art. 75 n.º 1 (vigor 2021-02-17). The coima applies to the listed breaches (a), the breach of the first part of art. 60 n.º 1 (b) and the omission of the mention of the second part of art. 68 n.º 6 (c). -/
def punivelComCoimaLeve (violaDispositivoDaAlineaA violaPrimeiraParteDoN1DoArt60 omiteMencaoDoArt68n6 : Bool) : Bool :=
  violaDispositivoDaAlineaA || violaPrimeiraParteDoN1DoArt60 || omiteMencaoDoArt68n6

/-- Local and negligent: the limits become one sixth of the ordinary ones, with no rounding lost. -/
theorem coima_local_negligente : coimaAplicavel true true = ⟨125000, 625000⟩ := by decide

/-- The reductions are exact in cents, in every combination. -/
theorem coimas_exatas (l n : Bool) :
    (coimaAplicavel l n).minimo * (if l then 3 else 1) * (if n then 2 else 1) = coimaLeve.minimo ∧
    (coimaAplicavel l n).maximo * (if l then 3 else 1) * (if n then 2 else 1) = coimaLeve.maximo := by
  cases l <;> cases n <;> decide

/-- The director's frame lies strictly below the ordinary one, which lies below the aggravated one (when non-zero). -/
theorem director_abaixo_do_tipo_abaixo_do_agravado (m : Moldura) (h : 0 < m.maximo) :
    (molduraDirector71 m).maximo < 3 * m.maximo ∧ 3 * m.maximo < (molduraAgravada71 m).maximo := by
  simp only [molduraDirector71, molduraAgravada71]
  omega

/-- Finding that depends on the reading: if art. 74 n.ºs 2 and 3 touch only coimas, they reduce
nothing, and a negligent act in a local service has the same upper limit as an intentional one in a
national service. No defect if they apply to the penalties of n.º 1. -/
theorem literal_sem_efeito_util_74 (cobLocal negligencia : Bool) :
    maximos74 .soCoimas cobLocal negligencia = maximos74 .soCoimas false false := by
  simp [maximos74]

/-- Under the reading that applies the reductions to n.º 1, they are real: local and negligent services are capped at one sixth of the ordinary limits. -/
theorem leitura_reducoes_efectivas : maximos74 .reducoesSobrePenasDoN1 true true = (24, 240) := by decide

end Law.Acts.Lei_27_2007.P002
