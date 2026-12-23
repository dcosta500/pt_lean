import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 23/2007 (entry, stay, exit and removal of foreigners) — batch 003

## Formalized
Arts. 117 (long-term resident: request, decision, tacit approval), 121-D, 121-F, 121-G, 121-M, 121-N, 121-O (EU Blue
Card: procedure, cancellation and renewal, labour market, long-term mobility, refusal, costs), 122 (residence without
visa), 124 (minors born in the country), 124-D (intra-corporate transfer: procedure), 130 (EU long-term residence
title), 147 (border conduction), 154 and 155 (trial and its adjournment), 161 (disobedience), 166 (appeal), 169 and 171
(recognition and execution of removal decisions of other States), 174, 176, 177 (airport transit), 193 to 195 (coimas).

## Modelling choices
* Counting of periods. Only arts. 14 and 16 say «dias úteis», and the law has no rule of its own.
  The same rule is used in the four modules of the law:
  - Steps of a procedure (decisions, opinions, documents asked for, the appeal of art. 166): working
    days, `cpaEnd C false`. CPA (DL 4/2015) art. 2 n.º 5 («aplicam-se subsidiariamente aos
    procedimentos administrativos especiais») and art. 87 b), c) and f). Periods in months end on
    the corresponding day (CC art. 279 c)), and only that end moves: `roll C.opn`.
  - Trial for judicial expulsion (arts. 154 and 155): continuous days, also in court holidays, and
    the end moves to a day the court is open, `cpcEnd C true` (art. 156; CPP arts. 103 n.º 2 d) and
    104; CPC art. 138 n.ºs 1 and 2).
  - Duties of the person outside a procedure: continuous days, and an end on a Sunday or a holiday
    moves, `ccEnd` (CC arts. 279 b), c), e) and 296). Weak point: an end on a Saturday does not
    move, although the service is closed.
  - Durations (visas, stays, absences, reflection, entry bans) and limits on liberty: continuous
    days, and the end never moves. They are not periods for an act, and moving the end of a limit
    on liberty would lengthen the restriction.
  - Minimum notices: counted back in continuous days, and the limit does not move.
  - Periods between States or for the legislature, and fixed dates: as written. The other reading
    counts all of them in continuous days, because arts. 14 and 16 say «dias úteis» and the other
    articles do not. Here, steps of a procedure: arts. 117 n.ºs 4, 5 and 7, 121-D, 121-G n.º 2,
    121-M n.ºs 4 to 6, 121-N n.ºs 2 and 3, 124-D n.ºs 5 and 6, 130 n.º 6 and 166. Duties outside
    one: arts. 117 n.º 1, 121-M n.º 2, 124 n.º 2 and 124-D n.º 10. Notices: arts. 124-D n.º 3 and
    174 n.º 2. Limits on liberty: the 48 hours of arts. 161 n.º 2 and 171 n.º 5. Between States:
    arts. 121-O n.º 5, 174 n.º 6, 176 n.º 2 and 177 n.º 4. The month of art. 121-M n.º 3 and the
    ban of art. 147 n.º 2 are durations. Of the duties counted in days, one does not use `ccEnd`:
    for art. 124-D n.º 10, `alteracao124DComunicada` counts the 15 days one by one, because
    `ccEnd` would read them as two weeks. The duties counted in months (arts. 117 n.º 1 and 124
    n.º 2) use `fimMesesDever`. The extra time of CPA art. 88 (dilação) for a person notified
    abroad (arts. 121-D n.º 4, 124-D n.º 5 and 166) is not modelled.
* "Decorrido" (elapsed) a period is read as: strictly after its last day.
* A minor has not completed 18 years (CC 122).
* Facts the statute leaves to judgment or to another act (family link, fundamented suspicion, "razão atendível",
  conditions of the Blue Card, the notion of serious punishable acts) are `Bool` inputs.
* Where the text does not say what starts a period, the reading is stated at the definition (arts.
  130 n.º 6 and 166). For the ban of art. 147 n.º 2, art. 33-A n.ºs 1 and 2 says it: the departure.
* The coimas of arts. 193 to 195 are frames in cents.

## Readings
* Art. 117 n.º 5: the extension needs either missing documents or exceptional complexity, and the applicant must be
  informed ("devendo o requerente ser informado"); without the information the period stays at three months.
* Art. 121-D n.ºs 4 and 5: whether the days of suspension count towards the 60 days is not said;
  both readings are given (`decisaoEmPrazo121D`).
* Art. 121-F n.º 2 c): the sentences "isolada ou cumulativamente" are added up; exactly one year
  does not exceed it. To add months and days, a month is taken as 30 days and a year as 12 such
  months.
* Art. 155 n.º 1 c): "de que o Ministério Público ou a pessoa ... não prescindam" is read as: at least one of them does
  not waive the witness.
* Art. 169 n.º 2 a): "infracção passível de pena de prisão não inferior a 1 ano" is read on the maximum abstract
  penalty (what the offence is "passível" of).
* Arts. 161 n.º 2 and 171 n.º 5: the 48 hours run from the detention and are exhausted at hour 48.

## Findings
* 121-O n.º 5 (`art121O_n5_remissao`): the duty of the other State «de permitir a reentrada prevista
  no número anterior» is not in the number before, n.º 4, which only says who bears the expenses («a
  responsabilidade pelas despesas referidas no número anterior é exclusiva do empregador»), nor in
  any other number of the article. It is in art. 121-N n.º 5 («autoriza a sua reentrada e dos seus
  familiares»), and the reference should be to it. This depends on reading «prevista» as laid down.
  In the other reading it is enough that n.º 4, through n.º 3, presupposes the return («despesas
  associadas ao regresso e à readmissão»), and the reference is only loose.

## Other results
* `um_mes_antes_de_30_dias_uteis`: art. 121-M n.º 3 lets the applicant work "decorrido um mês", and
  n.º 5 gives the AIMA 30 days for the decision. As these are working days, the right to work comes
  before the end of the period of the decision. The theorem has the hypothesis that the month has at
  most 31 days, as it does for every valid date.
* `renovacao_decidida_depois_da_validade`: a renewal requested 30 days before the permit expires
  (art. 124-D n.º 3) may be decided in time after it has expired. The receipt of the request covers
  that time: it «produz os mesmos efeitos do título de residência durante um prazo de 60 dias,
  renovável» (art. 78 n.º 7, to which art. 124-D n.º 3 refers).
* `cliff_na_maioridade`: art. 122 n.º 1 b) is for minors; a person born in Portugal who came back at 12, studies and is
  child of a holder is covered at 17 and, under c) and d), not at 18 (reading of b) as not needing an unbroken stay).
* `prazo117_cabe_no_silencio`: the three-month decision period of art. 117
  n.º 4 and its extension never go beyond the six months after which the silence is a grant.
* `julgamento_adiado_no_maximo`: with arts. 154 n.º 1 and 155 n.º 1, a trial adjourned (only once)
  is held at the latest 15 days after the case is received, if the court is open on the 5th and on
  the 15th day.
* Art. 194 does not say, as art. 195 does, "quando dele careçam" for the visa; the text taken literally punishes the
  transport of a person who needs no visa but has no visa. Not a finding: the implicit reading is obvious.
* Art. 121-O n.º 6 speaks of «princípio da repulsão», where non-refoulement is meant: a drafting
  slip with one possible meaning.

## Left out
Art. 117 n.ºs 6 and 8 (competence, communication). Art. 121-D n.º 2 and n.º 6 (information, contents of the notice). Art.
121-F n.º 4. Art. 121-M n.º 6 a) and b). Art. 121-O n.ºs 1 and 2 (inspection and sanctions of other articles). Art. 122
n.ºs 3 and 7 (reference to other articles). Art. 124 n.º 3 beyond the date from which it is open. Art. 124-D n.º 1, 2
(information), 8 and 9 beyond the content of the notice. Art. 130 n.º 1. Art. 147 n.º 3 (registration). Art. 154 n.ºs 3 to 5.
Art. 161 n.º 1 beyond the condition. Art. 169 n.º 6. Art. 171 n.ºs 6 and 7. Art. 174 n.ºs 3 and 5. Art. 176 n.º 1. Art. 177 n.ºs
1, 5 and 6 and the content of the measures.
-/

namespace Law.Acts.Lei_23_2007.P003

open Law Law.Date Law.Prazos

/-- `fim` is not later than `n` months after `inicio` (the period ends on the corresponding day, CC 279 c)). -/
def emMeses (inicio fim : Date) (n : Nat) : Bool := decide (fim ≤ addMonths inicio n)

/-- Source: DL 4/2015 [anexo] arts. 2 n.º 5 and 87 b), c) and f) (vigor 1900-01-01). `fim` is not
later than `n` working days after `inicio` (day numbers), in a step of a procedure. -/
def emDiasUteis (C : Cal) (inicio fim n : Nat) : Bool := decide (fim ≤ cpaEnd C false inicio n)

/-- Source: DL 47344/1966 [anexo] art. 279 c); DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). Last
day of a period of `n` months of a procedure: date to date, and only the end moves to a
working day. -/
def fimMesesProcedimento (C : Cal) (inicio : Date) (n : Nat) : Nat :=
  roll C.opn (addMonths inicio n).toDays

/-- Source: DL 47344/1966 [anexo] arts. 279 c) and e) and 296 (vigor 1900-01-01). Last day of a
period of `n` months for a duty outside a procedure; an end on a Sunday or a holiday moves. -/
def fimMesesDever (C : Cal) (inicio : Date) (n : Nat) : Nat :=
  roll (ccOpen C) (addMonths inicio n).toDays

/-! ## Art. 117 — long-term resident of another Member State -/

/-- Source: Lei 23/2007 [corpo] art. 117 n.º 1 (vigor 2023-10-29). The request is made within three
months of the entry into national territory (a duty outside a procedure). -/
def pedido117EmPrazo (C : Cal) (entrada pedido : Date) : Bool :=
  decide (pedido.toDays ≤ fimMesesDever C entrada 3)

/-- Source: Lei 23/2007 [corpo] art. 117 n.ºs 2 and 3 (vigor 2023-10-29). The request is complete when it comes with the
proof of the conditions, the long-term residence title and a valid travel document (or authenticated copies). -/
def pedido117Completo (provaCondicoes titulo documentoViagem : Bool) : Bool :=
  provaCondicoes && titulo && documentoViagem

/-- Source: Lei 23/2007 [corpo] art. 117 n.ºs 4 and 5 (vigor 2023-10-29). Months allowed for the decision: three, and up
to three more (so six) when the request is incomplete or in exceptional circumstances due to its complexity, and the
applicant is informed. -/
def prazoDecisao117 (incompleto excecional informado : Bool) : Nat :=
  if (incompleto || excecional) && informado then 6 else 3

/-- Source: Lei 23/2007 [corpo] art. 117 n.ºs 4 and 5 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87
f) (vigor 1900-01-01). Last day of the decision. -/
def limiteDecisao117 (C : Cal) (pedido : Date) (incompleto excecional informado : Bool) : Nat :=
  fimMesesProcedimento C pedido (prazoDecisao117 incompleto excecional informado)

/-- Source: Lei 23/2007 [corpo] art. 117 n.º 7 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87 f)
(vigor 1900-01-01). Tacit approval: at day `hoje` the six months have elapsed and no decision was
taken within them (`decisao` is the date of the decision, if any). -/
def deferimentoTacito117 (C : Cal) (pedido : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  decide (fimMesesProcedimento C pedido 6 < hoje.toDays) &&
    (match decisao with
     | none => true
     | some d => decide (fimMesesProcedimento C pedido 6 < d.toDays))

/-- Requested on 8 May 2026: the six months end on Sunday 8 November, so a decision of Monday the
9th is in time, and one of the 10th comes after the tacit approval. -/
theorem deferimento_tacito_ao_domingo :
    deferimentoTacito117 pt ⟨2026, 5, 8⟩ (some ⟨2026, 11, 9⟩) ⟨2026, 11, 10⟩ = false ∧
    deferimentoTacito117 pt ⟨2026, 5, 8⟩ (some ⟨2026, 11, 10⟩) ⟨2026, 11, 10⟩ = true := by
  decide +kernel

theorem prazo117_cabe_no_silencio (a b c : Bool) : prazoDecisao117 a b c ≤ 6 := by
  unfold prazoDecisao117; split <;> omega

/-! ## Art. 121-D — EU Blue Card: procedure -/

inductive LocalPedido | postoConsular | aima
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 121-D n.º 1 (vigor 2023-10-29). The request, by the third-country national or the
employer, goes to the consular posts, or to AIMA's regional office when the person is already legally in the country. -/
def localPedido121D (legalmenteEmTerritorio : Bool) : LocalPedido :=
  if legalmenteEmTerritorio then .aima else .postoConsular

/-- Source: Lei 23/2007 [corpo] art. 121-D n.º 4 (vigor 2023-10-29). The period given to supply the missing
information or documents is "não inferior a 20 dias": `dias` are working days (CPA art. 87 c)). -/
def prazoComplementar121D (dias : Nat) : Bool := decide (20 ≤ dias)

/-- Source: Lei 23/2007 [corpo] art. 121-D n.º 5 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87 b),
c) and f) (vigor 1900-01-01). The decision is notified in at most 60 working days.
`descontaSuspensao` is the reading in which the suspension of n.º 4 (`diasSuspensao`, in working
days) does not count; otherwise all days count. -/
def decisaoEmPrazo121D (C : Cal) (descontaSuspensao : Bool)
    (pedido notificacao diasSuspensao : Nat) : Bool :=
  emDiasUteis C pedido notificacao (60 + if descontaSuspensao then diasSuspensao else 0)

theorem literal_implica_descontado (C : Cal) (pedido notificacao s : Nat) :
    decisaoEmPrazo121D C false pedido notificacao s = true →
      decisaoEmPrazo121D C true pedido notificacao s = true := by
  have h (n : Nat) : cpaEnd C false pedido n ≤ cpaEnd C false pedido (n + s) := by
    simp only [cpaEnd, Bool.false_eq_true, if_false]
    exact roll_mono _ (addC_mono_k _ _ (Nat.le_add_right n s))
  simp only [decisaoEmPrazo121D, emDiasUteis, Bool.false_eq_true, if_false, if_true,
    decide_eq_true_eq]
  exact fun h1 => Nat.le_trans h1 (h 60)

/-! ## Art. 121-F — EU Blue Card: cancellation and renewal -/

structure Fundamentos121F where
  /-- a) false or misleading statements, forged documents, fraud. -/
  fraude : Bool
  /-- b) serious punishable acts proved, or strong indications, also in the Union. -/
  factosPuniveisGraves : Bool
  /-- c) the holder no longer meets the conditions of entry and residence. -/
  deixouDeCumprir : Bool
  /-- d) reasons of public order, public security or public health. -/
  ordemSegurancaSaudePublica : Bool

/-- Source: Lei 23/2007 [corpo] art. 121-F n.º 1 (vigor 2023-10-29). The card is cancelled whenever one of the grounds
a) to d) occurs. -/
def fundamentoCancelamento (f : Fundamentos121F) : Bool :=
  f.fraude || f.factosPuniveisGraves || f.deixouDeCumprir || f.ordemSegurancaSaudePublica

/-- Source: Lei 23/2007 [corpo] art. 121-F n.º 3 (vigor 2023-10-29). A decision to cancel is regular when there is a
ground and it respects proportionality and the circumstances of the case (`proporcional`). -/
def cancelamentoRegular (f : Fundamentos121F) (proporcional : Bool) : Bool :=
  fundamentoCancelamento f && proporcional

/-- A prison sentence: whole months, and the days beyond them. -/
structure Pena where
  meses : Nat
  dias : Nat

structure Renovacao121F where
  /-- a) the holder still meets the conditions. -/
  condicoesMantem : Bool
  /-- b) sufficient means of subsistence. -/
  meiosSuficientes : Bool
  /-- c) the prison sentences for intentional crimes. -/
  penasDolosas : List Pena
  /-- d) no question of public order, security or health. -/
  semQuestaoOrdemPublica : Bool

/-- The sentences added up, in days, with 30 days for each month. -/
def somaPenas (l : List Pena) : Nat := l.foldl (fun total p => total + 30 * p.meses + p.dias) 0

/-- Source: Lei 23/2007 [corpo] art. 121-F n.º 2 (vigor 2023-10-29). Renewal "só é deferida quando,
cumulativamente" the four conditions hold; c) the sentences, alone or added, do not exceed one year
of prison (12 months of 30 days, as in `somaPenas`). Necessary conditions. -/
def renovacaoPodeSerDeferida (r : Renovacao121F) : Bool :=
  r.condicoesMantem && r.meiosSuficientes && decide (somaPenas r.penasDolosas ≤ 12 * 30) &&
    r.semQuestaoOrdemPublica

/-- Two sentences of 6 months and 20 days exceed a year together; one of exactly a year does not. -/
theorem penas_cumulativas :
    renovacaoPodeSerDeferida ⟨true, true, [⟨6, 20⟩, ⟨6, 20⟩], true⟩ = false ∧
    renovacaoPodeSerDeferida ⟨true, true, [⟨6, 20⟩], true⟩ = true ∧
    renovacaoPodeSerDeferida ⟨true, true, [⟨12, 0⟩], true⟩ = true ∧
    renovacaoPodeSerDeferida ⟨true, true, [⟨12, 1⟩], true⟩ = false := by decide

/-! ## Art. 121-G — EU Blue Card: access to the labour market -/

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 1 (vigor 2023-10-29). In the first 12 months of legal employment the holder
may only do paid activities that meet the conditions of the Blue Card (`cumpreCondicoes`). -/
def atividadeAdmitida121G (mesesEmpregoLegal : Nat) (cumpreCondicoes : Bool) : Bool :=
  !decide (mesesEmpregoLegal < 12) || cumpreCondicoes

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 2 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87 b),
c) and f) (vigor 1900-01-01). AIMA may oppose a change (such as of employer) within 30 working days
of the communication (day numbers). -/
def oposicao121GEmPrazo (C : Cal) (comunicacao oposicao : Nat) : Bool :=
  emDiasUteis C comunicacao oposicao 30

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 3 (vigor 2023-10-29). An unemployed holder may look for work and sign a
contract that meets the conditions of the subsection. -/
def contratoDesempregadoAdmitido (cumpreCondicoes : Bool) : Bool := cumpreCondicoes

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 4 (vigor 2023-10-29). Independent activity is allowed if the conditions are
met and it is accessory to the subordinate one. -/
def independenteAdmitida (cumpreCondicoes acessoria : Bool) : Bool := cumpreCondicoes && acessoria

/-! ## Arts. 121-M and 121-N — long-term mobility of Blue Card holders -/

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 1 (vigor 1900-01-01). Months of residence as holder in the first Member State
that are needed before moving to Portugal: 12, or six if mobility was already used in another Member State. -/
def mesesMinimos121M (jaExerceuMobilidade : Bool) : Nat := if jaExerceuMobilidade then 6 else 12

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 1 (vigor 1900-01-01). The holder may move to Portugal once the months of residence reach the minimum. -/
def podeDeslocar121M (jaExerceuMobilidade : Bool) (mesesResidencia : Nat) : Bool :=
  decide (mesesMinimos121M jaExerceuMobilidade ≤ mesesResidencia)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 2; DL 47344/1966 [anexo] arts. 279 b) and e) and 296
(vigor 1900-01-01). The request is made within 30 days of the entry in national territory (of the
holder, or of each family member for theirs); an end on a Sunday or a holiday moves. -/
def pedido121MEmPrazo (C : Cal) (entrada pedido : Nat) : Bool :=
  decide (pedido ≤ ccEnd C entrada 30)

/-- Entry on 8 August 2026 (three months) or on 9 October (30 days): both periods end on Sunday 8
November, so a request of Monday the 9th is in time and one of the 10th is not. -/
theorem primeiro_pedido_ao_domingo :
    pedido117EmPrazo pt ⟨2026, 8, 8⟩ ⟨2026, 11, 9⟩ = true ∧
    pedido117EmPrazo pt ⟨2026, 8, 8⟩ ⟨2026, 11, 10⟩ = false ∧
    pedido121MEmPrazo pt (Date.toDays ⟨2026, 10, 9⟩) (Date.toDays ⟨2026, 11, 9⟩) = true ∧
    pedido121MEmPrazo pt (Date.toDays ⟨2026, 10, 9⟩) (Date.toDays ⟨2026, 11, 10⟩) = false := by
  decide +kernel

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 3 (vigor 1900-01-01). The applicant may work once a month has elapsed on
the application (day after the corresponding day). -/
def podeTrabalhar121M (pedido hoje : Date) : Bool := decide (addMonths pedido 1 < hoje)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 4 (vigor 1900-01-01). The minimum period for further
documents is 10 working days instead of the 20 of artigo 121-D n.º 4. -/
def prazoComplementar121M (dias : Nat) : Bool := decide (10 ≤ dias)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 5 (vigor 1900-01-01). Working days for notifying the
decision: 30, and an equal period (so 60) according to the complexity. -/
def prazoDecisao121M (complexo : Bool) : Nat := if complexo then 60 else 30

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 6 c) (vigor 1900-01-01). Same periods, in
working days, for family members joining after the card is granted. -/
def prazoDecisaoFamiliar121M (complexo : Bool) : Nat := prazoDecisao121M complexo

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 6 d) (vigor 1900-01-01). The adapted family regime does not apply to
members who benefit from the Union right of free movement. -/
def regimeFamiliarAplica121M (beneficiaDireitoCirculacaoUE : Bool) : Bool := !beneficiaDireitoCirculacaoUE

/-- `h` holds for every valid date: no month has more than 31 days. -/
theorem um_mes_antes_de_30_dias_uteis (C : Cal) (pedido : Date)
    (h : (addMonths pedido 1).toDays ≤ pedido.toDays + 31) :
    (addMonths pedido 1).toDays < cpaEnd C false pedido.toDays (prazoDecisao121M false) := by
  have := cpa_weekend_floor C pedido.toDays 30 (by decide)
  simp only [prazoDecisao121M, Bool.false_eq_true, if_false]
  omega

/-- Source: Lei 23/2007 [corpo] art. 121-N n.º 1 (vigor 1900-01-01). Mobility may be refused, with proportionality, in the
situations of the refusal of the first request (`situacoesN5`) or if the other State's card expired or was cancelled while
the request was analysed. -/
def podeIndeferirMobilidade (proporcional situacoesN5 cartaoCaducadoOuCancelado : Bool) : Bool :=
  proporcional && (situacoesN5 || cartaoCaducadoOuCancelado)

/-- Source: Lei 23/2007 [corpo] art. 121-N n.ºs 2 and 3 (vigor 1900-01-01). Working days to
notify a refusal: 30, and exceptionally an equal period (60) on grounds of complexity. -/
def prazoNotificacaoIndeferimento (complexo : Bool) : Nat := if complexo then 60 else 30

/-- Source: Lei 23/2007 [corpo] art. 121-N n.º 5 (vigor 1900-01-01). When mobility is refused, the other State allows the
reentry of the holder and the family without formalities, even if the card has expired or been cancelled: the duty does not
depend on the state of the card. -/
def reentradaDevida (indeferido cartaoCaducadoOuCancelado : Bool) : Bool :=
  let _ := cartaoCaducadoOuCancelado
  indeferido

/-! ## Art. 121-O — costs and reentry -/

inductive Responsavel | solidarios | soEmpregador | ninguem
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 121-O n.ºs 3 and 4 (vigor 1900-01-01). On refusal, the national and the employer
answer jointly for the costs of return and readmission; if the refusal is on the employer ground (limb d of n.º 5 of
artigo 121-B) the employer alone. -/
def responsavelDespesas (indeferido fundamentoEmpregador : Bool) : Responsavel :=
  if !indeferido then .ninguem else if fundamentoEmpregador then .soEmpregador else .solidarios

/-- Source: Lei 23/2007 [corpo] art. 121-O n.º 5 (vigor 1900-01-01). If the person is a beneficiary of international
protection, the duty to allow reentry depends on confirmation, within one month of the request, that the status continues. -/
def reentradaPermitida121O (beneficiarioProtecao : Bool) (pedido : Date) (confirmacao : Option Date) : Bool :=
  !beneficiarioProtecao ||
    (match confirmacao with
     | none => false
     | some c => emMeses pedido c 1)

/-- What a number of arts. 121-N and 121-O may lay down. -/
inductive Materia121 | despesas | deverDeReentrada
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 121-O n.ºs 3 and 4 (vigor 1900-01-01). What each number of art.
121-O lays down: n.ºs 3 and 4, who bears the expenses. N.º 5 only sets a condition for the reentry.
-/
def fixadoNoNumero121O : Nat → Option Materia121
  | 3 | 4 => some .despesas
  | _ => none

/-- Source: Lei 23/2007 [corpo] art. 121-N n.º 5 (vigor 1900-01-01). What each number of art. 121-N
lays down: n.º 5, the duty of the other State to allow the reentry. -/
def fixadoNoNumero121N : Nat → Option Materia121
  | 5 => some .deverDeReentrada
  | _ => none

/-- **Finding.** Art. 121-O n.º 5 speaks of the reentry «prevista no número anterior», but n.º 4 is
about expenses and no number of the article lays that duty down; art. 121-N n.º 5 does. It depends
on reading «prevista» as laid down (see the header). -/
theorem art121O_n5_remissao :
    fixadoNoNumero121O (5 - 1) = some .despesas ∧
      (∀ n, fixadoNoNumero121O n ≠ some .deverDeReentrada) ∧
      ∀ n, fixadoNoNumero121N n = some .deverDeReentrada ↔ n = 5 := by
  refine ⟨by decide, fun n => ?_, fun n => ?_⟩
  · unfold fixadoNoNumero121O
    split <;> simp
  · unfold fixadoNoNumero121N
    split <;> simp_all

/-- Source: Lei 23/2007 [corpo] art. 121-O n.º 6 (vigor 1900-01-01). The obligation to leave stays as long as another State
authorises reentry, respecting the principle named in the text. -/
def obrigacaoSaidaMantem (outroEstadoAutoriza respeitaPrincipio : Bool) : Bool :=
  outroEstadoAutoriza && respeitaPrincipio

/-! ## Art. 122 — residence without visa -/

inductive InfracaoLaboral
  | desprotecaoSocial | exploracaoSalarialOuHorario | condicoesAbusivas | menoresEmSituacaoIlegal | outra
  deriving DecidableEq

structure Req122 where
  idade : Nat
  nascidoEmPortugal : Bool := false
  filhoDeTitularAR : Bool := false
  permaneceuEmPortugal : Bool := false
  frequentaEnsino : Bool := false
  /-- Age at which the stay in Portugal began. -/
  idadeInicioPermanencia : Nat := 99
  permanenciaHabitual : Bool := false
  naoSeAusentou : Bool := false
  sujeitoATutela : Bool := false
  cessouProtecaoInternacional : Bool := false
  doencaProlongada : Bool := false
  servicoMilitarEfetivo : Bool := false
  perdeuNacionalidadePT : Bool := false
  anosPermanenciaUltimos : Nat := 0
  direitoResidenciaCaducou : Bool := false
  filhoMenorNacionalPT : Bool := false
  filhoResideEmPT : Bool := false
  exerceResponsabilidades : Bool := false
  asseguraSustentoEducacao : Bool := false
  agenteDiplomaticoOuFamiliar : Bool := false
  mesesAcreditado : Nat := 0
  vitimaOuFoi : Bool := false
  indiciosComprovados : Bool := false
  denunciouEColabora : Bool := false
  infracaoGraveOuMuitoGrave : Bool := false
  tipoInfracao : InfracaoLaboral := .outra
  beneficiouArt109 : Bool := false
  estudanteSecundarioOuCiclo1Concluiu : Bool := false
  pretendeAtividadeProfissional : Bool := false
  titulouPorAcordoCooperacao : Bool := false
  motivosPonderososInteresseNacional : Bool := false
  estudoOuInvestigacaoConcluida : Bool := false
  pretendeProcurarTrabalhoOuEmpresa : Bool := false
  vistoEstadaTemporariaInvestigacaoQualificada : Bool := false
  pretendeAtividadeInvestigacaoDocenteQualificada : Bool := false
  provaAtividadeInvestimento : Bool := false
  acolhidoEmInstituicao : Bool := false
  processoPromocaoProtecaoEmVigor : Bool := false

def Req122.menor (r : Req122) : Bool := decide (r.idade < 18)

/-- Source: Lei 23/2007 [corpo] art. 122 n.º 2 (vigor 2026-09-11). For m) only
infractions of the four kinds named count. The field `infracaoGraveOuMuitoGrave` is true for any
criminal infraction, and for an administrative offence that is «grave» or «muito grave»: in
«infração penal ou contraordenacional grave ou muito grave» these words qualify only the second. -/
def infracaoConta (t : InfracaoLaboral) : Bool := t != .outra

/-- Source: Lei 23/2007 [corpo] art. 122 n.º 1 a) to s) (vigor 2026-09-11). The foreign national needs no visa to obtain a
temporary residence permit if one of the limbs holds. -/
def dispensaVisto (r : Req122) : Bool :=
  -- a)
  (r.menor && r.filhoDeTitularAR && r.nascidoEmPortugal)
  -- b)
  || (r.menor && r.nascidoEmPortugal && r.permaneceuEmPortugal && r.frequentaEnsino)
  -- c)
  || (!r.menor && r.filhoDeTitularAR && r.permanenciaHabitual && decide (r.idadeInicioPermanencia ≤ 10))
  -- d)
  || (!r.menor && r.nascidoEmPortugal &&
        (r.naoSeAusentou || (r.permaneceuEmPortugal && decide (r.idadeInicioPermanencia < 10))))
  -- e)
  || (r.menor && r.sujeitoATutela)
  -- f), g), h)
  || r.cessouProtecaoInternacional || r.doencaProlongada || r.servicoMilitarEfetivo
  -- i)
  || (r.perdeuNacionalidadePT && decide (15 ≤ r.anosPermanenciaUltimos))
  -- j)
  || (r.naoSeAusentou && r.direitoResidenciaCaducou)
  -- k)
  || (r.filhoMenorNacionalPT && r.filhoResideEmPT && r.exerceResponsabilidades && r.asseguraSustentoEducacao)
  -- l)
  || (r.agenteDiplomaticoOuFamiliar && decide (36 ≤ r.mesesAcreditado))
  -- m), with n.º 2
  || (r.vitimaOuFoi && r.indiciosComprovados && r.denunciouEColabora && r.infracaoGraveOuMuitoGrave &&
        infracaoConta r.tipoInfracao)
  -- n)
  || r.beneficiouArt109
  -- o)
  || (r.estudanteSecundarioOuCiclo1Concluiu && r.pretendeAtividadeProfissional &&
        !(r.titulouPorAcordoCooperacao && !r.motivosPonderososInteresseNacional))
  -- p)
  || (r.estudoOuInvestigacaoConcluida && r.pretendeProcurarTrabalhoOuEmpresa)
  -- q)
  || (r.vistoEstadaTemporariaInvestigacaoQualificada && r.pretendeAtividadeInvestigacaoDocenteQualificada)
  -- r)
  || r.provaAtividadeInvestimento
  -- s)
  || (r.acolhidoEmInstituicao && r.processoPromocaoProtecaoEmVigor)

/-- Source: Lei 23/2007 [corpo] art. 122 n.º 4 (vigor 2026-09-11). Also without visa: the first-degree ascendants of those
in limb b) who exercise parental responsibilities over them. -/
def dispensaVistoAscendente (filhoNaAlineaB exerceResponsabilidades : Bool) : Bool :=
  filhoNaAlineaB && exerceResponsabilidades

inductive Nivel | preEscolarOuBasico | secundarioOuProfissional
  deriving DecidableEq
inductive Efeito | nenhum | pode | deve
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 122 n.ºs 5 and 6 (vigor 2026-09-11). If the minor, "sem razão atendível", stops
attending pre-school or basic education the permit under b) or n.º 4 "é cancelada ou não renovada"; for secondary or
professional education it "pode ser" cancelled or not renewed. -/
def efeitoAbandono (n : Nivel) (semRazaoAtendivel : Bool) : Efeito :=
  if !semRazaoAtendivel then .nenhum else
    match n with
    | .preEscolarOuBasico => .deve
    | .secundarioOuProfissional => .pode

/-- Source: Lei 23/2007 [corpo] art. 122 n.º 8 (vigor 2026-09-11). Residence under g) extends to a person accompanying the
applicant as companion or informal carer. -/
def extensivelAAcompanhante (concedidaPorAlineaG acompanhaComoCuidador : Bool) : Bool :=
  concedidaPorAlineaG && acompanhaComoCuidador

/-- At 17 covered by b); at 18 not covered by any limb (born in Portugal, came back at 12, child of a holder, studying). -/
theorem cliff_na_maioridade :
    dispensaVisto { idade := 17, nascidoEmPortugal := true, filhoDeTitularAR := true, permaneceuEmPortugal := true,
                    frequentaEnsino := true, idadeInicioPermanencia := 12, permanenciaHabitual := true } = true ∧
    dispensaVisto { idade := 18, nascidoEmPortugal := true, filhoDeTitularAR := true, permaneceuEmPortugal := true,
                    frequentaEnsino := true, idadeInicioPermanencia := 12, permanenciaHabitual := true } = false := by
  decide

/-! ## Art. 124 — minors born in the country -/

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 1 (vigor 2025-10-23). The status of a minor born in Portugal is identical to
that granted to either parent (`e1`, `e2`: their status, if any, as a rank). -/
def estatutoMenorNascido (e e1 e2 : Option Nat) : Bool := e.isSome && (e == e1 || e == e2)

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 5 (vigor 2025-10-23). A minor not born in Portugal but here has a status
identical to that of the person with effective parental responsibility. -/
def estatutoMenorNaoNascido (e eResponsavel : Option Nat) : Bool := e.isSome && e == eResponsavel

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 2 (vigor 2025-10-23). Either parent applies for the
title within six months of the registration of the birth (a duty outside a procedure). -/
def pedidoProgenitorEmPrazo (C : Cal) (registo pedido : Date) : Bool :=
  decide (pedido.toDays ≤ fimMesesDever C registo 6)

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 3 (vigor 2025-10-23). After that period anybody may ask
the curator of minors to step in for the parents. -/
def podeRequererCurador (C : Cal) (registo hoje : Date) : Bool :=
  decide (fimMesesDever C registo 6 < hoje.toDays)

theorem prazo_progenitores_ou_curador (C : Cal) (registo d : Date) :
    pedidoProgenitorEmPrazo C registo d = !podeRequererCurador C registo d := by
  simp only [pedidoProgenitorEmPrazo, podeRequererCurador]
  by_cases h : d.toDays ≤ fimMesesDever C registo 6
  · simp [h, Nat.not_lt.mpr h]
  · simp [h, Nat.lt_of_not_le h]

/-- Birth registered on 8 May 2026: the six months end on Sunday 8 November. The parent may still
apply on Monday the 9th, and the curator may be asked from the 10th. -/
theorem progenitor_ao_domingo :
    pedidoProgenitorEmPrazo pt ⟨2026, 5, 8⟩ ⟨2026, 11, 9⟩ = true ∧
    podeRequererCurador pt ⟨2026, 5, 8⟩ ⟨2026, 11, 9⟩ = false ∧
    podeRequererCurador pt ⟨2026, 5, 8⟩ ⟨2026, 11, 10⟩ = true := by decide +kernel

/-! ## Art. 124-D — intra-corporate transfer: procedure -/

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 3 (vigor 2026-09-11). The renewal is requested at the latest 30 days before the
validity ends (day numbers). -/
def renovacao124DEmTempo (pedido validadeFim : Nat) : Bool := decide (pedido + 30 ≤ validadeFim)

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 5 (vigor 2026-09-11); DL 4/2015 [anexo] art. 87 b),
c) and f) (vigor 1900-01-01). Missing information is supplied within 10 working days. -/
def complemento124DEmPrazo (C : Cal) (pedidoComplemento entrega : Nat) : Bool :=
  emDiasUteis C pedidoComplemento entrega 10

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 6 (vigor 2026-09-11). Working days for the decision:
90 for the grant, 30 for the renewal; half when the host company is certified. -/
def prazoDecisao124D (renovacao empresaCertificada : Bool) : Nat :=
  let base := if renovacao then 30 else 90
  if empresaCertificada then base / 2 else base

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 7 (vigor 2026-09-11). The consulate is told for the immediate issue of the visa
when the holder is outside the Union and needs a visa. -/
def comunicaConsulado (foraDaUniao precisaVisto : Bool) : Bool := foraDaUniao && precisaVisto

/-- Source: Lei 23/2007 [corpo] art. 124-D n.ºs 8 and 9 (vigor 2026-09-11). The notice of refusal or cancellation gives the
grounds, the right to challenge in court, its time limit and the competent court; a cancellation is also notified in
writing to the host company. -/
def notificacao124DCompleta (cancelamento : Bool) (fundamentos direitoImpugnacao prazo tribunal empresaNotificada : Bool) : Bool :=
  fundamentos && direitoImpugnacao && prazo && tribunal && (!cancelamento || empresaNotificada)

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 10 (vigor 2026-09-11); DL 47344/1966 [anexo] art. 279
b) and e) (vigor 1900-01-01). The holder tells AIMA of a change of the conditions within 15 days; an
end on a Sunday or a holiday moves. All 15 days are counted: `ccEnd` would read them as two weeks
(art. 279 d)), one day less than the text says. -/
def alteracao124DComunicada (C : Cal) (alteracao comunicacao : Nat) : Bool :=
  decide (comunicacao ≤ roll (ccOpen C) (alteracao + 15))

/-- Requested on 2 March 2026, 30 days before the permit expires on 1 April, the renewal may be
decided in time on 14 April, or on 28 April if the 10 days for further documents are added. Both
days are inside the 60 days of the receipt (art. 78 n.º 7), counted from the request. -/
theorem renovacao_decidida_depois_da_validade :
    let pedido := Date.toDays ⟨2026, 3, 2⟩
    let prazo := prazoDecisao124D true false
    renovacao124DEmTempo pedido (Date.toDays ⟨2026, 4, 1⟩) = true ∧
    cpaEnd pt false pedido prazo = Date.toDays ⟨2026, 4, 14⟩ ∧
    cpaEnd pt false pedido (prazo + 10) = Date.toDays ⟨2026, 4, 28⟩ ∧
    cpaEnd pt false pedido (prazo + 10) ≤ pedido + 60 := by decide +kernel

/-! ## Art. 130 — EU long-term residence title -/

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 2 (vigor 2012-10-08). The title is valid for at least five years (60 months). -/
def validadeMinima130 (emissao fim : Date) : Bool := decide (addMonths emissao 60 ≤ fim)

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 3 (vigor 2012-10-08). Inscription on the "Tipo de título" line. -/
def tipoTitulo130 : String := "Residente UE de longa duração"

/-- Source: Lei 23/2007 [corpo] art. 130 n.ºs 4 and 5 (vigor 2012-10-08). The remark on international protection granted by
another Member State is entered when the holder had that protection. -/
def observacaoProtecaoInternacional (beneficiouNoutroEstado : Bool) : Bool := beneficiouNoutroEstado

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 6 (vigor 2012-10-08); DL 4/2015 [anexo] art. 87 f)
(vigor 1900-01-01). The title is altered as soon as possible and at most within three months; the
text does not say from what, here from the request of the Member State (n.º 5). -/
def alteracao130EmPrazo (C : Cal) (pedidoEstado alteracao : Date) : Bool :=
  decide (alteracao.toDays ≤ fimMesesProcedimento C pedidoEstado 3)

/-! ## Art. 147 — conduction to the border -/

/-- Source: Lei 23/2007 [corpo] art. 147 n.º 1 (vigor 2023-10-29). A foreign national detained under artigo 146 n.º 1 who, at the
judicial interrogation and informed, says he wants to leave may, by the judge's decision and if duly documented, be handed
to the territorial security force for conduction to the border. -/
def podeSerConduzidoFronteira (detidoNosTermos146 informado declaraQuerSair documentado juizDetermina : Bool) : Bool :=
  detidoNosTermos146 && informado && declaraQuerSair && documentado && juizDetermina

/-- Source: Lei 23/2007 [corpo] arts. 147 n.º 2 (vigor 2023-10-29) and 33-A n.ºs 1 and 2 (vigor
2025-08-21). The ban on entering and staying lasts one year, counted «a partir da data efetiva da
execução do regresso, com a saída do visado», which n.º 1 applies to art. 147. -/
def interditoDeEntrada147 (saida hoje : Date) : Bool :=
  decide (saida ≤ hoje) && decide (hoje ≤ addMonths saida 12)

/-- Declared on 2 March 2026 and left on the 20th: still banned on 10 March 2027. -/
example : interditoDeEntrada147 ⟨2026, 3, 20⟩ ⟨2027, 3, 10⟩ = true ∧
    interditoDeEntrada147 ⟨2026, 3, 20⟩ ⟨2027, 3, 21⟩ = false := by decide

/-! ## Arts. 154 and 155 — trial -/

/-- Source: Lei 23/2007 [corpo] art. 154 n.º 1 (vigor 2026-09-11); Lei 41/2013 [anexo] art. 138 n.ºs
1 and 2 (vigor 1900-01-01), by art. 156 and CPP art. 104. The trial is to take place in the five
days after the case is received (day numbers). The cases of art. 134 n.º 1 f) follow CPP arts. 382,
385 and 389 instead (n.º 5). -/
def ultimoDiaJulgamento154 (C : Cal) (recebido : Nat) : Nat := cpcEnd C true recebido 5

/-- Source: Lei 23/2007 [corpo] art. 154 n.º 2 (vigor 2026-09-11). The presence of the person at the hearing is compulsory:
the hearing cannot go on without them. -/
def audienciaPodeDecorrer154 (pessoaPresente : Bool) : Bool := pessoaPresente

inductive Motivo155
  | preparacaoDefesa
  | faltaDaPessoa
  /-- Witnesses missing, and whether the Ministério Público / the person waive them. -/
  | faltaTestemunhas (mpPrescinde pessoaPrescinde : Bool)
  /-- Ex officio: an essential diligence that can foreseeably be done within the period. -/
  | diligenciaOficiosa (essencial realizavelNoPrazo : Bool)

/-- Source: Lei 23/2007 [corpo] art. 155 n.º 1 (vigor 1900-01-01). The ground exists. -/
def motivoValido (m : Motivo155) : Bool :=
  match m with
  | .preparacaoDefesa => true
  | .faltaDaPessoa => true
  | .faltaTestemunhas mp p => !mp || !p
  | .diligenciaOficiosa e r => e && r

/-- Source: Lei 23/2007 [corpo] art. 155 n.ºs 1 and 2; Lei 41/2013 [anexo] art. 138 n.º 2 (vigor
1900-01-01). The trial may be adjourned only once, to a later date up to the 10th day after the date
it should have been held (moved if the court is closed), for a valid ground; limbs a) to c) do not
apply to the cases of artigo 134 n.º 1 f) (`casoF`). -/
def adiamentoPermitido (C : Cal) (jaAdiado casoF : Bool) (m : Motivo155)
    (dataOriginal novaData : Nat) : Bool :=
  !jaAdiado && decide (dataOriginal < novaData) &&
    decide (novaData ≤ cpcEnd C true dataOriginal 10) &&
    (match m with
     | .diligenciaOficiosa .. => motivoValido m
     | _ => !casoF && motivoValido m)

/-- Case received on Monday 2 November 2026: the 5th day is a Saturday and the trial may be on
Monday the 9th. Trial set for 29 October: the 10th day is Sunday 8 November, and the new date may be
the 9th, but not the 10th nor a day before the first date. -/
theorem julgamento_ao_fim_de_semana :
    ultimoDiaJulgamento154 pt (Date.toDays ⟨2026, 11, 2⟩) = Date.toDays ⟨2026, 11, 9⟩ ∧
    (let permitido (nova : Date) := adiamentoPermitido pt false false .preparacaoDefesa
      (Date.toDays ⟨2026, 10, 29⟩) nova.toDays
     permitido ⟨2026, 11, 9⟩ = true ∧ permitido ⟨2026, 11, 10⟩ = false ∧
     permitido ⟨2026, 10, 28⟩ = false) := by
  decide +kernel

/-- If the court is open on the 5th and on the 15th day, a trial adjourned once is held at the
latest 15 days after the case is received; otherwise the end of each period moves to the next day
the court is open (at most `W` days, `W = 64`, each time). -/
theorem julgamento_adiado_no_maximo (C : Cal) (recebido nova : Nat) (c : Bool) (m : Motivo155)
    (h : adiamentoPermitido C false c m (ultimoDiaJulgamento154 C recebido) nova = true) :
    (C.opn (recebido + 5) = true → C.opn (recebido + 15) = true → nova ≤ recebido + 15) ∧
      nova ≤ recebido + 15 + 2 * W := by
  simp only [adiamentoPermitido, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 : nova ≤ roll C.opn (roll C.opn (recebido + 5) + 10) := h.1.2
  refine ⟨fun h5 h15 => ?_, ?_⟩
  · rw [roll_self _ _ h5, roll_self _ _ h15] at h1
    exact h1
  · have := roll_le C.opn (recebido + 5)
    have := roll_le C.opn (roll C.opn (recebido + 5) + 10)
    omega

/-! ## Art. 161 — disobedience -/

/-- Source: Lei 23/2007 [corpo] art. 161 n.º 1 (vigor 2022-08-26). A foreign national who does not leave within the fixed period
is detained and taken to the border post. -/
def deveSerDetidoEConduzido (prazoFixadoTerminou jaSaiu : Bool) : Bool := prazoFixadoTerminou && !jaSaiu

/-- Source: Lei 23/2007 [corpo] art. 161 n.º 2 (vigor 2022-08-26). If the removal or expulsion cannot be carried out within 48
hours of the detention, the judge is told, to decide on keeping the person in a temporary installation centre. -/
def comunicaAoJuiz161 (horasDesdeDetencao : Nat) (executado : Bool) : Bool :=
  decide (48 ≤ horasDesdeDetencao) && !executado

/-! ## Art. 166 — appeal -/

/-- Source: Lei 23/2007 [corpo] art. 166 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87 b), c) and f)
(vigor 1900-01-01). Appeal to the member of the Government for migration within 30 working days
(from the notification of the decision, which the text does not say; day numbers). -/
def recurso166EmPrazo (C : Cal) (notificacao interposicao : Nat) : Bool :=
  emDiasUteis C notificacao interposicao 30

/-- From Monday 2 March 2026, the 30 working days of art. 166 end on 14 April (Good Friday is not
counted), and the 10 of art. 124-D n.º 5 on 16 March. -/
theorem passos_em_dias_uteis :
    let inicio := Date.toDays ⟨2026, 3, 2⟩
    recurso166EmPrazo pt inicio (Date.toDays ⟨2026, 4, 14⟩) = true ∧
    recurso166EmPrazo pt inicio (Date.toDays ⟨2026, 4, 15⟩) = false ∧
    complemento124DEmPrazo pt inicio (Date.toDays ⟨2026, 3, 16⟩) = true ∧
    complemento124DEmPrazo pt inicio (Date.toDays ⟨2026, 3, 17⟩) = false := by decide +kernel

/-- Source: Lei 23/2007 [corpo] art. 166 (vigor 2023-10-29). The appeal has "efeito devolutivo": the
return can be carried out while it is pending. -/
def reenvioExecutavel (decidido recursoPendente : Bool) : Bool :=
  let _ := recursoPendente
  decidido

/-! ## Arts. 169 and 171 — decisions of other Member States -/

inductive Fundamento169 | ameacaGraveAtual | incumprimentoRegrasEntrada
  deriving DecidableEq

structure Decisao169 where
  autoridadeAdministrativa : Bool
  estadoMembroOuParteConvencao : Bool
  fundamento : Fundamento169
  /-- Maximum abstract prison penalty (months) of the offence of which the person was convicted by the issuing State
  (n.º 2 a)), if any. -/
  condenadoPenaMaximaMeses : Option Nat
  /-- n.º 2 b): serious grounds to believe the person committed serious punishable acts, or real indications that
  they intend to. -/
  razoesSeriasActosGraves : Bool
  /-- n.º 5: the decision is postponed or suspended by the issuing State. -/
  adiadaOuSuspensa : Bool

/-- Source: Lei 23/2007 [corpo] art. 169 n.ºs 1, 2 and 5 (vigor 2023-10-29). The decision is recognised if it is by an
administrative authority of a Member State or State party to the Convention, rests on a ground of n.º 1 and, when the ground
is a serious and present threat, also on a conviction for an offence liable to at least a year of prison or on the serious
reasons of n.º 2 b), and is not postponed or suspended. -/
def reconhecida (d : Decisao169) : Bool :=
  d.autoridadeAdministrativa && d.estadoMembroOuParteConvencao && !d.adiadaOuSuspensa &&
    (match d.fundamento with
     | .incumprimentoRegrasEntrada => true
     | .ameacaGraveAtual =>
         (match d.condenadoPenaMaximaMeses with
          | some m => decide (12 ≤ m)
          | none => false) || d.razoesSeriasActosGraves)

inductive Autoridade | judicial | competente
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 169 n.º 3 (vigor 2023-10-29). If the person covered by n.º 2 holds a residence permit issued
in Portugal, only a judicial authority may order recognition and execution. -/
def autoridadeReconhecimento (d : Decisao169) (titularARemPortugal : Bool) : Autoridade :=
  if d.fundamento == .ameacaGraveAtual && titularARemPortugal then .judicial else .competente

/-- Source: Lei 23/2007 [corpo] art. 169 n.º 4 (vigor 2023-10-29). AIMA consults the States concerned when the person holds a
permit from another Member State or State party. -/
def devePedirConsulta (titularAROutroEstado : Bool) : Bool := titularAROutroEstado

/-- Source: Lei 23/2007 [corpo] art. 171 n.ºs 1 and 2 (vigor 2025-08-21). The recognised decision is executed only if artigo 135
is respected and a prior analysis shows that nothing in the Constitution, conventions or law prevents it; a national of a
third State who stays illegally and is the object of a decision under artigo 169 is detained for conduction to the border. -/
def execucaoPermitida171 (art135Respeitado analisePrevia impedimento : Bool) : Bool :=
  art135Respeitado && analisePrevia && !impedimento

/-- Source: Lei 23/2007 [corpo] art. 171 n.º 2 (vigor 2025-08-21). A third-country national staying illegally and subject to a decision under artigo 169 is detained. -/
def deveSerDetido171 (permaneceIlegalmente comDecisao169 : Bool) : Bool := permaneceIlegalmente && comDecisao169

/-- Source: Lei 23/2007 [corpo] art. 171 n.º 3 (vigor 2025-08-21). The challenge to the decision to execute has "efeito
devolutivo": execution is not suspended. -/
def execucaoSuspensaPorImpugnacao (impugnada : Bool) : Bool := let _ := impugnada; false

/-- Source: Lei 23/2007 [corpo] art. 171 n.ºs 4 and 5 (vigor 2025-08-21). Whoever is the object of a decision under artigo 169 n.º 3
is handed to the police for conduction to the border; if execution is not possible within 48 hours of detention he is brought
before the judge for validation and possible coercion measures. -/
def presenteAoJuiz171 (horasDesdeDetencao : Nat) (executado : Bool) : Bool :=
  decide (48 ≤ horasDesdeDetencao) && !executado

/-! ## Arts. 174, 176 and 177 — airport transit -/

/-- Source: Lei 23/2007 [corpo] art. 174 n.º 1 (vigor 2023-10-29). Airport transit may be requested if a direct flight is not
possible and the transit does not mean a change of airport in the requested State. -/
def podePedirTransito (vooDirectoPossivel mudaDeAeroporto : Bool) : Bool := !vooDirectoPossivel && !mudaDeAeroporto

/-- Source: Lei 23/2007 [corpo] art. 174 n.º 2 (vigor 2023-10-29). The request is communicated never less than two days before
the transit (day numbers). -/
def pedidoTransitoEmTempo (comunicacao transito : Nat) : Bool := decide (comunicacao + 2 ≤ transito)

/-- Source: Lei 23/2007 [corpo] art. 174 n.º 4 (vigor 2023-10-29). The transit starts only with the requested State's
authorisation, or by mere notification if there is no answer within the period binding that State. -/
def transitoPodeIniciar174 (autorizado semRespostaNoPrazo : Bool) : Bool := autorizado || semRespostaNoPrazo

/-- Source: Lei 23/2007 [corpo] art. 174 n.º 6 (vigor 2023-10-29). The PSP sees that the transit operation takes place at most
within 24 hours. -/
def operacaoTransitoEmTempo (horas : Nat) : Bool := decide (horas ≤ 24)

/-- Source: Lei 23/2007 [corpo] art. 174 n.º 7 (vigor 2023-10-29). The person is readmitted immediately if the authorisation was
refused or revoked, if he entered the requested State without authorisation, if the removal or the connecting flight was not
possible, or if the transit was impossible for another reason. -/
def readmissaoImediata (autorizacaoRecusadaOuRevogada entrouSemAutorizacao afastamentoOuVooImpossivel outroMotivo : Bool) : Bool :=
  autorizacaoRecusadaOuRevogada || entrouSemAutorizacao || afastamentoOuVooImpossivel || outroMotivo

inductive Encargo | readmissao | medidasApoioNoEstadoRequerido
  deriving DecidableEq
inductive Entidade | psp
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 174 n.ºs 8 and 9 (vigor 2023-10-29). The costs of readmission and of the support measures taken
by the requested State are borne by the PSP. -/
def quemSuporta (_ : Encargo) : Entidade := .psp

/-- Source: Lei 23/2007 [corpo] art. 176 n.º 2 (vigor 2023-10-29). The decision is communicated within 48 hours, extendable by an
equal period (96 hours) in justified cases. -/
def prazoComunicacaoHoras (prorrogado : Bool) : Nat := if prorrogado then 96 else 48

/-- Source: Lei 23/2007 [corpo] art. 176 n.º 3 (vigor 2023-10-29). If no decision is taken in
that period, the requesting State may start the transit by mere notification. `haDecisao`: a
decision was taken «dentro do prazo»; one taken after it does not prevent the transit. -/
def transitoPorNotificacao (horasDesdePedido : Nat) (prorrogado : Bool) (haDecisao : Bool) : Bool :=
  !haDecisao && decide (prazoComunicacaoHoras prorrogado < horasDesdePedido)

/-- Source: Lei 23/2007 [corpo] art. 177 n.ºs 2 and 3 (vigor 1900-01-01). Support measures; mutual consultations are needed except
for emergency medical treatment (b). -/
inductive Medida
  | receberEEscoltar | tratamentoMedicoUrgencia | alimentacao | documentos | informarPartida | informarIncidente
  deriving DecidableEq

def exigeConsultaPrevia (m : Medida) : Bool := m != .tratamentoMedicoUrgencia

/-- Source: Lei 23/2007 [corpo] art. 177 n.º 4 (vigor 1900-01-01). When transit cannot be assured despite the support, the
requesting State may ask for the measures to go on, and the operation may then take place within 48 hours. -/
def operacaoContinuadaEmTempo (horas : Nat) : Bool := decide (horas ≤ 48)

/-! ## Arts. 193 to 195 — coimas -/

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

structure Quadro where
  min : Cents
  max : Cents

def Quadro.valido (q : Quadro) : Bool := decide (q.min ≤ q.max)
def Quadro.contem (q : Quadro) (x : Cents) : Bool := decide (q.min ≤ x) && decide (x ≤ q.max)

inductive Acesso | zonaInternacionalPorto | bordoEmbarcacao
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 193 n.ºs 1 and 2 (vigor 2023-10-29). Unauthorised (by the GNR) access to the international
zone of the port: 300 to 900 €; to the vessels: 500 to 1000 €. -/
def quadro193 : Acesso → Quadro
  | .zonaInternacionalPorto => ⟨eur 300, eur 900⟩
  | .bordoEmbarcacao => ⟨eur 500, eur 1000⟩

def contraordenacao193 (autorizadoGNR : Bool) (a : Acesso) : Option Quadro :=
  if autorizadoGNR then none else some (quadro193 a)

/-- Source: Lei 23/2007 [corpo] art. 194 (vigor 1900-01-01). Carrying into Portuguese territory a foreign national without valid
travel document or visa, by a carrier or anyone in the course of a professional activity: per person carried, 4000 to 6000 €
for legal persons, 3000 to 5000 € for natural persons. -/
def quadro194 (pessoaColetiva : Bool) : Quadro :=
  if pessoaColetiva then ⟨eur 4000, eur 6000⟩ else ⟨eur 3000, eur 5000⟩

def contraordenacao194 (transportadoraOuProfissional paraTerritorioPortugues semDocumentoOuVisto : Bool) : Bool :=
  transportadoraOuProfissional && paraTerritorioPortugues && semDocumentoOuVisto

/-- Source: Lei 23/2007 [corpo] art. 195 (vigor 2012-10-08). Carrying to a national airport foreign nationals without the airport
transit visa when they need it: per person, 4000 to 6000 € (legal persons), 3000 to 5000 € (natural persons). -/
def quadro195 (pessoaColetiva : Bool) : Quadro :=
  if pessoaColetiva then ⟨eur 4000, eur 6000⟩ else ⟨eur 3000, eur 5000⟩

def contraordenacao195 (transportadoraOuProfissional paraAeroportoNacional semVistoEscala vistoNecessario : Bool) : Bool :=
  transportadoraOuProfissional && paraAeroportoNacional && semVistoEscala && vistoNecessario

/-- The frame for `n` persons carried (the coima is per person). -/
def quadroPorPessoas (q : Quadro) (n : Nat) : Quadro := ⟨n * q.min, n * q.max⟩

theorem quadros_validos :
    (quadro193 .zonaInternacionalPorto).valido = true ∧ (quadro193 .bordoEmbarcacao).valido = true ∧
    (quadro194 true).valido = true ∧ (quadro194 false).valido = true := by decide

theorem coima195_igual_194 (c : Bool) : (quadro195 c).min = (quadro194 c).min ∧ (quadro195 c).max = (quadro194 c).max := by
  cases c <;> simp [quadro195, quadro194]

/-- Legal persons pay more at both ends, but the frames overlap between 4000 and 5000 €. -/
theorem coletiva_acima_e_sobreposicao :
    (quadro194 false).min < (quadro194 true).min ∧ (quadro194 false).max < (quadro194 true).max ∧
    (quadro194 true).contem (eur 4500) = true ∧ (quadro194 false).contem (eur 4500) = true := by decide

end Law.Acts.Lei_23_2007.P003
