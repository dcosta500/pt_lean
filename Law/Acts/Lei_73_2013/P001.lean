import Law.Common
import Law.Prazos.Auxiliares
import Law.Civil.GeralObrigacoes

/-!
# Lei das Finanças Locais (Lei 73/2013), first part: definitions, stability, CCF, tax revenue, budget, credit

## Articles formalized
2.º (entity classes, commitments, contingent liabilities), 5.º (stability principle and transfer guarantee),
12.º (Conselho de Coordenação Financeira), 16.º (exemptions and tax benefits), 17.º (collection charges and the
transfer of the net revenue), 18.º-A (IMI split between municipalities), 19.º (information from the AT), 22.º-A
(reimbursement of expenditure assumed for the central administration), 23.º (revenue of the freguesias),
31.º and 37.º (dates and split of the transfers), 39.º (deduction for debts), 44.º, 45.º, 46.º-A (multi-year
framework, budget calendar, late budget), 47.º (regulation deadline), 49.º and 53.º (municipal credit),
55.º (credit of the freguesias), 59.º and 60.º (financial recovery plan), 67.º (use of the amounts withheld),
69.º (transfers to the intermunicipal entities), 75.º (consolidation of accounts).

## Modelling choices and readings
* Periods in "dias" are counted in calendar days from the triggering day (`Date.addDays`); the statute does not say
  whether they are working days, and nothing here depends on that choice except where a deadline falls on a
  non-working day (17.º n.º 5, 19.º n.º 1), which is modelled with an explicit holiday predicate.
* Money is `Cents`, rates are milli-percent (`Rate`). Percentages of an amount are kept exact in units of 10⁻⁵ cent
  (`scaled`), and only the duodécimo and the 20 % cap of 60.º use integer division (floor), which the text does not specify.
* Judgments left to the authorities (adequate, relevant, "caráter excecional") are Boolean inputs. Hearing,
  authorisation and approval requirements are Boolean inputs; the competent body is not modelled.
* 5.º n.º 6 (phasing of the 2018 differential): "no mínimo de 25 % em 2019, no mínimo de 25 % em 2020 e o remanescente
  em 2021" can be read as cumulative minimums 25/50/100 % (each year adds at least 25 %) or as levels 25/25/100 %
  (`quotaCumulativa`, `quotaNivel`); they differ only in 2020.
* 5.º n.º 5 says the participation guarantees a variation "igual" to that of the forecast tax revenue; n.º 8 adds
  that the participation is "pelo menos igual à do ano anterior". Here the guarantee is a floor and n.º 8 a second floor
  (`minimoParticipacao`). Read as an exact variation, n.º 5 would contradict n.º 8 whenever the forecast revenue falls.
* 12.º: the DRE text repeats the numbers 8 to 10 (a second "8", "9" and "10" follow the first "9"); the paragraph that gives
  early access is the first "9" and the later ones refer to it as "n.º 7". The citations below use the DRE numbers and
  say which series. The deadlines 10 days before the meeting and 30 days after it are encoded.
* 31.º n.º 4: a communication after 30 June is treated as absent only when `tardiaConta = false` (parameter).
* 55.º n.º 10 refers to "o limite de endividamento previsto no n.º 7"; the limit is in n.º 8 (n.º 7 lists prohibitions).
  The limit used here is that of n.º 8. n.º 9 reduces "o montante da dívida" by 10 % of the debt (not of the excess),
  and is applied to the same debt as n.º 8.
* 67.º: a supplier debt overdue 90 days or less is "outra dívida já vencida" (b); a loan instalment that is overdue
  is likewise class b. Amounts are paid in class order and, within a class, by due date.
* 75.º: control is a Boolean per entity kind; the casuistic test of n.º 4 c) is one input per limb (power, result).
* 69.º n.º 6: "não podendo exceder 10 % de crescimento" is a cap; the amount in n.º 1 is limited by it.
* Arts. 31 n.º 2 and 37 n.º 2: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
  The other fixed dates of the module are still nominal.

## Findings
None. `piso5_5_vs_teto69_6` was listed here and is withdrawn: 69.º n.º 6 itself says which rule
prevails.

## Other properties
* `piso5_5_vs_teto69_6`, `piso_le_teto_iff`: the guarantee of 5.º n.º 5 is above the cap of 69.º n.º
  6 exactly when the forecast variation exceeds 10 %. This is not a conflict: 69.º n.º 6 applies 5.º
  n.º 5 to the intermunicipal entities "não podendo exceder, em cada ano face ao ano anterior, 10 %
  de crescimento de transferências", so the cap limits the guarantee.
* `servico_e_reclassificada_disjuntas`: the classes of 2.º f) and g) never overlap.
* `fase_acumulada_completa`: the cumulative reading of 5.º n.º 6 reaches 100 % in 2021.
* `extraordinaria_precisa_de_4`: a third of the ten members of the CCF is four members.
* `duracao_maxima_beneficio`: tax benefits of 16.º n.º 3 last at most ten years in total.
* `encargos_por_estado`, `anteriorUtilN_util`, `anteriorUtil_sem_feriados`: the deadline of 17.º n.º 5.
* `repartoIMI_soma`: the shares of 18.º-A add up to the revenue.
* `perc31_le_90`, `capital31_min`: at least 10 % of the FEF is capital revenue (31.º n.º 3).
* `limite39_antitono_fsm`: a larger FSM lowers the deduction limit of 39.º.
* `dividas55_9_estavel`: the 10 % annual reduction of 55.º n.º 9 keeps a compliant freguesia compliant.
* `pagar_soma_le`, `fornecedor_ordem_coerente`: 67.º n.º 1 and n.º 4 agree on the order among suppliers.

## Left out
* 2.º: the remaining definitions turn on classification by the national statistics authority. 5.º n.º 1 to 3, 7 and 9
  (principles, the proposal of the CCF, the correction mechanisms). 12.º n.º 1, 3, 4, 6, 8 (mission, designation,
  chair, hearing, observer). 16.º n.º 2, 5, 8, 9, 11 (competence, definition by reference, access to data, de minimis).
  17.º n.º 1 to 3, 6, 7, 9, 10. 19.º n.º 4, 6, 7. 22.º-A n.º 1, 2, 5, 7. 31.º n.º 6, 37.º n.º 3, 44.º n.º 1, 53.º n.º 2
  to 4, 55.º n.º 4 to 7, 59.º n.º 3, 6 to 8, 60.º n.º 3, 67.º n.º 3, 5, 75.º n.º 5 to 8 (competences, information,
  documents to be produced).
-/

namespace Law.Acts.Lei_73_2013.P001
open Law
open Law.Prazos (passaFim)
open Law.Civil.GeralObrigacoes (addMonths)

/-! ## Calendar helpers -/

/-- Day `d` is a working day: Monday to Friday and not a holiday. `fer` is the holiday predicate. -/
def diaUtil (fer : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !fer d

/-- Working day test on a day number (`Date.toDays`), 0 being a Wednesday offset as in `Date.weekday`. -/
def diaUtilN (fer : Date → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !fer (Date.ofDays n)

/-- The latest working day not after day number `n`, looking back at most `k` days. -/
def anteriorUtilN (fer : Date → Bool) : Nat → Nat → Nat
  | 0, n => n
  | k + 1, n => if diaUtilN fer n then n else if n = 0 then 0 else anteriorUtilN fer k (n - 1)

/-- The latest working day on or before `d` (searching back at most `k` days). -/
def anteriorUtil (fer : Date → Bool) (k : Nat) (d : Date) : Date := Date.ofDays (anteriorUtilN fer k d.toDays)

theorem anteriorUtilN_le (fer : Date → Bool) (k n : Nat) : anteriorUtilN fer k n ≤ n := by
  induction k generalizing n with
  | zero => simp [anteriorUtilN]
  | succ k ih =>
    simp only [anteriorUtilN]
    split
    · exact Nat.le_refl _
    · split
      · omega
      · have := ih (n - 1); omega

theorem anteriorUtilN_util (fer : Date → Bool) (k n : Nat) (h : diaUtilN fer n = true) :
    anteriorUtilN fer (k + 1) n = n := by
  simp [anteriorUtilN, h]

theorem anteriorUtilN_nao (fer : Date → Bool) (k n : Nat) (h : diaUtilN fer n = false) (hn : n ≠ 0) :
    anteriorUtilN fer (k + 1) n = anteriorUtilN fer k (n - 1) := by
  simp [anteriorUtilN, h, hn]

/-- If the search has enough room and there are no holidays the result is a working day at most two days earlier. -/
theorem anteriorUtil_sem_feriados (k n : Nat) (hk : 3 ≤ k) (hn : 2 ≤ n) :
    diaUtilN (fun _ => false) (anteriorUtilN (fun _ => false) k n) = true ∧
      n ≤ anteriorUtilN (fun _ => false) k n + 2 := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 3 := ⟨k - 3, by omega⟩
  have h : ∀ m, diaUtilN (fun _ => false) m = decide ((m + 2) % 7 < 5) := by
    intro m; simp [diaUtilN]
  by_cases h0 : (n + 2) % 7 < 5
  · rw [anteriorUtilN_util _ _ _ (by rw [h]; simpa using h0)]
    exact ⟨by rw [h]; simpa using h0, by omega⟩
  · have e0 : diaUtilN (fun _ => false) n = false := by rw [h]; simpa using h0
    rw [anteriorUtilN_nao _ _ _ e0 (by omega)]
    by_cases h1 : (n - 1 + 2) % 7 < 5
    · rw [anteriorUtilN_util _ _ _ (by rw [h]; simpa using h1)]
      exact ⟨by rw [h]; simpa using h1, by omega⟩
    · have e1 : diaUtilN (fun _ => false) (n - 1) = false := by rw [h]; simpa using h1
      rw [anteriorUtilN_nao _ _ _ e1 (by omega)]
      have h2 : (n - 1 - 1 + 2) % 7 < 5 := by omega
      rw [anteriorUtilN_util _ _ _ (by rw [h]; simpa using h2)]
      exact ⟨by rw [h]; simpa using h2, by omega⟩

/-- End of a period of `n` days counted from `s`. -/
def fimDias (s : Date) (n : Nat) : Date := s.addDays n

/-- The following month, as (year, month). -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- The last working day of the month (y, m). -/
def ultimoDiaUtil (fer : Date → Bool) (y m : Nat) : Date :=
  anteriorUtil fer 10 ⟨y, m, Date.daysInMonth y m⟩

/-! ## Art. 2.º: definitions -/

/-- An entity of the local sector, as classified by the national statistics authority. -/
structure EntidadeLocal where
  /-- Included in the local-government subsector in the latest sector accounts. -/
  noSetorLocal : Bool
  /-- It has administrative and financial autonomy. -/
  autonomiaAdminFinanceira : Bool
  /-- It has the nature, form and designation of a public enterprise, public foundation or public association. -/
  formaPublica : Bool

/-- Source: Lei 73/2013 [corpo] art. 2 (vigor 1900-01-01). Alínea f): every body of the local sector with
administrative and financial autonomy that does not have the form of a public enterprise, foundation or association. -/
def servicoFundoAutonomo (e : EntidadeLocal) : Bool :=
  e.noSetorLocal && e.autonomiaAdminFinanceira && !e.formaPublica

/-- Source: Lei 73/2013 [corpo] art. 2 (vigor 1900-01-01). Alínea g): a public enterprise, foundation or association
that was included in the local-government subsector. -/
def entidadePublicaReclassificada (e : EntidadeLocal) : Bool := e.formaPublica && e.noSetorLocal

theorem servico_e_reclassificada_disjuntas (e : EntidadeLocal) :
    ¬ (servicoFundoAutonomo e = true ∧ entidadePublicaReclassificada e = true) := by
  simp [servicoFundoAutonomo, entidadePublicaReclassificada]
  intro _ _ h; simp [h]

/-- Source: Lei 73/2013 [corpo] art. 2 (vigor 1900-01-01). Alínea e): a company (sociedade) in which the local public
entities can exercise a dominant influence, by holding the majority of capital or votes, by the right to appoint or dismiss
the majority of the management or supervisory members, or by any other form of management control. -/
def empresaLocal (sociedade maioriaCapitalOuVotos designaMaioriaOrgaos outroControlo : Bool) : Bool :=
  sociedade && (maioriaCapitalOuVotos || designaMaioriaOrgaos || outroControlo)

/-- Source: Lei 73/2013 [corpo] art. 2 (vigor 1900-01-01). Alínea h): a commitment is assumed when a formal action is
taken (purchase order, order note or equivalent, signature of a contract, agreement or protocol); permanent obligations
(wages, rents, electricity) are commitments too, assumed from the first such action. -/
def compromissoAssumido (acaoFormalExecutada : Bool) : Bool := acaoFormalExecutada

/-- Source: Lei 73/2013 [corpo] art. 2 (vigor 1900-01-01). Alínea i): a contingent liability is either a possible
obligation whose existence depends on uncertain future events not wholly under the entity's control, or a present
obligation that is not recognised because an outflow is not probable or the amount cannot be measured reliably. -/
def responsabilidadeContingente (possivelPorEventosIncertos obrigacaoPresente saidaProvavel mensuravel : Bool) : Bool :=
  possivelPorEventosIncertos || (obrigacaoPresente && (!saidaProvavel || !mensuravel))

/-! ## Art. 5.º: stability and the transfer guarantee -/

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 4 (vigor 2019-01-01). The State transfers may be reduced only within the
procedure on macroeconomic imbalances or the excessive deficit procedure of EU law. -/
def reducaoTransferenciasAdmissivel (procDesequilibrios procDefice : Bool) : Bool := procDesequilibrios || procDefice

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 5 (vigor 2019-01-01). The period of the guarantee ends in 2021. -/
def garantiaVigente (ano : Nat) : Bool := decide (ano ≤ 2021)

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 5 (vigor 2019-01-01). The transfer guaranteed from the previous year's
transfer `anterior` when the forecast tax revenue varies by `variacao` (milli-percent), in units of 10⁻⁵ cent. -/
def garantia5 (anterior : Cents) (variacao : Rate) : Int := anterior * (100000 + variacao)

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 5, n.º 8 (vigor 2019-01-01). The least participation of a municipality or freguesia
in State taxes during the period: the guarantee of n.º 5 and, by n.º 8, at least that of the previous year. -/
def minimoParticipacao (anterior : Cents) (variacao : Rate) : Int := max (garantia5 anterior variacao) (anterior * 100000)

theorem minimoParticipacao_ge_anterior (a v : Int) : a * 100000 ≤ minimoParticipacao a v := by
  unfold minimoParticipacao garantia5; omega

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 6 (vigor 2019-01-01). Cumulative minimum share (milli-percent) of the 2018 differential
that must be included in the transfers, read as "at least 25 % more each year" (the 2021 share is the remainder). -/
def quotaCumulativa (ano : Nat) : Option Rate :=
  if ano = 2019 then some 25000 else if ano = 2020 then some 50000 else if ano = 2021 then some 100000 else none

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 6 (vigor 2019-01-01). The same phasing read as levels: at least 25 % in 2019, at
least 25 % in 2020 and the whole remainder in 2021. -/
def quotaNivel (ano : Nat) : Option Rate :=
  if ano = 2019 then some 25000 else if ano = 2020 then some 25000 else if ano = 2021 then some 100000 else none

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 6 (vigor 2019-01-01). The minimum amount of the differential `dif` to be added in
`ano`, in units of 10⁻⁵ cent, under a reading of the phasing. -/
def diferencialMinimo (quota : Nat → Option Rate) (dif : Cents) (ano : Nat) : Option Int :=
  (quota ano).map (fun q => scaled dif q)

theorem fase_acumulada_completa : quotaCumulativa 2021 = some 100000 ∧ quotaNivel 2021 = some 100000 := by decide

theorem leituras_fase_diferem : ∀ ano, quotaCumulativa ano ≠ quotaNivel ano ↔ ano = 2020 := by
  intro ano
  unfold quotaCumulativa quotaNivel
  by_cases h1 : ano = 2019 <;> by_cases h2 : ano = 2020 <;> by_cases h3 : ano = 2021 <;> simp [h1, h2, h3] <;> omega

/-- Source: Lei 73/2013 [corpo] art. 5 n.º 10 (vigor 2019-01-01). The forecast variation is updated each year by 15 July. -/
def limiteAtualizacao5 (ano : Nat) : Date := ⟨ano, 7, 15⟩

/-! ## Art. 12.º: Conselho de Coordenação Financeira -/

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 2 (vigor 2019-01-01). Number of members of the CCF: six representatives of the
Government and the administration (alíneas a) to f)), two of the ANMP and two of the ANAFRE. -/
def membrosCCF : Nat := 1 + 1 + 1 + 1 + 1 + 1 + 2 + 2

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 5 (vigor 2019-01-01). The two ordinary meetings of a year must take place by 15 March
and by 15 September. -/
def limitesReunioesOrdinarias (ano : Nat) : List Date := [⟨ano, 3, 15⟩, ⟨ano, 9, 15⟩]

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 5 (vigor 2019-01-01). An extraordinary meeting is called by the chair or at the
request of a third of the members (`pedidos` of the `membrosCCF`). -/
def reuniaoExtraordinariaValida (iniciativaPresidente : Bool) (pedidos : Nat) : Bool :=
  iniciativaPresidente || decide (membrosCCF ≤ 3 * pedidos)

theorem extraordinaria_precisa_de_4 :
    reuniaoExtraordinariaValida false 4 = true ∧ reuniaoExtraordinariaValida false 3 = false := by decide

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 7 (vigor 2019-01-01). The CCF proposes the convergence percentage at its first
meeting of the year (`numeroNoAno` counts from 1). -/
def propostaConvergenciaNaReuniao (numeroNoAno : Nat) : Bool := numeroNoAno == 1

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 10 (vigor 2019-01-01). Second series of numbers of the DRE text, paragraph "9" and
"10": the information is made available in the SIIAL at least 10 days before the meeting. -/
def informacaoDisponibilizadaTempestiva (disponibilizacao reuniao : Date) : Bool :=
  decide (fimDias disponibilizacao 10 ≤ reuniao)

/-- Source: Lei 73/2013 [corpo] art. 12 n.º 11 (vigor 2019-01-01). The CCF sends its report to the two members of the
Government within 30 days after the meeting. -/
def relatorioCCFTempestivo (reuniao envio : Date) : Bool := decide (envio ≤ fimDias reuniao 30)

/-! ## Art. 16.º: exemptions and tax benefits -/

/-- The persons named in n.º 1. -/
inductive Sujeito16
  | estadoOuRegiaoAutonoma | servicoOuOrganismo | institutoPublicoNaoEmpresarial | institutoPublicoEmpresarial
  | municipio | freguesia | associacaoDeMunicipiosOuFreguesias | outro
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 1 (vigor 2019-01-01). The State, the Autonomous Regions, their services and bodies
(including the public institutes that are not enterprises), the municipalities, freguesias and their associations are exempt
from every tax of the law, except that the IMI exemption does not cover buildings not used for public-interest activities. -/
def isento16 (s : Sujeito16) (imi : Bool) (edificioNaoAfeto : Bool) : Bool :=
  (match s with
    | .institutoPublicoEmpresarial => false
    | .outro => false
    | _ => true) && !(imi && edificioNaoAfeto)

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 3 (vigor 2019-01-01). A benefit granted under the municipal regulation lasts at most
five years and can be renewed once, for at most five years more; the benefit must be generic and pursue a relevant public interest. -/
def beneficioValido16 (anosInicial : Nat) (renovacao : Option Nat) (generico interessePublico : Bool) : Bool :=
  generico && interessePublico && decide (anosInicial ≤ 5) &&
    (match renovacao with | none => true | some r => decide (r ≤ 5))

theorem duracao_maxima_beneficio (a : Nat) (r : Option Nat) (g i : Bool)
    (h : beneficioValido16 a r g i = true) : a + r.getD 0 ≤ 10 := by
  unfold beneficioValido16 at h
  cases r <;> simp at h <;> simp <;> omega

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 4 (vigor 2019-01-01). For a benefit tied to a large investment project the
municipality has 45 days from the consultation to state its view. -/
def pronunciaMunicipalTempestiva (consulta resposta : Date) : Bool := decide (resposta ≤ fimDias consulta 45)

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 4 (vigor 2019-01-01). Compensation through the State Budget is due when the
municipality expressly disagrees within the 45 days. -/
def compensacaoGrandeProjeto (discordanciaExpressa : Bool) (consulta comunicacao : Date) : Bool :=
  discordanciaExpressa && pronunciaMunicipalTempestiva consulta comunicacao

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 6, n.º 7 (vigor 2019-01-01). When the State grants a subjective exemption from a municipal
tax, the municipality is heard and compensated if it expressly disagrees; automatic exemptions and those that follow from
international law are excluded. -/
def compensacaoIsencaoSubjetiva (subjetiva automatica direitoInternacional discordanciaExpressa : Bool) : Bool :=
  subjetiva && !automatica && !direitoInternacional && discordanciaExpressa

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 10 (vigor 2019-01-01). The municipalities report the benefits recognised to the AT by 31 December. -/
def comunicacaoBeneficios16 (ano : Nat) : Date := ⟨ano, 12, 31⟩

/-! ## Art. 17.º: collection charges and transfer of the net revenue -/

/-- How the State services act for the municipality in n.º 4. -/
inductive ModoCobranca | soLiquidacao | liquidacaoECobranca
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 17 n.º 4 (vigor 2019-01-01). The largest charge, in units of 10⁻⁵ cent: 1,5 % of the amount
assessed for assessment alone, or 2,5 % of the amount collected for assessment and collection. -/
def encargoMaximo (modo : ModoCobranca) (liquidado cobrado : Cents) : Int :=
  match modo with
  | .soLiquidacao => scaled liquidado 1500
  | .liquidacaoECobranca => scaled cobrado 2500

/-- Source: Lei 73/2013 [corpo] art. 17 n.º 4 (vigor 2019-01-01). The charge `encargo` (cents) is admissible. -/
def encargoAdmissivel (modo : ModoCobranca) (liquidado cobrado encargo : Cents) : Bool :=
  decide (scaled encargo 100000 ≤ encargoMaximo modo liquidado cobrado)

theorem encargos_por_estado (liquidado cobrado e : Int) (h : 0 ≤ cobrado) (he : encargoAdmissivel .liquidacaoECobranca liquidado cobrado e = true) :
    e ≤ cobrado := by
  unfold encargoAdmissivel encargoMaximo scaled at he
  simp at he
  omega

/-- Source: Lei 73/2013 [corpo] art. 17 n.º 5 (vigor 2019-01-01). The net revenue is transferred to the municipality by day
20 of the month after the payment, or the previous working day when the 20th is not one. `fer` marks holidays. -/
def prazoTransferencia17 (fer : Date → Bool) (pagamento : Date) : Date :=
  let (y, m) := mesSeguinte pagamento.y pagamento.m
  anteriorUtil fer 10 ⟨y, m, 20⟩

/-- Source: Lei 73/2013 [corpo] art. 17 n.º 8 (vigor 2019-01-01). Default interest is due by the central administration when
the transfer of a municipality's own tax revenue is late. -/
def juroDeMoraDevido17 (fer : Date → Bool) (pagamento transferencia : Date) : Bool :=
  decide (prazoTransferencia17 fer pagamento < transferencia)

/-! ## Art. 18.º-A: IMI split between municipalities -/

/-- Source: Lei 73/2013 [corpo] art. 18-A n.º 1 (vigor 2020-04-01). The split applies to an unfenced urban property located in more
than one municipality. -/
def aplicaRepartoIMI (urbanoNaoVedado : Bool) (municipios : Nat) : Bool := urbanoNaoVedado && decide (2 ≤ municipios)

/-- Source: Lei 73/2013 [corpo] art. 18-A n.º 1 (vigor 2020-04-01). The IMI revenue is split in proportion to the construction value
in each municipality: the numerator of each share, over the common denominator `valores.sum`. -/
def repartoIMI (receita : Cents) (valores : List Nat) : List Int := valores.map (fun (v : Nat) => receita * (v : Int))

theorem repartoIMI_soma (receita : Int) (valores : List Nat) :
    (repartoIMI receita valores).sum = receita * (valores.sum : Int) := by
  induction valores with
  | nil => simp [repartoIMI]
  | cons v vs ih =>
    simp only [repartoIMI, List.map_cons, List.sum_cons] at ih ⊢
    rw [ih]; push_cast; rw [Int.mul_add]

/-- Source: Lei 73/2013 [corpo] art. 18-A n.º 3 (vigor 2020-04-01). After hearing all the municipalities concerned the AT fixes the
split within 90 days. -/
def fixacaoRepartoTempestiva (fimAudicao fixacao : Date) : Bool := decide (fixacao ≤ fimDias fimAudicao 90)

/-! ## Art. 19.º: information from the AT -/

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The AT reports by the last working day of the month after the transfer. -/
def limiteComunicacaoAT (fer : Date → Bool) (anoTransf mesTransf : Nat) : Date :=
  let (y, m) := mesSeguinte anoTransf mesTransf
  ultimoDiaUtil fer y m

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The derrama information is updated up to the last working day of
July, September and December. -/
def datasAtualizacaoDerrama (fer : Date → Bool) (ano : Nat) : List Date :=
  [ultimoDiaUtil fer ano 7, ultimoDiaUtil fer ano 9, ultimoDiaUtil fer ano 12]

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 2 b) (vigor 1900-01-01). A taxpayer is counted when its turnover exceeds 150 000 euros. -/
def contaVolumeNegocios19 (volumeNegocios : Cents) : Bool := decide (15000000 < volumeNegocios)

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 2 c) (vigor 1900-01-01). A taxpayer is counted when its taxable amount exceeds 50 000 euros. -/
def contaMateriaColetavel19 (materiaColetavel : Cents) : Bool := decide (5000000 < materiaColetavel)

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The yearly dates: IMI and IMT data by 31 May, derrama data by 30 September. -/
def datasAnuais19 (ano : Nat) : Date × Date × Date := (⟨ano, 5, 31⟩, ⟨ano, 5, 31⟩, ⟨ano, 9, 30⟩)

/-- Source: Lei 73/2013 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Until the decree-law is published, information on pending tax enforcement is given by 31 July. -/
def limiteExecucoesFiscais19 (ano : Nat) : Date := ⟨ano, 7, 31⟩

/-! ## Art. 22.º-A: reimbursement of expenditure assumed for the central administration -/

/-- Source: Lei 73/2013 [corpo] art. 22-A n.º 3, n.º 4 (vigor 1900-01-01). The municipality or freguesia is reimbursed exactly
the expenditure assumed, unless the instrument expressly shares the costs. -/
def reembolsoDevido22A (despesaAssumida : Cents) (partilhaExpressa : Bool) : Cents :=
  if partilhaExpressa then 0 else despesaAssumida

/-- Source: Lei 73/2013 [corpo] art. 22-A n.º 3 (vigor 1900-01-01). Reimbursement is due within 90 days of the receipt (quitação),
once the legal procedures are complied with. -/
def reembolsoTempestivo22A (quitacao pagamento : Date) : Bool := decide (pagamento ≤ fimDias quitacao 90)

/-- Source: Lei 73/2013 [corpo] art. 22-A n.º 6 (vigor 1900-01-01). At the end of June and December the processing bodies inform the DGAL. -/
def datasInformacaoDGAL22A (ano : Nat) : List Date := [⟨ano, 6, 30⟩, ⟨ano, 12, 31⟩]

/-! ## Art. 23.º: revenue of the freguesias -/

/-- Source: Lei 73/2013 [corpo] art. 23 n.º 1 a) (vigor 2019-01-01). The IMI revenue of a freguesia: all of the IMI on rústicos
and 1 % of the IMI on urbanos, in units of 10⁻⁵ cent. -/
def receitaIMIFreguesia (rustico urbano : Cents) : Int := rustico * 100000 + scaled urbano 1000

/-- Source: Lei 73/2013 [corpo] art. 23 n.º 2 (vigor 2019-01-01). A freguesia is compensated when a subjective exemption from the IMI is
granted by the State or the municipality against its express disagreement. -/
def compensacaoFreguesia (imi isencaoSubjetiva discordanciaExpressa : Bool) : Bool :=
  imi && isencaoSubjetiva && discordanciaExpressa

/-! ## Arts. 31.º and 37.º: dates and split of the transfers -/

/-- Source: Lei 73/2013 [corpo] art. 31 n.º 2 (vigor 2019-01-01). Municipal participations, except the FEF, are paid in twelfths by
day 15 of each month; `isFEF` marks the FEF. -/
def vencimentoDuodecimo (isFEF : Bool) (ano mes : Nat) : Option Date :=
  if isFEF then none else some (passaFim ⟨ano, mes, 15⟩)

/-- Source: Lei 73/2013 [corpo] art. 31 n.º 2 (vigor 2019-01-01). One twelfth of the annual amount (rounded down). -/
def duodecimo (anual : Int) : Int := anual / 12

/-- Source: Lei 73/2013 [corpo] art. 31 n.º 3, n.º 4 (vigor 2019-01-01). The percentage of the FEF treated as current transfer
(milli-percent): the one the municipality informed by 30 June of the previous year (if `tardiaConta`, a late one counts too),
otherwise 90 %; never more than 90 %. -/
def percentagemCorrenteFEF (informada : Option (Date × Rate)) (anoOrcamento : Nat) (tardiaConta : Bool) : Int :=
  match informada with
  | none => 90000
  | some (data, p) =>
    if tardiaConta || decide (data ≤ ⟨anoOrcamento - 1, 6, 30⟩) then min p 90000 else 90000

theorem perc31_le_90 (i : Option (Date × Rate)) (a : Nat) (t : Bool) : (percentagemCorrenteFEF i a t : Int) ≤ 90000 := by
  unfold percentagemCorrenteFEF
  split
  · exact Int.le_refl _
  · split
    · exact Int.min_le_right _ _
    · exact Int.le_refl _

/-- Source: Lei 73/2013 [corpo] art. 31 n.º 3 (vigor 2019-01-01). The capital part of the FEF, in units of 10⁻⁵ cent. -/
def capitalFEF (fef : Int) (percCorrente : Int) : Int := scaled fef (100000 - percCorrente)

theorem capital31_min (fef : Int) (h : 0 ≤ fef) (i : Option (Date × Rate)) (a : Nat) (t : Bool) :
    scaled fef 10000 ≤ capitalFEF fef (percentagemCorrenteFEF i a t) := by
  have := perc31_le_90 i a t
  unfold capitalFEF scaled
  exact Int.mul_le_mul_of_nonneg_left (by omega) h

/-- Source: Lei 73/2013 [corpo] art. 31 n.º 5 (vigor 2019-01-01). The DGAL states the values of next year's transfers by 31 August. -/
def limiteIndicacaoDGAL (ano : Nat) : Date := ⟨ano, 8, 31⟩

/-- Source: Lei 73/2013 [corpo] art. 37 n.º 2 (vigor 2024-01-01). The FFF is transferred monthly, by day 15. -/
def vencimentoFFF (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- 15 September 2024 is a Sunday. -/
example : vencimentoDuodecimo false 2024 9 = some ⟨2024, 9, 16⟩ ∧
    vencimentoFFF 2024 9 = ⟨2024, 9, 16⟩ := by
  decide +kernel

/-! ## Art. 39.º: deduction from the transfers -/

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). A deduction is possible for debts recognised by a final court judgment, or
claimed from the DGAL and recognised by the local authority. -/
def deducaoPossivel (sentencaTransitada reclamadaEReconhecida : Bool) : Bool :=
  sentencaTransitada || reclamadaEReconhecida

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). The global amount on which the cap is computed: all the transfers
under the law, including the variable IRS participation, less the FSM (which is earmarked). -/
def montanteGlobal39 (transferencias irsVariavel fsm : Cents) : Cents := transferencias + irsVariavel - fsm

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). The deduction may be at most 20 % of the global amount (units of 10⁻⁵ cent). -/
def limiteDeducao (transferencias irsVariavel fsm : Cents) : Int :=
  scaled (montanteGlobal39 transferencias irsVariavel fsm) 20000

theorem limite39_antitono_fsm {t i f f' : Int} (h : f ≤ f') :
    limiteDeducao t i f' ≤ limiteDeducao t i f := by
  unfold limiteDeducao montanteGlobal39 scaled; omega

/-! ## Arts. 44.º, 45.º, 46.º-A: multi-year framework and budget -/

/-- Source: Lei 73/2013 [corpo] art. 44 n.º 2, n.º 3 (vigor 2019-01-01). The framework covers the budget year and the four following
ones; its limits bind in the budget year and are only indicative in the other years. -/
def anoNoQuadro (anoOrcamento ano : Nat) : Bool := decide (anoOrcamento ≤ ano ∧ ano ≤ anoOrcamento + 4)

/-- Source: Lei 73/2013 [corpo] art. 44 n.º 3 (vigor 2019-01-01). Only the limit of the budget year is binding. -/
def limiteVinculativo (anoOrcamento ano : Nat) : Bool := decide (ano = anoOrcamento)

/-- Source: Lei 73/2013 [corpo] art. 44 n.º 2, n.º 3 (vigor 2019-01-01). The expenditure respects the framework: in every year of the
framework where the limit binds, the expenditure does not exceed it. -/
def respeitaQuadro (anoOrcamento : Nat) (limite despesa : Nat → Cents) : Prop :=
  ∀ ano, anoNoQuadro anoOrcamento ano = true → limiteVinculativo anoOrcamento ano = true → despesa ano ≤ limite ano

/-- Source: Lei 73/2013 [corpo] art. 45 n.º 1, n.º 2 (vigor 2020-11-05). The last day for the executive body to present the budget
proposal for the following year: 30 November of `ano`, or three months from taking office when the elections were held between
30 July and 15 December of `ano`. -/
def limitePropostaOrcamento (ano : Nat) (eleicao posse : Date) : Date :=
  if decide ((⟨ano, 7, 30⟩ : Date) ≤ eleicao ∧ eleicao ≤ ⟨ano, 12, 15⟩) then addMonths posse 3 else ⟨ano, 11, 30⟩

/-- Source: Lei 73/2013 [corpo] art. 46-A n.º 1, n.º 2 (vigor 2019-01-01). While the new budget is not approved, the budget in
force in the previous year, with the changes made until 31 December, stays in execution. `Rubrica` is an index of appropriation. -/
def dotacaoEmExecucao (novoAprovado : Bool) (anteriorComAlteracoes novo : Nat → Cents) : Nat → Cents :=
  if novoAprovado then novo else anteriorComAlteracoes

/-! ## Art. 47.º: regulation -/

/-- Source: Lei 73/2013 [corpo] art. 47 (vigor 1900-01-01). The decree-law is to be approved within 120 days of the publication of the law
(3 September 2013). -/
def limiteRegulamentacao47 : Date := fimDias ⟨2013, 9, 3⟩ 120

example : limiteRegulamentacao47 = ⟨2014, 1, 1⟩ := by decide

/-! ## Art. 49.º and 53.º: municipal credit -/

/-- Source: Lei 73/2013 [corpo] art. 49 n.º 2 (vigor 2019-01-01). Short term means maturity up to one year, medium and long term more than one. -/
def eCurtoPrazo (mesesMaturidade : Nat) : Bool := decide (mesesMaturidade ≤ 12)

/-- Source: Lei 73/2013 [corpo] art. 49 n.º 6 (vigor 2019-01-01). A medium or long term contract whose effects last two or more
terms of office needs the absolute majority of the members of the municipal assembly in office. -/
def exigeMaioriaAbsoluta (mesesMaturidade : Nat) (mandatosAfetados : Nat) : Bool :=
  !eCurtoPrazo mesesMaturidade && decide (2 ≤ mandatosAfetados)

/-- Source: Lei 73/2013 [corpo] art. 49 n.º 6 (vigor 2019-01-01). Absolute majority of the members in office. -/
def maioriaAbsoluta (favoraveis emFuncoes : Nat) : Bool := decide (emFuncoes < 2 * favoraveis)

/-- A request to the municipal assembly to authorise a loan. -/
structure PedidoEmprestimo where
  emEuros : Bool
  mesesMaturidade : Nat
  instituicoesConsultadas : Nat
  mapaCapacidadeEndividamento : Bool
  mandatosAfetados : Nat
  favoraveis : Nat
  membrosEmFuncoes : Nat

/-- Source: Lei 73/2013 [corpo] art. 49 n.º 2, n.º 5, n.º 6 (vigor 2019-01-01). The loan is in euros, the request shows consultation of at least
three credit institutions and the debt-capacity table, and the majority required by n.º 6 (if any) is met. -/
def emprestimoRegular49 (p : PedidoEmprestimo) : Bool :=
  p.emEuros && decide (3 ≤ p.instituicoesConsultadas) && p.mapaCapacidadeEndividamento &&
    (!exigeMaioriaAbsoluta p.mesesMaturidade p.mandatosAfetados || maioriaAbsoluta p.favoraveis p.membrosEmFuncoes)

/-- The prohibited operations of n.º 7. -/
inductive OperacaoVedada | letrasAvalGarantias | emprestimoAEntidades | consolidacaoDividaCurtoPrazo
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 49 n.º 7, n.º 8, n.º 9 (vigor 2019-01-01). The operation is forbidden unless the law expressly allows it
(operations through financial institutions count as direct ones, n.º 8); agreements with creditors to pay debts recognised by a final
judgment are outside the third prohibition. -/
def operacaoVedada (op : OperacaoVedada) (expressamentePermitida acordoDividaJudicial : Bool) : Bool :=
  !expressamentePermitida && !(op == .consolidacaoDividaCurtoPrazo && acordoDividaJudicial)

/-- Source: Lei 73/2013 [corpo] art. 53 n.º 1, n.º 4 (vigor 1900-01-01). The debt limit may be exceeded by a loan to recover municipal
infrastructure hit by a declared public calamity, for at most 10 years and with prior authorisation of the two members of the Government. -/
def excecaoCalamidade (calamidadeDecretada finalidadeRecuperacao : Bool) (anos : Nat) (autorizado : Bool) : Bool :=
  calamidadeDecretada && finalidadeRecuperacao && decide (anos ≤ 10) && autorizado

/-- Source: Lei 73/2013 [corpo] art. 53 n.º 5, n.º 6 (vigor 1900-01-01). The excess must be reduced: after the exception period if the municipality
is still above the limit, and at once (even during the exception) when it was already above the limit when it contracted the loan. -/
def reducaoExigivel53 (hoje fimExcecao : Date) (acimaDoLimite jaViolavaNaContratacao : Bool) : Bool :=
  acimaDoLimite && (jaViolavaNaContratacao || decide (fimExcecao < hoje))

theorem reducao53_durante_excecao (hoje fim : Date) (a j : Bool) (h : hoje ≤ fim) :
    reducaoExigivel53 hoje fim a j = (a && j) := by
  have : ¬ (fim < hoje) := by
    intro hh; have : fim.key < hoje.key := hh; have : hoje.key ≤ fim.key := h; omega
  simp [reducaoExigivel53, this]

/-! ## Art. 55.º: credit of the freguesias -/

/-- Source: Lei 73/2013 [corpo] art. 55 n.º 5 (vigor 2019-01-01). Short-term loans and credit lines may never exceed 20 % of the FFF. -/
def curtoPrazo55Ok (montante fff : Cents) : Bool := decide (montante * 100 ≤ fff * 20)

/-- Source: Lei 73/2013 [corpo] art. 55 n.º 2, n.º 3 (vigor 2019-01-01). Leasing: movable goods for at most five years; immovable
goods in annual contracts renewed up to ten years, with charges paid by own revenue. -/
def locacao55Ok (imovel : Bool) (anos : Nat) (encargosPorReceitasProprias : Bool) : Bool :=
  if imovel then decide (anos ≤ 10) && encargosPorReceitasProprias else decide (anos ≤ 5)

/-- Source: Lei 73/2013 [corpo] art. 55 n.º 1 (vigor 2019-01-01). Short-term loans are in euros and must be repaid by the end of the financial year. -/
def amortizacaoCurtoPrazoTempestiva (contratacao amortizacao : Date) : Bool :=
  decide (contratacao.y = amortizacao.y ∧ amortizacao ≤ ⟨contratacao.y, 12, 31⟩)

/-- Source: Lei 73/2013 [corpo] art. 55 n.º 8 (vigor 2019-01-01). The budgetary debts to third parties, not counting short-term loans and
credit lines, may not exceed 50 % of the revenue collected in the previous year. -/
def dividas55Ok (dividaTotal curtoPrazo receitaAnoAnterior : Cents) : Bool :=
  decide ((dividaTotal - curtoPrazo) * 100 ≤ receitaAnoAnterior * 50)

/-- Source: Lei 73/2013 [corpo] art. 55 n.º 9 (vigor 2019-01-01). After `n` years of reducing the debt by 10 % each year, the debt is
`d0 * 9^n / 10^n`; this compares `d0 * 9^n` with `limite * 10^n`, exactly. -/
def cumpreAposReducoes (n d0 limite : Nat) : Bool := decide (d0 * 9 ^ n ≤ limite * 10 ^ n)

theorem dividas55_9_estavel (n d0 limite : Nat) (h : cumpreAposReducoes n d0 limite = true) :
    cumpreAposReducoes (n + 1) d0 limite = true := by
  simp only [cumpreAposReducoes, decide_eq_true_eq] at h ⊢
  rw [Nat.pow_succ, Nat.pow_succ]
  calc d0 * (9 ^ n * 9) = (d0 * 9 ^ n) * 9 := by rw [Nat.mul_assoc]
    _ ≤ (limite * 10 ^ n) * 9 := Nat.mul_le_mul_right 9 h
    _ ≤ (limite * 10 ^ n) * 10 := Nat.mul_le_mul_left _ (by omega)
    _ = limite * (10 ^ n * 10) := by rw [Nat.mul_assoc]

/-! ## Arts. 59.º and 60.º: financial recovery plan -/

/-- The content that the plan must show. -/
structure Plano59 where
  periodoDeRecuperacao : Bool
  medidasDespesaCorrente : Bool
  medidasInvestimento : Bool
  medidasReceita : Bool
  calendarizacaoReducaoDivida : Bool
  impactoOrcamentalPorClassificacao : Bool

/-- Source: Lei 73/2013 [corpo] art. 59 n.º 1, n.º 2 (vigor 2019-01-01). The plan has all the required elements. -/
def planoCompleto (p : Plano59) : Bool :=
  p.periodoDeRecuperacao && p.medidasDespesaCorrente && p.medidasInvestimento && p.medidasReceita &&
    p.calendarizacaoReducaoDivida && p.impactoOrcamentalPorClassificacao

/-- Source: Lei 73/2013 [corpo] art. 59 n.º 4 (vigor 2019-01-01). The copy of the loan contract and of the plan reaches the DGAL within 15 days of the contract. -/
def remessaPlanoTempestiva (celebracao envio : Date) : Bool := decide (envio ≤ fimDias celebracao 15)

/-- Source: Lei 73/2013 [corpo] art. 59 n.º 5 (vigor 2019-01-01). During the loan the municipality follows the plan and does not
take a new recovery loan. -/
def obrigacoesDuranteEmprestimoCumpridas (cumprePlano novoEmprestimoSaneamento : Bool) : Bool :=
  cumprePlano && !novoEmprestimoSaneamento

/-- Source: Lei 73/2013 [corpo] art. 59 n.º 5 c) (vigor 2019-01-01). The six-monthly report is due within 30 days of the end of the half-year. -/
def limiteRelatorioSemestral (ano : Nat) (segundoSemestre : Bool) : Date :=
  if segundoSemestre then fimDias ⟨ano, 12, 31⟩ 30 else fimDias ⟨ano, 6, 30⟩ 30

/-- Source: Lei 73/2013 [corpo] art. 60 n.º 1 (vigor 1900-01-01). The copy of the assembly's decision recognising the default reaches the DGAL within 15 days. -/
def remessaIncumprimentoTempestiva (deliberacao envio : Date) : Bool := decide (envio ≤ fimDias deliberacao 15)

/-- Source: Lei 73/2013 [corpo] art. 60 n.º 2 (vigor 1900-01-01). The monthly retention is at most 20 % of the twelfth of the unearmarked current
transfers of the State Budget (rounded down at each step). -/
def retencaoMaxima60 (correntesNaoConsignadasAnuais : Int) : Int := duodecimo correntesNaoConsignadasAnuais * 20 / 100

/-- Source: Lei 73/2013 [corpo] art. 60 n.º 1, n.º 2 (vigor 1900-01-01). Retention requires that the default was recognised and the municipality heard. -/
def retencaoPermitida (incumprimentoReconhecido municipioOuvido : Bool) : Bool := incumprimentoReconhecido && municipioOuvido

theorem retencao60_le_duodecimo (x : Int) (h : 0 ≤ x) : retencaoMaxima60 x ≤ duodecimo x := by
  unfold retencaoMaxima60 duodecimo; omega

/-! ## Art. 67.º: use of the amounts withheld -/

/-- A municipal debt that may be paid with the retained amounts. -/
structure Divida67 where
  fornecedor : Bool
  vencimento : Date
  emprestimoMedioLongoPrazo : Bool
  montante : Cents

/-- The debt is overdue at `ref`. -/
def vencida67 (ref : Date) (d : Divida67) : Bool := decide (d.vencimento.toDays < ref.toDays)

/-- Source: Lei 73/2013 [corpo] art. 67 n.º 1 (vigor 1900-01-01). The class (0, 1, 2 for alíneas a), b), c)) of a debt at `ref`: a supplier debt overdue
for more than 90 days; other overdue debts; amortisation of medium and long term loans. -/
def classe67 (ref : Date) (d : Divida67) : Option Nat :=
  if d.fornecedor && vencida67 ref d && decide (90 < ref.toDays - d.vencimento.toDays) then some 0
  else if vencida67 ref d then some 1
  else if d.emprestimoMedioLongoPrazo then some 2
  else none

/-- Source: Lei 73/2013 [corpo] art. 67 n.º 1, n.º 4 (vigor 1900-01-01). `a` is paid before `b`: by class, and within a class chronologically. -/
def precede67 (ref : Date) (a b : Divida67) : Bool :=
  match classe67 ref a, classe67 ref b with
  | some ca, some cb => decide (ca < cb) || (decide (ca = cb) && decide (a.vencimento.toDays ≤ b.vencimento.toDays))
  | some _, none => true
  | _, _ => false

/-- Source: Lei 73/2013 [corpo] art. 67 n.º 3 (vigor 1900-01-01). Payment of the (already ordered) debts up to the amount withheld. -/
def pagar67 : Int → List Int → List Int
  | _, [] => []
  | restante, x :: xs => min x restante :: pagar67 (restante - min x restante) xs

theorem pagar_soma_le (xs : List Int) (r : Int) (hr : 0 ≤ r) (hx : ∀ x ∈ xs, 0 ≤ x) : (pagar67 r xs).sum ≤ r := by
  induction xs generalizing r with
  | nil => simp [pagar67, hr]
  | cons x xs ih =>
    have hx0 : 0 ≤ x := hx x (by simp)
    have := ih (r - min x r) (by omega) (fun y hy => hx y (by simp [hy]))
    simp only [pagar67, List.sum_cons]
    omega

/-- Source: Lei 73/2013 [corpo] art. 67 n.º 2 (vigor 1900-01-01). The municipality asks the DGAL within the 30 days after the end of the quarter. -/
def pedidoTempestivo67 (fimTrimestre pedido : Date) : Bool := decide (fimTrimestre < pedido ∧ pedido ≤ fimDias fimTrimestre 30)

/-- Source: Lei 73/2013 [corpo] art. 67 n.º 6 (vigor 1900-01-01). A municipality without debts payable under n.º 1 gets the amounts back
within the two following years. -/
def devolucaoTempestiva67 (retencao devolucao : Date) : Bool := decide (devolucao ≤ ⟨retencao.y + 2, retencao.m, retencao.d⟩)

/-- Among two overdue supplier debts, the class order of n.º 1 never contradicts the chronological order of n.º 4. -/
theorem fornecedor_ordem_coerente (ref : Date) (a b : Divida67) (ha : a.fornecedor = true) (hb : b.fornecedor = true)
    (hva : vencida67 ref a = true) (hvb : vencida67 ref b = true)
    (hc : ∃ ca cb, classe67 ref a = some ca ∧ classe67 ref b = some cb ∧ ca < cb) :
    a.vencimento.toDays < b.vencimento.toDays := by
  obtain ⟨ca, cb, hca, hcb, hlt⟩ := hc
  unfold classe67 at hca hcb
  simp only [ha, hb, hva, hvb, Bool.true_and] at hca hcb
  unfold vencida67 at hva hvb
  simp only [decide_eq_true_eq] at hva hvb
  split at hca <;> split at hcb <;> simp_all <;> omega

/-! ## Art. 69.º: intermunicipal entities -/

/-- The two kinds of intermunicipal entity. -/
inductive Intermunicipal | areaMetropolitana | comunidadeIntermunicipal
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 69 n.º 1 (vigor 2019-01-01). 1 % of the FEF of the municipalities of a metropolitan area, 0,5 % for a
intermunicipal community, in units of 10⁻⁵ cent. -/
def transferenciaEI (k : Intermunicipal) (fefMunicipios : Cents) : Int :=
  match k with
  | .areaMetropolitana => scaled fefMunicipios 1000
  | .comunidadeIntermunicipal => scaled fefMunicipios 500

/-- Source: Lei 73/2013 [corpo] art. 69 n.º 6 (vigor 2019-01-01). The ceiling: growth of at most 10 % over the previous year's transfer. -/
def teto69_6 (anterior : Cents) : Int := anterior * 110000

/-- Source: Lei 73/2013 [corpo] art. 69 n.º 6 (vigor 2019-01-01). The amount transferred, with the 10 % cap applied to the amount of n.º 1. -/
def transferenciaEIFinal (k : Intermunicipal) (fefMunicipios anterior : Cents) : Int :=
  min (transferenciaEI k fefMunicipios) (teto69_6 anterior)

theorem transferenciaEIFinal_le_teto (k : Intermunicipal) (f a : Int) : transferenciaEIFinal k f a ≤ teto69_6 a := by
  unfold transferenciaEIFinal; omega

theorem piso_le_teto_iff (anterior v : Int) (h : 0 < anterior) :
    garantia5 anterior v ≤ teto69_6 anterior ↔ v ≤ 10000 := by
  unfold garantia5 teto69_6
  constructor
  · intro hh
    by_cases hc : v ≤ 10000
    · exact hc
    · have : anterior * 110000 < anterior * (100000 + v) := Int.mul_lt_mul_of_pos_left (by omega) h
      omega
  · intro hv
    exact Int.mul_le_mul_of_nonneg_left (by omega) (by omega)

/-- The guarantee can be above the cap. Not a conflict: 69.º n.º 6 makes the cap prevail. -/
theorem piso5_5_vs_teto69_6 : ∃ anterior v, 0 < anterior ∧ teto69_6 anterior < garantia5 anterior v :=
  ⟨100, 20000, by decide, by decide⟩

/-! ## Art. 75.º: consolidation of accounts -/

/-- The kinds of entity of n.º 4. -/
inductive Natureza75 | servicoMunicipalizado | empresarial | outra
  deriving DecidableEq, Repr

/-- Facts about an entity that may be controlled. -/
structure Controlada where
  natureza : Natureza75
  detencaoTotalOuMaioritaria : Bool
  classificadaEmpresaLocal : Bool
  poder : Bool
  resultado : Bool
  indicadorPresuncao : Bool
  setorEmpresarialLocalOuServicoIntermunicipalizado : Bool

/-- Source: Lei 73/2013 [corpo] art. 75 n.º 4, n.º 5 (vigor 1900-01-01). Control exists, or is presumed, by kind: total or majority holding in
municipalised services; classification as a local company for business entities; for others a case-by-case power or result test;
and in every case when one of the indicators of n.º 5 is present. -/
def temControlo (e : Controlada) : Bool :=
  (match e.natureza with
    | .servicoMunicipalizado => e.detencaoTotalOuMaioritaria
    | .empresarial => e.classificadaEmpresaLocal
    | .outra => e.poder || e.resultado) || e.indicadorPresuncao

/-- Source: Lei 73/2013 [corpo] art. 75 n.º 3, n.º 6 (vigor 1900-01-01). How an entity enters the consolidation: fully when it belongs to the
group (controlled), proportionally to the holding when it is a local company of the local business sector or an inter-municipalised
service even without control, not at all otherwise. -/
inductive Metodo75 | integral | proporcional | naoConsolida
  deriving DecidableEq, Repr

def metodoConsolidacao (e : Controlada) : Metodo75 :=
  if temControlo e then .integral
  else if e.setorEmpresarialLocalOuServicoIntermunicipalizado then .proporcional
  else .naoConsolida

/-- Source: Lei 73/2013 [corpo] art. 75 n.º 7 (vigor 1900-01-01). The consolidated accounts form a whole: management report, consolidated balance
sheet, statement of results by nature, cash-flow statement of budgetary operations and the notes. -/
def documentosConsolidacaoCompletos (relatorio balanco resultadosNatureza fluxosCaixa anexo : Bool) : Bool :=
  relatorio && balanco && resultadosNatureza && fluxosCaixa && anexo

end Law.Acts.Lei_73_2013.P001
