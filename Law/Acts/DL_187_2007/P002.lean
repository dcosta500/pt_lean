import Law.Prazos.Auxiliares

/-!
# DL 187/2007 (pensions of the general regime), part 2: provisional invalidity pension, claims, declarations, payment,
# penalties, transitional rules

## Articles formalized
66 (review of incapacity), 68 (provisional invalidity pension), 69 (when it is not granted), 71 (its amount), 72 (its
start), 76 (claim: places and anticipation), 77 (declarations of the invalidity claimant), 79 (early old-age pensioners
who keep working), 84 (general deadline for declarations), 88 (notification of the grant, withdrawal), 89 (notification
before refusal), 90 (periodicity of payment), 91 (prescription), 92 (coimas), 96 and 97 (guarantee periods under
earlier rules), 101 and 102 (upper limit of pensions and its exception), 105 (convergence of the minimum invalidity
pension), 114 (application in time, sustainability factor).

## Modelling choices and readings
* The act sets no rule for counting its periods. The acts of the procedure that grants the pension
  count in working days (Código do Procedimento Administrativo, artigo 87): the assessment of 68 n.º
  3, the withdrawal and the restitution of 88 n.os 5 and 6, and the hearing of 89 n.º 2 b). The
  periods for the pensioner to act or report outside it (79 n.º 1 and 84) count in consecutive days,
  and an end on a Sunday or holiday passes to the next working day (Código Civil, artigo 279 e)).
  The other reading counts all of them in consecutive days.
* Periods in months and years: `addMonths` keeps the day of the month and, when the target month is
  shorter, uses its last day (3 years from 29 Feb 2020 end on 28 Feb 2023). A term "de N anos a
  contar da data" ends on the anniversary; "after N years" (66 n.º 2) and "elapsed" (69 n.º 1, 91
  n.º 1) therefore mean a date strictly later than the anniversary, and "within" means up to and
  including it. In 91 n.º 1 an anniversary on a Sunday or holiday passes first to the next working
  day (Código Civil, artigos 279 e) and 296, `passaFim`); the other reading: a prescription is a
  duration, and its end does not pass.
* 66: n.º 1 allows a review on the initiative of the institution (no restriction) or of the pensioner; n.º 2 ("só pode
  ser requerida") is read as limiting the pensioner's request only.
* 68: the DB text of n.º 3 appears twice (the 2021 wording and the older wording "exame pelas comissões de verificação
  de incapacidades"); only the first one (the one tied to n.º 2) is modelled. The 30 days of n.º 3 have no stated
  starting point: it is the date the provisional pension is granted (an input date). n.º 4 (automatic attribution
  "pode") grants a power and no condition: not modelled.
* 69: "deliberação anterior ... que não tenha considerado o beneficiário em situação de incapacidade permanente" is an
  optional date (no such deliberation: no block). "Nova verificação ... por agravamento" is an input.
* 71: the minimum guarantee of artigos 44 and 45 depends on tables elsewhere and is a parameter. Art. 70 (provisional
  old-age pension, not in the batch) is mentioned by n.º 2 and appears here only as a kind.
* 76 n.os 2 and 3: the places listed are read as exhaustive. A resident abroad uses the institution provided by the
  applicable international instrument, and only "na sua falta" the CNP or the website.
* 77: the declarations required are listed, not their truthfulness; "aquela a que corresponda maior remuneração" is a
  predicate on the profession declared (ties are not resolved by the text); n.º 2 "mais de 12 meses" is measured with
  `addMonths`.
* 79 n.º 2: the duty to communicate a restart is read as arising for a restart within three years from the date of access
  (including that date); its deadline is the 30 days of artigo 84 (the periodic declarations of artigo 83 are the
  only ones that article excludes from it).
* 79 n.º 1: the duty to stop working is only breached once its last day has passed.
* 88 n.º 6: "desistência só produz efeitos após a sua restituição" is modelled as: the withdrawal takes effect on the
  date of the restitution when sums were received, or on its own date if that is later; the 30 days
  for it are a duty whose breach the text leaves without a stated consequence
  (`restituicaoNoPrazo`). They are read as working days, like the 15 of n.º 5, because the
  restitution is a condition for the withdrawal to take effect in the procedure. The other reading
  takes it as the payment of a debt, in consecutive days.
* 91: a pension is prescribed once five years have elapsed since the date it was put at payment, if the pensioner
  knew; n.º 2 equates suspension for a fault of the beneficiary to being put at payment, without the knowledge
  requirement.
* 92 n.º 2 "elevada para o dobro" doubles both bounds of the frame. n.º 3: late presentation of the declarations of
  78 b) and 81 b) is not an offence. Only the late one ("decorrendo desse facto") moves the new
  values to the date of the presentation; whoever declares within the period of artigo 84 keeps the
  normal date.
* 96 n.º 3: the months with registered remunerations before 1994 are added up and each 12 months is one civil year
  (rounded down). Whether the beneficiary had a guarantee period "em formação" at the entry into force is an input.
* 101: the cap of n.º 1 is read as applying to the parcel P1 in the formula of artigo 33 (the DB text says "pensões
  calculadas nos termos do artigo 34.º"); "esta parcela" of n.º 2 can only be P1 (P2 is never capped). The
  weights `w1`, `w2` are C1, C2 (artigo 33 n.º 1) or C3, C4 (n.º 2). In the case of n.º 3 the pension is P2 (artigo 32).
* 102 n.º 2: "as condições ali previstas" are read as those of artigo 101 n.os 2 and 3, which n.º 1
  names and for which n.º 2 uses the P2 of artigo 32. The other reading takes them as conditions of
  the earlier legislation, to be met besides that test.
* 105: the minimum for a career band is a parameter (tables elsewhere); before 2008 the article says nothing.
* 114 n.º 1 a): "após a sua entrada em vigor" is read as from the day of entry into force on; the
  date is an input. Artigo 115 sets it on the first working day of the month after the publication
  (10 May 2007): 1 June 2007.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None. `sem_garantia_nao_monotona` shows that, taken alone, artigo 101 treats P1 = P2 (neither "P2 superior a P1" nor
"P1 superior a P2") worse than both neighbours; artigo 33 n.º 5 (guarantee of the artigo 32 value when more favourable)
closes it (`com_garantia_igualdade`), so it is not reported.

## Left out
Art. 66 n.º 1 "nos termos da lei" (procedure elsewhere); 68 n.º 4; 76 n.º 1 "sem prejuízo do n.º 2 do artigo 10.º" beyond a
flag; 88 n.º 4 and 89 n.º 4 are modelled only as permissions; the substance of the declarations (77, 79) beyond what is
listed; 90 n.º 2 "condições a estabelecer por despacho"; the content of the formulas of artigos 32 to 34.
-/

namespace Law.Acts.DL_187_2007.P002

open Law
open Law.Prazos (addMonths mesesAntes emFalta fimDiasUteis fimDoPrazo passaFim)

/-! ## Calendar helpers -/

/-- `n` calendar years after `t` (see `addMonths`). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

example : addYears ⟨2020, 2, 29⟩ 3 = ⟨2023, 2, 28⟩ := by decide

/-! ## Art. 66 — review of incapacity -/

/-- Who asks for the review. -/
inductive IniciativaRevisao
  | instituicaoGestora
  | pensionista
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 66 n.os 1 e 2 (vigor 1900-01-01). The institution may subject the invalidity
pensioner to a review at any time; the pensioner may request it only more than three years after the pension was granted,
unless the incapacity has worsened. -/
def revisaoAdmissivel (ini : IniciativaRevisao) (atribuicao pedido : Date) (agravamento : Bool) : Bool :=
  match ini with
  | .instituicaoGestora => true
  | .pensionista => agravamento || decide (addYears atribuicao 3 < pedido)

theorem revisao_pedido_antes_de_3_anos (atribuicao pedido : Date) (h : pedido ≤ addYears atribuicao 3) :
    revisaoAdmissivel .pensionista atribuicao pedido false = false := by
  have : ¬ (addYears atribuicao 3 < pedido) := Nat.not_lt.mpr h
  simp [revisaoAdmissivel, this]

theorem revisao_agravamento_sempre (atribuicao pedido : Date) :
    revisaoAdmissivel .pensionista atribuicao pedido true = true := by
  simp [revisaoAdmissivel]

/-! ## Art. 68 — provisional invalidity pension -/

/-- Source: DL 187/2007 [decreto] art. 68 n.º 1 (vigor 2021-02-26). A provisional invalidity pension depends on the
beneficiary meeting, at the date of the claim, the conditions for the pension (judged on the available elements). -/
def provisoriaN1 (cumpreCondicoesNaDataDoRequerimento : Bool) : Bool := cumpreCondicoesNaDataDoRequerimento

/-- Source: DL 187/2007 [decreto] art. 68 n.º 2 (vigor 2021-02-26). The maximum period of 1095 days of registered
remunerations for temporary incapacity is exhausted. -/
def periodoMaximoEsgotado (diasRegistadosIncapacidadeTemporaria : Nat) : Bool :=
  decide (1095 ≤ diasRegistadosIncapacidadeTemporaria)

/-- Source: DL 187/2007 [decreto] art. 68 n.º 2 (vigor 2021-02-26). Provisional pension when the 1095 days are exhausted
and the incapacity for work persists (before the block of artigo 69, see `provisoriaN2Atribuida`). -/
def provisoriaN2Condicoes (dias : Nat) (incapacidadeMantem : Bool) : Bool :=
  periodoMaximoEsgotado dias && incapacidadeMantem

/-- Source: DL 187/2007 [decreto] art. 68 n.º 3 (vigor 2021-02-26). In the situation of n.º 2 the beneficiary is assessed
ex officio by the commission within 30 working days (from the grant of the provisional pension, an
input date). -/
def avaliacaoOficiosaNoPrazo (atribuicaoProvisoria avaliacao : Date) : Bool :=
  decide (avaliacao ≤ fimDiasUteis atribuicaoProvisoria 30)

example : [14, 15].map (fun d => avaliacaoOficiosaNoPrazo ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
    [true, false] := by decide +kernel

/-! ## Art. 69 — no provisional pension -/

/-- Source: DL 187/2007 [decreto] art. 69 n.os 1 e 2 (vigor 2019-06-15). In the case of artigo 68 n.º 2 there is no
provisional pension when the 1095 days are reached (on `esgotamento`) before one year has elapsed since an earlier
deliberation that did not find permanent incapacity, unless there is a new verification for worsening of health. -/
def bloqueadaPeloArt69 (esgotamento : Date) (deliberacaoAnterior : Option Date) (novaVerificacaoPorAgravamento : Bool) :
    Bool :=
  match deliberacaoAnterior with
  | none => false
  | some d => !novaVerificacaoPorAgravamento && decide (esgotamento ≤ addYears d 1)

/-- Source: DL 187/2007 [decreto] art. 68 n.º 2 (vigor 2021-02-26). The provisional pension of n.º 2 is granted when its
conditions hold and artigo 69 does not block it. -/
def provisoriaN2Atribuida (dias : Nat) (incapacidadeMantem : Bool) (esgotamento : Date)
    (deliberacaoAnterior : Option Date) (agravamento : Bool) : Bool :=
  provisoriaN2Condicoes dias incapacidadeMantem && !bloqueadaPeloArt69 esgotamento deliberacaoAnterior agravamento

theorem art69_agravamento_desbloqueia (e : Date) (d : Option Date) :
    bloqueadaPeloArt69 e d true = false := by
  cases d <;> simp [bloqueadaPeloArt69]

theorem art69_bloqueio_impede_pensao (dias : Nat) (m : Bool) (e : Date) (d : Option Date) (a : Bool)
    (h : bloqueadaPeloArt69 e d a = true) : provisoriaN2Atribuida dias m e d a = false := by
  simp [provisoriaN2Atribuida, h]

/-- Without an earlier negative deliberation the provisional pension is granted exactly when n.º 2 says. -/
theorem art69_sem_deliberacao (dias : Nat) (m : Bool) (e : Date) (a : Bool) :
    provisoriaN2Atribuida dias m e none a = provisoriaN2Condicoes dias m := by
  simp [provisoriaN2Atribuida, bloqueadaPeloArt69]

/-! ## Art. 71 — amount of provisional pensions -/

/-- The provisional pensions of the article. -/
inductive KindProvisoria
  | invalidezN1   -- artigo 68 n.º 1
  | invalidezN2   -- artigo 68 n.º 2
  | velhiceArt70  -- artigo 70 (not in this batch)
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 71 n.os 1 e 2 (vigor 2019-06-15). The provisional pension of artigo 68 n.º 2 is the
social pension of the non-contributory regime; the others are the pension calculated in the general terms on the
available elements, not below the minimum guaranteed by artigos 44 and 45. -/
def montanteProvisoria (k : KindProvisoria) (pensaoSocial calculada minimoGarantido : Cents) : Cents :=
  match k with
  | .invalidezN2 => pensaoSocial
  | .invalidezN1 | .velhiceArt70 => max calculada minimoGarantido

theorem montante_n2_independente (ps c1 m1 c2 m2 : Int) :
    montanteProvisoria .invalidezN2 ps c1 m1 = montanteProvisoria .invalidezN2 ps c2 m2 := rfl

theorem montante_n1_nao_abaixo_minimo (k : KindProvisoria) (hk : k ≠ .invalidezN2) (ps c m : Int) :
    m ≤ montanteProvisoria k ps c m := by
  cases k with
  | invalidezN2 => exact absurd rfl hk
  | invalidezN1 => show m ≤ max c m; omega
  | velhiceArt70 => show m ≤ max c m; omega

/-! ## Art. 72 — start of the provisional pension of artigo 68 n.º 2 -/

/-- Source: DL 187/2007 [decreto] art. 72 (vigor 2019-06-15). The provisional pension of artigo 68 n.º 2 is due from the
day after the day the 1095 days were exhausted. -/
def inicioProvisoriaN2 (diaEmQueSeEsgotou : Date) : Date := Date.addDays diaEmQueSeEsgotou 1

/-! ## Art. 76 — claim -/

/-- Source: DL 187/2007 [decreto] art. 76 n.º 1 (vigor 1900-01-01). The pension is granted only on a claim of the
interested party, except where the pension is promoted ex officio under artigo 10 n.º 2. -/
def atribuicaoPossivel (condicoes requerido promovidaOficiosamente : Bool) : Bool :=
  condicoes && (requerido || promovidaOficiosamente)

/-- Where a claim may be presented. -/
inductive LocalRequerimento
  | centroDistrital      -- centro distrital de segurança social da área de residência
  | centroNacionalPensoes
  | sitioInternet
  | instituicaoInstrumentoInternacional
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 76 n.os 2 e 3 (vigor 1900-01-01). A resident in Portugal may claim at the district
centre of their area of residence, the CNP or the website; a resident abroad at the institution that the applicable
international instruments provide for and, failing that, at the CNP or the website. -/
def localAdmissivel (residenteNoEstrangeiro instrumentoPrevInstituicao daAreaDeResidencia : Bool)
    (l : LocalRequerimento) : Bool :=
  if residenteNoEstrangeiro then
    match l with
    | .instituicaoInstrumentoInternacional => instrumentoPrevInstituicao
    | .centroNacionalPensoes | .sitioInternet => !instrumentoPrevInstituicao
    | .centroDistrital => false
  else
    match l with
    | .centroDistrital => daAreaDeResidencia
    | .centroNacionalPensoes | .sitioInternet => true
    | .instituicaoInstrumentoInternacional => false

/-- Source: DL 187/2007 [decreto] art. 76 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. An old-age pension claim may be presented at most three
months before the date from which the beneficiary wants the pension to start. -/
def requerimentoVelhiceTempestivo (apresentacao inicioDesejado : Date) : Bool :=
  decide (mesesAntes inicioDesejado 3 ≤ apresentacao)

/-- A pension from 31 May may be claimed from 28 February on. -/
example :
    requerimentoVelhiceTempestivo ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    requerimentoVelhiceTempestivo ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

theorem residente_estrangeiro_com_instituicao_so_la (d : Bool) :
    localAdmissivel true true d .centroNacionalPensoes = false ∧
    localAdmissivel true true d .instituicaoInstrumentoInternacional = true := by
  simp [localAdmissivel]

/-! ## Art. 77 — declarations of the invalidity claimant -/

/-- A professional activity of the claimant, with its remuneration (cents). -/
structure Atividade where
  id : Nat
  remuneracao : Cents

/-- Source: DL 187/2007 [decreto] art. 77 n.º 1 (vigor 1900-01-01). The profession declared as the last one is one of the
activities exercised and, when several are exercised simultaneously (even in different social protection systems), the
one with the highest remuneration. -/
def profissaoDeclaradaCorreta (declarada : Atividade) (exercidas : List Atividade) : Prop :=
  declarada ∈ exercidas ∧ ∀ q ∈ exercidas, q.remuneracao ≤ declarada.remuneracao

theorem profissao_unica (p : Atividade) : profissaoDeclaradaCorreta p [p] := by
  simp [profissaoDeclaradaCorreta]

/-- A declaration the claimant must make. -/
inductive Declaracao
  | ultimaProfissao
  | exercicioOutroRegime
  | exercicioOutroSistema
  | remuneracaoOutroSistema
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 77 n.º 2 (vigor 1900-01-01). When remunerations have stopped being registered
for an uninterrupted period of more than 12 months at the date of the claim. -/
def semRegistoMaisDe12Meses (cessacaoDoRegisto requerimento : Date) : Bool :=
  decide (addMonths cessacaoDoRegisto 12 < requerimento)

/-- Source: DL 187/2007 [decreto] art. 77 n.os 1 a 3 (vigor 1900-01-01). Declarations required of an invalidity claimant:
always the last profession (n.º 1) and whether they exercise activity in a regime of a different protection system
(n.º 3), with its remuneration if so; and, after more than 12 months without registered remunerations, whether they
exercise activity covered by another regime (n.º 2). -/
def declaracoesExigidas (semRegistoMaisDe12 exerceOutroSistema : Bool) : List Declaracao :=
  [.ultimaProfissao] ++ (if semRegistoMaisDe12 then [.exercicioOutroRegime] else []) ++
  [.exercicioOutroSistema] ++ (if exerceOutroSistema then [.remuneracaoOutroSistema] else [])

/-! ## Art. 79 — early old-age pensioners -/

/-- The old-age regimes: the two early ones named by artigo 79, and any other. -/
inductive RegimeVelhice
  | flexibilizacao
  | carreirasMuitoLongas
  | outro
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 79 n.º 1 (vigor 2019-06-15). On the day `hoje` the pensioner
is in breach of the duty to stop working in the company or group where they worked at the date of
the claim: the 60 days after the date the grant takes effect have passed. Only the two early regimes
have this duty. -/
def cessacaoEmFalta (regime : RegimeVelhice) (efeitosDoDeferimento hoje : Date)
    (cessacao : Option Date) : Bool :=
  match regime with
  | .outro => false
  | .flexibilizacao | .carreirasMuitoLongas =>
    emFalta (fimDoPrazo efeitosDoDeferimento 60) hoje cessacao

/-- Effects on 1 April 2026: the 60 days end on Sunday, 31 May, and pass to Monday, 1 June. There is
no breach on that day, and there is one on the next, unless the work stopped by then. -/
example :
    [1, 2].map (fun d => cessacaoEmFalta .flexibilizacao ⟨2026, 4, 1⟩ ⟨2026, 6, d⟩ none) =
      [false, true] ∧
    cessacaoEmFalta .flexibilizacao ⟨2026, 4, 1⟩ ⟨2026, 7, 1⟩ (some ⟨2026, 6, 1⟩) = false := by
  decide +kernel

/-- Source: DL 187/2007 [decreto] art. 79 n.º 2 (vigor 2019-06-15). A restart of activity in the same company or group in
the three years following the date of access to the early pension must be communicated to the CNP, with the identity
of the employer. -/
def deveComunicarReinicio (acesso reinicio : Date) : Bool :=
  decide (acesso ≤ reinicio) && decide (reinicio ≤ addYears acesso 3)

/-! ## Art. 84 — general deadline -/

/-- Source: DL 187/2007 [decreto] art. 84 (vigor 1900-01-01). Declarations not covered by the previous article are due
within 30 days after the event. -/
def declaracaoTempestiva (evento apresentacao : Date) : Bool :=
  decide (apresentacao ≤ fimDoPrazo evento 30)

/-- The communication of a restart (79 n.º 2) falls under artigo 84. A restart on 1 May 2026 may be
communicated until Monday, 1 June, because 31 May is a Sunday. -/
example : [1, 2].map (fun d => declaracaoTempestiva ⟨2026, 5, 1⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 88 — notification of the grant -/

/-- An item the notification of the grant must itemise. -/
inductive ElementoComunicacao
  | remuneracoesConsideradas
  | anosCivisComRegisto
  | pensaoEstatutaria
  | complementoSocial
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 88 n.º 2 (vigor 2021-02-26). The notification itemises the remunerations
considered, the number of civil years with relevant registered remunerations, the statutory pension and, when there is
one, the social supplement. -/
def elementosObrigatorios (haComplemento : Bool) : List ElementoComunicacao :=
  [.remuneracoesConsideradas, .anosCivisComRegisto, .pensaoEstatutaria] ++
  (if haComplemento then [.complementoSocial] else [])

/-- Source: DL 187/2007 [decreto] art. 88 n.º 1 (vigor 2021-02-26). The CNP notifies the beneficiary and, if applicable,
the employer of the grant and of the date to which its start refers. -/
def numeroDeNotificados (haEntidadeEmpregadora : Bool) : Nat := if haEntidadeEmpregadora then 2 else 1

/-- Source: DL 187/2007 [decreto] art. 88 n.os 3 e 4 (vigor 2021-02-26). A provisional pension is notified with its
provisional value and the date payment starts; the notification may be electronic when the claim was made through the
segurança social direta. -/
def notificacaoEletronicaPermitida (requerimentoPorSegurancaSocialDireta : Bool) : Bool :=
  requerimentoPorSegurancaSocialDireta

/-- Source: DL 187/2007 [decreto] art. 88 n.º 5 (vigor 2021-02-26). The beneficiary may withdraw the
claim within 15 working days of the notification of the provisional pension. -/
def desistenciaTempestiva (notificacao desistencia : Date) : Bool :=
  decide (desistencia ≤ fimDiasUteis notificacao 15)

/-- Source: DL 187/2007 [decreto] art. 88 n.º 6 (vigor 2021-02-26). The restitution of sums already
received must happen within 30 working days of the notification. -/
def restituicaoNoPrazo (notificacao restituicao : Date) : Bool :=
  decide (restituicao ≤ fimDiasUteis notificacao 30)

/-- Notified on 2 March 2026: 15 working days end on 23 March, and 30 on 14 April. -/
example :
    [23, 24].map (fun d => desistenciaTempestiva ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [14, 15].map (fun d => restituicaoNoPrazo ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 187/2007 [decreto] art. 88 n.os 5 e 6 (vigor 2021-02-26). Date on which a withdrawal
takes effect: the date of the withdrawal, or, when sums had been received, the date of their
restitution if it is later; none if the withdrawal is late or the sums were not restituted. -/
def efeitosDaDesistencia (notificacao desistencia : Date) (recebeuMontantes : Bool) (restituicao : Option Date) :
    Option Date :=
  if desistenciaTempestiva notificacao desistencia then
    if recebeuMontantes then
      restituicao.map fun r => if desistencia < r then r else desistencia
    else some desistencia
  else none

/-- Sums returned on 5 March, before the withdrawal of 10 March, do not bring it forward. -/
example : [5, 20].map (fun d =>
    efeitosDaDesistencia ⟨2026, 3, 2⟩ ⟨2026, 3, 10⟩ true (some ⟨2026, 3, d⟩)) =
      [some ⟨2026, 3, 10⟩, some ⟨2026, 3, 20⟩] := by
  decide +kernel

theorem desistencia_tardia_sem_efeitos (n d : Date) (r : Bool) (x : Option Date)
    (h : desistenciaTempestiva n d = false) : efeitosDaDesistencia n d r x = none := by
  simp [efeitosDaDesistencia, h]

theorem desistencia_sem_restituicao_sem_efeitos (n d : Date) :
    efeitosDaDesistencia n d true none = none := by
  simp only [efeitosDaDesistencia]; split <;> rfl

/-! ## Art. 89 — notification before refusal -/

/-- Content of the notification of artigo 89 n.º 2. -/
structure NotificacaoAudiencia where
  indicaCondicoesEmFalta : Bool
  dataDaNotificacao : Date
  termoDoPrazo : Date
  indicaConsequenciaDoIndeferimento : Bool

/-- Source: DL 187/2007 [decreto] art. 89 n.º 2 (vigor 2021-02-26). The notification states the
missing conditions, a period of not less than 10 working days to respond and prove them, and the
consequence (refusal) of not proving them in time. -/
def notificacaoAudienciaCompleta (n : NotificacaoAudiencia) : Bool :=
  n.indicaCondicoesEmFalta && decide (fimDiasUteis n.dataDaNotificacao 10 ≤ n.termoDoPrazo) &&
    n.indicaConsequenciaDoIndeferimento

/-- Notified on 2 March 2026: the period ends on 16 March at the earliest. -/
example : [15, 16].map (fun d =>
    notificacaoAudienciaCompleta ⟨true, ⟨2026, 3, 2⟩, ⟨2026, 3, d⟩, true⟩) = [false, true] := by
  decide +kernel

/-- Source: DL 187/2007 [decreto] art. 89 n.º 1 (vigor 2021-02-26). When the conditions for the pension are not all met
the institution hears the claimant in the general terms. -/
def audienciaObrigatoria (condicoesReunidas : Bool) : Bool := !condicoesReunidas

/-- Source: DL 187/2007 [decreto] art. 89 n.os 2 c) e 3 (vigor 2021-02-26). The claim is refused (with reasons) if, by the
end of the period, the claimant does not prove the missing conditions or the elements sent do not allow them to be
verified. -/
def pedidoIndeferido (condicoesEmFalta provaSuficienteAteFimDoPrazo : Bool) : Bool :=
  condicoesEmFalta && !provaSuficienteAteFimDoPrazo

/-- Source: DL 187/2007 [decreto] art. 89 n.º 4 (vigor 2021-02-26). The notification of n.º 2 may be electronic when the
claim was made through the segurança social direta. -/
def notificacaoAudienciaEletronicaPermitida (requerimentoPorSegurancaSocialDireta : Bool) : Bool :=
  requerimentoPorSegurancaSocialDireta

theorem audiencia_prazo_curto (n : NotificacaoAudiencia)
    (h : n.termoDoPrazo < fimDiasUteis n.dataDaNotificacao 10) :
    notificacaoAudienciaCompleta n = false := by
  have h' : ¬ fimDiasUteis n.dataDaNotificacao 10 ≤ n.termoDoPrazo := Nat.not_le.mpr h
  simp [notificacaoAudienciaCompleta, h']

/-! ## Art. 90 — payment -/

/-- How often a pension is paid. -/
inductive Periodicidade
  | mensal
  | semestral
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 90 n.º 1 (vigor 2021-02-26). Pensions are paid monthly, or half-yearly when the
value is below 1 % of the IAS (`pensao * 100 < ias`; exactly 1 % is paid monthly). -/
def periodicidade (pensao ias : Cents) : Periodicidade :=
  if pensao * 100 < ias then .semestral else .mensal

/-- Source: DL 187/2007 [decreto] art. 90 n.º 2 (vigor 2021-02-26). Payment by credit to a bank account when the needs of
simplification and modernisation of the services justify it, under conditions set by despacho. -/
def pagamentoPorCreditoEmConta (necessidadesJustificam : Bool) : Bool := necessidadesJustificam

theorem periodicidade_fronteira (ias : Int) (k : Int) (hk : ias = 100 * k) :
    periodicidade k ias = .mensal ∧ periodicidade (k - 1) ias = .semestral := by
  subst hk
  unfold periodicidade
  have h1 : ¬ (k * 100 < 100 * k) := by omega
  have h2 : (k - 1) * 100 < 100 * k := by omega
  exact ⟨if_neg h1, if_pos h2⟩

/-! ## Art. 91 — prescription -/

/-- Source: DL 187/2007 [decreto] art. 91 n.os 1 e 2 (vigor 1900-01-01). Pensions due prescribe in favour of the institution
five years after the date they were put at payment, with the pensioner's knowledge; those
suspended for a default of the beneficiary count as put at payment. The end passes from a Sunday or
holiday. -/
def prescrito (postaAPagamento : Date) (comConhecimento suspensaPorIncumprimento : Bool)
    (hoje : Date) : Bool :=
  (comConhecimento || suspensaPorIncumprimento) &&
    decide (passaFim (addYears postaAPagamento 5) < hoje)

theorem prescricao_suspensao_dispensa_conhecimento (p h : Date) :
    prescrito p false true h = decide (passaFim (addYears p 5) < h) := by
  simp [prescrito]

/-- Put at payment on 8 March 2021: the five years end on Sunday, 8 March 2026. -/
example : [9, 10].map (fun d => prescrito ⟨2021, 3, 8⟩ true false ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-! ## Art. 92 — coimas -/

/-- The offences of the list (alíneas a) to i)). -/
inductive Infracao
  | falsasDeclaracoesArt20n7
  | acumulacaoInvalidezAbsolutaArt61
  | acumulacaoVelhiceArt62n2e3
  | falsasDeclaracoesProfissaoArt77
  | omissaoOuFalsaInicioAtividadeArt78a
  | omissaoOuFalsaCessacaoOuReinicioArt79
  | omissaoOuFalsaOutraPensaoArt80eArt81a
  | falsasDeclaracoesArt78beArt81b
  | omissaoOuFalsaArt82
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 92 n.os 1 e 2 (vigor 2014-01-01). Frame of the coima in cents (minimum, maximum):
50 to 350 euros, doubled when the breach resulted in an undue payment of benefits. The frame is the
same for every alínea, so the offence is not used. -/
def quadroCoima (_ : Infracao) (pagamentoIndevido : Bool) : Cents × Cents :=
  if pagamentoIndevido then (2 * 5000, 2 * 35000) else (5000, 35000)

/-- Source: DL 187/2007 [decreto] art. 92 n.º 3 (vigor 2014-01-01). Presenting the declarations of 78 b) and 81 b) after the
deadline of artigo 84 is not an offence. -/
def constituiContraOrdenacao (i : Infracao) (apenasApresentacaoTardia : Bool) : Bool :=
  !(decide (i = .falsasDeclaracoesArt78beArt81b) && apenasApresentacaoTardia)

/-- Source: DL 187/2007 [decreto] art. 92 n.º 3 (vigor 2014-01-01). For the declarations of
artigos 78 b) and 81 b) only: when one made after the period of artigo 84 changes the amount of the
benefits, the new values are due only from the date of presentation (never earlier than the normal
date). -/
def valoresDevidosDesde (alteraMontante : Bool) (evento dataNormal apresentacao : Date) : Date :=
  if alteraMontante && !declaracaoTempestiva evento apresentacao &&
    decide (dataNormal < apresentacao) then apresentacao else dataNormal

/-- An event of 1 March 2026: declared by 31 March, the new values are due from the event; declared
on 1 April, only from that day. -/
example :
    valoresDevidosDesde true ⟨2026, 3, 1⟩ ⟨2026, 3, 1⟩ ⟨2026, 3, 20⟩ = ⟨2026, 3, 1⟩ ∧
    valoresDevidosDesde true ⟨2026, 3, 1⟩ ⟨2026, 3, 1⟩ ⟨2026, 3, 31⟩ = ⟨2026, 3, 1⟩ ∧
    valoresDevidosDesde true ⟨2026, 3, 1⟩ ⟨2026, 3, 1⟩ ⟨2026, 4, 1⟩ = ⟨2026, 4, 1⟩ := by
  decide +kernel

theorem declaracao_tempestiva_mantem_data (b : Bool) (e n a : Date)
    (h : declaracaoTempestiva e a = true) : valoresDevidosDesde b e n a = n := by
  simp [valoresDevidosDesde, h]

theorem quadros_sobrepoem (i : Infracao) :
    (quadroCoima i false).2 > (quadroCoima i true).1 ∧ (quadroCoima i true).2 = 2 * (quadroCoima i false).2 := by
  simp [quadroCoima]

theorem declaracao_tardia_nao_e_infracao :
    constituiContraOrdenacao .falsasDeclaracoesArt78beArt81b true = false := by
  simp [constituiContraOrdenacao]

theorem valores_nunca_antes_da_data_normal (b : Bool) (e n a : Date) :
    ¬ (valoresDevidosDesde b e n a < n) := by
  unfold valoresDevidosDesde
  split
  · rename_i h
    simp at h
    exact Nat.not_lt.mpr (Nat.le_of_lt h.2)
  · exact Nat.lt_irrefl _

/-! ## Arts. 96 and 97 — guarantee periods under earlier rules -/

/-- Source: DL 187/2007 [decreto] art. 96 n.os 1 a 3 (vigor 1900-01-01). Guarantee period for invalidity and old-age
pensions: the one acquired under earlier rules counts; for a period in formation at the entry into force no contributory
density is required for the years before 1994 (`exigeDensidade`); and otherwise each 12 months with registered
remunerations before 1994 count as one civil year (`anosCivisAntes1994`). -/
def exigeDensidade (prazoEmFormacaoNaEntradaEmVigor : Bool) (ano : Nat) : Bool :=
  !(prazoEmFormacaoNaEntradaEmVigor && decide (ano < 1994))

/-- Source: DL 187/2007 [decreto] art. 96 n.º 3 (vigor 1900-01-01). Civil years counted for the guarantee period from the
months with registered remunerations before 1994, when no guarantee period was acquired under the earlier rule. -/
def anosCivisAntes1994 (mesesComRegistoAntes1994 : Nat) : Nat := mesesComRegistoAntes1994 / 12

/-- Source: DL 187/2007 [decreto] art. 96 n.º 1 (vigor 1900-01-01). The guarantee period is met if it was acquired under
the earlier rules during their validity, or is met under this decree-law. -/
def prazoGarantiaCumprido (adquiridoAoAbrigoDeNormaAnterior cumpridoNesteDecretoLei : Bool) : Bool :=
  adquiridoAoAbrigoDeNormaAnterior || cumpridoNesteDecretoLei

theorem densidade_nunca_antes_de_1994 (ano : Nat) (h : ano < 1994) : exigeDensidade true ano = false := by
  simp [exigeDensidade, h]

theorem densidade_inalterada_depois_de_1994 (f : Bool) (ano : Nat) (h : 1994 ≤ ano) : exigeDensidade f ano = true := by
  simp [exigeDensidade, show ¬ ano < 1994 by omega]

theorem anosCivis_monotono (a b : Nat) (h : a ≤ b) : anosCivisAntes1994 a ≤ anosCivisAntes1994 b := by
  simp only [anosCivisAntes1994]; omega

/-- Source: DL 187/2007 [decreto] art. 97 (vigor 1900-01-01). Artigo 12 of DR 37/90 on the law governing guarantee periods
applies only to claims for retroactive payment of contributions presented up to 31 December 1993. -/
def aplicaArt12DR37_90 (pedidoDePagamentoRetroativo : Date) : Bool :=
  decide (pedidoDePagamentoRetroativo ≤ ⟨1993, 12, 31⟩)

/-! ## Arts. 101 and 102 — upper limit of pensions -/

/-- How P1 is treated. -/
inductive RegraP1
  | semLimiteN2   -- P2 > P1
  | semLimiteN3   -- P1 > P2 and both above 12 IAS: pension per artigo 32
  | limitadoN1    -- P1 limited to 12 IAS
  deriving DecidableEq

/-- Source: DL 187/2007 [decreto] art. 101 n.os 1 a 3 (vigor 1900-01-01). P1 is limited to 12 times the IAS, except when P2
is greater than P1 (n.º 2) and when both P1 and P2 are greater than 12 IAS and P1 is greater than P2 (n.º 3). -/
def regraP1 (ias p1 p2 : Cents) : RegraP1 :=
  if p1 < p2 then .semLimiteN2
  else if 12 * ias < p1 ∧ 12 * ias < p2 ∧ p2 < p1 then .semLimiteN3
  else .limitadoN1

/-- Source: DL 187/2007 [decreto] art. 101 n.º 1 (vigor 1900-01-01). The value of P1 after applying artigo 101. -/
def p1Aplicado (ias p1 p2 : Cents) : Cents :=
  match regraP1 ias p1 p2 with
  | .limitadoN1 => min p1 (12 * ias)
  | _ => p1

/-- Source: DL 187/2007 [decreto] art. 101 n.º 3 (vigor 1900-01-01). The pension times C (so that no division is needed)
for weights `w1`, `w2` of artigo 33: the weighted average with P1 after the limit, or P2 times C in the case of n.º 3
(pension "calculada nos termos do artigo 32.º"). -/
def pensaoVezesC (ias p1 p2 : Cents) (w1 w2 : Nat) : Int :=
  match regraP1 ias p1 p2 with
  | .semLimiteN3 => p2 * (w1 + w2)
  | _ => p1Aplicado ias p1 p2 * w1 + p2 * w2

/-- Artigo 33 n.º 5 (not in this batch, used only to read artigo 101 in context): the value of
artigo 32 (P2) is guaranteed when more favourable. The second condition of that paragraph, that the
value is also higher than the minimum pension, is left out here (it is in `guaranteedPension` of
part 1). -/
def comGarantiaArt33n5 (ias p1 p2 : Cents) (w1 w2 : Nat) : Int :=
  max (pensaoVezesC ias p1 p2 w1 w2) (p2 * (w1 + w2))

theorem limite_so_levantado_nos_casos_2_e_3 (ias p1 p2 : Int) (h : 12 * ias < p1Aplicado ias p1 p2) :
    p1 < p2 ∨ (12 * ias < p1 ∧ 12 * ias < p2 ∧ p2 < p1) := by
  unfold p1Aplicado at h
  unfold regraP1 at h
  by_cases h1 : p1 < p2
  · exact Or.inl h1
  · by_cases h2 : 12 * ias < p1 ∧ 12 * ias < p2 ∧ p2 < p1
    · exact Or.inr h2
    · rw [if_neg h1, if_neg h2] at h
      dsimp only at h
      omega

theorem igualdade_fica_limitada (ias x : Int) : regraP1 ias x x = .limitadoN1 := by
  simp [regraP1]

/-- Taken alone, artigo 101 makes the pension non-monotone in P1 around P1 = P2 > 12 IAS: it falls when P1 reaches P2
and rises again just above. -/
theorem sem_garantia_nao_monotona (ias x : Int) (w1 w2 : Nat) (hx : 12 * ias + 1 < x) (hw : 0 < w1) :
    pensaoVezesC ias (x - 1) x w1 w2 > pensaoVezesC ias x x w1 w2 ∧
    pensaoVezesC ias (x + 1) x w1 w2 > pensaoVezesC ias x x w1 w2 := by
  have e : regraP1 ias x x = .limitadoN1 := igualdade_fica_limitada ias x
  have e1 : regraP1 ias (x - 1) x = .semLimiteN2 := by
    have : x - 1 < x := by omega
    unfold regraP1; rw [if_pos this]
  have e2 : regraP1 ias (x + 1) x = .semLimiteN3 := by
    have a : ¬ (x + 1 < x) := by omega
    have b : 12 * ias < x + 1 ∧ 12 * ias < x ∧ x < x + 1 := by omega
    unfold regraP1; rw [if_neg a, if_pos b]
  have hw' : (0 : Int) < w1 := by omega
  have hm : min x (12 * ias) = 12 * ias := by omega
  have k1 : (12 * ias) * (w1 : Int) < (x - 1) * w1 := Int.mul_lt_mul_of_pos_right (by omega) hw'
  have k2 : (12 * ias) * (w1 : Int) < x * w1 := Int.mul_lt_mul_of_pos_right (by omega) hw'
  have p0 : pensaoVezesC ias x x w1 w2 = (12 * ias) * w1 + x * w2 := by
    simp only [pensaoVezesC, e, p1Aplicado, hm]
  have p1 : pensaoVezesC ias (x - 1) x w1 w2 = (x - 1) * w1 + x * w2 := by
    simp only [pensaoVezesC, e1, p1Aplicado]
  have p2 : pensaoVezesC ias (x + 1) x w1 w2 = x * (w1 + w2) := by
    simp only [pensaoVezesC, e2]
  rw [p0, p1, p2, Int.mul_add]
  omega

/-- With the guarantee of artigo 33 n.º 5 the case P1 = P2 gives P2 times C, so there is no drop. -/
theorem com_garantia_igualdade (ias x : Int) (w1 w2 : Nat) :
    comGarantiaArt33n5 ias x x w1 w2 = x * (w1 + w2) := by
  have e : regraP1 ias x x = .limitadoN1 := igualdade_fica_limitada ias x
  simp only [comGarantiaArt33n5, pensaoVezesC, e, p1Aplicado]
  have : min x (12 * ias) * (w1 : Int) + x * w2 ≤ x * (w1 + w2) := by
    have h1 : min x (12 * ias) ≤ x := Int.min_le_left _ _
    have := Int.mul_le_mul_of_nonneg_right h1 (Int.natCast_nonneg w1)
    rw [Int.mul_add]; omega
  exact Int.max_eq_right this

/-- Source: DL 187/2007 [decreto] art. 102 n.º 1 (vigor 1900-01-01). The principle of limiting updates of pensions above
12 IAS does not apply in the situations of artigo 101 n.os 2 and 3. -/
def excecaoLimitacaoAtualizacoes (ias p1 p2 : Cents) : Bool := decide (regraP1 ias p1 p2 ≠ .limitadoN1)

/-- Source: DL 187/2007 [decreto] art. 102 n.º 2 (vigor 1900-01-01). The exception also covers
pensions calculated and granted under earlier legislation, with the test of artigo 101 n.os 2 and 3
made on the P2 that artigo 32 would give. -/
def excecaoPensaoLegislacaoAnterior (ias p1 p2Art32 : Cents) : Bool :=
  excecaoLimitacaoAtualizacoes ias p1 p2Art32

theorem excecao_iff_limite_levantado (ias p1 p2 : Int) :
    excecaoLimitacaoAtualizacoes ias p1 p2 = true ↔ (p1 < p2 ∨ (12 * ias < p1 ∧ 12 * ias < p2 ∧ p2 < p1)) := by
  unfold excecaoLimitacaoAtualizacoes regraP1
  by_cases h1 : p1 < p2
  · simp [h1]
  · by_cases h2 : 12 * ias < p1 ∧ 12 * ias < p2 ∧ p2 < p1
    · simp [h1, h2]
    · simp only [h1, h2, if_false]
      simp [h2, h1]

/-! ## Art. 105 — convergence of the minimum pension of absolute invalidity -/

/-- Source: DL 187/2007 [decreto] art. 105 (vigor 1900-01-01). The career band (minimum, maximum years) whose minimum
pension is guaranteed to absolute invalidity pensions: 15 to 20 years in 2008 and 2009, 21 to 30 in 2010 and 2011, 40
years from 2012; nothing before 2008. -/
def escalaoGarantido (ano : Nat) : Option (Nat × Nat) :=
  if ano < 2008 then none
  else if ano ≤ 2009 then some (15, 20)
  else if ano ≤ 2011 then some (21, 30)
  else some (40, 40)

/-- Source: DL 187/2007 [decreto] art. 105 (vigor 1900-01-01). The guaranteed minimum for a year, given the table of
minimum pensions by career band. -/
def minimoInvalidezAbsoluta (tabela : Nat → Nat → Cents) (ano : Nat) : Option Cents :=
  (escalaoGarantido ano).map fun b => tabela b.1 b.2

theorem escalao_monotono (a b : Nat) (ha : 2008 ≤ a) (hab : a ≤ b) :
    ∃ x y, escalaoGarantido a = some x ∧ escalaoGarantido b = some y ∧ x.1 ≤ y.1 ∧ x.2 ≤ y.2 := by
  unfold escalaoGarantido
  by_cases h1 : a ≤ 2009 <;> by_cases h2 : a ≤ 2011 <;> by_cases h3 : b < 2008 <;>
    by_cases h4 : b ≤ 2009 <;> by_cases h5 : b ≤ 2011 <;>
    simp [show ¬ a < 2008 by omega, h1, h2, h3, h4, h5] <;> omega

theorem minimo_monotono (tabela : Nat → Nat → Int)
    (ht : ∀ a b c d, a ≤ c → b ≤ d → tabela a b ≤ tabela c d) (a b : Nat) (ha : 2008 ≤ a) (hab : a ≤ b) :
    ∃ u v, minimoInvalidezAbsoluta tabela a = some u ∧ minimoInvalidezAbsoluta tabela b = some v ∧ u ≤ v := by
  obtain ⟨x, y, hx, hy, h1, h2⟩ := escalao_monotono a b ha hab
  exact ⟨_, _, by simp [minimoInvalidezAbsoluta, hx], by simp [minimoInvalidezAbsoluta, hy], ht _ _ _ _ h1 h2⟩

/-! ## Art. 114 — application in time -/

/-- Source: DL 187/2007 [decreto] art. 114 n.º 1 (vigor 1900-01-01). The regime applies to benefits claimed or promoted ex
officio from the entry into force on, and to prestational relations constituted under earlier law that persist, except
where this decree-law itself keeps the earlier law. -/
def aplicaRegime (dataRequerimentoOuOficio entradaEmVigor : Date)
    (constituidaAoAbrigoDeLeiAnterior mantemSeNaVigencia leiAnteriorMantidaPeloDecretoLei : Bool) : Bool :=
  decide (entradaEmVigor ≤ dataRequerimentoOuOficio) ||
  (constituidaAoAbrigoDeLeiAnterior && mantemSeNaVigencia && !leiAnteriorMantidaPeloDecretoLei)

/-- Source: DL 187/2007 [decreto] art. 114 n.os 2 e 3 (vigor 1900-01-01). The sustainability factor does not apply to
pensions whose start date is not later than 31 December 2007, nor to the conversion into old-age pension of an invalidity
pension that started by that date (`inicioDaInvalidez`). -/
def semFatorDeSustentabilidade (inicioPensao : Date) (convolacao : Option Date) : Bool :=
  decide (inicioPensao ≤ ⟨2007, 12, 31⟩) ||
  match convolacao with
  | none => false
  | some inicioDaInvalidez => decide (inicioDaInvalidez ≤ ⟨2007, 12, 31⟩)

theorem convolacao_afasta_fator (inicio : Date) (i : Date) (h : i ≤ ⟨2007, 12, 31⟩) :
    semFatorDeSustentabilidade inicio (some i) = true := by
  simp [semFatorDeSustentabilidade, h]

end Law.Acts.DL_187_2007.P002
