import Law.Common

/-!
# DL 422/1989 (Regime jurídico dos casinos e zonas de jogo): obligations, deadlines, notices, cards, cauções, fines

## Articles formalized
16 n.º 2 (touristic spending floor), 21 (inventory), 26 (payment of contrapartidas), 28 (operating periods), 30 (use of
premises), 32 n.º 3 (machines outside gaming rooms), 35 (access cards, stamp duty), 40 (card validity, second copies),
52 (surveillance recordings), 61 (caixa vendedora), 62 (cheques), 63 n.º 2, 66 (abandoned sums), 70 (incapacities),
73 (casino direction deadlines), 74 n.º 1, 77 (staff), 79 (tips), 95 n.º 3 (consultation), 104 (cauções), 105 (cauções),
123, 124, 125 (fines, escudos).

## Modelling choices and readings
* "Com N dias de antecedência" is read as: the communication date plus N days is not after the effective date
  (`antecedenciaOk`); dates are day numbers (`Nat`).
* Facts of judgment ("afecta o regular funcionamento", "incompatíveis com a natureza turística", "matéria em
  investigação", "quadros por forma a assegurar") are `Bool` inputs.
* 30 n.º 4: tacit authorisation arises when the period (10 or 20 days) has fully elapsed (elapsed days > period) with no
  negative pronouncement within it; the day count of the period's last day is read as inclusive.
* 32 n.º 3: "maiores de 18 anos" is read as age ≥ 18; the strict reading (age > 18) differs exactly at 18
  (`reading_differs_only_at_18`).
* 40 n.º 3: the validity of model A runs from issue to 31 December of the issue year, nominal length 3, 6, 9 or 12 months
  (input). 40 n.º 6: the 2nd copy is single and not for cards valid one day (model B of 1 day).
* 70: "pena de prisão superior a seis meses" is exact on (months, extra days).
* 104 n.º 3: indexation `old * new / old index` rounds down (the statute states no rounding); 105 n.º 1 b) takes 50 %
  of the investment with integer division in cents.
* 16 n.º 2: the "verba" is the sum of the amounts given to b) and c); it must be ≥ 3 % of the base revenue and each part
  ≥ 1 % (percentages compared exactly by cross-multiplication).
* 26 n.º 2: duodécimos are counted as 12 minus the month of start (months strictly after); amount rounds down.
* Fines are in escudos (`$00`), "multa até" is a maximum.

## Findings
None.

## Left out
16 n.º 1 (obligations in general terms), 21 n.º 1 formal contents beyond copy count, 26 n.º 3 (paper flow), 30 n.º 6,
32 n.º 1, 2, 4 to 6, 35 n.º 2 to 5, 40 n.º 5, 7, 8, 52 n.º 1, 3, 5, 7, 8, 61 n.º 1, 2, 5, 62 n.º 1, 3, 6, 63 n.º 1,
66 n.º 2, 5, 6, 73 a), b), f), g), 74 n.º 2, 77 n.º 1 to 3, 79 n.º 3, 95 n.º 1, 2, 4, 5, 105 n.º 1 c) amount (fixed by the
Ministry), 28 n.º 2 (concessionaire freedom). These are organisational or references; the batch has no triage entries
because every article has at least one encoded rule.
-/

namespace Law.Acts.DL_422_1989.P011

open Law

/-- Notice given at least `dias` days before the effective day. -/
def antecedenciaOk (dias comunicacao efeito : Nat) : Bool := comunicacao + dias ≤ efeito

theorem antecedencia_mesmo_dia (n c : Nat) (h : 0 < n) : antecedenciaOk n c c = false := by
  unfold antecedenciaOk; simp; omega

/-! ## Art. 16 -/

/-- Base revenue for the touristic floor: previous year, or the current year in the first year of the concession. -/
def baseReceitas16 (primeiroAno : Bool) (receitaAnoAnterior receitaAnoCorrente : Nat) : Nat :=
  if primeiroAno then receitaAnoCorrente else receitaAnoAnterior

/-- Source: DL 422/1989 [corpo] art. 16 n.º 2 (vigor 1990-01-01). Spending on b)+c) is ≥ 3 % of the base gross gaming
revenue and each of b), c) is ≥ 1 % of it (cents). -/
def cumpre16 (base gastoB gastoC : Nat) : Bool :=
  3 * base ≤ 100 * (gastoB + gastoC) && base ≤ 100 * gastoB && base ≤ 100 * gastoC

/-- The individual 1 % floors do not imply the 3 % total: both can hold while the total fails. -/
theorem pisos_nao_bastam : ∃ base b c : Nat,
    (base ≤ 100 * b ∧ base ≤ 100 * c) ∧ cumpre16 base b c = false :=
  ⟨100, 1, 1, by decide⟩

/-- Characterisation of `cumpre16`. -/
theorem cumpre16_iff (base b c : Nat) :
    cumpre16 base b c = true ↔ 3 * base ≤ 100 * (b + c) ∧ base ≤ 100 * b ∧ base ≤ 100 * c := by
  simp [cumpre16]; omega

/-! ## Art. 21 -/

/-- Source: DL 422/1989 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Inventory in quadruplicate: 1 DGPE, 2 IGJ, 1 concessionaire. -/
def copiasInventario : Nat := 1 + 2 + 1

theorem copiasInventario_eq : copiasInventario = 4 := by decide

/-- Source: DL 422/1989 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Inventory updated every two years; the maps for the
changes are prepared from the end of the update year until the end of the 1st semester (30 June) of the next year. -/
def actualizacaoInventarioDevida (anoUltima ano : Nat) : Bool := anoUltima + 2 == ano

/-- Source: DL 422/1989 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Window for the maps of an update due in year `y`. -/
def mapasNoPrazo (y : Nat) (d : Date) : Bool :=
  (⟨y, 12, 31⟩ : Date) ≤ d && d ≤ (⟨y + 1, 6, 30⟩ : Date)

/-! ## Art. 26 -/

/-- Source: DL 422/1989 [corpo] art. 26 n.º 1 (vigor 1990-01-01). Semester instalments are due by 15 January and 15 July. -/
def vencimentosContrapartidas (ano : Nat) : List Date := [⟨ano, 1, 15⟩, ⟨ano, 7, 15⟩]

/-- Source: DL 422/1989 [corpo] art. 26 n.º 1 (vigor 1990-01-01). Payment on time iff on or before the due date. -/
def pagamentoAtempado (venc pago : Date) : Bool := pago ≤ venc

/-- Source: DL 422/1989 [corpo] art. 26 n.º 2 (vigor 1990-01-01). In the first year only the twelfths of the months after
the month of start are due (`mesInicio` in 1..12), from the annual contractual amount (cents). -/
def contrapartidaPrimeiroAno (anual : Nat) (mesInicio : Nat) : Nat := anual * (12 - mesInicio) / 12

theorem primeiroAno_le_anual (a m : Nat) : contrapartidaPrimeiroAno a m ≤ a := by
  unfold contrapartidaPrimeiroAno
  calc a * (12 - m) / 12 ≤ a * 12 / 12 := Nat.div_le_div_right (Nat.mul_le_mul_left _ (Nat.sub_le _ _))
    _ = a := by omega

theorem primeiroAno_dezembro_zero (a : Nat) : contrapartidaPrimeiroAno a 12 = 0 := by
  simp [contrapartidaPrimeiroAno]

/-- Source: DL 422/1989 [corpo] art. 26 n.º 4 (vigor 1990-01-01). Executive title: IGJ certificate of guides not paid
within the n.º 1 deadlines. -/
def tituloExecutivo26 (certidaoIGJ guiaPagaNoPrazo : Bool) : Bool := certidaoIGJ && !guiaPagaNoPrazo

/-! ## Art. 28 -/

/-- Source: DL 422/1989 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Normal minimum operating period: every day of the year
(permanent zone, `365`/`366` days) -/
def diasMinimosPermanente (bissexto : Bool) : Nat := if bissexto then 366 else 365

/-- Source: DL 422/1989 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Temporary zone: six consecutive months. -/
def mesesMinimosTemporaria : Nat := 6

/-- Source: DL 422/1989 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Operating period is acceptable if it reaches the normal
period, or, with Government authorisation, at least half of it (units: days or months). -/
def periodoFuncionamentoOk (normal real : Nat) (autorizado : Bool) : Bool :=
  normal ≤ real || (autorizado && normal ≤ 2 * real)

theorem sem_autorizacao_exige_normal (n r : Nat) : periodoFuncionamentoOk n r false = true ↔ n ≤ r := by
  simp [periodoFuncionamentoOk]

/-- Source: DL 422/1989 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Change of opening hours communicated 3 days ahead. -/
def comunicacaoHorario28 (comunicacao efeito : Nat) : Bool := antecedenciaOk 3 comunicacao efeito

/-! ## Art. 30 -/

/-- Source: DL 422/1989 [corpo] art. 30 n.º 1 (vigor 1990-01-01). IGJ may refuse only if the use affects regular operation
or patrons' comfort (judgment input). -/
def recusaPermitida30_1 (afectaFuncionamentoOuComodidade : Bool) : Bool := afectaFuncionamentoOuComodidade

/-- Source: DL 422/1989 [corpo] art. 30 n.º 2 (vigor 1990-01-01). Different use outside opening hours: communication 3 days ahead. -/
def usoForaHorario30_2 (comunicacao efeito : Nat) : Bool := antecedenciaOk 3 comunicacao efeito

/-- Source: DL 422/1989 [corpo] art. 30 n.º 3 (vigor 1990-01-01). Commercial/industrial use: refusal only if incompatible
with the touristic and ludic nature (judgment input), after hearing the Conselho Consultivo. -/
def recusaPermitida30_3 (incompativel ouvidoConselho : Bool) : Bool := incompativel && ouvidoConselho

/-- Source: DL 422/1989 [corpo] art. 30 n.º 4 (vigor 1990-01-01). Tacit authorisation: `prazo` is 10 (n.º 1) or 20 days
(n.º 3); granted once the period has elapsed with no negative pronouncement within it. -/
def tacitamenteConcedida (prazo decorridos : Nat) (pronunciouNegativamente : Bool) : Bool :=
  prazo < decorridos && !pronunciouNegativamente

/-- Tacit authorisation periods: 10 days for n.º 1 uses, 20 days for n.º 3 uses. -/
def prazoTacito (n : Nat) : Nat := if n = 1 then 10 else 20

/-- Source: DL 422/1989 [corpo] art. 30 n.º 5 (vigor 1990-01-01). Cession to third parties of n.º 3 premises only as mere
precarious occupation. -/
def cessao30_5Valida (precariaMeraOcupacao : Bool) : Bool := precariaMeraOcupacao

/-- Source: DL 422/1989 [corpo] art. 30 n.º 7 (vigor 1990-01-01). Requisition for public-interest events: outside opening
hours and with fair compensation of the concessionaire's costs. -/
def requisicao30_7Valida (foraHorario compensacaoJusta : Bool) : Bool := foraHorario && compensacaoJusta

/-! ## Art. 32 -/

/-- Source: DL 422/1989 [corpo] art. 32 n.º 3 (vigor 2005-02-18). Machines and Keno outside gaming rooms only in places
with access reserved to persons over 18 (read: age ≥ 18). -/
def acessoReservadoMaiores (idade : Nat) : Bool := 18 ≤ idade

/-- The strict reading (age > 18). -/
def acessoEstritoMaiores (idade : Nat) : Bool := 18 < idade

theorem reading_differs_only_at_18 (i : Nat) :
    acessoReservadoMaiores i ≠ acessoEstritoMaiores i ↔ i = 18 := by
  simp [acessoReservadoMaiores, acessoEstritoMaiores]; omega

/-! ## Art. 35 -/

/-- Source: DL 422/1989 [corpo] art. 35 n.º 1 (vigor 2005-02-18). The card price (one per card type) is communicated to
the IGJ 8 days ahead. -/
def comunicacaoPrecoCartao (comunicacao efeito : Nat) : Bool := antecedenciaOk 8 comunicacao efeito

/-- Day 15 of the month following the given year/month. -/
def dia15MesSeguinte (ano mes : Nat) : Date :=
  if mes = 12 then ⟨ano + 1, 1, 15⟩ else ⟨ano, mes + 1, 15⟩

theorem dia15_depois (a m : Nat) : (⟨a, m, 31⟩ : Date).key < (dia15MesSeguinte a m).key := by
  unfold dia15MesSeguinte Date.key
  split <;> simp <;> omega

/-- Source: DL 422/1989 [corpo] art. 35 n.º 6 (vigor 2005-02-18). Stamp duty collected in a month is paid by day 15 of
the following month. -/
def prazoImpostoSelo (anoCobranca mesCobranca : Nat) : Date := dia15MesSeguinte anoCobranca mesCobranca

/-- Source: DL 422/1989 [corpo] art. 35 n.º 6 (vigor 2005-02-18). The triplicate guide goes back to the IGJ within 3 days
after payment (day numbers). -/
def remessaTriplicadoOk (pagamento remessa : Nat) : Bool := remessa ≤ pagamento + 3

/-! ## Art. 40 -/

/-- Source: DL 422/1989 [corpo] art. 40 n.º 3 (vigor 2005-02-18). Model A card: valid from issue to 31 December of the issue
year, nominal length 3, 6, 9 or 12 months. -/
def validadeModeloA (emissao : Date) (mesesNominais : Nat) : Option Date :=
  if mesesNominais = 3 ∨ mesesNominais = 6 ∨ mesesNominais = 9 ∨ mesesNominais = 12
  then some ⟨emissao.y, 12, 31⟩ else none

/-- Source: DL 422/1989 [corpo] art. 40 n.º 4 (vigor 2005-02-18). Model B card validity: 1, 8 or 30 days. -/
def validadeModeloBOk (dias : Nat) : Bool := dias = 1 || dias = 8 || dias = 30

/-- Source: DL 422/1989 [corpo] art. 40 n.º 6 (vigor 2005-02-18). A 2nd copy is allowed once only, for loss or destruction,
and not for cards valid one day. -/
def segundaViaPermitida (jaEmitida2aVia : Bool) (perdaOuInutilizacao : Bool) (validadeDias : Option Nat) : Bool :=
  !jaEmitida2aVia && perdaOuInutilizacao && validadeDias != some 1

/-! ## Art. 52 -/

/-- Source: DL 422/1989 [corpo] art. 52 n.º 2 (vigor 2004-07-21). If installation is not contractually required of the
concessionaire it is paid by the IGJ budget (`true` = concessionaire pays). -/
def concessionariaPagaInstalacao (contratualmenteExigivel : Bool) : Bool := contratualmenteExigivel

/-- Source: DL 422/1989 [corpo] art. 52 n.º 4 (vigor 2004-07-21). Recordings are destroyed within 30 days, unless they
hold matter under investigation, in which case they are delivered immediately to the inspection with a report. -/
def gravacoesConformes (idadeDias : Nat) (destruidas materiaEmInvestigacao entreguesComRelatorio : Bool) : Bool :=
  if materiaEmInvestigacao then entreguesComRelatorio else (idadeDias ≤ 30 || destruidas)

/-- Source: DL 422/1989 [corpo] art. 52 n.º 6 (vigor 2004-07-21). At least three operators bound by professional secrecy. -/
def quadroOperadoresOk (n : Nat) : Bool := 3 ≤ n

/-! ## Art. 61 -/

/-- Source: DL 422/1989 [corpo] art. 61 n.º 3 (vigor 1990-01-01). A current account between caixa vendedora and each
roving cashier supplied from it is mandatory. -/
def contaCorrenteObrigatoria (abastecidoNaCaixa : Bool) (temContaCorrente : Bool) : Bool :=
  !abastecidoNaCaixa || temContaCorrente

/-- Source: DL 422/1989 [corpo] art. 61 n.º 4 (vigor 1990-01-01). Terms for bank cards and vouchers communicated to the
IGJ 8 days ahead. -/
def comunicacaoCartoesBancarios (comunicacao efeito : Nat) : Bool := antecedenciaOk 8 comunicacao efeito

/-! ## Art. 62 -/

/-- Source: DL 422/1989 [corpo] art. 62 n.º 2 (vigor 1990-01-01). A cheque is filled in and matches one delivery of chips
of equal value. -/
def chequeTrocaValido (preenchido : Bool) (valorCheque valorFichas : Nat) : Bool :=
  preenchido && valorCheque == valorFichas

/-- Source: DL 422/1989 [corpo] art. 62 n.º 4 (vigor 1990-01-01). Cheques not destroyed are presented to a bank within 8
days (day numbers). -/
def apresentacaoBancariaOk (aceite apresentado : Nat) : Bool := apresentado ≤ aceite + 8

/-- Source: DL 422/1989 [corpo] art. 62 n.º 5 (vigor 1990-01-01). Legal collection only after the unpaid return is noted. -/
def cobrancaLegalPermitida (devolvidoSemProvisao anotadoNoLivro : Bool) : Bool := devolvidoSemProvisao && anotadoNoLivro

/-! ## Art. 63 -/

/-- Source: DL 422/1989 [corpo] art. 63 n.º 2 (vigor 1990-01-01). Exchange service communicated to the IGJ 10 days ahead. -/
def comunicacaoCambial (comunicacao efeito : Nat) : Bool := antecedenciaOk 10 comunicacao efeito

/-! ## Art. 66 -/

/-- Source: DL 422/1989 [corpo] art. 66 n.º 1 (vigor 1990-01-01). Sums found of unknown owner are delivered to the local
misericórdia by bank deposit by day 15 of the month after the month they refer to. -/
def prazoEntregaMisericordia (anoRef mesRef : Nat) : Date := dia15MesSeguinte anoRef mesRef

/-- Source: DL 422/1989 [corpo] art. 66 n.º 3 (vigor 1990-01-01). Abandoned stake: initial bet plus winnings accumulated
until abandonment is found. -/
def paradaAbandonada (apostaInicial ganhosAcumulados : Nat) : Nat := apostaInicial + ganhosAcumulados

/-- Source: DL 422/1989 [corpo] art. 66 n.º 4 (vigor 1990-01-01). The legitimate owner who proves his right by the end of
the game gets the sums back (else they go to the misericórdia). -/
def devolvidoAoDono (provouAteFimPartida : Bool) : Bool := provouAteFimPartida

/-! ## Art. 70 -/

/-- Source: DL 422/1989 [corpo] art. 70 (vigor 1900-01-01). Incapacity for corporate bodies, casino directions and director
of the gaming service: convicted of an intentional crime with prison over six months (exact: months, extra days), or
violation of arts. 60 and 108 to 115. -/
def incapaz70 (condenadoDoloso : Bool) (prisaoMeses prisaoDiasExtra : Nat) (violouArts60e108a115 : Bool) : Bool :=
  (condenadoDoloso && (6 < prisaoMeses || (prisaoMeses == 6 && 0 < prisaoDiasExtra))) || violouArts60e108a115

theorem seis_meses_exactos_nao_incapaz : incapaz70 true 6 0 false = false := by decide

theorem seis_meses_e_um_dia_incapaz : incapaz70 true 6 1 false = true := by decide

/-! ## Art. 73 -/

/-- Last day of a month. -/
def ultimoDia (ano mes : Nat) : Date := ⟨ano, mes, Date.daysInMonth ano mes⟩

/-- Source: DL 422/1989 [corpo] art. 73 c) (vigor 1990-01-01). The full programme of events for the next month goes to the
inspection by the end of each month. -/
def prazoProgramaManifestacoes (ano mes : Nat) : Date := ultimoDia ano mes

/-- Source: DL 422/1989 [corpo] art. 73 d) (vigor 1990-01-01). The nominal staff list is sent yearly by 15 January. -/
def prazoRelacaoPessoal (ano : Nat) : Date := ⟨ano, 1, 15⟩

/-- Source: DL 422/1989 [corpo] art. 73 e) (vigor 1990-01-01). Report and accounts go to the IGJ within 15 days after the
general assembly. -/
def prazoRelatorioContas (assembleia : Date) : Date := assembleia.addDays 15

/-! ## Art. 74 -/

/-- Source: DL 422/1989 [corpo] art. 74 n.º 1 (vigor 1990-01-01). Designation of adjuntos communicated 8 days before they
start. -/
def comunicacaoAdjuntos (comunicacao inicio : Nat) : Bool := antecedenciaOk 8 comunicacao inicio

/-! ## Art. 77 -/

/-- Source: DL 422/1989 [corpo] art. 77 n.º 4 (vigor 1990-01-01). Deadline of 15 days after notification to change the
staff table or prove compliance. -/
def prazoQuadroPessoal4 (notificacao : Nat) : Nat := notificacao + 15

/-- Source: DL 422/1989 [corpo] art. 77 n.º 5 (vigor 1990-01-01). After the n.º 4 step, if n.º 3 is still considered
violated, a further 15 days are fixed. -/
def prazoQuadroPessoal5 (fixacao : Nat) : Nat := fixacao + 15

/-- Source: DL 422/1989 [corpo] art. 77 n.º 6 (vigor 1990-01-01). No concessionaire employee may be designated inspector or
subinspector. -/
def designacaoPermitida77_6 (inspectorOuSubinspector : Bool) : Bool := !inspectorOuSubinspector

/-! ## Art. 79 -/

/-- Source: DL 422/1989 [corpo] art. 79 n.º 2 (vigor 1900-01-01). Tips must go into the boxes right away; individual
receipt by staff is forbidden. -/
def gratificacaoRegular (introduzidaNaCaixa percebidaIndividualmente : Bool) : Bool :=
  introduzidaNaCaixa && !percebidaIndividualmente

/-- Source: DL 422/1989 [corpo] art. 79 n.º 4 (vigor 1900-01-01). The share of tips going to the special fund is at most 15 %
(milli-percent). -/
def percentagemFundoOk (pct : Rate) : Bool := 0 ≤ pct && pct ≤ 15000

/-! ## Art. 95 -/

/-- Source: DL 422/1989 [corpo] art. 95 n.º 3 (vigor 1990-01-01). Before a regulation, concessionaires get the full draft
and a period of at least 10 days to answer in writing. -/
def consultaRegulamentoOk (enviouProjectoIntegral : Bool) (prazoDias : Nat) : Bool :=
  enviouProjectoIntegral && 10 ≤ prazoDias

/-! ## Art. 104 -/

/-- Source: DL 422/1989 [corpo] art. 104 n.º 1 (vigor 1900-01-01). An insufficient caução is reinforced within 60 days of
IGJ notification. -/
def prazoReforcoCaucao (notificacao : Nat) : Nat := notificacao + 60

/-- Source: DL 422/1989 [corpo] art. 104 n.º 3 (vigor 1900-01-01). Annual update by the evolution of the consumer price index
(excluding housing): old value × new index / old index, rounded down. -/
def caucaoActualizada (valor indiceAnterior indiceNovo : Nat) : Nat := valor * indiceNovo / indiceAnterior

theorem actualizacao_nao_diminui (v i j : Nat) (hi : 0 < i) (h : i ≤ j) : v ≤ caucaoActualizada v i j := by
  unfold caucaoActualizada
  exact (Nat.le_div_iff_mul_le hi).2 (Nat.mul_le_mul_left v h)

/-! ## Art. 105 -/

/-- Source: DL 422/1989 [corpo] art. 105 n.º 1 a) (vigor 1990-01-01). Caução equal to the probable monthly special gaming
tax plus the IGJ participation (cents). -/
def caucaoA (impostoMensalProvavel participacaoMensalIGJ : Nat) : Nat := impostoMensalProvavel + participacaoMensalIGJ

/-- Source: DL 422/1989 [corpo] art. 105 n.º 1 b) (vigor 1990-01-01). Caução of 50 % of the investment foreseen for the
year (cents). -/
def caucaoB (investimentoAno : Nat) : Nat := investimentoAno * 50 / 100

/-- Source: DL 422/1989 [corpo] art. 105 n.º 1 c) (vigor 1990-01-01). Applies in the penultimate year before the end of the
concession: year = last year - 1. -/
def anoCaucaoC (ultimoAno : Nat) : Nat := ultimoAno - 1

/-- Source: DL 422/1989 [corpo] art. 105 n.º 2 (vigor 1990-01-01). The b) caução of a year is posted by the end of the
previous year; the first year's at signing of the contract. -/
def prazoCaucaoB (anoRef : Nat) (primeiroAno : Bool) (assinatura : Date) : Date :=
  if primeiroAno then assinatura else ⟨anoRef - 1, 12, 31⟩

/-- Source: DL 422/1989 [corpo] art. 105 n.º 3 (vigor 1990-01-01). The c) caução may be demanded at any time for a period
of at least two years when the state of conservation is unsatisfactory (judgment input). -/
def exigeCaucaoC (estadoConservacaoInsatisfatorio : Bool) (periodoAnos : Nat) : Bool :=
  estadoConservacaoInsatisfatorio && 2 ≤ periodoAnos

/-! ## Arts. 123 to 125: fines (escudos) -/

/-- Source: DL 422/1989 [corpo] art. 123 a) (vigor 1990-01-01). Maximum fine for missing or inexact books: 5 000 000$00. -/
def multaMax123a : Nat := 5000000

/-- Source: DL 422/1989 [corpo] art. 123 b) (vigor 1990-01-01). Maximum fine for not showing the books on request: 2 500 000$00. -/
def multaMax123b : Nat := 2500000

/-- Source: DL 422/1989 [corpo] art. 123 c) (vigor 1990-01-01). Maximum fine for failing the formalities of art. 99 n.º 2
and 3: 500 000$00. -/
def multaMax123c : Nat := 500000

/-- Source: DL 422/1989 [corpo] art. 124 n.º 1 (vigor 1990-01-01). Maximum fine for violating game rules: 5 000 000$00. -/
def multaMax124_1 : Nat := 5000000

/-- Source: DL 422/1989 [corpo] art. 124 n.º 2 (vigor 1990-01-01). Maximum fine for breaching confidentiality (art. 52 n.º 4): 2 500 000$00. -/
def multaMax124_2 : Nat := 2500000

/-- Source: DL 422/1989 [corpo] art. 125 (vigor 1990-01-01). Maximum fine for irregular entries: 250 000$00 each. -/
def multaMax125 (entradas : Nat) : Nat := 250000 * entradas

/-- Fine within the maximum. -/
def multaOk (max valor : Nat) : Bool := valor ≤ max

theorem multas123_decrescentes : multaMax123c < multaMax123b ∧ multaMax123b < multaMax123a := by decide

theorem multa124_2_metade : 2 * multaMax124_2 = multaMax124_1 := by decide

theorem multa125_aditiva (a b : Nat) : multaMax125 (a + b) = multaMax125 a + multaMax125 b := by
  unfold multaMax125; omega

end Law.Acts.DL_422_1989.P011
