import Law.Common

/-!
# Portaria 38/2021 (taxas de carbono sobre viagens marítimas e aéreas), part 7

## Articles formalized
Corpo: 5 (exemptions from the maritime carbon tax and the 50 % «turnaround» reduction), 7 (immediate liquidation;
3-day deadline to deliver the passenger movement, with the fallback invoice on IMO capacity), 8 (75 % / 25 % split
of the maritime revenue; transfer to the municipality by day 8 of the following month), 9 (the two air carbon taxes
and their boundary at 19 seats), 10 (definitions used to classify flights, passengers and consumers), 11 (objective
incidence of both air taxes), 14 (exemptions from each air tax), 16 (collection moment, 15th-day reporting,
end-of-month self-assessed payment, upward-only correction by ANAC, 3 % ANAC fee), 18 (revenue of the Fundo
Ambiental, monthly transfer by day 15 of the month after payment, net of the 3 % fee).
Triaged: 22 (one-off study due 30 September 2022, spent).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 1 % = 1000); percentage shares are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent), since the Portaria does not say how to round.
* The € 2 per passenger amount comes from art. 4 n.º 2 (outside this batch), defined locally with its own Source line.
* Art. 5 n.º 1 b) and c) are ship-level exemptions whose conditions ("tempo estritamente necessário",
  "não fazendo outra operação de serviço") are `Bool` inputs; failing them removes the exemption for the call.
  Children under 2 (n.º 1 a)) and crew (n.º 2) are not counted as taxable passengers. The 50 % reduction of n.º 3
  applies to the tax that remains after the exemptions.
* Art. 7 n.º 3: delivery «no prazo de 3 (três) dias após a escala do navio de passageiros» is read
  as delivery on or before the call date + 3 days; otherwise the authority invoices on the ship's
  IMO passenger capacity. The contraordenação is out of scope.
* Art. 9 / 11: tax a) applies to tickets for commercial air transport on fossil-powered aircraft departing Portugal
  "não enquadradas no âmbito da alínea seguinte", i.e. aircraft with more than 19 passenger seats; tax b) applies to
  every flight (commercial or not, with or without passengers, art. 10 c)) on fossil-powered aircraft of up to 19
  seats departing Portugal. Hybrid aircraft are read as "movidas a energia fóssil"; only fully electric ones are not.
* Art. 16 / 18: the "mês seguinte" deadlines are computed from the flight month (reporting, payment) and from the
  actual payment date (transfer to the Fundo Ambiental). Art. 16 n.º 7 is encoded as allowing ANAC to correct only
  upwards and only within the LGT period (a `Bool` input).

## Theorems
* `taxaMaritima_turnaround_metade`, `faturaCapacidade_nao_inferior`: the reduction halves exactly; a late delivery
  never lowers the invoiced base when declared passengers do not exceed capacity.
* `afetacaoMaritima_total`, `afetacaoAerea_total`: the shares exhaust the revenue (8 n.º 1 a) is revoked).
* `taxaA_taxaB_exclusivas`, `voo_fossil_comercial_uma_taxa`: the two air taxes never overlap and every commercial
  fossil-powered departure from Portugal falls under exactly one of them.
* `isencaoEletrica_redundante`: art. 14 n.º 2 a) never changes the outcome, since art. 11 n.º 3 already confines
  tax b) to fossil-powered aircraft.
* `prazoFundoAmbiental_max`: any payment made on time is transferred to the Fundo Ambiental by day 15 of the second
  month after the flight at the latest.

## Notes (not findings)
* Art. 5 n.º 2 cites "a transmissão devida do movimento de passageiros referida no artigo 6.º" and art. 8 n.º 2 the
  "pagamento referido no artigo 6.º"; the current art. 6 is about the final purchaser bearing the tax. The passenger
  movement is in art. 7 n.º 3 and the payment is read as the payment of the tax (art. 7 n.º 1 / art. 6 n.º 1). Neither
  slip removes a rule: crew are exempt either way, and the transfer deadline still runs from a payment.
* Art. 14 n.º 2 a) (fully electric aircraft) is redundant with art. 11 n.º 3 (see `isencaoEletrica_redundante`).
* Art. 14 n.º 1 c) only adds flights from the Autonomous Regions to the mainland; flights into the Regions are
  already exempt under b). Flights from the Regions abroad remain taxed (policy, not an error).

## Findings
None.

## Left out
Art. 7 n.º 2 (requisition procedure), art. 10 a), b), e)-h) (descriptive definitions with no
decidable content beyond what is encoded), art. 16 n.os 6, 8, 9 and art. 18 n.º 1 (competences,
enforcement titles).
-/

namespace Law.Acts.Portaria_38_2021.P007

open Law

/-! ## Month arithmetic -/

/-- Year and month of the month following that of `t`. -/
def mesSeguinte (t : Date) : Nat × Nat := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)

/-- Day `d` of the month following that of `t`. -/
def diaDoMesSeguinte (t : Date) (d : Nat) : Date := ⟨(mesSeguinte t).1, (mesSeguinte t).2, d⟩

/-- Last day of the month following that of `t`. -/
def ultimoDiaMesSeguinte (t : Date) : Date :=
  ⟨(mesSeguinte t).1, (mesSeguinte t).2, Date.daysInMonth (mesSeguinte t).1 (mesSeguinte t).2⟩

/-! ## Maritime carbon tax -/

/-- Source: Portaria 38/2021 [corpo] art. 4 n.º 2 (vigor 1900-01-01). € 2 per passenger in transit, disembarking
or embarking. -/
def taxaPorPassageiro : Cents := 200

/-- Source: Portaria 38/2021 [corpo] art. 5 n.º 3 (vigor 1900-01-01). 50 % reduction for «turnaround» calls. -/
def reducaoTurnaround : Rate := 50000

/-- One call of a passenger ship at a national port. -/
structure Escala where
  /-- 5 n.º 1 b): entered exclusively to change crew or land the sick or dead. -/
  soMudancaTripulacaoOuDoentes : Bool
  /-- 5 n.º 1 b): stayed only the time strictly necessary. -/
  tempoEstritamenteNecessario : Bool
  /-- 5 n.º 1 c): called to land castaways, crew or passengers in danger or needing rescue. -/
  arribadaSocorro : Bool
  /-- 5 n.º 1 c): no other service operation was carried out. -/
  semOutraOperacao : Bool
  /-- 5 n.º 1 d): ro-ro passenger ship (DL 93/2020). -/
  roroPassageiros : Bool
  /-- 5 n.º 1 e): river passenger transport. -/
  fluvial : Bool
  /-- 5 n.º 3: «turnaround» operation. -/
  turnaround : Bool
  /-- Passengers in transit, disembarking or embarking (crew are never counted, 5 n.º 2). -/
  passageiros : Nat
  /-- Of whom children under 2 (5 n.º 1 a)). -/
  criancasMenos2 : Nat

/-- Source: Portaria 38/2021 [corpo] art. 5 n.º 1 b) a e) (vigor 1900-01-01). Ship-level exemptions of the call. -/
def escalaIsenta (e : Escala) : Bool :=
  (e.soMudancaTripulacaoOuDoentes && e.tempoEstritamenteNecessario) ||
  (e.arribadaSocorro && e.semOutraOperacao) || e.roroPassageiros || e.fluvial

/-- Source: Portaria 38/2021 [corpo] art. 5 n.º 1 a) e n.º 2 (vigor 1900-01-01). Taxable passengers: children
under 2 excluded; crew are never in the passenger count. -/
def passageirosTributaveis (e : Escala) : Nat := e.passageiros - e.criancasMenos2

/-- Source: Portaria 38/2021 [corpo] art. 5 n.º 1-3 (vigor 1900-01-01). Tax due for a call, in cents: zero if the
call is exempt, otherwise € 2 per taxable passenger, reduced by 50 % for «turnaround». -/
def taxaMaritima (e : Escala) : Cents :=
  if escalaIsenta e then 0
  else
    let base := taxaPorPassageiro * (passageirosTributaveis e : Int)
    if e.turnaround then base * (100000 - reducaoTurnaround) / 100000 else base

theorem taxaMaritima_turnaround_metade (e : Escala) (h : escalaIsenta e = false) (ht : e.turnaround = true) :
    taxaMaritima e = 100 * (passageirosTributaveis e : Int) := by
  simp only [taxaMaritima, h, ht, taxaPorPassageiro, reducaoTurnaround]
  simp only [Bool.false_eq_true, ↓reduceIte]
  unfold Cents Rate
  omega

theorem taxaMaritima_nao_negativa (e : Escala) : 0 ≤ taxaMaritima e := by
  unfold taxaMaritima taxaPorPassageiro reducaoTurnaround Cents Rate
  split
  · omega
  · dsimp only
    split <;> omega

/-- Source: Portaria 38/2021 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Last day to deliver the passenger movement:
3 days after the call. -/
def prazoEntregaMovimento (escala : Date) : Date := escala.addDays 3

/-- Source: Portaria 38/2021 [corpo] art. 7 n.º 1 e n.º 3 (vigor 1900-01-01). Number of passengers on which the tax,
liquidated immediately after the service, is invoiced: the declared movement if delivered within 3 days of the call,
otherwise the ship's passenger capacity in the IMO register. -/
def baseFaturacao (escala : Date) (entrega : Option Date) (declarados capacidadeIMO : Nat) : Nat :=
  match entrega with
  | some d => if d ≤ prazoEntregaMovimento escala then declarados else capacidadeIMO
  | none => capacidadeIMO

theorem faturaCapacidade_nao_inferior (escala : Date) (entrega : Option Date) (declarados cap : Nat)
    (h : declarados ≤ cap) : declarados ≤ baseFaturacao escala entrega declarados cap := by
  unfold baseFaturacao
  split
  · split <;> omega
  · exact h

/-- Source: Portaria 38/2021 [corpo] art. 8 n.º 1 (vigor 2022-03-11). Share of the port authority (b)) and of the
municipality of the terminal (c)); a) is revoked. -/
def quotaAutoridadePortuaria : Rate := 75000
/-- Source: Portaria 38/2021 [corpo] art. 8 n.º 1 c) (vigor 2022-03-11). Municipality share. -/
def quotaMunicipio : Rate := 25000

theorem afetacaoMaritima_total (receita : Cents) :
    scaled receita quotaAutoridadePortuaria + scaled receita quotaMunicipio = scaled receita 100000 := by
  unfold scaled quotaAutoridadePortuaria quotaMunicipio; omega

/-- Source: Portaria 38/2021 [corpo] art. 8 n.º 2 (vigor 2022-03-11). Deadline for the port authority to transfer
the municipality share: day 8 of the month after the payment (no cativação, retenção or compensação). -/
def prazoTransferenciaMunicipio (pagamento : Date) : Date := diaDoMesSeguinte pagamento 8

/-! ## Air carbon taxes -/

/-- Propulsion of the aircraft; only `eletrica` is not "movida a energia fóssil". -/
inductive Propulsao | fossil | hibrida | eletrica
  deriving DecidableEq, Repr

/-- Source: Portaria 38/2021 [corpo] art. 11 n.º 1 e n.º 3 (vigor 2023-07-01). Aircraft moved by fossil energy. -/
def movidaEnergiaFossil : Propulsao → Bool
  | .eletrica => false
  | _ => true

/-- A flight. -/
structure Voo where
  partidaPT : Bool
  propulsao : Propulsao
  /-- Maximum passenger capacity of the aircraft. -/
  lugares : Nat
  /-- Art. 10 f), i): operated against remuneration or other consideration. -/
  remunerado : Bool

/-- Source: Portaria 38/2021 [corpo] art. 10 i) e j) (vigor 2023-07-29). A flight is commercial iff remunerated;
otherwise non-commercial. -/
def Voo.comercial (v : Voo) : Bool := v.remunerado

/-- Source: Portaria 38/2021 [corpo] art. 10 d) (vigor 2023-07-29). Passenger: carried with the carrier's or
operator's consent, crew and operation staff excluded. -/
def ePassageiro (consentimento tripulacaoOuOperacao : Bool) : Bool := consentimento && !tripulacaoOuOperacao

/-- Source: Portaria 38/2021 [corpo] art. 10 c) (vigor 2023-07-29). Who is a "consumidor de viagens aéreas" for tax
b): passenger, charterer or owner of a fossil-powered aircraft of up to 19 seats departing Portugal; the owner also when
flying it himself as crew on a non-commercial flight without passengers. -/
def consumidorViagensAereas (v : Voo) (passageiro fretador proprietario : Bool) : Bool :=
  movidaEnergiaFossil v.propulsao && decide (v.lugares ≤ 19) && v.partidaPT &&
    (passageiro || fretador || proprietario)

/-- Source: Portaria 38/2021 [corpo] art. 9 b) e art. 11 n.º 3 (vigor 2023-07-01). Tax b) applies to every flight,
commercial or not, departing Portugal, on a fossil-powered aircraft of up to 19 seats. -/
def incidenciaTaxaB (v : Voo) : Bool :=
  v.partidaPT && movidaEnergiaFossil v.propulsao && decide (v.lugares ≤ 19)

/-- Source: Portaria 38/2021 [corpo] art. 9 a) e art. 11 n.os 1-2 (vigor 2023-07-01). Tax a) applies to any legal
transaction (purchase, package, bonus or prize) giving a passenger a ticket for commercial air transport on a
fossil-powered aircraft departing Portugal, not falling under tax b). -/
def incidenciaTaxaA (v : Voo) (tituloAPassageiro : Bool) : Bool :=
  tituloAPassageiro && v.comercial && v.partidaPT && movidaEnergiaFossil v.propulsao && !incidenciaTaxaB v

theorem taxaA_taxaB_exclusivas (v : Voo) (t : Bool) :
    ¬ (incidenciaTaxaA v t = true ∧ incidenciaTaxaB v = true) := by
  unfold incidenciaTaxaA; cases incidenciaTaxaB v <;> simp

theorem voo_fossil_comercial_uma_taxa (v : Voo) (hp : v.partidaPT = true)
    (hf : movidaEnergiaFossil v.propulsao = true) (hc : v.comercial = true) :
    (incidenciaTaxaA v true = true) ≠ (incidenciaTaxaB v = true) := by
  unfold incidenciaTaxaA; cases h : incidenciaTaxaB v <;> simp [hp, hf, hc]

/-- Ticket-level facts relevant to the art. 14 n.º 1 exemptions. -/
structure Titulo where
  criancaMenos2 : Bool
  destinoRA : Bool
  partidaRA : Bool
  destinoPT : Bool
  aterragemForcada : Bool
  servicoPublico : Bool

/-- Source: Portaria 38/2021 [corpo] art. 14 n.º 1 (vigor 2023-07-01). Exemptions from tax a). -/
def isentoTaxaA (t : Titulo) : Bool :=
  t.criancaMenos2 || t.destinoRA || (t.destinoPT && t.partidaRA) || t.aterragemForcada || t.servicoPublico

/-- Flight-level facts relevant to the art. 14 n.º 2 exemptions. -/
structure FactosIsencaoB where
  servicoPublico : Bool
  vooEstado : Bool
  vooInstrucao : Bool
  emergenciaMedicaSIEM : Bool
  buscaSalvamento : Bool
  descolagemAposAterragemForcada : Bool

/-- Source: Portaria 38/2021 [corpo] art. 14 n.º 2 (vigor 2023-07-01). Exemptions from tax b). -/
def isentoTaxaB (v : Voo) (f : FactosIsencaoB) : Bool :=
  !movidaEnergiaFossil v.propulsao || f.servicoPublico || f.vooEstado || f.vooInstrucao ||
    f.emergenciaMedicaSIEM || f.buscaSalvamento || f.descolagemAposAterragemForcada

/-- Source: Portaria 38/2021 [corpo] art. 11 n.º 1 e art. 14 n.º 1 (vigor 2023-07-01). Tax a) is due on a ticket. -/
def devidaTaxaA (v : Voo) (t : Titulo) : Bool := incidenciaTaxaA v true && !isentoTaxaA t

/-- Source: Portaria 38/2021 [corpo] art. 11 n.º 3 e art. 14 n.º 2 (vigor 2023-07-01). Tax b) is due on a flight. -/
def devidaTaxaB (v : Voo) (f : FactosIsencaoB) : Bool := incidenciaTaxaB v && !isentoTaxaB v f

/-- The electric-aircraft exemption is redundant: dropping it never changes whether tax b) is due. -/
theorem isencaoEletrica_redundante (v : Voo) (f : FactosIsencaoB) :
    devidaTaxaB v f = (incidenciaTaxaB v && !(f.servicoPublico || f.vooEstado || f.vooInstrucao ||
      f.emergenciaMedicaSIEM || f.buscaSalvamento || f.descolagemAposAterragemForcada)) := by
  unfold devidaTaxaB isentoTaxaB incidenciaTaxaB
  cases hp : v.propulsao <;> simp [movidaEnergiaFossil, Bool.or_assoc]

/-! ## Collection, reporting and payment of the air taxes -/

/-- Source: Portaria 38/2021 [corpo] art. 16 n.º 4 (vigor 2023-07-01). Last day to report the data to ANAC: the
15th day of the month after the flight. -/
def prazoComunicacaoANAC (voo : Date) : Date := diaDoMesSeguinte voo 15

/-- Source: Portaria 38/2021 [corpo] art. 16 n.º 5 (vigor 2023-07-01). Last day to pay the self-assessed tax to
ANAC: the last day of the month after the flight. -/
def prazoEntregaANAC (voo : Date) : Date := ultimoDiaMesSeguinte voo

/-- Source: Portaria 38/2021 [corpo] art. 16 n.os 1-3 (vigor 2023-07-01). Moment of collection: tax a) when the
ticket is issued, tax b) after the flight; both become due only after the flight. -/
inductive MomentoCobranca | emissaoTitulo | aposVoo
  deriving DecidableEq, Repr

/-- Source: Portaria 38/2021 [corpo] art. 16 n.os 1-2 (vigor 2023-07-01). Collection moment by tax. -/
def momentoCobranca (taxaA : Bool) : MomentoCobranca := if taxaA then .emissaoTitulo else .aposVoo

/-- Source: Portaria 38/2021 [corpo] art. 16 n.º 7 (vigor 2023-07-01). ANAC may correct the liquidation only
upwards, within the LGT periods. -/
def podeCorrigir (liquidado devido : Cents) (dentroPrazoLGT : Bool) : Bool :=
  dentroPrazoLGT && decide (liquidado < devido)

/-- Source: Portaria 38/2021 [corpo] art. 16 n.º 10 (vigor 2023-07-01). ANAC fee for managing collection: 3 %. -/
def comparticipacaoANAC : Rate := 3000

/-- Source: Portaria 38/2021 [corpo] art. 18 n.os 1-2 (vigor 2023-07-01). Share of the Fundo Ambiental: the
revenue net of the 3 % ANAC fee. -/
def quotaFundoAmbiental : Rate := 100000 - comparticipacaoANAC

theorem afetacaoAerea_total (receita : Cents) :
    scaled receita comparticipacaoANAC + scaled receita quotaFundoAmbiental = scaled receita 100000 := by
  unfold scaled quotaFundoAmbiental comparticipacaoANAC; omega

/-- Source: Portaria 38/2021 [corpo] art. 18 n.º 2 (vigor 2023-07-01). Last day for ANAC to transfer the revenue to
the Fundo Ambiental: day 15 of the month after the art. 16 n.º 5 payment. -/
def prazoTransferenciaFA (pagamento : Date) : Date := diaDoMesSeguinte pagamento 15

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- A payment made by the art. 16 n.º 5 deadline is transferred to the Fundo Ambiental, at the latest, by day 15 of
the second month after the flight. -/
theorem prazoFundoAmbiental_max (voo pag : Date) (hv : voo.m ≤ 12) (hp : pag.valid = true)
    (h : pag ≤ prazoEntregaANAC voo) :
    prazoTransferenciaFA pag ≤ diaDoMesSeguinte (ultimoDiaMesSeguinte voo) 15 := by
  have h31 := daysInMonth_le (mesSeguinte voo).1 (mesSeguinte voo).2
  have hd31 := daysInMonth_le pag.y pag.m
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hp
  obtain ⟨⟨⟨hp1, hp2⟩, hp3⟩, hp4⟩ := hp
  revert h h31
  simp only [prazoTransferenciaFA, prazoEntregaANAC, ultimoDiaMesSeguinte, diaDoMesSeguinte, mesSeguinte,
    LE.le, Date.key]
  intro h h31
  split at h <;> split <;> split <;> simp_all <;> omega

end Law.Acts.Portaria_38_2021.P007
