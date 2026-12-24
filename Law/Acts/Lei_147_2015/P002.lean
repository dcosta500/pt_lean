import Law.Common
import Law.Prazos.Counting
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
* Counting: [anexo] art. 13, «Salvo disposição especial, os prazos estabelecidos no presente regime
  e respetiva regulamentação são contados nos termos do Código do Procedimento Administrativo» (DL
  4/2015 [anexo] art. 87). The day of the event is left out, the periods in days (69.º n.º 5, 71.º
  n.º 3 d), 85.º n.º 2) leave out Saturdays, Sundays and holidays, and an end on a day the ASF is
  closed moves to the next working day. `C` is any calendar.
* Months end on the corresponding date (`addMonths`, Código Civil 279.º c); that this is so under
  the CPA, which only speaks of days and hours, is a reading). The last day still belongs to the
  period, and "decorrido o prazo" is the day after it. The end moves in the periods to send a plan
  to the ASF (84.º n.º 2) and in the dates for filing the accounts (85.º n.º 3). It does not move
  where no act before the ASF ends the period: the age of a document (68.º n.º 12), the time to
  correct a breach or restore the conditions (84.º n.ºs 4 and 5, 96.º n.º 6) and the ban of 24
  months (96.º n.º 6). The alternative is to move the ends of 84.º n.ºs 4 and 5 and 96.º n.º 6 too.
* Dates not yet reached are `Option Date := none`.
* Assessments left to the ASF or to a court (gravity of a circumstance, "excessivamente oneroso", "adequado") are Boolean
  inputs. A `pode...` definition says that the legal conditions of a power are met, not that it must be used.
* 68.º n.º 3 to 5 list circumstances to be weighed "pelo menos": they are modelled as lists that an assessment must
  cover (`avaliacaoCompleta68_3`, `avaliacaoCompleta68_5`), not as grounds with a fixed consequence. 68.º n.º 6 says that
  a conviction does not by itself end suitability, so `idoneo` does not depend on it.
* 68.º n.º 12: "emitidos há mais de três meses" is read as: a document is accepted on the day of presentation if the
  presentation is not after the day that closes the three months counted from issue.
* 69.º n.º 5: "antecedência mínima de 30 dias" and "na falta de decisão dentro desse prazo": the
  notice is on time if there are at least 30 counted days in `[notice, start)`, run back from the
  start, where the day of the notice may be one of them and the day of the start may not; silence is
  tacit non-opposition once the period of the ASF, whose end moves, is over.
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
  meeting or after 15 April (15 June for consolidated accounts) of the year after the financial
  year, each of the two ends moved to the next working day if the ASF is closed on it.
* 96.º n.º 1: each condition is an input, except those with a number (e: the list of risks, f: 5 %, g: the surrender
  value, h: the assets with n.º 2 and 3). 96.º n.º 4 and n.º 6 are read together: the ban on going back to a calculation
  without the adjustment is lifted when n.º 6 makes the undertaking stop applying it.
* 97.º: spreads and rates are integers in one unit chosen by the caller (the 85 bp threshold of 98.º n.º 8 fixes basis
  points there). Percentages of a spread are kept exact by cross-multiplication. The matching adjustment is the difference
  of n.º 2 less the fundamental spread (n.º 3).
* 97.º n.º 6: the fundamental spread "é igual à soma" of two credit spreads (a) and "não pode ser
  inferior" to a fraction of the long-term average spread (b, c). Both readings are defined:
  `fsLiteral` (a and b/c at once) and `fsMax100`.
* 98.º: spreads in basis points, and the adjustment is returned multiplied by 100 so that 65 % is exact.
* 109.º n.º 2: an element is ancillary own funds if it can be called to absorb losses, is not a basic own-fund element and has
  not already been paid in or called (n.º 4).
* 114.º: the rule yields a tier only when none of the other provisions ("artigo anterior", delegated act) classifies the
  element; this other classification is an input.
* 117.º, 120.º: the confidence level is in milli-percent (99,5 % is 99500).

## Findings
* `fsLiteral_none_iff`, `fsLiteral_sem_valor`: depends on the reading. 97.º n.º 6 a) says that the
  fundamental spread «É igual à soma» of the two credit spreads, and b) and c) that it «não pode ser
  inferior a» 30 % (35 %) of the long-term average spread.
  - a) is an identity: when the sum is below that floor no value satisfies the text, and n.º 8 only
    gives a way out when no reliable default statistics exist;
  - b) and c) are a floor that corrects the sum of a), so the larger of the two applies
    (`fsMax100`). No defect, though the text does not say that the floor overrides a).

## Other properties
* `acrescimo_salto_85`: 98.º n.º 8 only adds the country difference when the country spread is above 85 bp, so with a zero
  currency spread the add-on jumps from 0 at 85 bp to 86 bp at 86 bp (a cliff, not an error).
* `maioria_minima`: the majority of 70.º n.º 3 and 4 needs more than half, so half of an even body does not suffice.
* `suspensao_sem_limite_com_procedimento`: 71.º n.º 3 has no end date for a suspension while a procedure is open.
* `inicio_ate_ao_trigesimo_dia`, `aviso_minimo_exemplo`: with the minimum notice of 69.º n.º 5 the
  start day can come before the tacit non-opposition is formed.
* `entrega_iff_prazo`, `prazo85_no_maximo_abril`: the filing deadline of 85.º is never later than 15
  April (15 June if consolidated) or the next working day.
* 96.º n.º 7 and 98.º n.º 11 forbid the same combination, so both use one definition,
  `combinacaoCAVAValida`.
* `limite_5_por_cento_mortalidade`, `proibicao_exemplo`: the edges of 96.º n.º 1 f) and n.º 6.
* `va_pais_com_acrescimo`, `acrescimo_monotono`: with the country add-on the volatility adjustment is 65 % of the country spread less the
  currency spread.
* The six risks of 117.º n.º 5 are all required (`riscosMinimos117`), and 120.º n.º 9 allows own
  parameters only in the underwriting modules (`eModuloDeSubscricao`). Both are definitions.
* `fs_ajustado_limita_ca`: the increase of the fundamental spread in 97.º n.º 4 is the smallest one that keeps the adjustment
  for non-investment-grade assets from exceeding that of investment grade.
* `dividir` takes the market shares in the order given while they fit in the 20 % cap of 82.º n.º 3,
  and never passes it (`dividir_dentro_do_limite`). That the smallest shares come first (n.º 4)
  depends on the order given.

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
open Law.Prazos (Cal addC cpaEnd roll roll_ge pt D)

/-! ## Dates -/

/-- `t` is no later than the day that closes `k` months counted from `s`. -/
def emMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (t ≤ addMonths s k)

/-- `t` is after the day that closes `k` months counted from `s`. -/
def depoisDeMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (addMonths s k < t)

/-- Last day (day number) of a period of `k` months counted from `s`, for an act before the ASF. -/
def fimMeses (C : Cal) (s : Date) (k : Nat) : Nat := roll C.opn (addMonths s k).toDays

/-- Last day (day number) of a period of `n` days counted from `s` by the CPA. -/
def fimDias (C : Cal) (s : Date) (n : Nat) : Nat := cpaEnd C false s.toDays n

/-- The period that ends on day `fim` is over on `hoje`, and the event had not happened by its end.
An event from before the period counts as one that happened. -/
def semAtoNoPrazo (fim : Nat) (ato : Option Date) (hoje : Date) : Bool :=
  decide (fim < hoje.toDays) && !ato.any fun d => decide (d.toDays ≤ fim)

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

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 5, art. 13 (vigor 1900-01-01). The notice is on time if
given at least 30 days, in the days of the CPA, before the date planned for starting the new
functions: the 30th counted day from the day of the notice, which may be the first, comes before
that date. -/
def avisoAtempado (C : Cal) (comunicacao inicio : Date) : Bool :=
  decide (addC C.biz (comunicacao.toDays - 1) 30 < inicio.toDays)

/-- Source: Lei 147/2015 [anexo] art. 69 n.º 5, art. 13 (vigor 1900-01-01). On day `hoje` the ASF is
deemed not to oppose: 30 days have passed since the notice and it had not decided within them. A
decision from before the notice is not about it. -/
def naoOposicaoTacita (C : Cal) (comunicacao : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  semAtoNoPrazo (fimDias C comunicacao 30) (decisao.filter fun d => decide (comunicacao ≤ d)) hoje

/-- A decision of 1 February, from before the notice of 2 March 2026, does not prevent the tacit
non-opposition; one of the day of the notice does. -/
theorem decisao_anterior_nao_e_oposicao :
    naoOposicaoTacita pt ⟨2026, 3, 2⟩ (some ⟨2026, 2, 1⟩) ⟨2026, 5, 4⟩ = true ∧
      naoOposicaoTacita pt ⟨2026, 3, 2⟩ (some ⟨2026, 3, 2⟩) ⟨2026, 5, 4⟩ = false := by
  decide +kernel

/-- If the functions start up to the 30th counted day after the notice, the tacit non-opposition is
not yet formed on that day: the ASF may still decide. -/
theorem inicio_ate_ao_trigesimo_dia (C : Cal) (c inicio : Date)
    (h : inicio.toDays ≤ addC C.biz c.toDays 30) : naoOposicaoTacita C c none inicio = false := by
  have h1 : inicio.toDays ≤ fimDias C c 30 := by
    simp only [fimDias, cpaEnd, Bool.false_eq_true, ↓reduceIte]
    exact Nat.le_trans h (roll_ge _ _)
  simp [naoOposicaoTacita, semAtoNoPrazo, Nat.not_lt.mpr h1]

/-- The minimum notice leaves such a day: given on 2 March 2026, it is on time for a start on 14
April and not on the 13th, and on the 14th there is no tacit non-opposition yet. -/
theorem aviso_minimo_exemplo :
    avisoAtempado pt ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = true ∧
      avisoAtempado pt ⟨2026, 3, 2⟩ ⟨2026, 4, 13⟩ = false ∧
      naoOposicaoTacita pt ⟨2026, 3, 2⟩ none ⟨2026, 4, 14⟩ = false := by
  decide +kernel

/-! ## Art. 70.º: independence (majorities) -/

/-- Source: Lei 147/2015 [anexo] art. 70 n.º 3 e 4 (vigor 1900-01-01). The supervisory body, and the financial matters
committee of a general and supervisory board, must have a majority of independent members (more than half). -/
def maioriaIndependentes (independentes total : Nat) : Bool := decide (total < 2 * independentes)

theorem maioria_minima (i n : Nat) : maioriaIndependentes i n = true ↔ n / 2 + 1 ≤ i := by
  simp only [maioriaIndependentes, decide_eq_true_eq]; omega

/-! ## Art. 71.º: provisional suspension -/

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 1 (vigor 2018-01-01). The ASF may suspend a
member of the management or supervisory body provisionally in a situation of justified urgency and
to prevent the risk of serious damage to sound and prudent management or to financial stability. -/
def podeSuspender (urgenciaJustificada riscoGraveGestao riscoGraveEstabilidade : Bool) : Bool :=
  urgenciaJustificada && (riscoGraveGestao || riscoGraveEstabilidade)

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 2 (vigor 2018-01-01). The communication of the
suspension must state its preventive character. -/
def comunicacaoSuspensaoValida (mencionaCaraterPreventivo : Bool) : Bool := mencionaCaraterPreventivo

/-- Source: Lei 147/2015 [anexo] art. 71 n.º 3 (vigor 2018-01-01), art. 13 (vigor 1900-01-01). The
suspension ends by decision of the ASF (a), by cancellation of the registration (b), by a measure of
45.º n.º 3 (c), or when 30 days have run since the suspension without a procedure having been
started to decide b) or c) (d).

A procedure already open when the suspension starts also keeps it: d) only ends it «sem que seja
instaurado procedimento». -/
def cessaSuspensao (C : Cal) (decisaoAsf registoCancelado medida45n3 : Bool) (suspensao : Date)
    (procedimentoIniciado : Option Date) (hoje : Date) : Bool :=
  decisaoAsf || registoCancelado || medida45n3 ||
    semAtoNoPrazo (fimDias C suspensao 30) procedimentoIniciado hoje

/-- If the procedure is started within the 30 days, and none of a) to c) happens, the suspension never ends by the passing
of time: the text sets no maximum duration. -/
theorem suspensao_sem_limite_com_procedimento (C : Cal) (s p hoje : Date)
    (hp : p.toDays ≤ fimDias C s 30) :
    cessaSuspensao C false false false s (some p) hoje = false := by
  simp [cessaSuspensao, semAtoNoPrazo, hp]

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

theorem dividir_sum_le (quotas : List Int) (cap : Int) (h : 0 ≤ cap) :
    (dividir quotas cap).1.sum ≤ cap := by
  induction quotas generalizing cap with
  | nil => simpa [dividir] using h
  | cons q qs ih =>
    unfold dividir
    split
    · have := ih (cap - q) (by omega)
      simp only [List.sum_cons]
      omega
    · simpa using h

/-- Those chosen by `dividir` respect the 20 % cap of n.º 3. -/
theorem dividir_dentro_do_limite (quotas : List Rate) :
    dentroDoLimite (dividir quotas limiteQuota).1 = true := by
  have h := dividir_sum_le quotas limiteQuota (by decide)
  simpa [dentroDoLimite] using h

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

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 2 a), art. 13 (vigor 1900-01-01). Important event after
a breach of the MCR on `incumprimento`: the ASF considers that the undertaking cannot present a
short-term financing plan, or the plan did not reach the ASF within one month of the breach (checked
on `hoje`).

A plan from before the breach counts: the event is that the plan «não lhe seja transmitido», and
307.º asks for it as soon as there is a risk of breach. -/
def eventoImportanteMCR (C : Cal) (incumprimento : Date) (asfConsideraSemPlano : Bool)
    (plano : Option Date) (hoje : Date) : Bool :=
  asfConsideraSemPlano || semAtoNoPrazo (fimMeses C incumprimento 1) plano hoje

/-- Source: Lei 147/2015 [anexo] art. 84 n.º 2 b), art. 13 (vigor 1900-01-01). Important event after
a significant breach of the SCR: no reasoned recovery plan reached the ASF within two months of the
breach.

A plan from before the breach counts: the event is that it «não seja transmitido», and 306.º n.ºs 1
and 2 ask for it as soon as there is a risk of breach. -/
def eventoImportanteSCR (C : Cal) (incumprimentoSignificativo : Bool) (incumprimento : Date)
    (plano : Option Date) (hoje : Date) : Bool :=
  incumprimentoSignificativo && semAtoNoPrazo (fimMeses C incumprimento 2) plano hoje

/-- The two months from 27 October 2026 end on Sunday 27 December: a plan sent on Monday is on
time. -/
theorem plano_em_dia_util_seguinte :
    eventoImportanteSCR pt true ⟨2026, 10, 27⟩ (some ⟨2026, 12, 28⟩) ⟨2027, 1, 4⟩ = false := by
  decide +kernel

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

/-- An MCR breach corrected on the last day of the third month is not disclosable under n.º 4. -/
theorem corrigido_no_ultimo_dia :
    divulgarMCRNaoCorrigido true ⟨2024, 1, 10⟩ (some ⟨2024, 4, 10⟩) ⟨2024, 6, 1⟩ = false := by decide

/-! ## Art. 85.º: filing of the accounts -/

/-- Source: Lei 147/2015 [anexo] art. 85 n.º 3, art. 13 (vigor 1900-01-01). Latest day (day number)
for the financial year `ano`: 15 April, or 15 June for consolidated accounts, of the next year, or
the next working day. -/
def limite85n3 (C : Cal) (ano : Nat) (consolidadas : Bool) : Nat :=
  roll C.opn (⟨ano + 1, if consolidadas then 6 else 4, 15⟩ : Date).toDays

/-- Source: Lei 147/2015 [anexo] art. 85 n.º 2 e 3, art. 13 (vigor 1900-01-01). The accounts of the
financial year `ano` reach the ASF within 15 days of the annual general meeting that approves them,
and in any case by the day of n.º 3, even if not yet approved (`assembleia = none`).

Accounts sent before the meeting are on time: n.º 3 has them sent «ainda que não se encontrem
aprovados». -/
def entregaTempestiva85 (C : Cal) (ano : Nat) (consolidadas : Bool) (assembleia : Option Date)
    (entrega : Date) : Bool :=
  decide (entrega.toDays ≤ limite85n3 C ano consolidadas) &&
    assembleia.all fun a => decide (entrega.toDays ≤ fimDias C a 15)

/-- The effective last day (day number) under n.º 2 and 3 together. -/
def prazoEfetivo85 (C : Cal) (ano : Nat) (consolidadas : Bool) (assembleia : Option Date) : Nat :=
  match assembleia with
  | some a => min (fimDias C a 15) (limite85n3 C ano consolidadas)
  | none => limite85n3 C ano consolidadas

/-- Source: Lei 147/2015 [anexo] art. 85 n.º 1 e 4 (vigor 1900-01-01). Annual filing, with the
accounts certified by the statutory auditor. -/
def entregaConforme85 (C : Cal) (ano : Nat) (consolidadas : Bool) (assembleia : Option Date)
    (entrega : Date) (certificadasPeloRoc : Bool) : Bool :=
  entregaTempestiva85 C ano consolidadas assembleia entrega && certificadasPeloRoc

theorem entrega_iff_prazo (C : Cal) (ano : Nat) (c : Bool) (a : Option Date) (e : Date) :
    entregaTempestiva85 C ano c a e = true ↔ e.toDays ≤ prazoEfetivo85 C ano c a := by
  cases a with
  | none => simp [entregaTempestiva85, prazoEfetivo85]
  | some d =>
    simp only [entregaTempestiva85, prazoEfetivo85, Option.all_some, Bool.and_eq_true,
      decide_eq_true_eq]
    omega

theorem prazo85_no_maximo_abril (C : Cal) (ano : Nat) (c : Bool) (a : Option Date) :
    prazoEfetivo85 C ano c a ≤ limite85n3 C ano c := by
  cases a with
  | none => exact Nat.le_refl _
  | some d => exact Nat.min_le_right _ _

/-- For 2027 the latest day is Monday 17 April 2028: 14 April is Good Friday and the 15th a
Saturday. -/
theorem limite85_exercicio_2027 : limite85n3 pt 2027 false = D 2028 4 17 := by
  decide +kernel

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

/-- Source: Lei 147/2015 [anexo] art. 96 n.º 1 e 7 (vigor 1900-01-01). Matching adjustment applies
with the prior approval of the ASF, if the conditions of n.º 1 are met and the term structure does
not include the volatility adjustment. The ban of 24 months of n.º 6 is apart, in
`proibidoReaplicarCA`. -/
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

/-- A portfolio that stops after the two months has the 24-month ban from the day after; the ban ends on the last day of the 24
months counted from the end of the two months. -/
theorem proibicao_exemplo :
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2024, 3, 11⟩ = true ∧
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2026, 3, 10⟩ = true ∧
    proibidoReaplicarCA ⟨2024, 1, 10⟩ none ⟨2026, 3, 11⟩ = false := by decide

/-- A failure repaired on the last day of the two months does not make the undertaking stop. -/
theorem restabelecido_a_tempo :
    deveCessarCA ⟨2024, 1, 10⟩ (some ⟨2024, 3, 10⟩) ⟨2024, 9, 1⟩ = false := by decide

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

/-- The reading of a) as an identity gives no value exactly when the sum is below the floor. -/
theorem fsLiteral_none_iff (pd pr m : Int) (s : Bool) :
    fsLiteral pd pr m s = none ↔ respeitaPiso s m (pd + pr) = false := by
  unfold fsLiteral
  by_cases h : respeitaPiso s m (pd + pr) = true <;> simp [h]

/-- Finding that depends on the reading: when the sum of the two credit spreads is below the floor,
no fundamental spread is both equal to the sum (a) and at least the floor (b, c). No defect if the
floor corrects the sum (`fsMax100`). -/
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

/-- With a zero currency spread, the add-on goes from 0 at 85 bp to 86 bp at 86 bp: a cliff at the threshold. -/
theorem acrescimo_salto_85 : acrescimoPais 85 0 = 0 ∧ acrescimoPais 86 0 = 86 := by decide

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

end Law.Acts.Lei_147_2015.P002
