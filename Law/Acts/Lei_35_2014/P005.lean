import Law.Civil.GeralObrigacoes

/-!
# Lei n.º 35/2014 (LTFP), annex — batch 005: collective representation and collective bargaining

## Articles formalized
317, 318 (protection of representatives), 321, 323, 331, 333, 334, 335, 336 (workers' committees), 341, 343, 344,
346-A, 346-B (union activity at the workplace), 349, 351, 352, 354, 360, 364, 368, 370, 371, 372 (collective
bargaining and collective agreements). Nothing is triaged.

## Modelling choices
* Periods in months and years use `Law.Date` and `addMonths` (Código Civil, artigo 279.º c)).
* Periods in days use day indices (`Dia`, a `Nat`): the article gives the number of days and the starting event; the
  event day is not counted, so the last day is `start + n`. These articles do not say whether plain "dias" are
  calendar or working days; the index is in whichever count applies. "Dias úteis" are indices of working days and are
  named so. An article that mixes the two never compares them.
* Judgments ("probabilidade séria", "grave prejuízo", "dúvidas fundadas", "circunstâncias excecionais") are `Bool`
  inputs. Hours that need halving are counted in half-hours, days that can be split in half-days.

## Readings
* Art. 321 n.º 1: "não pode exceder … três a cinco" mixes a cap and a range. `comissaoValida` uses only the upper end;
  `comissaoNaGama` also treats the lower end as a minimum.
* Art. 331 n.ºs 4–5 (coordinating committee) give 15 days without a starting event, and n.º 6 gives the ministry 10 days
  without one; they are counted from the meeting that constituted or elected the committee and from the request.
* Art. 333 n.º 3 sends back to n.º 1, whose eight days run "a contar da publicação". After the 180 days of n.º 2 those
  eight days are always over (`art333_prazo_literal_impossivel`), so the natural reading is eight new days counted from
  the end of the 180. Both are given (`renovado`).
* Art. 346-A n.º 1 a) and b): the 10 and 6 working days are read as a limit for each person.
* Art. 360 n.º 3: "falta de resposta ou de contraproposta … nos termos do número anterior" is read as no conforming
  answer; under n.º 2 a full, reasoned refusal is an answer.
* Art. 368 n.º 2: the third revision is counted since the original or the last consolidated text.
* Art. 371 n.º 3: "durante o prazo mínimo de um ano" has no start; counted from the disaffiliation or from the entry
  into force (`LeituraAno`).
* Art. 372: "até ao termo … e, no mínimo, durante 12 meses" is the later of the two dates.

## Findings
1. Art. 341 n.º 2, apparently wrong cross-reference (`art341_leituras_divergem_iff`; depends on reading n.º 2 as
   restrictive, which n.ºs 2 b) and 3 suggest). N.º 1 a) lets the union's competent body and the
   union delegate convene meetings outside working hours, with no special condition. N.º 2 says that "Para efeitos do
   n.º 1 do artigo anterior" they may do so only "Excecionalmente". Art. 340 n.º 1 is about union activity in general, not
   about meetings; taken literally it covers every union meeting and contradicts n.º 1 a). The conflict disappears if
   the reference is read as "alínea b) do número anterior" (meetings during working hours). The repealed regime supports
   that: Lei 59/2008 [anexo2] artigo 247 n.º 1 had the same words "Para efeitos do n.º 2 do artigo 331.º do Regime",
   and that n.º 2 was the rule on meetings during working hours.
2. Art. 364 n.º 5, "e" that may be meant as "ou" (`art364_cumulativo_limiar_inutil`, `art364_juntar_prejudica`).
   Depends on reading "e" as cumulative; the cumulative reading is coherent (5 % plus coverage of every area), only
   its 2,5 % is dead, and n.º 5 ("ainda") adds a route without taking away n.º 1. Unions
   presenting a joint proposal must "em conjunto" meet "os critérios das alíneas b) e c) do n.º 1 do artigo 349.º". If
   both are required, the 2,5 % of c) never matters, because b) already asks for 5 %, and a union that has legitimacy
   alone under b) may be part of a joint proposal that lacks it (the union can still conclude an agreement by itself,
   n.º 1: the joint route is only stricter, nothing is taken away). The oddity disappears if either criterion is enough. The
   repealed Lei 59/2008 [anexo] artigo 347 n.º 4 said "ii) ou iii)" for the same two criteria.

Noted, not claimed as findings:
* Art. 371 n.º 1 covers those affiliated "no momento do início do processo negocial" and those who
  join "durante o período de vigência"; someone who joins in between is in neither group
  (`art371_janela_sem_cobertura`). Depends on the reading: if art. 370 n.º 2, which covers the
  affiliates with no condition of date, applies by itself, there is no gap. If art. 371 n.º 1 says
  which affiliation counts for it, the interval stays outside that rule, but art. 370 n.º 3
  ("restantes trabalhadores") still covers the worker, «salvo oposição expressa do trabalhador não
  sindicalizado ou de associação sindical interessada […], relativamente aos seus filiados». The
  worker of the interval is affiliated, so the opposition that may leave them uncovered is that of
  their own union, not that of the «trabalhador não sindicalizado».
* Art. 370 n.º 6 gives no tie-break of its own (`art370_supletivo_empate`). Depends on the reading:
  the Código do Trabalho applies by art. 4 n.º 1 ("nomeadamente", a)), and its art. 482 n.º 3
  prefers the most recent publication; if that does not extend to this case, a tie is left open. The
  worker can avoid it by choosing the agreement (n.º 5).

## Left out
* Art. 336 n.ºs 1 and 4: the communication and cancellation, with no period; only their effect in time is here.
* Art. 343 n.º 5 (seek consensus), art. 349 n.ºs 5–6, art. 351 n.ºs 4, 6 and 8 (reasons, minutes, adapted procedure).
* Art. 341 n.º 4: the procedure of the Código do Trabalho is one `Bool` input.
* Art. 368 n.ºs 2 (end) and 6: prevalence of the consolidated text, return of documents.
-/

namespace Law.Acts.Lei_35_2014.P005

open Law.Civil.GeralObrigacoes (addMonths)

/-- Index of a day; see the module header. (A notation, so that `omega` sees `Nat`.) -/
local notation "Dia" => Nat

def maxData (a b : Date) : Date := if a ≤ b then b else a
def minData (a b : Date) : Date := if a ≤ b then a else b

/-! ## Art. 317: disciplinary procedure and dismissal -/

/-- Source: Lei 35/2014 [anexo] art. 317 n.ºs 1–2 (vigor 1900-01-01). Access to places and activities stays guaranteed,
within the normal exercise of the representative functions, to an elected representative who is preventively suspended
and to a member targeted by proceedings (disciplinary, civil or criminal) for abusive exercise of those rights. -/
def acessoGarantido (eleitoSuspenso processoPorExercicioAbusivo noExercicioNormal : Bool) : Bool :=
  (eleitoSuspenso || processoPorExercicioAbusivo) && noExercicioNormal

/-- Relation of a worker with the governing bodies ("corpos sociais") of a union on the day of the dismissal. -/
structure CorposSociais where
  candidato : Bool
  emFuncoes : Bool
  /-- day on which past functions ended, if any -/
  cessou : Option Date

/-- Source: Lei 35/2014 [anexo] art. 317 n.º 3 (vigor 1900-01-01). Dismissal is presumed to lack just cause for a
candidate, for who holds office, and for who left office less than three years before. -/
def presumeSemJustaCausa (c : CorposSociais) (despedimento : Date) : Bool :=
  c.candidato || c.emFuncoes ||
    match c.cessou with
    | some f => decide (despedimento < addMonths f 36)
    | none => false

/-- Source: Lei 35/2014 [anexo] art. 317 n.º 4 (vigor 1900-01-01). Injunction suspending the dismissal of a union
representative or member of a workers' committee: `some b` says whether it must be granted under this rule, `none` that
this rule does not apply (other worker, or no injunction requested). -/
def suspensaoDecretada (representanteSindical membroComissao requerida probabilidadeSeriaJustaCausa : Bool) :
    Option Bool :=
  if (representanteSindical || membroComissao) && requerida then some (!probabilidadeSeriaJustaCausa) else none

/-- Source: Lei 35/2014 [anexo] art. 317 n.º 5 (vigor 1900-01-01). Actions on the dismissal of the workers of n.º 4 are
urgent. -/
def acaoUrgente (representanteSindical membroComissao : Bool) : Bool := representanteSindical || membroComissao

inductive Escolha317 | reintegracao | indemnizacao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 317 n.º 6 (vigor 1900-01-01). After an unlawful dismissal the member of a
representative structure chooses: `none` is reinstatement, `some` the compensation, which is the amount computed under the
law or the collective agreement (`calculada`) but never less than six months of base pay. -/
def reparacao (e : Escolha317) (calculada remBaseMensal : Cents) : Option Cents :=
  match e with
  | .reintegracao => none
  | .indemnizacao => some (max calculada (6 * remBaseMensal))

/-- When the six-month floor decides. The general rule (artigo 301.º n.º 2) gives 15 to 45 days of pay for each year or
fraction, and one day is 1/30 of the month (artigo 155.º n.º 3), so six months are 180 days of pay. Up to three years of
service the floor is above the general amount whatever the court fixes; from twelve years on it never is. -/
theorem art317_minimo_decisivo (dias anos : Nat) (h1 : 15 ≤ dias) (h2 : dias ≤ 45) :
    (anos ≤ 3 → dias * anos < 180) ∧ (12 ≤ anos → 180 ≤ dias * anos) := by
  constructor
  · intro h; have := Nat.mul_le_mul h2 h; omega
  · intro h; have := Nat.mul_le_mul h1 h; omega

/-! ## Art. 318: change of workplace -/

/-- Position of a worker towards a representative structure on the day of the change of workplace. -/
structure Representante where
  eleito : Bool
  candidato : Bool
  /-- end of the last term of office, if it has ended -/
  fimMandato : Option Date

/-- Source: Lei 35/2014 [anexo] art. 318 n.º 1 (vigor 1900-01-01). Protected: elected members, candidates, and former
members until two years after the end of the term. -/
def protegido318 (r : Representante) (mudanca : Date) : Bool :=
  r.eleito || r.candidato ||
    match r.fimMandato with
    | some f => decide (mudanca ≤ addMonths f 24)
    | none => false

/-- Source: Lei 35/2014 [anexo] art. 318 n.ºs 1–2 (vigor 1900-01-01). This article does not bar the change when the worker
is not protected, when there are both express agreement and hearing of the structure, or when the change results from a move
of the service's premises or from legal rules applying to all its workers. -/
def mudancaNaoVedada (r : Representante) (mudanca : Date)
    (acordoExpresso audicaoEstrutura mudancaInstalacoes normaLegalGeral : Bool) : Bool :=
  !protegido318 r mudanca || (acordoExpresso && audicaoEstrutura) || mudancaInstalacoes || normaLegalGeral

/-- The two protections after leaving office do not end together: whatever the day `f` on which a union officer leaves,
thirty months later a dismissal is still presumed unjustified (art. 317), but art. 318 no longer bars moving the worker
without agreement. -/
theorem art317_318_janelas (f : Date) :
    presumeSemJustaCausa ⟨false, false, some f⟩ (addMonths f 30) = true ∧
    mudancaNaoVedada ⟨false, false, some f⟩ (addMonths f 30) false false false false = true := by
  have h1 := Law.Civil.GeralObrigacoes.addMonths_strict f (show 30 < 36 by decide)
  have h2 := Law.Civil.GeralObrigacoes.addMonths_strict f (show 24 < 30 by decide)
  have h3 : ¬ addMonths f 30 ≤ addMonths f 24 := Nat.not_le.mpr h2
  simp [presumeSemJustaCausa, mudancaNaoVedada, protegido318, h1, h3]

/-! ## Art. 321: size of the committees -/

/-- Source: Lei 35/2014 [anexo] art. 321 n.º 1 a)–e) (vigor 1900-01-01). Lower and upper end of the number of members of the
workers' committee, by number of workers of the public employer (a single number is given twice). -/
def gamaComissao (trabalhadores : Nat) : Nat × Nat :=
  if trabalhadores < 50 then (2, 2)
  else if trabalhadores ≤ 200 then (3, 3)
  else if trabalhadores ≤ 500 then (3, 5)
  else if trabalhadores ≤ 1000 then (5, 7)
  else (7, 11)

/-- Source: Lei 35/2014 [anexo] art. 321 n.º 1 (vigor 1900-01-01). "não pode exceder" read as a cap only. -/
def comissaoValida (trabalhadores membros : Nat) : Prop := membros ≤ (gamaComissao trabalhadores).2

/-- Source: Lei 35/2014 [anexo] art. 321 n.º 1 (vigor 1900-01-01). Other reading: where the law writes a range ("três a
cinco"), the lower end is also a minimum. -/
def comissaoNaGama (trabalhadores membros : Nat) : Prop :=
  comissaoValida trabalhadores membros ∧ (200 < trabalhadores → (gamaComissao trabalhadores).1 ≤ membros)

/-- Source: Lei 35/2014 [anexo] art. 321 n.ºs 2–3 (vigor 1900-01-01). Subcommittee: exactly one member in units with fewer
than 50 workers, at most three up to 200, at most five above. -/
def subcomissaoValida (trabalhadores membros : Nat) : Prop :=
  if trabalhadores < 50 then membros = 1
  else if trabalhadores ≤ 200 then membros ≤ 3
  else membros ≤ 5

/-- Source: Lei 35/2014 [anexo] art. 321 n.º 4 (vigor 1900-01-01). Coordinating committee: no more members than the
committees it coordinates, and no more than 11. -/
def coordenadoraValida (comissoesCoordenadas membros : Nat) : Prop := membros ≤ comissoesCoordenadas ∧ membros ≤ 11

/-- The cap never falls when the employer grows. -/
theorem art321_limite_monotono {a b : Nat} (h : a ≤ b) : (gamaComissao a).2 ≤ (gamaComissao b).2 := by
  unfold gamaComissao
  repeat' split
  all_goals first | omega | (simp only []; omega)

/-- If the ranges also set a minimum, only one size is valid on both sides of 500 workers, and only one on both sides of
1 000: any other committee becomes irregular when the employer crosses the threshold. -/
theorem art321_tamanho_comum (m : Nat) :
    (comissaoNaGama 500 m ∧ comissaoNaGama 501 m ↔ m = 5) ∧
    (comissaoNaGama 1000 m ∧ comissaoNaGama 1001 m ↔ m = 7) := by
  simp [comissaoNaGama, comissaoValida, gamaComissao]; omega

/-! ## Art. 323: monthly hours credit -/

inductive Estrutura | subcomissao | comissao | coordenadora
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 323 n.ºs 1–2 (vigor 1900-01-01). Monthly credit of one member, in half-hours: 8, 25 and
20 hours, cut to half in services with fewer than 50 workers (4, 12,5 and 10 hours). -/
def creditoMeiasHoras (e : Estrutura) (trabalhadores : Nat) : Nat :=
  let base := match e with
    | .subcomissao => 16
    | .comissao => 50
    | .coordenadora => 40
  if trabalhadores < 50 then base / 2 else base

/-- Source: Lei 35/2014 [anexo] art. 323 n.º 3 (vigor 1900-01-01). Valid redistribution inside the workers' committee (one
entry for each member, in half-hours): more than 1 000 workers, unanimous decision, total equal to the sum of the
credits of all members, nobody above 40 hours. -/
def redistribuicaoValida (trabalhadores : Nat) (unanimidade : Bool) (quotas : List Nat) : Prop :=
  1000 < trabalhadores ∧ unanimidade = true ∧
  quotas.sum = creditoMeiasHoras .comissao trabalhadores * quotas.length ∧ ∀ q ∈ quotas, q ≤ 80

/-- Source: Lei 35/2014 [anexo] art. 323 n.ºs 4–5 (vigor 1900-01-01). Absence of `h` half-hours in a month covered by the
credit. A member of several structures has the credit of one of them, never the sum; above it normal work is due.
`quota` is the member's share in a valid redistribution of n.º 3, if any. -/
def cobertoPeloCredito (estruturas : List Estrutura) (trabalhadores : Nat) (quota : Option Nat) (h : Nat) : Prop :=
  ∃ e ∈ estruturas, h ≤ match e, quota with
    | .comissao, some q => q
    | e, _ => creditoMeiasHoras e trabalhadores

/-- How far the hours can be concentrated: in a valid redistribution at least five members in every eight keep some
credit (seven in a committee of eleven). -/
theorem art323_concentracao (n : Nat) (u : Bool) (qs : List Nat) (h : redistribuicaoValida n u qs) :
    5 * qs.length ≤ 8 * (qs.filter (0 < ·)).length := by
  obtain ⟨hn, -, hs, hq⟩ := h
  have hc : creditoMeiasHoras .comissao n = 50 := by
    have : ¬ n < 50 := by omega
    simp [creditoMeiasHoras, this]
  rw [hc] at hs
  have key : ∀ l : List Nat, (∀ q ∈ l, q ≤ 80) → l.sum ≤ 80 * (l.filter (0 < ·)).length := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons a t ih =>
      intro hl
      have h1 := hl a (by simp)
      have h2 := ih (fun q hq => hl q (by simp [hq]))
      by_cases ha : 0 < a
      · simp only [List.sum_cons, List.filter_cons, ha, decide_true, if_true, List.length_cons]; omega
      · simp only [List.sum_cons, List.filter_cons, ha, decide_false, if_false, Bool.false_eq_true]; omega
  have := key qs hq
  omega

/-! ## Arts. 331, 333–336: registration, legality review and extinction of the committees -/

/-- Requests for registration, in the order of n.ºs 2 to 5. -/
inductive PedidoRegisto | constituicaoCT | eleicaoCT | constituicaoCC | eleicaoCC
  deriving DecidableEq

inductive Requerente | comissaoEleitoral | comissoesParticipantes
  deriving DecidableEq

inductive Documento
  | estatutos | listasConcorrentes | ataApuramentoGlobal | atasMesasVoto | ataReuniao | registoVotantes
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 331 n.ºs 2–5 (vigor 1900-01-01). Who must request the registration: the electoral
committee (workers' committee and subcommittees), or the committees that took part in the constitution or election
(coordinating committee). -/
def requerente331 : PedidoRegisto → Requerente
  | .constituicaoCT | .eleicaoCT => .comissaoEleitoral
  | .constituicaoCC | .eleicaoCC => .comissoesParticipantes

/-- Source: Lei 35/2014 [anexo] art. 331 n.ºs 2–5 (vigor 1900-01-01). Documents that go with each request. -/
def documentos331 : PedidoRegisto → List Documento
  | .constituicaoCT => [.estatutos, .ataApuramentoGlobal, .atasMesasVoto, .registoVotantes]
  | .eleicaoCT => [.listasConcorrentes, .ataApuramentoGlobal, .atasMesasVoto, .registoVotantes]
  | .constituicaoCC => [.estatutos, .ataReuniao, .registoVotantes]
  | .eleicaoCC => [.listasConcorrentes, .ataReuniao, .registoVotantes]

/-- Source: Lei 35/2014 [anexo] art. 331 n.ºs 2–5 (vigor 1900-01-01). The request is in order: right applicant, all the
documents, within 15 days of the counting of the votes (workers' committee) or, for the coordinating committee, where the
law names no start, of the meeting that constituted or elected it. -/
def pedidoEmOrdem (p : PedidoRegisto) (quem : Requerente) (juntos : List Documento)
    (apuramento reuniao pedido : Dia) : Prop :=
  quem = requerente331 p ∧ (∀ d ∈ documentos331 p, d ∈ juntos) ∧
  pedido ≤ (match requerente331 p with
    | .comissaoEleitoral => apuramento
    | .comissoesParticipantes => reuniao) + 15

/-- Source: Lei 35/2014 [anexo] art. 331 n.ºs 1 and 6 (vigor 1900-01-01). The ministry responsible for public
administration registers within 10 days (counted here from the request) and, for elections, publishes the composition. -/
def ministerioRegistaEmTempo (p : PedidoRegisto) (pedido registo : Dia) (publicouComposicao : Bool) : Prop :=
  registo ≤ pedido + 10 ∧ (p = .eleicaoCT ∨ p = .eleicaoCC → publicouComposicao = true)

/-- Source: Lei 35/2014 [anexo] art. 331 n.º 7 (vigor 1900-01-01). The original or a certified document may be demanded only
on well-founded doubts about the copy, with a reasonable period of at least five working days. -/
def exigenciaOriginalValida (duvidasFundadas prazoRazoavel : Bool) (prazoDiasUteis : Nat) : Prop :=
  duvidasFundadas = true ∧ prazoRazoavel = true ∧ 5 ≤ prazoDiasUteis

/-- Facts of the legality review after the publication of the statutes of a committee. -/
structure Controlo where
  publicacao : Dia
  /-- the statutes contain provisions contrary to the law -/
  contrarios : Bool
  /-- notice to the interested parties to change them -/
  notificacao : Option Dia
  alteracao : Option Dia
  /-- sending of the papers and the reasoned assessment to the public prosecutor -/
  remessa : Option Dia

/-- Source: Lei 35/2014 [anexo] art. 333 n.º 2 (vigor 1900-01-01). The interested parties changed the statutes within 180
days of the notice. -/
def alteradosEmTempo (c : Controlo) : Prop :=
  ∃ n a, c.notificacao = some n ∧ c.alteracao = some a ∧ a ≤ n + 180

/-- Source: Lei 35/2014 [anexo] art. 333 n.ºs 1–4 (vigor 1900-01-01). The ministry complied. Statutes in order: papers sent to
the prosecutor within eight days of the publication. Statutes contrary to the law: notice within the same eight days and,
if they are not changed in 180 days, sending to the prosecutor after that, "de acordo com o disposto no n.º 1": within
eight new days (`renovado = true`) or literally within eight days of the publication (`false`). The same holds for the
coordinating committee. -/
def ministerioCumpre333 (renovado : Bool) (c : Controlo) : Prop :=
  if c.contrarios then
    ∃ n, c.notificacao = some n ∧ n ≤ c.publicacao + 8 ∧
      (alteradosEmTempo c ∨
        ∃ r, c.remessa = some r ∧ n + 180 < r ∧ r ≤ (if renovado then n + 180 else c.publicacao) + 8)
  else ∃ r, c.remessa = some r ∧ r ≤ c.publicacao + 8

/-- With the literal starting day of n.º 1 the ministry cannot comply once the 180 days have run out without a change: the
eight days from the publication were over long before. -/
theorem art333_prazo_literal_impossivel (c : Controlo) (hc : c.contrarios = true)
    (hn : ∀ n, c.notificacao = some n → c.publicacao ≤ n) (ha : ¬ alteradosEmTempo c) :
    ¬ ministerioCumpre333 false c := by
  simp only [ministerioCumpre333, hc, if_true]
  rintro ⟨n, h1, -, h | ⟨r, -, h3, h4⟩⟩
  · exact ha h
  · have := hn n h1
    simp at h4
    omega

/-- Source: Lei 35/2014 [anexo] art. 334 (vigor 1900-01-01). A service is abolished and merged into another. If the
receiving service has no workers' committee, the committee of the merged service stays in office until two months after the
merger or, if earlier, until a newly elected one takes office. `none`: the receiving service has a committee and the rule
does not apply. -/
def fimFuncoesFusao (integradorTemComissao : Bool) (fusao : Date) (novaIniciaFuncoes : Option Date) : Option Date :=
  if integradorTemComissao then none
  else some (match novaIniciaFuncoes with
    | some d => minData d (addMonths fusao 2)
    | none => addMonths fusao 2)

/-- Source: Lei 35/2014 [anexo] art. 335 (vigor 1900-01-01). The ministry must report to the public prosecutor a workers'
committee or coordinating committee (not a subcommittee) for which no registration of an election was requested in the six
years after the last registration (`registoRequeridoDesdeEntao`: requested within that period). -/
def deveComunicarInatividade (e : Estrutura) (ultimoRegisto hoje : Date) (registoRequeridoDesdeEntao : Bool) : Bool :=
  decide (e ≠ .subcomissao) && !registoRequeridoDesdeEntao && decide (addMonths ultimoRegisto 72 < hoje)

/-- Source: Lei 35/2014 [anexo] art. 335 (vigor 1900-01-01). The prosecutor seeks the judicial declaration of extinction
within 15 days of receiving that report. -/
def mpPromoveExtincaoEmTempo (rececao promocao : Dia) : Prop := promocao ≤ rececao + 15

/-- Source: Lei 35/2014 [anexo] art. 336 n.º 2 (vigor 1900-01-01). Voluntary extinction: the ministry sends the prosecutor the
certified copy and a reasoned assessment within eight days of the publication of the notice. -/
def remessaExtincaoEmTempo (publicacaoAviso remessa : Dia) (copiaCertificada apreciacaoFundamentada : Bool) : Prop :=
  remessa ≤ publicacaoAviso + 8 ∧ copiaCertificada = true ∧ apreciacaoFundamentada = true

/-- Source: Lei 35/2014 [anexo] art. 336 n.º 3 (vigor 1900-01-01). If the decision to dissolve breaks the law or the
statutes, the prosecutor must seek its annulment within 15 days of receiving the papers. -/
def mpCumpre336 (deliberacaoDesconforme : Bool) (rececao : Dia) (promocao : Option Dia) : Prop :=
  deliberacaoDesconforme = true → ∃ p, promocao = some p ∧ p ≤ rececao + 15

/-- Source: Lei 35/2014 [anexo] art. 336 n.º 5 (vigor 1900-01-01). The committee counts as extinct on day `t`: from the
publication of the notice of extinction until the publication of the notice that revokes the cancellation (which follows the
final judgment of n.º 4). The revocation has no earlier effect. -/
def extintaNoDia (avisoExtincao avisoRevogacao : Option Dia) (t : Dia) : Prop :=
  (∃ e, avisoExtincao = some e ∧ e ≤ t) ∧ ∀ r, avisoRevogacao = some r → t < r

/-! ## Arts. 341, 343, 344: union activity at the workplace -/

inductive Promotor | orgaoAssociacaoSindical | delegadoSindical | comissaoSindical | comissaoIntersindical
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 341 n.ºs 2–3 (vigor 1900-01-01). Union committees may always convene; unions and their
delegates only exceptionally, and only the union can recognise the exceptional circumstances. -/
def convocacaoN2 (p : Promotor) (excecionalReconhecidaPelaAssociacao : Bool) : Bool :=
  match p with
  | .comissaoSindical | .comissaoIntersindical => true
  | .orgaoAssociacaoSindical | .delegadoSindical => excecionalReconhecidaPelaAssociacao

/-- Scope of n.º 2. `literal`: "n.º 1 do artigo anterior", union activity in general, so every meeting.
`duranteHorario`: only the meetings of n.º 1 b). -/
inductive Leitura341 | literal | duranteHorario
  deriving DecidableEq

structure Reuniao where
  foraDoHorario : Bool
  promotor : Promotor
  /-- exceptional circumstances, as recognised by the union (n.º 3) -/
  excecional : Bool
  /-- there is shift work or overtime -/
  turnosOuSuplementar : Bool
  normalFuncionamento : Bool
  servicosUrgentesAssegurados : Bool
  /-- minutes already used this year in meetings during working hours -/
  minutosUsadosNoAno : Nat
  duracao : Nat
  /-- procedure of the Código do Trabalho for meetings convened by workers' committees (n.º 4) -/
  procedimentoCT : Bool

/-- Source: Lei 35/2014 [anexo] art. 341 n.ºs 1, 2 and 4 (vigor 1900-01-01). Meeting allowed at the workplace. Outside general
working hours: convened by any of the four bodies of n.º 1 a), without harm to normal operation where there is shift work or
overtime. During working hours: up to 15 hours a year (which count as service), with urgent and essential services
assured. N.º 2 restricts the convener in the scope given by the reading. -/
def reuniaoPermitida (l : Leitura341) (r : Reuniao) : Bool :=
  r.procedimentoCT &&
  if r.foraDoHorario then
    (!r.turnosOuSuplementar || r.normalFuncionamento) &&
      (decide (l = .duranteHorario) || convocacaoN2 r.promotor r.excecional)
  else
    decide (r.minutosUsadosNoAno + r.duracao ≤ 15 * 60) && r.servicosUrgentesAssegurados &&
      convocacaoN2 r.promotor r.excecional

/-- Source: Lei 35/2014 [anexo] art. 341 n.º 5 (vigor 1900-01-01). Union directors who do not work in the service may attend if
the conveners tell the employer at least six hours before. -/
def dirigenteExternoPodeParticipar (comunicadoPelosPromotores : Bool) (horasAntecedencia : Nat) : Bool :=
  comunicadoPelosPromotores && decide (6 ≤ horasAntecedencia)

/-- Finding 1: where the two readings of n.º 2 differ. Exactly the meetings outside working hours, otherwise in order, that a
union body or delegate convenes without exceptional circumstances: n.º 1 a) allows them, the literal n.º 2 does not. -/
theorem art341_leituras_divergem_iff (r : Reuniao) :
    reuniaoPermitida .duranteHorario r ≠ reuniaoPermitida .literal r ↔
      r.procedimentoCT = true ∧ r.foraDoHorario = true ∧
      (r.turnosOuSuplementar = true → r.normalFuncionamento = true) ∧
      (r.promotor = .orgaoAssociacaoSindical ∨ r.promotor = .delegadoSindical) ∧ r.excecional = false := by
  obtain ⟨f, p, e, t, n, s, m, d, c⟩ := r
  cases f <;> cases p <;> cases e <;> cases t <;> cases n <;> cases c <;>
    simp [reuniaoPermitida, convocacaoN2]

/-- Subjects of information and consultation of union delegates (n.º 2), and others from the law or the agreement. -/
inductive Materia343 | atividadesESituacaoFinanceira | emprego | mudancasSubstanciais | outraPorLeiOuAcordo
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 343 n.º 2 a)–c) (vigor 1900-01-01). Whether the paragraph gives consultation besides
information; `none` where the source of the subject decides. -/
def incluiConsulta : Materia343 → Option Bool
  | .atividadesESituacaoFinanceira => some false
  | .emprego | .mudancasSubstanciais => some true
  | .outraPorLeiOuAcordo => none

/-- Source: Lei 35/2014 [anexo] art. 343 n.ºs 1–3 and 6 (vigor 1900-01-01). The information is due: subject within the right (`none` is any other),
requested in writing from the head of the service or local unit, and not under legal secrecy. -/
def informacaoDevida (m : Option Materia343) (pedidoEscrito dirigidoAoDirigenteCompetente segredoLegal : Bool) : Bool :=
  m.isSome && pedidoEscrito && dirigidoAoDirigenteCompetente && !segredoLegal

/-- Source: Lei 35/2014 [anexo] art. 343 n.º 4 (vigor 1900-01-01). Answer in time: in writing within 10 days of the request, or
within the longer period that the complexity justifies (`prazoJustificado`), never more than 30 days. -/
def informacaoEmTempo (prazoJustificado : Option Nat) (pedido resposta : Dia) (porEscrito : Bool) : Prop :=
  porEscrito = true ∧ resposta ≤ pedido + min 30 (max 10 (prazoJustificado.getD 10))

/-- Source: Lei 35/2014 [anexo] art. 344 n.º 1 (vigor 1900-01-01). Hours used in one month that are covered by the credit of a
union delegate (12 hours a month). -/
def cobertoPeloCreditoDelegado (delegado noExercicioDasFuncoes : Bool) (horasNoMes : Nat) : Bool :=
  delegado && noExercicioDasFuncoes && decide (horasNoMes ≤ 12)

/-- Source: Lei 35/2014 [anexo] art. 344 n.º 2 (vigor 1900-01-01). The union must tell the services who the beneficiaries are by
15 January of each calendar year. The article states no consequence for being late. -/
def identificacaoDelegadosEmTempo (ano : Nat) (comunicacao : Date) : Prop := comunicacao ≤ ⟨ano, 1, 15⟩

/-! ## Arts. 346-A, 346-B: union elections -/

/-- Roles of n.º 1 a) to e). -/
inductive Papel | assembleiaOuComissaoFiscalizadora | candidato | membroMesa | eleitor | fiscalDoAto
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 346-A n.º 1 a)–e) (vigor 2017-06-01). Maximum leave for each person, in half-days: 10 working
days, 6 working days, one day. `none`: no number; the time needed to vote, and the time of voting and counting. -/
def dispensaMaxMeiosDias : Papel → Option Nat
  | .assembleiaOuComissaoFiscalizadora => some 20
  | .candidato => some 12
  | .membroMesa => some 2
  | .eleitor | .fiscalDoAto => none

/-- Source: Lei 35/2014 [anexo] art. 346-A n.º 1 a) and c) (vigor 2017-06-01). Maximum number of people with leave: seven
members of the electoral assembly and supervisory committee; three members of the polling table or, if more than three
lists compete, as many as the lists. `none`: no limit. -/
def beneficiariosMax (listas : Nat) : Papel → Option Nat
  | .assembleiaOuComissaoFiscalizadora => some 7
  | .membroMesa => some (if 3 < listas then listas else 3)
  | .candidato | .eleitor | .fiscalDoAto => none

/-- Source: Lei 35/2014 [anexo] art. 346-A n.º 5 (vigor 2017-06-01). The rights of the article can be refused only with an express
written reason of serious harm to the public interest. -/
def impedimentoValido (fundamentoExpresso porEscrito gravePrejuizoInteressePublico : Bool) : Bool :=
  fundamentoExpresso && porEscrito && gravePrejuizoInteressePublico

/-- Source: Lei 35/2014 [anexo] art. 346-A n.ºs 1 and 5 (vigor 2017-06-01). Leave due to a worker, for a constituent assembly, a
change of statutes or an election of governing bodies. `ordem` is the worker's place (from 1) among those asking in the same
role; `pedido` is in half-days; `necessario` is the time needed (voter) or the time of voting and counting (observer). -/
def dispensaDevida (atoAbrangido : Bool) (p : Papel) (listas ordem pedido necessario : Nat) (impedida : Bool) : Prop :=
  atoAbrangido = true ∧ impedida = false ∧
  (∀ b, beneficiariosMax listas p = some b → ordem ≤ b) ∧
  pedido ≤ (dispensaMaxMeiosDias p).getD necessario

/-- Source: Lei 35/2014 [anexo] art. 346-A n.ºs 3–4 (vigor 2017-06-01). Time counted after a leave of `d` half-days:
(effective service, use of other legal credits). It is all effective service and uses no other credit. -/
def contagemDispensa (servico outrosCreditos d : Nat) : Nat × Nat := (servico + d, outrosCreditos)

/-- Source: Lei 35/2014 [anexo] art. 346-A n.ºs 2 and 5 (vigor 2017-06-01). Polling tables at the workplace in service hours are
allowed at the request of the unions or of the committees promoting their constitution, unless validly refused. -/
def mesaPermitida (pedidoAssociacao pedidoComissaoPromotora impedida : Bool) : Bool :=
  (pedidoAssociacao || pedidoComissaoPromotora) && !impedida

/-- Communication for the installation of polling tables. -/
structure ComunicacaoMesa where
  apresentacao : Dia
  instalacao : Dia
  ato : Bool
  local_ : Bool
  membrosOuSubstitutos : Bool
  periodo : Bool

/-- Source: Lei 35/2014 [anexo] art. 346-B n.º 1 (vigor 2017-06-01). Regular communication: to the head of the service at least 10
days before, with the election, the place, the members of the table or substitutes, and the period of operation. -/
def comunicacaoRegular (c : ComunicacaoMesa) : Prop :=
  c.apresentacao + 10 ≤ c.instalacao ∧ c.ato = true ∧ c.local_ = true ∧ c.membrosOuSubstitutos = true ∧ c.periodo = true

/-- Source: Lei 35/2014 [anexo] art. 346-B n.º 2 (vigor 2017-06-01). Tacit authorisation: no refusal was both decided and notified to
the union or promoting committee in the three days after the communication. `recusa` is (decision, notification). -/
def autorizacaoTacita (c : ComunicacaoMesa) (recusa : Option (Dia × Dia)) : Prop :=
  ¬ ∃ d n, recusa = some (d, n) ∧ d ≤ c.apresentacao + 3 ∧ n ≤ c.apresentacao + 3

/-! ## Arts. 349, 364: who can negotiate and sign -/

/-- A union (or several counted together). `α` is the type of the areas that c) requires to be covered: all public
administrations and, in the State administration, all ministries. -/
structure Associacao (α : Type) where
  confederacaoNaCPCS : Bool
  associacaoNaCPCS : Bool
  /-- unionised workers who exercise public functions -/
  sindicalizados : Nat
  representa : α → Bool
  /-- unionised workers in the special career at stake -/
  sindicalizadosNaCarreira : Nat

/-- Source: Lei 35/2014 [anexo] art. 349 n.º 1 b) (vigor 1900-01-01). At least 5 % of all workers in public functions. -/
def criterioB {α : Type} (total : Nat) (a : Associacao α) : Prop := 5 * total ≤ 100 * a.sindicalizados

/-- Workers in every administration and every ministry (first part of c)). -/
def cobreTodas {α : Type} (areas : List α) (a : Associacao α) : Prop := ∀ x ∈ areas, a.representa x = true

/-- Source: Lei 35/2014 [anexo] art. 349 n.º 1 c) (vigor 1900-01-01). Workers in every administration and ministry, and at least 2,5 %
of all workers in public functions. -/
def criterioC {α : Type} (areas : List α) (total : Nat) (a : Associacao α) : Prop :=
  cobreTodas areas a ∧ 25 * total ≤ 1000 * a.sindicalizados

/-- Source: Lei 35/2014 [anexo] art. 349 n.º 1 a)–d) (vigor 1900-01-01). Legitimacy to bargain for the workers. `setorialCarreiras` is
`some totalNaCarreira` in sectoral bargaining on special careers; only then does d) add the unions with a seat in the
Comissão Permanente de Concertação Social and those with at least 5 % of the workers of the career. -/
def legitima349 {α : Type} (areas : List α) (total : Nat) (setorialCarreiras : Option Nat) (a : Associacao α) : Prop :=
  a.confederacaoNaCPCS = true ∨ criterioB total a ∨ criterioC areas total a ∨
  ∃ tc, setorialCarreiras = some tc ∧ (a.associacaoNaCPCS = true ∨ 5 * tc ≤ 100 * a.sindicalizadosNaCarreira)

/-- Source: Lei 35/2014 [anexo] art. 349 n.ºs 2–3 (vigor 1900-01-01). Who represents a union in the bargaining: a member of its board
with a credential giving sufficient powers, or the holder of a written mandate from the board with express powers to
negotiate, whose revocation counts only after it is communicated to the public administration. -/
def representaAssociacao (membroDirecao credencialComPoderes mandatoEscrito poderesExpressos
    mandatoRevogado revogacaoComunicada : Bool) : Bool :=
  (membroDirecao && credencialComPoderes) ||
  (mandatoEscrito && poderesExpressos && !(mandatoRevogado && revogacaoComunicada))

inductive MembroGoverno | administracaoPublica | financas | setor
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 349 n.º 4 (vigor 1900-01-01). Members of the Government who represent the public employer; the
first in the list coordinates. -/
def representacaoGoverno (setorial : Bool) : List MembroGoverno :=
  if setorial then [.setor, .financas, .administracaoPublica] else [.administracaoPublica, .financas]

/-- Kinds of collective agreement of art. 364. `reduzHorario`: the agreement reduces the normal working period (artigo
105.º n.º 3). -/
inductive Acordo364
  | carreirasGerais
  | carreirasEspeciais
  | empregadorPublico (reduzHorario : Bool)
  | empregadorAutarquico
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 364 n.ºs 1, 2 a), 3 a) and 4 (vigor 2017-06-01). Legitimacy of one union. General careers: any
union with legitimacy to bargain (general bargaining). Special careers: confederations with a seat in the Comissão
Permanente de Concertação Social, or at least 5 % of the workers of the career (`totalNaCarreira`). Employer agreements,
municipal ones included: those confederations and the unions representing the employer's workers. -/
def legitima364 {α : Type} (areas : List α) (total totalNaCarreira : Nat) (representaTrabalhadoresDoEmpregador : Bool)
    (a : Associacao α) : Acordo364 → Prop
  | .carreirasGerais => legitima349 areas total none a
  | .carreirasEspeciais => a.confederacaoNaCPCS = true ∨ 5 * totalNaCarreira ≤ 100 * a.sindicalizadosNaCarreira
  | .empregadorPublico _ | .empregadorAutarquico =>
      a.confederacaoNaCPCS = true ∨ representaTrabalhadoresDoEmpregador = true

inductive SignatarioPublico
  | financas | administracaoPublica
  /-- other members of the Government interested because of the careers -/
  | restantesInteressados
  /-- member of the Government who supervises the service -/
  | superintendente
  /-- head of the service or governing body (artigo 27.º n.º 1) -/
  | empregador27n1
  /-- mayor, parish board or president of the municipal service (artigo 27.º n.º 2) -/
  | empregador27n2
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 364 n.ºs 1, 2 b), 3 b), 4 and 7 (vigor 2017-06-01). Who concludes and signs on the employer's side.
The ministers of finance and public administration enter an employer agreement only when it reduces the normal working
period. -/
def ladoPublico : Acordo364 → List SignatarioPublico
  | .carreirasGerais => [.financas, .administracaoPublica]
  | .carreirasEspeciais => [.financas, .administracaoPublica, .restantesInteressados]
  | .empregadorPublico reduz =>
      [.superintendente, .empregador27n1] ++ (if reduz then [.financas, .administracaoPublica] else [])
  | .empregadorAutarquico => [.empregador27n2]

/-- Several unions counted together: members are added (nobody is taken to belong to two of them), an area is covered if one of them covers it. -/
def emConjunto {α : Type} (gs : List (Associacao α)) : Associacao α where
  confederacaoNaCPCS := gs.any (·.confederacaoNaCPCS)
  associacaoNaCPCS := gs.any (·.associacaoNaCPCS)
  sindicalizados := (gs.map (·.sindicalizados)).sum
  representa x := gs.any (·.representa x)
  sindicalizadosNaCarreira := (gs.map (·.sindicalizadosNaCarreira)).sum

/-- Reading of "os critérios das alíneas b) e c)": both, or either. -/
inductive Leitura364 | cumulativa | alternativa

/-- Source: Lei 35/2014 [anexo] art. 364 n.ºs 5–6 (vigor 2017-06-01). Unions that present a single proposal for a general-careers
agreement, negotiated jointly, have legitimacy if together they meet the criteria of artigo 349.º n.º 1 b) "e" c). -/
def legitimaConjunta {α : Type} (l : Leitura364) (areas : List α) (total : Nat) (propostaUnica : Bool)
    (gs : List (Associacao α)) : Prop :=
  propostaUnica = true ∧ match l with
    | .cumulativa => criterioB total (emConjunto gs) ∧ criterioC areas total (emConjunto gs)
    | .alternativa => criterioB total (emConjunto gs) ∨ criterioC areas total (emConjunto gs)

/-- Finding 2, first part: if both criteria are required, the 2,5 % threshold of c) has no effect (only the coverage of c) does). -/
theorem art364_cumulativo_limiar_inutil {α : Type} (areas : List α) (total : Nat) (gs : List (Associacao α)) :
    legitimaConjunta .cumulativa areas total true gs ↔
      criterioB total (emConjunto gs) ∧ cobreTodas areas (emConjunto gs) := by
  simp only [legitimaConjunta, criterioC, criterioB, true_and]
  constructor
  · rintro ⟨h1, h2, -⟩; exact ⟨h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2, by omega⟩

theorem sindicalizados_le_conjunto {α : Type} (gs : List (Associacao α)) (a : Associacao α) (h : a ∈ gs) :
    a.sindicalizados ≤ (emConjunto gs).sindicalizados := by
  simp only [emConjunto]
  induction gs with
  | nil => simp at h
  | cons g t ih =>
    simp only [List.map_cons, List.sum_cons]
    rcases List.mem_cons.mp h with rfl | h
    · omega
    · have := ih h; omega

/-- Finding 2, second part: take any union with legitimacy alone under b) and any joint proposal that includes it and leaves
some ministry or administration without members. If both criteria are required, the group has no legitimacy for what the
union could conclude alone; if one is enough, it has. The union itself keeps its own legitimacy (first conjunct): the joint
route is only stricter. -/
theorem art364_juntar_prejudica {α : Type} (areas : List α) (total : Nat) (gs : List (Associacao α))
    (a : Associacao α) (ha : a ∈ gs) (hb : criterioB total a) (hc : ¬ cobreTodas areas (emConjunto gs)) :
    legitima364 areas total 0 false a .carreirasGerais ∧
    ¬ legitimaConjunta .cumulativa areas total true gs ∧
    legitimaConjunta .alternativa areas total true gs := by
  refine ⟨Or.inr (Or.inl hb), fun h => hc ((art364_cumulativo_limiar_inutil areas total gs).mp h).2, rfl, Or.inl ?_⟩
  have := sindicalizados_le_conjunto gs a ha
  simp only [criterioB] at hb ⊢
  omega

/-! ## Arts. 351, 352, 354: bargaining on the statute of the workers -/

inductive Negociacao | geral | materiaSemIncidenciaOrcamental | setorial
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 351 n.ºs 1–3 and 7 (vigor 1900-01-01). A bargaining round may start on day `d` of year `ano`, always
with a reasoned proposal of one party. General: once a year, from 1 September. Subjects without budget impact: at any
time, if the parties agree and the subject was not discussed in the previous annual round. Sectoral: at any time. -/
def podeIniciar (n : Negociacao) (ano : Nat) (d : Date) (propostaFundamentada jaHouveGeralNoAno acordoDasPartes
    discutidaNaGeralPrecedente : Bool) : Prop :=
  propostaFundamentada = true ∧ d.y = ano ∧ match n with
    | .geral => jaHouveGeralNoAno = false ∧ (⟨ano, 9, 1⟩ : Date) ≤ d
    | .materiaSemIncidenciaOrcamental => acordoDasPartes = true ∧ discutidaNaGeralPrecedente = false
    | .setorial => True

/-- Source: Lei 35/2014 [anexo] art. 351 n.º 2 (vigor 1900-01-01). Target of the calendar of the general round: to end before the final
overall vote of the State Budget bill. The law says "tendencialmente", so missing it has no stated effect. -/
def calendarioPretendido (fimNegociacoes votacaoFinalGlobal : Date) : Prop := fimNegociacoes < votacaoFinalGlobal

/-- Source: Lei 35/2014 [anexo] art. 351 n.º 5 (vigor 1900-01-01). Meetings are called at least five working days before, unless the
parties agree otherwise. -/
def convocatoriaValida (acordoDasPartes : Bool) (diasUteisAntecedencia : Nat) : Prop :=
  acordoDasPartes = true ∨ 5 ≤ diasUteisAntecedencia

/-- Request for the additional round; days are working-day indices. -/
inductive PedidoSuplementar
  | noFinalDaUltimaReuniao
  | porEscrito (diaUtil : Nat)

/-- Source: Lei 35/2014 [anexo] art. 352 n.ºs 1–3 (vigor 1900-01-01). The additional round is mandatory: the bargaining ended without
agreement, and the unions asked for it at the end of the last meeting, or in writing within five working days of the
closing, with notice to all the parties. -/
def suplementarObrigatoria (houveAcordo pedidoDeAssociacaoSindical conhecimentoATodas : Bool)
    (encerramentoDiaUtil : Nat) (p : PedidoSuplementar) : Prop :=
  houveAcordo = false ∧ pedidoDeAssociacaoSindical = true ∧ conhecimentoATodas = true ∧ match p with
    | .noFinalDaUltimaReuniao => True
    | .porEscrito d => d ≤ encerramentoDiaUtil + 5

/-- Source: Lei 35/2014 [anexo] art. 352 n.º 3 (vigor 1900-01-01). The additional round lasts at most 15 working days. -/
def duracaoSuplementarValida (diasUteis : Nat) : Prop := diasUteis ≤ 15

/-- Source: Lei 35/2014 [anexo] art. 352 n.º 4 (vigor 1900-01-01). Member of the Government who presides over the additional round. -/
def presideSuplementar (setorial : Bool) : MembroGoverno := if setorial then .setor else .administracaoPublica

/-- Source: Lei 35/2014 [anexo] art. 354 n.º 1 (vigor 1900-01-01). The Government complied with an agreement on the workers' statute
(artigo 347.º n.º 3 a)): adequate measures within 180 days and, on matters that need legislative authorisation, the bill
sent to the Assembleia da República within 45 days. Other periods set by the parties prevail. Days run from the agreement. -/
def governoCumpreAcordo (acordo : Dia) (prazoMedidas prazoProposta : Option Nat) (careceAutorizacao : Bool)
    (medidas proposta : Option Dia) : Prop :=
  (∃ m, medidas = some m ∧ m ≤ acordo + prazoMedidas.getD 180) ∧
  (careceAutorizacao = true → ∃ p, proposta = some p ∧ p ≤ acordo + prazoProposta.getD 45)

inductive Desfecho | acordoVincula | governoDecide
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 354 n.ºs 1–2 (vigor 1900-01-01). Outcome: an agreement binds the Government; after an additional
round without agreement the Government decides as it sees fit. `none`: no agreement and no additional round, a case this
article does not mention. `suplementar` is the result of that round, if it took place (`true` = agreement). -/
def desfecho (acordoInicial : Bool) (suplementar : Option Bool) : Option Desfecho :=
  if acordoInicial then some .acordoVincula
  else match suplementar with
    | some true => some .acordoVincula
    | some false => some .governoDecide
    | none => none

/-! ## Arts. 360, 368: conclusion and deposit of collective agreements -/

inductive Posicao | aceita | recusa | contrapropoe
  deriving DecidableEq

structure Resposta where
  dia : Dia
  escrita : Bool
  fundamentada : Bool
  /-- position on each clause of the proposal; `none` is silence -/
  posicoes : List (Option Posicao)

/-- Source: Lei 35/2014 [anexo] art. 360 n.º 1 (vigor 1900-01-01). Last day to answer: 30 days after receiving the proposal, or the longer
period agreed by the parties or given by the proponent. -/
def limiteResposta (rececao : Dia) (convencionado indicadoPeloProponente : Option Nat) : Dia :=
  rececao + max 30 (max (convencionado.getD 0) (indicadoPeloProponente.getD 0))

/-- Source: Lei 35/2014 [anexo] art. 360 n.ºs 1–2 (vigor 1900-01-01). Proper answer: in time, in writing, with reasons, and taking a
position (accept, refuse or counter-propose) on every clause. -/
def respostaConforme (limite : Dia) (r : Resposta) : Prop :=
  r.dia ≤ limite ∧ r.escrita = true ∧ r.fundamentada = true ∧ ∀ p ∈ r.posicoes, p.isSome = true

/-- Source: Lei 35/2014 [anexo] art. 360 n.º 3 (vigor 1900-01-01). On day `hoje` the proponent may ask for conciliation because the period
ended without a proper answer. -/
def podeRequererConciliacao (limite hoje : Dia) (r : Option Resposta) : Prop :=
  limite < hoje ∧ ∀ x, r = some x → ¬ respostaConforme limite x

/-- Source: Lei 35/2014 [anexo] art. 368 n.º 1 (vigor 1900-01-01). The agreement, or its revocation, is delivered for deposit at the DGAEP
within five days of the signature. -/
def entregueEmTempo (assinatura entrega : Dia) : Prop := entrega ≤ assinatura + 5

/-- What accompanies an agreement delivered for deposit. -/
structure Entrega where
  capacidadeDosCelebrantes : Bool
  titulosDeRepresentacao : Bool
  /-- 0 for a new agreement, `k` for the k-th consecutive partial revision -/
  revisaoParcialConsecutiva : Nat
  textoConsolidadoAssinado : Bool
  documentoEletronico : Bool
  /-- written form and mandatory contents of artigo 365.º -/
  formaEConteudo365 : Bool

/-- Source: Lei 35/2014 [anexo] art. 368 n.ºs 2–4 (vigor 1900-01-01). Requirements of the deposit; the third consecutive partial revision
needs a signed consolidated text. -/
def requisitosDeposito (e : Entrega) : Prop :=
  e.capacidadeDosCelebrantes = true ∧ e.titulosDeRepresentacao = true ∧
  (e.revisaoParcialConsecutiva = 3 → e.textoConsolidadoAssinado = true) ∧
  e.documentoEletronico = true ∧ e.formaEConteudo365 = true

/-- Source: Lei 35/2014 [anexo] art. 368 n.º 5 (vigor 1900-01-01). On day `hoje` the deposit counts as made by silence: the 15 days after
reception ended without a refusal. The paragraph does not ask whether the requirements of n.º 4 were met. A change made
meanwhile restarts the period (artigo 369.º n.º 2), so `rececao` is then that of the changed text. -/
def depositoFeitoPorSilencio (rececao : Dia) (recusa : Option Dia) (hoje : Dia) : Prop :=
  rececao + 15 < hoje ∧ ∀ r, recusa = some r → rececao + 15 < r

/-- Source: Lei 35/2014 [anexo] art. 368 n.ºs 4–6 (vigor 1900-01-01). Valid refusal: within the 15 days, with reasons, notified to the
parties, and because a requirement is missing. -/
def recusaValida (e : Entrega) (rececao recusa : Dia) (fundamentada notificada : Bool) : Prop :=
  recusa ≤ rececao + 15 ∧ fundamentada = true ∧ notificada = true ∧ ¬ requisitosDeposito e

/-! ## Arts. 370–372: who is bound and for how long -/

/-- Union situation of a worker. `outorgante`: member of a signatory union or of a union belonging to the signatory
federation, union or confederation. `outra`: member of another union, with or without legitimacy to conclude the agreement. -/
inductive Filiacao | naoSindicalizado | outorgante | outra (comLegitimidade : Bool)
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 370 n.º 4 (vigor 1900-01-01). Opposition in time: in writing to the employer within 15 days of the
entry into force of the agreement. -/
def oposicaoEmTempo (entradaEmVigor : Dia) (oposicao : Option Dia) : Bool :=
  match oposicao with
  | some d => decide (d ≤ entradaEmVigor + 15)
  | none => false

/-- Source: Lei 35/2014 [anexo] art. 370 n.ºs 1–4 (vigor 1900-01-01). The agreement applies to a worker of a covered employer: always to
members of the signatory side; to other workers in the career or functions covered, unless there is opposition in time of
the non-unionised worker or, for its own members, of an interested union with legitimacy to conclude the agreement. -/
def acordoAplicavel (empregadorAbrangido integradoNaCarreiraOuFuncoes : Bool) (f : Filiacao) (entradaEmVigor : Dia)
    (oposicaoTrabalhador oposicaoAssociacao : Option Dia) : Bool :=
  empregadorAbrangido && match f with
    | .outorgante => true
    | .naoSindicalizado => integradoNaCarreiraOuFuncoes && !oposicaoEmTempo entradaEmVigor oposicaoTrabalhador
    | .outra leg => integradoNaCarreiraOuFuncoes && !(leg && oposicaoEmTempo entradaEmVigor oposicaoAssociacao)

/-- A collective agreement applicable in the employer's scope, with the number of workers it covers there. -/
structure AcordoConcorrente where
  id : Nat
  trabalhadoresAbrangidos : Nat
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 370 n.ºs 5–6 (vigor 1900-01-01). Agreement that applies to a non-unionised worker when several are
applicable: the one indicated in writing or, without indication, one that covers the largest number of workers. -/
def aplicavelAoNaoSindicalizado (aplicaveis : List AcordoConcorrente) (indicado : Option AcordoConcorrente)
    (a : AcordoConcorrente) : Prop :=
  a ∈ aplicaveis ∧ match indicado with
    | some i => a = i
    | none => ∀ b ∈ aplicaveis, b.trabalhadoresAbrangidos ≤ a.trabalhadoresAbrangidos

/-- Without indication the rule picks two different agreements exactly when both cover the same, largest, number of workers: the
article has no tie-break. -/
theorem art370_supletivo_empate (as : List AcordoConcorrente) (a b : AcordoConcorrente) (hb : b ∈ as)
    (ha : aplicavelAoNaoSindicalizado as none a) :
    aplicavelAoNaoSindicalizado as none b ↔ a.trabalhadoresAbrangidos = b.trabalhadoresAbrangidos := by
  obtain ⟨ha1, ha2⟩ := ha
  simp only at ha2
  constructor
  · rintro ⟨-, h⟩
    exact Nat.le_antisymm (h a ha1) (ha2 b hb)
  · intro e
    exact ⟨hb, fun c hc => e ▸ ha2 c hc⟩

/-- Source: Lei 35/2014 [anexo] art. 371 n.º 1 (vigor 1900-01-01). Covered by affiliation in time: member of a signatory union at the start
of the bargaining, or joined it while the agreement is in force (`fimVigencia = none`: no end). -/
def abrangidoPorFiliacao (inicioNegociacao entradaEmVigor : Dia) (fimVigencia : Option Dia)
    (adesao : Dia) (saida : Option Dia) : Prop :=
  (adesao ≤ inicioNegociacao ∧ ∀ s, saida = some s → inicioNegociacao < s) ∨
  (entradaEmVigor ≤ adesao ∧ ∀ f, fimVigencia = some f → adesao ≤ f)

/-- For members who never leave and joined before the end of the agreement, the only ones outside n.º 1 are those who joined after the
bargaining started and before the agreement came into force. -/
theorem art371_janela_sem_cobertura (i v a : Dia) (f : Option Dia) (hf : ∀ x, f = some x → a ≤ x) :
    ¬ abrangidoPorFiliacao i v f a none ↔ i < a ∧ a < v := by
  simp only [abrangidoPorFiliacao]
  constructor
  · intro h
    constructor
    · exact Nat.lt_of_not_le fun hc => h (Or.inl ⟨hc, by simp⟩)
    · exact Nat.lt_of_not_le fun hc => h (Or.inr ⟨hc, hf⟩)
  · rintro ⟨h1, h2⟩ (⟨h, -⟩ | ⟨h, -⟩) <;> omega

/-- Start of the "prazo mínimo de um ano" of n.º 3, which the law does not state. -/
inductive LeituraAno | desdeDesfiliacao | desdeEntradaEmVigor
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 371 n.ºs 2–3 (vigor 1900-01-01). Last day on which the agreement binds a worker who left (or whose union
left) the signatory side: the end of the period stated in the agreement or, if it is changed before, the entry into force
of the change; if the agreement has no period, one year (a minimum). -/
def fimAposDesfiliacao (l : LeituraAno) (entradaEmVigor desfiliacao : Date) (prazo alteracao : Option Date) : Date :=
  match prazo with
  | some p => match alteracao with
    | some a => minData p a
    | none => p
  | none => match l with
    | .desdeDesfiliacao => addMonths desfiliacao 12
    | .desdeEntradaEmVigor => addMonths entradaEmVigor 12

/-- Source: Lei 35/2014 [anexo] art. 371 n.º 4 (vigor 1900-01-01). The choice of a non-unionised worker for an agreement cannot be revoked until
the end of the same period; `opcao` takes the place of the disaffiliation. -/
def opcaoRevogavel (l : LeituraAno) (entradaEmVigor opcao : Date) (prazo alteracao : Option Date) (hoje : Date) : Prop :=
  fimAposDesfiliacao l entradaEmVigor opcao prazo alteracao < hoje

/-- What depends on the start of the year: with no stated period, a worker who leaves a year or more after the entry into force
is free at once if the year runs from the entry into force, and stays bound after leaving if it runs from the leaving. -/
theorem art371_leituras_do_ano (v d : Date) (a : Option Date) (hd : Law.Civil.GeralObrigacoes.Valid d)
    (h : addMonths v 12 ≤ d) :
    fimAposDesfiliacao .desdeEntradaEmVigor v d none a ≤ d ∧
    d < fimAposDesfiliacao .desdeDesfiliacao v d none a := by
  refine ⟨h, ?_⟩
  have := Law.Civil.GeralObrigacoes.addMonths_strict d (show 0 < 12 by decide)
  rw [Law.Civil.GeralObrigacoes.addMonths_zero hd] at this
  exact this

/-- Who takes over: another public service (n.º 1), or a public business entity or private entity (n.º 2). -/
inductive Sucessor | orgaoOuServico | entidadeEmpresarialOuPrivada
  deriving DecidableEq

inductive Instrumento | acordoDeEmpregadorPublico | outroConvencional | naoConvencional
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 372 n.ºs 1–2 (vigor 1900-01-01). Instruments that pass to the successor: to another service, the public
employer agreements; to a business or private entity, any instrument that binds the service. -/
def transmiteSe : Sucessor → Instrumento → Bool
  | .orgaoOuServico, i => decide (i = .acordoDeEmpregadorPublico)
  | .entidadeEmpresarialOuPrivada, _ => true

/-- Source: Lei 35/2014 [anexo] art. 372 n.ºs 1–2 (vigor 1900-01-01). New instruments that end the application of the old one when they start to
apply to the successor: only another public employer agreement (n.º 1), or any conventional instrument (n.º 2). -/
def afastaAnterior : Sucessor → Instrumento → Bool
  | .orgaoOuServico, i => decide (i = .acordoDeEmpregadorPublico)
  | .entidadeEmpresarialOuPrivada, i => decide (i ≠ .naoConvencional)

/-- Source: Lei 35/2014 [anexo] art. 372 n.ºs 1–2 (vigor 1900-01-01). Date until which the old instrument applies to the successor: the later of
its own term and 12 months from the transfer, unless a new instrument that displaces it starts to apply before. With no
term (`none`) only the 12 months are certain. -/
def fimNoSucessor (s : Sucessor) (transferencia : Date) (termo : Option Date) (novo : Option (Instrumento × Date)) : Date :=
  let base := match termo with
    | some t => maxData t (addMonths transferencia 12)
    | none => addMonths transferencia 12
  match novo with
  | some (i, d) => if afastaAnterior s i then minData d base else base
  | none => base

/-- The kind of successor matters: if a conventional instrument other than a public employer agreement starts to apply in the year
after the transfer, it ends the old one in a business or private entity but not in another public service, where the old one
lasts at least 12 months. -/
theorem art372_sucessor_relevante (t d : Date) (termo : Option Date) (h : d < addMonths t 12) :
    fimNoSucessor .entidadeEmpresarialOuPrivada t termo (some (.outroConvencional, d)) = d ∧
    addMonths t 12 ≤ fimNoSucessor .orgaoOuServico t termo (some (.outroConvencional, d)) := by
  have hk : d.key < (addMonths t 12).key := h
  cases termo with
  | none =>
    simp only [fimNoSucessor, afastaAnterior, minData]
    exact ⟨by simp [Law.Civil.GeralObrigacoes.lt_le h], Nat.le_refl _⟩
  | some x =>
    simp only [fimNoSucessor, afastaAnterior, minData, maxData]
    by_cases hx : x ≤ addMonths t 12
    · simp only [hx, if_true]
      exact ⟨by simp [Law.Civil.GeralObrigacoes.lt_le h], Nat.le_refl _⟩
    · have hx' : (addMonths t 12).key < x.key := Nat.lt_of_not_le hx
      have h1 : d ≤ x := Nat.le_of_lt (Nat.lt_trans hk hx')
      simp only [hx, if_false]
      exact ⟨by simp [h1], Nat.le_of_lt hx'⟩

end Law.Acts.Lei_35_2014.P005
