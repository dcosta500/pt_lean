import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 325/2023 (Regulamento específico da área temática Demografia, Qualificações e Inclusão), part 13

## Articles formalized
Anexo: 7 (salary arrears requirement; debarment after very serious labour violations), 8 (beneficiary
obligations, 90 working-day start deadline), 13 (integrated training applications: single objective, exclusion of
other applications, 10 % cap on technical support, exclusive liability of the coordinator), 22 (eligibility period:
60 working days before application up to the final-balance request; public bodies; 2022-01-01 retroaction for CDCT;
extension), 24 (material deprivation: 1 %, 7 %, 7 % flat rates and the n.º 2 shield), 25 (trainee charges: grants,
wage formula, transport, meals, dependants, lodging, caps, attendance, the n.º 11 formula, payment channel, repeats),
26 (trainers: internal-pay cap, € 35/30/25 hourly standard values, average test, 150 % per-hour test), 28 (C/H/F
indicator with € 3 default, no increase of total approved cost), 30 (exceptions to arts. 23-29; FTJ), 32 (maximum
EU co-financing rates), 35 (advance conditions, 12-month reimbursement rule, 90 working-day final balance),
36 (penalty for missed indicators: 0,5 p.p. per p.p., caps 5 p.p. / 5 %), 37 (reduction vs revocation grounds),
57-C, 57-M, 59, 66, 81, 82 (eligible recipients / actions).
Triaged: 80 (objectives), 86 (scope, regulated by Portaria 203/2013).

## Modelling choices and readings
* Money is cents (`Cents`), rates milli-percent (`Rate`, 1 % = 1000). Percentages of money are floored to the cent;
  the statute does not say how to round. The IAS and the public-sector meal allowance are parameters.
* Working-day periods (8 e), 22 n.º 1, 35 n.º 6) use an input calendar `isWorkingDay`. A period of
  k working days ends on its last working day. The window of 22 n.º 1 opens on the 60th working
  day before the application: `e` is inside when fewer than 60 working days lie strictly between
  the two.
* Years and months are added on the calendar (same day number; month overflow not clamped).
* 7 n.º 2: the condemnation date `C` and the date of trânsito em julgado `T` are separate inputs (`C ≤ T`); the ban
  lasts 3 years from `T`, or longer if the decision says so (`periodoDecisao`).
* 25 n.º 1 c): «que não sejam beneficiários da bolsa prevista na alínea a)» is read as qualifying only the
  unemployed / at-risk group, not the social-exclusion or disability groups.
* 25 n.º 16: +10 p.p. of IAS on the 50 % cap of h) per child beyond the second.
* 26 n.º 2: levels 6 and above € 35, 4-5 € 30, 1-3 € 25 per hour (VAT added when due and not recoverable is outside
  the cap). n.º 4 caps the operation-wide average; n.º 5 caps each hour at 150 % of the standard value.
* 32: specific rules (n.º 2 material deprivation, n.º 3 FTJ, n.º 4 Alentejo 4G) take precedence over n.º 1.
* 36 n.º 7: the deficit in p.p. is floored to whole points («por cada ponto percentual»).

## Notes (not findings)
* 25 n.º 11: `Vbp = Nhf·Vb·12/(52·30)` equals Vb at 130 hours a month and exceeds it above
  (`bolsaFormacao_excede_teto`), while 25 n.º 1 c) caps the grant at 50 % / 65 % IAS «em regra». The cap of c)
  bounds what is eligible, so the excess is read as ineligible (`bolsaFormacaoElegivel` takes the minimum).
* 36 n.º 7 lets the reduction be taken on the rate or on the cost; for any rate below 100 % the cost option is the
  milder one (`reducaoCusto_mais_branda`). Who chooses is left open, except n.º 8 (cost option forced).
* 32 n.º 1 a) is «sem prejuízo» of n.ºs 2-4, but b) and c) are not; FTJ operations in the Algarve or Lisbon
  programmes are still read under n.º 3 as the specific rule.
* 22 n.º 6 and 35 n.º 8 agree: an authorised extension of the final-balance deadline moves the end of the
  eligibility period (`fimElegibilidade_igual_prazoSaldo`).
* 26 n.º 5 ends without a full stop in the DB text («os valores constantes do n.º 2»); nothing is missing.

## Findings
* `prazo_tres_anos_inerte`, `lacuna_terceiro_ano`: depends on the reading. By 7 n.º 2, those
  condemned «nos dois anos anteriores à apresentação da candidatura, devem ficar impedidas de aceder
  aos fundos europeus, por um período de três anos, a contar do trânsito em julgado da decisão
  condenatória».
  - If the two-year test is repeated in each application (`impedido`), the trigger already implies
    that the ban is running, and an application filed between 2 and 3 years after the condemnation
    is not barred although the three years are still running: the third year (and any longer period
    set by the decision) never stops an application.
  - If the two years only delimit the application in which the condemnation is verified, the
    three-year ban then holds for all: it is a ban on access to the funds, not only on applying. No
    defect. No theorem encodes this reading.

  Checked: DL 20-A/2023 art. 14 n.º 1 j) only requires not being barred «nos termos do artigo 16.º»,
  and art. 16 has no ban for very serious breaches of labour law in general that would close the gap
  (its n.º 3, on unlawful dismissal of pregnant workers, uses the same two-year trigger with a
  three-year ban).

## Left out
The content of arts. 13, 15, 18, 20, 22, 23, 28, 33, 34 of DL 20-A/2023 (cited, not read), the meal-allowance and per-diem
regimes (parameters), the content of the avisos (inputs), Portaria 70/2022 definitions behind art. 66.
-/

namespace Law.Acts.Portaria_325_2023.P013

open Law
open Law.Prazos (calendario dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- `k` years later, same day and month. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- `k` months later, same day number (not clamped to month length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := (t.m - 1) + k
  { y := t.y + total / 12, m := total % 12 + 1, d := t.d }

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 7 — eligibility of beneficiaries -/

/-- Source: Portaria 325/2023 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Declaration of no salary arrears, true at
the application date and until the operation is concluded. -/
def requisitoSalarios (declaracaoEntregue semAtrasoNaCandidatura semAtrasoAteConclusao : Bool) : Bool :=
  declaracaoEntregue && semAtrasoNaCandidatura && semAtrasoAteConclusao

/-- Source: Portaria 325/2023 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Condemnation (date `C`) for a very serious
labour violation in the two years before the application `A`. -/
def condenadoNosDoisAnos (muitoGrave : Bool) (C A : Date) : Prop :=
  muitoGrave = true ∧ C < A ∧ A ≤ addYears C 2

/-- Source: Portaria 325/2023 [anexo] art. 7 n.º 2 (vigor 1900-01-01). End of the ban: 3 years from the trânsito
em julgado `T`, or the longer period set by the decision (in years). -/
def fimImpedimento (T : Date) (periodoDecisao : Nat) : Date := addYears T (max 3 periodoDecisao)

/-- Source: Portaria 325/2023 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Applicant barred from EU funds at the
application date `A`: condemned in the two years before, and the ban still running. -/
def impedido (muitoGrave : Bool) (C T A : Date) (periodoDecisao : Nat) : Prop :=
  condenadoNosDoisAnos muitoGrave C A ∧ A < fimImpedimento T periodoDecisao

/-- Finding that depends on the reading: if the two-year test is repeated in each application, the
trigger already implies the ban is running and the 3-year duration never decides an application. If
the two years only delimit the application in which the condemnation is verified, there is no
defect. -/
theorem prazo_tres_anos_inerte (mg : Bool) (C T A : Date) (p : Nat) (hCT : C ≤ T)
    (h : condenadoNosDoisAnos mg C A) : impedido mg C T A p := by
  refine ⟨h, ?_⟩
  obtain ⟨_, _, h2⟩ := h
  change A.key ≤ (addYears C 2).key at h2
  change C.key ≤ T.key at hCT
  change A.key < (fimImpedimento T p).key
  simp only [fimImpedimento, addYears, Date.key] at *
  have : 3 ≤ max 3 p := Nat.le_max_left _ _
  generalize max 3 p = q at *
  omega

/-- Finding that depends on the reading: condemned (and final) on 2023-01-10, applying on
2025-06-01. If the two-year test is repeated in each application, this one is not barred, although
the 3-year ban runs until 2026-01-10. If the two years only delimit the application in which the
condemnation is verified, there is no defect. -/
theorem lacuna_terceiro_ano :
    let C : Date := ⟨2023, 1, 10⟩
    let A : Date := ⟨2025, 6, 1⟩
    A < fimImpedimento C 0 ∧ ¬ impedido true C C A 0 := by
  refine ⟨by decide, ?_⟩
  intro ⟨⟨_, _, h⟩, _⟩
  exact absurd h (by decide)

/-! ## Art. 8 — obligations of beneficiaries -/

/-- Source: Portaria 325/2023 [anexo] art. 8 e) (vigor 1900-01-01). Execution must start within 90 working days of
the start date set in the approval decision, unless a reasoned motive is accepted by the managing authority. -/
def inicioExecucaoTempestivo (isWorkingDay : Date → Bool) (inicioPrevisto inicioEfetivo : Date)
    (motivoAceite : Bool) : Bool :=
  decide (inicioEfetivo ≤ inicioPrevisto) ||
    dentroDeDiasUteis (porData isWorkingDay) inicioPrevisto 90 inicioEfetivo || motivoAceite

/-- Source: Portaria 325/2023 [anexo] art. 8 (vigor 1900-01-01). Obligations a)-e): supply elements in time, ask
authorisation for relevant changes, no diversion/lease/sale/encumbrance of assets in the defined period without
prior authorisation, public procurement when applicable, timely start. -/
def cumpreObrigacoes (elementosNoPrazo alteracoesAutorizadas : Bool)
    (onerouBensNoPeriodo autorizacaoPrevia : Bool) (contratacaoAplicavel cumpreContratacao : Bool)
    (inicioTempestivo : Bool) : Bool :=
  elementosNoPrazo && alteracoesAutorizadas && (!onerouBensNoPeriodo || autorizacaoPrevia) &&
    (!contratacaoAplicavel || cumpreContratacao) && inicioTempestivo

/-! ## Art. 13 — integrated training applications (CIF) -/

/-- Source: Portaria 325/2023 [anexo] art. 13 n.º 1 a) (vigor 1900-01-01). A CIF may cover several operation
types but all within a single specific objective. -/
def cifObjetivoUnico (objetivosEspecificos : List Nat) : Bool :=
  match objetivosEspecificos with
  | [] => false
  | o :: os => os.all (· == o)

/-- Source: Portaria 325/2023 [anexo] art. 13 n.º 1 b) (vigor 1900-01-01). Social partners and their associated
organisations in a CIF may not submit any other application (even individually) in the same call. -/
def podeApresentarOutra (integraCIF mesmoConcurso : Bool) : Bool := !(integraCIF && mesmoConcurso)

/-- Source: Portaria 325/2023 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Funding of the technical support structures
capped at 10 % of the approved value adjusted to execution at the final balance. -/
def tetoApoioTecnicoCIF (valorAprovadoAjustado : Cents) : Cents := pct valorAprovadoAjustado 10000

/-- Who must refund under a CIF. -/
inductive Responsavel where
  | coordenador | associada
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Towards the managing authorities, the
coordinating social partner alone answers for the full refund, whoever caused it (n.º 5: internal recourse only). -/
def responsavelPeranteAG (_causadoPor : Responsavel) : Responsavel := .coordenador

/-! ## Art. 22 — eligibility period of expenses -/

/-- Source: Portaria 325/2023 [anexo] art. 35 n.º 6 (vigor 2024-04-18). The final-balance request is due by the
aviso deadline, at most 90 working days after conclusion (90 by default); n.º 7 lets the managing authority
authorise a longer deadline on request. Returns whether a submission date is on time. -/
def saldoTempestivo (isWorkingDay : Date → Bool) (conclusao submissao : Date) (prazoAviso : Option Nat)
    (prorrogacao : Option Date) : Bool :=
  let k := min 90 (prazoAviso.getD 90)
  dentroDeDiasUteis (porData isWorkingDay) conclusao k submissao ||
    (match prorrogacao with | some d => decide (submissao ≤ d) | none => false)

/-- Source: Portaria 325/2023 [anexo] art. 22 n.º 1 (vigor 2026-02-21). Start window: 60 working days before the
application (n.º 2: no start limit for the public bodies of DL 20-A/2023 art. 13 n.º 2; n.º 4: CDCT operations may
go back to 2022-01-01 for expenses incurred and paid). Source: Portaria 325/2023 [anexo] art. 22 n.º 2 (vigor
2026-02-21). Source: Portaria 325/2023 [anexo] art. 22 n.º 4 (vigor 2026-02-21). -/
def inicioElegivel (isWorkingDay : Date → Bool) (e candidatura : Date)
    (organismoPublicoArt13n2 cdct pagaPeloBeneficiario : Bool) : Bool :=
  decide (candidatura ≤ e) || dentroDeDiasUteis (porData isWorkingDay) e 60 candidatura ||
    organismoPublicoArt13n2 ||
    (cdct && pagaPeloBeneficiario && decide ((⟨2022, 1, 1⟩ : Date) ≤ e))

/-- With the national holidays: the 90 working days from 7 January 2026 end on Friday, 15 May. The
60 before an application of 3 June start on Monday, 9 March. The Saturdays next to them are
outside. -/
example :
    let util := fun t : Date => calendario.biz t.toDays
    [⟨2026, 5, 15⟩, ⟨2026, 5, 16⟩].map (inicioExecucaoTempestivo util ⟨2026, 1, 7⟩ · false) =
      [true, false] ∧
    [⟨2026, 5, 15⟩, ⟨2026, 5, 16⟩].map (saldoTempestivo util ⟨2026, 1, 7⟩ · none none) =
      [true, false] ∧
    [⟨2026, 3, 9⟩, ⟨2026, 3, 7⟩].map (inicioElegivel util · ⟨2026, 6, 3⟩ false false false) =
      [true, false] := by
  decide +kernel

/-- Source: Portaria 325/2023 [anexo] art. 22 n.º 6 (vigor 2026-02-21). End of the eligibility period: the date of
submission of the final-balance request; with an authorised extension, expenses up to the new date are eligible
(35 n.º 8: the deadline is the limit of the eligibility period). Source: Portaria 325/2023 [anexo] art. 35 n.º 8
(vigor 2024-04-18). -/
def fimElegivel (e submissaoSaldo : Date) (prorrogacao : Option Date) : Bool :=
  decide (e ≤ submissaoSaldo) || (match prorrogacao with | some d => decide (e ≤ d) | none => false)

/-- Source: Portaria 325/2023 [anexo] art. 22 n.º 1 (vigor 2026-02-21). Expense date within the eligibility period
(n.º 5 FTJ avisos fix their own period: the caller substitutes it). -/
def despesaNoPeriodo (isWorkingDay : Date → Bool) (e candidatura submissaoSaldo : Date) (prorrogacao : Option Date)
    (organismoPublicoArt13n2 cdct pagaPeloBeneficiario : Bool) : Bool :=
  inicioElegivel isWorkingDay e candidatura organismoPublicoArt13n2 cdct pagaPeloBeneficiario &&
    fimElegivel e submissaoSaldo prorrogacao

/-- 22 n.º 6 and 35 n.º 8 agree: expenses up to the authorised new date are inside the period. -/
theorem fimElegibilidade_igual_prazoSaldo (e s d : Date) (h : e ≤ d) : fimElegivel e s (some d) = true := by
  simp [fimElegivel, h]

/-- 22 n.º 2: public bodies have no start limit at all, however old the expense. -/
theorem organismoPublico_sem_limite (w : Date → Bool) (e c : Date) (cdct pago : Bool) :
    inicioElegivel w e c true cdct pago = true := by
  simp [inicioElegivel]

/-! ## Art. 24 — material deprivation -/

/-- Source: Portaria 325/2023 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Eligible amounts: a) acquisition of food /
basic goods; b) 1 % flat rate on it for transport and storage by public bodies supplying partners (when not in a));
c) 7 % for administrative, transport, storage and indirect-distribution costs of partner organisations;
d) 7 % for accompanying measures, on evidence; e) e-card system costs. -/
structure Privacao where
  aquisicao : Cents
  transportePeloOrganismo : Bool
  custosCParceiras : Bool
  evidenciaMedidasD : Bool
  sistemaCartoes : Cents
  deriving Repr

/-- Source: Portaria 325/2023 [anexo] art. 24 n.º 2 (vigor 1900-01-01). When the reduction of a) results from the
purchasing body's non-compliance, the c) and d) flat rates are computed on the unreduced acquisition amount. -/
def elegivelPrivacao (p : Privacao) (reducaoA : Cents) (reducaoPorIncumprimentoOrganismo : Bool) : Cents :=
  let aRed := p.aquisicao - reducaoA
  let baseCD := if reducaoPorIncumprimentoOrganismo then p.aquisicao else aRed
  aRed + (if p.transportePeloOrganismo then pct aRed 1000 else 0) +
    (if p.custosCParceiras then pct baseCD 7000 else 0) +
    (if p.evidenciaMedidasD then pct baseCD 7000 else 0) + p.sistemaCartoes

/-- 24 n.º 2 shields the partners: a reduction caused by the purchasing body never lowers the c) + d) amounts. -/
theorem escudo_parceiras (p : Privacao) (r : Cents) (hr : 0 ≤ r) :
    (if p.custosCParceiras then pct p.aquisicao 7000 else 0) ≥
      (if p.custosCParceiras then pct (p.aquisicao - r) 7000 else 0) := by
  split
  · simp only [pct]
    exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_right (Int.sub_le_self _ hr) (by decide))
  · exact Int.le_refl _

/-! ## Art. 25 — charges with trainees -/

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 a) (vigor 1900-01-01). Professionalisation grant: 15 % IAS a
month (alternance, or during on-the-job training); up to 25 % IAS for persons with disability. Returns the cap. -/
def bolsaProfissionalizacao (ias : Cents) (deficiencia : Bool) : Cents :=
  if deficiencia then pct ias 25000 else pct ias 15000

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). Training grant recipients: unemployed or
at risk of unemployment not receiving the a) grant; persons at risk of social exclusion; persons with disability. -/
def elegivelBolsaFormacao (desempregadoOuRisco recebeBolsaA riscoExclusao deficiencia : Bool) : Bool :=
  (desempregadoOuRisco && !recebeBolsaA) || riscoExclusao || deficiencia

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). Maximum monthly training grant: 50 % IAS,
65 % for persons with disability ("em regra"). -/
def tetoBolsaFormacao (ias : Cents) (deficiencia : Bool) : Cents :=
  if deficiencia then pct ias 65000 else pct ias 50000

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 11 (vigor 1900-01-01). Vbp = [Nhf × Vb × 12]/[52 × 30], floored to
the cent. -/
def bolsaFormacaoMensal (nhf : Nat) (vb : Cents) : Cents := (nhf : Int) * vb * 12 / (52 * 30)

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). Eligible monthly grant: the n.º 11
amount, bounded by the c) cap (Vb is the cap itself). -/
def bolsaFormacaoElegivel (ias : Cents) (deficiencia : Bool) (nhf : Nat) : Cents :=
  let vb := tetoBolsaFormacao ias deficiencia
  min (bolsaFormacaoMensal nhf vb) vb

/-- Note: above 130 hours a month the n.º 11 formula (before flooring) exceeds Vb, i.e. the c) cap. -/
theorem bolsaFormacao_excede_teto (vb : Cents) (hv : 0 < vb) (nhf : Nat) (h : 130 < nhf) :
    vb * (52 * 30) < (nhf : Int) * vb * 12 := by
  simp only [Cents] at *
  have h1 : (131 : Int) * vb ≤ (nhf : Int) * vb :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  have h2 : (nhf : Int) * vb * 12 ≥ 131 * vb * 12 := by
    rw [Int.mul_assoc, Int.mul_assoc 131]
    rw [Int.mul_comm vb 12, ← Int.mul_assoc, ← Int.mul_assoc]
    rw [Int.mul_comm (nhf : Int) 12, Int.mul_comm 131 12, Int.mul_assoc, Int.mul_assoc]
    exact Int.mul_le_mul_of_nonneg_left h1 (by decide)
  omega

/-- At exactly 130 hours the formula gives Vb. -/
theorem bolsaFormacao_130h (vb : Cents) : bolsaFormacaoMensal 130 vb = vb := by
  unfold bolsaFormacaoMensal
  rw [show ((130 : Nat) : Int) * vb * 12 = vb * (52 * 30) by
    rw [Int.mul_comm _ vb, Int.mul_assoc]; rfl]
  exact Int.mul_ediv_cancel vb (by decide)

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 e) (vigor 1900-01-01). Hourly wage charge of employees in
training during working time, (Rbm × m)/(48 × n), floored to the cent; zero hours give zero. -/
def encargoHoraAtivo (rbm : Cents) (m n : Nat) : Cents := rbm * m / (48 * n)

/-- Transport forms of 25 n.º 1 f). -/
inductive Transporte where
  | especie | coletivo | subsidio | cumulacao | deficienciaOutros | partilhaTurmas
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 f) (vigor 1900-01-01). Transport: i) in kind, up to the iii)
cap; ii) collective transport cost; iii) subsidy up to 30 % IAS a month, only if collective transport does not exist
or cannot be used and the trainee gets no lodging allowance; iv) cumulation if reasoned and authorised; v) other
means for trainees with conditioned disability; vi) "Partilha de Turmas" pilot. Returns whether the form is allowed
and its monthly cap (`none` = actual cost). -/
def transporte (ias : Cents) (forma : Transporte) (semColetivo recebeAlojamento autorizado
    deficienciaCondicionada partilhaTurmas : Bool) : Bool × Option Cents :=
  match forma with
  | .especie => (true, some (pct ias 30000))
  | .coletivo => (true, none)
  | .subsidio => (semColetivo && !recebeAlojamento, some (pct ias 30000))
  | .cumulacao => (autorizado, none)
  | .deficienciaOutros => (deficienciaCondicionada, none)
  | .partilhaTurmas => (partilhaTurmas, none)

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 g) (vigor 1900-01-01). Meals: one allowance equal to the public
sector meal allowance (employed trainees only if training is on their own initiative); a second one when a lodging
allowance is granted. Returns the monthly cap given the daily allowance and days. -/
def alimentacao (subsidioRefeicaoDia : Cents) (dias : Nat) (empregado iniciativaPropria recebeAlojamento : Bool) :
    Cents :=
  if empregado && !iniciativaPropria then 0
  else (if recebeAlojamento then 2 else 1) * subsidioRefeicaoDia * dias

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 h) (vigor 1900-01-01). Care of dependants: up to 50 % IAS a
month, plus 10 p.p. per child beyond the second when they must be entrusted to third parties (n.º 16).
Source: Portaria 325/2023 [anexo] art. 25 n.º 16 (vigor 1900-01-01). -/
def tetoAcolhimento (ias : Cents) (filhos : Nat) (confiadosATerceiros : Bool) : Cents :=
  let extra := if confiadosATerceiros then filhos - 2 else 0
  pct ias (50000 + 10000 * (extra : Int))

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 1 j) (vigor 1900-01-01). Lodging allowance up to 50 % IAS a
month when training is 50 km or more from home, or no collective transport fits the timetable (n.º 2: may be in
kind within the same cap). Returns `some cap` when eligible. -/
def alojamento (ias : Cents) (distanciaKm : Nat) (semTransporteCompativel : Bool) : Option Cents :=
  if 50 ≤ distanciaKm || semTransporteCompativel then some (pct ias 50000) else none

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 7 (vigor 1900-01-01). Fisheries professionals without (or with
interrupted) contract in training aimed at them: up to 70 % IAS a month. Source: Portaria 325/2023 [anexo]
art. 25 n.º 8 (vigor 1900-01-01). Same cap for non-entrepreneur farmers, family and casual farm labour. -/
def tetoApoioPescaAgricultura (ias : Cents) : Cents := pct ias 70000

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 15 (vigor 1900-01-01). Transport f) plus meals g) at most 100 %
IAS a month, except for the f) v) case (n.º 3: the managing authority may authorise other values case by case). -/
def respeitaTetoFG (ias transporteMes alimentacaoMes : Cents) (casoFv autorizacaoN3 : Bool) : Bool :=
  casoFv || autorizacaoN3 || decide (transporteMes + alimentacaoMes ≤ ias)

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 10 (vigor 1900-01-01). Absence hours counted as attended for the
a) and c) grants: justified ones only, up to 10 % of the total hours of the course (unless the managing authority
fixed otherwise). Source: Portaria 325/2023 [anexo] art. 25 n.º 9 (vigor 1900-01-01). Grants and meals depend on
recorded attendance. -/
def horasRelevantes (horasFrequentadas faltasJustificadas horasTotais : Nat) (limiteAG : Option Nat) : Nat :=
  horasFrequentadas + min faltasJustificadas (limiteAG.getD (horasTotais / 10))

/-- Payment channel of 25 n.º 12-14. -/
inductive Canal where
  | contaFormando | contaEncarregado | outra | estabelecimentoPrisional
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 12 (vigor 1900-01-01). Monthly bank transfer to an account held
by the trainee; n.º 13 guardian's account for minors, or another way if authorised; n.º 14 other way (e.g. the
prison) if banking inhibition, authorised by the AG and by the trainee. Source: Portaria 325/2023 [anexo]
art. 25 n.º 13 (vigor 1900-01-01). Source: Portaria 325/2023 [anexo] art. 25 n.º 14 (vigor 1900-01-01). -/
def canalAdmitido (c : Canal) (titularConta menor inibicao autorizadoAG autorizadoFormando : Bool) : Bool :=
  match c with
  | .contaFormando => titularConta
  | .contaEncarregado => menor
  | .outra => (menor || inibicao) && autorizadoAG
  | .estabelecimentoPrisional => inibicao && autorizadoAG && autorizadoFormando

/-- Source: Portaria 325/2023 [anexo] art. 25 n.º 17 (vigor 1900-01-01). Support for repeating the same course: the
previous one not completed for an "atendível" motive, or a modular course where re-entry allows certification;
n.º 18: or regulated professions legally requiring repetition. Source: Portaria 325/2023 [anexo] art. 25 n.º 18
(vigor 1900-01-01). -/
def apoioRepeticao (naoConcluidaMotivoAtendivel modularReingressoCertifica profissaoRegulamentadaExige : Bool) :
    Bool :=
  naoConcluidaMotivoAtendivel || modularReingressoCertifica || profissaoRegulamentadaExige

/-! ## Art. 26 — charges with trainers -/

/-- Source: Portaria 325/2023 [anexo] art. 26 n.º 1 a) (vigor 1900-01-01). Internal trainers: monthly pay (base +
regular items + overtime) must not exceed the base pay of top-level (1.º grau) directors without representation
expenses, unless set by law or collective agreement; overtime must respect its legal regime. -/
def remuneracaoInternaElegivel (remuneracaoMes tetoDirecaoSuperior : Cents) (fixadaPorLeiOuIRCT
    regimeSuplementarCumprido : Bool) : Bool :=
  regimeSuplementarCumprido && (fixadaPorLeiOuIRCT || decide (remuneracaoMes ≤ tetoDirecaoSuperior))

/-- Source: Portaria 325/2023 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Standard hourly value for external trainers
by qualification level: 6+ € 35, 4-5 € 30, 1-3 € 25. -/
def valorPadrao (nivel : Nat) : Cents :=
  if 6 ≤ nivel then 3500 else if 4 ≤ nivel then 3000 else 2500

/-- Source: Portaria 325/2023 [anexo] art. 26 n.º 4 (vigor 1900-01-01). The operation's average T1/T2 must not
exceed the standard value (checked at application and at final balance); n.º 5: no single hour above 150 % of it.
Source: Portaria 325/2023 [anexo] art. 26 n.º 5 (vigor 1900-01-01). Hours given as (fee in cents, hours). -/
def formadoresExternosOK (nivel : Nat) (horas : List (Cents × Nat)) : Bool :=
  let t1 := (horas.map (fun h => h.1 * (h.2 : Int))).foldl (· + ·) 0
  let t2 : Int := (horas.map (fun h => (h.2 : Int))).foldl (· + ·) 0
  decide (t1 ≤ valorPadrao nivel * t2) &&
    horas.all (fun h => decide (h.1 * 100 ≤ valorPadrao nivel * 150))

/-- The 150 % per-hour cap lets one hour be paid € 52,50 at level 6 if others pull the average down. -/
example : formadoresExternosOK 6 [(5250, 1), (1750, 1)] = true := by decide
example : formadoresExternosOK 6 [(5300, 1), (1700, 1)] = false := by decide

/-! ## Art. 28 — maximum eligible costs -/

/-- Source: Portaria 325/2023 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Training operations: other staff, rents and
depreciation, direct preparation/monitoring costs and general costs (excluding trainees and trainers) must not
exceed C/H/F × (hours attended × trainees); C/H/F is the aviso value or, by default, € 3. n.º 3: free reallocation
among those charges. -/
def respeitaCHF (encargosAbrangidos : Cents) (volumeHorasFormando : Nat) (chfAviso : Option Cents) : Bool :=
  decide (encargosAbrangidos ≤ chfAviso.getD 300 * volumeHorasFormando)

/-- Source: Portaria 325/2023 [anexo] art. 28 n.º 1 (vigor 1900-01-01). The reassessment of real costs may not
raise the total approved cost, save the art. 36 bonus. -/
def reavaliacaoAdmitida (custoReavaliado custoAprovado bonificacaoArt36 : Cents) : Bool :=
  decide (custoReavaliado ≤ custoAprovado + bonificacaoArt36)

/-! ## Art. 30 — derogations -/

/-- Cases of 30 n.º 1. -/
inductive CasoExcecional where
  | catastrofe | recrutamentoFormadores | procuraInsuficiente
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Arts. 23-29 are displaced by aviso rules
only for training activities in one of cases a)-c), with reasoning approved by both members of Government. -/
def regime23a29Afastado (formativa : Bool) (caso : Option CasoExcecional)
    (aprovacaoGestaoGlobal aprovacaoCoordenacao : Bool) : Bool :=
  formativa && caso.isSome && aprovacaoGestaoGlobal && aprovacaoCoordenacao

/-- Source: Portaria 325/2023 [anexo] art. 30 n.º 2 (vigor 1900-01-01). FTJ operations: the aviso rules apply;
absent a definition, the regulation applies supplementarily. Returns true when the regulation's rule applies. -/
def regulamentoAplicaFTJ (avisoDefine : Bool) : Bool := !avisoDefine

/-! ## Art. 32 — financing rates -/

/-- Financing programmes of art. 32. -/
inductive Programa where
  | norte | centro | alentejo | pessoas | algarve | lisboa
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 32 n.º 1 (vigor 2026-10-20). Base maxima: 85 % Norte/Centro/Alentejo/
PESSOAS, 60 % Algarve, 40 % Lisboa. -/
def taxaBase : Programa → Rate
  | .norte | .centro | .alentejo | .pessoas => 85000
  | .algarve => 60000
  | .lisboa => 40000

/-- Source: Portaria 325/2023 [anexo] art. 32 n.º 2 (vigor 2026-10-20). Material deprivation under PESSOAS 90 %;
n.º 3 FTJ 100 % (within Reg. 2021/1060 maxima); n.º 4 FSE+ Alentejo priority 4G 95 %.
Source: Portaria 325/2023 [anexo] art. 32 n.º 3 (vigor 2026-10-20).
Source: Portaria 325/2023 [anexo] art. 32 n.º 4 (vigor 2026-10-20). -/
def taxaMaxima (p : Programa) (ftj privacaoMaterial prioridade4G : Bool) : Rate :=
  if ftj then 100000
  else if prioridade4G && p == .alentejo then 95000
  else if privacaoMaterial && p == .pessoas then 90000
  else taxaBase p

/-- Every maximum rate lies in [40 %, 100 %]; Lisbon without special rule is the lowest. -/
theorem taxaMaxima_limites (p : Programa) (a b c : Bool) :
    40000 ≤ taxaMaxima p a b c ∧ taxaMaxima p a b c ≤ 100000 := by
  cases p <;> cases a <;> cases b <;> cases c <;> decide

/-! ## Art. 35 — payments -/

/-- Source: Portaria 325/2023 [anexo] art. 35 n.º 2 (vigor 2024-04-18). Initial advance paid only when all of:
signed acceptance returned, tax / social security / EU-refund situation regular, start communicated (with evidence
when required), other simplified-cost conditions. -/
def adiantamentoInicial (termoAssinado situacaoRegularizada inicioComunicado outrasCondicoes : Bool) : Bool :=
  termoAssinado && situacaoRegularizada && inicioComunicado && outrasCondicoes

/-- Source: Portaria 325/2023 [anexo] art. 35 n.º 3 (vigor 2024-04-18). Operations longer than one year: a
reimbursement request at least every 12 months of execution, counted from the start or from the reporting date of the
previous request (n.º 4). When execution at approval already exceeds 12 months the first request may cover a longer
period (no deadline fixed: `none`). Source: Portaria 325/2023 [anexo] art. 35 n.º 4 (vigor 2024-04-18). -/
def prazoProximoReembolso (duracaoMeses : Nat) (inicio : Date) (ultimoReporte : Option Date)
    (execucaoMais12NaAprovacao : Bool) : Option Date :=
  if duracaoMeses ≤ 12 then none
  else match ultimoReporte with
    | some r => some (addMonths r 12)
    | none => if execucaoMais12NaAprovacao then none else some (addMonths inicio 12)

/-! ## Art. 36 — performance indicators -/

/-- Source: Portaria 325/2023 [anexo] art. 36 n.º 7 (vigor 2024-04-18). Whole p.p. below the tolerance threshold
(grade and threshold in milli-percent). -/
def ppAbaixo (grau limiar : Rate) : Int := if grau < limiar then (limiar - grau) / 1000 else 0

/-- Source: Portaria 325/2023 [anexo] art. 36 n.º 7 (vigor 2024-04-18). Reduction: 0,5 p.p. of rate (or 0,5 % of
cost) per p.p. below, at most 5 p.p. (5 %). In milli-percent. -/
def reducao (grau limiar : Rate) : Rate := min (ppAbaixo grau limiar * 500) 5000

/-- How the reduction is applied. -/
inductive ModoReducao where
  | taxa | custo
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 36 n.º 8 (vigor 2024-04-18). With the national counterpart from public
funds other than the beneficiary's budget the reduction must be on the cost. Source: Portaria 325/2023 [anexo]
art. 36 n.º 12 (vigor 2024-04-18). Material deprivation: regime not applicable. Source: Portaria 325/2023 [anexo]
art. 36 n.º 9 (vigor 2024-04-18). Simplified costs with only the base indicator: only the cost-determination
penalty. Source: Portaria 325/2023 [anexo] art. 36 n.º 5 (vigor 2024-04-18). Returns the EU grant (10⁻⁵ cent). -/
def apoioAposReducao (custo : Cents) (taxa grau limiar : Rate) (modo : ModoReducao)
    (contrapartidaPublicaExterna privacao soIndicadorBaseCS : Bool) : Int :=
  if privacao || soIndicadorBaseCS then custo * taxa
  else
    let r := reducao grau limiar
    match (if contrapartidaPublicaExterna then ModoReducao.custo else modo) with
    | .taxa => custo * (taxa - r)
    | .custo => taxa * (custo * (100000 - r)) / 100000

/-- The reduction never exceeds 5 p.p., reached at 10 p.p. below the threshold. -/
theorem reducao_teto (g l : Rate) : reducao g l ≤ 5000 := Int.min_le_right _ _

theorem reducao_10pp (g : Int) : reducao g (g + 10000) = 5000 := by
  unfold reducao ppAbaixo
  rw [if_pos (show g < g + 10000 by omega), show g + 10000 - g = 10000 by omega]
  decide

private theorem reducao_aux (custo taxa r : Int) (hc : 0 ≤ custo) (hr : 0 ≤ r) (ht : taxa ≤ 100000) :
    custo * (taxa - r) * 100000 ≤ taxa * (custo * (100000 - r)) := by
  have e1 : custo * (taxa - r) * 100000 = custo * taxa * 100000 - custo * r * 100000 := by
    rw [Int.mul_sub, Int.sub_mul]
  have e2 : taxa * (custo * (100000 - r)) = custo * taxa * 100000 - custo * r * taxa := by
    rw [Int.mul_sub, Int.mul_sub, Int.mul_comm taxa (custo * 100000), Int.mul_comm taxa (custo * r),
      Int.mul_assoc custo 100000 taxa, Int.mul_comm 100000 taxa, ← Int.mul_assoc]
  have e3 : custo * r * taxa ≤ custo * r * 100000 :=
    Int.mul_le_mul_of_nonneg_left ht (Int.mul_nonneg hc hr)
  omega

/-- Note: for any rate up to 100 %, the cost option is never harsher than the rate option. -/
theorem reducaoCusto_mais_branda (custo : Cents) (taxa grau limiar : Rate) (hc : 0 ≤ custo)
    (ht : taxa ≤ 100000) (hr : 0 ≤ reducao grau limiar) :
    apoioAposReducao custo taxa grau limiar .taxa false false false * 100000 ≤
      apoioAposReducao custo taxa grau limiar .custo false false false * 100000 := by
  simp only [apoioAposReducao, Bool.or_false, Bool.false_eq_true, if_false]
  simp only [Cents, Rate] at *
  generalize reducao grau limiar = r at *
  have key := reducao_aux custo taxa r hc hr ht
  -- exact comparison up to flooring of the cost option
  have hdiv : custo * (taxa - r) * 100000 / 100000 = custo * (taxa - r) :=
    Int.mul_ediv_cancel _ (by decide)
  have hmono : custo * (taxa - r) * 100000 / 100000 ≤ taxa * (custo * (100000 - r)) / 100000 :=
    Int.ediv_le_ediv (by decide) key
  rw [hdiv] at hmono
  exact Int.mul_le_mul_of_nonneg_right hmono (by decide)

/-- Source: Portaria 325/2023 [anexo] art. 36 n.º 11 (vigor 2024-04-18). With neither bonus nor penalty
mechanisms the aviso must require a qualitative self-assessment in the final-balance request. -/
def exigeAutoavaliacao (temBonificacao temPenalizacao : Bool) : Bool := !temBonificacao && !temPenalizacao

/-! ## Art. 37 — reduction or revocation -/

/-- Outcome for a ground of art. 37. -/
inductive Efeito where
  | nenhum | reducao | revogacao
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 37 n.º 1 b) (vigor 1900-01-01). Uncertified training bodies or no written
contract: reduction when partial, revocation (n.º 2 a)) when covering all the training.
Source: Portaria 325/2023 [anexo] art. 37 n.º 2 a) (vigor 1900-01-01). -/
def efeitoNaoCertificada (recorreu totalidade : Bool) : Efeito :=
  if !recorreu then .nenhum else if totalidade then .revogacao else .reducao

/-- Source: Portaria 325/2023 [anexo] art. 37 n.º 1 c) (vigor 1900-01-01). Subcontracting to other certified bodies
without prior exceptional authorisation: reduction when partial, revocation (n.º 2 b)) when total.
Source: Portaria 325/2023 [anexo] art. 37 n.º 2 b) (vigor 1900-01-01). -/
def efeitoSubcontratacao (recorreu totalidade autorizadaPreviamente : Bool) : Efeito :=
  if !recorreu || autorizadaPreviamente then .nenhum else if totalidade then .revogacao else .reducao

/-- Source: Portaria 325/2023 [anexo] art. 37 n.º 2 c) (vigor 1900-01-01). Missing the 12-month reimbursement
requests (35 n.º 3) or the final-balance deadline (35 n.º 6-7) is a revocation ground unless the reasons are
accepted. Source: Portaria 325/2023 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Other reduction grounds a), d), e), f)
are inputs. -/
def efeitoArt37 (reembolsosEmFalta saldoForaPrazo justificacaoAceite : Bool)
    (outroFundamentoReducao : Bool) (naoCert subc : Efeito) : Efeito :=
  if ((reembolsosEmFalta || saldoForaPrazo) && !justificacaoAceite) || naoCert == .revogacao ||
      subc == .revogacao then .revogacao
  else if outroFundamentoReducao || naoCert == .reducao || subc == .reducao then .reducao
  else .nenhum

/-- 37 n.º 1 b) and n.º 2 a) partition the cases: exactly one applies whenever uncertified bodies were used. -/
theorem naoCertificada_particao (t : Bool) :
    efeitoNaoCertificada true t ≠ .nenhum ∧ (efeitoNaoCertificada true t = .revogacao ↔ t = true) := by
  cases t <;> decide

/-- Source: Portaria 325/2023 [anexo] art. 37 n.º 3 (vigor 1900-01-01). Review for low execution only in operations
longer than 12 months. -/
def revisaoBaixaExecucaoPossivel (duracaoMeses : Nat) : Bool := 12 < duracaoMeses

/-! ## Recipients and actions -/

/-- Source: Portaria 325/2023 [anexo] art. 57-C (vigor 2026-02-21). Recipients: a) persons seeking PES (SPE)
support (young people incl. NEET 18-29 are examples, "nomeadamente"); b) unemployed registered with the PES;
c) public bodies competent for skills-needs diagnosis and training planning. -/
def destinatario57C (procuraSPE desempregadoInscrito entidadePublicaDiagnostico : Bool) : Bool :=
  procuraSPE || desempregadoInscrito || entidadePublicaDiagnostico

/-- Source: Portaria 325/2023 [anexo] art. 57-M b) (vigor 2025-07-16). Emigrants of working age who resided
abroad at least one year and intend to return and live and work in low-density territories. -/
def emigranteElegivel (idadeAtiva : Bool) (saida regresso : Date) (pretendeBaixaDensidade : Bool) : Bool :=
  idadeAtiva && decide (addYears saida 1 ≤ regresso) && pretendeBaixaDensidade

/-- Source: Portaria 325/2023 [anexo] art. 57-M d) (vigor 2025-07-16). Research grant holders (Lei 40/2004) with a
contract starting on or after 2022-01-01, lasting 12 months or more, hosted in an interior territory. -/
def bolseiroElegivel (inicioContrato : Date) (duracaoMeses : Nat) (acolhimentoInterior : Bool) : Bool :=
  decide ((⟨2022, 1, 1⟩ : Date) ≤ inicioContrato) && 12 ≤ duracaoMeses && acolhimentoInterior

/-- Source: Portaria 325/2023 [anexo] art. 57-M (vigor 2025-07-16). Recipients a)-d): job seekers / movers to
low-density areas; returning emigrants; EU/Swiss/EEA nationals or third-country nationals meeting entry and stay
requirements (incl. temporary protection); research grant holders. -/
def destinatario57M (procuraEmpregoOuDesloca emigrante nacionalUEEEE nacionalTerceiroRegular bolseiro : Bool) :
    Bool :=
  procuraEmpregoOuDesloca || emigrante || nacionalUEEEE || nacionalTerceiroRegular || bolseiro

/-- Training components of a professional course. -/
inductive Componente where
  | sociocultural | cientifica | tecnologica | contextoTrabalho
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 59 a) (vigor 1900-01-01). Professional courses: in the CNQ, three years
long, organised in the four components. (b) level-4 secondary courses with own plans and c) student support are
eligible as such.) -/
def cursoProfissionalElegivel (noCNQ : Bool) (duracaoAnos : Nat) (componentes : List Componente) : Bool :=
  noCNQ && duracaoAnos == 3 &&
    [Componente.sociocultural, .cientifica, .tecnologica, .contextoTrabalho].all (componentes.contains ·)

/-- Source: Portaria 325/2023 [anexo] art. 66 (vigor 1900-01-01). Young people and adults up to 29 inclusive (in the
terms of Portaria 70/2022). -/
def destinatario66 (idade : Nat) (termosPortaria70 : Bool) : Bool := idade ≤ 29 && termosPortaria70

/-- Delivery mode of 81 n.º 2. -/
inductive Modalidade where
  | presencial | distancia
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Certified modular training as UC or UFCD
following CNQ referentials; n.º 2: in person, or at a distance on a platform that verifies participation, hours and
volumes. Source: Portaria 325/2023 [anexo] art. 81 n.º 2 (vigor 1900-01-01). -/
def acao81Elegivel (ucOuUfcd segueCNQ : Bool) (m : Modalidade) (plataformaVerifica : Bool) : Bool :=
  ucOuUfcd && segueCNQ && (m == .presencial || plataformaVerifica)

/-- Source: Portaria 325/2023 [anexo] art. 82 (vigor 1900-01-01). Adults aged 18 or more; younger only if proven to be
in the labour market or in a socially vulnerable specific public. -/
def destinatario82 (idade : Nat) (inseridoMercado publicoVulneravel : Bool) : Bool :=
  18 ≤ idade || inseridoMercado || publicoVulneravel

/-- Arts. 66 and 82 overlap on ages 18-29 and a 17-year-old in work fits both. -/
example : destinatario66 17 true = true ∧ destinatario82 17 true false = true := by decide

end Law.Acts.Portaria_325_2023.P013
