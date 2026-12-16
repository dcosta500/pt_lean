import Law.Common

/-!
# DL 84/2019 (execution of the 2019 State Budget), batch 027: arts. 103 to 143

## Articles formalized
art. 103 (2019 direct award of medical services up to the EU thresholds for social security, ADSE and INMLCF; extra
acts of contracted experts deemed awarded when the contract is under 12 500 €; extension to other technicians only
with prior authorization), 106 (PSI payable until 2019-12-31 to whoever proves having the holder in charge),
107 (FGADM recovery in up to 48 monthly instalments with default interest, board authorization), 109 (IGCP prior
appraisal: single operation > 500 000 € or yearly accumulated debt > 1 250 000 €), 110 (quarterly guarantee report
by day 10 of the following month), 111 (monthly loan registration by day 10; prior authorization for reimbursable
national financing with a performance prize), 113 (2019 FAMI/FSI Treasury operations up to 35 000 000 €, regularized
by the end of 2019), 114 (CEDIC projections due 15 September 2019), 115 (unity of treasury: 2019 dispensations,
IGCP dispensation of at most two years requested within 30 days of publication, reporting still due, income handed
over by the end of the following month), 116 (credit-card payments only with the «Tesouro Português» card; IGCP
one-month deadline), 120 (monthly report by day 10, compiled to DGO by day 15; municipal dispensation from the
available-funds map), 121 (SIGO: day 8 monthly; day 30 after the quarter, art. 34 EPR excepted; end of the month after
the quarter), 122 (MS institutions: day 10 / day 15; 10 % retention, restored in full, or 90 % if repeated),
123 (regions: day 15 monthly; end of the month after the quarter), 125 (local subsector deadlines), 126 (social
security deadlines: day 7, day 18, end of month after the quarter, 31 January / 31 July), 128 and 129 (60 days after
entry into force; 2020-02-28), 132 (prior payment; LOE art. 6 n.os 7 and 9 off when the semester total is ≤ 1 000 €;
only for uses of more than 50 % of the area), 134 (DGTF report by 2019-06-30), 136 (2019 onerosity charge capped at
60 000 000 €), 139 (DGTF parecer on renewal of 1990–2005 leases; files sent 90 days before the opposition window),
141 (market consultation: DGTF site, ≥ 10 working days, no art. 36 dispensation in 2019, n.º 4 dispensations, n.º 5
exclusion), 143 (AMA favourable parecer within 20 days, prior communication to DGTF, nullity).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates milli-percent. Thresholds of other acts (EU thresholds, default-interest rate) and
  judgments ("devidamente fundamentadas", "condições mais favoráveis", pareceres, despachos) are inputs.
* "até ao dia d do mês seguinte" is the date d of the next calendar month (December rolls into January of the next
  year); "até ao final do mês seguinte" is the last day of that month; quarters end in months 3, 6, 9, 12.
  "nos 10 dias subsequentes ao período" (art. 125 n.os 4, 5) is quarter end + 10 days.
* Entry into force is the day after publication (art. 211, read this session): 2019-06-29.
* Art. 109 n.º 2: "que ultrapassem em cada ano o montante acumulado de endividamento" is read as: the year's
  accumulated borrowing including this operation exceeds 1 250 000 €.
* Art. 122 n.os 5–6: 10 % retention is kept exact (`scaled`), and the 90 % restoration exact on that, so a repeated
  failure costs exactly 1 % of the monthly transfer (`n6_perda_reiterada_1pct`).
* Art. 132 n.º 3: "mais de 50 %" is strict; at exactly 50 % the conditions of n.os 1 and 2 do not apply.
* Art. 116 n.º 5 "um mês": same day of the next month, clamped to that month's last day.
* Art. 141 n.º 2: working days are counted by the caller (holidays are outside this text).

## Notes (not findings)
* Art. 134 n.º 1: the 2019-06-30 deadline falls one day after the decree's entry into force (`n134_prazo_um_dia`).
* Art. 115 n.º 6: the request window closes 2019-07-28 (`n115_6_prazo`).
* Art. 109: a 500 000 € operation can still need appraisal through n.º 2 (`n109_n2_apanha_pequena`).
* Art. 125 n.º 7 lets DGO/DGAL ask additional information from "entidades constantes do n.º 4", which lists only
  the freguesias; probably a numbering slip (n.º 3 lists all local entities). Kept as written; organisational.
* Art. 132 n.º 3 second clause ("área inferior") repeats the first; the exact-50 % case is covered by "exclusivamente".
* Art. 114 n.º 3 writes "ICGP" for IGCP (typo).
* Arts. 103 n.º 1, 106, 113, 114, 115 n.os 4 and 10, 134, 136, 141 n.º 3 are limited by their text to 2019; encoded
  with the year/date as stated rather than triaged, since they carry a decidable rule.

## Findings
None.

## Left out
Art. 103 n.º 4 (avença contracts allowed, no condition); 110 a), 111 n.º 1 a) and n.º 2 (prior information,
despacho content); 114 n.os 1, 3 to 5 (objectives, IGCP/DGO competences); 115 n.os 2, 3, 7, 10 to 13 (sanctions by
reference, competences, liability); 116 n.os 2 to 4, 6, 7 (only as Bool inputs where decidable); 121 n.os 1, 4, 6;
122 n.os 1, 3; 123 c), e) and n.º 2, 125 n.os 1 b) c), 2, 6 to 8 (reporting without own deadline); 126 n.º 2 a);
132 n.os 4, 5; 134 n.os 2, 3; 141 n.º 1 (publication venue).
-/

namespace Law.Acts.DL_84_2019.P027

open Law

/-! ## Calendar helpers -/

/-- Publication date of DL 84/2019 (DB header: Diário da República n.º 122/2019, Série I de 2019-06-28). -/
def publicacao : Date := ⟨2019, 6, 28⟩

/-- Source: DL 84/2019 [decreto] art. 211 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaVigor : Date := publicacao.addDays 1

/-- Month following (y, m). -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month following month `m` of year `y`. -/
def diaMesSeguinte (y m d : Nat) : Date := let p := mesSeguinte y m; ⟨p.1, p.2, d⟩

/-- Last day of the month following month `m` of year `y`. -/
def fimMesSeguinte (y m : Nat) : Date := let p := mesSeguinte y m; ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Last month of quarter `q` (1..4). -/
def mesFimTrimestre (q : Nat) : Nat := 3 * q

/-- Last day of quarter `q` of year `y`. -/
def fimTrimestre (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Same day of the next month, clamped to the month's last day. -/
def umMesDepois (t : Date) : Date :=
  let p := mesSeguinte t.y t.m
  ⟨p.1, p.2, min t.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Art. 103 -/

/-- Entities of art. 103 n.os 1–2. -/
inductive Entidade103 where
  /-- social security institutions, for incapacity verification / occupational disease systems (n.º 1) -/
  | segurancaSocial
  /-- ADSE, for medical boards and home verification of sickness (n.º 2) -/
  | adse
  /-- INMLCF (n.º 2) -/
  | inmlcf
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 103 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 103 n.º 2
(vigor 1900-01-01). Direct award of medical services in the 2019 economic year, up to the EU thresholds, for the
listed entities and purposes. -/
def ajusteDireto103 (e : Entidade103) (finalidadePrevista : Bool) (ano : Nat) (valor limiarEuropeu : Cents) : Bool :=
  (e != .outra) && finalidadePrevista && ano == 2019 && decide (valor ≤ limiarEuropeu)

/-- Source: DL 84/2019 [decreto] art. 103 n.º 3 (vigor 1900-01-01). Extra medical acts by currently contracted
experts are deemed lawfully awarded when the contract value is under 12 500 €. -/
def adjudicadoPorLei103 (peritoJaContratado : Bool) (atosPraticados atosContratados : Nat) (valorContrato : Cents) :
    Bool :=
  peritoJaContratado && decide (atosContratados < atosPraticados) && decide (valorContrato < 1250000)

/-- Source: DL 84/2019 [decreto] art. 103 n.º 5 (vigor 1900-01-01). The article extends to the other technicians of
special-education-allowance teams only with prior authorization of the finance / public administration member. -/
def extensaoTecnicos103 (equipaEducacaoEspecial autorizacaoPrevia : Bool) : Bool :=
  equipaEducacaoEspecial && autorizacaoPrevia

theorem n103_3_fronteira (a c : Nat) (h : c < a) :
    adjudicadoPorLei103 true a c 1250000 = false ∧ adjudicadoPorLei103 true a c 1249999 = true := by
  simp [adjudicadoPorLei103, h]

/-! ## Art. 106 -/

/-- Source: DL 84/2019 [decreto] art. 106 (vigor 1900-01-01). Until 2019-12-31 the PSI may be paid to a natural or
legal person proving the holder is in its charge; the routes of DL 126-A/2017 art. 36 n.os 1–2 (an input) remain. -/
def pagavelATerceiro106 (data : Date) (comprovaCargo viaArt36 : Bool) : Bool :=
  viaArt36 || (comprovaCargo && decide (data ≤ ⟨2019, 12, 31⟩))

/-! ## Art. 107 -/

/-- Source: DL 84/2019 [decreto] art. 107 (vigor 1900-01-01). Instalment plan in FGADM recovery (subrogated fund):
authorized by the IGFSS board, at most 48 monthly instalments, bearing the default-interest rate on State debts. -/
def planoValido107 (subrogado autorizacaoConselho : Bool) (prestacoes : Nat) (taxaJuro taxaMoraEstado : Rate) :
    Bool :=
  subrogado && autorizacaoConselho && decide (1 ≤ prestacoes) && decide (prestacoes ≤ 48) &&
    decide (taxaJuro = taxaMoraEstado)

/-! ## Art. 109 -/

/-- Source: DL 84/2019 [decreto] art. 109 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 109 n.º 2
(vigor 1900-01-01). IGCP prior appraisal of a financing operation of an autonomous service/fund or EPR: amount
> 500 000 €, or the year's accumulated borrowing (including this operation) > 1 250 000 €. -/
def apreciacaoPrevia109 (sfaOuEPR : Bool) (montante acumuladoAnteriorAno : Cents) : Bool :=
  sfaOuEPR && (decide (50000000 < montante) || decide (125000000 < acumuladoAnteriorAno + montante))

theorem n109_n2_apanha_pequena : apreciacaoPrevia109 true 50000000 100000000 = true := by decide

theorem n109_pequena_isolada (m a : Cents) (hm : m ≤ 50000000) (ha : a + m ≤ 125000000) :
    apreciacaoPrevia109 true m a = false := by
  simp only [apreciacaoPrevia109]
  simp only [Cents] at *
  have h1 : ¬ ((50000000 : Int) < m) := by omega
  have h2 : ¬ ((125000000 : Int) < a + m) := by omega
  simp [h1, h2]

/-! ## Arts. 110 and 111 -/

/-- Source: DL 84/2019 [decreto] art. 110 b) (vigor 1900-01-01). Quarterly report to DGTF of guaranteed operations:
by day 10 of the month following the quarter. -/
def prazo110 (y q : Nat) : Date := diaMesSeguinte y (mesFimTrimestre q) 10

/-- Source: DL 84/2019 [decreto] art. 111 n.º 1 b) (vigor 1900-01-01). Monthly registration with DGO of loans and
other active operations: by day 10 of the following month. -/
def prazo111 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 84/2019 [decreto] art. 111 n.º 3 (vigor 1900-01-01). Reimbursable, nationally funded financing that
may carry a performance prize (even awarded after repayment) needs prior finance + sectoral authorization. -/
def concessaoPermitida111 (reembolsavel financiamentoNacional premioRealizacao despachoPrevio : Bool) : Bool :=
  !(reembolsavel && financiamentoNacional && premioRealizacao) || despachoPrevio

theorem n110_q4_ano_seguinte : prazo110 2019 4 = ⟨2020, 1, 10⟩ := by decide +kernel

/-! ## Art. 113 -/

/-- Source: DL 84/2019 [decreto] art. 113 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 113 n.º 3
(vigor 1900-01-01). SGMAI specific Treasury operations for FAMI/FSI payments in 2019: total up to 35 000 000 €,
regularized on the Commission's payment and by the end of the 2019 budget year. -/
def operacao113Regular (ano : Nat) (total : Cents) (regularizacao : Date) : Bool :=
  ano == 2019 && decide (total ≤ 3500000000) && decide (regularizacao ≤ ⟨2019, 12, 31⟩)

/-! ## Art. 114 -/

/-- Source: DL 84/2019 [decreto] art. 114 n.º 2 (vigor 1900-01-01). Entities under treasury unity communicate the
projected CEDIC investments to 31 December by 15 September (of 2019). -/
def prazoCEDIC114 : Date := ⟨2019, 9, 15⟩

/-- Source: DL 84/2019 [decreto] art. 114 n.º 2 (vigor 1900-01-01). Timely CEDIC communication. -/
def comunicacaoTempestiva114 (data : Date) : Bool := decide (data ≤ prazoCEDIC114)

/-! ## Art. 115 -/

/-- 2019 dispensations from treasury unity, art. 115 n.º 4 a) to j) (scope limits of each alínea are inputs). -/
inductive Dispensa115 where
  | escolasNaoSuperior | servicosExternosMNE | servicosExternosMDN | art29n3DL133 | scml | cgaProtocolo
  | portugalCapitalVentures | flad | cplEnsinoSuperiorHerancas | instituicoesCreditoSignificativas
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 115 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 115 n.º 5
(vigor 1900-01-01). Whether an entity is dispensed from treasury unity on `hoje`: a listed 2019 category, or an IGCP
dispensation (exceptional, reasoned, on request) for at most two years from its start. -/
def dispensado115 (hoje : Date) (categoria : Option Dispensa115) (dispensaIGCP : Option (Date × Nat)) : Bool :=
  (categoria.isSome && hoje.y == 2019) ||
  (match dispensaIGCP with
   | some (inicio, anos) => decide (anos ≤ 2) && decide (inicio ≤ hoje) &&
       decide (hoje < (⟨inicio.y + anos, inicio.m, inicio.d⟩ : Date))
   | none => false)

/-- Source: DL 84/2019 [decreto] art. 115 n.º 6 (vigor 1900-01-01). The n.º 5 request is sent to IGCP within 30
days of publication. -/
def prazoPedido115 : Date := publicacao.addDays 30

/-- Source: DL 84/2019 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 115 n.º 8
(vigor 1900-01-01). Quarterly reporting on DGO online services is due from the art. 141 LOE entities other than
non-reclassified public entities, and a dispensation from treasury unity does not exempt from it. -/
def reporteObrigatorio115 (entidadeArt141 naoReclassificada _dispensado : Bool) : Bool :=
  entidadeArt141 && !naoReclassificada

/-- Source: DL 84/2019 [decreto] art. 115 n.º 9 (vigor 1900-01-01). Income earned outside treasury unity (in breach
or under dispensation) is handed to the central treasury by the end of the month after it was obtained. -/
def prazoEntregaRendimentos115 (obtido : Date) : Date := fimMesSeguinte obtido.y obtido.m

theorem n115_6_prazo : prazoPedido115 = ⟨2019, 7, 28⟩ := by decide +kernel

theorem n115_8_dispensa_nao_isenta (e n : Bool) :
    reporteObrigatorio115 e n true = reporteObrigatorio115 e n false := rfl

theorem n115_5_max_dois_anos (h : Date) (i : Date) :
    dispensado115 h none (some (i, 3)) = false := by
  simp [dispensado115]

/-! ## Art. 116 -/

/-- Source: DL 84/2019 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 116 n.º 2
(vigor 1900-01-01). A payment by an entity under treasury unity is admissible: a credit-card payment only with the
«Tesouro Português» card; when that card gives more favourable terms it must be the means used. -/
def pagamentoAdmissivel116 (unidadeTesouraria cartaoCredito cartaoTesouro maisFavoravel : Bool) : Bool :=
  !unidadeTesouraria || ((!cartaoCredito || cartaoTesouro) && (!maisFavoravel || cartaoTesouro))

/-- Source: DL 84/2019 [decreto] art. 116 n.º 5 (vigor 1900-01-01). IGCP provides the card within at most one
month of the request. -/
def prazoCartao116 (pedido : Date) : Date := umMesDepois pedido

/-! ## Arts. 120 to 126 -/

/-- Source: DL 84/2019 [decreto] art. 120 n.º 1 (vigor 1900-01-01). Monthly registration of available funds,
commitments, payables and arrears: by day 10 of the following month, irrespective of arrears. -/
def prazo120 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 84/2019 [decreto] art. 120 n.º 4 (vigor 1900-01-01). ACSS, DGAL, IGFSS and the regional subsector send
the compiled information to DGO by day 15 of the same month. -/
def prazoCompilado120 (y m : Nat) : Date := diaMesSeguinte y m 15

/-- Source: DL 84/2019 [decreto] art. 120 n.º 2 (vigor 1900-01-01). Municipalities and parishes that met LOE art. 88
n.º 56 and are excluded from Lei 8/2012 and DL 127/2012 need not send the available-funds map via SIIAL (they still
report arrears). Returns (map due, arrears due). -/
def obrigacoesAutarquia120 (cumpriuArt88n56 excluidaLei8_2012 excluidaDL127_2012 : Bool) : Bool × Bool :=
  (!(cumpriuArt88n56 && excluidaLei8_2012 && excluidaDL127_2012), true)

/-- Source: DL 84/2019 [decreto] art. 121 n.º 2 (vigor 1900-01-01). SFA register budget execution and changes in
SIGO by day 8 of the following month. -/
def prazo121n2 (y m : Nat) : Date := diaMesSeguinte y m 8

/-- Source: DL 84/2019 [decreto] art. 121 n.º 3 (vigor 1900-01-01). Quarterly execution report by day 30 of the
month after the quarter; not required from the art. 34 entities (`none`). -/
def prazo121n3 (art34 : Bool) (y q : Nat) : Option Date :=
  if art34 then none else some (diaMesSeguinte y (mesFimTrimestre q) 30)

/-- Source: DL 84/2019 [decreto] art. 121 n.º 5 (vigor 1900-01-01). Quarterly analytic trial balance by the end of
the month after the quarter. -/
def prazo121n5 (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 84/2019 [decreto] art. 122 n.º 2 (vigor 1900-01-01). MS monthly accounts to ACSS by day 10 of the
following month. -/
def prazo122n2 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 84/2019 [decreto] art. 122 n.º 4 (vigor 1900-01-01). ACSS forwards SNS execution to DGO by day 15. -/
def prazo122n4 (y m : Nat) : Date := diaMesSeguinte y m 15

/-- Source: DL 84/2019 [decreto] art. 122 n.º 5 (vigor 1900-01-01). Retention on information failure: 10 % of the
monthly transfer (exact, units of 10⁻⁵ cent), in the following month. -/
def retencao122 (incumprimento : Bool) (transferenciaMensal : Cents) : Int :=
  if incumprimento then scaled transferenciaMensal 10000 else 0

/-- Source: DL 84/2019 [decreto] art. 122 n.º 6 (vigor 1900-01-01). Restored amount (units of 10⁻¹⁰ cent): all of
the retention, or 90 % if the failure is repeated. -/
def reposicao122 (reiterado : Bool) (retido : Int) : Int :=
  if reiterado then retido * 90000 else retido * 100000

/-- Permanent loss (units of 10⁻¹⁰ cent) after n.os 5–6. -/
def perda122 (reiterado : Bool) (t : Cents) : Int :=
  retencao122 true t * 100000 - reposicao122 reiterado (retencao122 true t)

theorem n6_perda_reiterada_1pct (t : Cents) : perda122 true t = scaled t 1000 * 100000 := by
  simp only [perda122, retencao122, reposicao122, scaled, if_true]
  simp only [Cents] at *
  omega

theorem n6_sem_perda_primeira (t : Cents) : perda122 false t = 0 := by
  simp [perda122, retencao122, reposicao122]

/-- Source: DL 84/2019 [decreto] art. 123 n.º 1 b) (vigor 1900-01-01). Regions: monthly budget execution to DGO by
day 15 of the following month. -/
def prazo123b (y m : Nat) : Date := diaMesSeguinte y m 15

/-- Source: DL 84/2019 [decreto] art. 123 n.º 1 d) (vigor 1900-01-01). Regions: reclassified entities, by the end of
the month after the quarter. -/
def prazo123d (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 84/2019 [decreto] art. 125 n.º 1 d) (vigor 1900-01-01). FSM education expense statement: at the end
of June and of December. -/
def datasFSM125 (y : Nat) : List Date := [⟨y, 6, 30⟩, ⟨y, 12, 31⟩]

/-- Source: DL 84/2019 [decreto] art. 125 n.º 3 (vigor 1900-01-01). Local-subsector commitments and arrears, monthly
by day 10 of the following month. -/
def prazo125n3 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 84/2019 [decreto] art. 125 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 125 n.º 5
(vigor 1900-01-01). Parishes' cash flows and intermunicipal entities' loans/debt: within 10 days after the quarter. -/
def prazo125n4n5 (y q : Nat) : Date := (fimTrimestre y q).addDays 10

/-- Source: DL 84/2019 [decreto] art. 126 n.º 1 (vigor 1900-01-01). Social security bodies to IGFSS: by the 7th day
of the following month. -/
def prazo126n1 (y m : Nat) : Date := diaMesSeguinte y m 7

/-- Source: DL 84/2019 [decreto] art. 126 n.º 2 b) (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 126 n.º 2
c) (vigor 1900-01-01). IGFSS monthly execution (day 18 of the following month) and quarterly execution (day 18 of
the month after the quarter). -/
def prazo126bc (y mesReferencia : Nat) : Date := diaMesSeguinte y mesReferencia 18

/-- Source: DL 84/2019 [decreto] art. 126 n.º 2 d) (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 126 n.º 2
f) (vigor 1900-01-01). Annual forecast and debt/assets (Reg. 1222/2004): end of the month after the quarter. -/
def prazo126df (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 84/2019 [decreto] art. 126 n.º 2 e) (vigor 1900-01-01). Debt and assets (Reg. 3605/93): by 31 January
and 31 July. -/
def datas126e (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

theorem diaMesSeguinte_mono (y m : Nat) {d1 d2 : Nat} (h : d1 ≤ d2) :
    diaMesSeguinte y m d1 ≤ diaMesSeguinte y m d2 := by
  show Date.key _ ≤ Date.key _
  simp only [Date.key, diaMesSeguinte]
  omega

/-- Monthly chain: bodies → IGFSS (day 7), art. 120 registration (day 10), compiled to DGO (day 15),
IGFSS monthly execution (day 18). -/
theorem n126_cadeia (y m : Nat) :
    prazo126n1 y m ≤ prazo120 y m ∧ prazo120 y m ≤ prazoCompilado120 y m ∧
    prazoCompilado120 y m ≤ prazo126bc y m :=
  ⟨diaMesSeguinte_mono y m (by decide), diaMesSeguinte_mono y m (by decide),
   diaMesSeguinte_mono y m (by decide)⟩

theorem n125_q4 : prazo125n4n5 2019 4 = ⟨2020, 1, 10⟩ := by decide +kernel

/-! ## Arts. 128 and 129 -/

/-- Source: DL 84/2019 [decreto] art. 128 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 129 a)
(vigor 1900-01-01). Budgeted amounts sent within 60 days of entry into force. -/
def prazoVerbas128_129 : Date := entradaVigor.addDays 60

/-- Source: DL 84/2019 [decreto] art. 128 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 129 b)
(vigor 1900-01-01). Execution (and, art. 129, estimated exemptions for victims) sent by 2020-02-28. -/
def prazoExecucao128_129 : Date := ⟨2020, 2, 28⟩

theorem n128_prazo_verbas : prazoVerbas128_129 = ⟨2019, 8, 28⟩ := by decide +kernel

/-! ## Art. 132 -/

/-- Source: DL 84/2019 [decreto] art. 132 n.º 3 (vigor 1900-01-01). The art. 132 conditions apply only to short uses
by a third party of more than 50 % of the useful area. -/
def abrangido132 (areaUsada areaUtil : Nat) : Bool := decide (areaUtil < 2 * areaUsada)

/-- Source: DL 84/2019 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 132 n.º 3
(vigor 1900-01-01). The counterpart is paid before the use begins (when n.º 3 applies). -/
def pagamentoConforme132 (areaUsada areaUtil : Nat) (pagamento inicioUtilizacao : Date) (documentado : Bool) : Bool :=
  !abrangido132 areaUsada areaUtil || (decide (pagamento < inicioUtilizacao) && documentado)

/-- Source: DL 84/2019 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 132 n.º 3
(vigor 1900-01-01). LOE art. 6 n.os 7 and 9 apply unless the semester total of n.º 7 b)–e) counterparts is ≤ 1 000 €,
and only for uses of more than 50 % of the area. -/
def aplicaLOE6n7n9 (areaUsada areaUtil : Nat) (totalSemestre : Cents) : Bool :=
  abrangido132 areaUsada areaUtil && decide (100000 < totalSemestre)

theorem n132_metade_fora (a : Nat) (t : Cents) : aplicaLOE6n7n9 a (2 * a) t = false := by
  simp [aplicaLOE6n7n9, abrangido132]

/-! ## Arts. 134 and 136 -/

/-- Source: DL 84/2019 [decreto] art. 134 n.º 1 (vigor 1900-01-01). Report to DGTF on lease and durable-use revenue
of real estate by 2019-06-30. -/
def prazo134 : Date := ⟨2019, 6, 30⟩

theorem n134_prazo_um_dia : entradaVigor.addDays 1 = prazo134 := by decide +kernel

/-- Source: DL 84/2019 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 136 n.º 2
(vigor 1900-01-01). Onerosity applied in 2019 to Armed Forces operational properties; the 2019 charge cannot exceed
60 000 000 €. -/
def encargoAdmissivel136 (ano : Nat) (encargo : Cents) : Bool :=
  ano != 2019 || decide (encargo ≤ 6000000000)

/-! ## Art. 139 -/

/-- Source: DL 84/2019 [decreto] art. 139 n.º 1 (vigor 1900-01-01). Renewal of a lease for public services signed by
the State or an institute between 1990 and 2005 needs a DGTF parecer unless one was requested in earlier years. -/
def exigeParecer139 (anoCelebracao : Nat) (estadoOuInstituto pedidoAnterior : Bool) : Bool :=
  estadoOuInstituto && decide (1990 ≤ anoCelebracao) && decide (anoCelebracao ≤ 2005) && !pedidoAnterior

/-- Source: DL 84/2019 [decreto] art. 139 n.º 2 (vigor 1900-01-01). The lease is sent to DGTF 90 days before the
start of the period for opposing renewal. -/
def prazoEnvio139 (inicioOposicao : Date) : Date := subDays inicioOposicao 90

/-! ## Art. 141 -/

/-- Source: DL 84/2019 [decreto] art. 141 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 141 n.º 2
(vigor 1900-01-01). A DL 280/2007 art. 35 market consultation is regular: announced on the DGTF site, with at least
10 working days for proposals. -/
def consultaRegular141 (anuncioDGTF : Bool) (diasUteisPropostas : Nat) : Bool :=
  anuncioDGTF && decide (10 ≤ diasUteisPropostas)

/-- Source: DL 84/2019 [decreto] art. 141 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 141 n.º 4
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 141 n.º 5 (vigor 1900-01-01). Whether a market consultation is
required: not for requests dispensed under DL 280/2007 art. 32 n.os 1–2 before DL 33/2018 (n.º 5); not when the
counterparty is the State, an institute, a local authority or an SEE company, or the property is contiguous (n.º 4);
otherwise required, with the art. 36 dispensation unavailable in 2019 (n.º 3). -/
def consultaExigida141 (ano : Nat) (dispensadoArt32AntesDL33 contraparteSetorPublico contiguo dispensaArt36 : Bool) :
    Bool :=
  if dispensadoArt32AntesDL33 then false
  else if contraparteSetorPublico || contiguo then false
  else !(dispensaArt36 && ano != 2019)

theorem n141_3_sem_dispensa_2019 : consultaExigida141 2019 false false false true = true := by decide

/-! ## Art. 143 -/

/-- Source: DL 84/2019 [decreto] art. 143 n.º 1 (vigor 1900-01-01). AMA issues its parecer within 20 days. -/
def prazoParecerAMA143 (pedido : Date) : Date := pedido.addDays 20

/-- Source: DL 84/2019 [decreto] art. 143 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 143 n.º 2
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 143 n.º 4 (vigor 1900-01-01). Concluding, renewing or ending a
lease of a public-service counter is null unless announced beforehand to DGTF and preceded by AMA's favourable
parecer (no tacit approval is provided). -/
def atoNulo143 (postoAtendimento comunicacaoDGTF parecerFavoravel : Bool) : Bool :=
  postoAtendimento && !(comunicacaoDGTF && parecerFavoravel)

theorem n143_silencio_nulo (c : Bool) : atoNulo143 true c false = true := by
  simp [atoNulo143]

end Law.Acts.DL_84_2019.P027
