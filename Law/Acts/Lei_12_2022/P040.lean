import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 040: arts. 166 to 246

## Articles formalized
art. 166 (ICNF transfer for the Mata Nacional de Leiria: at least 1 500 000 €), 172 (2022 notice for holders of the
Estatuto da Agricultura Familiar: up to 3 000 000 €), 173 (judicial deposits: immediate transfer of deposits existing on
2004-01-01, 30-day deadline after notification, forfeiture after the conservation periods), 174 (2022: UC update
suspended, 2020 value kept), 176 (housing for security forces: tenders by the end of Q3 2022, at least 5 000 000 € for
GNR and for PSP), 178 (lojas de cidadão: reimbursements up to 6 000 000 € a year; DGTF opinion not required without a
space-use price component), 189 (sign-language interpreter hours: at least 12 per year, families with a deaf parent),
192 (PNAES: dispensation conditions, 2022 portarias, abdication of returns, deadlines extended to 2022-12-31),
205 (health contracts-programme: one triennium, SPMS advance capped at 25 % / 25 %, TdC prior review otherwise),
206 (family doctors: 99 % review trigger, 60 % supplement for three years, 1 doctor per 1900 uncovered users,
30 % supplement for 1 to 3 years, up to 130 USF B / 39 000 000 €), 218 and 219 (capitation 31,22 % of the SNS per-capita
cost, retention up to a cap with carry-over), 220 (2022 acquisition of local holdings: conditions, six-month dissolution
deadline, debt-limit consequences), 222 (AML transport authority: 31 225 005 €, sequential deduction FEF → IRS → IVA →
derrama → IMI, monthly twelfths by day 15), 223 (PART 138 600 000 € plus up to 100 000 000 €; 20 000 000 € densification
programme), 224 (retired rolling-stock maintenance staff: pension plus up to 75 % of pay, effects from the first day of
the month after entry into force), 227 (municipal pre-emption in tax enforcement: 30 working days, silence = refusal,
mandatory final notification below 85 % of the base value), 228 (NRAU suspension, 120 + 60 day report, updated rent due
on the first day of the second following month, deadline extended to 2027-12-31), 230 (asbestos removal: 100 / 80 / 70 %
non-repayable, 30-day decision, rest repayable), 231 (transfer to the Fundo Ambiental capped at 32 000 000 €),
232 (3C programme: up to 100 % of costs excluding VAT for the lowest incomes, up to 200 000 € for services; 40 000 000 €),
240 (native species: 80 % per hectare within 5 000 000 €), 246 (ENMAC: up to 1 000 000 € for its 51 measures).

Triaged: art. 204 (debate and pilot study on new work models, limited by its text to 2022).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`); percentages are kept exact (`Law.scaled`, 10⁻⁵ cent).
* Judgment facts (studies proving the benefit, "circunstâncias excecionais devidamente fundamentadas", despachos,
  "estritamente necessário") are `Bool` inputs. Values from other acts (UC, SNS per-capita cost, the Lei 73/2013 art. 39
  retention limit, base pay, entry into force of this law) are parameters.
* Arts. 173 n.º 2 and 228 n.º 3: the periods are consecutive days, by the Código Civil, art. 279,
  and an end on a Sunday or holiday passes to the next working day (`fimDoPrazo`). The other
  reading: working days, by the Código do Procedimento Administrativo, art. 87.
* Art. 230 n.º 3: the 30 days to decide an application run in an administrative procedure: working
  days, by the Código do Procedimento Administrativo, art. 87 c). The other reading: consecutive
  days.
* Arts. 220 n.º 6 (the six months) and 222 n.º 7 (the 15th): an end on a Sunday or a holiday passes
  to the next working day (Código Civil, art. 279 e), `passaFim`).
* Art. 205 n.º 5: the advance is capped by both 25 % of the last approved year and 25 % of the budgeted amount, i.e. by
  the smaller. Three monthly twelfths of a value are exactly 25 % of it (`tres_duodecimos_eq_25pct`), so the cap and the
  "três primeiros meses ... duodécimos" schedule fit.
* Art. 206 n.º 11: "pelo período de um ano, prorrogável até ao limite máximo de três anos" read as 12 months, extendable
  to a total of at most 36 months.
* Art. 222 n.º 3: the deduction runs through the five revenue sources in order "até esgotar o valor necessário"
  (`deducaoSequencial`); the total deducted is min(need, sum of sources) (`deducaoSequencial_total`). The per-municipality
  split of n.º 5 is "(ver documento original)" in the DB, so each municipality's share is a parameter.
* Art. 227 n.º 3: working days elapsed are an input (no holiday calendar). Late answers count as no answer.
* Art. 228 n.º 1: "são suspensos no ano de 2022 ou, se posterior, após publicação ... do relatório" read as a suspension
  that lasts until the later of 2022-12-31 and the report's publication. Read literally, "após" would start a suspension
  at publication; that reading makes no sense with n.º 4 ("Durante o período de suspensão") and the report's purpose, so
  it is recorded here as a drafting note, not a finding. The start of the 120-day period of n.º 3 is not stated
  (n.º 2 says only "Após a disponibilização dos dados definitivos dos Censos 2021"): parameter.
* Art. 230 n.º 5: the percentages are read as a share of the financial contribution granted; n.º 6 makes the rest
  repayable.

## Findings
* Art. 232 n.º 3 sets the ceilings of «o apoio referido no artigo anterior», but the previous
  article, 231, is about the Fundo Ambiental and has no support for buildings. The support is in n.º
  2 of art. 232 itself («o apoio a projetos de melhoria do conforto térmico e da eficiência
  energética»), so the text should say «número anterior». Only the wrong reference is claimed. That
  the ceilings bind no support is the literal result of it
  (`art232_n3_leituras_diferem_num_milhao`), which nobody would defend.

## Notes (not findings)
* Art. 218 and art. 219 apply the same capitation formula (31,22 %) to the mainland and to the autonomous regions
  (`capitacao_igual_218_219`); only the creditor differs.
* Art. 206 n.º 8: 39 000 000 € for 130 units is 300 000 € per unit on average (`usf_media_por_unidade`).
* Art. 166, 172, 176, 178, 223, 231, 240, 246 are budget amounts; only the bound and its direction are encoded.

## Left out
Art. 173 n.º 3 conservation periods (other law); art. 192 n.º 2–3 portaria content; art. 205 n.º 3 publication; art. 206
n.º 1, 3, 10, 12, 13 (no computable condition beyond the inputs); art. 220 n.º 7 communication; art. 222 n.º 5 table;
art. 230 n.º 7–9 procedure; art. 232 n.º 1, 2, 5–7 (naming and mandates).
-/

namespace Law.Acts.Lei_12_2022.P040

open Law
open Law.Prazos (calendario ccEnd cpaEnd passaFim)

/-- The last of `dias` consecutive days after `inicio`; an end on a Sunday or holiday passes to the
next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-! ## Art. 166 -/

/-- Source: Lei 12/2022 [corpo] art. 166 (vigor 1900-01-01). Minimum ICNF transfer for Leiria and other public forests: 1 500 000 €. -/
def leiriaMinimo : Cents := 150000000

/-- Source: Lei 12/2022 [corpo] art. 166 (vigor 1900-01-01). A transfer complies iff it reaches the minimum. -/
def leiriaTransferenciaConforme (montante : Cents) : Bool := decide (leiriaMinimo ≤ montante)

/-! ## Art. 172 -/

/-- Source: Lei 12/2022 [corpo] art. 172 (vigor 1900-01-01). 2022 notice exclusive to Estatuto da Agricultura Familiar
holders; total financing at most 3 000 000 €. -/
def agriculturaFamiliarConforme (ano : Nat) (exclusivoEstatuto : Bool) (financiamento : Cents) : Bool :=
  ano == 2022 && exclusivoEstatuto && decide (0 ≤ financiamento ∧ financiamento ≤ 300000000)

/-! ## Art. 173 -/

/-- Source: Lei 12/2022 [corpo] art. 173 n.º 1 (vigor 1900-01-01). Deposits existing at CGD on 2004-01-01 and not yet
transferred to IGFEJ are transferred immediately, with no court order or other formality. -/
def depositoTransferenciaImediata (existiaEm2004_01_01 jaTransferido : Bool) : Bool :=
  existiaEm2004_01_01 && !jaTransferido

/-- Source: Lei 12/2022 [corpo] art. 173 n.º 2 (vigor 1900-01-01). After notification by IGFEJ or a court, CGD has 30 days
to transfer deposits found later. -/
def depositoPrazoTransferencia (notificacao : Date) : Date := fimDoPrazo notificacao 30

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : depositoPrazoTransferencia ⟨2022, 6, 3⟩ = ⟨2022, 7, 4⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 173 n.º 2 (vigor 1900-01-01). CGD transferred on time. -/
def depositoTransferenciaAtempada (notificacao transferencia : Date) : Bool :=
  decide (transferencia ≤ depositoPrazoTransferencia notificacao)

/-- Source: Lei 12/2022 [corpo] art. 173 n.º 3 (vigor 1900-01-01). Amounts deposited at CGD or with the courts for
processes eliminated after the legal conservation periods are forfeited to IGFEJ. -/
def depositoPerdidoIGFEJ (processoEliminado prazosConservacaoDecorridos : Bool) : Bool :=
  processoEliminado && prazosConservacaoDecorridos

/-! ## Art. 174 -/

/-- Source: Lei 12/2022 [corpo] art. 174 (vigor 1900-01-01). In 2022 the automatic update of the UC (RCP art. 5 n.º 2)
stays suspended: the 2020 value of costs applies; other years take the value the RCP would give (parameter). -/
def ucProcessual (ano : Nat) (valor2020 valorAtualizado : Cents) : Cents :=
  if ano = 2022 then valor2020 else valorAtualizado

/-! ## Art. 176 -/

/-- Source: Lei 12/2022 [corpo] art. 176 n.º 1 (vigor 1900-01-01). Tenders launched by the end of Q3 2022 with at least
5 000 000 € for the GNR social services and at least 5 000 000 € for the PSP social services. -/
def habitacaoForcasConforme (lancamento : Date) (gnr psp : Cents) : Bool :=
  decide (lancamento ≤ ⟨2022, 9, 30⟩) && decide (500000000 ≤ gnr) && decide (500000000 ≤ psp)

/-! ## Art. 178 -/

/-- Source: Lei 12/2022 [corpo] art. 178 n.º 1 (vigor 1900-01-01). Annual reimbursements to municipalities managing
lojas de cidadão: at most 6 000 000 €. -/
def lojasCidadaoReembolsoConforme (totalAnual : Cents) : Bool :=
  decide (0 ≤ totalAnual ∧ totalAnual ≤ 600000000)

/-- Source: Lei 12/2022 [corpo] art. 178 n.º 3 (vigor 1900-01-01). A protocol needs the DGTF opinion only if the
reimbursed expenses include a price component for the use of the space. -/
def lojasCidadaoParecerDGTF (incluiComponenteEspaco : Bool) : Bool := incluiComponenteEspaco

/-! ## Art. 189 -/

/-- Source: Lei 12/2022 [corpo] art. 189 (vigor 1900-01-01). Interpreter-hours pool per school year: at least 12 hours,
for families with a deaf parent and a school-age child. -/
def bolsaInterpretesConforme (horasPorAno : Nat) : Bool := decide (12 ≤ horasPorAno)

/-- Source: Lei 12/2022 [corpo] art. 189 (vigor 1900-01-01). Who may use the pool. -/
def bolsaInterpretesBeneficiario (progenitorSurdo filhoIdadeEscolar : Bool) : Bool :=
  progenitorSurdo && filhoIdadeEscolar

/-! ## Art. 192 -/

/-- Source: Lei 12/2022 [corpo] art. 192 n.º 1 (vigor 1900-01-01). Properties that may be dispensed from DL 280/2007
arts. 54, 59 n.º 3 and 67 n.º 2 b): annex iii of DL 30/2019, or annex ii not entering the FNRE; only the part for student
housing and related services; entities under DL 280/2007 art. 1 n.º 1; joint despacho. -/
def pnaesDispensa (anexoIII anexoIINaoFNRE parteAlojamento entidadeAbrangida despacho : Bool) : Bool :=
  (anexoIII || anexoIINaoFNRE) && parteAlojamento && entidadeAbrangida && despacho

/-- Source: Lei 12/2022 [corpo] art. 192 n.º 2, n.º 3 (vigor 1900-01-01). Extra PNAES properties listed by portaria in
2022: the DL 30/2019 deadlines run from the portaria's entry into force (a parameter). -/
def pnaesInicioPrazos (anoPortaria : Nat) (vigorPortaria : Date) : Option Date :=
  if anoPortaria = 2022 then some vigorPortaria else none

/-- Source: Lei 12/2022 [corpo] art. 192 n.º 4, n.º 5 (vigor 1900-01-01). The State, public institutes, municipalities or
higher-education institutions may waive the return on FNRE units only for student housing, with the competent decision,
and only while strictly necessary. -/
def pnaesAbdicacaoRendibilidade (finalidadeAlojamentoEstudantes decisaoCompetente estritamenteNecessario : Bool) : Bool :=
  finalidadeAlojamentoEstudantes && decisaoCompetente && estritamenteNecessario

/-- Source: Lei 12/2022 [corpo] art. 192 n.º 6 (vigor 1900-01-01). The DL 30/2019 art. 4 n.º 1 and art. 5 deadlines are
extended to 2022-12-31. -/
def pnaesDentroPrazo (d : Date) : Bool := decide (d ≤ ⟨2022, 12, 31⟩)

/-! ## Art. 205 -/

/-- Source: Lei 12/2022 [corpo] art. 205 n.º 1, n.º 2, n.º 4, n.º 6 (vigor 1900-01-01). Contracts-programme (SNS, SRS,
SPMS, RNCCI / RNCP) may carry charges for at most one triennium. -/
def contratoProgramaDuracaoConforme (anosEncargos : Nat) : Bool := decide (anosEncargos ≤ 3)

/-- Source: Lei 12/2022 [corpo] art. 205 n.º 5 (vigor 1900-01-01). SPMS advance before approval: at most 25 % of the last
approved year and at most 25 % of the budgeted value (10⁻⁵ cent). -/
def spmsAdiantamentoMaximo (ultimoAno orcamentado : Cents) : Int :=
  min (scaled ultimoAno 25000) (scaled orcamentado 25000)

/-- Source: Lei 12/2022 [corpo] art. 205 n.º 5 (vigor 1900-01-01). The advance is paid in the first three months. -/
def spmsAdiantamentoMesValido (mes : Nat) : Bool := decide (1 ≤ mes ∧ mes ≤ 3)

/-- Three monthly twelfths of a value are exactly 25 % of it (both in 10⁻⁵ cent). -/
theorem tres_duodecimos_eq_25pct (v : Cents) : 12 * scaled v 25000 = 3 * (v * 100000) := by
  unfold scaled; omega

/-- Source: Lei 12/2022 [corpo] art. 205 n.º 7 (vigor 1900-01-01). Other contracts of EPE hospitals, hospital centres and
ULS are subject to prior review by the Tribunal de Contas. -/
def contratoHospitalFiscalizacaoPrevia (abrangidoN1aN6 entidadeEPE : Bool) : Bool :=
  !abrangidoN1aN6 && entidadeEPE

/-! ## Art. 206 -/

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 2 (vigor 1900-01-01). The list-size review starts when total family-doctor
coverage is ≥ 99 % (milli-percent). -/
def revisaoListaInicia (cobertura : Rate) : Bool := decide (99000 ≤ cobertura)

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 4 (vigor 1900-01-01). Newly specialised doctors placed under DL 46/2020 in a
UCSP of an ACES with coverage below the national average are entitled to the supplement. -/
def suplementoN4Elegivel (recemEspecialista colocadoDL46_2020 emUCSP : Bool) (coberturaACES mediaNacional : Rate) : Bool :=
  recemEspecialista && colocadoDL46_2020 && emUCSP && decide (coberturaACES < mediaNacional)

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 4 (vigor 1900-01-01). List of 1900 users that the supplement refers to. -/
def listaUtentesN4 : Nat := 1900

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 4 (vigor 1900-01-01). Supplement: 60 % of the base pay of the first position
of assistente (parameter), in 10⁻⁵ cent. -/
def suplementoN4Valor (remuneracaoBaseAssistente : Cents) : Int := scaled remuneracaoBaseAssistente 60000

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 5 (vigor 1900-01-01). The supplement lasts three years after placement and
stops earlier if the doctor leaves the post. -/
def suplementoN4Ativo (mesesDesdeColocacao : Nat) (mantemPosto : Bool) : Bool :=
  decide (mesesDesdeColocacao < 36) && mantemPosto

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 8 (vigor 1900-01-01). Transitions of USF model A to B: at most 130 units and
at most 39 000 000 €, within three years. -/
def usfTransicaoConforme (unidades : Nat) (valor : Cents) (anosDecorridos : Nat) : Bool :=
  decide (unidades ≤ 130) && decide (valor ≤ 3900000000) && decide (anosDecorridos ≤ 3)

theorem usf_media_por_unidade : (3900000000 : Int) = 130 * 30000000 := by decide

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 9 (vigor 1900-01-01). Fixed-term hires: at most one doctor per 1900 users
without a family doctor (those who opted out included). -/
def contratacoesMaximasN9 (utentesSemMedico : Nat) : Nat := utentesSemMedico / 1900

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 9 (vigor 1900-01-01). A number of hires respects the ratio. -/
def contratacoesN9Conforme (utentesSemMedico contratados : Nat) : Bool :=
  decide (contratados * 1900 ≤ utentesSemMedico)

theorem contratacoesN9_conforme_iff (u c : Nat) :
    contratacoesN9Conforme u c = true ↔ c ≤ contratacoesMaximasN9 u := by
  unfold contratacoesN9Conforme contratacoesMaximasN9
  simp only [decide_eq_true_eq]
  exact (Nat.le_div_iff_mul_le (by decide)).symm

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 11 (vigor 1900-01-01). Doctors hired under n.º 9: 30 % supplement on base pay
(10⁻⁵ cent). -/
def suplementoN11Valor (remuneracaoBase : Cents) : Int := scaled remuneracaoBase 30000

/-- Source: Lei 12/2022 [corpo] art. 206 n.º 11 (vigor 1900-01-01). The supplement runs for one year, extendable to at most
three years in total: `prorrogadoAteMeses` is the extension granted (months from hiring). -/
def suplementoN11Ativo (mesesDesdeContrato prorrogadoAteMeses : Nat) : Bool :=
  decide (mesesDesdeContrato < max 12 (min prorrogadoAteMeses 36))

theorem suplementoN11_max_tres_anos (m p : Nat) (h : suplementoN11Ativo m p = true) : m < 36 := by
  unfold suplementoN11Ativo at h
  simp only [decide_eq_true_eq] at h
  omega

/-! ## Arts. 218 and 219 -/

/-- Source: Lei 12/2022 [corpo] art. 218 n.º 2 (vigor 1900-01-01). Mainland local entities pay ACSS: workers registered at
DGAL on 2022-01-01 × 31,22 % of the SNS per-capita cost (INE, parameter); 10⁻⁵ cent. -/
def capitacao218 (trabalhadores : Nat) (custoPerCapita : Cents) : Int :=
  (trabalhadores : Int) * scaled custoPerCapita 31220

/-- Source: Lei 12/2022 [corpo] art. 219 n.º 2 (vigor 1900-01-01). Same method for the Azores and Madeira, paid to the
regional health services. -/
def capitacao219 (trabalhadores : Nat) (custoPerCapita : Cents) : Int :=
  (trabalhadores : Int) * scaled custoPerCapita 31220

theorem capitacao_igual_218_219 : capitacao218 = capitacao219 := rfl

/-- Source: Lei 12/2022 [corpo] art. 218 n.º 3, art. 219 n.º 3 (vigor 1900-01-01). DGAL retains from the State transfers
up to the Lei 73/2013 art. 39 limit (parameter); the remainder is carried to the next retentions. Returns
(retained, carried over). -/
def retencaoDGAL (devido limite : Int) : Int × Int :=
  let r := max 0 (min devido limite)
  (r, devido - r)

theorem retencaoDGAL_soma (devido limite : Int) :
    (retencaoDGAL devido limite).1 + (retencaoDGAL devido limite).2 = devido := by
  unfold retencaoDGAL; simp only; omega

/-! ## Art. 220 -/

/-- Source: Lei 12/2022 [corpo] art. 220 n.º 3 (vigor 1900-01-01). The technical studies must cover criteria a) to d). -/
def estudosCompletos (procura melhorOpcao menoresCustos efeitosContas : Bool) : Bool :=
  procura && melhorOpcao && menoresCustos && efeitosContas

/-- Source: Lei 12/2022 [corpo] art. 220 n.º 1, n.º 2 (vigor 1900-01-01). In 2022 a municipality may buy all the shares of
a company held through its local companies, solely to internalise its activity, if preceded by studies proving the
benefit (not subject to Lei 50/2012 art. 32). -/
def aquisicaoTransitoriaPermitida (ano : Nat) (totalidade viaEmpresaLocal finalidadeInternalizacao
    estudosComprovamBeneficio criteriosN3 : Bool) : Bool :=
  ano == 2022 && totalidade && viaEmpresaLocal && finalidadeInternalizacao && estudosComprovamBeneficio && criteriosN3

/-- Six calendar months after `t`, day clamped to the month length. -/
def seisMesesApos (t : Date) : Date :=
  let m0 := t.m + 6
  let y := if m0 > 12 then t.y + 1 else t.y
  let m := if m0 > 12 then m0 - 12 else m0
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 12/2022 [corpo] art. 220 n.º 6 (vigor 1900-01-01). The companies must be the object of a dissolution
resolution within six months of the formal acquisition. -/
def dissolucaoAtempada (aquisicao deliberacao : Date) : Bool :=
  decide (deliberacao ≤ passaFim (seisMesesApos aquisicao))

/-- Acquired on 1 July 2022: the six months end on Sunday, 1 January 2023, a holiday. -/
example : [⟨2023, 1, 2⟩, ⟨2023, 1, 3⟩].map (dissolucaoAtempada ⟨2022, 7, 1⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 220 n.º 4, n.º 5, n.º 8 (vigor 1900-01-01). Taking over the company's debt (or loans
for the acquisition) is not barred by the Lei 73/2013 art. 52 n.º 1 limit; if the limit is exceeded the municipality must
comply with art. 52 n.º 3 a). Returns whether that obligation is triggered. -/
def obrigacaoReducaoDivida (dividaTotal limite : Cents) : Bool := decide (limite < dividaTotal)

/-! ## Art. 222 -/

/-- Source: Lei 12/2022 [corpo] art. 222 n.º 2 (vigor 1900-01-01). 2022 total transfers to the AML: 31 225 005 €. -/
def amlMontante2022 : Cents := 3122500500

/-- Sum of a list of amounts. -/
def total : List Int → Int
  | [] => 0
  | x :: xs => x + total xs

/-- Source: Lei 12/2022 [corpo] art. 222 n.º 3 (vigor 1900-01-01). Deduction from a municipality's transfers in the order
FEF, IRS share, IVA share, IRC derrama, IMI, until the amount needed is exhausted. Returns the deduction per source. -/
def deducaoSequencial : Int → List Int → List Int
  | _, [] => []
  | need, s :: rest => min need s :: deducaoSequencial (need - min need s) rest

theorem total_nonneg (l : List Int) (h : ∀ s ∈ l, 0 ≤ s) : 0 ≤ total l := by
  induction l with
  | nil => simp [total]
  | cons x xs ih =>
    simp only [total]
    have hx := h x (List.mem_cons_self ..)
    have := ih (fun s hs => h s (List.mem_cons_of_mem _ hs))
    omega

/-- The sequential deduction takes exactly min(need, available). -/
theorem deducaoSequencial_total (srcs : List Int) :
    ∀ need, 0 ≤ need → (∀ s ∈ srcs, 0 ≤ s) → total (deducaoSequencial need srcs) = min need (total srcs) := by
  induction srcs with
  | nil => intro need hn _; simp [deducaoSequencial, total]; omega
  | cons s rest ih =>
    intro need hn hs
    have h0 := hs s (List.mem_cons_self ..)
    have hr : ∀ x ∈ rest, 0 ≤ x := fun x hx => hs x (List.mem_cons_of_mem _ hx)
    have ht := total_nonneg rest hr
    simp only [deducaoSequencial, total]
    rw [ih (need - min need s) (by omega) hr]
    omega

/-- Source: Lei 12/2022 [corpo] art. 222 n.º 3 (vigor 1900-01-01). The five sources of a municipality, in legal order. -/
def fontesAML (fef irs iva derrama imi : Cents) : List Int := [fef, irs, iva, derrama, imi]

/-- Source: Lei 12/2022 [corpo] art. 222 n.º 7 (vigor 1900-01-01). Paid monthly in twelfths (12 × instalment = amount)
by day 15 of each month (of 2022). -/
def amlDuodecimoConforme (montante prestacao : Cents) (mes : Nat) (pagamento : Date) : Bool :=
  decide (12 * prestacao = montante) && decide (pagamento ≤ passaFim ⟨2022, mes, 15⟩)

/-- 15 May 2022 is a Sunday. -/
example : [⟨2022, 5, 16⟩, ⟨2022, 5, 17⟩].map (amlDuodecimoConforme 1200 100 5) = [true, false] := by
  decide +kernel

/-! ## Art. 223 -/

/-- Source: Lei 12/2022 [corpo] art. 223 n.º 1 (vigor 1900-01-01). PART financing: 138 600 000 €. -/
def partBase : Cents := 13860000000

/-- Source: Lei 12/2022 [corpo] art. 223 n.º 2 (vigor 1900-01-01). Additional Fundo Ambiental transfer for 2021–2022
service levels: up to 100 000 000 €. -/
def partAdicionalConforme (adicional : Cents) : Bool := decide (0 ≤ adicional ∧ adicional ≤ 10000000000)

/-- Source: Lei 12/2022 [corpo] art. 223 n.º 3 (vigor 1900-01-01). 2022 allocation to the densification programme:
20 000 000 €. -/
def programaDensificacao2022 : Cents := 2000000000

theorem part_total_maximo (a : Cents) (h : partAdicionalConforme a = true) : partBase + a ≤ 23860000000 := by
  unfold partAdicionalConforme at h; simp only [decide_eq_true_eq] at h; unfold partBase; unfold Cents at *; omega

/-! ## Art. 224 -/

/-- Source: Lei 12/2022 [corpo] art. 224 n.º 1 (vigor 1900-01-01). A retired worker in rolling-stock maintenance keeps the
pension plus at most 75 % of the pay of the category held at retirement (both in 10⁻⁵ cent: pension × 100000). -/
def aposentadoRemuneracaoConforme (remuneracaoCategoria acrescimo : Cents) : Bool :=
  decide (0 ≤ acrescimo ∧ acrescimo * 100000 ≤ scaled remuneracaoCategoria 75000)

/-- First day of the month after `t`. -/
def primeiroDiaMesSeguinte (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Lei 12/2022 [corpo] art. 224 n.º 2 (vigor 1900-01-01). For situations in course (on declaration), effects from
the first day of the month after this law's entry into force (parameter). -/
def aposentadoInicioEfeitos (entradaVigor : Date) : Date := primeiroDiaMesSeguinte entradaVigor

/-! ## Art. 227 -/

/-- Source: Lei 12/2022 [corpo] art. 227 n.º 1 (vigor 1900-01-01). Ranking of pre-emption rights: the municipality's right
ranks immediately above the land-owner's right of Código Civil art. 1535 (higher number wins). -/
def preferenciaRank : Bool → Nat
  | true => 2   -- municipality
  | false => 1  -- land-owner under CC art. 1535

/-- Source: Lei 12/2022 [corpo] art. 227 n.º 3 (vigor 1900-01-01). The municipality has 30 working days to answer; silence
(or a late answer) counts as non-acceptance. `resposta = some true` is acceptance. -/
def municipioAceita (resposta : Option Bool) (diasUteisAteResposta : Nat) : Bool :=
  match resposta with
  | some true => decide (diasUteisAteResposta ≤ 30)
  | _ => false

/-- Source: Lei 12/2022 [corpo] art. 227 n.º 4 (vigor 1900-01-01). If the sale price is below 85 % of the base value the
municipality must be notified to exercise the right definitively. -/
def notificacaoDefinitivaObrigatoria (valorVenda valorBase : Cents) : Bool :=
  decide (valorVenda * 100000 < scaled valorBase 85000)

/-- The threshold is strict: a sale at exactly 85 % of the base value needs no final notification. -/
theorem notificacao_exatamente_85pct (v b : Cents) (h : v * 100 = b * 85) :
    notificacaoDefinitivaObrigatoria v b = false := by
  unfold notificacaoDefinitivaObrigatoria scaled; simp only [decide_eq_false_iff_not]; unfold Cents at *; omega

/-! ## Art. 228 -/

/-- Source: Lei 12/2022 [corpo] art. 228 n.º 1 (vigor 1900-01-01). NRAU art. 35 n.º 1 / art. 36 n.º 7 periods suspended in
2022 or, if later, until the report is published (reading in the header). -/
def nrauSuspenso (d : Date) (publicacaoRelatorio : Option Date) : Bool :=
  decide (⟨2022, 1, 1⟩ ≤ d) &&
    (decide (d ≤ ⟨2022, 12, 31⟩) ||
      match publicacaoRelatorio with
      | none => true
      | some p => decide (d < p))

/-- Source: Lei 12/2022 [corpo] art. 228 n.º 3 (vigor 1900-01-01). Report within 120 days, extendable by 60 in duly
justified exceptional circumstances with ministerial authorisation. -/
def relatorioPrazoDias (excecional autorizado : Bool) : Nat :=
  120 + (if excecional && autorizado then 60 else 0)

/-- Source: Lei 12/2022 [corpo] art. 228 n.º 3 (vigor 1900-01-01). Report delivered on time (start date a parameter). -/
def relatorioAtempado (inicio entrega : Date) (excecional autorizado : Bool) : Bool :=
  decide (entrega ≤ fimDoPrazo inicio (relatorioPrazoDias excecional autorizado))

theorem relatorioPrazo_max (e a : Bool) : relatorioPrazoDias e a ≤ 180 := by
  cases e <;> cases a <;> decide

/-- Source: Lei 12/2022 [corpo] art. 228 n.º 5 (vigor 1900-01-01). Updated rent is due on the first day of the second month
after the month in which the tenant receives the communication. -/
def rendaAtualizadaDevida (rececao : Date) : Date :=
  if rececao.m + 2 > 12 then ⟨rececao.y + 1, rececao.m + 2 - 12, 1⟩ else ⟨rececao.y, rececao.m + 2, 1⟩

/-- Source: Lei 12/2022 [corpo] art. 228 n.º 6 (vigor 1900-01-01). Lei 42/2017 art. 13 n.º 2 period, for properties under
NRAU art. 51 n.º 4 d), extended to 2027-12-31. -/
def prazoLei42_2017Prorrogado : Date := ⟨2027, 12, 31⟩

/-! ## Art. 230 -/

/-- Asbestos-removal priority classes. -/
inductive Prioridade | p1 | p2 | p3
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 5 (vigor 1900-01-01). Maximum non-repayable share of the FRCP contribution:
100 % / 80 % / 70 % (milli-percent). -/
def fundoPerdidoMax : Prioridade → Rate
  | .p1 => 100000
  | .p2 => 80000
  | .p3 => 70000

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 5, n.º 6 (vigor 1900-01-01). A split of contribution `c` into a
non-repayable part `g` within the cap; the rest `c - g` is repayable to the FRCP. -/
def comparticipacaoConforme (p : Prioridade) (c g : Cents) : Bool :=
  decide (0 ≤ g ∧ g ≤ c ∧ g * 100000 ≤ scaled c (fundoPerdidoMax p))

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 6 (vigor 1900-01-01). Repayable amount. -/
def comparticipacaoReembolsavel (c g : Cents) : Cents := c - g

theorem p3_reembolso_minimo (c g : Cents) (h : comparticipacaoConforme .p3 c g = true) :
    30000 * c ≤ 100000 * comparticipacaoReembolsavel c g := by
  unfold comparticipacaoConforme scaled fundoPerdidoMax at h
  simp only [decide_eq_true_eq] at h
  unfold comparticipacaoReembolsavel; unfold Cents at *; omega

/-- Last day to notify the decision on an application: 30 working days.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def frcpPrazoDecisao (candidatura : Date) : Date :=
  Date.ofDays (cpaEnd calendario false candidatura.toDays 30)

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 3 (vigor 1900-01-01). The managing committee notifies
the decision and amount within 30 days of the application. -/
def frcpDecisaoAtempada (candidatura notificacao : Date) : Bool :=
  decide (notificacao ≤ frcpPrazoDecisao candidatura)

/-- Application of Friday, 2 September 2022: the 30th working day is 17 October (5 October is a
holiday). -/
example : frcpPrazoDecisao ⟨2022, 9, 2⟩ = ⟨2022, 10, 17⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 2 (vigor 1900-01-01). Eligible beneficiaries: the public entities managing the
properties, if occupied and the works are for asbestos removal, whatever the amount or other funding. -/
def frcpElegivel (entidadeGestora ocupado remocaoAmianto : Bool) : Bool :=
  entidadeGestora && ocupado && remocaoAmianto

/-! ## Art. 231 -/

/-- Source: Lei 12/2022 [corpo] art. 231 n.º 2 (vigor 1900-01-01). 2022 transfer to the Fundo Ambiental of the heating /
road diesel harmonisation collections, capped at 32 000 000 €. -/
def fundoAmbientalTransferencia (cobrancas : Cents) : Cents := max 0 (min cobrancas 3200000000)

/-! ## Art. 232 -/

/-- Source: Lei 12/2022 [corpo] art. 232 n.º 3 (vigor 1900-01-01). Ceiling on a 3C support, reading "artigo anterior" as
the programmes of n.º 2: housing for the lowest-income categories up to 100 % of costs excluding VAT; service buildings
up to 200 000 €. `None` = no ceiling from this article. -/
def teto3C (habitacional baixoRendimento : Bool) (custoSemIVA : Cents) : Option Cents :=
  if habitacional then (if baixoRendimento then some custoSemIVA else none) else some 20000000

/-- What "o apoio referido no artigo anterior" designates. -/
inductive ReferenteN3 | numeroAnterior | artigoAnterior
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 232 n.º 3 (vigor 1900-01-01). Whether the n.º 3 ceilings bind a support of the 3C
programmes (n.º 2): only if the reference is read as n.º 2; art. 231 grants no building support. -/
def teto3CAplicavel : ReferenteN3 → Bool
  | .numeroAnterior => true
  | .artigoAnterior => false

/-- Source: Lei 12/2022 [corpo] art. 232 n.º 3 (vigor 1900-01-01). A 3C support respects the ceiling under a reading. -/
def apoio3CConforme (r : ReferenteN3) (habitacional baixoRendimento : Bool) (custoSemIVA apoio : Cents) : Bool :=
  !teto3CAplicavel r ||
    match teto3C habitacional baixoRendimento custoSemIVA with
    | none => true
    | some t => decide (apoio ≤ t)

/-- Finding: art. 232 n.º 3 says «artigo anterior» where it means the previous paragraph. With the
reference as printed a support of 1 000 000 € for a service building passes; corrected, it exceeds
the 200 000 € ceiling. Only the wrong reference is claimed, not that the support has no ceiling. -/
theorem art232_n3_leituras_diferem_num_milhao :
    apoio3CConforme .artigoAnterior false false 0 100000000 = true ∧
    apoio3CConforme .numeroAnterior false false 0 100000000 = false := by decide

/-- Source: Lei 12/2022 [corpo] art. 232 n.º 4 (vigor 1900-01-01). 2022 reinforcement for energy-poor households:
40 000 000 € a year. -/
def pobrezaEnergetica2022 : Cents := 4000000000

/-! ## Art. 240 -/

/-- Source: Lei 12/2022 [corpo] art. 240 (vigor 1900-01-01). Fundo Ambiental pays 80 % of the per-hectare cost
(10⁻⁵ cent). -/
def autoctonesApoioHectare (custoHectare : Cents) : Int := scaled custoHectare 80000

/-- Source: Lei 12/2022 [corpo] art. 240 (vigor 1900-01-01). Total support must fit the 5 000 000 € allocation. -/
def autoctonesDentroDotacao (hectares : Nat) (custoHectare : Cents) : Bool :=
  decide ((hectares : Int) * autoctonesApoioHectare custoHectare ≤ 500000000 * 100000)

/-! ## Art. 246 -/

/-- Source: Lei 12/2022 [corpo] art. 246 n.º 1, n.º 2 (vigor 1900-01-01). Fundo Ambiental → IMT for the 51 ENMAC measures:
up to 1 000 000 €; IMT may pass allocations to the bodies responsible for each measure. -/
def enmacTransferenciaConforme (montante : Cents) (medida : Nat) : Bool :=
  decide (0 ≤ montante ∧ montante ≤ 100000000) && decide (1 ≤ medida ∧ medida ≤ 51)

end Law.Acts.Lei_12_2022.P040
