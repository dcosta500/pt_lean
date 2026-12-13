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
* Periods in months are counted on `Date` with CC 279 c) (`Law.Prazos.addMonths`): the period ends on the corresponding
  day. Periods in days are counted on day numbers (`Date.toDays`), the day of the event excluded (CC 279 b)), without moving
  the end to a working day; art. 154 uses the CC regime of `Law.Prazos.ccEnd` over a calendar `C`. Hours are counted on
  any common clock.
* "Decorrido" (elapsed) a period is read as: strictly after its last day.
* A minor has not completed 18 years (CC 122).
* Facts the statute leaves to judgment or to another act (family link, fundamented suspicion, "razão atendível",
  conditions of the Blue Card, the notion of serious punishable acts) are `Bool` inputs.
* Where the text does not say what starts a period, the reading is stated at the definition (art. 130 n.º 6, art. 147 n.º 2,
  art. 166).
* The coimas of arts. 193 to 195 are frames in cents.

## Readings
* Art. 117 n.º 5: the extension needs either missing documents or exceptional complexity, and the applicant must be
  informed ("devendo o requerente ser informado"); without the information the period stays at three months.
* Art. 121-D n.ºs 4 and 5: whether the days of suspension count towards the 60 days is not said; both readings are
  given (`decisaoEmPrazo121D`).
* Art. 121-F n.º 2 c): the sentences "isolada ou cumulativamente" are added up; exactly one year does not exceed it.
* Art. 155 n.º 1 c): "de que o Ministério Público ou a pessoa ... não prescindam" is read as: at least one of them does
  not waive the witness.
* Art. 169 n.º 2 a): "infracção passível de pena de prisão não inferior a 1 ano" is read on the maximum abstract
  penalty (what the offence is "passível" of).
* Arts. 161 n.º 2 and 171 n.º 5: the 48 hours run from the detention and are exhausted at hour 48.

## Findings
None. Observations that are not findings are listed below.

## Other results
* `prazo_prorrogado_excede_antecedencia`: art. 174 n.º 2 asks for a request at least two days (48 h) before the transit;
  art. 176 n.º 2 lets the deciding State take 48 h, extendable to 96 h. A request made at the last moment can still be
  undecided at the planned time of the transit when the period is extended.
* `um_mes_vs_30_dias`: art. 121-M n.º 3 lets the applicant work "decorrido um mês" and n.º 5 sets 30 days for the decision;
  a month has 28 to 31 days, so the right to work arises before or after the deadline of the decision depending on the
  start.
* `cliff_na_maioridade`: art. 122 n.º 1 b) is for minors; a person born in Portugal who came back at 12, studies and is
  child of a holder is covered at 17 and, under c) and d), not at 18 (reading of b) as not needing an unbroken stay).
* `deferimento_tacito_nao_antes_de_6_meses`, `prazo117_cabe_no_silencio`: the three-month decision period of art. 117
  n.º 4 and its extension never go beyond the six months after which the silence is a grant.
* `julgamento_adiado_no_maximo`, `adiamento_uma_so_vez`: with art. 154 n.º 1 and art. 155 n.º 1, when the fifth day is an
  open day a trial is never held later than 15 days after the case is received, and only one adjournment is possible.
* Art. 194 does not say, as art. 195 does, "quando dele careçam" for the visa; the text taken literally punishes the
  transport of a person who needs no visa but has no visa. Not a finding: the implicit reading is obvious.
* Art. 121-O n.º 5 speaks of the obligation of reentry "prevista no número anterior", but the reentry obligation is in
  art. 121-N n.º 5; n.º 4 of art. 121-O is about costs. Its n.º 6 speaks of "princípio da repulsão", where
  non-refoulement is meant. Drafting slips, not encodable; the rules are encoded as the context shows.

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

/-- `fim` is not later than `n` days after `inicio` (day numbers; the day of `inicio` is excluded). -/
def emDias (inicio fim n : Nat) : Bool := decide (fim ≤ inicio + n)

theorem not_lt_of_le_date {a b : Date} (h : a ≤ b) : ¬ b < a := Nat.not_lt.mpr h

/-! ## Art. 117 — long-term resident of another Member State -/

/-- Source: Lei 23/2007 [corpo] art. 117 n.º 1 (vigor 2023-10-29). The request is made within three months of the entry
into national territory. -/
def pedido117EmPrazo (entrada pedido : Date) : Bool := emMeses entrada pedido 3

/-- Source: Lei 23/2007 [corpo] art. 117 n.ºs 2 and 3 (vigor 2023-10-29). The request is complete when it comes with the
proof of the conditions, the long-term residence title and a valid travel document (or authenticated copies). -/
def pedido117Completo (provaCondicoes titulo documentoViagem : Bool) : Bool :=
  provaCondicoes && titulo && documentoViagem

/-- Source: Lei 23/2007 [corpo] art. 117 n.ºs 4 and 5 (vigor 2023-10-29). Months allowed for the decision: three, and up
to three more (so six) when the request is incomplete or in exceptional circumstances due to its complexity, and the
applicant is informed. -/
def prazoDecisao117 (incompleto excecional informado : Bool) : Nat :=
  if (incompleto || excecional) && informado then 6 else 3

/-- Source: Lei 23/2007 [corpo] art. 117 n.º 7 (vigor 2023-10-29). Tacit approval: at day `hoje` the six months have
elapsed and no decision was taken within them (`decisao` is the date of the decision, if any). -/
def deferimentoTacito117 (pedido : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  decide (addMonths pedido 6 < hoje) &&
    (match decisao with
     | none => true
     | some d => decide (addMonths pedido 6 < d))

theorem deferimento_tacito_nao_antes_de_6_meses (pedido : Date) (d : Option Date) (hoje : Date)
    (h : hoje ≤ addMonths pedido 6) : deferimentoTacito117 pedido d hoje = false := by
  have := not_lt_of_le_date h
  simp [deferimentoTacito117, this]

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
information or documents is "não inferior a 20 dias". -/
def prazoComplementar121D (dias : Nat) : Bool := decide (20 ≤ dias)

/-- Source: Lei 23/2007 [corpo] art. 121-D n.º 5 (vigor 2023-10-29). The decision is notified in at most 60 days.
`descontaSuspensao` is the reading in which the days of the suspension of n.º 4 do not count; otherwise the days since
the request. -/
def decisaoEmPrazo121D (descontaSuspensao : Bool) (diasDesdePedido diasSuspensao : Nat) : Bool :=
  decide ((if descontaSuspensao then diasDesdePedido - diasSuspensao else diasDesdePedido) ≤ 60)

theorem literal_implica_descontado (d s : Nat) :
    decisaoEmPrazo121D false d s = true → decisaoEmPrazo121D true d s = true := by
  simp [decisaoEmPrazo121D]; omega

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

structure Renovacao121F where
  /-- a) the holder still meets the conditions. -/
  condicoesMantem : Bool
  /-- b) sufficient means of subsistence. -/
  meiosSuficientes : Bool
  /-- c) the prison sentences, in months, for intentional crimes. -/
  penasDolosas : List Nat
  /-- d) no question of public order, security or health. -/
  semQuestaoOrdemPublica : Bool

def somaPenas (l : List Nat) : Nat := l.foldl (· + ·) 0

/-- Source: Lei 23/2007 [corpo] art. 121-F n.º 2 (vigor 2023-10-29). Renewal "só é deferida quando, cumulativamente" the four
conditions hold; c) the sentences, alone or added, do not exceed one year (12 months) of prison. Necessary conditions. -/
def renovacaoPodeSerDeferida (r : Renovacao121F) : Bool :=
  r.condicoesMantem && r.meiosSuficientes && decide (somaPenas r.penasDolosas ≤ 12) && r.semQuestaoOrdemPublica

theorem penas_cumulativas :
    renovacaoPodeSerDeferida ⟨true, true, [7, 7], true⟩ = false ∧
    renovacaoPodeSerDeferida ⟨true, true, [7], true⟩ = true ∧
    renovacaoPodeSerDeferida ⟨true, true, [12], true⟩ = true ∧
    renovacaoPodeSerDeferida ⟨true, true, [13], true⟩ = false := by decide

/-! ## Art. 121-G — EU Blue Card: access to the labour market -/

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 1 (vigor 2023-10-29). In the first 12 months of legal employment the holder
may only do paid activities that meet the conditions of the Blue Card (`cumpreCondicoes`). -/
def atividadeAdmitida121G (mesesEmpregoLegal : Nat) (cumpreCondicoes : Bool) : Bool :=
  !decide (mesesEmpregoLegal < 12) || cumpreCondicoes

/-- Source: Lei 23/2007 [corpo] art. 121-G n.º 2 (vigor 2023-10-29). AIMA may oppose a change (such as of employer)
within 30 days of the communication (day numbers). -/
def oposicao121GEmPrazo (comunicacao oposicao : Nat) : Bool := emDias comunicacao oposicao 30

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

def podeDeslocar121M (jaExerceuMobilidade : Bool) (mesesResidencia : Nat) : Bool :=
  decide (mesesMinimos121M jaExerceuMobilidade ≤ mesesResidencia)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 2 (vigor 1900-01-01). The request is made within 30 days of the entry in
national territory (of the holder, or of each family member for theirs). -/
def pedido121MEmPrazo (entrada pedido : Nat) : Bool := emDias entrada pedido 30

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 3 (vigor 1900-01-01). The applicant may work once a month has elapsed on
the application (day after the corresponding day). -/
def podeTrabalhar121M (pedido hoje : Date) : Bool := decide (addMonths pedido 1 < hoje)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 4 (vigor 1900-01-01). The minimum period for further documents is 10 days
instead of the 20 of artigo 121-D n.º 4. -/
def prazoComplementar121M (dias : Nat) : Bool := decide (10 ≤ dias)

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 5 (vigor 1900-01-01). Days for notifying the decision: 30, and an equal
period (so 60) according to the complexity. -/
def prazoDecisao121M (complexo : Bool) : Nat := if complexo then 60 else 30

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 6 c) (vigor 1900-01-01). Same periods for family members joining after the
card is granted. -/
def prazoDecisaoFamiliar121M (complexo : Bool) : Nat := prazoDecisao121M complexo

/-- Source: Lei 23/2007 [corpo] art. 121-M n.º 6 d) (vigor 1900-01-01). The adapted family regime does not apply to
members who benefit from the Union right of free movement. -/
def regimeFamiliarAplica121M (beneficiaDireitoCirculacaoUE : Bool) : Bool := !beneficiaDireitoCirculacaoUE

theorem um_mes_vs_30_dias :
    (⟨2027, 1, 1⟩ : Date).toDays + 30 < (addMonths ⟨2027, 1, 1⟩ 1).toDays ∧
    (addMonths ⟨2027, 2, 1⟩ 1).toDays < (⟨2027, 2, 1⟩ : Date).toDays + 30 := by decide

/-- Source: Lei 23/2007 [corpo] art. 121-N n.º 1 (vigor 1900-01-01). Mobility may be refused, with proportionality, in the
situations of the refusal of the first request (`situacoesN5`) or if the other State's card expired or was cancelled while
the request was analysed. -/
def podeIndeferirMobilidade (proporcional situacoesN5 cartaoCaducadoOuCancelado : Bool) : Bool :=
  proporcional && (situacoesN5 || cartaoCaducadoOuCancelado)

/-- Source: Lei 23/2007 [corpo] art. 121-N n.ºs 2 and 3 (vigor 1900-01-01). Days to notify a refusal: 30, and exceptionally
an equal period (60) on grounds of complexity. -/
def prazoNotificacaoIndeferimento (complexo : Bool) : Nat := if complexo then 60 else 30

/-- Source: Lei 23/2007 [corpo] art. 121-N n.º 5 (vigor 1900-01-01). When mobility is refused, the other State allows the
reentry of the holder and the family without formalities, even if the card has expired or been cancelled: the duty does not
depend on the state of the card. -/
def reentradaDevida (indeferido cartaoCaducadoOuCancelado : Bool) : Bool :=
  let _ := cartaoCaducadoOuCancelado
  indeferido

theorem reentrada_independe_do_cartao (i c : Bool) : reentradaDevida i c = reentradaDevida i (!c) := rfl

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

/-- Source: Lei 23/2007 [corpo] art. 122 n.º 2 (vigor 2026-09-11). For m) only infractions of the four kinds named count. -/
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

theorem abandono_deve_vs_pode :
    efeitoAbandono .preEscolarOuBasico true = .deve ∧ efeitoAbandono .secundarioOuProfissional true = .pode ∧
    efeitoAbandono .preEscolarOuBasico false = .nenhum ∧ efeitoAbandono .secundarioOuProfissional false = .nenhum := by
  decide

/-- At 17 covered by b); at 18 not covered by any limb (born in Portugal, came back at 12, child of a holder, studying). -/
theorem cliff_na_maioridade :
    dispensaVisto { idade := 17, nascidoEmPortugal := true, filhoDeTitularAR := true, permaneceuEmPortugal := true,
                    frequentaEnsino := true, idadeInicioPermanencia := 12, permanenciaHabitual := true } = true ∧
    dispensaVisto { idade := 18, nascidoEmPortugal := true, filhoDeTitularAR := true, permaneceuEmPortugal := true,
                    frequentaEnsino := true, idadeInicioPermanencia := 12, permanenciaHabitual := true } = false := by
  decide

/-- The limbs for minors do not apply to adults. -/
theorem maior_sem_alineas_de_menor (r : Req122) (h : 18 ≤ r.idade) : r.menor = false := by
  simp [Req122.menor]; omega

/-! ## Art. 124 — minors born in the country -/

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 1 (vigor 2025-10-23). The status of a minor born in Portugal is identical to
that granted to either parent (`e1`, `e2`: their status, if any, as a rank). -/
def estatutoMenorNascido (e e1 e2 : Option Nat) : Bool := e.isSome && (e == e1 || e == e2)

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 5 (vigor 2025-10-23). A minor not born in Portugal but here has a status
identical to that of the person with effective parental responsibility. -/
def estatutoMenorNaoNascido (e eResponsavel : Option Nat) : Bool := e.isSome && e == eResponsavel

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 2 (vigor 2025-10-23). Either parent applies for the title within six months of
the registration of the birth. -/
def pedidoProgenitorEmPrazo (registo pedido : Date) : Bool := emMeses registo pedido 6

/-- Source: Lei 23/2007 [corpo] art. 124 n.º 3 (vigor 2025-10-23). After that period anybody may ask the curator of minors to
step in for the parents. -/
def podeRequererCurador (registo hoje : Date) : Bool := decide (addMonths registo 6 < hoje)

theorem prazo_progenitores_ou_curador (registo d : Date) :
    pedidoProgenitorEmPrazo registo d = !podeRequererCurador registo d := by
  simp only [pedidoProgenitorEmPrazo, emMeses, podeRequererCurador]
  by_cases h : d ≤ addMonths registo 6
  · simp [h, not_lt_of_le_date h]
  · have : addMonths registo 6 < d := Nat.lt_of_not_le h
    simp [h, this]

/-! ## Art. 124-D — intra-corporate transfer: procedure -/

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 3 (vigor 2026-09-11). The renewal is requested at the latest 30 days before the
validity ends (day numbers). -/
def renovacao124DEmTempo (pedido validadeFim : Nat) : Bool := decide (pedido + 30 ≤ validadeFim)

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 5 (vigor 2026-09-11). Missing information is supplied within 10 days. -/
def complemento124DEmPrazo (pedidoComplemento entrega : Nat) : Bool := emDias pedidoComplemento entrega 10

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 6 (vigor 2026-09-11). Days for the decision: 90 for the grant, 30 for the
renewal; half when the host company is certified. -/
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

/-- Source: Lei 23/2007 [corpo] art. 124-D n.º 10 (vigor 2026-09-11). The holder tells AIMA of a change of the conditions
within 15 days (day numbers). -/
def alteracao124DComunicada (alteracao comunicacao : Nat) : Bool := emDias alteracao comunicacao 15

theorem metade_exata :
    prazoDecisao124D false true = 45 ∧ prazoDecisao124D true true = 15 ∧
    prazoDecisao124D false false = 90 ∧ prazoDecisao124D true false = 30 := by decide

/-- A request filed 30 days before expiry and decided within the 30 days is decided in time; if the 10 days of the
documents are not counted, it need not be. -/
theorem renovacao_decidida_a_tempo (pedido validadeFim decisao : Nat)
    (h1 : renovacao124DEmTempo pedido validadeFim = true) (h2 : decisao ≤ pedido + prazoDecisao124D true false) :
    decisao ≤ validadeFim := by
  simp [renovacao124DEmTempo, prazoDecisao124D] at *; omega

theorem renovacao_pode_exceder_com_suspensao :
    ∃ pedido validadeFim decisao : Nat, renovacao124DEmTempo pedido validadeFim = true ∧
      decisao ≤ pedido + prazoDecisao124D true false + 10 ∧ validadeFim < decisao :=
  ⟨100, 130, 140, by decide, by decide, by decide⟩

/-! ## Art. 130 — EU long-term residence title -/

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 2 (vigor 2012-10-08). The title is valid for at least five years (60 months). -/
def validadeMinima130 (emissao fim : Date) : Bool := decide (addMonths emissao 60 ≤ fim)

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 3 (vigor 2012-10-08). Inscription on the "Tipo de título" line. -/
def tipoTitulo130 : String := "Residente UE de longa duração"

/-- Source: Lei 23/2007 [corpo] art. 130 n.ºs 4 and 5 (vigor 2012-10-08). The remark on international protection granted by
another Member State is entered when the holder had that protection. -/
def observacaoProtecaoInternacional (beneficiouNoutroEstado : Bool) : Bool := beneficiouNoutroEstado

/-- Source: Lei 23/2007 [corpo] art. 130 n.º 6 (vigor 2012-10-08). The title is altered as soon as possible and at most within
three months; the text does not say from what, here from the request of the Member State (n.º 5). -/
def alteracao130EmPrazo (pedidoEstado alteracao : Date) : Bool := emMeses pedidoEstado alteracao 3

/-! ## Art. 147 — conduction to the border -/

/-- Source: Lei 23/2007 [corpo] art. 147 n.º 1 (vigor 2023-10-29). A foreign national detained under artigo 146 n.º 1 who, at the
judicial interrogation and informed, says he wants to leave may, by the judge's decision and if duly documented, be handed
to the territorial security force for conduction to the border. -/
def podeSerConduzidoFronteira (detidoNosTermos146 informado declaraQuerSair documentado juizDetermina : Bool) : Bool :=
  detidoNosTermos146 && informado && declaraQuerSair && documentado && juizDetermina

/-- Source: Lei 23/2007 [corpo] art. 147 n.º 2 (vigor 2023-10-29). The ban on entering and staying lasts one year; the text does
not say from when, here from the declaration. -/
def interditoDeEntrada147 (declaracao hoje : Date) : Bool :=
  decide (declaracao < hoje) && decide (hoje ≤ addMonths declaracao 12)

/-! ## Arts. 154 and 155 — trial -/

/-- Source: Lei 23/2007 [corpo] art. 154 n.º 1 (vigor 2026-09-11). The trial is to take place in the five days after the
case is received; last day under CC 279 (calendar `C`, day numbers). -/
def ultimoDiaJulgamento154 (C : Cal) (recebido : Nat) : Nat := ccEnd C recebido 5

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

/-- Source: Lei 23/2007 [corpo] art. 155 n.ºs 1 and 2 (vigor 1900-01-01). The trial may be adjourned only once, to a date not
after the 10th day after the date it should have been held, for a valid ground; limbs a) to c) do not apply to the cases
of artigo 134 n.º 1 f) (`casoF`). -/
def adiamentoPermitido (jaAdiado casoF : Bool) (m : Motivo155) (dataOriginal novaData : Nat) : Bool :=
  !jaAdiado && decide (novaData ≤ dataOriginal + 10) &&
    (match m with
     | .diligenciaOficiosa .. => motivoValido m
     | _ => !casoF && motivoValido m)

theorem ccEff_cinco : ccEff 5 = 5 := by decide

/-- If the fifth day is not a Sunday or holiday, a trial adjourned once is held at the latest 15 days after the case is
received; otherwise the end of each period moves to the next open day (at most `W` days, `W = 64`, each time). -/
theorem julgamento_adiado_no_maximo (C : Cal) (recebido nova : Nat) (c : Bool) (m : Motivo155)
    (h : adiamentoPermitido false c m (ultimoDiaJulgamento154 C recebido) nova = true) :
    (ccOpen C (recebido + 5) = true → nova ≤ recebido + 15) ∧ nova ≤ recebido + 5 + W + 10 := by
  simp [adiamentoPermitido] at h
  have h1 : nova ≤ ultimoDiaJulgamento154 C recebido + 10 := h.1
  have e : ultimoDiaJulgamento154 C recebido = roll (ccOpen C) (recebido + 5) := by
    unfold ultimoDiaJulgamento154 ccEnd; rw [ccEff_cinco]
  have h2 := roll_le (ccOpen C) (recebido + 5)
  refine ⟨fun ho => ?_, ?_⟩
  · have := roll_self (ccOpen C) (recebido + 5) ho
    omega
  · omega

theorem adiamento_uma_so_vez (c : Bool) (m : Motivo155) (a b : Nat) :
    adiamentoPermitido true c m a b = false := by
  simp [adiamentoPermitido]

/-! ## Art. 161 — disobedience -/

/-- Source: Lei 23/2007 [corpo] art. 161 n.º 1 (vigor 2022-08-26). A foreign national who does not leave within the fixed period
is detained and taken to the border post. -/
def deveSerDetidoEConduzido (prazoFixadoTerminou jaSaiu : Bool) : Bool := prazoFixadoTerminou && !jaSaiu

/-- Source: Lei 23/2007 [corpo] art. 161 n.º 2 (vigor 2022-08-26). If the removal or expulsion cannot be carried out within 48
hours of the detention, the judge is told, to decide on keeping the person in a temporary installation centre. -/
def comunicaAoJuiz161 (horasDesdeDetencao : Nat) (executado : Bool) : Bool :=
  decide (48 ≤ horasDesdeDetencao) && !executado

/-! ## Art. 166 — appeal -/

/-- Source: Lei 23/2007 [corpo] art. 166 n.º 1 (vigor 2023-10-29). Appeal to the member of the Government for migration within 30
days (from the decision's notification, which the text does not say; day numbers). -/
def recurso166EmPrazo (decisao interposicao : Nat) : Bool := emDias decisao interposicao 30

/-- Source: Lei 23/2007 [corpo] art. 166 n.º 1 (vigor 2023-10-29). The appeal has "efeito devolutivo": the return can be
carried out while it is pending. -/
def reenvioExecutavel (decidido recursoPendente : Bool) : Bool :=
  let _ := recursoPendente
  decidido

theorem recurso_nao_suspende (d : Bool) : reenvioExecutavel d true = reenvioExecutavel d false := rfl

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

theorem ameaca_exige_n2 (d : Decisao169) (h : d.fundamento = .ameacaGraveAtual)
    (hc : d.condenadoPenaMaximaMeses = none) (hr : d.razoesSeriasActosGraves = false) : reconhecida d = false := by
  simp [reconhecida, h, hc, hr]

/-- Source: Lei 23/2007 [corpo] art. 171 n.ºs 1 and 2 (vigor 2025-08-21). The recognised decision is executed only if artigo 135
is respected and a prior analysis shows that nothing in the Constitution, conventions or law prevents it; a national of a
third State who stays illegally and is the object of a decision under artigo 169 is detained for conduction to the border. -/
def execucaoPermitida171 (art135Respeitado analisePrevia impedimento : Bool) : Bool :=
  art135Respeitado && analisePrevia && !impedimento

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

/-- Source: Lei 23/2007 [corpo] art. 176 n.º 3 (vigor 2023-10-29). If no decision is taken in that period, the requesting State may
start the transit by mere notification. -/
def transitoPorNotificacao (horasDesdePedido : Nat) (prorrogado : Bool) (haDecisao : Bool) : Bool :=
  !haDecisao && decide (prazoComunicacaoHoras prorrogado < horasDesdePedido)

theorem prazo_prorrogado_excede_antecedencia :
    2 * 24 = prazoComunicacaoHoras false ∧ 2 * 24 < prazoComunicacaoHoras true := by decide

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

theorem quadro_por_pessoas_valido (q : Quadro) (n : Nat) (h : q.min ≤ q.max) :
    (quadroPorPessoas q n).min ≤ (quadroPorPessoas q n).max := by
  simp only [quadroPorPessoas]
  exact Int.mul_le_mul_of_nonneg_left h (Int.natCast_nonneg n)

end Law.Acts.Lei_23_2007.P003
