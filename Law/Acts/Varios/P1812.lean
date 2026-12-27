import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios — batch 1812

## Articles formalized
* DL 16/2016 [corpo] art. 17 (Fundo Azul transitional rules: start of work, financing start, set-up costs).
* Portaria 160-B/2022 [decreto] arts. 3, 5 (reduced ISP rates for petrol and diesel, one-week effects window).
* DL 111/2005 [corpo] arts. 7, 13 (documents for immediate incorporation; follow-up within one day).
* DL 125/2006 [corpo] arts. 11, 22 (online incorporation deadlines; four-month experimental period).
* DL 266/2007 [decreto] arts. 2, 3, 4, 8, 24, 29 (asbestos: definitions, notification, exposure limit,
  fibre counting, work authorisation, entry into force).
* DL 192/2015 [decreto] art. 16 (SNC-AP regulation deadlines).
* DL 54/2024 [decreto] arts. 5, 10, 12, 28 (extinction of the ARS: assets, staff lists, staff on leave,
  statute amendments).
* Portaria 224/2015 [decreto] arts. 5, 10, 13, 16, 17 (medicine prescription limits, prescriber
  authentication, validity, pharmacy access, dispensing limits).

Triaged: Portaria 160-B/2022 art. 2 (`data-gap`: the formulas of the annex are "ver documento original").

## Modelling choices and readings
* Periods are computed on `Law.Date`, and the last day counts. A period for an act moves its end to
  a working day; advance notices (DL 266/2007 arts. 3, 24), validities (Portaria 224/2015 art. 13)
  and the experimental period (DL 125/2006 art. 22 n.º 1) do not move.
* Registry periods. DL 125/2006 art. 15 sends to the Código do Registo Comercial, and its art. 115
  to the rules of the land registry: days are consecutive and an end on a Saturday, Sunday or
  holiday moves to the next working day (Código do Registo Predial art. 155 n.ºs 2, 3). So art. 11
  n.ºs 2 to 5. The period of art. 11 n.ºs 3, 4 runs from the confirmation of payment;
  `docsEntregues` says whether the documents were delivered, and their date is not an input.
* DL 111/2005 art. 13 n.ºs 1, 2 ("vinte e quatro horas"): a period of one day ("É havido como prazo
  de um ou dois dias o designado por 24 ou 48 horas", Código do Registo Predial art. 155 n.º 1;
  Código Civil art. 279 d)), counted by the same rules, since the registry service does these steps.
  The other reading: 24 hours on the clock.
* DL 111/2005 art. 7 n.º 2 (five working days): counted from the declaration, the day not being
  said.
* Administrative procedure, working days (CPA art. 87 c)): DL 54/2024 art. 10 n.º 2 (nominal lists,
  20 days) and Portaria 224/2015 art. 10 n.º 3 (certificate of a professional order, a public
  association, 30 days). The other reading: consecutive days (21 October 2024 for the lists).
* Other periods for an act are consecutive days, the end moving from a Sunday or holiday (Código
  Civil art. 279 b), e)): DL 16/2016 art. 17 n.º 1, DL 192/2015 art. 16, DL 54/2024 arts. 5 n.º 4
  and 28 n.º 4.
* DL 125/2006 art. 22: after the four months the pilot services keep the regime with no despacho;
  only the extension to other services needs one ("a extensão do regime a outros serviços depende de
  despacho do Ministro da Justiça"). The other reading: after the experimental period no service,
  pilot or not, has the regime without a despacho.
* DL 266/2007 art. 24 n.ºs 4, 5: the authorisation has the time limits written in it (both inputs)
  and a revocation counts from its day.
* Month periods use `Law.Prazos.addMonths` (same day k months later, clamped to the month's last
  day).
* Entry-into-force dates read from the DB: DL 16/2016 art. 18 (day after publication on 2016-03-09);
  DL 125/2006 art. 23 (2006-06-30); DL 266/2007 art. 29 (30 days after publication on 2007-07-24);
  DL 54/2024 art. 30 (first working day of the month after publication on 2024-09-06, i.e. Tuesday
  2024-10-01; only the weekday is checked here). DL 192/2015 fixes no day of entry into force (art.
  18 only sets "produção de efeitos"), so it is the 5th day after publication on 2015-09-11,
  2015-09-16 (Lei 74/98 art. 2 n.º 2), the publication taken as made available on its date (n.º 4).
* Judgment facts ("se para tal forem necessários", "aumento significativo da exposição", "situações
  excecionais e mediante justificação", "quantidades adequadas") are `Bool` inputs.
* DL 266/2007: lengths/widths of fibres in nanometres; concentrations in fibres per m³
  (0,01 f/cm³ = 10 000 f/m³). The 8-hour time-weighted average of art. 2 e) is Σ cᵢ·tᵢ / 480 min, with
  unsampled minutes counting as zero exposure. Art. 8 n.º 2 is read as defining the set of fibres that
  *must* be counted; before 2029-12-21 fibres narrower than 0,2 µm are not mandatory.
* Portaria 224/2015 art. 13 n.º 5 ("contam-se a partir do dia seguinte"): a 30-day validity ends on
  prescription date + 30; a 12-month validity ends on the day corresponding to the prescription date
  12 months later.
* Portaria 224/2015 art. 5 n.º 8 b): "as embalagens necessárias para garantir o tratamento durante
  12 meses" is a `Bool` input (whether the quantity is what 12 months of treatment need). The facts
  of n.º 9 are inputs of each line, and count only through `excecao9`, so only for tabela n.º 1.

## Theorems
* `inicioTrabalhos_antes_financiamento` (DL 16/2016 art. 17 n.ºs 1/4).
* `isp2022_coerente_com_2018` (Portaria 160-B/2022 art. 3: the stated reductions are exactly the
  difference between the Portaria 301-A/2018 rates and the new ones); `efeitos_sete_dias`.
* `prazoRegisto_rapido_iff` (DL 125/2006 art. 11 n.ºs 3/4).
* `razao_redundante_fibras_estreitas`, `fibras_finas_so_desde_2029` (DL 266/2007 art. 8 n.º 2).
* `conjuge_alinea_c_so_entre_12_e_24` (DL 54/2024 art. 12 n.º 2 b)/c)).
* `num_medicamentos_redundante` (Portaria 224/2015 art. 5 n.º 4 a)), `unitaria_esgota_receita`,
  `excecao9_alonga_validade`, `fallback_dispensa_igual_limite_linha` (art. 17 n.º 6 vs art. 5 n.ºs 4/6).

## Findings
None.

## Notes (not findings)
* Portaria 160-B/2022 art. 3 measures the reductions "face ao valor constante na Portaria n.º 301-A/2018";
  the arithmetic matches that Portaria's art. 2 rates (€ 526,64 and € 343,15) exactly.
* Portaria 160-B/2022 art. 5 limits the whole Portaria to 2022-06-20 … 2022-06-26 (spent).
* DL 192/2015 art. 16 n.º 4 counts its 180 days from publication, n.ºs 1–3 from entry into force;
  the different triggers are harmless.
* Portaria 224/2015 art. 5 n.º 4 a): the cap of four distinct medicines adds nothing to the cap of four
  packages in total (`num_medicamentos_redundante`); "em receitas distintas" reads oddly next to "uma
  única receita" but changes no number.
* DL 125/2006 art. 22 n.º 1 and DL 16/2016 art. 17 n.ºs 1, 3 are spent transitional rules
  (formalized anyway).

## Left out
Lists of documents/elements without decidable condition (DL 266/2007 art. 3 n.º 2, art. 24 n.º 2
contents), DL 54/2024 art. 28 n.ºs 1–3 (organisational).
-/

namespace Law.Acts.Varios.P1812
open Law
open Law.Prazos (addMonths fimDoPrazo fimDiasUteis emFalta passaFimNoRegisto)

/-! ## DL 16/2016 art. 17 -/

/-- Source: DL 16/2016 [corpo] art. 18 (vigor 1900-01-01). Entry into force on the day after publication (DR n.º 48/2016 of 2016-03-09). -/
def dl16_vigor : Date := Date.addDays ⟨2016, 3, 9⟩ 1

/-- Last day for the Fund's structures to start work: 60 days after entry into force, passed from a
Sunday or holiday.
Source: DL 16/2016 [corpo] art. 17 n.º 1 (vigor 2021-12-31). -/
def fundoPrazoInicio : Date := fimDoPrazo dl16_vigor 60

/-- Source: DL 16/2016 [corpo] art. 17 n.º 1 (vigor 2021-12-31). The structures start work within the 60 days following entry into force. -/
def fundoInicioTrabalhosOk (inicio : Date) : Bool :=
  dl16_vigor ≤ inicio && inicio ≤ fundoPrazoInicio

/-- Source: DL 16/2016 [corpo] art. 17 n.º 4 (vigor 2021-12-31). The Fund finances entities, projects or activities from 2017-01-01. -/
def fundoInicioFinanciamento : Date := ⟨2017, 1, 1⟩

/-- Source: DL 16/2016 [corpo] art. 17 n.º 4 (vigor 2021-12-31). Whether the Fund may finance on date `d`. -/
def fundoPodeFinanciar (d : Date) : Bool := fundoInicioFinanciamento ≤ d

/-- Source: DL 16/2016 [corpo] art. 17 n.º 3 (vigor 2021-12-31). Preparatory acts of the financing
procedures are launched up to the date financing starts, that date included. -/
def preparatoriosTempestivos (lancamento : Date) : Bool := lancamento ≤ fundoInicioFinanciamento

/-- An act launched on 1 January 2017 is still in time. -/
example : [1, 2].map (fun d => preparatoriosTempestivos ⟨2017, 1, d⟩) = [true, false] := by
  decide +kernel

/-- Who bears an expense. -/
inductive Pagador | dgpm | fundo
  deriving DecidableEq, Repr

/-- Source: DL 16/2016 [corpo] art. 17 n.º 5 (vigor 2021-12-31). Preparatory and installation costs are borne by the DGPM budget; reimbursement by the Fund is possible only once it is operating. -/
def encargoInstalacao (fundoEmFuncionamento reembolsoDecidido : Bool) : Pagador :=
  if fundoEmFuncionamento && reembolsoDecidido then .fundo else .dgpm

example : fundoPrazoInicio = ⟨2016, 5, 9⟩ := by decide +kernel

/-- Any start of work timely under n.º 1 precedes the start of financing under n.º 4. -/
theorem inicioTrabalhos_antes_financiamento (inicio : Date)
    (h : fundoInicioTrabalhosOk inicio = true) : inicio < fundoInicioFinanciamento := by
  have hk : fundoPrazoInicio.key = 20160509 := by decide +kernel
  simp only [fundoInicioTrabalhosOk, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 : inicio.key ≤ fundoPrazoInicio.key := h.2
  show inicio.key < fundoInicioFinanciamento.key
  simp only [fundoInicioFinanciamento, Date.key] at *
  omega

/-! ## Portaria 160-B/2022 arts. 3 and 5 -/

/-- Fuels covered. -/
inductive Combustivel | gasolina | gasoleo
  deriving DecidableEq, Repr

/-- Source: Portaria 301-A/2018 [corpo] art. 2 n.ºs 1-2 (vigor 1900-01-01). ISP rates (cents per 1000 l): petrol € 526,64; diesel € 343,15. -/
def isp2018 : Combustivel → Cents
  | .gasolina => 52664
  | .gasoleo => 34315

/-- Source: Portaria 160-B/2022 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Stated reductions (cents per 1000 l): petrol € 213,50; diesel € 180,35. -/
def reducao2022 : Combustivel → Cents
  | .gasolina => 21350
  | .gasoleo => 18035

/-- Source: Portaria 160-B/2022 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Fixed ISP rates (cents per 1000 l), continent: petrol € 313,14; diesel € 162,80. -/
def isp2022 : Combustivel → Cents
  | .gasolina => 31314
  | .gasoleo => 16280

/-- Source: Portaria 160-B/2022 [decreto] art. 5 (vigor 1900-01-01). In force on 2022-06-20, effects until 2022-06-26 (inclusive). -/
def emEfeitos (d : Date) : Bool := (⟨2022, 6, 20⟩ : Date) ≤ d && d ≤ (⟨2022, 6, 26⟩ : Date)

/-- Source: Portaria 160-B/2022 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Rate applicable under this Portaria on date `d` (none outside the art. 5 window). -/
def taxaISP (c : Combustivel) (d : Date) : Option Cents :=
  if emEfeitos d then some (isp2022 c) else none

/-- The reductions stated in art. 3 are exactly the gap to the Portaria 301-A/2018 rates. -/
theorem isp2022_coerente_com_2018 (c : Combustivel) : isp2018 c - reducao2022 c = isp2022 c := by
  cases c <;> decide

/-- The effects window lasts seven days. -/
theorem efeitos_sete_dias :
    ((List.range 400).filter (fun k => emEfeitos (Date.addDays ⟨2022, 1, 1⟩ k))).length = 7 := by
  decide

/-! ## DL 111/2005 arts. 7 and 13 -/

/-- Facts about an immediate incorporation. -/
structure Constituicao where
  depositoJaEfectuado : Bool
  /-- "nos casos e termos em que a lei o permite" -/
  entregaNosCofresPermitida : Bool
  entradasEmEspecie : Bool
  entradasImoveis : Bool
  declaracaoInicioEntregue : Bool
  deriving Repr

/-- How the cash contributions are secured. -/
inductive ModoEntradas | jaDepositadas | depositoCincoDiasUteis | cofresAteFimPrimeiroExercicio
  deriving DecidableEq, Repr

/-- Source: DL 111/2005 [corpo] art. 7 n.º 2 (vigor 2011-04-06). Admissible declarations on cash contributions: deposit within 5 working days, or delivery to the company's coffers by the end of the first financial year where the law allows it. -/
def modoAdmissivel (c : Constituicao) : ModoEntradas → Bool
  | .jaDepositadas => c.depositoJaEfectuado
  | .depositoCincoDiasUteis => !c.depositoJaEfectuado
  | .cofresAteFimPrimeiroExercicio => !c.depositoJaEfectuado && c.entregaNosCofresPermitida

/-- The deposit declared under n.º 2 is timely when made by the last of five working days, counted
from the declaration.
Source: DL 111/2005 [corpo] art. 7 n.º 2 (vigor 2011-04-06). -/
def depositoTempestivo (declaracao deposito : Date) : Bool :=
  decide (deposito ≤ fimDiasUteis declaracao 5)

/-- Source: DL 111/2005 [corpo] art. 7 n.ºs 3-4 (vigor 2011-04-06). Extra documents: ROC report for in-kind contributions; for real estate the matrix situation, licence (when required), technical file (when required) and absence of pre-emption. -/
def documentosExtra (c : Constituicao) (licencaExigivel fichaExigivel : Bool) : List String :=
  (if c.entradasEmEspecie then ["relatorio ROC (CSC art. 28)"] else []) ++
  (if c.entradasImoveis then
    ["situacao matricial"] ++ (if licencaExigivel then ["licenca de utilizacao/construcao"] else []) ++
    (if fichaExigivel then ["ficha tecnica"] else []) ++ ["inexistencia de preferencia legal"]
   else [])

/-- Source: DL 111/2005 [corpo] art. 7 n.ºs 6-7 (vigor 2011-04-06). Interested parties who do not deliver the start-of-activity declaration are warned to deliver it at the competent service. -/
def advertenciaDevida (c : Constituicao) : Bool := !c.declaracaoInicioEntregue

/-- Last day for the follow-up steps and for sending the company file: "vinte e quatro horas" is one
day, passed from a Saturday, Sunday or holiday.
Source: DL 111/2005 [corpo] art. 13 n.º 1, n.º 2 (vigor 2008-12-31).
Source: DL 224/1984 [decreto] art. 155 n.º 1, n.º 3 (vigor 2013-09-01). -/
def prazoDiligencias (conclusao : Date) : Date := passaFimNoRegisto (conclusao.addDays 1)

/-- A step taken on `diligencia` is timely.
Source: DL 111/2005 [corpo] art. 13 n.º 1, n.º 2 (vigor 2008-12-31). -/
def diligenciasTempestivas (conclusao diligencia : Date) : Bool :=
  decide (diligencia ≤ prazoDiligencias conclusao)

/-- A company incorporated on Friday, 13 March 2026: the steps may be taken on Monday the 16th, and
a deposit declared that day is timely up to Friday the 20th. -/
example : [16, 17].map (fun d => diligenciasTempestivas ⟨2026, 3, 13⟩ ⟨2026, 3, d⟩) =
      [true, false] ∧
    [20, 21].map (fun d => depositoTempestivo ⟨2026, 3, 13⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 111/2005 [corpo] art. 13 n.º 3 (vigor 2008-12-31). The file is sent to the registry only when electronic access to the company's information is not guaranteed. -/
def remessaPastaDevida (acessoElectronico : Bool) : Bool := !acessoElectronico

/-! ## DL 125/2006 arts. 11 and 22 -/

/-- Missing documents are timely up to 5 days after the invitation, the end passed from a Saturday,
Sunday or holiday.
Source: DL 125/2006 [corpo] art. 11 n.º 2 (vigor 2024-04-04). -/
def docsEmFaltaTempestivos (convite envio : Date) : Bool :=
  decide (envio ≤ passaFimNoRegisto (convite.addDays 5))

/-- Source: DL 125/2006 [corpo] art. 11 n.ºs 3-4 (vigor 2024-04-04). Registration period from payment confirmation: 5 days for a model pact without special authorisations, 10 days otherwise. -/
def prazoRegisto (pactoModelo autorizacoesEspeciais : Bool) : Nat :=
  if pactoModelo && !autorizacoesEspeciais then 5 else 10

/-- Last day to register, from the confirmation of payment, passed from a Saturday, Sunday or
holiday.
Source: DL 125/2006 [corpo] art. 11 n.º 3, n.º 4 (vigor 2024-04-04). -/
def fimPrazoRegisto (pactoModelo autorizacoesEspeciais : Bool) (pagamento : Date) : Date :=
  passaFimNoRegisto (pagamento.addDays (prazoRegisto pactoModelo autorizacoesEspeciais))

/-- On the day `hoje`, with the documents delivered, the period has run without registration, and
the reasons for the delay are to be notified.
Source: DL 125/2006 [corpo] art. 11 n.º 3, n.º 4, n.º 5 (vigor 2024-04-04). -/
def notificaAtraso (pactoModelo autorizacoesEspeciais docsEntregues : Bool) (pagamento hoje : Date)
    (registo : Option Date) : Bool :=
  docsEntregues &&
    emFalta (fimPrazoRegisto pactoModelo autorizacoesEspeciais pagamento) hoje registo

/-- Payment confirmed on Monday, 9 March 2026, model pact: the 5th day is Saturday the 14th, so the
registration may be made on Monday the 16th and the delay exists from the 17th. Documents asked for
on the 9th may also be sent on the 16th. -/
example : [15, 16, 17].map (fun d =>
      notificaAtraso true false true ⟨2026, 3, 9⟩ ⟨2026, 3, d⟩ none) = [false, false, true] ∧
    [16, 17].map (fun d => docsEmFaltaTempestivos ⟨2026, 3, 9⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 125/2006 [corpo] art. 11 n.º 7 (vigor 2024-04-04). Non-completion imputable to the applicant ends the right to the pre-reserved firm. -/
def firmaCaduca (concluido imputavelRequerente : Bool) : Bool := !concluido && imputavelRequerente

theorem prazoRegisto_rapido_iff (m a : Bool) :
    prazoRegisto m a = 5 ↔ (m = true ∧ a = false) := by
  cases m <;> cases a <;> decide

/-- Source: DL 125/2006 [corpo] art. 23 (vigor 1900-01-01). Entry into force on 2006-06-30 (general rule). -/
def dl125_vigor : Date := ⟨2006, 6, 30⟩

/-- Source: DL 125/2006 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Four-month experimental period from entry into force (end day included). -/
def fimExperimental : Date := addMonths dl125_vigor 4

/-- The special regime is available at a pilot service from the entry into force, and at another
service after the experimental period and by ministerial despacho.
Source: DL 125/2006 [corpo] art. 22 n.ºs 1-2 (vigor 1900-01-01). -/
def regimeDisponivel (d : Date) (servicoPiloto despachoExtensao : Bool) : Bool :=
  decide (dl125_vigor ≤ d) &&
    (servicoPiloto || (decide (fimExperimental < d) && despachoExtensao))

/-- The day after the four months: a pilot service keeps the regime; another needs a despacho. -/
example : fimExperimental = ⟨2006, 10, 30⟩ ∧
    [(true, false), (false, false), (false, true)].map (fun p =>
      regimeDisponivel ⟨2006, 10, 31⟩ p.1 p.2) = [true, false, true] := by
  decide

/-! ## DL 266/2007 (asbestos) -/

/-- Source: DL 266/2007 [decreto] art. 2 a) (vigor 2026-06-01). CAS numbers of the fibrous silicates that count as asbestos. -/
def casAmianto : List String :=
  ["77536-66-4", "12172-73-5", "77536-67-5", "12001-29-5", "12001-28-4", "77536-68-6"]

/-- Source: DL 266/2007 [decreto] art. 2 a) (vigor 2026-06-01). Whether a substance (by CAS number) is asbestos. -/
def eAmianto (cas : String) : Bool := casAmianto.contains cas

/-- Source: DL 266/2007 [decreto] art. 4 (vigor 2026-06-01). Exposure limit 0,01 fibres/cm³ = 10 000 fibres/m³. -/
def vleFibrasPorM3 : Nat := 10000

/-- Source: DL 266/2007 [decreto] art. 2 e) (vigor 2026-06-01). The limit is exceeded when the 8-hour time-weighted average (samples: fibres/m³, minutes) is above the art. 4 value. -/
def excedeVLE (amostras : List (Nat × Nat)) : Bool :=
  (amostras.map (fun p => p.1 * p.2)).sum > vleFibrasPorM3 * 480

/-- Source: DL 266/2007 [decreto] art. 8 n.º 2 (vigor 2026-06-01). Fibres that must be counted (nm): length > 5 µm, width < 3 µm, length:width > 3:1; widths < 0,2 µm mandatory from 2029-12-21. Also art. 2 b). -/
def fibraContada (comp larg : Nat) (d : Date) : Bool :=
  comp > 5000 && larg < 3000 && comp > 3 * larg && (larg ≥ 200 || (⟨2029, 12, 21⟩ : Date) ≤ d)

/-- Source: DL 266/2007 [decreto] art. 8 n.ºs 4-5 (vigor 2026-06-01). Sampling by an accredited lab or qualified staff with calibrated equipment; counting by an accredited lab. -/
def medicaoValida (colheitaAcreditadaOuQualificada contagemAcreditada : Bool) : Bool :=
  colheitaAcreditadaOuQualificada && contagemAcreditada

/-- For fibres no wider than 1,666 µm the length:width test adds nothing to the length test. -/
theorem razao_redundante_fibras_estreitas (comp larg : Nat) (h1 : comp > 5000) (h2 : larg ≤ 1666) :
    comp > 3 * larg := by omega

/-- Before 2029-12-21 a long thin fibre (0,1 µm wide) need not be counted; from that date it must. -/
theorem fibras_finas_so_desde_2029 :
    fibraContada 10000 100 ⟨2029, 12, 20⟩ = false ∧ fibraContada 10000 100 ⟨2029, 12, 21⟩ = true := by
  decide

/-- Source: DL 266/2007 [decreto] art. 3 n.ºs 1-2 (vigor 2026-06-01). Notification to the ACT at least 30 days before the start of the activity. -/
def notificacaoTempestiva (notificacao inicio : Date) : Bool :=
  notificacao.toDays + 30 ≤ inicio.toDays

/-- Source: DL 266/2007 [decreto] art. 3 n.º 3 (vigor 2026-06-01). Notification is renewed when working conditions change so as to increase exposure significantly. -/
def renovacaoNotificacao (alteracaoCondicoes aumentoSignificativo : Bool) : Bool :=
  alteracaoCondicoes && aumentoSignificativo

/-- Source: DL 266/2007 [decreto] art. 24 n.º 1 (vigor 2026-06-01). Authorisation request filed with the ACT at least 30 days before the start of the activity. -/
def requerimentoTempestivo (requerimento inicio : Date) : Bool :=
  requerimento.toDays + 30 ≤ inicio.toDays

/-- An authorisation holds on `d` within the time limits written in it, unless already revoked for a
change of its premises.
Source: DL 266/2007 [decreto] art. 24 n.ºs 4-5 (vigor 2026-06-01). -/
def autorizacaoVigente (d validaDe validaAte : Date) (revogacao : Option Date) : Bool :=
  decide (validaDe ≤ d) && decide (d ≤ validaAte) && !(revogacao.any fun r => decide (r ≤ d))

/-- Issued for July to December 2026 and revoked on 1 September. -/
example : [6, 8, 9].map (fun m => autorizacaoVigente ⟨2026, m, 1⟩ ⟨2026, 7, 1⟩ ⟨2026, 12, 31⟩
    (some ⟨2026, 9, 1⟩)) = [false, true, false] := by
  decide

/-- Source: DL 266/2007 [decreto] art. 29 (vigor 1900-01-01). Entry into force 30 days after publication (DR n.º 141/2007 of 2007-07-24). -/
def dl266_vigor : Date := Date.addDays ⟨2007, 7, 24⟩ 30

example : dl266_vigor = ⟨2007, 8, 23⟩ := by decide

/-! ## DL 192/2015 art. 16 -/

/-- Regulations due under art. 16. -/
inductive Regulamento | diplomaArt5 | formacaoArt8 | portariaCLC | notasEnquadramento
  deriving DecidableEq, Repr

/-- Publication date of DL 192/2015 (DR n.º 178/2015, Série I, 2015-09-11, as shown in the DB header). -/
def dl192_publicacao : Date := ⟨2015, 9, 11⟩

/-- Entry into force of DL 192/2015, which fixes no day: the 5th day after publication.
Source: Lei 74/1998 [corpo] art. 2 n.º 2 (vigor 2006-07-01). -/
def vigorDL192 : Date := ⟨2015, 9, 16⟩

example : vigorDL192 = dl192_publicacao.addDays 5 := by decide +kernel

/-- Last day for each regulation: 180, 90 and 180 days after entry into force (n.ºs 1 to 3) and 180
after publication (n.º 4), passed from a Sunday or holiday.
Source: DL 192/2015 [decreto] art. 16 n.ºs 1-4 (vigor 1900-01-01). -/
def prazoRegulamento : Regulamento → Date
  | .diplomaArt5 => fimDoPrazo vigorDL192 180
  | .formacaoArt8 => fimDoPrazo vigorDL192 90
  | .portariaCLC => fimDoPrazo vigorDL192 180
  | .notasEnquadramento => fimDoPrazo dl192_publicacao 180

/-- A regulation approved on `aprovacao` is timely.
Source: DL 192/2015 [decreto] art. 16 n.ºs 1-4 (vigor 1900-01-01). -/
def regulamentoTempestivo (aprovacao : Date) (r : Regulamento) : Bool :=
  decide (aprovacao ≤ prazoRegulamento r)

example : prazoRegulamento .diplomaArt5 = ⟨2016, 3, 14⟩ ∧
    prazoRegulamento .formacaoArt8 = ⟨2015, 12, 15⟩ ∧
    prazoRegulamento .notasEnquadramento = ⟨2016, 3, 9⟩ := by
  decide +kernel

/-! ## DL 54/2024 -/

/-- Source: DL 54/2024 [decreto] art. 30 (vigor 1900-01-01). Entry into force on the first working day of the month after publication (2024-09-06): 2024-10-01. -/
def dl54_vigor : Date := ⟨2024, 10, 1⟩

example : Date.weekday dl54_vigor = 1 := by decide  -- a Tuesday

/-- Exceptions of art. 5 n.º 2. -/
inductive ExcecaoBem | municipios | icad | uls | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 54/2024 [decreto] art. 5 n.º 2 (vigor 1900-01-01). ARS assets are reassigned to the integrating entities when necessary, except those transferred to municipalities, ICAD or ULS. -/
def reafetaIntegradora (necessario : Bool) (e : ExcecaoBem) : Bool :=
  necessario && e == .nenhuma

/-- The inventory is updated within 30 days after n.ºs 1-2 are carried out, the end passed from a
Sunday or holiday.
Source: DL 54/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). -/
def inventarioTempestivo (transferencia atualizacao : Date) : Bool :=
  decide (atualizacao ≤ fimDoPrazo transferencia 30)

/-- 30 days from 3 April 2026 end on Sunday, 3 May. -/
example : [4, 5].map (fun d => inventarioTempestivo ⟨2026, 4, 3⟩ ⟨2026, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-- Last day to notify and publish the nominal lists: 20 working days after entry into force.
Source: DL 54/2024 [decreto] art. 10 n.º 2 (vigor 1900-01-01). -/
def prazoListas : Date := fimDiasUteis dl54_vigor 20

/-- Kinds of leave of art. 12. -/
inductive Licenca | interessePublico | conjugeEstrangeiro | organismoInternacional | macau | outra
  deriving DecidableEq, Repr

/-- Situation of a worker on leave after the merger. -/
inductive Destino | reafetacaoArt9 | valorizacaoProfissional
  deriving DecidableEq, Repr

/-- Source: DL 54/2024 [decreto] art. 12 n.ºs 2-3 (vigor 1900-01-01). Workers on leave stay on leave (n.º 1); the art. 9 reassignment applies to leaves a)-e), the others go to professional valorisation. -/
def destinoLicenca (l : Licenca) (meses : Nat) : Destino :=
  if l == .interessePublico || meses < 12 || (l == .conjugeEstrangeiro && meses < 24) ||
     l == .organismoInternacional || l == .macau
  then .reafetacaoArt9 else .valorizacaoProfissional

/-- Alínea c) only matters for spouse-abroad leaves of 12 to 23 months (shorter ones fall under b)). -/
theorem conjuge_alinea_c_so_entre_12_e_24 (m : Nat) :
    destinoLicenca .conjugeEstrangeiro m ≠ destinoLicenca .outra m ↔ (12 ≤ m ∧ m < 24) := by
  unfold destinoLicenca
  by_cases h1 : m < 12 <;> by_cases h2 : m < 24 <;> simp [h1, h2] <;> omega

/-- Last day to approve the statute amendments: 60 days from entry into force, passed from a Sunday
or holiday.
Source: DL 54/2024 [decreto] art. 28 n.º 4 (vigor 1900-01-01). -/
def prazoEstatutos : Date := fimDoPrazo dl54_vigor 60

example : prazoListas = ⟨2024, 10, 29⟩ ∧ prazoEstatutos = ⟨2024, 11, 30⟩ := by decide +kernel

/-! ## Portaria 224/2015 -/

/-- Prescription channel. -/
inductive Via | materializada | manual | desmaterializada
  deriving DecidableEq, Repr

/-- One prescribed medicine/product (one line). -/
structure Linha where
  embalagens : Nat
  doseUnitaria : Bool
  estupefaciente : Bool
  /-- tabela n.º 1 of Portaria 1471/2004 (short/medium treatment) -/
  tabela1 : Bool
  /-- tabela n.º 2 of Portaria 1471/2004 (prolonged treatment) -/
  tabela2 : Bool
  deriving Repr

/-- Source: Portaria 224/2015 [decreto] art. 5 n.ºs 4 a) b), 6 (vigor 2023-08-18). Packages per medicine: 2, or 4 for unit-dose packaging. -/
def maxPorLinha (l : Linha) : Nat := if l.doseUnitaria then 4 else 2

/-- Source: Portaria 224/2015 [decreto] art. 5 n.º 9 (vigor 2023-08-18). Excess quantity for tabela-1 medicines: dematerialised, reasoned in the clinical file, adequate quantities, justification (posology / prolonged absence) entered. -/
def excecao9 (v : Via) (l : Linha) (fundProcesso quantAdequadas justificacao : Bool) : Bool :=
  l.tabela1 && v == .desmaterializada && fundProcesso && quantAdequadas && justificacao

/-- A prescribed line with the facts that let a dematerialised one exceed the cap. -/
structure LinhaPrescrita where
  linha : Linha
  /-- art. 5 n.º 8 b): the quantity is what 12 months of treatment need -/
  necessarias12m : Bool
  /-- art. 5 n.º 9 b) -/
  fundamentadaNoProcesso : Bool
  /-- art. 5 n.º 9 c) -/
  quantidadesAdequadas : Bool
  /-- art. 5 n.º 9 d) -/
  justificacaoInscrita : Bool
  deriving Repr

/-- A dematerialised line: at most the per-line cap, unless a tabela-2 line covers 12 months of
treatment or the n.º 9 exception holds.
Source: Portaria 224/2015 [decreto] art. 5 n.ºs 4 b), 8 b), 9 (vigor 2023-08-18). -/
def linhaDesmatOk (x : LinhaPrescrita) : Bool :=
  1 ≤ x.linha.embalagens &&
    (x.linha.embalagens ≤ maxPorLinha x.linha || (x.linha.tabela2 && x.necessarias12m) ||
      excecao9 .desmaterializada x.linha x.fundamentadaNoProcesso x.quantidadesAdequadas
        x.justificacaoInscrita)

/-- Three packs with all the facts of n.º 9: only a tabela-1 line may have them. -/
example : [true, false].map (fun t1 =>
    linhaDesmatOk ⟨⟨3, false, false, t1, false⟩, false, true, true, true⟩) = [true, false] := by
  decide

/-- Source: Portaria 224/2015 [decreto] art. 5 n.ºs 4 a), 6, 7 (vigor 2023-08-18). A materialised/manual prescription: at most 4 distinct medicines, per-medicine cap, at most 4 packages in all; a narcotic may not share it with others. -/
def receitaPapelOk (ls : List Linha) : Bool :=
  ls.length ≤ 4 && ls.all (fun l => 1 ≤ l.embalagens && l.embalagens ≤ maxPorLinha l) &&
  (ls.map Linha.embalagens).sum ≤ 4 &&
  (!(ls.any Linha.estupefaciente) || ls.length ≤ 1)

/-- Source: Portaria 224/2015 [decreto] art. 5 n.ºs 3-5 (vigor 2023-08-18). One prescription act: individualised-quantity dispensing is outside these limits (n.º 5); otherwise the channel rule. -/
def receitaOk (v : Via) (individualizada : Bool) (ls : List LinhaPrescrita) : Bool :=
  individualizada ||
  match v with
  | .desmaterializada => ls.all linhaDesmatOk
  | _ => receitaPapelOk (ls.map LinhaPrescrita.linha)

theorem length_le_sum (ls : List Linha) (h : ∀ l ∈ ls, 1 ≤ l.embalagens) :
    ls.length ≤ (ls.map Linha.embalagens).sum := by
  induction ls with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun l hl => h l (by simp [hl]))
    simp only [List.length_cons, List.map_cons, List.sum_cons]
    omega

/-- Art. 5 n.º 4 a): the cap of four distinct medicines is implied by the four-package total. -/
theorem num_medicamentos_redundante (ls : List Linha) (h : ∀ l ∈ ls, 1 ≤ l.embalagens)
    (hs : (ls.map Linha.embalagens).sum ≤ 4) : ls.length ≤ 4 :=
  Nat.le_trans (length_le_sum ls h) hs

/-- Art. 5 n.º 6: four unit-dose packages of one medicine fill a paper prescription; nothing else fits. -/
theorem unitaria_esgota_receita (l m : Linha) (hl : l.doseUnitaria = true) (h4 : l.embalagens = 4)
    (hn : l.estupefaciente = false) (hm : m.estupefaciente = false) :
    receitaPapelOk [l] = true ∧ receitaPapelOk [l, m] = false := by
  simp [receitaPapelOk, maxPorLinha, hl, h4, hn, hm]
  omega

/-- Source: Portaria 224/2015 [decreto] art. 10 n.ºs 2, 4 (vigor 2016-11-05). Dematerialised prescription requires strong authentication; a prescriber whose means are unavailable (theft, loss, defect, awaiting certificate) prescribes materialised electronic. -/
def viaPermitida (autenticacaoForte impedido : Bool) : Via → Bool
  | .desmaterializada => autenticacaoForte
  | .materializada => impedido
  | .manual => false  -- governed by art. 8, not by art. 10

/-- A professional order issues the certificate by the last of 30 working days after it receives the
request.
Source: Portaria 224/2015 [decreto] art. 10 n.º 3 (vigor 2016-11-05). -/
def certificadoTempestivo (rececao emissao : Date) : Bool :=
  decide (emissao ≤ fimDiasUteis rececao 30)

/-- Request received on 2 March 2026. -/
example : [14, 15].map (fun d => certificadoTempestivo ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
    [true, false] := by
  decide +kernel

/-- Validity period. -/
inductive Validade | dias30 | meses12
  deriving DecidableEq, Repr

/-- Source: Portaria 224/2015 [decreto] art. 13 n.ºs 1-2 (vigor 2023-08-18). 12 months, except manual (30 days), materialised tabela-1 (30 days), dematerialised tabela-1 lines outside art. 5 n.º 9 (30 days); renewable materialised vias 12 months. -/
def validade (v : Via) (tabela1 exc9 renovavel : Bool) : Validade :=
  match v with
  | .manual => .dias30
  | .materializada => if renovavel then .meses12 else if tabela1 then .dias30 else .meses12
  | .desmaterializada => if tabela1 && !exc9 then .dias30 else .meses12

/-- Source: Portaria 224/2015 [decreto] art. 13 n.º 5 (vigor 2023-08-18). Periods run from the day after the prescription. -/
def valida (val : Validade) (prescricao d : Date) : Bool :=
  prescricao ≤ d &&
  match val with
  | .dias30 => d.toDays ≤ prescricao.toDays + 30
  | .meses12 => d ≤ addMonths prescricao 12

theorem excecao9_alonga_validade :
    validade .desmaterializada true true false = .meses12 ∧
    validade .desmaterializada true false false = .dias30 := by decide

/-- Source: Portaria 224/2015 [decreto] art. 16 n.ºs 1-2 (vigor 2023-08-18). Pharmacy access: one prescription with (citizen card or prescription number) and access code; full history of the last 12 months with the NNU and access code (consent). -/
def acessoPrescricao (cartaoOuNumero codigo : Bool) : Bool := cartaoOuNumero && codigo

/-- Source: Portaria 224/2015 [decreto] art. 16 n.º 2 (vigor 2023-08-18). A past prescription/dispensing is visible in the history if within the last 12 months and the user consented (NNU + code). -/
def visivelHistorico (nnuECodigo : Bool) (evento hoje : Date) : Bool :=
  nnuECodigo && evento ≤ hoje && hoje ≤ addMonths evento 12

/-- Source: Portaria 224/2015 [decreto] art. 17 n.º 2 (vigor 2026-07-04). Pharmacies stock at least three of the five cheapest medicines of each homogeneous group. -/
def stockOk (disponiveisEntre5MaisBaratos : Nat) : Bool := 3 ≤ disponiveisEntre5MaisBaratos

/-- Source: Portaria 224/2015 [decreto] art. 17 n.º 3 (vigor 2026-07-04). The cheapest of those is dispensed, unless the user opts otherwise. -/
def dispensaMaisBarato (opcaoUtente : Bool) : Bool := !opcaoUtente

/-- Source: Portaria 224/2015 [decreto] art. 17 n.ºs 5-7 (vigor 2026-07-04). Maximum dispensed: two months of treatment; if not determinable, per month 2 packages per line (4 if unit dose); more only in exceptional, justified cases. -/
def dispensaOk (quantDeterminavel : Bool) (embalagens2Meses : Nat) (doseUnitaria : Bool)
    (meses embalagens : Nat) (excecional : Bool) : Bool :=
  excecional ||
  (if quantDeterminavel then embalagens ≤ embalagens2Meses
   else embalagens ≤ (if doseUnitaria then 4 else 2) * meses)

/-- In a stock-out with high public health impact identified by INFARMED, the pharmacy may dispense
other packs of the prescribed medicine with an equivalent form or strength.
Source: Portaria 224/2015 [decreto] art. 17 n.º 8 (vigor 2026-07-04). -/
def outraEmbalagemPermitida (ruturaIdentificada formaOuDosagemEquivalente : Bool) : Bool :=
  ruturaIdentificada && formaOuDosagemEquivalente

/-- Art. 17 n.º 6 monthly fallback equals the per-line prescription cap of art. 5 n.ºs 4/6. -/
theorem fallback_dispensa_igual_limite_linha (l : Linha) (e : Nat) :
    dispensaOk false 0 l.doseUnitaria 1 e false = decide (e ≤ maxPorLinha l) := by
  cases h : l.doseUnitaria <;> simp [dispensaOk, maxPorLinha, h]

end Law.Acts.Varios.P1812
