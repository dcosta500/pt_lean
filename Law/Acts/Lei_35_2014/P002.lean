import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.LTFP

/-!
# Lei Geral do Trabalho em Funções Públicas (Lei n.º 35/2014, anexo) — batch 002

## Formalized
* Holding other posts and prohibitions: arts. 21, 24.
* Budget, pay position, contract: arts. 31, 38, 40, 46 (assessment of probation), 64 (notices on fixed-term contracts).
* Non-competition and minimum-stay agreements: arts. 77, 78.
* Functions and careers: arts. 81, 84, 88.
* Mobility: arts. 94, 95, 96, 98, 99.
* Working time and rest: arts. 103, 115, 116, 121, 124, 125, 129.

## Modelling choices
* A `Dia` is a day number (`Date.toDays`). "Dias úteis" are counted with `Law.Prazos.addC`; months and years with
  `Law.Prazos.addMonths`. For periods in plain "dias" (arts. 31, 40, 95, 98) the articles do not say how to count, so the
  counting rule is a parameter `fim : Contagem` (for instance `Law.Prazos.cpaEnd C false` or `Law.Prazos.ccEnd C`).
* Judgments ("manifesto interesse público", "prejuízo sério", "indevidamente", "afins") are `Bool` inputs.
* Times of day and durations are in minutes, distances in metres, marks in hundredths of a "valor", money in cents.

## Readings
* Art. 24 n.º 7 refers to art. 51 of the CPA of 1991, revoked by DL 4/2015 [decreto] art. 7. The content encoded is that
  of art. 51, which art. 76 n.ºs 1 e 2 of the present CPA keeps.
* Art. 31 n.º 6 speaks of "alíneas b), c) e d) do número anterior", but n.º 5 has no alíneas: they are those of n.º 1,
  which n.º 5 names. N.º 4 allows changes "de acordo com o disposto nos números seguintes", so a transfer that n.ºs 5 to 7
  do not provide for is taken as not allowed. "Sem prejuízo do n.º 7 do artigo 156.º" is read as: the compulsory
  changes of pay position must be funded.
* Art. 38 n.º 6: the ceiling is the lowest of the maxima refused by the candidates ranked before (`teto38`), or only the
  highest of them (`teto38Lato`).
* Art. 77 n.º 2 c): the compensation equals the training costs, less an equitable reduction, or the training costs are
  the measure of the reduction (as in art. 136 n.º 2 c) of the Código do Trabalho). Art. 77 n.º 4: "até ao montante"
  is either the floor below which the compensation cannot fall, or the cap on what is deducted.
* Art. 96 n.º 2: the three-year bar covers any waiver of the origin's agreement, under a) or b).
* Art. 98 n.º 6: the two years run from the end of the earlier mobility (the article does not say).
* Art. 103 n.º 3: "igual ou inferior" compares durations.
* Art. 115 n.º 4 e): "em cada período de quatro semanas" is read as fixed blocks, or as any four weeks in a row.
* Art. 116: "dias úteis" are Monday to Friday, as in art. 126 n.º 6. Shifts on only some of those days, and none at the
  weekend, are taken as weekly ("apenas de segunda-feira a sexta-feira").
* Art. 121: the five years run from the day of the overtime (the article does not say).
* Art. 129 n.º 4: leave pay "correspondente ao tempo de serviço" is the proportional part of the year's leave.

## Findings
* `art38_doutor_sem_proposta`, `art38_doutor_sem_proposta_lato`: n.º 6 forbids offering a later candidate more than an
  earlier one refused; n.º 8 forbids offering a doctor less than the 3rd position of técnico superior. After a refusal
  at the 1st or 2nd position no offer to a doctor is lawful. N.º 6 reserves "o disposto no número seguinte", but n.º 7 is
  revoked and the floor is in n.º 8. Reading: n.º 8 is not treated as a special rule that prevails over n.º 6.
* `art95_98_lacuna`: for categories of complexity 1 or 2 art. 95 n.º 3 lowers the limit for mobility without consent to
  30 km, but art. 98 starts at "mais de 60 km" for everybody. Between 30 and 60 km consent is always needed; beyond
  60 km it can be waived. Reading: art. 98 n.º 1 is taken literally.
* `art116_sem_regime`, `art116_terca_a_domingo`: shifts worked at the weekend but not on all of Monday to Friday (a
  service closed on Mondays) fit none of the three regimes, so art. 161 n.º 2 sets no percentage for the supplement that
  art. 161 n.º 1 grants. Reading: "cinco dias úteis" are Monday to Friday.
* `art129_prazo_indiferente`, `art129_seis_meses_perde`: n.º 3 depends on "o prazo referido no número anterior", but
  neither n.º 2 nor art. 127 sets any period to wait for (the model, Lei 59/2008 art. 179, sent to its art. 172 n.º 2,
  with six months). With no waiting period the phrase has no effect; if the six months are read in, whoever returns in
  November or December can never use the leave by 30 April.

## Left out
* Art. 38 n.º 9 (public access to the file), art. 40 n.º 5 and art. 121 n.º 2 (models approved by portaria), art. 46
  n.º 6 (reference to the rules on competitions), art. 88 n.º 2 (annex table), art. 95 n.º 4 (compensation fixed by
  despacho), art. 103 n.ºs 5 a 9 (organisation of opening hours).
-/

namespace Law.Acts.Lei_35_2014.P002

open Law.Prazos (Cal addC addMonths)
open Law.Trabalho.LTFP (Carreira probIndet Turno turnoAdm ltfpDay ltfpWeek feriasCurto ferias)

/- A day number, as given by `Date.toDays`. -/
local notation "Dia" => Nat

/-- A rule for counting a period in days: starting event, number of days, last day. -/
abbrev Contagem := Nat → Nat → Nat

/-- An act done (`some d`) on or before the last day of a period. -/
def feitoAte (ato : Option Nat) (limite : Nat) : Bool :=
  match ato with
  | some d => decide (d ≤ limite)
  | none => false

/-! ## Art. 21 — holding other public posts -/

/-- The paid posts of art. 21 n.º 2, with the facts that alínea c) depends on (minutes). -/
inductive Caso21
  | comissaoOuGrupoDeTrabalho                       -- a)
  | conselhoConsultivoOuFiscalizacao                -- b)
  | docenciaOuInvestigacao (duracao limiteDoDespacho horarioPrincipal sobreposicao : Nat)
      (cumpreDuracaoSemanal : Bool)                 -- c)
  | conferenciasOuFormacaoCurta                     -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Conditions of each case. Teaching or research may not
exceed the duration set by despacho nor overlap more than a quarter of the main schedule, and the weekly hours stand. -/
def caso21Ok : Caso21 → Bool
  | .docenciaOuInvestigacao dur lim hor sob cumpre => decide (dur ≤ lim) && decide (4 * sob ≤ hor) && cumpre
  | _ => true

/-- Source: Lei 35/2014 [anexo] art. 21 n.ºs 1 e 2 (vigor 1900-01-01). Whether a public post can be held with another
one. Manifest public interest is always needed; if the other post is paid it must also be one of the listed cases. The
prior authorisation of art. 23 is a separate requirement. -/
def acumulavel21 (manifestoInteresse remunerada : Bool) (caso : Option Caso21) : Bool :=
  manifestoInteresse && (!remunerada || match caso with
    | some c => caso21Ok c
    | none => false)

/-! ## Art. 24 — specific prohibitions -/

/-- Links between the worker and a body or service (art. 24 n.º 3). -/
structure Ligacao24 where
  direcaoSuperintendenciaTutela : Bool     -- a)
  poderesDelegadosPorEle : Bool            -- b) delegated or subdelegated
  instituidoPorEle : Bool                  -- c) for the specific purpose of intervening in the procedures
  interveioQuantoAoTitular : Bool          -- c) as employer's representative, for the same purpose
  integraDesignadosPorEle : Bool           -- d)
  /-- e): dates on which its head or staff obtained a pay advantage or an appraisal in a procedure in which he took part. -/
  beneficios : List Date
  colaboraEmParidade : Bool                -- f) same hierarchical level, same body or service

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Bodies under the worker's direct influence on day `t`.
A benefit counts for less than one year. -/
def sobInfluencia24 (l : Ligacao24) (t : Date) : Bool :=
  l.direcaoSuperintendenciaTutela || l.poderesDelegadosPorEle || l.instituidoPorEle || l.interveioQuantoAoTitular ||
    l.integraDesignadosPorEle || l.beneficios.any (fun b => decide (b ≤ t) && decide (t < addMonths b 12)) ||
    l.colaboraEmParidade

/-- Relation of a person to the worker. -/
inductive Relacao24
  | conjuge (separadoDePessoasEBens : Bool)
  | ascendente | descendente
  | colateral (grau : Nat)
  | uniaoDeFacto
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 4 a) (vigor 1900-01-01). Persons treated as the worker: spouse not legally
separated, ascendants and descendants in any degree, collaterals up to the second degree, de facto partner. -/
def familiarEquiparado24 : Relacao24 → Bool
  | .conjuge separado => !separado
  | .ascendente | .descendente | .uniaoDeFacto => true
  | .colateral g => decide (g ≤ 2)
  | .outra => false

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 4 b) (vigor 1900-01-01). A company is treated as the worker when he holds,
directly or indirectly, alone or together with the persons of a), at least 10 % of the capital. -/
def sociedadeEquiparada24 (capital dele : Nat) (outros : List (Relacao24 × Nat)) : Bool :=
  decide (capital ≤ 10 * (dele + ((outros.filter (fun p => familiarEquiparado24 p.1)).map (·.2)).sum))

/-- Who provides the service or takes the benefit. -/
inductive Quem24
  | oProprio | interpostaPessoa
  | pessoa (r : Relacao24)
  | sociedade (capital dele : Nat) (outros : List (Relacao24 × Nat))

/-- Source: Lei 35/2014 [anexo] art. 24 n.ºs 1 e 4 (vigor 1900-01-01). Persons reached by the prohibitions. Acting
through another person ("por interposta pessoa") is named in n.º 1. -/
def abrangido24 : Quem24 → Bool
  | .oProprio | .interpostaPessoa => true
  | .pessoa r => familiarEquiparado24 r
  | .sociedade c d os => sociedadeEquiparada24 c d os

/-- Source: Lei 35/2014 [anexo] art. 24 n.ºs 1 e 4 (vigor 1900-01-01). Prohibited services to third parties, as
self-employed or employee: study, preparation or financing of projects, applications or requests (`ambito`) that must be
submitted to the worker's own appreciation or decision or to that of bodies under his direct influence. -/
def servicoProibido24 (quem : Quem24) (ambito submetidosAEle : Bool) (orgaosQueDecidem : List Ligacao24) (t : Date) :
    Bool :=
  abrangido24 quem && ambito && (submetidosAEle || orgaosQueDecidem.any (sobInfluencia24 · t))

/-- Source: Lei 35/2014 [anexo] art. 24 n.ºs 2 e 4 (vigor 1900-01-01). Prohibited benefit from acts (personal and undue)
or participation in contracts, when bodies under the worker's direct influence intervene in their formation. -/
def beneficioProibido24 (quem : Quem24) (beneficiaPessoalEIndevidamente parteEmContrato : Bool)
    (orgaosIntervenientes : List Ligacao24) (t : Date) : Bool :=
  abrangido24 quem && (beneficiaPessoalEIndevidamente || parteEmContrato) &&
    orgaosIntervenientes.any (sobInfluencia24 · t)

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Breach of n.º 1 or n.º 2 is a serious disciplinary
offence. -/
def infracaoGrave24 (violaN1 violaN2 : Bool) : Bool := violaN1 || violaN2

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 6 (vigor 1900-01-01). When a situation of n.º 4 exists, the worker must tell
his superior before the decision, act or contract. `ato` and the notice are instants on one scale. -/
def comunicacao24Ok (existeSituacaoDoN4 : Bool) (comunicacao : Option Nat) (ato : Nat) : Bool :=
  !existeSituacaoDoN4 || match comunicacao with
    | some c => decide (c < ato)
    | none => false

/-- The consequences that art. 24 n.º 7 takes from the CPA. -/
structure Sancao24 where
  anulavel : Bool
  faltaGraveDisciplinar : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 24 n.º 7 (vigor 1900-01-01); DL 442/1991 [anexo] art. 51 (vigor 2015-04-07). Acts
or contracts in which a barred person intervened are voidable; omitting the notice is a serious disciplinary fault. -/
def sancao24 (interveioImpedido omitiuComunicacao : Bool) : Sancao24 := ⟨interveioImpedido, omitiuComunicacao⟩

/-! ## Art. 31 — budget and management of staff costs -/

/-- The four kinds of cost of art. 31 n.º 1. -/
inductive Tipo31 | remuneracoes | recrutamento | alteracoesDePosicao | premios
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 31 n.º 1 (vigor 1900-01-01). The budget: an amount for each of a) to d). -/
structure Verbas31 where
  remuneracoes : Nat          -- a)
  recrutamento : Nat          -- b) posts in the approved staff map to be filled
  alteracoesDePosicao : Nat   -- c)
  premios : Nat               -- d)
  deriving DecidableEq, Repr

/-- Total of the four amounts. -/
def Verbas31.total (v : Verbas31) : Nat := v.remuneracoes + v.recrutamento + v.alteracoesDePosicao + v.premios

/-- Source: Lei 35/2014 [anexo] art. 31 n.ºs 2 e 3 (vigor 1900-01-01). The head of the service sets the maximum of each
kind, itemised, within 15 days after the budget starts to be executed. Any split is allowed, even everything to one kind,
but the compulsory changes of pay position of art. 156 n.º 7 (`obrigatorias`) must be covered. -/
def decisao31Ok (fim : Contagem) (inicioExecucao : Dia) (decisao : Option Dia) (dotacao obrigatorias : Nat)
    (v : Verbas31) : Bool :=
  feitoAte decisao (fim inicioExecucao 15) && decide (v.total ≤ dotacao) && decide (obrigatorias ≤ v.alteracoesDePosicao)

/-- Source: Lei 35/2014 [anexo] art. 31 n.º 5 (vigor 1900-01-01). What is left of b) and c) is added to d). -/
def reforcoPremios31 (v : Verbas31) (gastoRecrutamento gastoAlteracoes : Nat) : Verbas31 :=
  { v with
    recrutamento := min v.recrutamento gastoRecrutamento
    alteracoesDePosicao := min v.alteracoesDePosicao gastoAlteracoes
    premios := v.premios + (v.recrutamento - gastoRecrutamento) + (v.alteracoesDePosicao - gastoAlteracoes) }

/-- Source: Lei 35/2014 [anexo] art. 31 n.ºs 4 a 7 (vigor 1900-01-01). Transfers allowed during the year: unused b) or c)
to d) (n.º 5); pay of posts that were occupied and became permanently vacant, from a) to b) (n.º 7). Never b), c) or d)
to make up for shortfalls in the other staff costs (n.º 6). -/
def transferencia31 (verbaNaoUtilizada postoDesocupadoPermanentemente : Bool) : Tipo31 → Tipo31 → Bool
  | .recrutamento, .premios | .alteracoesDePosicao, .premios => verbaNaoUtilizada
  | .remuneracoes, .recrutamento => postoDesocupadoPermanentemente
  | _, _ => false

/-- Adding the remainder to the prizes neither creates nor loses money. -/
theorem art31_reforco_conserva (v : Verbas31) (gb gc : Nat) : (reforcoPremios31 v gb gc).total = v.total := by
  simp only [reforcoPremios31, Verbas31.total]; omega

/-- The pay of a vacant post can end up, in two allowed steps, as performance prizes; nothing ever flows back to pay. -/
theorem art31_vaga_para_premios :
    transferencia31 true true .remuneracoes .recrutamento = true ∧
    transferencia31 true true .recrutamento .premios = true ∧
    ∀ n p t, transferencia31 n p t .remuneracoes = false := by
  refine ⟨rfl, rfl, fun n p t => ?_⟩
  cases t <;> rfl

/-! ## Art. 38 — fixing the pay position -/

/-- How the pay position of a recruited worker is fixed. -/
inductive Regime38 | negociacao | posicaoPublicitada
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 38 n.ºs 1, 10 e 11 (vigor 1900-01-01). Posts under contract: negotiation. Posts
under nomination: one of the publicised positions, unless a special law extends the negotiation to them. -/
def regime38 (contrato leiEspecial : Bool) : Regime38 :=
  if contrato || leiEspecial then .negociacao else .posicaoPublicitada

/-- Source: Lei 35/2014 [anexo] art. 38 n.º 1 a) e b) (vigor 1900-01-01). When the negotiation takes place: right after
the competition ends, or on passing the course or obtaining the degree or title of art. 84 n.º 4 c), if that happens
before the contract is made. -/
def momento38Ok (logoAposProcedimento naAprovacaoOuTitulo antesDoContrato : Bool) : Bool :=
  logoAposProcedimento || (naAprovacaoOuTitulo && antesDoContrato)

/-- A candidate in the final ranking. -/
structure Candidato38 where
  id : Nat
  emRequalificacao : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 38 n.ºs 2 e 3 (vigor 1900-01-01). Order of the negotiations: candidates in
requalification first, then the others, each group in the order of the final ranking. -/
def ordem38 (ordenacaoFinal : List Candidato38) : List Candidato38 :=
  ordenacaoFinal.filter (·.emRequalificacao) ++ ordenacaoFinal.filter (!·.emRequalificacao)

/-- Source: Lei 35/2014 [anexo] art. 38 n.ºs 3, 4 e 5 (vigor 1900-01-01). Form: negotiation in writing with each
candidate, or, in exceptional and reasoned cases, one offer of adhesion sent to all; written reasons in both. A candidate
who already has a public employment bond must first state career, category and position. -/
def forma38Ok (propostaDeAdesao casoExcecionalFundamentado enviadaATodos porEscrito fundamentacaoEscrita
    temVinculoPublico informouSituacao : Bool) : Bool :=
  (if propostaDeAdesao then casoExcecionalFundamentado && enviadaATodos
   else porEscrito && (!temVinculoPublico || informouSituacao)) && fundamentacaoEscrita

/-- Source: Lei 35/2014 [anexo] art. 38 n.º 6 (vigor 1900-01-01). Ceiling on the position `p` offered to a candidate.
`recusas` has, for each candidate ranked before him who did not agree, the highest position offered and refused.
Reading: `p` may not exceed the maximum refused by any one of them. -/
def teto38 (recusas : List Nat) (p : Nat) : Bool := recusas.all (fun r => decide (p ≤ r))

/-- Source: Lei 35/2014 [anexo] art. 38 n.º 6 (vigor 1900-01-01). Looser reading of the same ceiling: `p` may not exceed
the highest of all the positions refused. -/
def teto38Lato (recusas : List Nat) (p : Nat) : Bool := recusas.isEmpty || recusas.any (fun r => decide (p ≤ r))

/-- Source: Lei 35/2014 [anexo] art. 38 n.º 8 (vigor 1900-01-01). A candidate with a doctorate, for a post with the
content of the general career of técnico superior, may not be offered less than the 3rd position. -/
def piso38 (doutor postoTecnicoSuperior : Bool) : Nat := if doutor && postoTecnicoSuperior then 3 else 1

/-- Source: Lei 35/2014 [anexo] art. 38 n.ºs 6 e 8 (vigor 1900-01-01). Positions that can be offered, given the reading
`teto` of n.º 6. -/
def proposta38Ok (teto : List Nat → Nat → Bool) (recusas : List Nat) (doutor postoTS : Bool) (p : Nat) : Bool :=
  teto recusas p && decide (piso38 doutor postoTS ≤ p)

/-- FINDING. A doctor cannot lawfully be offered any position exactly when some candidate ranked before refused a maximum
below the 3rd position: the ceiling of n.º 6 is then under the floor of n.º 8. -/
theorem art38_doutor_sem_proposta (recusas : List Nat) :
    (∀ p, proposta38Ok teto38 recusas true true p = false) ↔ ∃ r ∈ recusas, r < 3 := by
  constructor
  · intro h
    have h3 := h 3
    simpa [proposta38Ok, teto38, piso38] using h3
  · rintro ⟨r, hr, hlt⟩ p
    rcases Bool.eq_false_or_eq_true (proposta38Ok teto38 recusas true true p) with h | h
    · simp [proposta38Ok, teto38, piso38] at h
      have := h.1 r hr
      omega
    · exact h

/-- FINDING, looser reading of n.º 6: the same happens when every refusal was below the 3rd position. -/
theorem art38_doutor_sem_proposta_lato (recusas : List Nat) (hne : recusas ≠ []) (hall : ∀ r ∈ recusas, r < 3) (p : Nat) :
    proposta38Ok teto38Lato recusas true true p = false := by
  rcases Bool.eq_false_or_eq_true (proposta38Ok teto38Lato recusas true true p) with h | h
  · simp [proposta38Ok, teto38Lato, piso38, hne] at h
    obtain ⟨⟨r, hr, hp⟩, h3⟩ := h
    have := hall r hr
    omega
  · exact h

/-- The two readings of n.º 6 differ from the second refusal on: after refusals at 3 and then 2, the third candidate can
be offered the 3rd position only under the looser one. The stricter reading always implies the looser one. -/
theorem art38_leituras :
    (∀ rs p, teto38 rs p = true → teto38Lato rs p = true) ∧ teto38 [3, 2] 3 = false ∧ teto38Lato [3, 2] 3 = true := by
  refine ⟨fun rs p h => ?_, by decide, by decide⟩
  cases rs with
  | nil => rfl
  | cons r rs => simp [teto38, teto38Lato] at h ⊢; exact Or.inl h.1

/-! ## Art. 40 — form of the contract -/

/-- What the document contains. Alíneas e) and f) of n.º 2 are the dates themselves. -/
structure Contrato40 where
  escrito : Bool
  assinadoPelasPartes : Bool
  identificacaoDosContraentes : Bool               -- a)
  modalidade : Bool                                -- b)
  temTermo : Bool                                  -- b) whether a term applies
  termoIndicado : Bool                             -- b)
  atividadeCarreiraCategoriaRemuneracao : Bool     -- c)
  localEPeriodoNormal : Bool                       -- d)
  inicio : Option Date                             -- e)
  celebracao : Option Date                         -- f)
  entidadeQueAutorizou : Bool                      -- g)

/-- Source: Lei 35/2014 [anexo] art. 40 n.º 2 (vigor 1900-01-01). All the required particulars are there. -/
def indicacoes40Ok (c : Contrato40) : Bool :=
  c.identificacaoDosContraentes && c.modalidade && (!c.temTermo || c.termoIndicado) &&
    c.atividadeCarreiraCategoriaRemuneracao && c.localEPeriodoNormal && c.inicio.isSome && c.celebracao.isSome &&
    c.entidadeQueAutorizou

/-- Source: Lei 35/2014 [anexo] art. 40 n.ºs 1 e 2 (vigor 1900-01-01). Written, signed and complete. -/
def forma40Ok (c : Contrato40) : Bool := c.escrito && c.assinadoPelasPartes && indicacoes40Ok c

/-- Source: Lei 35/2014 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Start of the contract: the date stated, or else the date
it was made. `none` when the document has neither. -/
def inicio40 (c : Contrato40) : Option Date := c.inicio <|> c.celebracao

/-- Source: Lei 35/2014 [anexo] art. 40 n.º 4 (vigor 1900-01-01). Whether the employer complied: if the signatures or any
particular are missing and the worker asked for it on `requerimento`, the correction is due within 30 days of that. -/
def correcao40Ok (fim : Contagem) (c : Contrato40) (requerimento correcao : Option Dia) : Bool :=
  (c.assinadoPelasPartes && indicacoes40Ok c) || match requerimento with
    | none => true
    | some r => feitoAte correcao (fim r 30)

/-! ## Art. 46 — assessment during probation -/

/-- Who follows and assesses the worker. -/
inductive Avaliador46 | juri | superiorHierarquicoImediato
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 46 n.ºs 1 e 2 (vigor 1900-01-01). A jury; in fixed-term bonds, the immediate
superior. -/
def avaliador46 (aTermo : Bool) : Avaliador46 := if aTermo then .superiorHierarquicoImediato else .juri

/-- Source: Lei 35/2014 [anexo] art. 46 n.º 4 (vigor 1900-01-01). Pass mark, in hundredths, on the scale of 0 to 20: 14 for
careers or categories of complexity 3, 12 for the others. -/
def minimo46 (grau3 : Bool) : Nat := if grau3 then 1400 else 1200

/-- Source: Lei 35/2014 [anexo] art. 46 n.ºs 3 e 4 (vigor 1900-01-01). Result of the final assessment, which must take
into account the elements collected, the worker's report and the results of training; `none` if the mark is off the scale
or one of them was ignored. -/
def sucesso46 (grau3 considerouElementos considerouRelatorio considerouFormacao : Bool) (nota : Nat) : Option Bool :=
  if considerouElementos && considerouRelatorio && considerouFormacao && decide (nota ≤ 2000)
  then some (decide (minimo46 grau3 ≤ nota)) else none

/-- Source: Lei 35/2014 [anexo] art. 46 n.º 5 (vigor 1900-01-01). The end of probation is marked by a written act that
states the result of the final assessment. -/
def atoFinal46Ok (escrito indicaResultado : Bool) : Bool := escrito && indicaResultado

/-! ## Art. 64 — information on fixed-term contracts -/

/-- Source: Lei 35/2014 [anexo] art. 64 n.º 1 (vigor 1900-01-01). The making (with its legal ground) and the end of a
fixed-term contract are notified within five working days to the works council and to each representative union, including
the worker's own. `comunicacoes` has the day of notice to each addressee. -/
def comunicacao64Ok (C : Cal) (facto : Dia) (eCelebracao indicaFundamentoLegal : Bool)
    (comunicacoes : List (Option Dia)) : Bool :=
  (!eCelebracao || indicaFundamentoLegal) && comunicacoes.all (feitoAte · (addC C.biz facto 5))

/-- Source: Lei 35/2014 [anexo] art. 64 n.º 2 (vigor 1900-01-01). The reason for not renewing the contract of a pregnant
worker, or one who recently gave birth or is breastfeeding, goes to the gender equality body within five working days.
The article does not name the starting event: `naoRenovacao` is the day of the non-renewal. -/
def igualdade64Ok (C : Cal) (gravidaPuerperaOuLactante : Bool) (naoRenovacao : Dia) (comunicacaoDoMotivo : Option Dia) :
    Bool :=
  !gravidaPuerperaOuLactante || feitoAte comunicacaoDoMotivo (addC C.biz naoRenovacao 5)

/-- Source: Lei 35/2014 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Permanent posts available must be posted up. -/
def afixacao64Ok (haPostosPermanentesDisponiveis afixado : Bool) : Bool := !haPostosPermanentesDisponiveis || afixado

/-! ## Art. 77 — non-competition agreement -/

/-- A clause limiting the worker's activity after the bond ends. -/
structure Pacto77 where
  escrito : Bool
  noContratoOuNoAcordoDeCessacao : Bool
  prejuizoEfetivo : Bool                  -- b) the activity can really harm the employer
  compensacaoAtribuida : Bool             -- c)
  confiancaOuInformacaoSensivel : Bool    -- n.º 5
  cessacao : Date
  fimDaLimitacao : Date

/-- Source: Lei 35/2014 [anexo] art. 77 n.ºs 2 e 5 (vigor 1900-01-01). Longest limitation, in months after the bond ends:
two years, or three for posts of special trust or with access to sensitive information. -/
def maxMeses77 (confiancaOuInformacaoSensivel : Bool) : Nat := if confiancaOuInformacaoSensivel then 36 else 24

/-- Source: Lei 35/2014 [anexo] art. 77 n.ºs 1, 2 e 5 (vigor 1900-01-01). The clause is lawful only if all the conditions
hold; a clause that harms the freedom to work and does not meet them is void (n.º 1). -/
def licito77 (p : Pacto77) : Bool :=
  p.escrito && p.noContratoOuNoAcordoDeCessacao && p.prejuizoEfetivo && p.compensacaoAtribuida &&
    decide (p.fimDaLimitacao ≤ addMonths p.cessacao (maxMeses77 p.confiancaOuInformacaoSensivel))

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 2 c) (vigor 1900-01-01). Compensation, reading 1: equal to what the employer
spent on the worker's training, less an equitable reduction. -/
def compensacao77Formacao (despesaFormacao reducaoEquitativa : Nat) : Nat := despesaFormacao - reducaoEquitativa

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 2 c) (vigor 1900-01-01). Compensation, reading 2: the agreed amount, which can
be reduced by an amount equivalent to what the employer spent on training. -/
def compensacao77Reducao (acordada despesaFormacao : Nat) : Nat := acordada - despesaFormacao

/-- The two readings of n.º 2 c) move in opposite directions: training costs raise the compensation in the first and lower
it in the second. With no training costs the first leaves nothing to pay and the second leaves the full amount. -/
theorem art77_leituras_compensacao (acordada f f' : Nat) (h : f ≤ f') :
    compensacao77Formacao f 0 ≤ compensacao77Formacao f' 0 ∧
    compensacao77Reducao acordada f' ≤ compensacao77Reducao acordada f ∧
    compensacao77Formacao 0 0 = 0 ∧ compensacao77Reducao acordada 0 = acordada := by
  unfold compensacao77Formacao compensacao77Reducao
  exact ⟨by omega, by omega, rfl, rfl⟩

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 3 (vigor 1900-01-01). After an unlawful dismissal, or termination by the worker
with just cause for an unlawful act of the employer, the compensation `c` of n.º 2 c) is raised to the equivalent of the
base pay due when the bond ended. Both amounts are for the same period. -/
def elevada77 (despedimentoIlicitoOuJustaCausa : Bool) (c remuneracaoBase : Nat) : Nat :=
  if despedimentoIlicitoOuJustaCausa then max c remuneracaoBase else c

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 3 (vigor 1900-01-01). The employer can rely on a lawful clause only if, in
those cases, the compensation was raised. -/
def invocavel77 (licito despedimentoIlicitoOuJustaCausa compensacaoElevada : Bool) : Bool :=
  licito && (!despedimentoIlicitoOuJustaCausa || compensacaoElevada)

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 4 (vigor 1900-01-01). Earnings `g` from an activity started after the bond ended
are deducted from the raised compensation `e`. Reading 1: deduction goes down to the amount `c` of n.º 2 c). -/
def liquida77Piso (e c g : Nat) : Nat := max c (e - g)

/-- Source: Lei 35/2014 [anexo] art. 77 n.º 4 (vigor 1900-01-01). Reading 2: at most the amount `c` is deducted. -/
def liquida77Teto (e c g : Nat) : Nat := e - min g c

/-- Which reading of n.º 4 favours the worker depends on whether the raised compensation is at least twice the amount of
n.º 2 c); they agree while the earnings exceed neither `c` nor `e - c`. -/
theorem art77_leituras_deducao (e c g : Nat) (hce : c ≤ e) :
    (2 * c ≤ e → liquida77Piso e c g ≤ liquida77Teto e c g) ∧
    (e ≤ 2 * c → liquida77Teto e c g ≤ liquida77Piso e c g) ∧
    (g ≤ c → g ≤ e - c → liquida77Piso e c g = liquida77Teto e c g) := by
  simp only [liquida77Piso, liquida77Teto]; omega

/-! ## Art. 78 — minimum-stay agreement -/

/-- Source: Lei 35/2014 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Lawful when pay is not reduced, the period is at most
three years, and it offsets extraordinary and proven training expenses of the employer. -/
def licito78 (semDiminuicaoDeRemuneracao despesasExtraordinarias comprovadas : Bool) (inicio fim : Date) : Bool :=
  semDiminuicaoDeRemuneracao && despesasExtraordinarias && comprovadas && decide (fim ≤ addMonths inicio 36)

/-- Source: Lei 35/2014 [anexo] art. 78 n.ºs 1 e 2 (vigor 1900-01-01). What a worker who leaves on day `saida` must return.
Before the agreed end it is the whole of the amounts spent: the article has no reduction for the time served. Nothing is
owed if the worker ended the bond with just cause, or if the dismissal was declared unlawful and he does not choose
reinstatement. -/
def restituicao78 (despesas : Nat) (saida fim : Date) (justaCausa despedimentoIlicito optaPelaReintegracao : Bool) :
    Nat :=
  if justaCausa || (despedimentoIlicito && !optaPelaReintegracao) then 0
  else if saida < fim then despesas else 0

/-! ## Art. 81 — related functions -/

/-- Source: Lei 35/2014 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Functions outside the description of the post can be
assigned if related or functionally linked, with adequate qualification and no professional devaluation. -/
def funcoesAfins81 (afinsOuLigadas qualificacaoAdequada desvalorizacao : Bool) : Bool :=
  afinsOuLigadas && qualificacaoAdequada && !desvalorizacao

/-- Source: Lei 35/2014 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Minimum yearly hours of training owed to the worker when
the related functions need special qualifications. -/
def formacaoAnual81 (exigemEspeciaisQualificacoes : Bool) : Nat := if exigemEspeciaisQualificacoes then 10 else 0

/-! ## Art. 84 — general and special careers -/

/-- Which bodies and services need the posts of a career, for their own activity. -/
inductive Necessidade84 | generalidadeDosServicos | apenasUmOuAlguns
  deriving DecidableEq, Repr

/-- Art. 84 n.º 1. -/
inductive Natureza84 | geral | especial
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 84 n.ºs 1 a 3 (vigor 1900-01-01). General careers are those that most bodies need;
special careers those that only one or some need. -/
def natureza84 : Necessidade84 → Natureza84
  | .generalidadeDosServicos => .geral
  | .apenasUmOuAlguns => .especial

/-- Source: Lei 35/2014 [anexo] art. 84 n.º 4 (vigor 1900-01-01). A special career can be created only if a) its content
cannot be absorbed by the general careers, b) its duties are more demanding, and c) entry requires a specific course of at
least six months or a certain degree or professional title. `cursoMeses` is `none` if no course is required. -/
def podeCriarEspecial84 (absorvivelPelasGerais deveresMaisExigentes : Bool) (cursoMeses : Option Nat)
    (exigeGrauOuTitulo : Bool) : Bool :=
  !absorvivelPelasGerais && deveresMaisExigentes &&
    ((match cursoMeses with | some m => decide (6 ≤ m) | none => false) || exigeGrauOuTitulo)

/-- Source: Lei 35/2014 [anexo] art. 84 n.º 5 (vigor 1900-01-01). The worker can meet the requirement of n.º 4 c) (course
passed, degree or title) until the end of the probation period. -/
def requisitoCumprido84 (obtido : Option Date) (fimPeriodoExperimental : Date) : Bool :=
  match obtido with
  | some d => decide (d ≤ fimPeriodoExperimental)
  | none => false

/-- With the probation periods of art. 49 n.º 1, a course of six months started on the first day fits into probation only at
complexity 3 (240 days): six months are never less than 181 days. Special careers may set another period (49 n.º 4). -/
theorem seis_meses_no_periodo_experimental (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) (c : Carreira) :
    (addMonths t 6).toDays - t.toDays ≤ probIndet c ↔ c = .tecnicoSuperior := by
  have := Law.Prazos.six_months_span t hv hy
  cases c <;> simp [probIndet] <;> omega

/-! ## Art. 88 — the general careers -/

/-- Source: Lei 35/2014 [anexo] art. 88 n.º 1 (vigor 1900-01-01). The general careers. -/
def carreirasGerais88 : List Carreira := [.tecnicoSuperior, .assistenteTecnico, .assistenteOperacional]

/-- Source: Lei 35/2014 [anexo] art. 88 n.º 3 (vigor 1900-01-01). Posts of coordenador técnico can be planned if there are
flexible units at the level of a section, or at least 10 assistentes técnicos of the sector to coordinate. -/
def coordenadorTecnico88 (haUnidadesNivelSeccao : Bool) (assistentesTecnicosACoordenar : Nat) : Bool :=
  haUnidadesNivelSeccao || decide (10 ≤ assistentesTecnicosACoordenar)

/-- Source: Lei 35/2014 [anexo] art. 88 n.º 4 (vigor 1900-01-01). Posts of encarregado geral operacional: at least three
encarregados operacionais of the sector to coordinate. -/
def encarregadoGeral88 (encarregadosACoordenar : Nat) : Bool := decide (3 ≤ encarregadosACoordenar)

/-- Source: Lei 35/2014 [anexo] art. 88 n.º 5 (vigor 1900-01-01). Posts of encarregado operacional: at least 10 assistentes
operacionais of the sector to coordinate. -/
def encarregadoOperacional88 (assistentesACoordenar : Nat) : Bool := decide (10 ≤ assistentesACoordenar)

/-- N.ºs 4 and 5 together: an encarregado geral needs at least 30 assistentes operacionais below him, when each
encarregado has a team of his own (`equipas` has the size of each team). -/
theorem art88_encarregado_geral_30 (equipas : List Nat) (hg : encarregadoGeral88 equipas.length = true)
    (h : ∀ n ∈ equipas, encarregadoOperacional88 n = true) : 30 ≤ equipas.sum := by
  have key : ∀ l : List Nat, (∀ n ∈ l, encarregadoOperacional88 n = true) → 10 * l.length ≤ l.sum := by
    intro l
    induction l with
    | nil => simp
    | cons a l ih =>
      intro hl
      have h1 := hl a (by simp)
      have h2 := ih (fun n hn => hl n (by simp [hn]))
      simp [encarregadoOperacional88] at h1
      simp only [List.length_cons, List.sum_cons]; omega
  have h1 := key equipas h
  simp [encarregadoGeral88] at hg
  omega

/-! ## Arts. 94, 95, 96, 98 — who must agree to mobility -/

/-- Facts for which the worker's agreement can never be waived (art. 94 n.ºs 2 e 3). -/
structure Destino94 where
  categoriaInferiorDaMesmaCarreira : Bool
  carreiraDeGrauInferior : Bool
  servicoSemVinculosPorTempoIndeterminado : Bool
  previstaMaisDeUmAno : Bool
  trabalhadorEmRequalificacao : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 94 n.ºs 2 e 3 (vigor 1900-01-01). The worker's agreement can never be waived for a lower
category or a career of lower complexity, nor for a service that cannot create permanent bonds when the mobility may exceed
one year, unless (in this second case) the worker is in requalification. -/
def acordoIndispensavel94 (m : Destino94) : Bool :=
  m.categoriaInferiorDaMesmaCarreira || m.carreiraDeGrauInferior ||
    (m.servicoSemVinculosPorTempoIndeterminado && m.previstaMaisDeUmAno && !m.trabalhadorEmRequalificacao)

/-- Source: Lei 35/2014 [anexo] art. 95 n.ºs 1 e 3 (vigor 1900-01-01). Greatest distance (metres, inclusive) from home to the
workplace for waiving the worker's agreement: 60 km, or 30 km for categories of complexity 1 or 2. -/
def limite95 (grau1ou2 : Bool) : Nat := if grau1ou2 then 30000 else 60000

/-- Source: Lei 35/2014 [anexo] art. 95 n.ºs 1 e 3 (vigor 1900-01-01). The worker's agreement is waived within that distance
if a) the new post is in the municipality of residence or a neighbouring one, or b) he lives in the metropolitan area of
Lisbon or Porto and the post is in a municipality of either area or next to it. -/
def dispensa95 (grau1ou2 : Bool) (distancia : Nat) (concelhoDaResidenciaOuConfinante resideEmAreaMetropolitana
    postoEmAreaMetropolitanaOuConfinante : Bool) : Bool :=
  decide (distancia ≤ limite95 grau1ou2) &&
    (concelhoDaResidenciaOuConfinante || (resideEmAreaMetropolitana && postoEmAreaMetropolitanaOuConfinante))

/-- Source: Lei 35/2014 [anexo] art. 95 n.º 2 (vigor 1900-01-01). The worker can ask to be excused, on the ground of serious
harm to his personal life, within 10 days of being told of the decision. -/
def escusa95 (fim : Contagem) (comunicacao : Dia) (requerimento : Option Dia) (prejuizoSerio : Bool) : Bool :=
  feitoAte requerimento (fim comunicacao 10) && prejuizoSerio

/-- The facts of art. 98 n.º 1. -/
structure Excecional98 where
  entreUnidadesDesconcentradasDoMesmoServico : Bool   -- a)
  funcoesDaCategoria : Bool                           -- b)
  postoIdenticoNoDestino : Bool                       -- b)
  inicio : Date                                       -- c)
  fim : Date                                          -- c)
  ajudasDeCusto : Bool                                -- d)

/-- Source: Lei 35/2014 [anexo] art. 98 n.º 1 a) a d) (vigor 1900-01-01). The cumulative conditions: deconcentrated units of
one service, functions of the worker's category and an identical post, at most one year, allowances paid throughout. -/
def condicoes98 (e : Excecional98) : Bool :=
  e.entreUnidadesDesconcentradasDoMesmoServico && e.funcoesDaCategoria && e.postoIdenticoNoDestino &&
    decide (e.fim ≤ addMonths e.inicio 12) && e.ajudasDeCusto

/-- Source: Lei 35/2014 [anexo] art. 98 n.º 1 (vigor 1900-01-01). Exceptionally the worker's agreement is waived for a post
more than 60 km (distance in metres) from his home. -/
def dispensa98 (distancia : Nat) (e : Excecional98) : Bool := decide (60000 < distancia) && condicoes98 e

/-- How the workers are chosen under art. 98. -/
inductive Selecao98 | interessados | criteriosObjetivos
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 98 n.ºs 2 a 4 (vigor 1900-01-01). After the available workers and the needs are assessed
and published on the intranet, the volunteers who meet the requirements are taken; if they are too few, objective criteria
set by the head of the service, approved by the Government member and published, apply. `none`: not yet possible. -/
def selecao98 (apuradoEDivulgado : Bool) (necessidades interessadosComRequisitos : Nat)
    (criteriosAprovadosEPublicitados : Bool) : Option Selecao98 :=
  if !apuradoEDivulgado then none
  else if necessidades ≤ interessadosComRequisitos then some .interessados
  else if criteriosAprovadosEPublicitados then some .criteriosObjetivos else none

/-- Source: Lei 35/2014 [anexo] art. 98 n.º 5 (vigor 1900-01-01). A worker selected by the criteria can ask to be excused,
invoking and proving serious harm to his personal life, within 10 days of being told of the decision. -/
def escusa98 (fim : Contagem) (selecao : Selecao98) (comunicacao : Dia) (pedido : Option Dia)
    (prejuizoSerioDemonstrado : Bool) : Bool :=
  selecao == .criteriosObjetivos && feitoAte pedido (fim comunicacao 10) && prejuizoSerioDemonstrado

/-- Source: Lei 35/2014 [anexo] art. 98 n.º 6 (vigor 1900-01-01). A new mobility under this article only after two years,
unless the worker agrees; he then keeps the right to allowances. `fimDaAnterior` is the end of the previous one. -/
def novaMobilidade98Ok (fimDaAnterior : Option Date) (t : Date) (acordo ajudasDeCusto : Bool) : Bool :=
  match fimDaAnterior with
  | none => true
  | some f => decide (addMonths f 24 ≤ t) || (acordo && ajudasDeCusto)

/-- Source: Lei 35/2014 [anexo] art. 96 n.ºs 1 e 2 (vigor 1900-01-01). In the direct and indirect administration of the State
the agreement of the service of origin is waived a) for a service or unit outside the two metropolitan areas, or b) six
months after that service refused (`recusa`) for the same worker, even for another destination. For three years after a
mobility under b) (`ultimaPorB`) the worker cannot benefit from the waiver again. -/
def dispensaOrigem96 (administracaoDoEstado foraDasAreasMetropolitanas : Bool) (recusa ultimaPorB : Option Date)
    (t : Date) : Bool :=
  administracaoDoEstado &&
    (foraDasAreasMetropolitanas || match recusa with
      | some r => decide (addMonths r 6 ≤ t)
      | none => false) &&
    match ultimaPorB with
      | some u => decide (addMonths u 36 ≤ t)
      | none => true

/-- Agreements and decisions behind a mobility. The two waivers are the results of arts. 95 or 98 and of art. 96. -/
structure Mobilidade94 where
  destino : Destino94
  aceitacaoDoTrabalhador : Bool
  dispensaDoTrabalhador : Bool
  acordoDaOrigem : Bool
  dispensaDaOrigem : Bool
  acordoDoDestino : Bool
  despachoDoMembroDoGoverno : Bool
  servicosDoMesmoMinisterio : Bool
  entreUnidadesOrganicas : Bool
  decisaoDoServico : Bool

/-- Source: Lei 35/2014 [anexo] art. 94 n.ºs 1 a 3 (vigor 1900-01-01). The worker's position is settled: he accepts, or his
agreement is waived and can be waived. -/
def trabalhador94Ok (m : Mobilidade94) : Bool :=
  m.aceitacaoDoTrabalhador || (m.dispensaDoTrabalhador && !acordoIndispensavel94 m.destino)

/-- Source: Lei 35/2014 [anexo] art. 94 n.º 1 (vigor 1900-01-01). Ways to bring about a mobility: a) and b) agreement of both
services (that of the origin may be waived by art. 96); c) decision of the destination and despacho of the Government
member, between services of the ministry; d) decision of the service, between its units. -/
def mobilidade94Ok (m : Mobilidade94) : Bool :=
  trabalhador94Ok m &&
    ((m.acordoDoDestino && (m.acordoDaOrigem || m.dispensaDaOrigem)) ||
     (m.acordoDoDestino && m.despachoDoMembroDoGoverno && m.servicosDoMesmoMinisterio) ||
     (m.entreUnidadesOrganicas && m.decisaoDoServico))

/-- FINDING. All other conditions of arts. 95 and 98 being met, for categories of complexity 1 or 2 the worker's agreement
cannot be waived exactly between 30 and 60 km; beyond 60 km it can be waived again. For complexity 3 there is no gap. -/
theorem art95_98_lacuna (d : Nat) (e : Excecional98) (he : condicoes98 e = true) :
    ((dispensa95 true d true true true || dispensa98 d e) = false ↔ 30000 < d ∧ d ≤ 60000) ∧
    (dispensa95 false d true true true || dispensa98 d e) = true := by
  simp [dispensa95, dispensa98, limite95, he]; omega

/-! ## Art. 99 — consolidation of mobility in the category -/

/-- Where the mobility in the category takes place. -/
inductive Ambito99
  | mesmoServicoMesmaAtividade     -- n.º 1
  | mesmoServicoOutraAtividade     -- n.º 2
  | entreServicos                  -- n.º 3
  deriving DecidableEq, Repr

/-- The facts on which consolidation depends. -/
structure Consolidacao99 where
  ambito : Ambito99
  excecional : Bool                       -- mobility under art. 98
  decisaoDoDirigente : Bool               -- head of the service (of destination, in n.º 3)
  acordoDoTrabalhador : Bool
  acordoExigidoNaConstituicao : Bool      -- the worker's agreement was needed to set up the mobility
  acordoDaOrigem : Bool
  acordoDaOrigemExigido : Bool            -- the origin's agreement was needed to set up the mobility
  alteraAtividade : Bool
  postoPrevistoNoMapa : Bool
  inicio : Date
  hoje : Date
  diasPeriodoExperimental : Nat           -- probation required for the category

/-- Source: Lei 35/2014 [anexo] art. 99 n.º 3 b) (vigor 2017-06-01). The mobility lasted at least six months, or the probation
period of the category if that is longer. -/
def duracao99Ok (inicio hoje : Date) (diasPeriodoExperimental : Nat) : Bool :=
  decide (addMonths inicio 6 ≤ hoje) && decide (inicio.toDays + diasPeriodoExperimental ≤ hoje.toDays)

/-- Source: Lei 35/2014 [anexo] art. 99 n.º 3 (vigor 2017-06-01). The four cumulative conditions between two services. -/
def condicoes99n3 (c : Consolidacao99) : Bool :=
  (!c.acordoDaOrigemExigido || c.acordoDaOrigem) &&                                             -- a)
  duracao99Ok c.inicio c.hoje c.diasPeriodoExperimental &&                                      -- b)
  (!(c.acordoExigidoNaConstituicao || c.alteraAtividade) || c.acordoDoTrabalhador) &&           -- c)
  c.postoPrevistoNoMapa                                                                         -- d)

/-- Source: Lei 35/2014 [anexo] art. 99 n.ºs 1, 2, 3 e 7 (vigor 2017-06-01). Whether the mobility is consolidated. The head
decides; the worker's agreement is needed in the same activity only if it was needed at the start, always in a different
activity, and always in exceptional mobility. -/
def consolida99 (c : Consolidacao99) : Bool :=
  c.decisaoDoDirigente && (!c.excecional || c.acordoDoTrabalhador) && match c.ambito with
    | .mesmoServicoMesmaAtividade => !c.acordoExigidoNaConstituicao || c.acordoDoTrabalhador
    | .mesmoServicoOutraAtividade => c.acordoDoTrabalhador
    | .entreServicos => condicoes99n3 c

/-- Effects of consolidation. -/
structure Efeitos99 where
  periodoExperimental : Bool
  posicaoRemuneratoria : Nat
  ajudasDeCusto : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 99 n.ºs 4, 5, 7 e 8 (vigor 2017-06-01). No probation before or after; the pay position of
origin is kept; after exceptional mobility the right to allowances ends. -/
def efeitos99 (posicaoDeOrigem : Nat) (excecional recebiaAjudasDeCusto : Bool) : Efeitos99 :=
  ⟨false, posicaoDeOrigem, recebiaAjudasDeCusto && !excecional⟩

/-- Source: Lei 35/2014 [anexo] art. 99 n.ºs 3, 9 e 10 (vigor 2017-06-01). Consolidation of a cedência de interesse público: a
previous permanent public bond, the same career and category, a public employer as host, the conditions of n.º 3, the
consent of the competent Government member and the favourable prior opinion of Finance and Public Administration. -/
def consolidaCedencia99 (c : Consolidacao99) (vinculoPrevioPorTempoIndeterminado mesmaCarreiraECategoria
    cessionariaEmpregadorPublico despachoDeConcordancia parecerPrevioFavoravel : Bool) : Bool :=
  c.decisaoDoDirigente && condicoes99n3 c && vinculoPrevioPorTempoIndeterminado && mesmaCarreiraECategoria &&
    cessionariaEmpregadorPublico && despachoDeConcordancia && parecerPrevioFavoravel

/-- In the general careers the alternative "duração do período experimental" of n.º 3 b) matters only at complexity 3: the
180 days of assistente técnico are always less than six months, so six months are enough. -/
theorem art99_experimental_so_grau3 (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) (c : Carreira) :
    (addMonths t 6).toDays < t.toDays + probIndet c ↔ c = .tecnicoSuperior := by
  have := Law.Prazos.six_months_span t hv hy
  cases c <;> simp [probIndet] <;> omega

/-! ## Art. 103 — operating and opening hours -/

/-- Source: Lei 35/2014 [anexo] art. 103 n.ºs 1 e 2 (vigor 2016-07-01). Normal operating hours (minutes from midnight) start no
earlier than 8:00, end no later than 20:00 and are posted up for the workers; services with special hours are outside. -/
def funcionamento103Ok (regimeEspecial : Bool) (inicio fim : Nat) (afixado : Bool) : Bool :=
  regimeEspecial || (decide (8 * 60 ≤ inicio) && decide (inicio < fim) && decide (fim ≤ 20 * 60) && afixado)

/-- Source: Lei 35/2014 [anexo] art. 103 n.ºs 3 e 4 (vigor 2016-07-01). Opening hours to the public are no longer than the
operating hours, and their start and end are posted up. -/
def atendimento103Ok (funcionamento atendimento : Nat) (afixado : Bool) : Bool :=
  decide (atendimento ≤ funcionamento) && afixado

/-- Source: Lei 35/2014 [anexo] art. 103 n.º 4 (vigor 2016-07-01). The target ("tendencialmente"), not a strict duty: at least
seven hours a day, morning and afternoon. -/
def atendimento103Tendencial (atendimento : Nat) (manha tarde : Bool) : Bool :=
  decide (7 * 60 ≤ atendimento) && manha && tarde

/-! ## Art. 115 — shift work -/

/-- Source: Lei 35/2014 [anexo] art. 115 n.º 2 (vigor 1900-01-01). Shifts of different staff are compulsory when the operating
hours exceed the maximum normal working period (`maximo`, seven hours in art. 105 n.º 1 a)). -/
def turnosObrigatorios115 (funcionamento maximo : Nat) : Bool := decide (maximo < funcionamento)

/-- A shift as worked: stretches of continuous work and the interruptions between them (minutes). -/
structure TurnoDiario where
  blocos : List Nat
  pausas : List Nat
  bemFormado : blocos.length = pausas.length + 1

/-- Source: Lei 35/2014 [anexo] art. 115 n.º 4 d) (vigor 1900-01-01). Working time of the shift: interruptions for rest or meals
of at most 30 minutes are included. -/
def tempoContado115 (t : TurnoDiario) : Nat := t.blocos.sum + (t.pausas.filter (fun p => decide (p ≤ 30))).sum

/-- Source: Lei 35/2014 [anexo] art. 115 n.ºs 3 e 4 c) e d) (vigor 1900-01-01). A shift does not exceed the maximum normal
period, and no stretch of continuous work exceeds five hours. -/
def turno115Ok (maximo : Nat) (t : TurnoDiario) : Bool :=
  decide (tempoContado115 t ≤ maximo) && t.blocos.all (fun b => decide (b ≤ 5 * 60))

/-- Source: Lei 35/2014 [anexo] art. 115 n.º 4 a), b) e f) (vigor 1900-01-01). Rules on the sequence of shifts: they rotate, with
regular variation; in services that run permanently no more than six working days in a row; a change of shift only after the
rest day. -/
def sequencia115Ok (rotativos servicoPermanente : Bool) (maxDiasConsecutivos : Nat)
    (todasAsMudancasAposDescanso : Bool) : Bool :=
  rotativos && (!servicoPermanente || decide (maxDiasConsecutivos ≤ 6)) && todasAsMudancasAposDescanso

/-- Source: Lei 35/2014 [anexo] art. 115 n.º 4 e) (vigor 1900-01-01). The weekly rest day falls on Sunday at least once in every
period of four weeks. `dom k`: in week `k` the rest day is Sunday. Reading: consecutive blocks of four weeks. -/
def domingo115Blocos (dom : Nat → Bool) : Prop := ∀ k, ∃ i < 4, dom (4 * k + i) = true

/-- Source: Lei 35/2014 [anexo] art. 115 n.º 4 e) (vigor 1900-01-01). Stricter reading: any four weeks in a row. -/
def domingo115Janela (dom : Nat → Bool) : Prop := ∀ k, ∃ i < 4, dom (k + i) = true

/-- A shift with no interruption counts at most five hours, so a full seven-hour shift needs at least one. -/
theorem art115_turno_completo_tem_pausa (t : TurnoDiario) (hok : turno115Ok ltfpDay t = true)
    (hfull : tempoContado115 t = ltfpDay) : t.pausas ≠ [] := by
  intro hp
  have hw := t.bemFormado
  rw [hp] at hw
  match hb : t.blocos, hw with
  | [b], _ =>
    simp [turno115Ok, tempoContado115, hb, hp] at hok hfull
    simp [ltfpDay] at hfull
    omega

/-- With one interruption of at most 30 minutes, a full seven-hour shift has at least 6 h 30 of actual work. -/
theorem art115_trabalho_efetivo (b1 b2 p : Nat) (hp : p ≤ 30) (h : tempoContado115 ⟨[b1, b2], [p], rfl⟩ = ltfpDay) :
    6 * 60 + 30 ≤ b1 + b2 := by
  simp [tempoContado115, hp, ltfpDay] at h; omega

/-- Read as any four weeks, e) implies the reading by blocks; the latter still allows six weeks without a free Sunday. -/
theorem art115_domingo_leituras :
    (∀ dom, domingo115Janela dom → domingo115Blocos dom) ∧
    ∃ dom, domingo115Blocos dom ∧ (∀ i < 6, dom (1 + i) = false) := by
  refine ⟨fun dom h k => h (4 * k), fun n => n == 0 || decide (7 ≤ n), ?_, ?_⟩
  · intro k
    cases k with
    | zero => exact ⟨0, by omega, rfl⟩
    | succ k => exact ⟨3, by omega, by simp; omega⟩
  · intro i hi; simp; omega

/-- Arts. 103 n.º 2 and 115 n.º 3: normal operating hours never need more than two shifts of seven hours. -/
theorem art103_115_dois_turnos (i f : Nat) (a : Bool) (h : funcionamento103Ok false i f a = true) :
    f - i ≤ 2 * ltfpDay := by
  simp [funcionamento103Ok] at h; simp [ltfpDay]; omega

/-! ## Art. 116 — shift regimes -/

/-- The days of the week on which shifts are worked. -/
structure Semana116 where
  seg : Bool
  ter : Bool
  qua : Bool
  qui : Bool
  sex : Bool
  sab : Bool
  dom : Bool
  deriving DecidableEq, Repr

/-- All five days from Monday to Friday. -/
def Semana116.todosUteis (s : Semana116) : Bool := s.seg && s.ter && s.qua && s.qui && s.sex
/-- Some day from Monday to Friday. -/
def Semana116.algumUtil (s : Semana116) : Bool := s.seg || s.ter || s.qua || s.qui || s.sex

/-- Source: Lei 35/2014 [anexo] art. 116 n.º 1 (vigor 1900-01-01). Permanent: every day of the week. Extended weekly: all five
working days and Saturday or Sunday. Weekly: only from Monday to Friday. `none`: the article has no regime for it. -/
def regime116 (s : Semana116) : Option Turno :=
  if s.todosUteis && s.sab && s.dom then some .permanente
  else if s.todosUteis && (s.sab || s.dom) then some .prolongado
  else if s.algumUtil && !s.sab && !s.dom then some .semanal
  else none

/-- Art. 116 n.º 2. -/
inductive Extensao116 | total | parcial
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 116 n.º 2 (vigor 1900-01-01). Total with at least three daily working periods, partial with
only two; a single period is neither. -/
def extensao116 (periodosDiarios : Nat) : Option Extensao116 :=
  if 3 ≤ periodosDiarios then some .total else if periodosDiarios = 2 then some .parcial else none

/-- Source: Lei 35/2014 [anexo] art. 161 n.º 2 (vigor 1900-01-01). Percentages (milli-percent) that can be set for the shift
supplement, from the regime of art. 116. -/
def suplementoFixavel (s : Semana116) (taxa : Nat) : Prop := ∃ r, regime116 s = some r ∧ turnoAdm r taxa

/-- FINDING. A week with some work has no regime exactly when there is work at the weekend but not on all of Monday to
Friday. -/
theorem art116_sem_regime (s : Semana116) (h : (s.algumUtil || s.sab || s.dom) = true) :
    regime116 s = none ↔ (s.sab || s.dom) = true ∧ s.todosUteis = false := by
  obtain ⟨a, b, c, d, e, f, g⟩ := s
  revert h
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> decide

/-- FINDING, example: a service closed on Mondays and working Tuesday to Sunday. Art. 161 n.º 2 gives no percentage. -/
theorem art116_terca_a_domingo (taxa : Nat) : ¬ suplementoFixavel ⟨false, true, true, true, true, true, true⟩ taxa := by
  rintro ⟨r, hr, _⟩
  revert hr
  cases r <;> decide

/-! ## Art. 121 — record of overtime -/

/-- One entry of the list of workers who did overtime. -/
structure Registo121 where
  trabalhador : Nat
  dia : Date
  horasIndicadas : Bool
  diaDoDescansoCompensatorioIndicado : Bool

/-- Source: Lei 35/2014 [anexo] art. 121 n.º 1 (vigor 1900-01-01). On day `t` the employer complies if the entry, naming the
worker, the hours and the day of compensatory rest, exists, or if five years have gone by. The article does not say from
when: the day of the overtime is used. -/
def registo121Ok (t diaDoTrabalho : Date) (registo : Option Registo121) : Bool :=
  decide (addMonths diaDoTrabalho 60 ≤ t) || match registo with
    | some r => r.horasIndicadas && r.diaDoDescansoCompensatorioIndicado
    | none => false

/-! ## Arts. 124, 125 — weekly rest -/

/-- A day of the week, 0 = Monday … 6 = Sunday. -/
abbrev DiaSemana := Fin 7

/-- Grounds on which the rest days may be other than Sunday and Saturday (art. 124 n.ºs 3 e 4). -/
structure Excecao124 where
  servicoEncerraNoutrosDias : Bool           -- n.º 3
  continuidadeOuDescansoDeOutros : Bool      -- n.º 4 a)
  limpezaOuTrabalhosPreparatorios : Bool     -- b)
  sistemasEletronicosDeSeguranca : Bool      -- c)
  exposicoesEFeiras : Bool                   -- d)
  inspecaoDeAtividadesDeFimDeSemana : Bool   -- e)
  legislacaoEspecial : Bool                  -- f)
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 124 n.ºs 3 e 4 (vigor 1900-01-01). At least one of the grounds applies. -/
def excecao124 (e : Excecao124) : Bool :=
  e.servicoEncerraNoutrosDias || e.continuidadeOuDescansoDeOutros || e.limpezaOuTrabalhosPreparatorios ||
    e.sistemasEletronicosDeSeguranca || e.exposicoesEFeiras || e.inspecaoDeAtividadesDeFimDeSemana ||
    e.legislacaoEspecial

/-- Source: Lei 35/2014 [anexo] art. 124 n.ºs 2 a 4 (vigor 1900-01-01). One compulsory and one complementary rest day, which are
Sunday and Saturday respectively unless an exception applies. This leaves the five-day week of n.º 1. -/
def descanso124Ok (e : Excecao124) (obrigatorio complementar : DiaSemana) : Bool :=
  obrigatorio != complementar && ((obrigatorio == 6 && complementar == 5) || excecao124 e)

/-- How the complementary rest day is taken. -/
inductive Complementar124
  | diaInteiro
  /-- a) two periods; `adjacentes`: both immediately before or after the compulsory rest day. -/
  | doisPeriodos (adjacentes : Bool)
  /-- b) half a day next to the compulsory rest day; the minutes worked in the other half and in each of the five days. -/
  | meioDia (adjacente : Bool) (trabalhoNoMeioDia diario : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 124 n.º 5 (vigor 1900-01-01). Dividing the complementary rest day needs the nature of the
service or the public interest, and the worker's option. With half a day, the rest is taken off the normal period of the
other working days, and the weekly period (`semanal`) does not change. -/
def complementar124Ok (naturezaOuInteressePublico opcaoDoTrabalhador : Bool) (semanal : Nat) : Complementar124 → Bool
  | .diaInteiro => true
  | .doisPeriodos adj => naturezaOuInteressePublico && opcaoDoTrabalhador && adj
  | .meioDia adj meio diario => naturezaOuInteressePublico && opcaoDoTrabalhador && adj &&
      decide (5 * diario + meio = semanal)

/-- Source: Lei 35/2014 [anexo] art. 124 n.º 6 (vigor 1900-01-01). Workers of one household get the same rest days whenever
possible. -/
def agregado124Ok (possivel mesmosDias : Bool) : Bool := !possivel || mesmosDias

/-- In the 35-hour week, working half a normal day (3 h 30) on the complementary rest day shortens each of the other five
days by 42 minutes, to 6 h 18. -/
theorem art124_meio_dia (diario : Nat) :
    complementar124Ok true true ltfpWeek (.meioDia true (ltfpDay / 2) diario) = true ↔ diario = ltfpDay - 42 := by
  simp [complementar124Ok, ltfpWeek, ltfpDay]; omega

/-- Two days of the week that follow each other. -/
def contiguos (a b : DiaSemana) : Bool := a + 1 == b || b + 1 == a

/-- The grounds that exclude the addition of art. 125 n.º 1. -/
structure Exclusao125 where
  dirigenteOuChefeDeEquipaMultidisciplinar : Bool   -- n.º 2
  suplementarPorForcaMaiorOuAcidente : Bool         -- n.º 3 a)
  periodosFracionados : Bool                        -- n.º 3 b)
  continuidadeDoServico : Bool                      -- n.º 3 c), e.g. the activities of n.º 4
  acrescimoPrevisivelNoTurismo : Bool               -- n.º 5
  descansosCompensatoriosGarantidos : Bool          -- n.º 3 c), by collective instrument or individual agreement
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 125 n.ºs 2 a 5 (vigor 1900-01-01). When the addition does not apply. Continuity of service
and the predictable peaks of tourism count only if compensatory rest is guaranteed. -/
def excluido125 (x : Exclusao125) : Bool :=
  x.dirigenteOuChefeDeEquipaMultidisciplinar || x.suplementarPorForcaMaiorOuAcidente || x.periodosFracionados ||
    ((x.continuidadeDoServico || x.acrescimoPrevisivelNoTurismo) && x.descansosCompensatoriosGarantidos)

/-- Source: Lei 35/2014 [anexo] art. 125 n.ºs 1 a 5 (vigor 1900-01-01). Hours of the compulsory weekly rest: the day, plus the 11
hours of the minimum daily rest when the complementary rest day is not next to it. -/
def horasDescanso125 (obrigatorio complementar : DiaSemana) (x : Exclusao125) : Nat :=
  24 + if !contiguos obrigatorio complementar && !excluido125 x then 11 else 0

/-! ## Art. 129 — leave after a long impediment -/

/-- Source: Lei 35/2014 [anexo] art. 129 n.º 1 (vigor 1900-01-01). In the year the contract is suspended, the leave already due
that cannot be taken is paid, with the corresponding leave subsidy. `porDia` and `subsidioPorDia` are the values of one day. -/
def remuneracaoFeriasNaoGozadas129 (diasVencidosNaoGozados porDia subsidioPorDia : Nat) : Nat :=
  diasVencidosNaoGozados * (porDia + subsidioPorDia)

/-- Source: Lei 35/2014 [anexo] art. 129 n.º 2 (vigor 1900-01-01), art. 127 n.º 1 (vigor 1900-01-01). Leave in the year the
impediment ends: two working days for each complete month. -/
def ferias129 (mesesCompletos : Nat) : Nat := feriasCurto mesesCompletos

/-- Source: Lei 35/2014 [anexo] art. 129 n.º 3 (vigor 1900-01-01). Days that can still be taken in the following year, until 30
April, when the year ends before "o prazo referido no número anterior" (`prazoDecorrido`) or before the leave is taken. -/
def transitam129 (prazoDecorrido : Bool) (direito gozados : Nat) : Nat :=
  if !prazoDecorrido || decide (gozados < direito) then direito - gozados else 0

/-- Source: Lei 35/2014 [anexo] art. 129 n.º 3 (vigor 1900-01-01). Last day to take that leave, when the impediment ended in
year `ano`. -/
def limite129 (ano : Nat) : Date := ⟨ano + 1, 4, 30⟩

/-- Source: Lei 35/2014 [anexo] art. 129 n.º 4 (vigor 1900-01-01). If the contract ends after the impediment, the pay and leave
subsidy for the service of the year in which the suspension began. Scaled by the days of that year (`diasDoAno`): the
statute does not say how to round. -/
def cessacao129 (feriasAnuais diasDeServico diasDoAno porDia subsidioPorDia : Nat) (_h : diasDeServico ≤ diasDoAno) : Nat :=
  feriasAnuais * diasDeServico * (porDia + subsidioPorDia)

/-- FINDING. Neither n.º 2 nor art. 127 sets a period that must go by. Whatever value is given to that condition, the days
carried over are the same: the words "antes de decorrido o prazo referido no número anterior" have no effect. -/
theorem art129_prazo_indiferente (p q : Bool) (direito gozados : Nat) :
    transitam129 p direito gozados = transitam129 q direito gozados := by
  unfold transitam129; cases p <;> cases q <;> simp <;> omega

/-- FINDING, alternative: if the period were the six months of work of the model (Lei 59/2008 art. 172 n.º 2), a worker
returning in November or December could take the leave only after 30 April, the last day allowed. -/
theorem art129_seis_meses_perde (y m d : Nat) (hm : m = 11 ∨ m = 12) (hd : 1 ≤ d) :
    limite129 y < addMonths ⟨y, m, d⟩ 6 := by
  show (limite129 y).key < (addMonths ⟨y, m, d⟩ 6).key
  rcases hm with rfl | rfl <;> simp [limite129, addMonths, Date.key, Date.daysInMonth] <;> omega

/-- The two days per month of n.º 2 never exceed the 22 working days of a normal year: a worker whose impediment ended during
the year has at most 11 complete months left. -/
theorem art129_ferias_ate_22 (meses : Nat) (h : meses ≤ 11) : ferias129 meses ≤ ferias 0 := by
  simp only [ferias129, feriasCurto, ferias]; omega

end Law.Acts.Lei_35_2014.P002
