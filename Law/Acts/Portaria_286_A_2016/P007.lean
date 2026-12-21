import Law.Common

/-!
# Portaria 286-A/2016 (Programa Apícola Nacional 2017-2019), part 7

## Articles formalized (all in the [decreto] body)
* 6 (general obligations: full execution in the art. 77 window, specific bank account, 5-year document retention
  after the end of each ano apícola, controls, no other public support).
* 12 (measure 1A obligations: 8 hours / 50 % participation, 10 working days' notice, 90 % technical assistance,
  yearly visits to apicultores with more than 150 colmeias; unions and federations: two actions of ≥ 4 hours).
* 16, 19, 20 (measure 1B: three quotes above 5 000 € for equipment, always for adaptation works; 5-year retention
  from payment; 40 000 € cap per candidatura).
* 23, 26, 27 (measure 1C: ≥ 50 % of the NUTS II apicultural stock; 10 working days' notice; 70 % aid, travel ≤ 4 %
  of a)–e), 40 000 € a year).
* 44, 46, 47, 48 (measure 3: eligibility thresholds 25 / 15 transhumant apiaries, ranking, retention until five years
  after the end of the ano apícola of payment, 75 % up to 25 000 €).
* 55 (measure 4: 75 % up to 5 000 € / 2 500 €), 59 (measure 5: ≥ 50 colmeias).
* 70, 72, 74, 76 (applications: April window, multi-year only for 1A and 6, working-day deadlines, the decision
  cascade, alterations until 20 May).
* 77, 78 (execution 1 August – 31 July; at most three interim requests and one final one, by 1 August).
* 83, 84, 85 (reporting deadlines; GAPA convened by one third of its 13 members).
* 86 (2017 transitional rules: 30-day window from the day after entry into force, expenses from 1 September 2016).
Nothing triaged.

## Modelling choices and readings
* Working-day deadlines ("dias úteis") are counts of working days elapsed since the trigger, given as `Nat` inputs;
  no holiday calendar is modelled. Calendar dates use `Law.Date`.
* Ano apícola Y runs from 1 August Y-1 to 31 July Y (art. 3, defined locally). "Cinco anos após o final de cada ano
  apícola" (6 c), 12 n.º 1 b)) ends on 31 July Y+5. "Cinco anos a contar da data de pagamento" (19 a)) is the same
  calendar day five years later (29 February clamped); with several payments the input is the last one.
* Money in cents. Percent aid (27, 48, 55) is rounded down to the cent (the text does not say how to round).
* 12 n.º 1 a) "participação total de 50 %" and 26 a) / 12 n.º 1 c) "antecedência de dez dias úteis" are read as
  minima.
* 44 n.º 1 c)/d): an EGZC (which by art. 5 n.º 1 c) has the form of an OP or association) takes the specific 15-apiary
  threshold of d). n.º 2: only apiaries of apicultores who reported transhumance to DGAV in the previous year count.
* 46 n.º 2 a): a higher number of transhumance operations ranks first; b) the investment/operations ratio is compared
  by cross-multiplication.
* 77 + 17 n.º 2 + 86 n.º 3: for measure 1B an expense must also be after approval and before the payment request
  (art. 17 n.º 2, defined locally); in 2017, 86 n.º 3 ("sem prejuízo" in 17 n.º 2) replaces the after-approval bound
  by 1 September 2016 (`elegivel_1B_2017_antes_aprovacao`).
* 74: the GPP's 15 days (n.º 4) run from IFAP's information, taken as given on the day the n.º 3 response period
  ends. 74 n.º 6 still cites n.º 5, which is revoked; harmless (note).
* 86 n.º 1: publication 2016-11-09 (DB header), entry into force the next day (art. 88, defined locally), so the
  window is 2016-11-11 to 2016-12-10.

## Findings
* `fornecedor19_equipamento_livre`, `fornecedor47_obrigatorio`: depends on the reading. For
  equipment (14 a)) above 5 000 €, 16 a) requires three quotes and a justified choice of supplier,
  but 19 b) only orders «Executar a despesa com o fornecedor referido na subalínea ii) da alínea b)
  do artigo 16.º», the one for adaptation works. The parallel 47 b) (measure 3) and 26 c) (measure
  1C) bind to the supplier chosen. Art. 19 is «sem prejuízo» of art. 6, whose n.º 1 a) orders
  «Executar integralmente as medidas aprovadas».
  - If 6 n.º 1 a) binds only as to the measure, 19 b) leaves equipment out, and the beneficiary may
    buy it from a supplier other than the one justified.
  - If 6 n.º 1 a) also covers the supplier justified in the approved application, the beneficiary is
    bound to that supplier for equipment too. No defect. No theorem encodes this reading.
* 44 n.º 1 c) admits an OP whose candidatura covers «no mínimo, 25 apiários transumantes», but 46
  n.º 1 c) ranks OP only «com número superior a 25 apiários transumantes». An OP with exactly 25
  that is an EGZC falls in a), and one that is an association or cooperative in d) («um mínimo de 25
  apiários transumantes»). An OP with exactly 25 that is none of these is eligible and has no place
  in the hierarchy, which is used when the budget is exceeded (74 n.º 3): `classe46_lacuna_op25`,
  `classe46_so_falta_op25`. The programme covers 2017 to 2019.

## Notes (not findings)
* 72 n.º 2 lets the evaluator notify "sempre que se revele necessário", each time suspending the 15-day term: there
  is no overall cap on the evaluation time.
* 78 n.º 4: the final payment request is due on 1 August, the day after execution ends (77): `limitePedido78_dia_seguinte`.
* 84 n.º 6 obliges only the entities in b) to k) to name representatives within 10 working days; l) and m) have no
  deadline.
* 46 n.º 2 speaks of "igualdade de pontuação" although n.º 1 only defines classes.

## Left out
The aid levels of anexo IV (art. 20, "ver documento original": input `montanteAnexoIV`); the list of indicators of
83 n.º 3 (only the deadline is encoded); the composition list of 84 n.º 2 beyond its size; the controls of
Reg. (UE) 1306/2013 (6 d), input).
-/

namespace Law.Acts.Portaria_286_A_2016.P007

open Law

/-! ## Common notions -/

/-- Measures of the PAN (art. 2). -/
inductive Medida
  | m1A | m1B | m1C | m2A | m2B | m3 | m4 | m5 | m6
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 3 (vigor 1900-01-01). Ano apícola Y starts on 1 August Y-1. -/
def anoApicolaInicio (y : Nat) : Date := ⟨y - 1, 8, 1⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 3 (vigor 1900-01-01). Ano apícola Y ends on 31 July Y. -/
def anoApicolaFim (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 3 (vigor 1900-01-01). The ano apícola containing a date. -/
def anoApicolaDe (d : Date) : Nat := if d.m ≥ 8 then d.y + 1 else d.y

/-- Source: Portaria 286-A/2016 [decreto] art. 3 (vigor 1900-01-01). Last ano apícola of the PAN triennium 2017-2019. -/
def ultimoAnoPAN : Nat := 2019

/-- `x` is at least `p` % of `base`. -/
def atLeastPct (x base p : Nat) : Bool := decide (p * base ≤ 100 * x)

/-! ## Art. 86 n.º 1 and art. 88: the 2017 application window -/

/-- Publication date of the Portaria (DR n.º 215/2016, 1.º Suplemento, 2016-11-09, from the DB header). -/
def publicacao : Date := ⟨2016, 11, 9⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 88 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaVigor : Date := Date.addDays publicacao 1

/-- Source: Portaria 286-A/2016 [decreto] art. 86 n.º 1 (vigor 1900-01-01). 2017 window starts the day after entry into force. -/
def inicioCandidaturas2017 : Date := Date.addDays entradaVigor 1

/-- Source: Portaria 286-A/2016 [decreto] art. 86 n.º 1 (vigor 1900-01-01). The 2017 window lasts 30 calendar days. -/
def fimCandidaturas2017 : Date := Date.addDays inicioCandidaturas2017 29

theorem janela2017 :
    inicioCandidaturas2017 = ⟨2016, 11, 11⟩ ∧ fimCandidaturas2017 = ⟨2016, 12, 10⟩ := by decide +kernel

/-- Source: Portaria 286-A/2016 [decreto] art. 86 n.º 3 (vigor 1900-01-01). In 2017 expenses are eligible from 1 September 2016. -/
def inicioDespesas2017 : Date := ⟨2016, 9, 1⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 86 n.º 4 (vigor 1900-01-01). In 2017 a 1A beneficiary may prove the
technician's training up to the date of the first payment request. -/
def provaFormacao86Atempada (ano : Nat) (dataProva primeiroPedido : Date) (prazoGeralCumprido : Bool) : Bool :=
  prazoGeralCumprido || (ano = 2017 && decide (dataProva ≤ primeiroPedido))

/-! ## Art. 70: applications -/

/-- Source: Portaria 286-A/2016 [decreto] art. 70 n.º 4 (vigor 1900-01-01). Application window for ano apícola Y:
April of Y-1, except for 2017 (art. 86 n.º 1). -/
def dentroPeriodoCandidatura70 (y : Nat) (d : Date) : Bool :=
  if y = 2017 then decide (inicioCandidaturas2017 ≤ d) && decide (d ≤ fimCandidaturas2017)
  else d.y = y - 1 && d.m = 4

/-- Source: Portaria 286-A/2016 [decreto] art. 70 n.º 2 (vigor 1900-01-01). Multi-year applications only for 1A and 6. -/
def podePlurianual70 (m : Medida) : Bool := m = .m1A || m = .m6

/-- Source: Portaria 286-A/2016 [decreto] art. 70 n.º 2 (vigor 1900-01-01). An application for anos apícolas
`primeiro..ultimo`: multi-year only for 1A/6 and (n.º 3) not beyond the PAN period. -/
def candidaturaValida70 (medidas : List Medida) (primeiro ultimo : Nat) : Bool :=
  !medidas.isEmpty && decide (primeiro ≤ ultimo) && decide (ultimo ≤ ultimoAnoPAN) &&
  (primeiro = ultimo || medidas.all podePlurianual70)

/-- A colmeia entered in an application. -/
structure ColmeiaInscrita where
  declaradaIDigitalPeriodoPrecedente : Bool

/-- Source: Portaria 286-A/2016 [decreto] art. 70 n.º 5 (vigor 1900-01-01). Only colmeias declared in iDIGITAL in the
preceding declaration period count. -/
def colmeiasRelevantes70 (cs : List ColmeiaInscrita) : Nat :=
  (cs.filter (·.declaradaIDigitalPeriodoPrecedente)).length

/-- Source: Portaria 286-A/2016 [decreto] art. 70 n.º 6 (vigor 1900-01-01). IFAP forwards admitted applications within
15 working days after the window closes. -/
def remessaAtempada70 (diasUteisAposFimPeriodo : Nat) : Bool := diasUteisAposFimPeriodo ≤ 15

/-! ## Art. 72: evaluation -/

/-- Source: Portaria 286-A/2016 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Terms for the candidate are at most 10 working days. -/
def notificacaoValida72 (prazoFixado : Nat) : Bool := prazoFixado ≤ 10

/-- Source: Portaria 286-A/2016 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Opinion due 15 working days after receipt,
plus the suspension (n.º 2) of every notification, each lasting until the term it fixed ends. -/
def prazoParecer72 (prazosNotificacoes : List Nat) : Nat := 15 + prazosNotificacoes.foldr (· + ·) 0

/-- Source: Portaria 286-A/2016 [decreto] art. 72 n.º 2 (vigor 1900-01-01). The application is rejected if the candidate
does not supply the documents within the term fixed. -/
def rejeitada72 (prazoFixado : Nat) (respondeuEm : Option Nat) : Bool :=
  match respondeuEm with
  | none => true
  | some k => decide (prazoFixado < k)

/-! ## Art. 74: approval -/

/-- Route an application takes under art. 74. -/
inductive Via74
  | naoAprovacao | aprovacaoDireta | hierarquizacao | reafetacao
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 74 n.º 1 (vigor 2018-06-19). Route: unfavourable opinion; favourable
within the budget (n.º 2); budget exceeded, solved after candidates confirm interest (n.º 3); still exceeded (n.º 4). -/
def via74 (favoravel : Bool) (totalFavoraveis dotacao totalAposManifestacao : Cents) : Via74 :=
  if !favoravel then .naoAprovacao
  else if totalFavoraveis ≤ dotacao then .aprovacaoDireta
  else if totalAposManifestacao ≤ dotacao then .hierarquizacao
  else .reafetacao

/-- Source: Portaria 286-A/2016 [decreto] art. 74 n.º 6 (vigor 2018-06-19). Latest decision, in working days from receipt
of the opinions: 10 (n.º 1), 15 (n.º 2), 15 + 5 + 10 (n.os 3, 6), 15 + 5 + 15 + 10 (n.os 3, 4, 6). -/
def prazoDecisao74 : Via74 → Nat
  | .naoAprovacao => 10
  | .aprovacaoDireta => 15
  | .hierarquizacao => 15 + 5 + 10
  | .reafetacao => 15 + 5 + 15 + 10

/-- The longest route takes three times the direct approval. -/
theorem prazoDecisao74_max (v : Via74) :
    prazoDecisao74 v ≤ 45 ∧ prazoDecisao74 .reafetacao = 3 * prazoDecisao74 .aprovacaoDireta := by
  cases v <;> decide

/-! ## Art. 76: alterations -/

/-- Source: Portaria 286-A/2016 [decreto] art. 76 n.º 1 (vigor 2018-06-19). Alteration of an approved annual application
for ano apícola Y: by 20 May Y, before any control notification, same measure, no increase. -/
def alteracaoAnual76 (y : Nat) (data : Date) (antesNotificacaoControlo mesmaMedida : Bool)
    (ajudaAprovada ajudaNova : Cents) : Bool :=
  decide (data ≤ ⟨y, 5, 20⟩) && antesNotificacaoControlo && mesmaMedida && decide (ajudaNova ≤ ajudaAprovada)

/-- Source: Portaria 286-A/2016 [decreto] art. 76 n.º 2 (vigor 2018-06-19). IFAP forwards within 5 working days; the
evaluator answers within 10. -/
def tramitacaoAlteracao76 (diasRemessa diasParecer : Nat) : Bool := diasRemessa ≤ 5 && diasParecer ≤ 10

/-- Source: Portaria 286-A/2016 [decreto] art. 76 n.º 3 (vigor 2018-06-19). Alteration of an approved multi-year
application: in the art. 70 n.º 4 window, only for later anos apícolas, no increase of the approved aid. -/
def alteracaoPlurianual76 (anoJanela : Nat) (data : Date) (anoAlterado anoEmCurso : Nat)
    (ajudaAprovada ajudaNova : Cents) : Bool :=
  dentroPeriodoCandidatura70 anoJanela data && decide (anoEmCurso < anoAlterado) &&
  decide (ajudaNova ≤ ajudaAprovada)

/-! ## Art. 77, 17 n.º 2 and 86 n.º 3: execution -/

/-- Source: Portaria 286-A/2016 [decreto] art. 77 (vigor 1900-01-01). Execution for ano apícola Y starts 1 August Y-1
(from 1 September 2016 for 2017, art. 86 n.º 3). -/
def execInicio77 (y : Nat) : Date := if y = 2017 then inicioDespesas2017 else anoApicolaInicio y

/-- Source: Portaria 286-A/2016 [decreto] art. 77 (vigor 1900-01-01). Execution must be complete by 31 July Y. -/
def execFim77 (y : Nat) : Date := anoApicolaFim y

/-- Source: Portaria 286-A/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). For measure 1B, only expenses after approval
and before the payment request, without prejudice to art. 86 n.º 3 (2017). Combined with the art. 77 window. -/
def elegivelData77 (y : Nat) (m : Medida) (d aprovacao pedido : Date) : Bool :=
  decide (execInicio77 y ≤ d) && decide (d ≤ execFim77 y) &&
  (if m = .m1B then (y = 2017 || decide (aprovacao < d)) && decide (d < pedido) else true)

/-- In 2017 a 1B expense of 1 September 2016 is eligible whatever the approval date, although no application could even
be submitted before 11 November 2016. -/
theorem elegivel_1B_2017_antes_aprovacao (aprovacao pedido : Date) (h : inicioDespesas2017 < pedido) :
    elegivelData77 2017 .m1B inicioDespesas2017 aprovacao pedido = true ∧ inicioDespesas2017 < inicioCandidaturas2017 := by
  refine ⟨?_, by decide⟩
  simp [elegivelData77, execInicio77, execFim77, anoApicolaFim, decide_eq_true h]
  decide

/-! ## Art. 6: general obligations -/

/-- Inputs for the general obligations of art. 6. -/
structure Obrigacoes6 where
  anoApicola : Nat
  conclusaoExecucao : Date
  pagamentosContaEspecifica : Bool
  situacaoDevidamenteJustificada : Bool
  /-- Date up to which the documents were kept (`none`: still kept). -/
  documentosConservadosAte : Option Date
  /-- Special-law retention period, if any. -/
  prazoLeiEspecial : Option Date
  submeteuControlos : Bool
  outrosApoiosPublicos : Bool
  obrigacoesEspecificas : Bool

/-- Source: Portaria 286-A/2016 [decreto] art. 6 n.º 1 c) (vigor 1900-01-01). Documents are kept until five years after
the end of the ano apícola, unless a special law fixes another period. -/
def fimConservacao6 (y : Nat) (prazoLeiEspecial : Option Date) : Date :=
  prazoLeiEspecial.getD ⟨y + 5, 7, 31⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Compliance with a)–e) and n.º 2. -/
def cumpre6 (o : Obrigacoes6) : Bool :=
  decide (o.conclusaoExecucao ≤ execFim77 o.anoApicola) &&
  (o.pagamentosContaEspecifica || o.situacaoDevidamenteJustificada) &&
  (match o.documentosConservadosAte with
   | none => true
   | some d => decide (fimConservacao6 o.anoApicola o.prazoLeiEspecial ≤ d)) &&
  o.submeteuControlos && !o.outrosApoiosPublicos && o.obrigacoesEspecificas

/-! ## Art. 12: measure 1A specific obligations -/

/-- Inputs for art. 12 n.º 1 (OP, associations and cooperatives). -/
structure Obrigacoes12 where
  horasDivulgacao : Nat
  apicultoresInscritos : Nat
  participantes : Nat
  documentosConservadosAte : Option Date
  anoApicola : Nat
  /-- Working days of notice for changes (`none`: no change). -/
  antecedenciaAlteracao : Option Nat
  apicultoresAssistidos : Nat
  fichasRegistadas : Bool
  formacaoTecnicos : Bool
  /-- Colmeias of each enrolled apicultor and whether he was visited this ano apícola. -/
  visitas : List (Nat × Bool)
  acompanhamentoHACCP : Bool
  relatorioComUltimoPedido : Bool

/-- Source: Portaria 286-A/2016 [decreto] art. 12 n.º 1 g) (vigor 2018-06-19). A yearly visit is due to apicultores with more than 150 colmeias. -/
def visitaObrigatoria12 (colmeias : Nat) : Bool := colmeias > 150

/-- Source: Portaria 286-A/2016 [decreto] art. 12 n.º 1 (vigor 2018-06-19). Compliance with a)–i): 8 hours and 50 %
participation, 5-year retention, 10 working days' notice, 90 % assistance, visits above 150 colmeias. -/
def cumpre12n1 (o : Obrigacoes12) : Bool :=
  decide (8 ≤ o.horasDivulgacao) && atLeastPct o.participantes o.apicultoresInscritos 50 &&
  (match o.documentosConservadosAte with
   | none => true
   | some d => decide ((⟨o.anoApicola + 5, 7, 31⟩ : Date) ≤ d)) &&
  (match o.antecedenciaAlteracao with
   | none => true
   | some k => decide (10 ≤ k)) &&
  atLeastPct o.apicultoresAssistidos o.apicultoresInscritos 90 &&
  o.fichasRegistadas && o.formacaoTecnicos &&
  o.visitas.all (fun v => !visitaObrigatoria12 v.1 || v.2) &&
  o.acompanhamentoHACCP && o.relatorioComUltimoPedido

/-- Source: Portaria 286-A/2016 [decreto] art. 12 n.º 2 (vigor 2018-06-19). Unions and federations: reports a), c), d)
and at least two training/dissemination actions of at least 4 hours each (b)). -/
def cumpre12n2 (duracoesAcoes : List Nat) (relatorioNecessidades relatorioAnual relatorioAvaliacao : Bool) : Bool :=
  decide (2 ≤ (duracoesAcoes.filter (4 ≤ ·)).length) &&
  relatorioNecessidades && relatorioAnual && relatorioAvaliacao

/-! ## Art. 16, 19, 20: measure 1B -/

/-- Investment types of art. 14. -/
inductive TipoInvestimento
  | equipamento | adaptacao
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 16 (vigor 1900-01-01). Equipment: three quotes and justification only
above 5 000 €; adaptation: a coherent project and three quotes always. -/
def acesso16 (t : TipoInvestimento) (valor : Cents) (orcamentos : Nat) (justificacao projetoCoerente : Bool) : Bool :=
  match t with
  | .equipamento => decide (valor ≤ 500000) || (decide (3 ≤ orcamentos) && justificacao)
  | .adaptacao => projetoCoerente && decide (3 ≤ orcamentos) && justificacao

theorem acesso16_cliff :
    acesso16 .equipamento 500000 0 false false = true ∧ acesso16 .equipamento 500001 0 false false = false ∧
    ∀ v, acesso16 .adaptacao v 2 true true = false := by
  refine ⟨by decide, by decide, fun v => by simp [acesso16]⟩

/-- `k` years after `t` (29 February clamped). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 19 a) (vigor 1900-01-01). Equipment and infrastructure kept for five years from payment. -/
def fimManutencao19 (pagamento : Date) : Date := addYears pagamento 5

/-- Source: Portaria 286-A/2016 [decreto] art. 19 (vigor 1900-01-01). Compliance: no disposal before the end of the
period; the selected supplier is binding only for adaptation works (b), citing 16 b) ii)). -/
def cumpre19 (t : TipoInvestimento) (pagamento : Date) (alienacao : Option Date) (fornecedorSelecionado : Bool) : Bool :=
  (match alienacao with
   | none => true
   | some d => decide (fimManutencao19 pagamento ≤ d)) &&
  (t != .adaptacao || fornecedorSelecionado)

/-- Finding that depends on the reading: if art. 6 n.º 1 a) binds only as to the measure, buying
equipment (16 a)) from a supplier other than the justified one breaches nothing. If it also covers
the supplier of the approved application, there is no defect. -/
theorem fornecedor19_equipamento_livre (pagamento : Date) :
    cumpre19 .equipamento pagamento none false = true ∧ cumpre19 .adaptacao pagamento none false = false := by
  simp [cumpre19]

/-- Source: Portaria 286-A/2016 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Annual grant at the anexo IV level, capped at 40 000 € per candidatura. -/
def ajuda20 (montanteAnexoIV : Cents) : Cents := min montanteAnexoIV 4000000

/-! ## Art. 23, 26, 27: measure 1C -/

/-- Source: Portaria 286-A/2016 [decreto] art. 23 (vigor 1900-01-01). At least 50 % of the NUTS II apicultural stock,
a promotion programme, three quotes and justification. -/
def acesso23 (efetivoCandidato efetivoRegiao : Nat) (programa : Bool) (orcamentos : Nat) (justificacao : Bool) : Bool :=
  atLeastPct efetivoCandidato efetivoRegiao 50 && programa && decide (3 ≤ orcamentos) && justificacao

/-- No three candidaturas with disjoint stocks can qualify in the same NUTS II region. -/
theorem acesso23_max_dois (a b c r : Nat) (hr : 0 < r) (hd : a + b + c ≤ r)
    (ha : atLeastPct a r 50 = true) (hb : atLeastPct b r 50 = true) (hc : atLeastPct c r 50 = true) : False := by
  simp [atLeastPct] at ha hb hc
  omega

/-- Source: Portaria 286-A/2016 [decreto] art. 26 (vigor 1900-01-01). 10 working days' notice of changes, expense model,
and the supplier selected under 23 c). -/
def cumpre26 (antecedenciaAlteracao : Option Nat) (modeloGestao fornecedorSelecionado : Bool) : Bool :=
  (match antecedenciaAlteracao with
   | none => true
   | some k => decide (10 ≤ k)) && modeloGestao && fornecedorSelecionado

/-- Source: Portaria 286-A/2016 [decreto] art. 27 n.º 3 (vigor 2018-06-19). Travel f) counts only up to 4 % of a)–e). -/
def base27 (despesasAE despesasF : Cents) : Cents :=
  despesasAE + (if 100 * despesasF ≤ 4 * despesasAE then despesasF else 4 * despesasAE / 100)

/-- Source: Portaria 286-A/2016 [decreto] art. 27 n.º 2 (vigor 2018-06-19). 70 % of eligible executed expenses, at most 40 000 € a year (n.º 4). -/
def ajuda27 (despesasAE despesasF : Cents) : Cents :=
  min (70 * base27 despesasAE despesasF / 100) 4000000

theorem ajuda27_le_teto (ae f : Cents) : ajuda27 ae f ≤ 4000000 := by
  unfold ajuda27; unfold Cents at *; omega

/-- Travel above the 4 % ceiling does not raise the aid. -/
theorem ajuda27_excesso_f_irrelevante (ae f f' : Cents) (h : 4 * ae ≤ 100 * f) (h' : 4 * ae ≤ 100 * f') :
    ajuda27 ae f = ajuda27 ae f' := by
  unfold Cents at *
  unfold ajuda27 base27
  by_cases e1 : 100 * f ≤ 4 * ae <;> by_cases e2 : 100 * f' ≤ 4 * ae
  · have : f = f' := by omega
    subst this; rfl
  · simp only [e1, e2, if_true, if_false]
    have : 100 * f = 4 * ae := by omega
    have : f = 4 * ae / 100 := by omega
    rw [this]
  · simp only [e1, e2, if_true, if_false]
    have : 100 * f' = 4 * ae := by omega
    have : f' = 4 * ae / 100 := by omega
    rw [this]
  · simp only [e1, e2, if_false]

/-! ## Art. 44, 46, 47, 48: measure 3 -/

/-- Beneficiaries of measure 3 (art. 43); an EGZC has the form of an OP or not. -/
inductive Beneficiario3
  | op | assocCoop | egzc (formaOP : Bool)
  deriving DecidableEq, Repr

/-- An apicultor enrolled in the application: transhumant apiaries declared, and whether he reported transhumance to
DGAV in the previous ano apícola. -/
structure ApicultorInscrito where
  apiariosTransumantes : Nat
  comunicouTransumancia : Bool

/-- Source: Portaria 286-A/2016 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Only apicultores who reported transhumance count. -/
def apiariosRelevantes44 (as : List ApicultorInscrito) : Nat :=
  (as.filter (·.comunicouTransumancia)).foldr (fun a s => a.apiariosTransumantes + s) 0

/-- Source: Portaria 286-A/2016 [decreto] art. 44 n.º 1 c) (vigor 1900-01-01). Minimum transhumant apiaries: 25 (OP,
associations, cooperatives), 15 for EGZC (d)). -/
def minimoApiarios44 : Beneficiario3 → Nat
  | .egzc _ => 15
  | _ => 25

/-- Source: Portaria 286-A/2016 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Access: applications to 1A and 2A (2A waived
in the RA islands recognised free of varroose), three quotes above 5 000 €, and the apiary minimum. -/
def acesso44 (b : Beneficiario3) (candidatou1A candidatou2A dispensa2ARA : Bool) (investimento : Cents)
    (orcamentos : Nat) (justificacao : Bool) (apiarios : Nat) : Bool :=
  candidatou1A && (candidatou2A || dispensa2ARA) &&
  (decide (investimento ≤ 500000) || (decide (3 ≤ orcamentos) && justificacao)) &&
  decide (minimoApiarios44 b ≤ apiarios)

/-- Source: Portaria 286-A/2016 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Ranking class (1 = first); `none` if the
candidate fits no class. -/
def classe46 : Beneficiario3 → Nat → Option Nat
  | .egzc true, _ => some 1
  | .egzc false, _ => some 2
  | .op, n => if 25 < n then some 3 else none
  | .assocCoop, n => if 25 ≤ n then some 4 else none

/-- Finding: an OP with exactly 25 transhumant apiaries that is not an EGZC, an association or a
cooperative (`.op`) is eligible under 44 but has no class under 46. -/
theorem classe46_lacuna_op25 :
    acesso44 .op true true false 0 0 false 25 = true ∧ classe46 .op 25 = none := by decide

/-- That OP is the only eligible candidate without a class. -/
theorem classe46_so_falta_op25 (b : Beneficiario3) (n : Nat) (h : minimoApiarios44 b ≤ n)
    (hc : classe46 b n = none) : b = .op ∧ n = 25 := by
  cases b with
  | op =>
    simp [minimoApiarios44] at h
    simp [classe46] at hc
    exact ⟨rfl, by omega⟩
  | assocCoop =>
    simp [minimoApiarios44] at h
    simp [classe46] at hc
    omega
  | egzc f => cases f <;> simp [classe46] at hc

/-- A candidature as seen by the ranking. -/
structure Cand46 where
  beneficiario : Beneficiario3
  apiarios : Nat
  operacoesTransumancia : Nat
  investimento : Cents

/-- Source: Portaria 286-A/2016 [decreto] art. 46 (vigor 1900-01-01). `a` ranks strictly before `b`: lower class; on a
tie more transhumance operations (n.º 2 a)); then lower investment per operation (b)). -/
def precede46 (a b : Cand46) : Bool :=
  match classe46 a.beneficiario a.apiarios, classe46 b.beneficiario b.apiarios with
  | some ca, some cb =>
    decide (ca < cb) ||
    (ca == cb && (decide (b.operacoesTransumancia < a.operacoesTransumancia) ||
      (a.operacoesTransumancia == b.operacoesTransumancia &&
        decide (a.investimento * b.operacoesTransumancia < b.investimento * a.operacoesTransumancia))))
  | some _, none => true
  | none, _ => false

/-- Source: Portaria 286-A/2016 [decreto] art. 47 a) (vigor 1900-01-01). Equipment kept until five years after the end
of the ano apícola in which the aid was paid. -/
def fimManutencao47 (pagamento : Date) : Date := ⟨anoApicolaDe pagamento + 5, 7, 31⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 47 (vigor 1900-01-01). No disposal before the end of the period, and the
supplier selected under 44 n.º 1 b). -/
def cumpre47 (pagamento : Date) (alienacao : Option Date) (fornecedorSelecionado : Bool) : Bool :=
  (match alienacao with
   | none => true
   | some d => decide (fimManutencao47 pagamento ≤ d)) && fornecedorSelecionado

theorem fornecedor47_obrigatorio (pagamento : Date) : cumpre47 pagamento none false = false := by
  simp [cumpre47]

/-- The measure 3 retention period (47) never ends before the measure 1B one (19) for the same payment date. -/
theorem manutencao47_cobre_19 (p : Date) (hm : p.m ≤ 12) (hd : p.d ≤ 31) :
    fimManutencao19 p ≤ fimManutencao47 p := by
  show (fimManutencao19 p).key ≤ (fimManutencao47 p).key
  have hmin := Nat.min_le_left p.d (Date.daysInMonth (p.y + 5) p.m)
  simp only [fimManutencao19, fimManutencao47, addYears, anoApicolaDe, Date.key] at *
  split <;> omega

/-- Source: Portaria 286-A/2016 [decreto] art. 48 (vigor 1900-01-01). 75 % of eligible equipment costs, at most 25 000 € per beneficiary. -/
def ajuda48 (custo : Cents) : Cents := min (75 * custo / 100) 2500000

/-! ## Art. 55: measure 4 -/

/-- Beneficiary form for the art. 55 ceilings. -/
inductive Forma55
  | op | assocCoop
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Ceilings: 5 000 € for OP, 2 500 € for associations and cooperatives. -/
def teto55 : Forma55 → Cents
  | .op => 500000
  | .assocCoop => 250000

/-- Source: Portaria 286-A/2016 [decreto] art. 55 n.º 2 (vigor 1900-01-01). 75 % of eligible analysis costs, up to the ceiling. -/
def ajuda55 (f : Forma55) (custo : Cents) : Cents := min (75 * custo / 100) (teto55 f)

/-- The measure 4 ceilings bind from 6 666,67 € (OP) and 3 333,34 € (associations) of costs. -/
theorem ajuda55_teto (c : Cents) :
    (666667 ≤ c → ajuda55 .op c = 500000) ∧ (333334 ≤ c → ajuda55 .assocCoop c = 250000) := by
  simp only [ajuda55, teto55]; unfold Cents at *; constructor <;> intro h <;> omega

/-! ## Art. 59: measure 5 -/

/-- Source: Portaria 286-A/2016 [decreto] art. 59 (vigor 1900-01-01). Queens distributed to apicultores with at least
50 colmeias, native, selected, fertilised and from a DGAV-approved rearing centre. -/
def despesaElegivel59 (colmeiasApicultor : Nat) (rainhaAutoctoneSelecionadaFecundada centroAprovadoDGAV : Bool) : Bool :=
  decide (50 ≤ colmeiasApicultor) && rainhaAutoctoneSelecionadaFecundada && centroAprovadoDGAV

/-! ## Art. 78: payment requests -/

/-- Source: Portaria 286-A/2016 [decreto] art. 78 n.º 4 (vigor 2018-06-19). Requests for ano apícola Y are due by 1 August Y. -/
def limitePedido78 (y : Nat) : Date := ⟨y, 8, 1⟩

/-- Source: Portaria 286-A/2016 [decreto] art. 78 (vigor 2018-06-19). At most three interim requests and one final per
year, all by 1 August (n.º 4); for 1B, 1C and 4 with invoice and bank proof (n.º 3); the first 1B request with the
HACCP documents (n.º 5). -/
def pedidosValidos78 (y : Nat) (m : Medida) (intermedios finais : Nat) (datas : List Date)
    (comprovativos documentosHACCPNoPrimeiro : Bool) : Bool :=
  decide (intermedios ≤ 3) && decide (finais ≤ 1) && datas.all (fun d => decide (d ≤ limitePedido78 y)) &&
  ((m != .m1B && m != .m1C && m != .m4) || comprovativos) &&
  (m != .m1B || documentosHACCPNoPrimeiro)

/-- Source: Portaria 286-A/2016 [decreto] art. 78 n.º 6 (vigor 2018-06-19). Measure 6: IFAP forwards within 5 working
days, the evaluator answers within 15. -/
def tramitacaoPedido6_78 (diasRemessa diasParecer : Nat) : Bool := diasRemessa ≤ 5 && diasParecer ≤ 15

/-- The final payment request is due the day after execution must end (77). -/
theorem limitePedido78_dia_seguinte :
    ∀ y ∈ [2017, 2018, 2019], Date.addDays (execFim77 y) 1 = limitePedido78 y := by decide +kernel

/-! ## Art. 83, 85: reporting -/

/-- Source: Portaria 286-A/2016 [decreto] art. 83 n.º 1 (vigor 1900-01-01). Indicators reach the GPP by 12 January of each year. -/
def indicadoresAtempados83 (ano : Nat) (d : Date) : Bool := decide (d ≤ ⟨ano, 1, 12⟩)

/-- Senders of art. 85. -/
inductive Remetente85
  | avaliadores | ifapFinanceiro | unioesFederacoes | ifapControlos | dgav
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 85 (vigor 1900-01-01). Deadlines for reports to the GPP for year `ano`:
31 December (n.º 1), end of the ano apícola (n.º 2), 12 December for DGAV figures (n.º 3). -/
def prazo85 (ano : Nat) : Remetente85 → Date
  | .avaliadores | .ifapFinanceiro | .unioesFederacoes => ⟨ano, 12, 31⟩
  | .ifapControlos => anoApicolaFim ano
  | .dgav => ⟨ano, 12, 12⟩

/-! ## Art. 84: GAPA -/

/-- Members of the GAPA (art. 84 n.º 2 a) to m)). -/
inductive MembroGAPA
  | gpp | ifap | drap | drAcores | drMadeira | dgav | icnf | iniav | fnap | confagri | cap | cna | fenapicola
  deriving DecidableEq, Repr

/-- Source: Portaria 286-A/2016 [decreto] art. 84 n.º 2 (vigor 2018-06-19). One representative per entity a) to m). -/
def membrosGAPA : List MembroGAPA :=
  [.gpp, .ifap, .drap, .drAcores, .drMadeira, .dgav, .icnf, .iniav, .fnap, .confagri, .cap, .cna, .fenapicola]

/-- Source: Portaria 286-A/2016 [decreto] art. 84 n.º 4 (vigor 2018-06-19). Convened by the president, or at the request
of at least one third of the members. -/
def convocacaoValida84 (peloPresidente : Bool) (requerentes : Nat) : Bool :=
  peloPresidente || decide (membrosGAPA.length ≤ 3 * requerentes)

theorem convocacao84_cinco (k : Nat) : convocacaoValida84 false k = true ↔ 5 ≤ k := by
  simp [convocacaoValida84, membrosGAPA]; omega

/-- Source: Portaria 286-A/2016 [decreto] art. 84 n.º 5 (vigor 2018-06-19). Permanent section: a), b), f), g). -/
def seccaoPermanente84 : List MembroGAPA := [.gpp, .ifap, .dgav, .icnf]

/-- Source: Portaria 286-A/2016 [decreto] art. 84 n.º 6 (vigor 2018-06-19). Entities b) to k) name representatives
within 10 working days of entry into force; l) and m) are not covered. -/
def indicacaoDevida84 (m : MembroGAPA) : Bool :=
  m != .gpp && m != .cna && m != .fenapicola

def indicacaoAtempada84 (m : MembroGAPA) (diasUteis : Nat) : Bool := !indicacaoDevida84 m || diasUteis ≤ 10

end Law.Acts.Portaria_286_A_2016.P007
