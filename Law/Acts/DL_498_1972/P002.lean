import Law.Prazos.Counting

/-!
# DL 498/1972 (Estatuto da Aposentação), part 2: arts. 77-80, 95, 115, 121, 122, 134-136

## Articles formalized
77 (criminal penalties: suspension and loss of pension), 78 (incompatibilities of retired persons), 79 (pension plus
remuneration, communication duty), 80 (new retirement / division of pension), 95 (appeal board), 115 (time counted
for military reform), 121 (base of military pension), 122 (pension based on another post), 134 and 135 (older
contribution rates), 136 (supplement for campaign / overseas service).

## Units
Money is `Cents`; the statute is in escudos, so 1 escudo = 100 cents (1200$00 = `120000`). Service time is in whole
months (36 years = 432 months). Rates are milli-percent (0,14 % = 140).

## Modelling choices and readings
* 77 n.º 1 points to 76 n.º 2: dismissal suspends the pension for three years (36 months). 77 n.º 2 extends the
  suspension to the duration of a sentence above three years. 77 n.º 3 is encoded as the number of months of pension lost.
  `suspensaoMeses` takes the longer of the two times, so it supposes that the sentence starts with
  the suspension. If it starts later, the suspension ends later, with the sentence.
* 77 n.º 3 «pelo tempo correspondente à suspensão»: read as the suspension of the pension of n.os 1
  and 2 (`mesesPensaoPerdidos`). The other reading is the time of the penalty that the court applied
  (`mesesPensaoPerdidosPena`), as art. 76 n.º 1 does for disciplinary penalties: «por igual tempo».
* 77 n.º 3 is of 1979 and cites arts. 55 n.º 6, 56 n.º 3 and 57 n.º 2 of the Código Penal. In the
  Código Penal of the DB (DL 48/1995), art. 55 has no numbers and art. 56 has only two. The earlier
  codes are not in the DB, so what became of this reference is not checked here.
* 79 n.º 4: the 10 days are a duty to report, outside a procedure, so they are counted by the Código
  Civil (arts. 279 and 296), and an end on a Sunday or holiday passes to the next working day.
  Saturday counts as a working day (`ccEnd`). For functions started on 21 April 2026, the tenth day
  is the holiday of 1 May, and the period ends on Saturday, 2 May. In the other reading (`ccEndR2`),
  Saturday does not count and the period ends on Monday, 4 May.
* 78 n.º 2 "Não podem exercer ... nos termos do número anterior": read as removing the *authorization* exception for
  those retired for incapacity or by compulsory retirement; the "lei especial" exception is left as written in n.º 1.
  The other reading (no exception at all) is `proibidoSemExcecaoN2`; they differ only when a special law permits.
* 78 n.º 3 (what counts as remunerated activity) is the input `contrapartida`: any consideration, in cash or kind,
  whatever the duration or contract type.
* 78 n.º 4: "um ano" is the anniversary of the start (year + 1, same month and day, compared by date key); the
  authorization produces effects strictly before that date.
* 79 n.º 1: pension and remuneration; the pension is kept "no montante correspondente à diferença" when it is higher.
  Total income is thus the larger of the two.
* 80 n.º 4: exact value is a fraction; `pensaoDivididaNum`/`Den` give it, `pensaoDividida` floors (the text does not round).
* 95 n.º 1: the 60 days are working days (CPA art. 87 c)), because the request is an act of an
  administrative procedure and the Estatuto has no rule of its own. In b) they run from the
  notification; the text does not say from when they run in a), so that start is an input.
* 121 n.º 2 "arredondada para a centena de escudos imediatamente superior" is read as the ceiling (a value already a
  multiple of 100$00 stays). The strict reading would add 100$00 to exact multiples.
* 121 n.º 3: the 36th part of the gratificação times the months/12; the exact value is a fraction, floored in `parcelaAereo`.
* 122: "nos últimos dois anos" is read as governing both kinds of post (`opcaoPermitida`); `opcaoPermitidaCivilSemPrazo`
  is the reading where it governs only the comissão normal post.
* 136 n.º 1: 0,14 % of the pension per full 30-day period (the text says the pension "é acrescida"). The pension of 36
  years (`pensao36`) and the 25 % cap base are inputs.

## Findings
None.

## Left out
Art. 51 (referred to by 121 n.º 1), the amount of the fee of 95 n.º 5 (set by portaria; parameter), the portaria of 78 n.º 7.
-/

namespace Law.Acts.DL_498_1972.P002

open Law
open Law.Prazos (pt ccEnd cpaEnd)

/-! ### Art. 77 -/

/-- Source: DL 498/1972 [corpo] art. 77 n.º 1 e 2 (vigor 1979-07-01). Months of suspension of the pension after dismissal (36 months, art. 76 n.º 2), extended to the whole sentence when it is above three years. -/
def suspensaoMeses (penaMeses : Nat) : Nat :=
  if 36 < penaMeses then penaMeses else 36

/-- Source: DL 498/1972 [corpo] art. 77 n.º 3 (vigor 1979-07-01) «pelo tempo correspondente à
suspensão». Months of pension lost when a final conviction applies one of the listed penalties: the
time of the suspension of n.os 1 and 2. -/
def mesesPensaoPerdidos (condenacaoDefinitivaComPenaListada : Bool) (mesesSuspensao : Nat) : Nat :=
  if condenacaoDefinitivaComPenaListada then mesesSuspensao else 0

/-- The other reading of art. 77 n.º 3: the time of the penalty that the court applied. -/
def mesesPensaoPerdidosPena (condenacaoDefinitivaComPenaListada : Bool) (mesesPena : Nat) : Nat :=
  if condenacaoDefinitivaComPenaListada then mesesPena else 0

/-- With a penalty of 12 months, after a dismissal, the pension is lost for 36 months, or for 12. -/
theorem perda_da_pensao_leituras :
    mesesPensaoPerdidos true (suspensaoMeses 12) = 36 ∧ mesesPensaoPerdidosPena true 12 = 12 := by
  decide

/-! ### Art. 78 -/

/-- Source: DL 498/1972 [corpo] art. 78 n.º 1 e 2 (vigor 2014-10-01). Whether paid activity for a public entity is prohibited to a retired person; exceptions are special law and (not for n.º 2 persons) authorization. -/
def atividadeProibida (paraEntidadePublica contrapartida leiEspecial autorizado aposentadoPorIncapacidade penaCompulsiva : Bool) : Bool :=
  paraEntidadePublica && contrapartida &&
    !(leiEspecial || (autorizado && !(aposentadoPorIncapacidade || penaCompulsiva)))

/-- Source: DL 498/1972 [corpo] art. 78 n.º 2 (vigor 2014-10-01). Alternative reading: persons under n.º 2 cannot work even with a special law. -/
def proibidoSemExcecaoN2 (paraEntidadePublica contrapartida leiEspecial autorizado aposentadoPorIncapacidade penaCompulsiva : Bool) : Bool :=
  paraEntidadePublica && contrapartida &&
    !((leiEspecial || autorizado) && !(aposentadoPorIncapacidade || penaCompulsiva))

/-- Source: DL 498/1972 [corpo] art. 78 n.º 4 (vigor 2014-10-01). Exclusive end of the authorization: one year after the start, unless a longer end date is fixed. -/
def fimAutorizacao (inicio : Date) (fimFixado : Option Date) : Date :=
  let umAno : Date := ⟨inicio.y + 1, inicio.m, inicio.d⟩
  match fimFixado with
  | some e => if umAno < e then e else umAno
  | none => umAno

/-- Source: DL 498/1972 [corpo] art. 78 n.º 4 (vigor 2014-10-01). The authorization produces effects on `hoje` (from the start, before the end), given the prior proposal of the competent member of Government. -/
def autorizacaoProduzEfeitos (propostaPrevia : Bool) (inicio hoje : Date) (fimFixado : Option Date) : Bool :=
  propostaPrevia && decide (inicio ≤ hoje) && decide (hoje < fimAutorizacao inicio fimFixado)

/-! ### Art. 79 -/

/-- Source: DL 498/1972 [corpo] art. 79 n.º 1 (vigor 2019-02-01). Pension still paid during authorized public functions: the difference when the pension exceeds the remuneration, otherwise nothing. -/
def pensaoPagaEmFuncoes (pensao remuneracao : Int) : Int :=
  if remuneracao < pensao then pensao - remuneracao else 0

/-- Source: DL 498/1972 [corpo] art. 79 n.º 1 (vigor 2019-02-01). Total received: remuneration plus the pension paid. -/
def totalRecebido (pensao remuneracao : Int) : Int :=
  remuneracao + pensaoPagaEmFuncoes pensao remuneracao

/-- Source: DL 498/1972 [corpo] art. 79 n.º 7 (vigor 2019-02-01). Sporadic or one-off specialised work: the pension is kept and the single payment is received on top. -/
def totalTrabalhoEsporadico (pensao prestacaoUnica : Cents) : Cents :=
  pensao + prestacaoUnica

/-- Source: DL 498/1972 [corpo] art. 79 n.º 4 (vigor 2019-02-01) «no prazo máximo de 10 dias a
contar dos mesmos». Last day to communicate the start or the end of the functions. The communication
of n.º 5 (changes of remuneration) has no period in the text. -/
def prazoComunicacao (data : Date) : Date := Date.ofDays (ccEnd pt data.toDays 10)

/-- Source: DL 498/1972 [corpo] art. 79 n.º 4 e 6 (vigor 2019-02-01). Communication is on time when
made on or before `prazoComunicacao`. -/
def comunicacaoAtempo (evento comunicacao : Date) : Bool :=
  decide (comunicacao ≤ prazoComunicacao evento)

/-- Source: DL 498/1972 [corpo] art. 79 n.º 6 (vigor 2019-02-01). Late or missing communication makes the head of the entity and the retired person jointly and personally liable for the amounts wrongly paid. -/
def respondemSolidariamente (comunicadoAtempo : Bool) : Bool := !comunicadoAtempo

/-- Functions started on 1 May 2025: the tenth day, 11 May, is a Sunday. -/
theorem comunicacao_domingo_passa :
    comunicacaoAtempo ⟨2025, 5, 1⟩ ⟨2025, 5, 12⟩ = true ∧
      comunicacaoAtempo ⟨2025, 5, 1⟩ ⟨2025, 5, 13⟩ = false := by
  decide +kernel

/-! ### Art. 80 -/

/-- Source: DL 498/1972 [corpo] art. 80 n.º 1 (vigor 1993-01-02). The retired person may opt for a new retirement for the new post, unless a special law allows accumulating pensions. -/
def podeOptarNovaAposentacao (direitoInscricaoNovoCargo leiEspecialAcumulacao : Bool) : Bool :=
  direitoInscricaoNovoCargo && !leiEspecialAcumulacao

/-- Source: DL 498/1972 [corpo] art. 80 n.º 2 (vigor 1993-01-02). Service before the first retirement is not counted in the new pension. -/
def tempoParaNovaPensao (tempoNovoCargoMeses : Nat) : Nat := tempoNovoCargoMeses

/-- Source: DL 498/1972 [corpo] art. 80 n.º 4 (vigor 1993-01-02). Numerator of the divided pension: pension at the request times total service capped at 36 years (432 months). -/
def pensaoDivididaNum (pensao : Cents) (tempoTotalMeses : Nat) : Int :=
  pensao * (min tempoTotalMeses 432 : Nat)

/-- Source: DL 498/1972 [corpo] art. 80 n.º 4 (vigor 1993-01-02). Denominator: service counted in the initial pension (months). -/
def pensaoDivididaDen (tempoInicialMeses : Nat) : Int := tempoInicialMeses

/-- Source: DL 498/1972 [corpo] art. 80 n.º 4 (vigor 1993-01-02). Divided pension, floored to the cent (the statute does not round). -/
def pensaoDividida (pensao : Cents) (tempoTotalMeses tempoInicialMeses : Nat) : Cents :=
  pensaoDivididaNum pensao tempoTotalMeses / pensaoDivididaDen tempoInicialMeses

/-- Source: DL 498/1972 [corpo] art. 80 n.º 3 (vigor 1993-01-02) «Nos casos em que o aposentado opte
por manter a primeira aposentação». The division is requested only after the definitive end of the
functions, and is due from day 1 of the month after the request. -/
def divisaoDevidaDesde (mantemPrimeiraAposentacao cessouDefinitivamente : Bool)
    (pedido : Date) : Option Date :=
  if mantemPrimeiraAposentacao && cessouDefinitivamente then
    some (if pedido.m = 12 then ⟨pedido.y + 1, 1, 1⟩ else ⟨pedido.y, pedido.m + 1, 1⟩)
  else none

/-- More service beyond 36 years does not raise the divided pension. -/
theorem pensaoDividida_teto (p : Cents) (t t' i : Nat) (h : 432 ≤ t) (h' : 432 ≤ t') :
    pensaoDividida p t i = pensaoDividida p t' i := by
  unfold pensaoDividida pensaoDivididaNum
  have a : min t 432 = 432 := Nat.min_eq_right h
  have b : min t' 432 = 432 := Nat.min_eq_right h'
  rw [a, b]

/-! ### Art. 95 -/

/-- Source: DL 498/1972 [corpo] art. 95 n.º 1 (vigor 1900-01-01) «no prazo de 60 dias». Whether
something delivered on `entrega` is in time, in working days from `inicio`. -/
def dentroDos60Dias (inicio entrega : Date) : Bool :=
  decide (entrega ≤ Date.ofDays (cpaEnd pt false inicio.toDays 60))

/-- Source: DL 498/1972 [corpo] art. 95 n.º 1 (vigor 1900-01-01). The Caixa may authorize the appeal
board on a reasoned proposal of the services (a) or a justified request of the subscriber (b). Each
is the start of its 60 days (in b, the notification of the result) and the day of delivery. -/
def juntaRecursoAdmissivel (autorizadaPelaCaixa : Bool)
    (propostaFundamentada requerimentoJustificado : Option (Date × Date)) : Bool :=
  autorizadaPelaCaixa &&
    (propostaFundamentada.any (fun p => dentroDos60Dias p.1 p.2) ||
      requerimentoJustificado.any (fun r => dentroDos60Dias r.1 r.2))

/-- Result notified on 2 March 2026: the 60 working days end on 27 May. -/
theorem requerimento_dias_uteis :
    juntaRecursoAdmissivel true none (some (⟨2026, 3, 2⟩, ⟨2026, 5, 27⟩)) = true ∧
      juntaRecursoAdmissivel true none (some (⟨2026, 3, 2⟩, ⟨2026, 5, 28⟩)) = false := by
  decide +kernel

/-- Source: DL 498/1972 [corpo] art. 95 n.º 2 (vigor 1900-01-01). Composition: two Caixa doctors with no previous involvement plus one designated by the requester, who is replaced by the regional health administration's doctor if not designated in the time set. -/
def composicaoValida (medicosCaixa medicosCaixaSemIntervencaoPrevia medicosRequerente medicosARS : Nat) (requerenteDesignouNoPrazo : Bool) : Bool :=
  medicosCaixa = 2 && medicosCaixaSemIntervencaoPrevia = 2 &&
    (if requerenteDesignouNoPrazo then medicosRequerente = 1 && medicosARS = 0
     else medicosRequerente = 0 && medicosARS = 1)

/-- Source: DL 498/1972 [corpo] art. 95 n.º 5 (vigor 1900-01-01). Fee (amount set by portaria, a parameter) is owed by the requester when the decision is unfavourable to them. -/
def taxaJuntaRecurso (taxa : Cents) (decisaoDesfavoravelAoRequerente : Bool) : Cents :=
  if decisaoDesfavoravelAoRequerente then taxa else 0

/-! ### Art. 115 -/

/-- Source: DL 498/1972 [corpo] art. 115 al. a) (vigor 1900-01-01) «aquele em que o militar,
reintegrado por revisão de processo disciplinar, esteve compulsivamente afastado do serviço». Months
counted as subscriber time, on payment of the quotas. -/
def tempoAfastadoContado (quotasLiquidadas reintegradoPorRevisao : Bool)
    (mesesAfastado : Nat) : Nat :=
  if quotasLiquidadas && reintegradoPorRevisao then mesesAfastado else 0

/-- Source: DL 498/1972 [corpo] art. 115 al. b) (vigor 1900-01-01). Months added for officers recruited by legal requirement among higher-education graduates: the normal duration of the course, if they complete 15 years of active service in their corps, on payment of quotas. -/
def acrescimoCurso (quotasLiquidadas recrutadoPorExigenciaLegal : Bool) (duracaoCursoMeses anosServicoAtivoNoQuadro : Nat) : Nat :=
  if quotasLiquidadas && recrutadoPorExigenciaLegal && 15 ≤ anosServicoAtivoNoQuadro then duracaoCursoMeses else 0

/-! ### Art. 121 -/

/-- Source: DL 498/1972 [corpo] art. 121 n.º 2 (vigor 1900-01-01) «com redução a 80%, arredondada
para a centena de escudos imediatamente superior». Submarine-service gratificação `g`, in cents. The
one division is by 100 (the percentage) times 10 000 (100$00 in cents), so nothing is cut before. -/
def gratificacaoImersao (g : Int) : Int := ((g * 80 + 999999) / 1000000) * 10000

/-- 80 % of 125$01 is 100$008, so the result is 200$00. -/
theorem gratificacaoImersao_sem_corte :
    gratificacaoImersao 12501 = 20000 ∧ gratificacaoImersao 12500 = 10000 := by decide

/-- Source: DL 498/1972 [corpo] art. 121 n.º 2 (vigor 1900-01-01). Diver service gratificação counted at the amount of the last post in which the service was provided, without reduction. -/
def gratificacaoMergulhador (g : Cents) : Cents := g

/-- Source: DL 498/1972 [corpo] art. 121 n.º 1 (vigor 1900-01-01). Pension base: the permanent remunerations of the last active post (n.º 2 gratificações included), without prejudice to art. 51. -/
def baseCalculoReforma (remuneracoesPermanentesUltimoPosto gratImersao gratMergulhador : Cents) : Cents :=
  remuneracoesPermanentesUltimoPosto + gratImersao + gratMergulhador

/-- Source: DL 498/1972 [corpo] art. 121 n.º 3 (vigor 1900-01-01). Parcel added to the pension for air service: gratificação (capped at the lowest general-officer amount) over 36 times months/12 (capped at 36 years), floored. -/
def parcelaAereo (gratificacao menorOficialGeneral : Int) (mesesServico : Nat) : Int :=
  (min gratificacao menorOficialGeneral * (min mesesServico 432 : Nat)) / 432

/-- Ceiling rounding in 121 n.º 2 overshoots the exact 80 % by less than 100$00. -/
theorem gratificacaoImersao_limites (g : Int) :
    g * 80 ≤ gratificacaoImersao g * 100 ∧ gratificacaoImersao g * 100 < g * 80 + 1000000 := by
  unfold gratificacaoImersao
  constructor <;> omega

/-- The air-service parcel never exceeds the capped gratificação. -/
theorem parcelaAereo_le (g m : Int) (n : Nat) (h : 0 ≤ g) (hm : 0 ≤ m) :
    parcelaAereo g m n ≤ min g m := by
  unfold parcelaAereo
  have hn : ((min n 432 : Nat) : Int) ≤ 432 := by
    have := Nat.min_le_right n 432
    omega
  have hx : 0 ≤ min g m := by omega
  have h1 : min g m * ((min n 432 : Nat) : Int) ≤ min g m * 432 :=
    Int.mul_le_mul_of_nonneg_left hn hx
  generalize min g m = x at *
  generalize ((min n 432 : Nat) : Int) = k at *
  omega

/-! ### Art. 122 -/

/-- Source: DL 498/1972 [corpo] art. 122 (vigor 1900-01-01). Option for the pension of another post: permanent military officer continuously in a normal-commission post, or a definitive civil post, for the last two years, and the post gives right to retirement. -/
def opcaoPermitida (quadroPermanente : Bool) (mesesContinuos : Nat) (cargoComissaoNormal cargoCivilDefinitivo confereAposentacao : Bool) : Bool :=
  quadroPermanente && 24 ≤ mesesContinuos && (cargoComissaoNormal || cargoCivilDefinitivo) && confereAposentacao

/-- Source: DL 498/1972 [corpo] art. 122 (vigor 1900-01-01). Alternative reading where the two years apply only to the normal-commission post. -/
def opcaoPermitidaCivilSemPrazo (quadroPermanente : Bool) (mesesContinuos : Nat) (cargoComissaoNormal cargoCivilDefinitivo confereAposentacao : Bool) : Bool :=
  quadroPermanente && ((cargoComissaoNormal && 24 ≤ mesesContinuos) || cargoCivilDefinitivo) && confereAposentacao

/-- The two readings of art. 122 differ exactly for a definitive civil post held less than 24 months. -/
theorem leituras_122_diferem :
    opcaoPermitida true 6 false true true = false ∧
    opcaoPermitidaCivilSemPrazo true 6 false true true = true := by decide

/-! ### Arts. 134 and 135 -/

/-- Source: DL 498/1972 [corpo] art. 134 (vigor 1900-01-01). Contribution rate (milli-percent): stays at 5 % for subscribers registered before 1954-10-01 whose base remuneration does not exceed 1200$00 per month; otherwise the general rate. -/
def quotaAnterior (inscricao : Date) (remuneracaoBaseMensal : Cents) (taxaGeral : Rate) : Rate :=
  if inscricao < ⟨1954, 10, 1⟩ && remuneracaoBaseMensal ≤ 120000 then 5000 else taxaGeral

/-- Source: DL 498/1972 [corpo] art. 135 (vigor 1900-01-01). Reserve military continue to pay, when due, the 4 % quota (milli-percent) for service before the date the rate was raised, if the pension was definitively fixed before that date; otherwise no such quota. -/
def quotaReservaAnterior (devido : Bool) (dataElevacao pensaoFixadaEm servicoAte : Date) : Option Rate :=
  if devido && pensaoFixadaEm < dataElevacao && servicoAte < dataElevacao then some 4000 else none

/-! ### Art. 136 -/

/-- Source: DL 498/1972 [corpo] art. 136 n.º 1 (vigor 1979-07-01). Number of full 30-day periods of campaign or overseas service before the quota obligation. -/
def periodos30 (diasServico : Nat) : Nat := diasServico / 30

/-- Source: DL 498/1972 [corpo] art. 136 n.º 1 e 2 (vigor 1979-07-01). Supplement: 0,14 % of the pension per period, limited to 25 % of the remuneration considered. -/
def acrescimoCampanha (pensao remuneracaoConsiderada : Cents) (diasServico : Nat) : Cents :=
  min (pensao * 140 * (periodos30 diasServico : Nat) / 100000) (remuneracaoConsiderada * 25 / 100)

/-- Source: DL 498/1972 [corpo] art. 136 n.º 2 (vigor 1979-07-01). Total pension: pension plus supplement, not above the pension for 36 years of service. -/
def pensaoComAcrescimo (pensao remuneracaoConsiderada pensao36 : Cents) (diasServico : Nat) : Cents :=
  min (pensao + acrescimoCampanha pensao remuneracaoConsiderada diasServico) pensao36

/-- The supplement never exceeds 25 % of the remuneration. -/
theorem acrescimo_teto (p r : Cents) (d : Nat) : acrescimoCampanha p r d ≤ r * 25 / 100 := by
  unfold acrescimoCampanha
  exact Int.min_le_right _ _

/-- The total pension never exceeds the 36-year pension. -/
theorem pensaoComAcrescimo_teto (p r m : Cents) (d : Nat) : pensaoComAcrescimo p r m d ≤ m := by
  unfold pensaoComAcrescimo
  exact Int.min_le_right _ _

/-- With total income 79 n.º 1: never less than the remuneration nor the pension. -/
theorem totalRecebido_max (p r : Int) : totalRecebido p r = max p r := by
  unfold totalRecebido pensaoPagaEmFuncoes
  rw [Int.max_def]
  split <;> split <;> omega

end Law.Acts.DL_498_1972.P002
