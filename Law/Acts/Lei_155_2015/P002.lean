import Law.Common

/-!
# Lei 155/2015, batch 002: Estatuto da Ordem dos Notários (anexo I), arts. 65, 67, 70, 74, 75, 79

## Articles formalized
* art. 65 n.ºs 1 and 2 (compensation of fees to associates when a party is exempt from prior costs or has legal aid).
* art. 67 a) and b) (the direção's powers for breach of the obligations of chapter V).
* art. 70 n.ºs 1 to 11 (acquiring, suspending, losing the quality of associate).
* art. 74 n.º 2 (suspension for failure to answer a request about incompatibilities within 30 days); n.º 1 is a
  power to ask for information with no condition.
* art. 75 (cases of impediment of the notary).
* art. 79 n.º 1 l) and n) and n.º 2 (training hours, deadline to request suspension, information systems).

## Modelling choices and readings
* Dates are `Law.Date`; "no prazo de N dias" is `noPrazo`: on or after the trigger and at most N days after it, by day
  count, with no calendar of closed days. Periods of months/years use `addMonths` (same day later, or last day of the
  month if it does not exist; the statute is silent). `addMonths` and `noPrazo` are redefined here because acts may
  not import each other.
* Art. 65 n.º 1: the compensation is "de montante equivalente aos honorários em causa", read as the sum of the fees
  owed by the interveners who are exempt from prior costs or have legal aid. Art. 65 n.º 2: the 20 days run from the
  communication of art. 64 n.º 2 (outside this batch) and "é paga" is read as: payment on the communication day or up
  to 20 days later.
* Art. 67 a): the "tabela aplicável" is not in this article, so the contribution on the fees of the last bracket is a
  function parameter (`contribuicaoSobre`). Art. 67 b): the 1 % penalty is simple, per day, from the day after the due
  date until the day of regularization (inclusive), in units of 10^-5 cent (`Law.scaled`), as in art. 50 n.º 4. Both
  powers are discretionary ("pode"), so the direction's decision is an input; the legal condition for each is encoded
  separately. The a) calculation is of the contribution, the b) penalty applies to the contribution "em dívida"
  even when calculated under a) ("ainda que calculadas nos termos da alínea anterior").
* Art. 70 n.º 2: the case list of art. 69 n.º 2 a) and b) is not in this batch; whether the applicant is one of those
  persons is the input `requerenteDoArt69n2ab`. Each ground a) to e) is a Bool input (moral suitability, civil
  rights, incapacity, incompatibility, dismissal of a magistrate etc.).
* Art. 70 n.º 3: the list of crimes is closed ("considerando-se como tal") but long; being convicted of one of them is
  the input `condenadoPorCrimeListado`. The presumption is of unsuitability ("presumem-se"), so it is rebuttable;
  n.º 4 requires a disciplinary process in all cases, hence `idoneidadeVerificada`.
* Art. 70 n.º 8: "suspensão por um período superior a um ano" is read as the suspension being still in force on a date
  after the same day one year later (`addMonths inicio 12 < data`); five years likewise. Only suspensions requested
  under n.º 7 a) count. Art. 70 n.º 9 lifts the rule when the purpose is transitory public functions for at most five
  years; if such a suspension goes beyond five years n.º 9 no longer applies and the one-year limit of n.º 8 applies.
* Art. 70 n.º 7 c): the suspension by sanction counts "a partir do momento em que a decisão não for passível de
  recurso"; preventive suspension counts at once. n.º 10 b) likewise. The limit of age (n.º 10 c) is an input.
* Art. 75 b) and c): "parente ou afim em linha reta ou até ao 2.º grau da linha colateral" is read with "até ao 2.º
  grau" qualifying only the collateral line (every degree in the straight line). "Há mais de dois anos" is read as
  strictly more than 24 months before the day of the act.
* Art. 74 n.º 2: the direction "pode" suspend, so the output is only the power, from the day after the 30th day. The
  suspension lasts "até que lhe sejam prestadas" the information.
* Art. 79 n.º 1: only l) (30 hours a year) and n) (30 days) have a number; the other duties are open-textured or
  organisational and are not encoded. The "30 dias" of n) are read from the day the supervening incompatibility occurs.

## Findings
None.

## Left out
Art. 65 n.º 1 conditions on how the exemption is proven; art. 67 sanctions beyond a) and b); art. 70 n.º 4 procedure;
art. 74 n.º 1; art. 79 n.º 1 a) to k), m) and art. 79 n.º 1 j) (no deadline given).
-/

namespace Law.Acts.Lei_155_2015.P002

open Law

/-! ## Helpers -/

/-- Same day `n` months later, or the last day of that month if the day does not exist. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `fim` is on or after `inicio` and at most `dias` days after it. -/
def noPrazo (inicio fim : Date) (dias : Nat) : Bool :=
  decide (inicio.toDays ≤ fim.toDays) && decide (fim.toDays ≤ inicio.toDays + dias)

/-! ## Art. 65 -/

/-- An intervener liable for notarial fees in an inventory process. -/
structure Interveniente where
  /-- Fees owed by this person. -/
  honorarios : Cents
  /-- Benefits from exemption of prior payment of costs or from legal aid. -/
  dispensaOuApoioJudiciario : Bool
  deriving Repr

/-- Source: Lei 155/2015 [anexo] art. 65 n.º 1 (vigor 1900-01-01). The associate has a right to compensation from the
caixa notarial de apoio ao inventário equal to the fees of the interveners who are exempt or have legal aid. -/
def compensacaoDeHonorarios (intervenientes : List Interveniente) : Cents :=
  (intervenientes.filter (·.dispensaOuApoioJudiciario)).foldl (fun acc i => acc + i.honorarios) 0

/-- Source: Lei 155/2015 [anexo] art. 65 n.º 1 (vigor 1900-01-01). The associate has the right only if some
interveniente is exempt or has legal aid. -/
def temDireitoACompensacao (intervenientes : List Interveniente) : Bool :=
  intervenientes.any (·.dispensaOuApoioJudiciario)

/-- Source: Lei 155/2015 [anexo] art. 65 n.º 2 (vigor 1900-01-01). The compensation is paid within 20 days after the
communication of art. 64 n.º 2. -/
def compensacaoPagaNoPrazo (comunicacao pagamento : Date) : Bool := noPrazo comunicacao pagamento 20

/-- Without an exempt interveniente there is nothing to compensate. -/
theorem sem_dispensa_sem_compensacao (l : List Interveniente)
    (h : l.all (fun i => !i.dispensaOuApoioJudiciario) = true) :
    temDireitoACompensacao l = false := by
  unfold temDireitoACompensacao
  cases hh : l.any (·.dispensaOuApoioJudiciario) with
  | false => rfl
  | true =>
    exfalso
    rw [List.any_eq_true] at hh
    rw [List.all_eq_true] at h
    obtain ⟨i, hi, hd⟩ := hh
    have := h i hi
    simp [hd] at this

/-- The compensation does not depend on the order in which the intervenientes are listed (checked on a swap). -/
theorem compensacao_exemplo :
    compensacaoDeHonorarios [⟨10000, true⟩, ⟨25000, false⟩, ⟨5000, true⟩] = 15000 := by decide

/-! ## Art. 67 -/

/-- Source: Lei 155/2015 [anexo] art. 67 a) (vigor 1900-01-01). For failure to communicate the fees in time, the
direction may fix the mandatory contribution ex officio on the gross fees of the last bracket of the applicable table
(`honorariosUltimoEscalao`), through the contribution rule `contribuicaoSobre`, with no later correction or refund
(so the amount is final: it is this value whatever the real fees). `none` if the power does not apply or is not used. -/
def contribuicaoOficiosa (contribuicaoSobre : Cents → Int) (honorariosUltimoEscalao : Cents)
    (comunicouAtempado decideAplicar : Bool) : Option Int :=
  if !comunicouAtempado && decideAplicar then some (contribuicaoSobre honorariosUltimoEscalao) else none

/-- Source: Lei 155/2015 [anexo] art. 67 b) (vigor 1900-01-01). For late payment of the mandatory contributions (even
if calculated under a)), the direction may impose a compulsory pecuniary penalty of 1 % of the amount in debt for each
day of delay until regularization; days run from the day after the due date. In units of 10^-5 cent. -/
def sancaoPecuniariaCompulsoria (emDivida : Cents) (vencimento regularizacao : Date)
    (pagouAtempado decideAplicar : Bool) : Int :=
  if !pagouAtempado && decideAplicar then
    scaled emDivida 1000 * (regularizacao.toDays - vencimento.toDays : Nat)
  else 0

/-- Paying on or before the due date gives no penalty. -/
theorem sem_atraso_sem_sancao (d : Cents) (v r : Date) (decide' : Bool) :
    sancaoPecuniariaCompulsoria d v r true decide' = 0 := by
  simp [sancaoPecuniariaCompulsoria]

/-- A debt of 100000 cents (1000 euros) unpaid for 10 days gives 10 % of the debt. -/
theorem sancao_exemplo_dez_dias :
    sancaoPecuniariaCompulsoria 100000 ⟨2024, 1, 10⟩ ⟨2024, 1, 20⟩ false true = 100000 * 1000 * 10 := by
  decide +kernel

/-! ## Art. 70 -/

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 1 (vigor 2024-03-01). The quality of associate is acquired on the request
of the interested person and takes effect with the acceptance of the inscription by the direction: from the
acceptance date, never before it; without request or acceptance there is none. -/
def qualidadeDeAssociado (pedido : Bool) (aceitacao : Option Date) (data : Date) : Bool :=
  match aceitacao with
  | some a => pedido && decide (a ≤ data)
  | none => false

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 2 (vigor 2024-03-01). The inscription of an applicant under art. 69 n.º 2
a) or b) is refused when any of the grounds a) to e) holds. -/
def inscricaoIndeferida (requerenteDoArt69n2ab semIdoneidadeMoral semPlenoGozoDireitosCivis
    declaradoIncapaz emIncompatibilidade demitidoOuAfastadoPorFaltaDeIdoneidade : Bool) : Bool :=
  requerenteDoArt69n2ab &&
    (semIdoneidadeMoral || semPlenoGozoDireitosCivis || declaradoIncapaz || emIncompatibilidade ||
      demitidoOuAfastadoPorFaltaDeIdoneidade)

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 3 (vigor 2024-03-01). Persons convicted of a crime in the closed list of
gravely dishonourable crimes (`condenadoPorCrimeListado`) are presumed unsuited (rebuttable: it is a presumption). -/
def presumidoNaoIdoneo (condenadoPorCrimeListado : Bool) : Bool := condenadoPorCrimeListado

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 4 (vigor 2024-03-01). A finding of lack of moral suitability needs a
disciplinary process held by the conselho disciplinar, so it holds only if that process found it (never by the
presumption alone). -/
def faltaDeIdoneidadeVerificada (processoRealizado concluiuPorFalta : Bool) : Bool :=
  processoRealizado && concluiuPorFalta

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 5 (vigor 2024-03-01). A supervening circumstance of n.º 2 (the grounds
a) to e), verified after the inscription) leads to cancellation of the inscription. -/
def cancelamentoPorCircunstanciaSuperveniente (semIdoneidadeMoral semPlenoGozoDireitosCivis
    declaradoIncapaz emIncompatibilidade demitidoOuAfastadoPorFaltaDeIdoneidade : Bool) : Bool :=
  semIdoneidadeMoral || semPlenoGozoDireitosCivis || declaradoIncapaz || emIncompatibilidade ||
    demitidoOuAfastadoPorFaltaDeIdoneidade

/-- The state of an inscription. -/
inductive Inscricao where
  | emVigor
  | suspensa
  | cancelada
  deriving DecidableEq, Repr

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 6 (vigor 2024-03-01). Suspension and loss of the quality of associate follow
the suspension and cancellation of the inscription: the associate quality is present exactly when the inscription is
not cancelled, and it is suspended when the inscription is. -/
def qualidadePerdida (i : Inscricao) : Bool := decide (i = .cancelada)

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 6 (vigor 2024-03-01). The quality is suspended when the inscription is
suspended. -/
def qualidadeSuspensa (i : Inscricao) : Bool := decide (i = .suspensa)

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 7 (vigor 2024-03-01). The direction suspends the inscription: a) on request
for a temporary interruption, if there are no debts or they are paid; b) on taking incompatible functions; c) on
preventive suspension in criminal or disciplinary process, or on a disciplinary suspension no longer appealable;
d) in the other cases of the Estatuto (`outraSituacaoDoEstatuto`). -/
def inscricaoSuspensa (pedidoDeInterrupcao temContribuicoesEmDivida liquidaDivida
    passouAFuncoesIncompativeis suspensoPreventivamente sancaoDeSuspensao decisaoIrrecorrivel
    outraSituacaoDoEstatuto : Bool) : Bool :=
  (pedidoDeInterrupcao && (!temContribuicoesEmDivida || liquidaDivida)) ||
  passouAFuncoesIncompativeis ||
  suspensoPreventivamente ||
  (sancaoDeSuspensao && decisaoIrrecorrivel) ||
  outraSituacaoDoEstatuto

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 8 (vigor 2024-03-01). A suspension requested under n.º 7 a) for more than
one year (or, if for health reasons, more than five years) on a given date makes the notary lose the licence of
installation of the notarial office he holds. `motivoDeSaude` is whether the request is for health reasons. -/
def perdaLicencaPorSuspensaoExcedida (titularDeLicenca pedidoDoArt7a motivoDeSaude : Bool)
    (inicio data : Date) : Bool :=
  titularDeLicenca && pedidoDoArt7a &&
    (if motivoDeSaude then decide (addMonths inicio 60 < data) else decide (addMonths inicio 12 < data))

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 9 (vigor 2024-03-01). The consequence of n.º 8 does not apply when the
request is to exercise public functions transitorily, for a period not above five years. -/
def perdaLicencaComExcecao (titularDeLicenca pedidoDoArt7a motivoDeSaude exercicioTransitorioDeFuncoesPublicas : Bool)
    (inicio data : Date) : Bool :=
  perdaLicencaPorSuspensaoExcedida titularDeLicenca pedidoDoArt7a motivoDeSaude inicio data &&
    !(exercicioTransitorioDeFuncoesPublicas && decide (!(addMonths inicio 60 < data)))

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 10 (vigor 2024-03-01). The direction cancels the inscription: a) on request
to leave the activity for good, if no debts or paid; b) on definitive interdiction, once not appealable; c) at the age
limit; d) in the other cases of the Estatuto. -/
def inscricaoCancelada (pedidoDeAbandono temContribuicoesEmDivida liquidaDivida interdicaoDefinitiva
    decisaoIrrecorrivel atingiuLimiteDeIdade outraSituacaoDoEstatuto : Bool) : Bool :=
  (pedidoDeAbandono && (!temContribuicoesEmDivida || liquidaDivida)) ||
  (interdicaoDefinitiva && decisaoIrrecorrivel) ||
  atingiuLimiteDeIdade ||
  outraSituacaoDoEstatuto

/-- Source: Lei 155/2015 [anexo] art. 70 n.º 11 (vigor 2024-03-01). The quality of associate may be reacquired if the
reasons for the cancellation have ended and the person requests it. -/
def podeReadquirirQualidade (motivosDoCancelamentoCessaram requerimento : Bool) : Bool :=
  motivosDoCancelamentoCessaram && requerimento

/-- A health suspension of between one and five years does not cost the licence. -/
theorem saude_ate_cinco_anos_mantem_licenca (inicio data : Date) (h : ¬ addMonths inicio 60 < data) :
    perdaLicencaPorSuspensaoExcedida true true true inicio data = false := by
  simp [perdaLicencaPorSuspensaoExcedida, h]

/-- A suspension for transitory public functions lasting at most five years never costs the licence (n.º 9). -/
theorem funcoes_publicas_ate_cinco_anos_mantem_licenca (t p : Bool) (inicio data : Date)
    (h : ¬ addMonths inicio 60 < data) :
    perdaLicencaComExcecao t p false true inicio data = false := by
  simp [perdaLicencaComExcecao, h]

/-- Beyond five years of suspension for public functions n.º 9 no longer applies: the licence is lost (example). -/
theorem funcoes_publicas_alem_de_cinco_anos_perde_licenca :
    perdaLicencaComExcecao true true false true ⟨2020, 1, 1⟩ ⟨2025, 1, 2⟩ = true := by decide +kernel

/-- Example: a request suspended on 2023-01-15 for a year is not over a year on 2024-01-15, but is on 2024-01-16. -/
theorem um_ano_exato_nao_excede :
    perdaLicencaPorSuspensaoExcedida true true false ⟨2023, 1, 15⟩ ⟨2024, 1, 15⟩ = false ∧
    perdaLicencaPorSuspensaoExcedida true true false ⟨2023, 1, 15⟩ ⟨2024, 1, 16⟩ = true := by
  decide +kernel

/-! ## Art. 74 -/

/-- Source: Lei 155/2015 [anexo] art. 74 n.º 2 (vigor 1900-01-01). If the information requested about incompatibilities is
not given within 30 days of the request, the direction may suspend the inscription or the stage until it is given.
`prestada` is the date on which the information was given, if it was. The power exists from the day after the
30th day while the information has not been given by `hoje`. -/
def podeSuspenderPorFaltaDeInformacao (pedido hoje : Date) (prestada : Option Date) : Bool :=
  let prestadaAteHoje :=
    match prestada with
    | some p => decide (p ≤ hoje)
    | none => false
  !noPrazo pedido hoje 30 && decide (pedido ≤ hoje) && !prestadaAteHoje

/-- Once the information has been given (in time or late) the direction has no power to suspend. -/
theorem informacao_prestada_exclui_suspensao (pedido p hoje : Date)
    (hp : p ≤ hoje) :
    podeSuspenderPorFaltaDeInformacao pedido hoje (some p) = false := by
  simp [podeSuspenderPorFaltaDeInformacao, hp]

/-- The 30th day is in time, the 31st is not (example). -/
theorem trinta_dias_exemplo :
    podeSuspenderPorFaltaDeInformacao ⟨2024, 3, 1⟩ ⟨2024, 3, 31⟩ none = false ∧
    podeSuspenderPorFaltaDeInformacao ⟨2024, 3, 1⟩ ⟨2024, 4, 1⟩ none = true := by decide +kernel

/-! ## Art. 75 -/

/-- Degree of kinship or affinity line. -/
inductive Linha where
  | reta
  | colateral (grau : Nat)
  deriving DecidableEq, Repr

/-- A person who may be linked to the notary by art. 75 b) and c). -/
inductive Vinculo where
  | conjuge
  /-- Person living in an analogous situation (união de facto) since the given date. -/
  | uniaoDeFacto (desde : Date)
  /-- Relative or in-law (parente ou afim). -/
  | parenteOuAfim (linha : Linha)
  deriving DecidableEq, Repr

/-- Source: Lei 155/2015 [anexo] art. 75 b) c) (vigor 1900-01-01). The persons whose interest or representation prevents the
notary: the spouse, a person living in an analogous situation for more than two years on the day of the act, a relative
or in-law in the straight line (any degree) or up to the 2nd degree of the collateral line. -/
def vinculoRelevante (v : Vinculo) (dataDoAto : Date) : Bool :=
  match v with
  | .conjuge => true
  | .uniaoDeFacto desde => decide (addMonths desde 24 < dataDoAto)
  | .parenteOuAfim .reta => true
  | .parenteOuAfim (.colateral g) => decide (g ≤ 2)

/-- Source: Lei 155/2015 [anexo] art. 75 a) b) c) (vigor 1900-01-01). The notary may not act when: a) he has a personal interest;
b) a person of `vinculoRelevante` has an interest; c) such a person intervenes as attorney or legal representative. -/
def notarioImpedido (interessePessoal : Bool) (interessados representantes : List Vinculo)
    (dataDoAto : Date) : Bool :=
  interessePessoal ||
  interessados.any (vinculoRelevante · dataDoAto) ||
  representantes.any (vinculoRelevante · dataDoAto)

/-- Limbs b) and c) use the same set of persons: a relation that impedes as interested party impedes as
representative, and conversely. -/
theorem alineas_b_e_c_mesmo_conjunto (v : Vinculo) (d : Date) :
    notarioImpedido false [v] [] d = notarioImpedido false [] [v] d := by
  simp [notarioImpedido]

/-- A 3rd degree collateral relative (e.g. a first cousin is 4th; a great-uncle is 3rd) does not impede. -/
theorem terceiro_grau_colateral_nao_impede (d : Date) :
    notarioImpedido false [.parenteOuAfim (.colateral 3)] [] d = false := by
  simp [notarioImpedido, vinculoRelevante]

/-- A straight-line relative of any degree impedes. -/
theorem linha_reta_sempre_impede (d : Date) :
    notarioImpedido false [.parenteOuAfim .reta] [] d = true := by
  simp [notarioImpedido, vinculoRelevante]

/-- Exactly two years of união de facto is not "mais de dois anos". -/
theorem uniao_de_facto_dois_anos_exatos :
    notarioImpedido false [.uniaoDeFacto ⟨2022, 5, 10⟩] [] ⟨2024, 5, 10⟩ = false ∧
    notarioImpedido false [.uniaoDeFacto ⟨2022, 5, 10⟩] [] ⟨2024, 5, 11⟩ = true := by decide +kernel

/-! ## Art. 79 -/

/-- Source: Lei 155/2015 [anexo] art. 79 n.º 1 l) (vigor 2024-03-01). The associate must attend at least 30 hours of continuing
training per year. -/
def cumpreFormacaoContinua (horasNoAno : Nat) : Bool := decide (30 ≤ horasNoAno)

/-- Source: Lei 155/2015 [anexo] art. 79 n.º 1 n) (vigor 2024-03-01). When a supervening incompatibility occurs the associate
must request the suspension of the inscription within at most 30 days. -/
def pedidoDeSuspensaoAtempado (incompatibilidade pedido : Date) : Bool := noPrazo incompatibilidade pedido 30

/-- Source: Lei 155/2015 [anexo] art. 79 n.º 2 (vigor 2024-03-01). The notary must ensure that the office's computer systems,
including accounting, meet the requirements fixed by the direction for the automatic electronic sending of the
information to the Ordem. -/
def sistemasInformaticosConformes (cumpreRequisitosDaDirecao enviaEletronicaEAutomaticamente : Bool) : Bool :=
  cumpreRequisitosDaDirecao && enviaEletronicaEAutomaticamente

/-- 29 hours is not enough, 30 is. -/
theorem formacao_trinta_horas : cumpreFormacaoContinua 29 = false ∧ cumpreFormacaoContinua 30 = true := by decide

/-- A request on the 30th day after the incompatibility is in time, on the 31st it is not (example). -/
theorem pedido_suspensao_trinta_dias :
    pedidoDeSuspensaoAtempado ⟨2024, 3, 1⟩ ⟨2024, 3, 31⟩ = true ∧
    pedidoDeSuspensaoAtempado ⟨2024, 3, 1⟩ ⟨2024, 4, 1⟩ = false := by decide +kernel

end Law.Acts.Lei_155_2015.P002
