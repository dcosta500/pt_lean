import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# RJASR (Lei 147/2015, annex I): fit and proper persons, reporting, matching and volatility adjustments, own funds, SCR

## Articles formalized
68.º (suitability: documentary proof, presumption), 69.º (accumulation of posts), 70.º (independence: majorities),
71.º (provisional suspension), 77.º (responsible actuary), 82.º (limits on regular reporting), 84.º (important events),
85.º (filing of accounts), 96.º (matching adjustment: conditions), 97.º (matching adjustment: calculation),
98.º (volatility adjustment), 109.º (ancillary own funds), 114.º (classification of own funds), 117.º (SCR principles),
120.º (basic SCR).

## Modelling choices and readings
* Periods in months run by calendar date (`addMonths`, Código Civil 279.º c)): the last day still belongs to the period,
  and "decorrido o prazo" is the day after it. Periods in days use `Date.addDays`. The transfer of a deadline that ends on
  a Sunday or holiday is not modelled. Dates not yet reached are `Option Date := none`.
* Assessments left to the ASF or to a court (gravity of a circumstance, "excessivamente oneroso", "adequado") are Boolean
  inputs. A `pode...` definition says that the legal conditions of a power are met, not that it must be used.
* 68.º n.º 3 to 5 list circumstances to be weighed "pelo menos": they are modelled as lists that an assessment must
  cover (`avaliacaoCompleta68_3`, `avaliacaoCompleta68_5`), not as grounds with a fixed consequence. 68.º n.º 6 says that
  a conviction does not by itself end suitability, so `idoneo` does not depend on it.
* 68.º n.º 12: "emitidos há mais de três meses" is read as: a document is accepted on the day of presentation if the
  presentation is not after the day that closes the three months counted from issue.
* 69.º n.º 5: "antecedência mínima de 30 dias" and "na falta de decisão dentro desse prazo": the notice is on time if
  the start is at least 30 days after the notice; silence is tacit non-opposition once the 30th day after the notice
  has passed.
* 71.º n.º 3 d): the suspension ends when 30 days have run since the suspension without the procedure having been
  started (and notified). A procedure started in time keeps the suspension alive; no maximum is set.
* 77.º n.º 6 c): "cinco anos consecutivos ou interpolados durante os sete anos que antecedem o pedido" is five years of
  activity out of the seven years before the request, as a list of seven Booleans.
* 82.º n.º 3, 4, 7, 8: the 20 % cap is a ceiling on the sum of the market shares of the undertakings that obtain the
  benefit, separately for Vida, Não Vida and resseguro (each call below is for one segment). The priority to the
  smallest shares is read as: no beneficiary has a larger share than an undertaking that could have been chosen and
  was not (ties allowed).
* 84.º: the months run from the date on which the breach "se verificou" (n.º 2) or "da sua constatação" (n.º 4, 5);
  both are taken as the same date, the input `incumprimento`.
* 85.º n.º 2 and 3 are cumulative ("sem prejuízo"): the accounts are late if they are after 15 days from the general
  meeting or after 15 April (15 June for consolidated accounts) of the year after the financial year.
* 96.º n.º 1: each condition is an input, except those with a number (e: the list of risks, f: 5 %, g: the surrender
  value, h: the assets with n.º 2 and 3). 96.º n.º 4 and n.º 6 are read together: the ban on going back to a calculation
  without the adjustment is lifted when n.º 6 makes the undertaking stop applying it.
* 97.º: spreads and rates are integers in one unit chosen by the caller (the 85 bp threshold of 98.º n.º 8 fixes basis
  points there). Percentages of a spread are kept exact by cross-multiplication. The matching adjustment is the difference
  of n.º 2 less the fundamental spread (n.º 3).
* 97.º n.º 6: the fundamental spread "é igual à soma" of two credit spreads (a) and "não pode ser inferior" to a fraction
  of the long-term average spread (b, c). Both readings are defined: `fsLiteral` (a and b/c at once) and `fsMax`.
* 98.º: spreads in basis points, and the adjustment is returned multiplied by 100 so that 65 % is exact.
* 109.º n.º 2: an element is ancillary own funds if it can be called to absorb losses, is not a basic own-fund element and has
  not already been paid in or called (n.º 4).
* 114.º: the rule yields a tier only when none of the other provisions ("artigo anterior", delegated act) classifies the
  element; this other classification is an input.
* 117.º, 120.º: the confidence level is in milli-percent (99,5 % is 99500).

## Findings
* `fsLiteral_none_iff`, `fsLiteral_sem_valor`: 97.º n.º 6 a) makes the fundamental spread equal to the sum of the two credit
  spreads, and b) and c) forbid it to be lower than 30 % (35 %) of the long-term average spread. Read literally, when the
  sum is below that floor no value satisfies the text; the text only gives a way out (n.º 8) when no reliable default
  statistics exist. The usual reading (`fsMax`, the larger of the two) needs words that are not there. It depends on
  reading "é igual" as a rule that the floors can override.

## Other properties
* `acrescimo_salto_85`: 98.º n.º 8 only adds the country difference when the country spread is above 85 bp, so with a zero
  currency spread the add-on jumps from 0 at 85 bp to 86 bp at 86 bp (a cliff, not an error).
* `maioria_minima`: the majority of 70.º n.º 3 and 4 needs more than half, so half of an even body does not suffice.
* `suspensao_sem_limite_com_procedimento`: 71.º n.º 3 has no end date for a suspension while a procedure is open.
* `inicio_no_ultimo_dia`: with exactly 30 days' notice (69.º n.º 5) tacit non-opposition is not yet formed on the start day.
* `entrega_iff_prazo`, `prazo85_no_maximo_abril`: the filing deadline of 85.º is never later than 15 April (15 June if consolidated).
* `combinacao_simetrica`: 96.º n.º 7 and 98.º n.º 11 forbid the same combination (one definition, `combinacaoCAVAValida`).
* `limite_5_por_cento_mortalidade`, `risco_fora_da_lista`, `proibicao_exemplo`: the edges of 96.º n.º 1 f), e) and n.º 6.
* `va_pais_com_acrescimo`, `acrescimo_monotono`: with the country add-on the volatility adjustment is 65 % of the country spread less the
  currency spread.
* `risco_em_falta`, `sem_parametros_proprios_fora_da_subscricao`: 117.º n.º 5 and 120.º n.º 9 as closed lists.
* `fs_ajustado_limita_ca`: the increase of the fundamental spread in 97.º n.º 4 is the smallest one that keeps the adjustment
  for non-investment-grade assets from exceeding that of investment grade.
* `prefixo_dentro_limite`, `prefixo_respeita_prioridade`: choosing undertakings by increasing market share until the
  20 % cap is reached satisfies 82.º n.º 3 and 4.

## Left out
* 68.º n.º 2, 4: the weighing of suitability (open-textured). 69.º n.º 2, 3, 6; 70.º n.º 1, 2: assessment criteria and
  references to the Código das Sociedades Comerciais. 77.º n.º 1 to 4, 11: duties and regulatory powers.
* 82.º n.º 9 items are only checked as a list. 84.º n.º 3, 6; 85.º n.º 1, 5, 6, 7: duties without a computable test.
* 96.º n.º 5 (immediate information); 97.º n.º 1, 5, 7 (rating agencies, statistics); 98.º n.º 2, 3, 10, 13:
  definitions of the portfolio and technical information given elsewhere.
* 120.º n.º 1, 3, 4, 6, 7: the aggregation formula of the annex is not in the text, and the allocation of operations to modules is a judgment.
-/

namespace Law.Acts.Lei_147_2015.P002
open Law
open Law.Civil.GeralObrigacoes (addMonths)

/-! ## Dates -/

/-- `t` is no later than the day that closes `k` months counted from `s`. -/
def emMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (t ≤ addMonths s k)

/-- `t` is after the day that closes `k` months counted from `s`. -/
def depoisDeMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (addMonths s k < t)

/-- `t` is after the day that closes `k` days counted from `s`. -/
def depoisDeDias (s : Date) (k : Nat) (t : Date) : Bool := decide (s.addDays k < t)

/-- The event has happened on or before `t`. -/
def ocorreuAte (e : Option Date) (t : Date) : Bool :=
  match e with
  | some d => decide (d ≤ t)
  | none => false

/-! ## Art. 68.º: suitability -/

/-- A circumstance listed in 68.º n.º 3. -/
inductive Circ68_3
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- All the circumstances of 68.º n.º 3 a) to h). -/
def todas68_3 : List Circ68_3 := [.a, .b, .c, .d, .e, .f, .g, .h]

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 3 (vigor 1900-01-01). The assessment of suitability covers at least all of
the circumstances a) to h) (their gravity is for the assessor). -/
def avaliacaoCompleta68_3 (consideradas : List Circ68_3) : Bool :=
  todas68_3.all fun x => decide (x ∈ consideradas)

/-- A situation listed in 68.º n.º 5. -/
inductive Sit68_5
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- All the situations of 68.º n.º 5 a) to f). -/
def todas68_5 : List Sit68_5 := [.a, .b, .c, .d, .e, .f]

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 5 (vigor 1900-01-01). The prognosis of n.º 4 takes into account at least all
of the situations a) to f). -/
def avaliacaoCompleta68_5 (consideradas : List Sit68_5) : Bool :=
  todas68_5.all fun s => decide (s ∈ consideradas)

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 1 e 6 (vigor 1900-01-01). Suitability is a requirement; a conviction (criminal,
administrative or other), even a final one, does not by itself decide it: the outcome is the weighed judgment. -/
def idoneo (juizoPonderado : Bool) (_condenado : Bool) : Bool := juizoPonderado

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 7 (vigor 1900-01-01). Suitability is deemed met for a person registered with
the Banco de Portugal or the CMVM, when that registration is subject to suitability conditions, unless later facts lead the
ASF to rule otherwise. -/
def idoneidadePresumida (registadoBdPOuCMVM registoExigeIdoneidade factosSuperveniente asfDecideContrario : Bool) : Bool :=
  registadoBdPOuCMVM && registoExigeIdoneidade && !(factosSuperveniente && asfDecideContrario)

/-- How the proof of suitability by a foreign person is given (68.º n.º 8 to 11). -/
structure ProvaIdoneidade where
  /-- A criminal record certificate (or equivalent) issued by the Member State of origin or of provenance (n.º 8). -/
  certificadoDoEstadoOrigem : Bool
  /-- An oath before a judicial or administrative authority or notary (n.º 9). -/
  juramento : Bool
  /-- A solemn declaration, where the oath is not provided for in the State (n.º 10). -/
  declaracaoSolene : Bool
  /-- The oath is provided for in the State. -/
  juramentoPrevistoNoEstado : Bool
  /-- The authority has issued the certificate of authenticity of the oath or declaration (n.º 11). -/
  certidaoAutenticidade : Bool
  deriving Repr

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 8 a 11 (vigor 1900-01-01). The documentary proof is the certificate of the State
of origin; if that State does not issue it, an oath, or where the oath does not exist in that State a solemn declaration,
which must come with the certificate of authenticity. -/
def provaDocumentalAceite (p : ProvaIdoneidade) : Bool :=
  p.certificadoDoEstadoOrigem ||
    (p.certidaoAutenticidade &&
      ((p.juramento && p.juramentoPrevistoNoEstado) || (p.declaracaoSolene && !p.juramentoPrevistoNoEstado)))

/-- Source: Lei 147/2015 [anexo] art. 68 n.º 12 (vigor 1900-01-01). A document or certificate is accepted at presentation only
if it was not issued more than three months before. -/
def emissaoRecente (emissao apresentacao : Date) : Bool := emMeses emissao 3 apresentacao

/-- Every document of the proof satisfies the three-month limit (n.º 12 applies to the documents of n.º 8 to 11). -/
def documentosRecentes (emissoes : List Date) (apresentacao : Date) : Bool :=
  emissoes.all fun e => emissaoRecente e apresentacao

theorem idoneo_independe_da_condenacao (j : Bool) : idoneo j true = idoneo j false := rfl

/-- A convicted person may be suitable and a person without conviction may not be. -/
theorem condenado_pode_ser_idoneo : idoneo true true = true ∧ idoneo false false = false := ⟨rfl, rfl⟩

/-- The presumption of n.º 7 falls only with both later facts and a contrary ruling of the ASF. -/
theorem presuncao_so_cai_com_ambos (b r f d : Bool) (hb : b = true) (hr : r = true) :
    idoneidadePresumida b r f d = false ↔ (f = true ∧ d = true) := by
  subst hb; subst hr; cases f <;> cases d <;> simp [idoneidadePresumida]

/-- A document issued on a date and presented three months later to the day is still valid; one day later it is not. -/
theorem emissao_recente_limite :
    emissaoRecente ⟨2024, 1, 15⟩ ⟨2024, 4, 15⟩ = true ∧ emissaoRecente ⟨2024, 1, 15⟩ ⟨2024, 4, 16⟩ = false := by decide

/-- A document issued on 31 January has until 30 April (the month has no day 31, so the period ends on its last day). -/
theorem emissao_recente_fim_de_mes :
    emissaoRecente ⟨2024, 1, 31⟩ ⟨2024, 4, 30⟩ = true ∧ emissaoRecente ⟨2024, 1, 31⟩ ⟨2024, 5, 1⟩ = false := by decide

/-! ## Art. 69.º: accumulation of posts -/

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 1 (vigor 1900-01-01). The ASF may oppose the accumulation when it considers it
liable to harm the posts held or to be held (serious conflicts of interest, insufficient availability). -/
def podeOporAcumulacao (asfConsideraPrejudicial : Bool) : Bool := asfConsideraPrejudicial

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 4 e 5 (vigor 1900-01-01). If the other post is in an entity supervised by the
ASF the opposition is decided in the member's authorisation request; otherwise the undertaking gives notice and the
30-day regime applies. -/
inductive Via69
  | pedidoDeAutorizacao
  | comunicacaoPrevia30Dias
  deriving DecidableEq, Repr

/-- The route for the accumulation. -/
def via69 (entidadeSupervisionadaPelaASF : Bool) : Via69 :=
  if entidadeSupervisionadaPelaASF then .pedidoDeAutorizacao else .comunicacaoPrevia30Dias

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 5 (vigor 1900-01-01). The notice is on time if given at least 30 days before
the date planned for starting the new functions. -/
def avisoAtempado (comunicacao inicio : Date) : Bool := decide (comunicacao.addDays 30 ≤ inicio)

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 5 (vigor 1900-01-01). On day `hoje` the ASF is deemed not to oppose: 30 days
have passed since the notice and it had not decided within them. -/
def naoOposicaoTacita (comunicacao : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  depoisDeDias comunicacao 30 hoje && !ocorreuAte decisao (comunicacao.addDays 30)

/-- With exactly 30 days' notice the tacit non-opposition is not yet formed on the day the functions start: the 30th day
after the notice is still within the period in which the ASF may decide. -/
theorem inicio_no_ultimo_dia (c : Date) : naoOposicaoTacita c none (c.addDays 30) = false := by
  have h1 : ¬ (c.addDays 30 < c.addDays 30) := by
    intro h; exact absurd (show (c.addDays 30).key < (c.addDays 30).key from h) (Nat.lt_irrefl _)
  simp [naoOposicaoTacita, depoisDeDias, h1]

/-- The day after the 30th day the silence has the effect of non-opposition (checked on a date). -/
theorem silencio_no_dia_31 :
    naoOposicaoTacita ⟨2024, 3, 1⟩ none ⟨2024, 3, 31⟩ = false ∧ naoOposicaoTacita ⟨2024, 3, 1⟩ none ⟨2024, 4, 1⟩ = true := by
  decide

/-! ## Art. 70.º: independence (majorities) -/

/-- Source: Lei 147/2015 [anexo] art. 70 n.º 3 e 4 (vigor 1900-01-01). The supervisory body, and the financial matters
committee of a general and supervisory board, must have a majority of independent members (more than half). -/
def maioriaIndependentes (independentes total : Nat) : Bool := decide (total < 2 * independentes)

theorem maioria_minima (i n : Nat) : maioriaIndependentes i n = true ↔ n / 2 + 1 ≤ i := by
  simp only [maioriaIndependentes, decide_eq_true_eq]; omega

/-- Half of an even-sized body is not a majority. -/
theorem metade_nao_basta (k : Nat) : maioriaIndependentes k (2 * k) = false := by
  simp [maioriaIndependentes]

/-! ## Art. 71.º: provisional suspension -/

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 1 (vigor 1900-01-01). The ASF may suspend a member of the management or
supervisory body provisionally in a situation of justified urgency and to prevent the risk of serious damage to sound and
prudent management or to financial stability. -/
def podeSuspender (urgenciaJustificada riscoGraveGestao riscoGraveEstabilidade : Bool) : Bool :=
  urgenciaJustificada && (riscoGraveGestao || riscoGraveEstabilidade)

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 2 (vigor 1900-01-01). The communication of the suspension must state its
preventive character. -/
def comunicacaoSuspensaoValida (mencionaCaraterPreventivo : Bool) : Bool := mencionaCaraterPreventivo

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 3 (vigor 2018-01-01). The suspension ends by decision of the ASF (a), by
cancellation of the registration (b), by a measure of 45.º n.º 3 (c), or when 30 days have run since the suspension without a
procedure having been started to decide b) or c) (d). -/
def cessaSuspensao (decisaoAsf registoCancelado medida45_3 : Bool) (suspensao : Date) (procedimentoIniciado : Option Date)
    (hoje : Date) : Bool :=
  decisaoAsf || registoCancelado || medida45_3 ||
    (depoisDeDias suspensao 30 hoje && !ocorreuAte procedimentoIniciado (suspensao.addDays 30))

/-- If the procedure is started within the 30 days, and none of a) to c) happens, the suspension never ends by the passing
of time: the text sets no maximum duration. -/
theorem suspensao_sem_limite_com_procedimento (s p hoje : Date) (hp : p ≤ s.addDays 30) :
    cessaSuspensao false false false s (some p) hoje = false := by
  simp [cessaSuspensao, ocorreuAte, hp]

/-! ## Art. 77.º: responsible actuary -/

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 6 c) (vigor 1900-01-01). At least five years of actuarial professional activity
in insurance or reinsurance in the seven years before the request, consecutive or not. The list has one entry per year, true if
the candidate worked as an actuary in that year. -/
def experienciaSuficiente (anos : List Bool) : Bool :=
  decide (anos.length ≤ 7) && decide (5 ≤ (anos.filter id).length)

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 6 (vigor 1900-01-01). The three cumulative conditions for certification of the
professional qualification: an adequate degree with actuarial and financial mathematics (a), maturity of knowledge (b),
experience (c). -/
def qualificacaoCertificavel (formacaoAdequada maturidadeConhecimentos : Bool) (anos : List Bool) : Bool :=
  formacaoAdequada && maturidadeConhecimentos && experienciaSuficiente anos

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 7 (vigor 1900-01-01). A function is incompatible with that of responsible actuary
if it belongs to one of the listed kinds (a to d). -/
def incompativelComAtuario (pertenceAsf pertenceJuri pertenceOrgaosOuParticipacaoQualificada outroConflito : Bool) : Bool :=
  pertenceAsf || pertenceJuri || pertenceOrgaosOuParticipacaoQualificada || outroConflito

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 5 (vigor 1900-01-01). The actuary can be registered if the requirements of 43.º,
65.º, 66.º and 68.º are met (adapted) and cumulatively: certified qualification from the ASF after the opinion of the panel (a),
no incompatibility or conflict (b), respect for the rules on accumulation of appointments (c). -/
def atuarioRegistavel (requisitosGeraisCumpridos qualificacaoCertificadaPelaASF : Bool) (incompativel : Bool)
    (respeitaAcumulacao : Bool) : Bool :=
  requisitosGeraisCumpridos && qualificacaoCertificadaPelaASF && !incompativel && respeitaAcumulacao

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 8 e 9 (vigor 1900-01-01). To hold several appointments the actuary needs adequate
technical means and a permanent team meeting the conditions of n.º 5 to 7, both compatible with the number, nature, size and
complexity of the undertakings. The condition must be met at all times. -/
def acumulacaoNomeacoesAdmissivel (meiosTecnicosAdequados equipaPermanenteCumpre meiosEquipaCompativeis : Bool) : Bool :=
  meiosTecnicosAdequados && equipaPermanenteCumpre && meiosEquipaCompativeis

/-- Source: Lei 147/2015 [anexo] art. 77 n.º 10 (vigor 1900-01-01). Cancellation of the registration: certification obtained
by false statements (a), loss of suitability or an incompatibility (b), or a serious fault (c: false data, wilful or grossly
negligent omission, repeated error in the reports). -/
def causaCancelamentoAtuario (certificacaoPorFalsasDeclaracoes idoneidadePerdidaOuIncompatibilidade : Bool)
    (falsosElementosDolososOuNegligenciaGrave omissaoOuImprecisaoDolosaOuGrave erroReiterado : Bool) : Bool :=
  certificacaoPorFalsasDeclaracoes || idoneidadePerdidaOuIncompatibilidade ||
    falsosElementosDolososOuNegligenciaGrave || omissaoOuImprecisaoDolosaOuGrave || erroReiterado

/-- Five years of seven: five scattered years suffice, four do not. -/
theorem experiencia_cinco_de_sete :
    experienciaSuficiente [true, false, true, true, false, true, true] = true ∧
    experienciaSuficiente [true, false, true, true, false, true, false] = false ∧
    experienciaSuficiente [true, true, true, true, true, true, true, true] = false := by decide

/-! ## Art. 82.º: limits on the duty of regular and item-by-item reporting -/

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 1 (vigor 1900-01-01). The ASF may limit the regular reporting of an undertaking
when the pre-defined dates are less than a year apart, the reporting would be excessively burdensome and the information is
still given at least annually. -/
def podeLimitarPeriodicidade (momentosMenoresQueUmAno excessivamenteOneroso informacaoPeloMenosAnual : Bool) : Bool :=
  momentosMenoresQueUmAno && excessivamenteOneroso && informacaoPeloMenosAnual

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 2 (vigor 1900-01-01). An undertaking in a group (252.º c)) cannot benefit from the
limitation, unless it shows that more frequent reporting than annual is inadequate for the risks of the group. -/
def podeBeneficiarLimitacao (condicoesN1 : Bool) (pertenceAGrupo demonstraDesadequacao : Bool) : Bool :=
  condicoesN1 && (!pertenceAGrupo || demonstraDesadequacao)

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 5 (vigor 1900-01-01). The ASF may dispense item-by-item reporting if it is
excessively burdensome, not necessary for effective supervision, does not endanger financial stability, and the undertaking
can supply it case by case. -/
def podeDispensarElementoAElemento (excessivamenteOneroso naoNecessaria naoComprometeEstabilidade capacidadeCasuistica : Bool) :
    Bool :=
  excessivamenteOneroso && naoNecessaria && naoComprometeEstabilidade && capacidadeCasuistica

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 6 (vigor 1900-01-01). Group undertakings cannot be dispensed from item-by-item
reporting unless they show that it is inadequate for the risks of the group and the aim of financial stability. -/
def podeBeneficiarDispensa (condicoesN5 : Bool) (pertenceAGrupo demonstraDesadequacao : Bool) : Bool :=
  condicoesN5 && (!pertenceAGrupo || demonstraDesadequacao)

/-- The cap of 82.º n.º 3 and 7, in milli-percent of the national market share. -/
def limiteQuota : Rate := 20000

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 3 e 7 (vigor 1900-01-01). The limitation (or dispensation) can be granted only up
to 20 % of the national market share of the segment (Vida: gross technical provisions; Não Vida: gross premiums written;
reinsurance), counted over all the beneficiaries. `quotas` are the shares of those who benefit. -/
def dentroDoLimite (quotas : List Rate) : Bool := decide (quotas.sum ≤ limiteQuota)

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 4 e 8 (vigor 1900-01-01). Priority to the smallest market shares: no beneficiary
has a larger share than an eligible undertaking that was left out. -/
def respeitaPrioridade (concedidas naoConcedidas : List Rate) : Bool :=
  concedidas.all fun c => naoConcedidas.all fun n => decide (c ≤ n)

/-- Split the (eligible) shares, in the order given, into those who benefit while the sum stays within `cap`, and the rest.
It stops at the first share that does not fit. -/
def dividir : List Int → Int → List Int × List Int
  | [], _ => ([], [])
  | q :: qs, cap =>
    if q ≤ cap then ((q :: (dividir qs (cap - q)).1), (dividir qs (cap - q)).2) else ([], q :: qs)

theorem dividir_soma (qs : List Int) (cap : Int) (h : 0 ≤ cap) : (dividir qs cap).1.sum ≤ cap := by
  induction qs generalizing cap with
  | nil => simpa [dividir] using h
  | cons q qs ih =>
    by_cases hq : q ≤ cap
    · have := ih (cap - q) (by omega)
      simp only [dividir, hq, if_true, List.sum_cons]
      omega
    · simp [dividir, hq, h]

theorem dividir_junta (qs : List Int) (cap : Int) : (dividir qs cap).1 ++ (dividir qs cap).2 = qs := by
  induction qs generalizing cap with
  | nil => simp [dividir]
  | cons q qs ih =>
    by_cases hq : q ≤ cap
    · simp only [dividir, hq, if_true, List.cons_append]; rw [ih]
    · simp [dividir, hq]

/-- Choosing the undertakings by increasing market share until the cap of 20 % is reached stays within the cap. -/
theorem prefixo_dentro_limite (qs : List Rate) : dentroDoLimite (dividir qs limiteQuota).1 = true := by
  simpa [dentroDoLimite] using dividir_soma qs limiteQuota (by decide)

theorem dividir_prioridade (qs : List Int) (cap : Int) (hs : qs.Pairwise (· ≤ ·)) :
    respeitaPrioridade (dividir qs cap).1 (dividir qs cap).2 = true := by
  induction qs generalizing cap with
  | nil => simp [dividir, respeitaPrioridade]
  | cons q qs ih =>
    by_cases hq : q ≤ cap
    · have ih' := ih (cap - q) (List.pairwise_cons.mp hs).2
      have hall := (List.pairwise_cons.mp hs).1
      have hj := dividir_junta qs (cap - q)
      simp only [dividir, hq, if_true, respeitaPrioridade, List.all_cons, Bool.and_eq_true, decide_eq_true_eq,
        List.all_eq_true] at ih' ⊢
      refine ⟨fun n hn => hall n ?_, ih'⟩
      rw [← hj]; exact List.mem_append_right _ hn
    · simp [dividir, hq, respeitaPrioridade]

/-- The same selection by increasing share respects the priority of n.º 4 and 8 (the shares given in increasing order). -/
theorem prefixo_respeita_prioridade (qs : List Rate) (hs : qs.Pairwise (· ≤ ·)) :
    respeitaPrioridade (dividir qs limiteQuota).1 (dividir qs limiteQuota).2 = true :=
  dividir_prioridade qs limiteQuota hs

/-- An undertaking with more than 20 % of the market can never be within the cap alone. -/
theorem acima_do_limite (q : Rate) (h : limiteQuota < q) : dentroDoLimite [q] = false := by
  simp [dentroDoLimite, limiteQuota] at *; omega

/-- A factor to weigh in the burden assessment of 82.º n.º 9. -/
inductive Fator82
  | volumes | volatilidadeSinistros | riscosMercado | concentracoes | numeroModalidades | estabilidadeFinanceira
  | sistemas | governacao | fundosProprios | cativa
  deriving DecidableEq, Repr

/-- All the factors of 82.º n.º 9 a) to j). -/
def todosFatores82 : List Fator82 :=
  [.volumes, .volatilidadeSinistros, .riscosMercado, .concentracoes, .numeroModalidades, .estabilidadeFinanceira,
    .sistemas, .governacao, .fundosProprios, .cativa]

/-- Source: Lei 147/2015 [anexo] art. 82 n.º 9 (vigor 1900-01-01). The ASF's assessment of "excessively burdensome" takes into
account at least all ten factors a) to j). -/
def avaliacaoOnerosidadeCompleta (consideradas : List Fator82) : Bool :=
  todosFatores82.all fun x => decide (x ∈ consideradas)

/-! ## Art. 84.º: important events and updates of the report -/

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 2 a) (vigor 1900-01-01). Important event after a breach of the MCR on
`incumprimento`: the ASF considers that the undertaking cannot present a short-term financing plan, or the plan did not reach
the ASF within one month of the breach (checked on `hoje`). -/
def eventoImportanteMCR (incumprimento : Date) (asfConsideraSemPlano : Bool) (plano : Option Date) (hoje : Date) : Bool :=
  asfConsideraSemPlano || (depoisDeMeses incumprimento 1 hoje && !ocorreuAte plano (addMonths incumprimento 1))

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 2 b) (vigor 1900-01-01). Important event after a significant breach of the SCR:
no reasoned recovery plan reached the ASF within two months of the breach. -/
def eventoImportanteSCR (incumprimentoSignificativo : Bool) (incumprimento : Date) (plano : Option Date) (hoje : Date) : Bool :=
  incumprimentoSignificativo && depoisDeMeses incumprimento 2 hoje && !ocorreuAte plano (addMonths incumprimento 2)

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 4 (vigor 1900-01-01). After a short-term financing plan was presented, an MCR
breach not corrected within three months of its finding must be disclosed immediately with reasons. -/
def divulgarMCRNaoCorrigido (planoApresentado : Bool) (incumprimento : Date) (corrigidoEm : Option Date) (hoje : Date) : Bool :=
  planoApresentado && depoisDeMeses incumprimento 3 hoje && !ocorreuAte corrigidoEm (addMonths incumprimento 3)

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 5 (vigor 1900-01-01). After a recovery plan was presented, a significant SCR
breach not corrected within six months of its finding must be disclosed immediately with reasons. -/
def divulgarSCRNaoCorrigido (planoApresentado incumprimentoSignificativo : Bool) (incumprimento : Date)
    (corrigidoEm : Option Date) (hoje : Date) : Bool :=
  planoApresentado && incumprimentoSignificativo && depoisDeMeses incumprimento 6 hoje &&
    !ocorreuAte corrigidoEm (addMonths incumprimento 6)

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 1 a 3 (vigor 1900-01-01). The duty to disclose the nature and effects of an
important event (n.º 1), which the ASF must demand immediately and with reasons (n.º 3) in the cases of n.º 2. -/
def deveDivulgarEvento (eventoMCR eventoSCR : Bool) : Bool := eventoMCR || eventoSCR

/-- A plan delivered in the first month, without the ASF finding that none can be presented, is not a 84.º n.º 2 a) event. -/
theorem plano_atempado_sem_evento (i p hoje : Date) (h : p ≤ addMonths i 1) :
    eventoImportanteMCR i false (some p) hoje = false := by
  simp [eventoImportanteMCR, ocorreuAte, h]

/-- The one-month limit of n.º 2 a) ends before the three months of n.º 4, and the two months of n.º 2 b) before the six
months of n.º 5: the first duty to disclose arises earlier than the second. -/
theorem prazos84_ordem (i : Date) :
    addMonths i 1 < addMonths i 3 ∧ addMonths i 2 < addMonths i 6 :=
  ⟨Law.Civil.GeralObrigacoes.addMonths_strict i (by decide), Law.Civil.GeralObrigacoes.addMonths_strict i (by decide)⟩

/-- An MCR breach corrected on the last day of the third month is not disclosable under n.º 4. -/
theorem corrigido_no_ultimo_dia :
    divulgarMCRNaoCorrigido true ⟨2024, 1, 10⟩ (some ⟨2024, 4, 10⟩) ⟨2024, 6, 1⟩ = false := by decide

/-! ## Art. 85.º: filing of the accounts -/

/-- Latest date of 85.º n.º 3 for the financial year `ano`: 15 April, or 15 June for consolidated accounts, of the next year. -/
def limite85_3 (ano : Nat) (consolidadas : Bool) : Date := ⟨ano + 1, if consolidadas then 6 else 4, 15⟩

/-- Source: Lei 147/2015 [anexo] art. 85 n.º 2 e 3 (vigor 1900-01-01). The accounts of the financial year `ano` reach the ASF
within 15 days of the annual general meeting that approves them, and in any case by 15 April (15 June for consolidated
accounts), even if not yet approved (`assembleia = none`). -/
def entregaTempestiva85 (ano : Nat) (consolidadas : Bool) (assembleia : Option Date) (entrega : Date) : Bool :=
  decide (entrega ≤ limite85_3 ano consolidadas) &&
    (match assembleia with
     | some a => decide (entrega ≤ a.addDays 15)
     | none => true)

/-- The effective last day under n.º 2 and 3 together. -/
def prazoEfetivo85 (ano : Nat) (consolidadas : Bool) (assembleia : Option Date) : Date :=
  match assembleia with
  | some a => if a.addDays 15 ≤ limite85_3 ano consolidadas then a.addDays 15 else limite85_3 ano consolidadas
  | none => limite85_3 ano consolidadas

/-- Source: Lei 147/2015 [anexo] art. 85 n.º 1 e 4 (vigor 1900-01-01). Annual filing, with the accounts certified by the statutory
auditor. -/
def entregaConforme85 (ano : Nat) (consolidadas : Bool) (assembleia : Option Date) (entrega : Date)
    (certificadasPeloRoc : Bool) : Bool :=
  entregaTempestiva85 ano consolidadas assembleia entrega && certificadasPeloRoc

theorem entrega_iff_prazo (ano : Nat) (c : Bool) (a : Option Date) (e : Date) :
    entregaTempestiva85 ano c a e = true ↔ e ≤ prazoEfetivo85 ano c a := by
  cases a with
  | none => simp [entregaTempestiva85, prazoEfetivo85]
  | some d =>
    unfold entregaTempestiva85 prazoEfetivo85
    have key : ∀ x y : Date, (x ≤ y ↔ x.key ≤ y.key) := fun _ _ => Iff.rfl
    by_cases h : d.addDays 15 ≤ limite85_3 ano c
    · simp only [h, if_true, Bool.and_eq_true, decide_eq_true_eq]
      constructor
      · intro ⟨_, h2⟩; exact h2
      · intro h2; exact ⟨(key _ _).2 (Nat.le_trans ((key _ _).1 h2) ((key _ _).1 h)), h2⟩
    · simp only [h, if_false, Bool.and_eq_true, decide_eq_true_eq]
      have h' : limite85_3 ano c ≤ d.addDays 15 := by
        have : ¬ (d.addDays 15).key ≤ (limite85_3 ano c).key := fun x => h x
        show (limite85_3 ano c).key ≤ (d.addDays 15).key
        omega
      constructor
      · intro ⟨h1, _⟩; exact h1
      · intro h2; exact ⟨h2, (key _ _).2 (Nat.le_trans ((key _ _).1 h2) ((key _ _).1 h'))⟩

/-- The deadline of 85.º is never later than 15 April of the following year (15 June if the accounts are consolidated). -/
theorem prazo85_no_maximo_abril (ano : Nat) (c : Bool) (a : Option Date) :
    prazoEfetivo85 ano c a ≤ limite85_3 ano c := by
  cases a with
  | none => exact Nat.le_refl _
  | some d =>
    unfold prazoEfetivo85
    by_cases h : d.addDays 15 ≤ limite85_3 ano c
    · simp [h]
    · simp only [h, if_false]; exact Nat.le_refl _

/-- Consolidated accounts have two months more than individual ones, but the same 15-day limit after the meeting. -/
theorem consolidadas_mais_tarde (ano : Nat) :
    limite85_3 ano false < limite85_3 ano true := by
  show (limite85_3 ano false).key < (limite85_3 ano true).key
  simp [limite85_3, Date.key]

/-! ## Art. 96.º: matching adjustment (conditions) -/

/-- The specific insurance risks that may underlie the portfolio (96.º n.º 1 e)), and any other. -/
inductive RiscoSeguro
  | longevidade | despesas | revisao | mortalidade | outro
  deriving DecidableEq, Repr

/-- The risks allowed by 96.º n.º 1 e): longevity, expenses, revision and mortality. -/
def riscosPermitidos96 : List RiscoSeguro := [.longevidade, .despesas, .revisao, .mortalidade]

/-- An asset of the assigned portfolio, as regards 96.º n.º 1 h), n.º 2 and 3. -/
structure Ativo96 where
  /-- The cash flows are fixed. -/
  fluxosFixos : Bool
  /-- The cash flows vary only with inflation (n.º 2). -/
  variamSoComInflacao : Bool
  /-- They replicate liability cash flows that also depend on inflation (n.º 2). -/
  replicamFluxosPassivoInflacao : Bool
  /-- The issuer or a third party may change the cash flows (n.º 3). -/
  direitoDeAlterar : Bool
  /-- The investor is then compensated enough to obtain the same flows by reinvesting in an asset of equal or better
  credit quality (n.º 3). -/
  compensacaoSuficiente : Bool
  deriving Repr

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 1 h), 2 e 3 (vigor 1900-01-01). The asset's cash flows are fixed and cannot be
changed by the issuer or third parties, with two exceptions: flows that vary only with inflation and replicate inflation-linked
liabilities (n.º 2), and a right to change the flows against sufficient compensation (n.º 3). -/
def ativoAdmissivel (a : Ativo96) : Bool :=
  (!a.direitoDeAlterar || a.compensacaoSuficiente) &&
    (a.fluxosFixos || (a.variamSoComInflacao && a.replicamFluxosPassivoInflacao))

/-- A portfolio of liabilities and its assigned assets, for the conditions of 96.º n.º 1. -/
structure Carteira96 where
  /-- a) A portfolio of bonds and similar assets is assigned and kept assigned (but for rebalancing to replicate the flows). -/
  afetacaoMantida : Bool
  /-- b) Both portfolios are identified, organised and managed separately, and the assets cannot absorb other losses. -/
  separada : Bool
  /-- c) The expected cash flows of the assets replicate each liability cash flow in the same currency. -/
  replicaFluxosMesmaMoeda : Bool
  /-- c) Any mismatch gives no material risk. -/
  semRiscoMaterialDeDesajuste : Bool
  /-- d) The contracts provide for no future premiums. -/
  semPremiosFuturos : Bool
  /-- e) The specific insurance risks underlying the portfolio. -/
  riscos : List RiscoSeguro
  /-- f) The best estimate. -/
  melhorEstimativa : Cents
  /-- f) The best estimate under the adverse mortality scenario calibrated under 117.º. -/
  melhorEstimativaChoqueMortalidade : Cents
  /-- g) The contracts include options other than surrender. -/
  temOutrasOpcoes : Bool
  /-- g) The contracts include a surrender option. -/
  temResgate : Bool
  /-- g) The surrender value (n.º 1 g)). -/
  valorResgate : Cents
  /-- g) The value of the assets covering the liabilities on the day the option is exercised, valued under 90.º. -/
  valorAtivosCobertura : Cents
  /-- h) The assigned assets. -/
  ativos : List Ativo96
  /-- i) The liabilities of a contract were not split to build the portfolio. -/
  semDivisaoDeContratos : Bool

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 1 f) (vigor 1900-01-01). "Não aumente em mais de 5 %": the stressed best estimate
exceeds the base one by at most 5 % of the base. -/
def mortalidadeAte5Pct (melhorEstimativa melhorEstimativaChoque : Cents) : Bool :=
  decide (100 * (melhorEstimativaChoque - melhorEstimativa) ≤ 5 * melhorEstimativa)

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 1 (vigor 1900-01-01). All of the conditions a) to i) for a matching adjustment
on a portfolio. f) the best estimate does not rise by more than 5 % under the mortality stress, if mortality is a risk; g) no
options, or only surrender with a surrender value not above the assets. -/
def condicoes96 (c : Carteira96) : Bool :=
  c.afetacaoMantida && c.separada && c.replicaFluxosMesmaMoeda && c.semRiscoMaterialDeDesajuste &&
  c.semPremiosFuturos &&
  c.riscos.all (fun r => decide (r ∈ riscosPermitidos96)) &&
  (!decide (RiscoSeguro.mortalidade ∈ c.riscos) ||
    mortalidadeAte5Pct c.melhorEstimativa c.melhorEstimativaChoqueMortalidade) &&
  !c.temOutrasOpcoes && (!c.temResgate || decide (c.valorResgate ≤ c.valorAtivosCobertura)) &&
  c.ativos.all ativoAdmissivel &&
  c.semDivisaoDeContratos

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 7 (vigor 1900-01-01); art. 98 n.º 11 (vigor 2020-10-13). A best estimate cannot use a risk-free
term structure that includes both the matching adjustment and the volatility adjustment: they exclude each other. -/
def combinacaoCAVAValida (comCA comVA : Bool) : Bool := !(comCA && comVA)

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 1 e 7 (vigor 1900-01-01). Matching adjustment applies with the prior approval of the
ASF, if the conditions of n.º 1 are met and the term structure does not include the volatility adjustment. -/
def podeAplicarCA (aprovadoPelaASF : Bool) (c : Carteira96) (comVA : Bool) : Bool :=
  aprovadoPelaASF && condicoes96 c && combinacaoCAVAValida true comVA

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 6 (vigor 1900-01-01). If the conditions are not restored within two months of the
failure (`incumprimento`), the undertaking stops applying the matching adjustment to all its portfolios, from the day after
that period. -/
def deveCessarCA (incumprimento : Date) (restabelecidoEm : Option Date) (hoje : Date) : Bool :=
  depoisDeMeses incumprimento 2 hoje && !ocorreuAte restabelecidoEm (addMonths incumprimento 2)

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 6 (vigor 1900-01-01). It cannot apply it again during 24 months counted from the end
of those two months. -/
def proibidoReaplicarCA (incumprimento : Date) (restabelecidoEm : Option Date) (hoje : Date) : Bool :=
  deveCessarCA incumprimento restabelecidoEm hoje && emMeses (addMonths incumprimento 2) 24 hoje

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 4 (vigor 1900-01-01). An undertaking authorised to apply the matching adjustment to a
portfolio cannot go back to a calculation without it, unless it was made to stop by n.º 6. -/
def abordagemAdmissivel (jaAutorizadoCA incluiCA cessouPorN6 : Bool) : Bool :=
  !jaAutorizadoCA || incluiCA || cessouPorN6

/-- The best estimate rises by at most 5 % under the adverse mortality scenario (96.º n.º 1 f)). -/
theorem limite_5_por_cento_mortalidade :
    mortalidadeAte5Pct 100000 105000 = true ∧ mortalidadeAte5Pct 100000 105001 = false := by decide

/-- Any specific insurance risk other than the four listed makes the portfolio ineligible. -/
theorem risco_fora_da_lista (c : Carteira96) (h : RiscoSeguro.outro ∈ c.riscos) : condicoes96 c = false := by
  simp only [condicoes96]
  have : c.riscos.all (fun r => decide (r ∈ riscosPermitidos96)) = false := by
    rw [List.all_eq_false]
    exact ⟨.outro, h, by decide⟩
  simp [this]

/-- A portfolio that stops after the two months has the 24-month ban from the day after; the ban ends on the last day of the 24
months counted from the end of the two months. -/
theorem proibicao_exemplo :
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2024, 3, 11⟩ = true ∧
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2026, 3, 10⟩ = true ∧
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2026, 3, 11⟩ = false := by decide

/-- A failure repaired on the last day of the two months does not make the undertaking stop. -/
theorem restabelecido_a_tempo :
    deveCessarCA ⟨2024, 1, 10⟩ (some ⟨2024, 3, 10⟩) ⟨2024, 9, 1⟩ = false := by decide

/-- Both ways of reading the combination rule agree (it is symmetric). -/
theorem combinacao_simetrica (a b : Bool) : combinacaoCAVAValida a b = combinacaoCAVAValida b a := by
  cases a <;> cases b <;> rfl

/-! ## Art. 97.º: matching adjustment (calculation) -/

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 2 e 3 (vigor 2018-01-01). For one currency, the matching adjustment is the
difference between the annual effective rate that equates the liabilities' cash flows to the value of the assigned assets (a) and
the one that equates them to the best estimate with the basic risk-free term structure (b), without the fundamental spread. -/
def ajustamentoCongruencia (taxaAtivos taxaMelhorEstimativa spreadFundamental : Int) : Int :=
  taxaAtivos - taxaMelhorEstimativa - spreadFundamental

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 4 (vigor 2018-01-01). The fundamental spread is raised as needed so that the
adjustment of the assets rated below investment grade does not exceed that of investment grade assets of the same duration and
class. `spread` is the spread of the sub-investment-grade assets (the difference of the two rates), `caIG` the adjustment of the
investment-grade assets. -/
def fsAjustado (spread fs caIG : Int) : Int := max fs (spread - caIG)

/-- The adjustment of the lower-rated asset is capped by the investment-grade one after raising the spread. -/
theorem fs_ajustado_limita_ca (spread fs caIG : Int) : spread - fsAjustado spread fs caIG ≤ caIG := by
  simp only [fsAjustado]; omega

/-- The increase is the smallest one: any fundamental spread at least `fs` that respects the cap is at least `fsAjustado`. -/
theorem fs_ajustado_minimo (spread fs caIG fs' : Int) (h1 : fs ≤ fs') (h2 : spread - fs' ≤ caIG) :
    fsAjustado spread fs caIG ≤ fs' := by
  simp only [fsAjustado]; omega

/-- The fraction of the long-term average spread, in percent, that is the floor of the fundamental spread (n.º 6 b) and c)):
30 for exposures to central governments and central banks of Member States, 35 for the others. -/
def pctPiso (soberanoDeEstadoMembro : Bool) : Int := if soberanoDeEstadoMembro then 30 else 35

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 6 b) e c) (vigor 2018-01-01). The fundamental spread is not less than 30 % (central
governments and central banks of Member States) or 35 % (other assets) of the long-term average spread over the risk-free rate
for assets of the same duration, credit quality and class. Cross-multiplied, so exact. -/
def respeitaPiso (soberano : Bool) (mediaLongoPrazo fs : Int) : Bool :=
  decide (pctPiso soberano * mediaLongoPrazo ≤ 100 * fs)

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 6 a) e b) e c) (vigor 2018-01-01). The literal reading of the fundamental spread: equal
to the sum of the credit spread for the probability of default and the credit spread for the expected loss from downgrades (a),
and also not below the floor (b, c). There is a value only if the sum already satisfies the floor. -/
def fsLiteral (spreadIncumprimento spreadRebaixamento mediaLongoPrazo : Int) (soberano : Bool) : Option Int :=
  let soma := spreadIncumprimento + spreadRebaixamento
  if respeitaPiso soberano mediaLongoPrazo soma then some soma else none

/-- The usual reading of n.º 6: the larger of the sum (a) and the floor, multiplied by 100 so that the floor is exact. -/
def fsMax100 (spreadIncumprimento spreadRebaixamento mediaLongoPrazo : Int) (soberano : Bool) : Int :=
  max (100 * (spreadIncumprimento + spreadRebaixamento)) (pctPiso soberano * mediaLongoPrazo)

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 8 (vigor 2018-01-01). If no reliable credit spread can be found from default
statistics, the fundamental spread is the fraction of the long-term average spread of n.º 6 b) and c), multiplied by 100. -/
def fsSemEstatisticas100 (mediaLongoPrazo : Int) (soberano : Bool) : Int := pctPiso soberano * mediaLongoPrazo

/-- Source: Lei 147/2015 [anexo] art. 97 n.º 9 (vigor 2018-01-01). When an implementing act of the Commission fixes the fundamental
spread for the currency, duration, credit quality and class, the undertaking uses it. -/
def fsAplicavel (atoDeExecucao : Option Int) (calculado : Int) : Int := atoDeExecucao.getD calculado

theorem fsLiteral_none_iff (pd pr m : Int) (s : Bool) :
    fsLiteral pd pr m s = none ↔ respeitaPiso s m (pd + pr) = false := by
  unfold fsLiteral
  by_cases h : respeitaPiso s m (pd + pr) = true <;> simp [h]

/-- When the sum of the two credit spreads is below the floor, no fundamental spread is both equal to the sum (a) and at least
the floor (b, c): the literal text has no solution (it depends on reading a) as an identity). -/
theorem fsLiteral_sem_valor (pd pr m : Int) (s : Bool) (h : fsLiteral pd pr m s = none) :
    ∀ fs : Int, ¬ (fs = pd + pr ∧ respeitaPiso s m fs = true) := by
  rw [fsLiteral_none_iff] at h
  intro fs ⟨e, hp⟩
  subst e
  rw [h] at hp
  exact Bool.false_ne_true hp

/-- When the literal text has a value, the larger-of reading gives the same one. -/
theorem fsLiteral_concorda (pd pr m : Int) (s : Bool) (v : Int) (h : fsLiteral pd pr m s = some v) :
    v = pd + pr ∧ fsMax100 pd pr m s = 100 * v := by
  unfold fsLiteral at h
  by_cases hp : respeitaPiso s m (pd + pr) = true
  · simp only [hp, if_true, Option.some.injEq] at h
    subst h
    refine ⟨rfl, ?_⟩
    simp only [respeitaPiso, decide_eq_true_eq] at hp
    simp only [fsMax100]; omega
  · simp [hp] at h

/-- In the case without a value, the larger-of reading takes the floor, which is above the sum. -/
theorem fsMax_acima_da_soma (pd pr m : Int) (s : Bool) (h : respeitaPiso s m (pd + pr) = false) :
    100 * (pd + pr) < fsMax100 pd pr m s := by
  simp only [respeitaPiso, decide_eq_false_iff_not] at h
  simp only [fsMax100]; omega

/-- A concrete case: a sovereign exposure whose credit spreads sum to 20 bp against a long-term average of 100 bp (floor 30 bp). -/
example : fsLiteral 12 8 100 true = none ∧ fsMax100 12 8 100 true = 3000 := by decide

/-! ## Art. 98.º: volatility adjustment -/

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 5 (vigor 2020-10-13). The risk-corrected spread is the spread on the representative
portfolio less the fraction of it that is a realistic assessment of expected losses, unexpected credit risk or other risks of the
assets. Basis points. -/
def spreadCorrigido (spread parteDeRiscoReal : Int) : Int := spread - parteDeRiscoReal

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 4 (vigor 2020-10-13). The volatility adjustment is 65 % of the risk-corrected spread
of the currency. The result is multiplied by 100 (basis points times 100) so that 65 % is exact. -/
def ajustamentoVA100 (spreadMoedaCorrigido : Int) : Int := 65 * spreadMoedaCorrigido

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 8 (vigor 2020-10-13). For a country, the amount added to the currency adjustment before
applying 65 % is the difference between the risk-corrected country spread and twice the currency spread, if that difference is
positive and the country spread is above 85 basis points; else nothing. -/
def acrescimoPais (spreadPaisCorrigido spreadMoedaCorrigido : Int) : Int :=
  if 85 < spreadPaisCorrigido ∧ 0 < spreadPaisCorrigido - 2 * spreadMoedaCorrigido then
    spreadPaisCorrigido - 2 * spreadMoedaCorrigido
  else 0

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 4, 8 e 9 (vigor 2020-10-13). The volatility adjustment (times 100) for the products sold
in a country: 65 % of the currency spread plus the country add-on. -/
def ajustamentoVAPais100 (spreadPaisCorrigido spreadMoedaCorrigido : Int) : Int :=
  65 * (spreadMoedaCorrigido + acrescimoPais spreadPaisCorrigido spreadMoedaCorrigido)

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 6 e 7 (vigor 2020-10-13). The adjustment is added only to the part of the term structure
that is not extrapolated; the extrapolation rests on the adjusted rates. -/
def taxaComVA (taxaBase ajustamento : Int) (extrapolada : Bool) : Int :=
  if extrapolada then taxaBase else taxaBase + ajustamento

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 1, 11, 13 e 14 (vigor 2020-10-13). The adjustment can be applied with the prior approval
of the ASF, if the best estimate does not use a term structure with the matching adjustment, and, for the currency or national
market, only if an implementing act of the Commission adopts it. -/
def podeAplicarVA (aprovadoPelaASF atoDeExecucaoAdotaOAjustamento comCA : Bool) : Bool :=
  aprovadoPelaASF && atoDeExecucaoAdotaOAjustamento && combinacaoCAVAValida comCA true

/-- Source: Lei 147/2015 [anexo] art. 98 n.º 12 (vigor 2020-10-13). The SCR does not cover the loss of basic own funds from changes in
the volatility adjustment (without prejudice to 117.º): of a total loss, only the part not due to that change counts. -/
def perdaRelevanteParaSCR (perdaTotal perdaPorMudancaDoVA : Cents) : Cents := perdaTotal - perdaPorMudancaDoVA

/-- At or below 85 bp of country spread there is no add-on. -/
theorem sem_acrescimo_ate_85 (sp sm : Int) (h : sp ≤ 85) : acrescimoPais sp sm = 0 := by
  unfold acrescimoPais
  rw [if_neg]; omega

/-- With a zero currency spread, the add-on goes from 0 at 85 bp to 86 bp at 86 bp: a cliff at the threshold. -/
theorem acrescimo_salto_85 : acrescimoPais 85 0 = 0 ∧ acrescimoPais 86 0 = 86 := by decide

/-- The add-on is never negative. -/
theorem acrescimo_nao_negativo (sp sm : Int) : 0 ≤ acrescimoPais sp sm := by
  unfold acrescimoPais; split <;> omega

/-- Once the add-on applies, the adjustment is 65 % of the country spread less the currency spread, and is higher than the
currency adjustment alone. -/
theorem va_pais_com_acrescimo (sp sm : Int) (h1 : 85 < sp) (h2 : 0 < sp - 2 * sm) :
    ajustamentoVAPais100 sp sm = 65 * (sp - sm) ∧ ajustamentoVA100 sm < ajustamentoVAPais100 sp sm := by
  have : acrescimoPais sp sm = sp - 2 * sm := by
    unfold acrescimoPais; rw [if_pos ⟨h1, h2⟩]
  simp only [ajustamentoVAPais100, ajustamentoVA100, this]
  omega

/-- For a fixed currency spread, the add-on does not decrease with the country spread. -/
theorem acrescimo_monotono (sm a b : Int) (h : a ≤ b) : acrescimoPais a sm ≤ acrescimoPais b sm := by
  unfold acrescimoPais
  split <;> split <;> omega

/-! ## Art. 109.º: ancillary own funds -/

/-- The kinds of ancillary own-fund element of 109.º n.º 2 and 3. -/
inductive TipoComplementar
  | capitalNaoRealizado
  | cartaOuGarantia
  | outroCompromisso
  | reforcoDeQuotizacao
  deriving DecidableEq, Repr

/-- An element proposed as ancillary own funds. -/
structure Elemento109 where
  tipo : TipoComplementar
  /-- It is already a basic own-fund element. -/
  eFundoProprioDeBase : Bool
  /-- It can be called to absorb losses (n.º 1). -/
  mobilizavelParaAbsorverPerdas : Bool
  /-- It has been paid in or called (n.º 4). -/
  realizadoOuMobilizado : Bool
  /-- The undertaking is a mutual. -/
  eMutua : Bool
  /-- For a future call of contributions: it can be demanded in the following 12 months (n.º 3). -/
  exigivelNosProximos12Meses : Bool

/-- Source: Lei 147/2015 [anexo] art. 109 n.º 1 a 4 (vigor 1900-01-01). An element counts as ancillary own funds if it can be called
to absorb losses, is not a basic own-fund element, and has not been paid in or called (then it is an asset); future calls of
contributions only for mutuals and only for the next 12 months. -/
def eFundoProprioComplementar (e : Elemento109) : Bool :=
  e.mobilizavelParaAbsorverPerdas && !e.eFundoProprioDeBase && !e.realizadoOuMobilizado &&
    (match e.tipo with
     | .reforcoDeQuotizacao => e.eMutua && e.exigivelNosProximos12Meses
     | _ => true)

/-- A call of contributions of a company that is not a mutual is never ancillary own funds. -/
theorem reforco_so_para_mutuas (e : Elemento109) (h : e.tipo = .reforcoDeQuotizacao) (hm : e.eMutua = false) :
    eFundoProprioComplementar e = false := by
  simp [eFundoProprioComplementar, h, hm]

/-- An element already paid in or called leaves the ancillary own funds. -/
theorem realizado_deixa_de_ser_complementar (e : Elemento109) (h : e.realizadoOuMobilizado = true) :
    eFundoProprioComplementar e = false := by
  simp [eFundoProprioComplementar, h]

/-! ## Art. 114.º: classification of insurance-specific own-fund items -/

/-- A tier of own funds. -/
inductive Nivel
  | n1 | n2
  deriving DecidableEq, Repr

/-- An own-fund item specific to insurance. -/
structure Elemento114 where
  /-- a) Surplus funds that under 99.º n.º 2 are not treated as insurance liabilities. -/
  fundosExcedentariosNaoPassivo : Bool
  /-- b) Letters of credit and guarantees held for policyholders by an independent trustee and issued by authorised credit
  institutions (Directive 2006/48/CE). -/
  cartaOuGarantiaDeFielDepositario : Bool
  /-- c) Future calls of contributions of a shipowners' mutual that writes only classes f), l) and q) of 8.º, due in the
  12 months after the valuation date. -/
  reforcoMutuaArmadores : Bool
  /-- d) Other future calls of mutuals, due in the same period. -/
  reforcoOutraMutua : Bool
  /-- d) The call has substantially the characteristics of 111.º n.º 2 a) and b), considering 111.º n.º 3 to 5 (via 112.º n.º 2). -/
  temCaracteristicasDo111 : Bool

/-- Source: Lei 147/2015 [anexo] art. 114 a) a d) (vigor 1900-01-01). The tier of the item: surplus funds tier 1; letters of credit and
guarantees tier 2; calls of contributions of shipowners' mutuals tier 2; other calls tier 2 if they have substantially the
characteristics of 111.º n.º 2 a) and b). `outraClassificacao` is a classification under the "artigo anterior" or the delegated act,
which prevails ("sem prejuízo"). -/
def classificar114 (outraClassificacao : Option Nivel) (e : Elemento114) : Option Nivel :=
  match outraClassificacao with
  | some n => some n
  | none =>
    if e.fundosExcedentariosNaoPassivo then some .n1
    else if e.cartaOuGarantiaDeFielDepositario then some .n2
    else if e.reforcoMutuaArmadores then some .n2
    else if e.reforcoOutraMutua && e.temCaracteristicasDo111 then some .n2
    else none

/-- Without another classification, the only item that can be tier 1 is the surplus fund of a). -/
theorem nivel1_so_excedentarios (e : Elemento114) (h : classificar114 none e = some .n1) :
    e.fundosExcedentariosNaoPassivo = true := by
  unfold classificar114 at h
  by_cases h1 : e.fundosExcedentariosNaoPassivo = true
  · exact h1
  · simp only [Bool.not_eq_true] at h1
    simp [h1] at h
    split at h <;> simp_all
    all_goals (split at h <;> simp_all)
    all_goals (split at h <;> simp_all)

/-- A call of contributions of an ordinary mutual without the characteristics of 111.º is not classified by this article. -/
theorem reforco_sem_caracteristicas :
    classificar114 none ⟨false, false, false, true, false⟩ = none := by decide

/-! ## Art. 117.º: principles of the SCR calibration -/

/-- The confidence level of 117.º n.º 4 and 120.º n.º 5, in milli-percent (99,5 %). -/
def nivelConfianca : Rate := 99500

/-- The horizon of 117.º n.º 2 and 4 and 120.º n.º 5, in months (one year, and the new business of the following 12 months). -/
def horizonteMeses : Nat := 12

/-- The risks the SCR covers at least (117.º n.º 5). -/
inductive Risco117
  | naoVida | vida | acidentesDoenca | mercado | credito | operacional
  deriving DecidableEq, Repr

/-- The six risks of 117.º n.º 5 a) to f). -/
def riscosMinimos117 : List Risco117 := [.naoVida, .vida, .acidentesDoenca, .mercado, .credito, .operacional]

/-- The risk types of the operational risk of n.º 6, and any other operational risk. -/
inductive RiscoOp
  | juridico | decisaoEstrategica | reputacao | outroOperacional
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 117 n.º 6 (vigor 1900-01-01). Operational risk includes legal risk and excludes risks from
strategic decisions and reputation risk (other operational risks, defined elsewhere, are in). -/
def contaComoOperacional : RiscoOp → Bool
  | .juridico => true
  | .decisaoEstrategica => false
  | .reputacao => false
  | .outroOperacional => true

/-- The calibration of a solvency capital requirement. -/
structure Calibracao117 where
  /-- Going-concern basis (n.º 1). -/
  continuidade : Bool
  /-- The confidence level in milli-percent. -/
  confianca : Rate
  /-- The horizon of the value at risk in months. -/
  horizonte : Nat
  /-- The risks covered. -/
  riscosCobertos : List Risco117
  /-- It covers the new business expected in the next 12 months as well as existing business (n.º 2). -/
  incluiNovoNegocio12Meses : Bool
  /-- For existing business, only unexpected losses are covered (n.º 3). -/
  apenasPerdasImprevistas : Bool
  /-- The effects of risk-mitigation techniques are taken into account and their credit and other risks reflected (n.º 7). -/
  mitigacaoComRiscosRefletidos : Bool

/-- Source: Lei 147/2015 [anexo] art. 117 n.º 1 a 5 e 7 (vigor 1900-01-01). The calibration respects the principles: going concern,
value at risk of the basic own funds at 99,5 % over one year, new business of the next 12 months, only unexpected losses for
existing business, at least the six risks, and the mitigation techniques with their own risks. -/
def calibracaoConforme (c : Calibracao117) : Bool :=
  c.continuidade && decide (c.confianca = nivelConfianca) && decide (c.horizonte = horizonteMeses) &&
  riscosMinimos117.all (fun r => decide (r ∈ c.riscosCobertos)) &&
  c.incluiNovoNegocio12Meses && c.apenasPerdasImprevistas && c.mitigacaoComRiscosRefletidos

/-- A calibration that leaves out one of the six risks is not conforming. -/
theorem risco_em_falta (c : Calibracao117) (r : Risco117) (hr : r ∈ riscosMinimos117) (h : r ∉ c.riscosCobertos) :
    calibracaoConforme c = false := by
  have : riscosMinimos117.all (fun r => decide (r ∈ c.riscosCobertos)) = false := by
    rw [List.all_eq_false]; exact ⟨r, hr, by simpa using h⟩
  simp [calibracaoConforme, this]

/-- A confidence level of 99,0 % (or 99,9 %) is not conforming. -/
theorem confianca_diferente (c : Calibracao117) (h : c.confianca ≠ nivelConfianca) : calibracaoConforme c = false := by
  simp [calibracaoConforme, h]

/-! ## Art. 120.º: basic SCR -/

/-- A risk module of the basic SCR (120.º n.º 2). -/
inductive Modulo120
  | naoVida | vida | acidentesDoenca | mercado | incumprimentoContraparte | ativosIntangiveis
  deriving DecidableEq, Repr

/-- The six modules of 120.º n.º 2 a) to f). -/
def modulosMinimos120 : List Modulo120 :=
  [.naoVida, .vida, .acidentesDoenca, .mercado, .incumprimentoContraparte, .ativosIntangiveis]

/-- Source: Lei 147/2015 [anexo] art. 120 n.º 2 (vigor 1900-01-01). The basic SCR covers at least all six risk modules. -/
def cobreModulosMinimos (modulos : List Modulo120) : Bool :=
  modulosMinimos120.all fun m => decide (m ∈ modulos)

/-- Source: Lei 147/2015 [anexo] art. 120 n.º 5 (vigor 1900-01-01). Each module is calibrated to the value at risk at 99,5 % over one
year. -/
def moduloCalibrado (confianca : Rate) (horizonte : Nat) : Bool :=
  decide (confianca = nivelConfianca) && decide (horizonte = horizonteMeses)

/-- The modules where specific parameters (n.º 9) and geographic specifications for catastrophe risk (n.º 8) are allowed: the
life, non-life and health underwriting risk modules. -/
def eModuloDeSubscricao : Modulo120 → Bool
  | .naoVida => true
  | .vida => true
  | .acidentesDoenca => true
  | _ => false

/-- Source: Lei 147/2015 [anexo] art. 120 n.º 8 (vigor 1900-01-01). Where justified, catastrophe risks may use geographic
specifications in the life, non-life and health underwriting modules. -/
def aceitaEspecificacaoGeografica (m : Modulo120) (justificado : Bool) : Bool := eModuloDeSubscricao m && justificado

/-- Source: Lei 147/2015 [anexo] art. 120 n.º 9 a 11 (vigor 1900-01-01). With the authorisation of the ASF an undertaking may replace
a subset of the parameters of the standard formula with its own in the life, non-life and health underwriting modules. The
parameters are calibrated on internal data or directly relevant data with standardised methods (n.º 10), and the ASF checks the
adequacy, completeness and accuracy of the data when it grants the authorisation (n.º 11). -/
def podeSubstituirParametros (m : Modulo120) (autorizadoPelaASF subconjuntoDosParametros calibradosComDadosRelevantes : Bool)
    (asfVerificouAdequacaoCompletudeExatidao : Bool) : Bool :=
  eModuloDeSubscricao m && autorizadoPelaASF && subconjuntoDosParametros && calibradosComDadosRelevantes &&
    asfVerificouAdequacaoCompletudeExatidao

/-- The market, counterparty default and intangible assets modules cannot use undertaking-specific parameters. -/
theorem sem_parametros_proprios_fora_da_subscricao (m : Modulo120) (h : eModuloDeSubscricao m = false) (a b c d : Bool) :
    podeSubstituirParametros m a b c d = false := by
  simp [podeSubstituirParametros, h]

/-- The three modules of 120.º n.º 8 and n.º 9 are exactly the underwriting ones, out of the six. -/
theorem tres_de_seis : (modulosMinimos120.filter eModuloDeSubscricao).length = 3 := by decide

end Law.Acts.Lei_147_2015.P002
