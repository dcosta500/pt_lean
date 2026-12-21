import Law.Common

/-!
# DL 58/2008 (rail passenger transport: contract, information, refunds, compensation, liability caps,
# complaints, coimas), batch 007

## Articles formalized (ctx `corpo`)
3 (general conditions: prior IMT approval, notice to the AMT 30 working days ahead, no limitation of legal rights);
3-B (biennial quality report); 4 (5-day and 30-day information notices, sale means at stations without ticket office,
priority seats); 7-A (single ticket, vendor liability: refund + 75 %, 30 days); 11 (checked baggage: free dispatch,
3 pieces / 40 kg, dangerous goods); 12 (48 h free storage, 15-day / 24 h sale); 13 (abandoned objects, 30 days / 24 h,
animals); 16 (advance refund up to 75 %, departure-delay refund, 30-day deadlines, 100-minute rerouting);
16-A (25 % / 50 % compensation, round trip, apportionment, exclusions); 17 (delay certificate); 20 n.º 2 (children
free); 22 (mandatory tickets, 20 + 10 days for new tickets); 28 (caps on damages for delays and suppressions);
30 (presumed loss on the 5th day, caps); 33 (30 days to answer the AMT); 34-A (complaint mechanism above 10 000
passengers/day, 30 + 30 days); 34-B (complaint to the AMT: 30 days, 14 days, 3/6 months); 35 (coima frames, halving);
37 (split 60/10/30); 42 (entry into force 30 days after publication on 2008-03-26).

Triaged: 18 (open-textured pricing principles), 39 (spent five-year transitional regime).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); a percentage of an amount is kept exact in 10⁻⁵ cent
  (`scaled`). Distance apportionment (art. 16-A n.º 4) uses integer division (the statute gives no rounding).
* Durations: "a period has ended" when the elapsed time is `≥` the period. Calendar deadlines in days are `addDays`
  from the trigger (trigger day not counted); months are `addMonths` (same day, clamped to month end).
* Working days (art. 3 n.º 4) are an input (`diasUteis`), since the calendar of holidays is outside the text.
* Judgments ("comprovadamente impossível por motivo não imputável", "fundadas suspeitas", "casos complexos",
  "imputável ao operador", the extraordinary circumstances of art. 16-A n.º 5 e)) are `Bool` inputs.
* Art. 11 n.º 4 «mais do que três volumes ou objectos cujo peso unitário seja superior a 40 kg» has two readings:
  (A) no more than three pieces and no piece over 40 kg must be accepted; (B) only pieces over 40 kg are limited to
  three. `art11_leituras_diferem` gives a case where they differ; reading A is used.
* Art. 12 n.º 2: the 15 days are counted from arrival (as the 48 h of n.º 1). n.º 4 says «o prazo indicado no
  número anterior» although the period is in n.º 2 (n.º 3 says «esse prazo»): a harmless cross-reference slip.
  `art12_perecivel_vendido_na_gratuitidade`: a perishable may be sold before its free storage ends.
* Art. 16 n.º 11 is read literally: after 100 minutes, a passenger who has not continued may contract other operators,
  whether or not options were communicated. n.º 8 a) («30 dias após a verificação do atraso») is worded for delays
  but applies to every refund of the article; for the advance refund of n.º 2 there is no delay (note, not modelled).
* Art. 16-A n.º 3: for a round trip each delayed leg is compensated on half the price; when both legs are delayed
  this equals the full-price base whenever both legs fall in the same band. n.º 5 c) is already implied by n.º 2
  (`art16A_n5c_implicada`). n.º 5 e) iii) lets the operator escape compensation for unavoidable acts of the
  infrastructure manager, which narrows n.º 1 and n.º 7 (regress) to avoidable ones (note).
* Art. 17 requires a delay «superiores a uma hora»; art. 16-A n.º 2 a) compensates from 60 minutes:
  `art17_atraso_60_sem_documento` (exactly 60 minutes: compensation, but no certificate). Note only: the passenger
  can prove the delay by other means.
* Art. 20 n.º 2 «até aos quatro anos» is read inclusively (age ≤ 4); `art20_leituras` shows the strict reading
  differs only at age 4.
* Art. 28 / 30: the euro ceilings of arts. 28 n.os 2 and 4 and 30 n.º 3 are indexed yearly (28 n.º 7, 30 n.º 5):
  they are parameters with the statutory base value as default. The international limit of art. 30 n.º 2 is a parameter.
* Art. 35: frames apply per infraction; attempt and negligence halve both bounds (n.º 6).

## Findings
* Art. 16 n.º 2, reserved seats: depends on the reading. The refund must be asked for a) «Até três
  horas antes do início da viagem, quando se trate de serviços de transporte com lugar reservado» or
  b) «Até 30 minutos antes do início da viagem, quando se trate de serviços de transporte regional e
  de longo curso». A regional or long-distance service with reserved seats falls under both.
  - The alíneas are alternatives: a) is dead for those services, as 30 minutes always suffice.
  - a) is the special rule for reserved seats: the deadline is 3 hours. No defect.
  The two readings differ exactly for reserved regional/long-distance requests made between 30 and
  180 minutes before departure (`art16_n2_leituras_diferem`).
* Art. 16 n.º 2, international services: depends on the reading. The chapeau names them, and a)
  gives them a deadline only with a reserved seat.
  - An international service is never «de longo curso»: without a reservation neither alínea covers
    it, and the passenger can never meet a condition (`art16_n2_internacional_sem_reserva`).
  - If an international service can also be «de longo curso», b) covers it, with 30 minutes, and
    there is no defect. Art. 2 does not say so: p) speaks of «necessidades de âmbito nacional» and
    q) of a train that «atravessa, pelo menos, uma fronteira». No theorem encodes this reading.
* `art28_atraso_longo_curso_sem_teto`: depends on the reading. Art. 28 n.º 1 gives compensation for
  other damages that result from «atrasos ou supressões», «nos termos dos números seguintes». N.º 2
  caps it for regional services above 50 km and long-distance ones «Em caso de supressão»; n.º 3
  caps «a indemnização referida no n.º 1», delays included, for urban, suburban and regional
  services up to 50 km.
  - «supressão» does not include delays: a delay on a long-distance service has no cap, while the
    same delay on a short one is capped at 25 times the fare;
  - the cap of n.º 2 covers delays too, because the epigraph limits the liability «devido a atrasos
    ou supressão de serviços» and n.º 1 refers both to the numbers that follow. No defect.
  Not a finding: `art28_teto_curto_excede_longo` only compares the two caps. With 25 times the fare,
  a regional service up to 50 km with a fare above 10 € has a cap above the 250 € of n.º 2.

## Left out
Art. 3 n.os 1-3, art. 3-B n.º 1, art. 4 n.os 2 b), e), g), h), 3 a), c), d), 4, 5, 8, 9, 11, 12, art. 7-A n.os 1-3, 6,
art. 11 n.os 2, 3, 7, art. 22 n.º 1 lists: information or content duties with no decidable condition beyond presence.
-/

namespace Law.Acts.DL_58_2008.P007

open Law

/-! ## Shared helpers (no article is cited on these) -/

/-- Same day `k` months later, clamped to the end of that month. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- An act done on `quando` is in time for a deadline ending on `fim`. -/
def noPrazo (quando fim : Date) : Bool := quando ≤ fim

/-- Kind of rail service, as used across the decree. -/
inductive Servico | urbano | suburbano | regional | longoCurso | internacional
  deriving DecidableEq, Repr

/-! ## Art. 3 — general conditions of transport -/

/-- Source: DL 58/2008 [corpo] art. 3 n.º 4 (vigor 2026-09-06). Minimum notice to the AMT, in working days, before the general conditions enter into force. -/
def antecedenciaAMT_diasUteis : Nat := 30

/-- A set of general conditions submitted by an operator. `diasUteis` = working days between the notification to
the AMT and the entry into force (`none`: not notified). -/
structure CondicoesGerais where
  aprovadaIMT : Bool
  diasUteis : Option Nat
  conformeCCG : Bool
  limitaDireitosLegais : Bool
  deriving Repr

/-- Source: DL 58/2008 [corpo] art. 3 n.os 3 a 5 (vigor 2026-09-06). The general conditions may apply only if they comply with the CCG regime, were approved beforehand by the IMT, were notified to the AMT at least 30 working days before entry into force, and do not limit or exclude rights of the decree (additional rights are allowed). -/
def condicoesAplicaveis (c : CondicoesGerais) : Bool :=
  c.conformeCCG && c.aprovadaIMT && !c.limitaDireitosLegais &&
    match c.diasUteis with
    | some n => decide (antecedenciaAMT_diasUteis ≤ n)
    | none => false

/-! ## Art. 3-B — quality report -/

/-- Source: DL 58/2008 [corpo] art. 3-B n.º 2 (vigor 2026-09-06). Railway undertakings and station/infrastructure managers publish a quality report every two years: in year `ano` the obligation is met if the last report is at most two years old. -/
def relatorioQualidadeEmDia (anoUltimoRelatorio ano : Nat) : Bool := ano ≤ anoUltimoRelatorio + 2

/-! ## Art. 4 — information duties -/

/-- Information that must be given in advance under art. 4. -/
inductive Aviso | precosHorarios | supressaoTemporaria | supressaoDefinitiva
  deriving DecidableEq, Repr

/-- Source: DL 58/2008 [corpo] art. 4 n.º 2 a), d), n.º 3 b) (vigor 2026-09-06). Minimum notice in days: prices and timetables 5, temporary suppression 5, definitive suppression 30. -/
def antecedenciaMinima : Aviso → Nat
  | .precosHorarios => 5
  | .supressaoTemporaria => 5
  | .supressaoDefinitiva => 30

/-- Source: DL 58/2008 [corpo] art. 4 n.º 2 a), d), n.º 3 b) (vigor 2026-09-06). Notice given `dias` days before application is in time; for prices/timetables and temporary suppression a proven impossibility not imputable to the operator excuses it, for definitive suppression there is no such excuse. -/
def avisoAtempado (a : Aviso) (dias : Nat) (impossivelNaoImputavel : Bool) : Bool :=
  decide (antecedenciaMinima a ≤ dias) ||
    (impossivelNaoImputavel && a != .supressaoDefinitiva)

/-- The definitive suppression notice cannot be excused (contrast with n.º 2 a) and d)). -/
theorem art4_supressao_definitiva_sem_escusa (dias : Nat) (h : dias < 30) :
    avisoAtempado .supressaoDefinitiva dias true = false := by
  simp [avisoAtempado, antecedenciaMinima]; omega

/-- Sale means available for a station without ticket office or vending machine. -/
structure MeiosVenda where
  telefone : Bool
  internet : Bool
  emTransito : Bool
  outraTI : Bool
  deriving Repr

/-- Source: DL 58/2008 [corpo] art. 4 n.º 6 (vigor 2026-09-06). Where the boarding station has no ticket office or vending machine, the operator must allow purchase by at least one of telephone, Internet, on board, or another IT means. -/
def cumpreMeiosVenda (temBilheteiraOuMaquina : Bool) (m : MeiosVenda) : Bool :=
  temBilheteiraOuMaquina || m.telefone || m.internet || m.emTransito || m.outraTI

/-- Beneficiaries of reserved seats. -/
inductive Beneficiario | deficienciaOuMobilidadeReduzida | gravida | criancaDeColo
  deriving DecidableEq, Repr

/-- Source: DL 58/2008 [corpo] art. 4 n.º 10 (vigor 2026-09-06). Reserved seats in every passenger train, in priority order: persons with disabilities or reduced mobility, pregnant women, persons with infants in arms (lower number = higher priority). -/
def prioridadeLugar : Beneficiario → Nat
  | .deficienciaOuMobilidadeReduzida => 0
  | .gravida => 1
  | .criancaDeColo => 2

/-! ## Art. 7-A — single tickets and missed connections -/

/-- Who sold a ticket covering several journeys or services. -/
inductive Vendedor | mesmaEmpresa | vendedorBilhetes | operadorTuristico
  deriving DecidableEq, Repr

/-- Source: DL 58/2008 [corpo] art. 7-A n.º 5 (vigor 2026-09-06). Compensation rate owed by a ticket vendor or tour operator on top of the refund when a connection is missed: 75 %. -/
def taxaIndemnizacaoVendedor : Rate := 75000

/-- Source: DL 58/2008 [corpo] art. 7-A n.os 4 e 5 (vigor 2026-09-06). Amount owed (10⁻⁵ cent) when the passenger misses a connection: from a ticket vendor or tour operator, the full amount paid plus 75 % of it; when the journeys were bought from one railway undertaking it is a single ticket and that undertaking is liable (under the other rules of the decree, so nothing is computed here: `none`). -/
def devidoPerdaCorrespondencia (v : Vendedor) (pago : Cents) : Option Int :=
  match v with
  | .mesmaEmpresa => none
  | _ => some (scaled pago 100000 + scaled pago taxaIndemnizacaoVendedor)

/-- Source: DL 58/2008 [corpo] art. 7-A n.º 5 (vigor 2026-09-06). Payment deadline: 30 days from receipt of the request. -/
def prazoPagamentoVendedor (rececaoPedido : Date) : Date := rececaoPedido.addDays 30

theorem art7A_total_175pct (v : Vendedor) (h : v ≠ .mesmaEmpresa) (pago : Cents) :
    devidoPerdaCorrespondencia v pago = some (scaled pago 175000) := by
  cases v <;> simp_all [devidoPerdaCorrespondencia, scaled, taxaIndemnizacaoVendedor] <;> omega

/-! ## Art. 11 — checked baggage -/

/-- Source: DL 58/2008 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Dispatch surcharge: none when the operator refused the hand luggage for security reasons; otherwise the operator's price (n.º 2, conditions set by the operator). -/
def acrescimoDespacho (recusadaPorSeguranca : Bool) (precoOperador : Cents) : Cents :=
  if recusadaPorSeguranca then 0 else precoOperador

/-- Source: DL 58/2008 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Unit weight above which a piece need not be accepted: 40 kg (in grams). -/
def pesoMaximoUnitario_g : Nat := 40000

/-- Source: DL 58/2008 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Maximum number of pieces the operator must accept as checked baggage. -/
def volumesMaximos : Nat := 3

/-- Source: DL 58/2008 [corpo] art. 11 n.os 4 a 6 (vigor 1900-01-01). Reading A: the operator must accept the pieces (weights in grams) if there are at most three, none over 40 kg, none dangerous, and the passenger did not refuse opening on well-founded suspicion. -/
def obrigadoAceitarDespacho (pesos : List Nat) (perigoso suspeitaFundadaERecusaAbertura : Bool) : Bool :=
  decide (pesos.length ≤ volumesMaximos) && pesos.all (· ≤ pesoMaximoUnitario_g) &&
    !perigoso && !suspeitaFundadaERecusaAbertura

/-- Source: DL 58/2008 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Reading B of n.º 4: only pieces over 40 kg are limited, to three. -/
def obrigadoAceitarLeituraB (pesos : List Nat) : Bool :=
  decide ((pesos.filter (· > pesoMaximoUnitario_g)).length ≤ volumesMaximos)

/-- Four light pieces: reading A lets the operator refuse, reading B does not; one 50 kg piece: the reverse. -/
theorem art11_leituras_diferem :
    obrigadoAceitarDespacho [10000, 10000, 10000, 10000] false false = false ∧
    obrigadoAceitarLeituraB [10000, 10000, 10000, 10000] = true ∧
    obrigadoAceitarDespacho [50000] false false = false ∧
    obrigadoAceitarLeituraB [50000] = true := by decide

/-! ## Art. 12 — storage of baggage -/

/-- Source: DL 58/2008 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Free storage at the destination station: 48 hours from arrival. -/
def horasArmazenagemGratuita : Nat := 48

/-- Source: DL 58/2008 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Storage is charged at the published price once 48 hours since arrival have elapsed. -/
def armazenagemPaga (horasDesdeChegada : Nat) : Bool := horasArmazenagemGratuita ≤ horasDesdeChegada

/-- Source: DL 58/2008 [corpo] art. 12 n.os 2 e 4 (vigor 1900-01-01). Keeping period before sale: 15 days (360 h), reduced to 24 h for perishable goods. -/
def prazoConservacaoHoras (perecivel : Bool) : Nat := if perecivel then 24 else 15 * 24

/-- Source: DL 58/2008 [corpo] art. 12 n.os 3 e 4 (vigor 1900-01-01). The operator may sell uncollected baggage at public auction once the keeping period has elapsed, after notice to the sender or an announcement in a regional newspaper; perishables need no notice. -/
def podeVenderArmazenada (perecivel : Bool) (horasDesdeChegada : Nat) (avisoOuAnuncio : Bool) : Bool :=
  decide (prazoConservacaoHoras perecivel ≤ horasDesdeChegada) && (perecivel || avisoOuAnuncio)

/-- A perishable can be sold (24 h) while its storage is still free (48 h). -/
theorem art12_perecivel_vendido_na_gratuitidade :
    podeVenderArmazenada true 24 false = true ∧ armazenagemPaga 24 = false := by decide

/-! ## Art. 13 — abandoned objects -/

/-- An abandoned good. -/
inductive Abandonado | objeto (perecivel : Bool) | animal
  deriving DecidableEq, Repr

/-- Source: DL 58/2008 [corpo] art. 13 n.os 1 a 4 (vigor 1900-01-01). Abandoned objects are kept at least 30 days (24 h for perishables) and then may be auctioned, after a newspaper announcement and notice to the possessor if identified (perishables: no announcement or notice); animals are not sold but sent to the collection centre of the destination area. -/
def podeVenderAbandonado (b : Abandonado) (horasGuarda : Nat) (anuncio identificado avisado : Bool) : Bool :=
  match b with
  | .animal => false
  | .objeto true => decide (24 ≤ horasGuarda)
  | .objeto false => decide (30 * 24 ≤ horasGuarda) && anuncio && (!identificado || avisado)

/-! ## Art. 16 — refunds and rerouting -/

/-- Source: DL 58/2008 [corpo] art. 16 n.º 2 (vigor 2026-09-06). Maximum share of the fare refunded on an advance cancellation: 75 %. -/
def taxaReembolsoAntecipado : Rate := 75000

/-- Source: DL 58/2008 [corpo] art. 16 n.º 2 (vigor 2026-09-06). Services where an advance refund exists: regional, long-distance and international. -/
def servicoComReembolsoAntecipado : Servico → Bool
  | .regional | .longoCurso | .internacional => true
  | _ => false

/-- Source: DL 58/2008 [corpo] art. 16 n.os 1 e 2 (vigor 2026-09-06). Literal reading (alíneas as alternatives): an advance refund (up to 75 %) is due if requested at least 180 minutes before departure for a reserved-seat service, or at least 30 minutes before for a regional or long-distance service. Otherwise no refund (n.º 1). -/
def reembolsoAntecipadoAlternativo (s : Servico) (reservado : Bool) (minutosAntes : Nat) : Bool :=
  servicoComReembolsoAntecipado s &&
    ((reservado && decide (180 ≤ minutosAntes)) ||
      ((s == .regional || s == .longoCurso) && decide (30 ≤ minutosAntes)))

/-- Source: DL 58/2008 [corpo] art. 16 n.º 2 (vigor 2026-09-06). Special-rule reading: a reserved-seat service always needs 3 hours; the 30-minute deadline applies only to unreserved regional and long-distance services. -/
def reembolsoAntecipadoEspecial (s : Servico) (reservado : Bool) (minutosAntes : Nat) : Bool :=
  servicoComReembolsoAntecipado s &&
    (if reservado then decide (180 ≤ minutosAntes)
     else (s == .regional || s == .longoCurso) && decide (30 ≤ minutosAntes))

/-- Source: DL 58/2008 [corpo] art. 16 n.º 2 (vigor 2026-09-06). Ceiling of the advance refund (10⁻⁵ cent). -/
def tetoReembolsoAntecipado (preco : Cents) : Int := scaled preco taxaReembolsoAntecipado

/-- Finding that depends on the reading: with the alíneas as alternatives, a) is dead for reserved
regional/long-distance services; with a) as the special rule there is no defect. The two differ
exactly for requests 30 to 179 minutes ahead. -/
theorem art16_n2_leituras_diferem (s : Servico) (r : Bool) (m : Nat) :
    reembolsoAntecipadoAlternativo s r m ≠ reembolsoAntecipadoEspecial s r m ↔
      r = true ∧ (s = .regional ∨ s = .longoCurso) ∧ 30 ≤ m ∧ m < 180 := by
  cases s <;> cases r <;>
    simp [reembolsoAntecipadoAlternativo, reembolsoAntecipadoEspecial, servicoComReembolsoAntecipado] <;>
    omega

/-- Finding that depends on the reading: if an international service is never «de longo curso», an
unreserved international ticket can never be refunded in advance, though n.º 2 names international
services. If it can also be «de longo curso», b) covers it and there is no defect. -/
theorem art16_n2_internacional_sem_reserva (m : Nat) :
    reembolsoAntecipadoAlternativo .internacional false m = false ∧
    reembolsoAntecipadoEspecial .internacional false m = false := by
  simp [reembolsoAntecipadoAlternativo, reembolsoAntecipadoEspecial, servicoComReembolsoAntecipado]

/-- Source: DL 58/2008 [corpo] art. 16 n.º 3 (vigor 2026-09-06). Departure-delay threshold: more than 30 minutes for journeys under one hour, more than 60 minutes for journeys of one hour or more. -/
def atrasoPartidaExcessivo (duracaoMin atrasoMin : Nat) : Bool :=
  if duracaoMin < 60 then 30 < atrasoMin else 60 < atrasoMin

/-- Facts of a departure delay. -/
structure AtrasoPartida where
  duracaoMin : Nat
  atrasoMin : Nat
  imputavelOperador : Bool
  escolheuAlternativa : Bool
  embarcou : Bool
  compradoAposDivulgacao : Bool
  deriving Repr

/-- Source: DL 58/2008 [corpo] art. 16 n.os 3, 4 e 7 (vigor 2026-09-06). Full fare refund for a departure delay imputable to the operator above the threshold, unless the passenger chose continuation/rerouting, boarded and started the journey, or bought the ticket after the delay was announced. -/
def direitoReembolsoAtraso (a : AtrasoPartida) : Bool :=
  a.imputavelOperador && atrasoPartidaExcessivo a.duracaoMin a.atrasoMin &&
    !a.escolheuAlternativa && !a.embarcou && !a.compradoAposDivulgacao

/-- The threshold is monotone in the delay. -/
theorem art16_n3_monotono (d a a' : Nat) (h : a ≤ a') (hx : atrasoPartidaExcessivo d a = true) :
    atrasoPartidaExcessivo d a' = true := by
  unfold atrasoPartidaExcessivo at *; split <;> simp_all <;> omega

/-- Source: DL 58/2008 [corpo] art. 16 n.º 8 a) (vigor 2026-09-06). A refund must be requested within 30 days after the delay. -/
def pedidoReembolsoTempestivo (dataAtraso pedido : Date) : Bool := noPrazo pedido (dataAtraso.addDays 30)

/-- Source: DL 58/2008 [corpo] art. 16 n.º 8 b) (vigor 2026-09-06). The refund must be paid within 30 days of the request. -/
def prazoPagamentoReembolso (pedido : Date) : Date := pedido.addDays 30

/-- Source: DL 58/2008 [corpo] art. 16 n.º 10 (vigor 2026-09-06). The operator must communicate continuation/rerouting options within 100 minutes of the scheduled departure of the delayed or cancelled service or of the missed connection. -/
def prazoComunicacaoOpcoesMin : Nat := 100

/-- Source: DL 58/2008 [corpo] art. 16 n.os 11 e 12 (vigor 2026-09-06). Once 100 minutes have elapsed, a passenger who has not continued the journey may contract other public-service rail or bus operators, with documented costs refunded by the operator. -/
def podeContratarOutrosOperadores (minutosDesdePartida : Nat) (prosseguiu : Bool) : Bool :=
  decide (prazoComunicacaoOpcoesMin ≤ minutosDesdePartida) && !prosseguiu

/-- Source: DL 58/2008 [corpo] art. 16 n.os 8 e 13 (vigor 2026-09-06). A refund, any payment, or continuation/rerouting under the article bars further use of the ticket. -/
def tituloUtilizavel (reembolsado pagoOuReencaminhado : Bool) : Bool :=
  !reembolsado && !pagoOuReencaminhado

/-! ## Art. 16-A — compensation of the fare for arrival delays -/

/-- Source: DL 58/2008 [corpo] art. 16-A n.º 2 (vigor 2026-09-06). Compensation rate: 25 % for delays of 60 to 119 minutes, 50 % from 120 minutes, none below 60. -/
def taxaIndemnizacaoAtraso (atrasoMin : Nat) : Rate :=
  if 120 ≤ atrasoMin then 50000 else if 60 ≤ atrasoMin then 25000 else 0

/-- Source: DL 58/2008 [corpo] art. 16-A n.º 4 (vigor 2026-09-06). Fare base for a segment of a ticket for consecutive journeys: the total price in proportion to the distance (integer division). -/
def precoTrajeto (precoTotal : Cents) (distTrajeto distTotal : Nat) : Cents :=
  if distTotal = 0 then precoTotal else precoTotal * distTrajeto / distTotal

/-- Source: DL 58/2008 [corpo] art. 16-A n.º 5 b) (vigor 2026-09-06). No compensation when the amount is 4 € or less. -/
def limiarMinimo : Cents := 400

/-- Facts of an arrival delay. -/
structure CasoIndemnizacao where
  preco : Cents
  atrasoMin : Nat
  imputavel : Bool
  exerceuReembolso : Bool
  informadoAntesCompra : Bool
  causaExcluida : Bool
  deriving Repr

/-- Source: DL 58/2008 [corpo] art. 16-A n.os 1, 2 e 5 (vigor 2026-09-06). Compensation (10⁻⁵ cent) for a delay imputable to the operator or infrastructure manager, when no refund was taken: 25 % / 50 % of the fare actually paid, nil if the passenger was informed before buying, if the operator proves an excluded cause (n.º 5 e)), or if the amount is 4 € or less. -/
def indemnizacaoAtraso (c : CasoIndemnizacao) : Int :=
  let v := scaled c.preco (taxaIndemnizacaoAtraso c.atrasoMin)
  if !c.imputavel || c.exerceuReembolso || c.informadoAntesCompra || c.causaExcluida ||
      v ≤ limiarMinimo * 100000 then 0 else v

/-- Source: DL 58/2008 [corpo] art. 16-A n.º 3 (vigor 2026-09-06). Round trip: each compensable leg is computed on half the price actually paid. -/
def indemnizacaoIdaVolta (precoIdaVolta : Cents) (ida volta : CasoIndemnizacao) : Int :=
  indemnizacaoAtraso { ida with preco := precoIdaVolta / 2 } +
    indemnizacaoAtraso { volta with preco := precoIdaVolta / 2 }

/-- n.º 5 c) (continuation delay under 60 minutes) is already implied by n.º 2. -/
theorem art16A_n5c_implicada (c : CasoIndemnizacao) (h : c.atrasoMin < 60) : indemnizacaoAtraso c = 0 := by
  have : taxaIndemnizacaoAtraso c.atrasoMin = 0 := by
    simp only [taxaIndemnizacaoAtraso]; rw [if_neg (by omega), if_neg (by omega)]
  unfold indemnizacaoAtraso; simp [this, scaled, limiarMinimo]

/-- A fare of 16 € or less never yields the 25 % compensation (25 % of 16 € is exactly 4 €). -/
theorem art16A_banda25_minimo (c : CasoIndemnizacao) (hp : c.preco ≤ 1600)
    (ha : 60 ≤ c.atrasoMin) (hb : c.atrasoMin < 120) : indemnizacaoAtraso c = 0 := by
  have : taxaIndemnizacaoAtraso c.atrasoMin = 25000 := by
    simp only [taxaIndemnizacaoAtraso]; rw [if_neg (by omega), if_pos ha]
  unfold indemnizacaoAtraso; simp only [this, scaled, limiarMinimo]
  have key : ∀ p : Int, p ≤ 1600 → p * 25000 ≤ 400 * 100000 := by intro p hp; omega
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  split
  · rfl
  · rename_i hn; exfalso; apply hn; right; exact key _ hp

/-! ## Art. 17 — delay certificate -/

/-- Source: DL 58/2008 [corpo] art. 17 n.º 1 (vigor 2019-01-01). On request, the operator must give a certificate of the delay when it exceeds one hour or a temporary suppression prevents completing the journey. -/
def direitoDocumentoAtraso (atrasoMin : Nat) (supressaoImpedeConclusao solicitado : Bool) : Bool :=
  solicitado && (decide (60 < atrasoMin) || supressaoImpedeConclusao)

/-- Exactly 60 minutes: compensable under art. 16-A, but no certificate under art. 17. -/
theorem art17_atraso_60_sem_documento :
    taxaIndemnizacaoAtraso 60 = 25000 ∧ direitoDocumentoAtraso 60 false true = false := by decide

/-! ## Art. 20 — children -/

/-- Source: DL 58/2008 [corpo] art. 20 n.º 2 (vigor 2019-01-01). Children up to four years (inclusive reading) travel free if they do not occupy a seat. -/
def criancaGratuita (idade : Nat) (ocupaLugar : Bool) : Bool := decide (idade ≤ 4) && !ocupaLugar

/-- Source: DL 58/2008 [corpo] art. 20 n.º 2 (vigor 2019-01-01). Strict reading: under four years. -/
def criancaGratuitaEstrita (idade : Nat) (ocupaLugar : Bool) : Bool := decide (idade < 4) && !ocupaLugar

theorem art20_leituras (idade : Nat) (o : Bool) :
    criancaGratuita idade o ≠ criancaGratuitaEstrita idade o ↔ idade = 4 ∧ o = false := by
  cases o <;> simp [criancaGratuita, criancaGratuitaEstrita] <;> omega

/-! ## Art. 22 — tickets -/

/-- Source: DL 58/2008 [corpo] art. 22 n.os 2 e 3 (vigor 2019-01-01). A new ticket type is lawful if communicated to the transport authority at least 20 days before its publication and published at least 10 days before entry into force (and it respects the contracts and general rules: `conforme`). -/
def novoTituloConforme (comunicacao divulgacao vigor : Date) (conforme : Bool) : Bool :=
  conforme && decide (comunicacao.toDays + 20 ≤ divulgacao.toDays) &&
    decide (divulgacao.toDays + 10 ≤ vigor.toDays)

theorem art22_antecedencia_total (c d v : Date) (h : novoTituloConforme c d v true = true) :
    c.toDays + 30 ≤ v.toDays := by
  simp [novoTituloConforme] at h; omega

/-! ## Art. 28 — caps on damages for delays and suppressions -/

/-- Source: DL 58/2008 [corpo] art. 28 n.os 2 e 7 (vigor 2015-04-01). Absolute cap for suppression of regional > 50 km or long-distance services: 250 € (base value, indexed yearly). -/
def limiteN2Base : Cents := 25000

/-- Source: DL 58/2008 [corpo] art. 28 n.os 4 e 7 (vigor 2015-04-01). Cap for late delivery of baggage, cars or motorcycles: 100 € (base value, indexed yearly). -/
def limiteN4Base : Cents := 10000

/-- Source: DL 58/2008 [corpo] art. 28 n.os 1 a 3 e 5 (vigor 2015-04-01). Damages (proven by the passenger) for a delay or suppression imputable to the operator or infrastructure manager: suppression of a regional > 50 km or long-distance service is capped at min(100 × fare, 250 € indexed); urban, suburban and regional ≤ 50 km services are capped at 25 × fare; other cases are not capped by this article. -/
def indemnizacaoDanos (s : Servico) (km : Nat) (supressao : Bool) (preco prejuizo : Cents)
    (limiteN2 : Cents := limiteN2Base) : Cents :=
  let longo := s == .longoCurso || (s == .regional && decide (50 < km))
  let curto := s == .urbano || s == .suburbano || (s == .regional && decide (km ≤ 50))
  if longo && supressao then min prejuizo (min (100 * preco) limiteN2)
  else if curto then min prejuizo (25 * preco)
  else prejuizo

/-- Source: DL 58/2008 [corpo] art. 28 n.os 4 e 7 (vigor 2015-04-01). Late delivery of baggage, cars or motorcycles: proven damage up to 100 € (indexed). -/
def indemnizacaoAtrasoBagagem (prejuizo : Cents) (limite : Cents := limiteN4Base) : Cents := min prejuizo limite

/-- Finding that depends on the reading: if «supressão» in art. 28 n.º 2 does not include delays, a
delay on a long-distance service is not capped and the same delay on an urban one is. No defect if
the cap of n.º 2 covers delays too. -/
theorem art28_atraso_longo_curso_sem_teto (km : Nat) (preco prejuizo : Cents) :
    indemnizacaoDanos .longoCurso km false preco prejuizo = prejuizo ∧
    indemnizacaoDanos .urbano km false preco prejuizo ≤ 25 * preco := by
  refine ⟨by simp [indemnizacaoDanos], ?_⟩
  simp [indemnizacaoDanos]; exact Int.min_le_right _ _

/-- Not a finding, only arithmetic: a regional service up to 50 km with a fare of 11 € has a cap
(275 €) above that of a long-distance suppression (250 €). -/
theorem art28_teto_curto_excede_longo :
    indemnizacaoDanos .regional 40 true 1100 100000 = 27500 ∧
    indemnizacaoDanos .regional 60 true 1100 100000 = 25000 := by decide

/-! ## Art. 30 — loss of baggage and vehicles -/

/-- Source: DL 58/2008 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Checked baggage or bicycles are deemed lost if they have not arrived by the end of the 5th day counted from the expected arrival date. -/
def perdaPresumida (chegadaPrevista hoje : Date) (chegou : Bool) : Bool :=
  !chegou && decide ((chegadaPrevista.addDays 5).toDays < hoje.toDays)

/-- Source: DL 58/2008 [corpo] art. 30 n.os 3 e 5 (vigor 1900-01-01). Cap for loss or damage of checked baggage and bicycles: 100 € per kg gross (10 cents per gram) or 1500 € (indexed), whichever is lower. -/
def tetoBagagem (pesoBruto_g : Nat) (limite : Cents := 150000) : Cents := min (10 * (pesoBruto_g : Int)) limite

/-- Source: DL 58/2008 [corpo] art. 30 n.os 3 e 4 (vigor 1900-01-01). Compensation for lost or damaged baggage: proven damage within the cap. -/
def indemnizacaoBagagem (prejuizo : Cents) (pesoBruto_g : Nat) : Cents := min prejuizo (tetoBagagem pesoBruto_g)

/-- Source: DL 58/2008 [corpo] art. 30 n.os 2 e 4 (vigor 1900-01-01). Total or partial loss of cars or motorcycles: proven damage, capped by the commercial value and by the international-transport limit. -/
def indemnizacaoVeiculo (prejuizo valorComercial limiteInternacional : Cents) : Cents :=
  min prejuizo (min valorComercial limiteInternacional)

/-- From 15 kg the 1500 € cap governs. -/
theorem art30_teto_fixo_a_partir_15kg (g : Nat) (h : 15000 ≤ g) : tetoBagagem g = 150000 := by
  unfold tetoBagagem; exact Int.min_eq_right (by omega)

/-! ## Arts. 33, 34-A, 34-B — cooperation and complaints -/

/-- Source: DL 58/2008 [corpo] art. 33 n.º 1 (vigor 2026-09-06). Information requested by the AMT must be supplied within 30 days. -/
def prazoInformacaoAMT (pedido : Date) : Date := pedido.addDays 30

/-- Source: DL 58/2008 [corpo] art. 34-A n.º 1 (vigor 2026-09-06). A complaint mechanism is required for railway undertakings and station managers with more than 10 000 passengers per day on average over a year (`passageirosAno` over `diasAno` days). -/
def obrigadoMecanismoReclamacoes (passageirosAno diasAno : Nat) : Bool :=
  decide (10000 * diasAno < passageirosAno)

/-- Source: DL 58/2008 [corpo] art. 34-A n.º 2 (vigor 2026-09-06). A complaint is in time within 30 days after the incident; the answer is due within 30 days (of its receipt). -/
def reclamacaoTempestiva (incidente apresentacao : Date) : Bool := noPrazo apresentacao (incidente.addDays 30)

/-- Source: DL 58/2008 [corpo] art. 34-A n.º 2 (vigor 2026-09-06). Answer deadline for a complaint. -/
def prazoRespostaReclamacao (rececao : Date) : Date := rececao.addDays 30

/-- Source: DL 58/2008 [corpo] art. 34-B n.º 1 (vigor 2026-09-06). A complaint to the AMT is in time within 30 days of receipt of the rejection (or non-examination) of the initial complaint. -/
def reclamacaoAMTTempestiva (rececaoRejeicao apresentacao : Date) : Bool :=
  noPrazo apresentacao (rececaoRejeicao.addDays 30)

/-- Source: DL 58/2008 [corpo] art. 34-B n.º 2 (vigor 2026-09-06). The AMT acknowledges receipt within 14 days. -/
def prazoAvisoRececaoAMT (rececao : Date) : Date := rececao.addDays 14

/-- Source: DL 58/2008 [corpo] art. 34-B n.º 2 (vigor 2026-09-06). The procedure lasts at most three months from opening, extendable to six months in complex cases. -/
def prazoProcedimentoAMT (abertura : Date) (complexo prorrogado : Bool) : Date :=
  addMonths abertura (if complexo && prorrogado then 6 else 3)

/-! ## Art. 35 — coimas -/

/-- A coima frame in cents. -/
structure Moldura where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Kinds of contra-ordenação in art. 35. -/
inductive Infracao | operadorN1 | operadorOuGestorN2 | passageiroN3 | emergenciaN4
  deriving DecidableEq, Repr

/-- Source: DL 58/2008 [corpo] art. 35 n.os 1 a 4 (vigor 2026-09-06). Frames: operator (n.º 1) and operator or station manager (n.º 2) 2500 € to 15 000 €; passenger duties of art. 6 (n.º 3) 50 € to 250 €; misuse of emergency devices or alarm (n.º 4) 200 € to 1000 €. -/
def moldura : Infracao → Moldura
  | .operadorN1 => ⟨250000, 1500000⟩
  | .operadorOuGestorN2 => ⟨250000, 1500000⟩
  | .passageiroN3 => ⟨5000, 25000⟩
  | .emergenciaN4 => ⟨20000, 100000⟩

/-- Source: DL 58/2008 [corpo] art. 35 n.º 1 (vigor 2026-09-06). Articles of the decree whose breach is an operator contra-ordenação under n.º 1 (alíneas a) to f), h) to j)). -/
def artigoN1 : String → Bool
  | "4" | "5" | "12" | "13" | "15" | "16" | "16-A" | "17" | "7-A" | "22" | "23"
  | "32" | "32-A" | "32-B" | "33" | "3 n.º 3" => true
  | _ => false

/-- Source: DL 58/2008 [corpo] art. 35 n.º 2 a), e) (vigor 2026-09-06). Articles of the decree whose breach is a contra-ordenação of the operator or station manager under n.º 2. -/
def artigoN2 : String → Bool
  | "3-B" | "34-A" | "34-B" => true
  | _ => false

/-- Source: DL 58/2008 [corpo] art. 35 n.º 6 (vigor 2026-09-06). Attempt and negligence are always punishable, with both bounds halved. -/
def molduraAplicavel (i : Infracao) (tentativaOuNegligencia : Bool) : Moldura :=
  let m := moldura i
  if tentativaOuNegligencia then ⟨m.min / 2, m.max / 2⟩ else m

theorem art35_molduras_coerentes (i : Infracao) (t : Bool) :
    (molduraAplicavel i t).min ≤ (molduraAplicavel i t).max := by
  cases i <;> cases t <;> decide

/-! ## Art. 37 — allocation of the coimas -/

/-- Source: DL 58/2008 [corpo] art. 37 (vigor 2015-04-01). Shares (milli-percent): State 60 %, entity that drew up the report 10 %, entity applying the coima 30 %. -/
def partilhaCoima (coima : Cents) : Int × Int × Int :=
  (scaled coima 60000, scaled coima 10000, scaled coima 30000)

theorem art37_partilha_total (c : Cents) :
    (partilhaCoima c).1 + (partilhaCoima c).2.1 + (partilhaCoima c).2.2 = scaled c 100000 := by
  simp [partilhaCoima, scaled]; omega

/-! ## Art. 42 — entry into force -/

/-- Publication of DL 58/2008 (Diário da República n.º 60/2008, Série I, 2008-03-26). -/
def publicacao : Date := ⟨2008, 3, 26⟩

/-- Source: DL 58/2008 [corpo] art. 42 (vigor 1900-01-01). The decree enters into force 30 days after publication. -/
def entradaEmVigor : Date := publicacao.addDays 30

theorem art42_data : entradaEmVigor = ⟨2008, 4, 25⟩ := by decide +kernel

end Law.Acts.DL_58_2008.P007
