import Law.Common
import Law.Prazos.Counting

/-!
# DL 91/2018 (Regime Jurídico dos Serviços de Pagamento e da Moeda Eletrónica, annex), batch 002

Unqualified article numbers are those of the Regime Jurídico in the annex (ctx `anexo`).

## Articles formalized
* Arts. 43 (notice of cross-border activity: completeness, one-month transmission, notice of the start of activity),
  44 (three-month decision, refusal or cancellation on money-laundering concerns), 45 (host-state activity: eligibility,
  one-month assessment, start of activity).
* Arts. 49, 51, 55, 57 (minimum capital, own funds and the plus or minus 20 % band), 58 (safeguarding of funds:
  five business days, safe and low-risk assets).
* Art. 73 (five-year retention), 81 and 102 (low-value instruments), 93 and 94 (change and termination of the
  framework contract), 111, 112, 115 (payer liability), 117 and 118 (refunds of payee-initiated operations),
  119, 123, 124 (receipt of orders and execution times), 139 (redeemability of e-money), 142 and 144 (complaints and ADR).

## Modelling choices and readings
* Money is integer cents; `Law.Date` is used for dates. "Um mês", "dois meses", "três meses", "13 meses", "18 meses",
  "cinco anos" are counted in calendar months: the same day of the later month, or its last day when that month is shorter
  (`addMonths`). Weeks and days are calendar days. Business days are inputs (`Nat` counts, or a calendar `du`).
* Facts the text leaves to judgment ("sem atraso injustificado", "razões alheias à sua vontade", "negligência grosseira",
  "custos adequados") are `Bool` inputs. References to other articles (art. 19, 31, 32, 33, 110, 114, 91) are `Bool` inputs
  saying whether the referred requirement is met; their content is not reproduced.
* Art. 49: each of a), b) and c) is a floor that applies when its condition holds; the minimum is the largest floor that
  applies. "Exclusivamente" in a) is read literally (no other service of art. 4).
* Art. 57 n.º 4: the plus or minus 20 % band is taken around the n.º 2 amount only (2 % of average e-money), as the text
  says, and not around the n.º 3 amount. Amounts are compared by cross-multiplication, without rounding.
* Art. 81 and 102 n.º 1: the four limits are alternatives ("ou"); the 250 € limit applies to prepaid instruments only.
* Art. 115: `Leitura115` records the two ways of ordering n.º 3 against n.os 5, 7 and 8 for a payer who breached the
  duties of art. 110 deliberately without fraud. The function returns the most the payer can bear under art. 115; it
  returns 0 when art. 115 puts nothing on the payer (the refund of art. 114 then applies).
* Art. 139 n.º 3: a) "antes do termo fixado para o contrato" needs a fixed term; a contract without term has none.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
  The two months of «pré-aviso» of art. 94 n.º 4 are read as a period that runs from the notice.

## What the theorems show
* Art. 43 n.º 2 and art. 44 n.º 1: the one-month transmission date never falls after the three-month decision date
  (`art43_art44_prazos_ordenados`).
* Art. 49: with "exclusivamente" read as no other service of art. 4, a payment institution that
  provides remittance (f) and account information (h) and nothing else falls under none of a), b),
  c) (`art49_f_com_h_sem_piso_exclusivamente_literal`); with any of a) to e) the floor is 125 000
  € (`art49_a_a_e_125000`).
* Art. 51 n.º 1: an institution providing only g) and/or h) has no own-funds requirement although g) has a capital floor
  (`art51_g_ou_h_isento`).
* Art. 57: the n.º 4 band is a percentage of the e-money part only, so with no e-money in circulation it leaves no room
  to adjust anything (`art57_banda_so_na_parte_n2`).
* Art. 81 and 102: the 250 € limit is only for prepaid instruments (`baixoValor_250_so_prepago`).
* Art. 93 and 94: a change favourable to the user is immediate; an unfavourable change not agreed in the contract
  needs two months (`art93_desfavoravel_sem_acordo`); termination is free from the sixth month on for non-consumers
  (`art94_n3_cobranca_so_antes_6_meses`).
* Art. 115: ordering of n.º 3 against n.º 5 changes the outcome for a deliberate breach without fraud when strong
  authentication was not required (`art115_leituras_diferem`); outside fraud and deliberate breach the payer never bears
  more than the available balance (`art115_limite_saldo`).
* Art. 119, 124: with a Monday to Friday calendar an order received on a Friday evening after cut-off is credited by the
  end of Tuesday (`art124_exemplo_sexta_apos_limite`).
* Art. 139: with a contract without term no redemption fee is ever allowed (`art139_sem_termo_sem_comissao`).
* Art. 142: nothing allows more than 35 business days (`art142_maximo_35`).

## Findings
* Art. 49 (`art49_f_com_h_sem_piso_exclusivamente_literal`): depends on the reading. Alínea a)
  sets the minimum share capital of 20 000 € «Caso a instituição de pagamento preste
  exclusivamente o serviço de pagamento indicado na alínea f) do artigo 4.º». If "exclusivamente"
  is measured against every service of art. 4, an institution that provides f) and h) (account
  information) is not under a), nor under b) or c), and art. 49 gives it no minimum share capital:
  adding h) removes the 20 000 €. If it is measured only against the services that art. 49 grades,
  a) to g), h) does not count, a) applies and there is no gap. In neither reading may the
  institution have whatever capital it likes: art. 50 n.º 1 sets a floor for its own funds, and
  art. 51 n.º 1 exempts from the annex methods only those that provide «exclusivamente os serviços
  a que se referem as alíneas g) ou h) do artigo 4.º, ou ambos».

## Left out
* The three methods of the annex (own-funds calculation), arts. 7 and 52 as such, the content of arts. 19, 31, 32, 33.
* Pure duties of information or organisation: art. 43 n.os 3, 4 and 6, art. 44 n.º 3, art. 45 n.os 3, 5 and 6, art. 51 n.º 4,
  art. 58 n.os 1, 2, 7 and 8, art. 73 n.os 1, 4 and 5, art. 94 n.º 5 beyond the right itself, art. 117 n.º 3, art. 142
  n.os 1 and 7, art. 144 n.os 3, 5 and 6.
-/

namespace Law.Acts.DL_91_2018.P002

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- `t` plus `k` calendar months: same day, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Adding more months never gives an earlier date (for dates with a month in 1..12). -/
theorem addMonths_mono (t : Date) (j k : Nat) (h : j < k) : addMonths t j < addMonths t k := by
  have h1 := daysInMonth_le_31 ((t.y * 12 + (t.m - 1) + j) / 12) ((t.y * 12 + (t.m - 1) + j) % 12 + 1)
  have h2 := daysInMonth_le_31 ((t.y * 12 + (t.m - 1) + k) / 12) ((t.y * 12 + (t.m - 1) + k) % 12 + 1)
  show Date.key _ < Date.key _
  simp only [addMonths, Date.key]
  omega

/-- Optional amount is at most `v`; an absent amount does not satisfy the limit. -/
def leOpt (o : Option Cents) (v : Cents) : Bool :=
  match o with
  | some x => decide (x ≤ v)
  | none => false

/-! ## Art. 43 -/

/-- Facts about a notice under art. 43 n.º 1. Each `*Indicado` field says that the element is in the notice. -/
structure Notif43 where
  estadoMembro : Bool
  nomeEnderecoCodigo : Bool
  tipoServicos : Bool
  usaSucursal : Bool
  usaAgente : Bool
  usaDistribuidor : Bool
  subcontrata : Bool
  /-- the branch, agent or distributor are not natural persons -/
  intermediarioNaoSingular : Bool
  infoSucursal : Bool
  infoAgente : Bool
  infoDistribuidor : Bool
  estruturaEEndereco : Bool
  nomesResponsaveis : Bool
  idoneidadeResponsaveisSucursal : Bool
  cumprimentoArt33 : Bool

/-- Source: DL 91/2018 [anexo] art. 43 n.º 1 (vigor 1900-01-01). The notice is complete when each element required
by the chosen way of operating is present (a, b, i always; c, d, e, h, j only if branch, agent, distributor,
sub-contracting is used; f and g only when the intermediary is not a natural person). -/
def art43_n1_completa (n : Notif43) : Bool :=
  n.estadoMembro && n.nomeEnderecoCodigo && n.tipoServicos
  && (!n.usaSucursal || n.infoSucursal)
  && (!n.usaAgente || n.infoAgente)
  && (!n.usaDistribuidor || n.infoDistribuidor)
  && (!(n.intermediarioNaoSingular && (n.usaSucursal || n.usaAgente || n.usaDistribuidor))
      || (n.estruturaEEndereco && n.nomesResponsaveis))
  && (!n.usaSucursal || n.idoneidadeResponsaveisSucursal)
  && (!n.subcontrata || n.cumprimentoArt33)

/-- Source: DL 91/2018 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Last day for Banco de Portugal to pass the information
to the host authority: one month after receipt of all the information of n.º 1. -/
def art43_n2_prazoTransmissao (rececaoCompleta : Date) : Date := addMonths rececaoCompleta 1

/-- Source: DL 91/2018 [anexo] art. 43 n.º 2 (vigor 1900-01-01). The transmission is on time. -/
def art43_n2_transmissaoTempestiva (rececaoCompleta transmissao : Date) : Prop :=
  transmissao ≤ art43_n2_prazoTransmissao rececaoCompleta

/-! ## Art. 44 -/

/-- Source: DL 91/2018 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Last day for the decision on registering the branch,
agent or e-money distributor: three months after receipt of the information of art. 43 n.º 1. -/
def art44_n1_prazoDecisao (rececao : Date) : Date := addMonths rececao 3

/-- Possible reactions of Banco de Portugal under art. 44 n.º 2. -/
structure Reacao44 where
  recusarRegisto : Bool
  cancelarRegisto : Bool

/-- Source: DL 91/2018 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Banco de Portugal may refuse the registration (if not yet
made) or cancel it (if made) only when the host authority communicated reasonable concerns on money laundering or
terrorist financing. -/
def art44_n2_reacoesPermitidas (preocupacaoBCFT jaRegistado : Bool) : Reacao44 :=
  ⟨preocupacaoBCFT && !jaRegistado, preocupacaoBCFT && jaRegistado⟩

theorem art43_art44_prazos_ordenados (r : Date) :
    art43_n2_prazoTransmissao r < art44_n1_prazoDecisao r :=
  addMonths_mono r 1 3 (by omega)

/-! ## Art. 45 -/

/-- Source: DL 91/2018 [anexo] art. 45 n.º 1 (vigor 1900-01-01). An institution authorised in another member state may
provide services in Portugal if it does not benefit from the derogation (art. 32 of Directive 2015/2366, art. 9 of
Directive 2009/110/CE) and the services are covered by its authorisation. -/
def art45_n1_podePrestarEmPortugal (beneficiaDerrogacao servicosAbrangidosPelaAutorizacao : Bool) : Bool :=
  !beneficiaDerrogacao && servicosAbrangidosPelaAutorizacao

/-- Source: DL 91/2018 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Last day for Banco de Portugal to assess the information
received from the home authority and answer it: one month after receipt. -/
def art45_n2_prazoAvaliacao (rececao : Date) : Date := addMonths rececao 1

/-- Source: DL 91/2018 [anexo] art. 45 n.º 4 (vigor 1900-01-01). The institution may start in Portugal as soon as the home
authority has told it that the branch, agent or distributor is registered (no act of Banco de Portugal is required). -/
def art45_n4_podeIniciar (origemComunicouRegisto : Bool) : Bool := origemComunicouRegisto

/-! ## Arts. 49, 51 -/

/-- The payment services of art. 4, a) to h). -/
structure Servicos where
  sA : Bool
  sB : Bool
  sC : Bool
  sD : Bool
  sE : Bool
  sF : Bool
  sG : Bool
  sH : Bool
  deriving DecidableEq, Repr

/-- Some service of alíneas a) to e) of art. 4. -/
def Servicos.algumAteE (s : Servicos) : Bool := s.sA || s.sB || s.sC || s.sD || s.sE

/-- Source: DL 91/2018 [anexo] art. 49 (vigor 1900-01-01). Minimum share capital of a payment institution, in cents: the
largest of the floors that apply: 20 000 € if it provides only service f); 50 000 € if it provides g); 125 000 € if it
provides any of a) to e). -/
def art49_capitalMinimo (s : Servicos) : Cents :=
  let soF := s.sF && !(s.algumAteE || s.sG || s.sH)
  max (max (if soF then 2000000 else 0) (if s.sG then 5000000 else 0)) (if s.algumAteE then 12500000 else 0)

theorem art49_a_a_e_125000 (s : Servicos) (h : s.algumAteE = true) : art49_capitalMinimo s = 12500000 := by
  rcases s with ⟨a, b, c, d, e, f, g, h'⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases h' <;>
    simp_all [art49_capitalMinimo, Servicos.algumAteE] <;> rfl

/-- Remittance (f) and account information (h) and nothing else. -/
def servicosFeH : Servicos := ⟨false, false, false, false, false, true, false, true⟩

/-- With "exclusivamente" read as no other service of art. 4, no floor of art. 49 applies to an
institution providing f) and h) only. If h) does not count for that purpose, the floor is 20 000
€. -/
theorem art49_f_com_h_sem_piso_exclusivamente_literal :
    art49_capitalMinimo servicosFeH = 0 := by decide

theorem art49_so_f : art49_capitalMinimo ⟨false, false, false, false, false, true, false, false⟩ = 2000000 := by decide

theorem art49_g_com_f : art49_capitalMinimo ⟨false, false, false, false, false, true, true, false⟩ = 5000000 := by decide

/-- Source: DL 91/2018 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Own funds must always reach the amount of one of the
three methods, except for institutions providing exclusively service g), h) or both. -/
def art51_n1_exigeFundosProprios (s : Servicos) : Bool :=
  let soGouH := !(s.algumAteE || s.sF) && (s.sG || s.sH)
  !soGouH

theorem art51_g_ou_h_isento (s : Servicos) (h1 : s.algumAteE = false) (h2 : s.sF = false)
    (h3 : s.sG = true ∨ s.sH = true) : art51_n1_exigeFundosProprios s = false := by
  rcases s with ⟨a, b, c, d, e, f, g, h⟩
  cases g <;> cases h <;> simp_all [art51_n1_exigeFundosProprios, Servicos.algumAteE]

/-- Source: DL 91/2018 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Own funds comply when they reach the method amount
(or the amount adjusted under n.º 3), if the institution is subject to the requirement. -/
def art51_n1_cumpre (s : Servicos) (fundos montante : Cents) : Prop :=
  art51_n1_exigeFundosProprios s = true → montante ≤ fundos

/-- Source: DL 91/2018 [anexo] art. 51 n.º 3 (vigor 1900-01-01). An amount `adotado` is within what Banco de Portugal may
require (higher, `exigir`) or allow (lower) around the method amount: at most 20 % apart in that direction. -/
def art51_n3_ajusteAdmissivel (metodo adotado : Cents) (exigir : Bool) : Prop :=
  if exigir then metodo ≤ adotado ∧ 100 * adotado ≤ 120 * metodo
  else adotado ≤ metodo ∧ 80 * metodo ≤ 100 * adotado

/-! ## Arts. 55, 57 -/

/-- Source: DL 91/2018 [anexo] art. 55 (vigor 1900-01-01). E-money institution capital: at authorisation and at all times
at least 350 000 €. -/
def art55_capitalMinimo : Cents := 35000000

/-- Source: DL 91/2018 [anexo] art. 55 (vigor 1900-01-01). The capital meets the minimum. -/
def art55_cumpre (capital : Cents) : Prop := art55_capitalMinimo ≤ capital

/-- Source: DL 91/2018 [anexo] art. 57 n.os 1 to 3 (vigor 1900-01-01). Own funds of an e-money institution reach 2 % of the
average e-money in circulation plus the method amount for payment services not tied to issuing e-money
(`100 * fundos ≥ 2 * media + 100 * metodo`, no rounding). -/
def art57_n1_cumpre (fundos mediaMoedaCirculacao metodoServicos : Cents) : Prop :=
  2 * mediaMoedaCirculacao + 100 * metodoServicos ≤ 100 * fundos

/-- Source: DL 91/2018 [anexo] art. 57 n.º 4 (vigor 1900-01-01). The n.º 2 requirement may be set (higher, `exigir`, or lower)
at most 20 % away from 2 % of the average e-money in circulation; the n.º 3 part is not affected. -/
def art57_n4_ajusteAdmissivel (mediaMoedaCirculacao requisito : Cents) (exigir : Bool) : Prop :=
  if exigir then 2 * mediaMoedaCirculacao ≤ 100 * requisito ∧ 10000 * requisito ≤ 120 * (2 * mediaMoedaCirculacao)
  else 100 * requisito ≤ 2 * mediaMoedaCirculacao ∧ 80 * (2 * mediaMoedaCirculacao) ≤ 10000 * requisito

/-- With no e-money in circulation the n.º 4 band collapses to zero: no adjustment of the n.º 3 part is possible here. -/
theorem art57_banda_so_na_parte_n2 (req : Int) (b : Bool) :
    art57_n4_ajusteAdmissivel 0 req b → req = 0 := by
  intro h
  unfold art57_n4_ajusteAdmissivel at h
  dsimp only [Cents] at h
  split at h
  · obtain ⟨h1, h2⟩ := h
    omega
  · obtain ⟨h1, h2⟩ := h
    omega

/-! ## Art. 58 -/

/-- Source: DL 91/2018 [anexo] art. 58 n.º 3 (vigor 1900-01-01). Funds received through a payment instrument need not be
protected until credited to the institution; in any case they must be protected within five business days of the
issue of the e-money. Breach: not protected although credited, or more than five business days after issue. -/
def art58_n3_infracao (protegido creditado : Bool) (diasUteisDesdeEmissao : Nat) : Bool :=
  !protegido && (creditado || 5 < diasUteisDesdeEmissao)

/-- Source: DL 91/2018 [anexo] art. 58 n.os 4 to 6 (vigor 1900-01-01). A "secure and low-risk asset": in a category of table 1
of art. 336 of Regulation 575/2013 with specific-risk requirement up to 1,6 % (`riscoEspecificoMilli ≤ 1600`) and
not an item of point 15; or units of a UCITS investing only in such assets; unless Banco de Portugal, in exceptional
and justified circumstances, finds that it does not meet the requirements. -/
def art58_ativoSeguro (categoriaQuadro1 pontoQuinze : Bool) (riscoEspecificoMilli : Rate)
    (oicvmSoEmAtivosSeguros decididoPeloBdPNaoSeguro : Bool) : Bool :=
  ((categoriaQuadro1 && !pontoQuinze && decide (riscoEspecificoMilli ≤ 1600)) || oicvmSoEmAtivosSeguros)
  && !decididoPeloBdPNaoSeguro

/-! ## Art. 73 -/

/-- Source: DL 91/2018 [anexo] art. 73 n.os 2 and 3 (vigor 1900-01-01). Records and recordings of electronic communications
must be kept at least five years (60 months) from the date they are made. -/
def art73_n2_fimConservacaoMinima (criacao : Date) : Date := addMonths criacao 60

/-- Source: DL 91/2018 [anexo] art. 73 n.º 2 (vigor 1900-01-01). The record is kept at least five years on a medium that
prevents alteration and allows later consultation and exact reproduction. -/
def art73_n2_conforme (criacao conservadoAte : Date) (suporteInalteravel consultaEReproducao : Bool) : Prop :=
  art73_n2_fimConservacaoMinima criacao ≤ conservadoAte ∧ suporteInalteravel = true ∧ consultaEReproducao = true

/-! ## Arts. 81, 102 -/

/-- A payment instrument and its limits (`none` when the contract sets no limit). -/
structure Instrumento where
  /-- amount of each individual operation, if the instrument only concerns individual operations -/
  opMax : Option Cents
  /-- spending limit -/
  limiteDespesas : Option Cents
  /-- funds that may be stored -/
  fundosMax : Option Cents
  prepago : Bool

/-- Source: DL 91/2018 [anexo] art. 81 (vigor 1900-01-01). Low-value instrument: individual operations up to 30 €, or a
spending limit of 150 €, or stored funds up to 150 €, or, if prepaid, stored funds up to 250 €. -/
def baixoValor (i : Instrumento) : Bool :=
  leOpt i.opMax 3000 || leOpt i.limiteDespesas 15000 || leOpt i.fundosMax 15000
  || (i.prepago && leOpt i.fundosMax 25000)

theorem baixoValor_250_so_prepago (f : Int) (hf : 15000 < f) (hf2 : f ≤ 25000) :
    baixoValor ⟨none, none, some f, true⟩ = true ∧ baixoValor ⟨none, none, some f, false⟩ = false := by
  have h1 : ¬ f ≤ 15000 := by omega
  simp [baixoValor, leOpt, h1, hf2]

/-- Source: DL 91/2018 [anexo] art. 81 alíneas a) to c) (vigor 1900-01-01). For a low-value instrument: a) reduced
pre-contract information is all that is owed (automatic); b) the contract may dispense the proposal of changes under
art. 93 n.º 1; c) the contract may reduce post-execution information to a reference, and may dispense it altogether if
the instrument is anonymous or the provider is technically unable (the payer must still be able to check the stored
funds). Fields are the obligations that remain. -/
structure Efeitos81 where
  informacaoReduzida : Bool
  dispensaPropostaAlteracao : Bool
  apenasReferenciaPosExecucao : Bool
  dispensaInformacaoPosExecucao : Bool

def art81_efeitos (i : Instrumento) (acordo anonimoOuInviavel : Bool) : Efeitos81 :=
  let bv := baixoValor i
  ⟨bv, bv && acordo, bv && acordo, bv && acordo && anonimoOuInviavel⟩

/-- Alíneas of art. 102 n.º 1. -/
inductive Alinea102 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 102 n.º 1 (vigor 1900-01-01). The provider and the user may agree on a derogation only
for a low-value instrument; a) needs an instrument that cannot be blocked nor its later use prevented; b) an anonymous
instrument or one that cannot prove authorisation; c) a refusal that follows from context (n.os 2 to 4 of art. 120);
d) and e) have no further condition. -/
def art102_n1_derrogacaoPermitida (al : Alinea102) (i : Instrumento) (acordo : Bool)
    (naoBloqueavel anonimoOuSemProva recusaPeloContexto : Bool) : Bool :=
  baixoValor i && acordo &&
    match al with
    | .a => naoBloqueavel
    | .b => anonimoOuSemProva
    | .c => recusaPeloContexto
    | .d => true
    | .e => true

/-- Source: DL 91/2018 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Arts. 114 and 115 apply to e-money, unless the payer's
provider cannot block the payment account holding it, or the instrument can only store funds never above 250 €. -/
def art102_n2_aplicaArts114e115AMoedaEletronica (podeBloquearConta : Bool) (fundosMax : Option Cents) : Bool :=
  podeBloquearConta && !leOpt fundosMax 25000

/-! ## Art. 93 -/

/-- Source: DL 91/2018 [anexo] art. 93 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The provider must propose a change at the latest two months before
the proposed date of application. -/
def art93N1PropostaTempestiva (proposta aplicacao : Date) : Prop :=
  proposta ≤ mesesAntes aplicacao 2

/-- Proposal on 31 December for 28 February: the last day was 28 December. -/
example : ¬ art93N1PropostaTempestiva ⟨2025, 12, 31⟩ ⟨2026, 2, 28⟩ := by
  unfold art93N1PropostaTempestiva
  decide

/-- Source: DL 91/2018 [anexo] art. 93 n.º 3 (vigor 1900-01-01). The user is deemed to accept the change if the framework
contract so provides (art. 91 f) i)), the provider told the user, and the user did not refuse before the date. -/
def art93_n3_aceiteTacito (previstoNoContrato informouUtilizador recusouAntesDaData : Bool) : Bool :=
  previstoNoContrato && informouUtilizador && !recusouAntesDaData

/-- Source: DL 91/2018 [anexo] art. 93 n.os 5 and 7 (vigor 1900-01-01). A change of interest or exchange rate may apply at
once without notice if it is more favourable to the user, or if that right was agreed and the change follows the agreed
reference rates. -/
def art93_alteracaoTaxaSemPreaviso (maisFavoravel acordadoNoContrato baseadaNaReferencia : Bool) : Bool :=
  maisFavoravel || (acordadoNoContrato && baseadaNaReferencia)

theorem art93_desfavoravel_sem_acordo (b : Bool) :
    art93_alteracaoTaxaSemPreaviso false false b = false := by
  simp [art93_alteracaoTaxaSemPreaviso]

/-! ## Art. 94 -/

/-- Source: DL 91/2018 [anexo] art. 94 n.º 1 (vigor 1900-01-01). The user may terminate at any time; an agreed notice
period (in months) may not exceed one month. -/
def art94_n1_preavisoUtilizadorValido (preavisoMeses : Option Nat) : Bool :=
  match preavisoMeses with
  | none => true
  | some m => decide (m ≤ 1)

/-- Source: DL 91/2018 [anexo] art. 94 n.os 2 and 3 (vigor 1900-01-01). May the user be charged for terminating? Never if
consumer or micro-enterprise; otherwise only if the contract lasted less than six months, and then the charge must be
adequate and match the costs (`encargoAdequado`). -/
def art94_n2_n3_podeCobrar (consumidorOuMicroempresa : Bool) (inicio denuncia : Date) (encargoAdequado : Bool) : Bool :=
  !consumidorOuMicroempresa && decide (denuncia < addMonths inicio 6) && encargoAdequado

theorem art94_n3_cobranca_so_antes_6_meses (c : Bool) (ini den : Date) (e : Bool)
    (h : art94_n2_n3_podeCobrar c ini den e = true) : c = false ∧ den < addMonths ini 6 := by
  simp [art94_n2_n3_podeCobrar] at h
  exact ⟨h.1.1, h.1.2⟩

/-- Source: DL 91/2018 [anexo] art. 94 n.º 4 (vigor 1900-01-01). If agreed, the provider may terminate a contract of
indefinite duration with at least two months' notice. -/
def art94_n4_denunciaPrestadorValida (duracaoIndeterminada acordado : Bool) (aviso denuncia : Date) : Bool :=
  duracaoIndeterminada && acordado && decide (addMonths aviso 2 ≤ denuncia)

/-- Source: DL 91/2018 [anexo] art. 94 n.º 6 (vigor 1900-01-01). Recurring charges are owed only for the elapsed share of the
billing period (integer division, rounded down for the user); charges paid in advance are returned for the share not
elapsed. Returns (owed, refund) for a charge `pago` already paid. -/
def art94_n6_encargoDevidoEReembolso (encargoPeriodo pagoAntecipadamente : Cents) (diasPeriodo diasDecorridos : Nat) :
    Cents × Cents :=
  let devido := encargoPeriodo * (min diasDecorridos diasPeriodo : Nat) / (max diasPeriodo 1 : Nat)
  (devido, if pagoAntecipadamente = 0 then 0 else encargoPeriodo - devido)

/-! ## Art. 111 -/

/-- Source: DL 91/2018 [anexo] art. 111 n.º 1 d) (vigor 1900-01-01). On request the provider must give the user the means to
prove, for 18 months after the communication, that it was made. The request is within the period. -/
def art111_n1_d_pedidoDentroDoPrazo (comunicacao pedido : Date) : Prop := pedido ≤ addMonths comunicacao 18

/-- Source: DL 91/2018 [anexo] art. 111 n.º 1 b) (vigor 1900-01-01). Unsolicited instruments may not be sent, except to
replace one already delivered. -/
def art111_n1_b_envioPermitido (solicitado substituicao : Bool) : Bool := solicitado || substituicao

/-- Source: DL 91/2018 [anexo] art. 111 n.º 2 (vigor 1900-01-01). The communication facility is free; only the costs directly
attributable to replacing the instrument may be charged. -/
def art111_n2_cobrancaAdmissivel (cobrado custoDiretoSubstituicao : Cents) : Prop := cobrado ≤ custoDiretoSubstituicao

/-! ## Art. 112 -/

/-- Source: DL 91/2018 [anexo] art. 112 n.os 1 and 2 (vigor 1900-01-01). The user obtains rectification of an unauthorised
or wrongly executed operation if the provider is told as soon as the user knows and without unjustified delay, and
within 13 months of the debit; the 13-month cap does not apply if the provider did not give the information required by
chapter ii. -/
def art112_n1_n2_retificacao (debito comunicacao : Date) (semAtrasoInjustificado informacaoPrestada : Bool) : Bool :=
  semAtrasoInjustificado && (decide (comunicacao ≤ addMonths debito 13) || !informacaoPrestada)

/-! ## Art. 115 -/

/-- Reading of n.º 3 against n.os 5, 7 and 8 for a deliberate breach of art. 110 without fraud. -/
inductive Leitura115
  /-- n.º 3 prevails: the payer bears everything -/
  | n3Prevalece
  /-- n.os 5, 7 and 8 prevail: "salvo se tiver agido fraudulentamente" is the only exception -/
  | n5Prevalece
  deriving DecidableEq, Repr

/-- Facts of an unauthorised operation for art. 115. -/
structure Facto115 where
  /-- instrument lost, stolen, robbed or misappropriated (n.º 1) -/
  perdaOuApropriacao : Bool
  /-- could not be detected by the payer before a payment (n.º 2 a)) -/
  indetetavel : Bool
  /-- caused by an employee, agent, branch or sub-contractor of the provider (n.º 2 b)) -/
  causadaPeloPrestador : Bool
  fraude : Bool
  /-- deliberate breach of the duties of art. 110 -/
  incumprimentoDeliberado : Bool
  negligenciaGrosseira : Bool
  /-- provider did not require strong authentication (n.º 5) -/
  semAutenticacaoForte : Bool
  /-- the loss comes from use after the communication of art. 110 n.º 1 b) (n.º 7) -/
  aposComunicacao : Bool
  /-- provider gave no means to communicate at any time (n.º 8) -/
  semMeiosDeComunicacao : Bool

/-- Source: DL 91/2018 [anexo] art. 115 n.os 1 to 8 (vigor 1900-01-01). Most the payer can bear, in cents, of a loss `perda`,
with available balance or credit line `saldo`. Fraud: all (n.º 3, and exception in n.os 5, 7, 8). No strong
authentication, use after communication, or no means to communicate: nothing. Deliberate breach: all (n.º 3, when
not excluded by the previous). Gross negligence: up to the balance (n.º 4). Lost or stolen instrument: up to 50 €
and the balance (n.º 1), unless n.º 2 a) or b). Otherwise 0 (art. 114 applies). -/
def art115_responsabilidadeMaxima (l : Leitura115) (f : Facto115) (saldo perda : Cents) : Cents :=
  let excluido := f.semAutenticacaoForte || f.aposComunicacao || f.semMeiosDeComunicacao
  if f.fraude then perda
  else if l = .n3Prevalece && f.incumprimentoDeliberado then perda
  else if excluido then 0
  else if f.incumprimentoDeliberado then perda
  else if f.negligenciaGrosseira then min saldo perda
  else if f.perdaOuApropriacao && !f.indetetavel && !f.causadaPeloPrestador then min (min 5000 saldo) perda
  else 0

theorem art115_limite_saldo (l : Leitura115) (f : Facto115) (saldo perda : Int)
    (h1 : f.fraude = false) (h2 : f.incumprimentoDeliberado = false) (hs : 0 ≤ saldo) :
    art115_responsabilidadeMaxima l f saldo perda ≤ saldo := by
  unfold art115_responsabilidadeMaxima
  simp only [h1, h2]
  simp
  split <;> (try split) <;> (try split) <;> (try dsimp only [Cents]) <;> omega

theorem art115_leituras_diferem (f : Facto115) (saldo perda : Cents)
    (hf : f.fraude = false) (hd : f.incumprimentoDeliberado = true) (hs : f.semAutenticacaoForte = true) :
    art115_responsabilidadeMaxima .n3Prevalece f saldo perda = perda ∧
    art115_responsabilidadeMaxima .n5Prevalece f saldo perda = 0 := by
  simp [art115_responsabilidadeMaxima, hf, hd, hs]

/-! ## Arts. 117, 118 -/

/-- Source: DL 91/2018 [anexo] art. 117 n.os 1, 2, 5, 6 and 7 (vigor 1900-01-01). Right of the payer to a refund of an authorised
operation initiated by or through the payee that was executed. n.º 1: the authorisation did not give the exact amount
and the amount exceeded what the payer could reasonably expect (exchange-rate reasons do not count if the agreed
reference rate was applied). n.º 5: the contract may exclude it if the payer consented directly to the provider and was
informed at least four weeks before execution. n.º 6: unconditional refund for SEPA direct debits. n.º 7: a micro-
enterprise may agree to exclude n.os 1 and 6 for a direct-debit model with no refund. -/
def art117_temDireitoAoReembolso
    (autorizadaIniciadaPeloBeneficiario executada autorizacaoSemMontanteExato : Bool)
    (excessoPorOutrasRazoes excessoPorCambio taxaReferenciaAplicada : Bool)
    (exclusaoContratada consentimentoDiretoAoPrestador : Bool) (informacao execucao : Date)
    (debitoDiretoReg260 microempresaComExclusao : Bool) : Bool :=
  let excede := excessoPorOutrasRazoes || (excessoPorCambio && !taxaReferenciaAplicada)
  let n1 := autorizadaIniciadaPeloBeneficiario && executada && autorizacaoSemMontanteExato && excede
  let excluidoN5 := exclusaoContratada && consentimentoDiretoAoPrestador && decide (addDays' informacao 28 ≤ execucao)
  let n6 := debitoDiretoReg260
  !microempresaComExclusao && ((n1 && !excluidoN5) || n6)
where
  addDays' (d : Date) (k : Nat) : Date := Date.addDays d k

/-- Source: DL 91/2018 [anexo] art. 117 n.º 4 (vigor 1900-01-01). The refund is the whole amount of the operation, and the value
date of the credit may not be later than the date of the debit. -/
def art117_n4_reembolsoConforme (montanteReembolsado montanteOperacao : Cents) (dataValorCredito dataDebito : Date) : Prop :=
  montanteReembolsado = montanteOperacao ∧ dataValorCredito ≤ dataDebito

/-- Source: DL 91/2018 [anexo] art. 118 n.º 1 (vigor 1900-01-01). The refund request is within eight weeks (56 days) from the
date the funds were debited. -/
def art118_n1_pedidoTempestivo (debito pedido : Date) : Prop := pedido ≤ Date.addDays debito 56

/-- Source: DL 91/2018 [anexo] art. 118 n.os 2 and 3 (vigor 1900-01-01). Within 10 business days of the request the provider
refunds in full or justifies refusal; for SEPA direct debits of art. 117 n.º 6 it may not refuse. -/
def art118_n2_n3_respostaConforme (diasUteis : Nat) (reembolsou justificouRecusa debitoDiretoN6 : Bool) : Bool :=
  decide (diasUteis ≤ 10) && (reembolsou || (justificouRecusa && !debitoDiretoN6))

/-! ## Arts. 119, 123, 124 -/

/-- First business day strictly after `d`, searching at most `fuel` days ahead (`du` says whether a date is a business
day for the provider). If none is found, `d` itself is returned. -/
def seguinteUtil (du : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => if du (Date.addDays d 1) then Date.addDays d 1 else seguinteUtil du (Date.addDays d 1) n

/-- Source: DL 91/2018 [anexo] art. 119 n.os 1, 3 and 4 (vigor 1900-01-01). Moment of receipt of a payment order, as a date:
the day the payer's provider gets it; if that is not a business day, or it comes after the daily cut-off, the next
business day. -/
def art119_dataRececao (du : Date → Bool) (momento : Date) (aposLimite : Bool) : Date :=
  if du momento && !aposLimite then momento else seguinteUtil du momento 400

/-- Source: DL 91/2018 [anexo] art. 119 n.os 5 and 6 (vigor 1900-01-01). Order agreed to be received on a given date (a fixed
day, after a period, or when funds are made available): the agreed date, or the next business day if it is not one. -/
def art119_n5_n6_dataRececaoAcordada (du : Date → Bool) (acordada : Date) : Date :=
  if du acordada then acordada else seguinteUtil du acordada 400

/-- Source: DL 91/2018 [anexo] art. 119 n.º 2 (vigor 1900-01-01). The payer's account may be debited only once the order has
been received. -/
def art119_n2_debitoPermitido (ordemRecebida : Bool) : Bool := ordemRecebida

/-- Source: DL 91/2018 [anexo] art. 123 n.os 1 and 2 (vigor 1900-01-01). Does the subsection on execution times apply to an
operation? To euro operations; to other operations unless the parties agree otherwise, but art. 128 cannot be
excluded. -/
def art123_aplica (emEuros acordoEmContrario eArt128 : Bool) : Bool := emEuros || eArt128 || !acordoEmContrario

/-- Source: DL 91/2018 [anexo] art. 123 n.º 3 (vigor 1900-01-01). For operations within the Union, an agreed period longer
than those of art. 124 may not exceed four business days from receipt. -/
def art123_n3_prazoAcordadoValido (operacaoNaUniao : Bool) (diasUteisAcordados : Nat) : Bool :=
  !operacaoNaUniao || decide (diasUteisAcordados ≤ 4)

/-- Source: DL 91/2018 [anexo] art. 124 n.os 1 and 2 (vigor 1900-01-01). Last day by which the payer's provider must credit the
payee's provider: the end of the first business day after receipt, one more business day for paper orders. -/
def art124_prazoCredito (du : Date → Bool) (rececao : Date) (papel : Bool) : Date :=
  let d1 := seguinteUtil du rececao 400
  if papel then seguinteUtil du d1 400 else d1

/-- Monday to Friday calendar (`Date.weekday`: 0 = Monday). -/
def segASex (d : Date) : Bool := decide (d.weekday < 5)

/-- Friday 2026-12-11 after cut-off: received Monday 2026-12-14, credited by Tuesday 2026-12-15. -/
theorem art124_exemplo_sexta_apos_limite :
    art119_dataRececao segASex ⟨2026, 12, 11⟩ true = ⟨2026, 12, 14⟩ ∧
    art124_prazoCredito segASex ⟨2026, 12, 14⟩ false = ⟨2026, 12, 15⟩ ∧
    art124_prazoCredito segASex ⟨2026, 12, 14⟩ true = ⟨2026, 12, 16⟩ := by
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

/-! ## Art. 139 -/

/-- Source: DL 91/2018 [anexo] art. 139 n.º 3 (vigor 1900-01-01). A redemption fee is allowed only if stated in the contract
(n.º 2) and: a) redemption is asked before the contract's fixed term; b) the contract has a term and the holder
terminates before it; or c) redemption is asked more than one year after the term. -/
def art139_n3_comissaoAdmissivel (declaradaNoContrato : Bool) (termo : Option Date) (pedido : Date)
    (denunciaDoPortador : Option Date) : Bool :=
  declaradaNoContrato &&
    match termo with
    | none => false
    | some t =>
      decide (pedido < t)
      || (match denunciaDoPortador with | some d => decide (d < t) | none => false)
      || decide (addMonths t 12 < pedido)

theorem art139_sem_termo_sem_comissao (decl : Bool) (p : Date) (d : Option Date) :
    art139_n3_comissaoAdmissivel decl none p d = false := by
  simp [art139_n3_comissaoAdmissivel]

/-- Source: DL 91/2018 [anexo] art. 139 n.º 4 (vigor 1900-01-01). The fee must be proportional and based on costs actually
incurred: it may not exceed them. -/
def art139_n4_comissaoConforme (comissao custosEfetivos : Cents) : Prop := comissao ≤ custosEfetivos

/-- Source: DL 91/2018 [anexo] art. 139 n.os 1, 5 and 6 (vigor 1900-01-01). Amount the holder may have redeemed, at nominal
value. Before the term the holder may ask for part or all of the value. At the term or within a year after it, all the
value is redeemed (n.º 6 a)); if the institution carries on activities of art. 14 n.º 2 e) and the part of the funds
to be used as e-money was not known beforehand, all the funds requested are redeemed (n.º 6 b)). The result is the
largest amount that can be demanded. -/
def art139_valorMaximoReembolsavel (valorMonetarioDetido fundosPedidos : Cents) (alineaEDesconhecida : Bool) : Cents :=
  if alineaEDesconhecida then max valorMonetarioDetido fundosPedidos else valorMonetarioDetido

/-! ## Arts. 142, 144 -/

/-- Source: DL 91/2018 [anexo] art. 142 n.os 2 to 4 (vigor 1900-01-01). A complaint is answered on time if the answer is
within 15 business days of receipt, or, in exceptional cases for reasons beyond the provider's control where the user was
told the reasons and the expected date, within 35 business days. -/
def art142_respostaTempestiva (diasUteis : Nat) (razoesAlheiasEInformou : Bool) : Bool :=
  decide (diasUteis ≤ 15) || (razoesAlheiasEInformou && decide (diasUteis ≤ 35))

theorem art142_maximo_35 (d : Nat) (b : Bool) (h : art142_respostaTempestiva d b = true) : d ≤ 35 := by
  simp [art142_respostaTempestiva] at h
  omega

/-- Source: DL 91/2018 [anexo] art. 144 n.os 1, 2 and 7 (vigor 1900-01-01). Is the provider bound to offer ADR for a dispute,
and does it comply? Disputes up to the value of the first-instance courts' `alçada`; adhesion to at least two entities;
the providers of art. 11 n.º 1 i), k) and art. 12 f), g) are not bound. -/
def art144_n1_n2_cumpre (excluidoN7 : Bool) (valorLitigio alcada : Cents) (entidadesAderidas : Nat) : Bool :=
  excluidoN7 || decide (alcada < valorLitigio) || decide (2 ≤ entidadesAderidas)

/-- Source: DL 91/2018 [anexo] art. 144 n.º 4 (vigor 1900-01-01). Banco de Portugal is told of the entities joined within
15 days after adhesion. -/
def art144_n4_comunicacaoTempestiva (adesao comunicacao : Date) : Prop := comunicacao ≤ Date.addDays adesao 15

end Law.Acts.DL_91_2018.P002
