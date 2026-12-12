import Law.Common
import Law.Prazos.Counting
import Law.Penal.Frames

/-!
# DL 48/1995 and Código Penal, general part: consent, suspended sentences, accessory penalties, indeterminate sentences

## Articles formalized
Approving decree (the diploma's own articles): 2 (revocations), 6 and 7 (cumulative prison and fine), 8 (discount on a
fine stated in money), 10 and 11 (suspension and interruption of prescription in proceedings brought by 1987-12-31).
Código Penal: 38 (consent), 44 (home detention: changes and revocation), 51, 54, 55, 56 (suspended sentence: duties,
reinsertion plan, breach, revocation), 64 (parole regime), 66 and 67 (prohibition and suspension of office), 69-B and
69-C (accessory penalties for sexual crimes), 74 (exemption from penalty), 83 to 86 and 90 (relatively indeterminate
sentence).

## Modelling choices and readings
* Durations of penalties are in days with the convention of `Law.Penal.Frames` (month = 30, year = 360); two thirds are
  kept exact by scaling by 3. Periods between calendar dates use `Law.Prazos.addMonths`.
* Facts left to the court's judgment are `Bool` inputs. "Pode" is encoded as what is open to the court, not as a result.
* DL 48/95, 6: the single fine keeps a part in days and a part in money, because the two cannot be added as numbers.
  "Sempre que se tratar de multas em tempo" is read as requiring that the whole fine be in days.
* CP 38 n.º 3: "mais de 16 anos" is read as 16 completed (the readings are compared in `Law.Idades.Ages`). n.º 4: whether
  the attempt penalty also needs CP 23 n.º 1 is disputed; `consentimento_desconhecido_leituras` gives the difference.
* CP 55 d): the limits are encoded cumulatively and, as a second reading, with the one-year minimum prevailing over the
  half. The half is tested against a single extension; the text does not say whether successive extensions add up.
* CP 66 n.º 1: "punido com pena de prisão superior a 3 anos" is read as the penalty actually imposed, which is what the
  clause on exemption from penalty and the complementary threshold of CP 46 n.º 1 suggest. The reading by the abstract
  maximum is also encoded.
* CP 74 n.º 1: prison up to 6 months qualifies whether or not a fine is an alternative; a cumulative fine does not (DL
  48/95, 9 extends the regime to that case in separate legislation, and is not encoded here).
* CP 83 n.º 3: "a do crime seguinte" is read as the next crime in time. A second reading, in which a gap above the limit
  also removes everything before it, is encoded for comparison.
* CP 83/84: when both apply, 83 is taken to prevail, being the narrower and more severe rule.
* CP 85: "os crimes" are the present one and the earlier ones relied on; as the present one is the last, all were
  committed before the age of 25 exactly when the present one was. n.º 2 does not repeat the 25-year cap, which is
  applied through CP 41 n.º 3.
* CP 90 n.º 1: "dois terços da pena" (61 n.º 3) is transposed as the minimum of the indeterminate sentence.

## Findings
* CP 83 n.º 3 (`art83_lacuna_no_meio`): under the literal reading, a gap above 5 years removes only the crime just before
  it, so the most recent earlier crime can be disregarded while older ones still count.
* CP 55 d) (`prorrogacao_cumulativa_iff`, `prorrogacao_piso_iff`): an extension of up to half the initial period, of at
  least 1 year and within the 5-year maximum, is impossible for initial periods above 4 years, and for those below 2 years
  unless the one-year minimum overrides the half.
* CP 66 n.º 1 (`art66_dispensa_pior_que_pena`): with the penalty actually imposed as the test, an official exempted from
  penalty for corruption can be barred from office, but one sentenced to up to 3 years for the same crime cannot (CP 46
  only offers the prohibition as a substitute for the prison). It disappears under the abstract reading.
* CP 69-B and 69-C (`art176B_fora`): organising travel for sexual tourism with minors (176-B) is skipped by the list
  "163.º a 176.º-A e 176.º-C", so it allows none of these accessory penalties.
* CP 69-B n.º 2 (`art69B_n2_omite_nao_remuneradas`): "ainda que não remuneradas" appears in n.ºs 1 and 3 but not in n.º 2,
  the case of a minor victim. Depends on an a contrario reading; "funções ou atividades" may cover unpaid ones anyway.

## Left out
CP 38 n.º 2 as to the form of consent (any means), CP 44 n.º 1 as to which circumstances are relevant, CP 54 n.º 1 (content
of the plan), CP 66 n.º 2 and 67 n.º 3 as to which professions depend on a public title. CP 42 is in the triage file.
-/

namespace Law.Acts.DL_48_1995.P001

open Law.Prazos (addMonths)
open Law.Penal.Frames (month year prisonMaxAbs sub49x3 fineAfterDiscount attHi15 attemptPunishable)

/-! ## DL 48/95, 2 — revocations -/

/-- A legal provision, located by diploma, article, number and paragraph, with the facts that DL 48/95, 2 tests. -/
structure Disposicao where
  diploma : String
  artigo : Nat
  numero : Nat := 0
  alinea : String := ""
  /-- Date of the provision: only provisions already in existence can be revoked. -/
  data : Date
  /-- "disposições legais avulsas": not part of the Código Penal. -/
  avulsa : Bool
  /-- It provides for or punishes facts incriminated by the Código Penal. -/
  incriminaFactoDoCP : Bool
  /-- It belongs to separate criminal legislation. -/
  legislacaoPenalAvulsa : Bool
  /-- It prohibits or restricts replacing prison by a fine, or suspending prison. -/
  limitaSubstituicaoOuSuspensao : Bool

/-- Source: DL 48/1995 [corpo] art. 2 n.º 2 (vigor 1995-10-01). The provisions revoked by name. -/
def revogadaPorNome (p : Disposicao) : Bool :=
  match p.diploma with
  | "DL 85-C/75" => p.artigo == 28 && p.numero == 1
  | "DL 314/78" => p.artigo == 190
  | "DL 65/84" | "DL 101-A/88" => true
  | "DL 124/90" => p.artigo == 2 || (p.artigo == 4 && p.numero == 2 && p.alinea == "a") || (p.artigo == 5 && p.numero == 1)
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 2 n.ºs 1, 2, 3 (vigor 1995-10-01). Whether a provision is revoked by the decree: separate
provisions on facts incriminated by the Código Penal (n.º 1), those listed (n.º 2), and those of separate criminal
legislation limiting substitution by a fine or suspension of prison (n.º 3). The effect is from 1 October 1995. -/
def revogada (p : Disposicao) (hoje : Date) : Bool :=
  decide (p.data < ⟨1995, 10, 1⟩) && decide ((⟨1995, 10, 1⟩ : Date) ≤ hoje) &&
    ((p.avulsa && p.incriminaFactoDoCP) || revogadaPorNome p ||
      (p.legislacaoPenalAvulsa && p.limitaSubstituicaoOuSuspensao))

/-! ## DL 48/95, 6, 7 and 8 — cumulative prison and fine -/

/-- A fine as a statute states it: in days ("em tempo") or as an amount ("em quantia"). -/
inductive Multa
  | emTempo (dias : Nat)
  | emQuantia (valor : Cents)

/-- The single fine of DL 48/95, 6: its part in days and its part in money. -/
structure MultaUnica where
  dias : Nat
  quantia : Cents
  /-- The directly imposed fine was in days, so that the whole is "em tempo". -/
  todaEmTempo : Bool

/-- Source: DL 48/1995 [corpo] art. 6 n.º 1 (vigor 1900-01-01). When a provision lays down cumulative prison and fine and the
prison is replaced by a fine of `diasSubstituicao` days, one fine is applied: the sum of the two. Otherwise `none`. -/
def multaUnica (normaCumulativa prisaoSubstituidaPorMulta : Bool) (direta : Multa) (diasSubstituicao : Nat) :
    Option MultaUnica :=
  if normaCumulativa && prisaoSubstituidaPorMulta then
    match direta with
    | .emTempo d => some ⟨d + diasSubstituicao, 0, true⟩
    | .emQuantia q => some ⟨diasSubstituicao, q, false⟩
  else none

/-- Source: DL 48/1995 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Subsidiary prison for the unpaid single fine, times 3: CP 49
(two thirds of the days) applies when the fines are in days; `none` when this paragraph does not make it applicable. -/
def prisaoSubsidiariaX3 (m : MultaUnica) : Option Nat :=
  if m.todaEmTempo then some (sub49x3 m.dias) else none

/-- Nothing paid, all fines in days. With the single fine, two thirds of the total are served. If the two fines had stayed
separate, CP 45 n.º 2 would require the whole prison `p` of the judgment, plus two thirds of the direct fine. The single
fine is the milder of the two exactly when the substitution fine is below one and a half times the prison. -/
theorem multa_unica_mais_favoravel_iff (d s p : Nat) :
    ((multaUnica true true (.emTempo d) s).bind prisaoSubsidiariaX3 = some (2 * (d + s))) ∧
    (2 * (d + s) < 3 * p + sub49x3 d ↔ 2 * s < 3 * p) := by
  constructor
  · rfl
  · unfold sub49x3; omega

/-- The two principal penalties of a cumulative provision. -/
inductive PenaCumulada
  | prisao | multa
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 7 (vigor 1900-01-01). Whether a penalty of a cumulative sentence is to be executed now: the
suspension ordered by the court reaches the prison only, and the fine stays due. -/
def executavel (suspensaoDecretada : Bool) : PenaCumulada → Bool
  | .prisao => !suspensaoDecretada
  | .multa => true

/-- What is left of a fine after the discount of CP 80. -/
inductive MultaRestante
  | dias (n : Nat)
  | quantia (v : Cents)
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 8 (vigor 1900-01-01). Discount of time already spent in detention (CP 80) when it must fall
on the fine. For a fine in money, alone or with prison, the discount is the amount the court finds equitable (`equitativo`,
an input). For a fine in days the rule stays CP 80 n.º 2: each day of detention counts for `r` days of fine, with
`r ≥ 1`. -/
def multaAposDesconto (incideSobreMulta : Bool) (detidos r : Nat) (equitativo : Cents) : Multa → MultaRestante
  | .emTempo d => .dias (if incideSobreMulta then fineAfterDiscount d detidos r else d)
  | .emQuantia q => .quantia (if incideSobreMulta then max 0 (q - equitativo) else q)

/-! ## DL 48/95, 10 and 11 — prescription in proceedings brought by 31 December 1987 -/

/-- A criminal case, as far as DL 48/95, 10 and 11 are concerned. -/
structure ProcessoAntigo where
  instaurado : Date
  /-- Notification of the "despacho de pronúncia ou equivalente". -/
  notificacaoPronuncia : Option Date
  /-- Day on which the proceedings ceased to be pending, if they did. -/
  fimPendencia : Option Date
  /-- "processo de ausentes". -/
  ausentes : Bool

/-- "Nos processos instaurados até 31 de Dezembro de 1987", the common condition of DL 48/95, 10 and 11. -/
def instauradoAte1987 (p : ProcessoAntigo) : Bool := decide (p.instaurado ≤ ⟨1987, 12, 31⟩)

/-- Whether the proceedings are pending on day `d`. -/
def pendente (p : ProcessoAntigo) (d : Date) : Bool :=
  match p.fimPendencia with
  | none => true
  | some f => decide (d < f)

/-- Source: DL 48/1995 [corpo] art. 10 (vigor 1900-01-01). Whether prescription is suspended on day `d`: from the notification of
the pronúncia for as long as the proceedings are pending, except in proceedings against absent defendants. -/
def prescricaoSuspensa (p : ProcessoAntigo) (d : Date) : Bool :=
  instauradoAte1987 p && !p.ausentes && pendente p d &&
    match p.notificacaoPronuncia with
    | none => false
    | some n => decide (n ≤ d)

/-- Acts in the proceedings that may interrupt prescription under DL 48/95, 11. -/
inductive ActoProcessual
  /-- a) notification for first statements, to appear or to be questioned. -/
  | notificacaoPrimeirasDeclaracoes (comoArguido naInstrucaoPreparatoria : Bool)
  /-- b) -/
  | prisao
  /-- c) -/
  | notificacaoPronunciaOuEquivalente
  /-- d) -/
  | marcacaoDiaJulgamento
  | outro

/-- Source: DL 48/1995 [corpo] art. 11 a), b), c), d) (vigor 1900-01-01). Whether an act interrupts prescription in proceedings
brought by the end of 1987. Setting the day of trial counts only in proceedings against absent defendants. -/
def interrompePrescricao (p : ProcessoAntigo) (a : ActoProcessual) : Bool :=
  instauradoAte1987 p &&
    match a with
    | .notificacaoPrimeirasDeclaracoes arguido instrucao => arguido && instrucao
    | .prisao | .notificacaoPronunciaOuEquivalente => true
    | .marcacaoDiaJulgamento => p.ausentes
    | .outro => false

/-- In these old cases the suspension has no maximum: while the case is pending it holds on every day from the
notification on, however late, where CP 120 n.º 2 ("a suspensão não pode ultrapassar 3 anos") would have ended it. -/
theorem suspensao_antiga_sem_maximo (p : ProcessoAntigo) (n d : Date) (h87 : instauradoAte1987 p = true)
    (ha : p.ausentes = false) (hp : p.fimPendencia = none) (hn : p.notificacaoPronuncia = some n)
    (hd : n ≤ d) : prescricaoSuspensa p d = true := by
  simp [prescricaoSuspensa, pendente, h87, ha, hp, hn, hd]

/-! ## CP 38 — consent -/

/-- The facts on which consent depends. -/
structure Consentimento where
  /-- A case "especialmente previsto na lei", outside the general rule. -/
  casoEspecial : Bool
  interesseLivrementeDisponivel : Bool
  ofendeBonsCostumes : Bool
  /-- The means used expresses a serious, free and informed will of the holder of the interest. -/
  vontadeSeriaLivreEsclarecida : Bool
  revogadoAntesDaExecucao : Bool
  nascimento : Date
  prestadoEm : Date
  /-- Able to understand its meaning and scope when giving it. -/
  discernimento : Bool
  conhecidoDoAgente : Bool

/-- Source: DL 48/1995 [corpo] art. 38 n.ºs 2 and 3 (vigor 2007-09-15). Effective consent: serious, free and informed will, not
revoked before the act, given by someone over 16 (16 completed) with the necessary discernment. -/
def consentimentoEficaz (c : Consentimento) : Bool :=
  c.vontadeSeriaLivreEsclarecida && !c.revogadoAntesDaExecucao &&
    decide (addMonths c.nascimento (16 * 12) ≤ c.prestadoEm) && c.discernimento

inductive EfeitoConsentimento
  | excluiIlicitude
  | punivelComPenaDaTentativa
  /-- CP 38 gives the consent no effect. -/
  | semEfeito
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 38 n.ºs 1 and 4 (vigor 2007-09-15). Effect of consent: it excludes unlawfulness when the
interest is freely disposable and the act does not offend good morals; if the agent did not know of it, he is punishable with
the penalty of the attempt. Cases specially provided for in the law are excluded by their own rule. -/
def efeitoConsentimento (c : Consentimento) : EfeitoConsentimento :=
  if c.casoEspecial then .excluiIlicitude
  else if consentimentoEficaz c && c.interesseLivrementeDisponivel && !c.ofendeBonsCostumes then
    if c.conhecidoDoAgente then .excluiIlicitude else .punivelComPenaDaTentativa
  else .semEfeito

/-- Maximum penalty (times 15) when the consent was unknown to the agent, for a crime of maximum `hi`. `exigeArt23` is the
reading in which the attempt must itself be punishable under CP 23 n.º 1 (maximum above 3 years). -/
def maximoConsentimentoDesconhecidoX15 (exigeArt23 : Bool) (hi : Nat) : Nat :=
  if exigeArt23 && decide (hi ≤ 3 * year) then 0 else attHi15 hi

/-- The two readings of CP 38 n.º 4 differ exactly for crimes punishable with at most 3 years of prison: punished under the
first, not punished under the second. -/
theorem consentimento_desconhecido_leituras (hi : Nat) (h : 0 < hi) :
    maximoConsentimentoDesconhecidoX15 true hi ≠ maximoConsentimentoDesconhecidoX15 false hi ↔
      ¬ attemptPunishable hi := by
  unfold maximoConsentimentoDesconhecidoX15 attemptPunishable attHi15 year
  by_cases h1 : hi ≤ 3 * 360 <;> simp [h1] <;> omega

/-! ## CP 44 — home detention -/

/-- Source: DL 48/1995 [corpo] art. 44 n.º 1 (vigor 2017-11-21). Leaves of absence and rules of conduct may be changed until the
end of the sentence, on relevant circumstances that arose, or became known to the court, only later. -/
def podeModificarRPH (hoje termoDaPena : Date) (circunstanciaRelevante superveniente conhecidaDepois : Bool) : Bool :=
  decide (hoje ≤ termoDaPena) && circunstanciaRelevante && (superveniente || conhecidaDepois)

/-- Facts occurring during home detention or during a suspended sentence. -/
structure Incumprimento where
  /-- Gross or repeated breach of the rules of conduct, the plan or the other duties of the regime. -/
  infracaoGrosseiraOuRepetida : Bool
  /-- A crime for which the person comes to be convicted. -/
  crimeComCondenacao : Bool
  /-- It shows that the purposes of the measure could not be achieved through it. -/
  finalidadesFrustradas : Bool
  prisaoPreventiva : Bool

/-- Source: DL 48/1995 [corpo] art. 44 n.º 2 a), b), c) (vigor 2017-11-21). When the court must revoke home detention. -/
def revogaRPH (i : Incumprimento) : Bool :=
  i.infracaoGrosseiraOuRepetida || (i.crimeComCondenacao && i.finalidadesFrustradas) || i.prisaoPreventiva

/-- Source: DL 48/1995 [corpo] art. 44 n.º 3 (vigor 2017-11-21). On revocation, days to serve in prison: what is not yet served. -/
def prisaoAposRevogacaoRPH (i : Incumprimento) (pena cumprida : Nat) : Nat :=
  if revogaRPH i then pena - cumprida else 0

/-- Source: DL 48/1995 [corpo] art. 44 n.º 4 (vigor 2017-11-21). Parole may be granted only for the time served in prison after
revocation; during home detention CP 43 n.º 5 excludes it. -/
def liberdadeCondicionalPossivelRPH (i : Incumprimento) : Bool := revogaRPH i

/-! ## CP 51 — duties attached to a suspended sentence -/

/-- Source: DL 48/1995 [corpo] art. 51 n.º 1 a), b), c) (vigor 2007-09-15). Duties that may be imposed. The list is of examples
("nomeadamente"), hence `outro`. -/
inductive Dever
  /-- a) pay `imposta` out of the compensation `devida` within a set period, or secure it by suitable guarantee. -/
  | indemnizar (devida imposta : Cents) (prazoFixado caucaoIdonea : Bool)
  /-- b) adequate moral satisfaction to the injured person. -/
  | satisfacaoMoral (adequada : Bool)
  /-- c) contribution in money or in kind of equal value. -/
  | contribuicao (aInstituicaoDeSolidariedadeOuEstado : Bool)
  | outro

/-- Source: DL 48/1995 [corpo] art. 51 n.ºs 1 and 2 (vigor 2007-09-15). Whether a duty may be imposed: it aims at repairing the
harm of the crime, compensation does not exceed what is due, and compliance can reasonably be required of the person. -/
def deverAdmissivel (d : Dever) (reparaOMalDoCrime razoavelmenteExigivel : Bool) : Bool :=
  reparaOMalDoCrime && razoavelmenteExigivel &&
    match d with
    | .indemnizar devida imposta prazo caucao => decide (0 < imposta ∧ imposta ≤ devida) && (prazo || caucao)
    | .satisfacaoMoral adequada => adequada
    | .contribuicao destino => destino
    | .outro => true

/-- Source: DL 48/1995 [corpo] art. 51 n.º 3 (vigor 2007-09-15). Duties may be changed until the end of the suspension period, on
relevant circumstances that arose, or became known to the court, only later. -/
def podeModificarDeveres (hoje fimDaSuspensao : Date) (circunstanciaRelevante superveniente conhecidaDepois : Bool) : Bool :=
  decide (hoje ≤ fimDaSuspensao) && circunstanciaRelevante && (superveniente || conhecidaDepois)

/-- Source: DL 48/1995 [corpo] art. 51 n.º 4 (vigor 2007-09-15). The reinsertion services support and supervise compliance when
duties were imposed and the court so orders. -/
def servicosFiscalizam (deveresImpostos tribunalDetermina : Bool) : Bool := deveresImpostos && tribunalDetermina

/-! ## CP 54 — social reinsertion plan -/

/-- An article of the Código Penal: number and letter suffix (0 = none, 1 = A, 2 = B, 3 = C). -/
structure ArtigoCP where
  num : Nat
  sufixo : Nat := 0
  deriving DecidableEq

/-- Position of an article in the code. -/
def ArtigoCP.pos (a : ArtigoCP) : Nat := a.num * 100 + a.sufixo

/-- "artigos 163.º a 176.º-A", the range used in CP 53 n.º 4 and, with 176-C added, in CP 69-B and 69-C. -/
def de163a176A (a : ArtigoCP) : Bool := decide (16300 ≤ a.pos ∧ a.pos ≤ 17601)

/-- Source: DL 48/1995 [corpo] art. 54 n.º 2 (vigor 2015-09-23). Whether the procedure of the plan was respected: it is made known
to the person and his prior agreement is obtained whenever possible. The agreement is therefore not a condition when it
could not be obtained. -/
def planoRegularmenteComunicado (dadoAConhecer acordoPossivel acordoObtido : Bool) : Bool :=
  dadoAConhecer && (!acordoPossivel || acordoObtido)

/-- Source: DL 48/1995 [corpo] art. 54 n.º 3 (vigor 2015-09-23). Obligations the court may add to the duties and rules of conduct
of CP 51 and 52; the list is of examples. -/
inductive ObrigacaoDoPlano
  | responderConvocatorias
  | receberVisitasEInformarMeiosDeSubsistencia
  | informarAlteracoesEDeslocacoes
  | autorizacaoPreviaParaEstrangeiro
  | outraUtilAoPlano
  deriving DecidableEq

/-- Events in the life of the person under the plan. -/
inductive Evento
  | mudancaDeResidencia | mudancaDeEmprego
  | deslocacao (dias : Nat) (aoEstrangeiro : Bool)

/-- Source: DL 48/1995 [corpo] art. 54 n.º 3 c) (vigor 2015-09-23). Once this obligation is imposed, events to report to the
reinsertion officer: changes of home or job and any trip of more than 8 days (with the date of return). -/
def deveInformar (impostas : List ObrigacaoDoPlano) (e : Evento) : Bool :=
  decide (.informarAlteracoesEDeslocacoes ∈ impostas) &&
    match e with
    | .mudancaDeResidencia | .mudancaDeEmprego => true
    | .deslocacao dias _ => decide (8 < dias)

/-- Source: DL 48/1995 [corpo] art. 54 n.º 3 d) (vigor 2015-09-23). Once this obligation is imposed, going abroad needs prior
authorization of the magistrate, whatever the length of the trip. -/
def precisaAutorizacao (impostas : List ObrigacaoDoPlano) (e : Evento) : Bool :=
  decide (.autorizacaoPreviaParaEstrangeiro ∈ impostas) &&
    match e with
    | .deslocacao _ estrangeiro => estrangeiro
    | _ => false

/-- Source: DL 48/1995 [corpo] art. 54 n.º 4 (vigor 2015-09-23). Probation must aim at preventing reoffending and always include
the technical follow-up found necessary, when the crime is one of CP 163 to 176-A and the victim is a minor (CP 53
n.º 4). -/
def acompanhamentoObrigatorio (crime : ArtigoCP) (vitimaMenor acompanhamentoNecessario : Bool) : Bool :=
  de163a176A crime && vitimaMenor && acompanhamentoNecessario

/-! ## CP 55 — breach of the conditions of the suspension -/

/-- Source: DL 48/1995 [corpo] art. 55 a), b), c), d) (vigor 2007-09-15). What the court may do on a culpable breach. `prorrogar`
carries the number of days added. -/
inductive MedidaIncumprimento
  | solenaAdvertencia
  | exigirGarantias
  | novosDeveresOuExigencias
  | prorrogar (dias : Nat)
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 55 d) (vigor 2007-09-15). Admissible extension of `e` days of a suspension initially set at `p`
days: at most half of `p`, not less than 1 year, and the total not above the 5 years of CP 50 n.º 5. All limits apply. -/
def prorrogacaoAdmissivel (p e : Nat) : Prop := 2 * e ≤ p ∧ 1 * year ≤ e ∧ p + e ≤ 5 * year

instance (p e : Nat) : Decidable (prorrogacaoAdmissivel p e) := inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Second reading of CP 55 d): the one-year minimum prevails over the half, so that exactly 1 year may be added when half of
the initial period is less than that. -/
def prorrogacaoAdmissivelPiso (p e : Nat) : Prop :=
  (2 * e ≤ p ∨ e = 1 * year) ∧ 1 * year ≤ e ∧ p + e ≤ 5 * year

/-- Source: DL 48/1995 [corpo] art. 55 (vigor 2007-09-15). Measures open to the court: only for a culpable breach, during the
suspension, of a duty, a rule of conduct or the plan; the extension must respect alínea d). -/
def medidaDisponivel (durantePeriodo culposo incumpriuDeverRegraOuPlano : Bool) (p : Nat) : MedidaIncumprimento → Bool
  | .prorrogar e => durantePeriodo && culposo && incumpriuDeverRegraOuPlano && decide (prorrogacaoAdmissivel p e)
  | _ => durantePeriodo && culposo && incumpriuDeverRegraOuPlano

/-- With all limits of CP 55 d) applied, some extension is possible exactly for initial periods from 2 to 4 years. -/
theorem prorrogacao_cumulativa_iff (p : Nat) :
    (∃ e, prorrogacaoAdmissivel p e) ↔ 2 * year ≤ p ∧ p ≤ 4 * year := by
  unfold prorrogacaoAdmissivel year
  constructor
  · rintro ⟨e, h⟩; omega
  · intro h; exact ⟨360, by omega⟩

/-- With the one-year minimum prevailing, some extension is possible exactly for initial periods up to 4 years. A suspension
set above 4 years, up to the maximum of 5, can be extended under neither reading. -/
theorem prorrogacao_piso_iff (p : Nat) :
    (∃ e, prorrogacaoAdmissivelPiso p e) ↔ p ≤ 4 * year := by
  unfold prorrogacaoAdmissivelPiso year
  constructor
  · rintro ⟨e, h⟩; omega
  · intro h; exact ⟨360, by omega⟩

/-- The largest extension, half of the initial period, is available only up to an initial period of 3 years and 4 months; above
that the 5-year maximum cuts it. -/
theorem prorrogacao_metade_inteira_iff (e : Nat) :
    prorrogacaoAdmissivel (2 * e) e ↔ 1 * year ≤ e ∧ 2 * e ≤ 3 * year + 4 * month := by
  unfold prorrogacaoAdmissivel year month; omega

/-! ## CP 56 — revocation of the suspension -/

/-- Source: DL 48/1995 [corpo] art. 56 n.º 1 a), b) (vigor 2007-09-15). When the suspension is revoked, for facts occurring during
it (`noDecurso`): gross or repeated breach, or a crime with conviction showing that its purposes could not be achieved. -/
def revogaSuspensao (noDecurso : Bool) (i : Incumprimento) : Bool :=
  noDecurso && (i.infracaoGrosseiraOuRepetida || (i.crimeComCondenacao && i.finalidadesFrustradas))

/-- Source: DL 48/1995 [corpo] art. 56 n.º 2 (vigor 2007-09-15). Effect of revocation: (days of prison to serve, amount returned to
the person). The whole prison of the judgment is served and nothing paid under the duties is returned. -/
def efeitoRevogacaoSuspensao (penaDaSentenca : Nat) (_prestacoesEfetuadas : Cents) : Nat × Cents := (penaDaSentenca, 0)

/-- On the same facts, home detention is revoked in every case in which a suspension would be, and the only further ground is
pre-trial detention, which does not revoke a suspended sentence. -/
theorem revogacao_rph_vs_suspensao (i : Incumprimento) :
    (revogaRPH i = true ∧ revogaSuspensao true i = false) ↔
      (i.prisaoPreventiva = true ∧ i.infracaoGrosseiraOuRepetida = false ∧
        (i.crimeComCondenacao && i.finalidadesFrustradas) = false) := by
  rcases i with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## CP 64 — regime of parole -/

/-- Source: DL 48/1995 [corpo] art. 64 n.º 1 (vigor 2007-09-15). Rules on the suspended sentence that apply to parole: `item` is
the number, or for CP 55 the position of the alínea (1 = a, …, 4 = d). -/
def aplicavelALiberdadeCondicional (artigo item : Nat) : Bool :=
  match artigo with
  | 52 | 54 | 57 => true
  | 53 => decide (item = 1 ∨ item = 2)
  | 55 => decide (1 ≤ item ∧ item ≤ 3)
  | 56 => decide (item = 1)
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 64 n.º 1 (vigor 2007-09-15). Measures open to the court on a culpable breach during parole:
those of CP 55 a) to c), not the extension of alínea d). -/
def medidaDisponivelLC (durante culposo incumpriu : Bool) : MedidaIncumprimento → Bool
  | .prorrogar _ => false
  | _ => durante && culposo && incumpriu

/-- Source: DL 48/1995 [corpo] art. 64 n.º 1 (vigor 2007-09-15). Revocation of parole, on the grounds of CP 56 n.º 1. -/
def revogaLiberdadeCondicional (noDecurso : Bool) (i : Incumprimento) : Bool := revogaSuspensao noDecurso i

/-- Source: DL 48/1995 [corpo] art. 64 n.º 2 (vigor 2007-09-15). Prison to serve after revocation: what is not yet served. Whether
time spent on parole counts as served is not said; `cumprida` is an input. -/
def prisaoAposRevogacaoLC (pena cumprida : Nat) : Nat := pena - cumprida

/-- Source: DL 48/1995 [corpo] art. 64 n.º 3 (vigor 2007-09-15). New parole, under CP 61, for the prison served after revocation:
`resta` is that prison and `t` the part of it served, in days. Consent is always needed; at one half both substantive
conditions, at two thirds only the prognosis, at five sixths of more than 6 years neither. -/
def novaLiberdadeCondicional (consente prognosticoFavoravel compativelOrdemPaz : Bool) (resta t : Nat) : Prop :=
  consente = true ∧
    ((prognosticoFavoravel = true ∧ compativelOrdemPaz = true ∧ resta ≤ 2 * t ∧ 6 * month ≤ t) ∨
     (prognosticoFavoravel = true ∧ 2 * resta ≤ 3 * t ∧ 6 * month ≤ t) ∨
     (6 * year < resta ∧ 5 * resta ≤ 6 * t))

/-- When 6 months or less are left after revocation, no new parole is possible before the end of the sentence. -/
theorem nova_LC_impossivel_ate_6_meses (a b c : Bool) (resta t : Nat) (h : resta ≤ 6 * month) (ht : t < resta) :
    ¬ novaLiberdadeCondicional a b c resta t := by
  unfold novaLiberdadeCondicional year; unfold month at *
  rintro ⟨_, h1 | h1 | h1⟩ <;> omega

/-! ## CP 66 — prohibition of office -/

/-- What the judgment imposed for the crime. -/
inductive Sancao
  | prisao (dias : Nat) | multa | dispensada
  deriving DecidableEq

/-- Whom the prohibition of CP 66 may reach. -/
inductive Agente66
  /-- n.º 1. -/
  | funcionario
  /-- n.º 2: profession depending on a public title, authorization or approval. -/
  | profissaoTitulada
  /-- n.º 3: manager or director of a company of a type in the Código das Sociedades Comerciais. -/
  | gerenteOuAdministrador
  deriving DecidableEq

/-- The facts tested by CP 66. -/
structure Caso66 where
  agente : Agente66
  /-- Crime committed in, or because of, the activity. -/
  noExercicioOuPorCausa : Bool
  sancao : Sancao
  /-- "recebimento ou oferta indevidos de vantagem ou de corrupção". -/
  crimeDeCorrupcao : Bool
  /-- a) -/
  graveAbusoOuViolacaoDeDeveres : Bool
  /-- b) -/
  indignidade : Bool
  /-- c) -/
  perdaDaConfianca : Bool
  /-- n.º 5: the security measure of CP 100 is applied for the same fact. -/
  interdicaoArt100 : Bool

/-- Source: DL 48/1995 [corpo] art. 66 n.º 1 (vigor 2022-03-21). The penalty test, by the penalty imposed: prison above 3 years, or
exemption from penalty for undue advantage or corruption. -/
def limiar66 (s : Sancao) (corrupcao : Bool) : Bool :=
  match s with
  | .prisao d => decide (3 * year < d)
  | .multa => false
  | .dispensada => corrupcao

/-- The same test with "punido com" read as the maximum `maximoAbstrato` of the penalty laid down for the crime. -/
def limiar66Abstrato (maximoAbstrato : Nat) (s : Sancao) (corrupcao : Bool) : Bool :=
  match s with
  | .dispensada => corrupcao
  | _ => decide (3 * year < maximoAbstrato)

/-- Conditions of CP 66 n.ºs 1 to 3 and 5 other than the penalty test. -/
def outrosPressupostos66 (c : Caso66) : Bool :=
  c.noExercicioOuPorCausa && (c.graveAbusoOuViolacaoDeDeveres || c.indignidade || c.perdaDaConfianca) &&
    (c.agente != .gerenteOuAdministrador || c.crimeDeCorrupcao) && !c.interdicaoArt100

/-- Source: DL 48/1995 [corpo] art. 66 n.ºs 1, 2, 3, 5 (vigor 2022-03-21). Whether the prohibition is imposed. Managers are reached
only for undue advantage or corruption, and the prohibition gives way to the interdiction of CP 100 for the same fact. -/
def proibicao66 (c : Caso66) : Bool := limiar66 c.sancao c.crimeDeCorrupcao && outrosPressupostos66 c

/-- Source: DL 48/1995 [corpo] art. 66 n.º 1 (vigor 2022-03-21). Duration of the prohibition: 2 to 8 years. -/
def duracao66 (dias : Nat) : Prop := 2 * year ≤ dias ∧ dias ≤ 8 * year

/-- Source: DL 48/1995 [corpo] art. 66 n.º 4 (vigor 2022-03-21). Whether the prohibition of `duracao` days has run out after
`decorridos` days, of which `privado` were spent deprived of liberty (procedural measure, penalty or security measure). -/
def proibicaoCumprida (duracao decorridos privado : Nat) : Bool := decide (duracao ≤ decorridos - privado)

inductive Destinatario66
  | autoridadeDeQueDepende | registoComercial
  deriving DecidableEq

/-- Persons whose conviction the court must communicate under CP 66 n.º 6. -/
inductive Condenado66
  | titularDeCargoFuncionarioOuAgente | gerenteOuAdministrador | outro

/-- Source: DL 48/1995 [corpo] art. 66 n.º 6 (vigor 2022-03-21). To whom the court communicates a conviction for any crime. -/
def comunicacao66 : Condenado66 → Option Destinatario66
  | .titularDeCargoFuncionarioOuAgente => some .autoridadeDeQueDepende
  | .gerenteOuAdministrador => some .registoComercial
  | .outro => none

/-- **Finding.** With the test made on the penalty imposed, take any corruption case in which the other conditions are met. If
the person is exempted from penalty the prohibition applies; if he is fined or sentenced to up to 3 years it does not. -/
theorem art66_dispensa_pior_que_pena (c : Caso66) (hc : c.crimeDeCorrupcao = true) (ho : outrosPressupostos66 c = true) :
    proibicao66 { c with sancao := .dispensada } = true ∧
    proibicao66 { c with sancao := .multa } = false ∧
    ∀ d, d ≤ 3 * year → proibicao66 { c with sancao := .prisao d } = false := by
  refine ⟨?_, ?_, ?_⟩
  · show (limiar66 .dispensada c.crimeDeCorrupcao && outrosPressupostos66 c) = true
    simp [limiar66, hc, ho]
  · show (limiar66 .multa c.crimeDeCorrupcao && outrosPressupostos66 c) = false
    simp [limiar66]
  · intro d hd
    show (limiar66 (.prisao d) c.crimeDeCorrupcao && outrosPressupostos66 c) = false
    simp [limiar66, Nat.not_lt.mpr hd]

/-- Under the abstract reading the difference disappears for every corruption crime with a maximum above 3 years, as are those
of an official in CP 372 n.º 1 and 373. -/
theorem art66_leitura_abstrata (m : Nat) (hm : 3 * year < m) (s : Sancao) : limiar66Abstrato m s true = true := by
  cases s <;> simp [limiar66Abstrato, hm]

/-! ## CP 67 — suspension of office -/

/-- Source: DL 48/1995 [corpo] art. 67 n.ºs 1 and 3 (vigor 1900-01-01). Whether the person is suspended from a public function, or
from a profession depending on a public title, at a given moment: final sentence of prison, no disciplinary dismissal, and
only while the sentence is being served. -/
def suspensaoDeFuncao (condenacaoDefinitivaEmPrisao exerceFuncaoPublicaOuProfissaoTitulada demitidoDisciplinarmente
    aCumprirPena : Bool) : Bool :=
  condenacaoDefinitivaEmPrisao && exerceFuncaoPublicaOuProfissaoTitulada && !demitidoDisciplinarmente && aCumprirPena

/-- Source: DL 48/1995 [corpo] art. 67 n.º 2 (vigor 1900-01-01). An effect `e` is attached to this suspension when the applicable
legislation attaches it to the disciplinary sanction of suspension. -/
def efeitoDaSuspensao {Efeito : Type} (suspenso : Bool) (efeitosDaSancaoDisciplinar : Efeito → Bool) (e : Efeito) : Bool :=
  suspenso && efeitosDaSancaoDisciplinar e

/-! ## CP 69-B and 69-C — accessory penalties for sexual crimes -/

/-- "crime previsto nos artigos 163.º a 176.º-A e 176.º-C". -/
def crimeSexualListado (a : ArtigoCP) : Bool := de163a176A a || a == ⟨176, 3⟩

/-- The three prohibitions of CP 69-B. -/
inductive Proibicao69B
  /-- n.º 1: activities with regular contact with minors, victim not a minor. -/
  | contactoVitimaAdulta
  /-- n.º 2: activities with regular contact with minors, victim a minor. -/
  | contactoVitimaMenor
  /-- n.º 3: activities in the establishments of CP 166 n.º 1. -/
  | estabelecimentos
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 69-B n.ºs 1, 2, 3 (vigor 2024-03-01). Whether the court may impose each prohibition on a person
punished for the crime of article `a`. -/
def podeProibir69B (a : ArtigoCP) (vitimaMenor : Bool) : Proibicao69B → Bool
  | .contactoVitimaAdulta => crimeSexualListado a && !vitimaMenor
  | .contactoVitimaMenor => crimeSexualListado a && vitimaMenor
  | .estabelecimentos => a == ⟨166, 0⟩

/-- Source: DL 48/1995 [corpo] art. 69-B n.ºs 1, 2, 3 (vigor 2024-03-01). Minimum and maximum duration, in years. In n.º 1 it is set
according to the gravity of the fact and its connection with the function. -/
def anos69B : Proibicao69B → Nat × Nat
  | .contactoVitimaAdulta => (2, 20)
  | .contactoVitimaMenor | .estabelecimentos => (5, 20)

/-- Source: DL 48/1995 [corpo] art. 69-B n.ºs 1, 2, 3 (vigor 2024-03-01). Whether an activity is expressly covered by the wording:
all cover public and private ones; "ainda que não remuneradas" is written in n.ºs 1 and 3 only. -/
def expressamenteAbrangida (p : Proibicao69B) (remunerada : Bool) : Bool := remunerada || p != .contactoVitimaMenor

/-- The measures of CP 69-C. -/
inductive Medida69C
  /-- n.º 1: prohibition of taking charge of a minor, victim not a minor. -/
  | confiancaVitimaAdulta
  /-- n.º 2: the same, victim a minor. -/
  | confiancaVitimaMenor
  /-- n.º 3: loss of the exercise of parental responsibilities. -/
  | inibicaoResponsabilidadesParentais
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 69-C n.ºs 1, 2, 3 (vigor 2024-03-01). Whether the court may impose each measure.
`vitimaDescendente`: the victim descends from the agent, his spouse or a person living with him as a spouse. -/
def podeAplicar69C (a : ArtigoCP) (vitimaMenor vitimaDescendente : Bool) : Medida69C → Bool
  | .confiancaVitimaAdulta => crimeSexualListado a && !vitimaMenor
  | .confiancaVitimaMenor => crimeSexualListado a && vitimaMenor
  | .inibicaoResponsabilidadesParentais => crimeSexualListado a && vitimaDescendente

/-- Source: DL 48/1995 [corpo] art. 69-C n.ºs 1, 2, 3 (vigor 2024-03-01). Minimum and maximum duration, in years. -/
def anos69C : Medida69C → Nat × Nat
  | .confiancaVitimaAdulta => (2, 20)
  | .confiancaVitimaMenor | .inibicaoResponsabilidadesParentais => (5, 20)

/-- Source: DL 48/1995 [corpo] art. 69-C n.º 4 (vigor 2024-03-01). Measures that also reach relations already constituted, as this
paragraph says: those of n.ºs 1 and 2. -/
def abrangeRelacoesConstituidas : Medida69C → Bool
  | .confiancaVitimaAdulta | .confiancaVitimaMenor => true
  | .inibicaoResponsabilidadesParentais => false

/-- **Finding.** Among CP 163 to 176-C, the crime of 176-B (organising travel for sexual tourism with minors) is the only one that
allows none of the accessory penalties of CP 69-B and 69-C, whoever the victim is. -/
theorem art176B_fora (a : ArtigoCP) (h1 : 163 ≤ a.num) (h2 : a.pos ≤ 17603) (hs : a.sufixo < 100) :
    ((∀ m p, podeProibir69B a m p = false) ∧ (∀ m d q, podeAplicar69C a m d q = false)) ↔ a = ⟨176, 2⟩ := by
  rcases a with ⟨n, s⟩
  simp only [ArtigoCP.pos] at h1 h2 hs
  constructor
  · rintro ⟨hp, -⟩
    have h := hp true .contactoVitimaMenor
    simp [podeProibir69B, crimeSexualListado, de163a176A, ArtigoCP.pos] at h
    obtain ⟨hr, hc⟩ := h
    have hr' := hr (by omega)
    have hn : n = 176 := by omega
    have := hc hn
    simp only [ArtigoCP.mk.injEq]; omega
  · intro h
    cases h
    exact ⟨by intro m p; cases m <;> cases p <;> decide,
      by intro m d q; cases m <;> cases d <;> cases q <;> decide⟩

/-- **Finding.** The only case in which the wording does not expressly reach an activity is the unpaid one with a minor victim. -/
theorem art69B_n2_omite_nao_remuneradas (p : Proibicao69B) (r : Bool) :
    expressamenteAbrangida p r = false ↔ p = .contactoVitimaMenor ∧ r = false := by
  cases p <;> cases r <;> decide

/-! ## CP 74 — exemption from penalty -/

/-- The penalty laid down for a crime: maximum prison and maximum fine, in days. -/
inductive PenaAplicavel
  | soMulta (max : Nat)
  /-- Prison, alone or with a fine as an alternative. -/
  | prisao (max : Nat) (multaAlternativa : Option Nat)
  /-- Prison and fine together. -/
  | prisaoEMulta (maxPrisao maxMulta : Nat)

/-- Source: DL 48/1995 [corpo] art. 74 n.º 1 (vigor 2021-12-24). Crimes within the rule: prison of at most 6 months, or only a fine
of at most 120 days. -/
def crimeLeve74 : PenaAplicavel → Bool
  | .soMulta m => decide (m ≤ 120)
  | .prisao p _ => decide (p ≤ 6 * month)
  | .prisaoEMulta _ _ => false

/-- Source: DL 48/1995 [corpo] art. 74 n.º 1 a), b), c) and n.º 3 (vigor 2021-12-24). Whether the court may declare the person guilty
and impose no penalty: minor unlawfulness and guilt, harm repaired and no reasons of prevention against it, all together. They
are also required when another rule allows the exemption as an option (`outraNormaFacultativa`), whatever the penalty. -/
def podeDispensar (pena : PenaAplicavel) (outraNormaFacultativa ilicitudeECulpaDiminutas danoReparado
    prevencaoOpoeSe : Bool) : Bool :=
  (crimeLeve74 pena || outraNormaFacultativa) && ilicitudeECulpaDiminutas && danoReparado && !prevencaoOpoeSe

/-- Source: DL 48/1995 [corpo] art. 74 n.º 2 (vigor 2021-12-24). Whether the judgment may be adjourned from `hoje` to `novaData`:
repair of the harm is believed to be under way, and the new day, set at once, falls within 1 year. -/
def adiamentoAdmissivel (reparacaoEmVias : Bool) (hoje novaData : Date) : Bool :=
  reparacaoEmVias && decide (hoje < novaData) && decide (novaData ≤ addMonths hoje 12)

/-- Adding prison of up to 6 months to a crime punishable only with a fine above 120 days brings it within the rule: the fine
limit applies only where the fine is the only penalty. -/
theorem art74_limite_da_multa_so_quando_unica (m p : Nat) (hm : 120 < m) (hp : p ≤ 6 * month) :
    crimeLeve74 (.soMulta m) = false ∧ crimeLeve74 (.prisao p (some m)) = true := by
  simp [crimeLeve74, hp]; omega

/-! ## CP 83 to 86 — relatively indeterminate sentence -/

/-- A crime committed before the one being judged. -/
structure CrimeAnterior where
  data : Date
  doloso : Bool
  /-- Effective prison that was or comes to be applied to it, in days (0 if none). -/
  prisaoEfetiva : Nat
  /-- For facts judged abroad, the prison applicable to them under Portuguese law, in days (0 if none). -/
  julgadoNoEstrangeiro : Option Nat
  /-- Days, up to the next crime, spent under a custodial procedural measure, penalty or security measure. -/
  privadoAteAoSeguinte : Nat

/-- Source: DL 48/1995 [corpo] art. 83 n.º 3 (vigor 1998-09-07). Whether a crime is still taken into account given the date of the
next one: not more than `anos` years between the two, leaving out time in custody. `anos` is 5, or 3 under CP 85 n.º 3. -/
def emTempo (anos : Nat) (c : CrimeAnterior) (seguinte : Date) : Bool :=
  decide (seguinte.toDays ≤ (addMonths c.data (12 * anos)).toDays + c.privadoAteAoSeguinte)

/-- Date of the crime after the head of a list in order of time; `presente` is the crime being judged. -/
def dataSeguinte (presente : Date) : List CrimeAnterior → Date
  | [] => presente
  | c :: _ => c.data

/-- Source: DL 48/1995 [corpo] art. 83 n.º 3 (vigor 1998-09-07). Earlier crimes (in order of time) that are taken into account,
comparing each one with the next crime, as the text says. -/
def contados (anos : Nat) (presente : Date) : List CrimeAnterior → List CrimeAnterior
  | [] => []
  | c :: r =>
    if emTempo anos c (dataSeguinte presente r) then c :: contados anos presente r else contados anos presente r

/-- Second reading of CP 83 n.º 3: a gap above the limit also removes every crime before it. -/
def contadosEmCadeia (anos : Nat) (presente : Date) : List CrimeAnterior → List CrimeAnterior
  | [] => []
  | c :: r =>
    let k := contadosEmCadeia anos presente r
    if emTempo anos c (dataSeguinte presente r) && k.length == r.length then c :: k else k

/-- Source: DL 48/1995 [corpo] art. 83 n.ºs 1 and 4 (vigor 1998-09-07). An earlier crime that counts for CP 83: intentional, with
effective prison of more than 2 years and, if judged abroad, prison above 2 years applicable under Portuguese law. -/
def relevante83 (c : CrimeAnterior) : Bool :=
  c.doloso && decide (2 * year < c.prisaoEfetiva) &&
    match c.julgadoNoEstrangeiro with
    | none => true
    | some m => decide (2 * year < m)

/-- Source: DL 48/1995 [corpo] art. 84 n.ºs 1 and 4 (vigor 1998-09-07). An earlier crime that counts for CP 84: intentional, with
effective prison and, if judged abroad, prison applicable under Portuguese law. -/
def relevante84 (c : CrimeAnterior) : Bool :=
  c.doloso && decide (0 < c.prisaoEfetiva) &&
    match c.julgadoNoEstrangeiro with
    | none => true
    | some m => decide (0 < m)

/-- The person and the crime being judged. -/
structure Julgamento where
  nascimento : Date
  dataDoCrime : Date
  doloso : Bool
  /-- Effective prison that would concretely be applied to the crime, in days (0 if none). -/
  penaConcreta : Nat
  /-- The joint assessment shows a marked inclination to crime that persists at the time of conviction. -/
  acentuadaInclinacaoPersistente : Bool
  /-- Prison already served by the person, in days. -/
  prisaoJaCumprida : Nat
  /-- All earlier crimes, in order of time. -/
  anteriores : List CrimeAnterior

/-- Source: DL 48/1995 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The crimes were committed before the person completed 25. -/
def antesDos25 (j : Julgamento) : Bool := decide (j.dataDoCrime < addMonths j.nascimento (25 * 12))

/-- Source: DL 48/1995 [corpo] art. 85 n.º 3 (vigor 1900-01-01). Years after which an earlier crime is disregarded: 5 (CP 83
n.º 3), or 3 for crimes committed before the age of 25. -/
def anosDeRelevancia (j : Julgamento) : Nat := if antesDos25 j then 3 else 5

/-- Source: DL 48/1995 [corpo] art. 85 n.º 1 (vigor 1900-01-01). For crimes committed before the age of 25, CP 83 and 84 apply only
if the person has served at least 1 year of prison. -/
def restricaoJovens (j : Julgamento) : Bool := !antesDos25 j || decide (1 * year ≤ j.prisaoJaCumprida)

/-- Source: DL 48/1995 [corpo] art. 83 n.ºs 1, 3, 4 (vigor 1998-09-07). Conditions of the indeterminate sentence of CP 83: an
intentional crime deserving effective prison of more than 2 years, two or more relevant earlier crimes, and the
inclination; with the restriction of CP 85. -/
def pressupostos83 (j : Julgamento) : Bool :=
  j.doloso && decide (2 * year < j.penaConcreta) && j.acentuadaInclinacaoPersistente && restricaoJovens j &&
    decide (2 ≤ ((contados (anosDeRelevancia j) j.dataDoCrime j.anteriores).filter relevante83).length)

/-- Source: DL 48/1995 [corpo] art. 84 n.ºs 1, 3, 4 (vigor 1998-09-07). Conditions of CP 84: an intentional crime deserving
effective prison, four or more relevant earlier crimes, and the remaining conditions of CP 83 n.º 1. -/
def pressupostos84 (j : Julgamento) : Bool :=
  j.doloso && decide (0 < j.penaConcreta) && j.acentuadaInclinacaoPersistente && restricaoJovens j &&
    decide (4 ≤ ((contados (anosDeRelevancia j) j.dataDoCrime j.anteriores).filter relevante84).length)

/-- The facts tested by CP 86 n.º 1. -/
structure Caso86 where
  alcoolicoOuComTendencia : Bool
  /-- Effective prison that would concretely be applied to the crime, in days (0 if none). -/
  penaConcreta : Nat
  /-- Some earlier crime was given effective prison. -/
  anteriorComPrisaoEfetiva : Bool
  /-- The crimes were committed while drunk, or are related to the alcoholism or to the tendency. -/
  crimesEmEmbriaguezOuRelacionados : Bool

/-- Source: DL 48/1995 [corpo] art. 86 n.º 1 (vigor 1998-09-07). Conditions of the indeterminate sentence for alcoholics and persons
with a tendency to abuse alcohol. One earlier crime is enough, and neither intent nor a time limit is required. -/
def pressupostos86 (c : Caso86) : Bool :=
  c.alcoolicoOuComTendencia && decide (0 < c.penaConcreta) && c.anteriorComPrisaoEfetiva &&
    c.crimesEmEmbriaguezOuRelacionados

/-- The rule under which an indeterminate sentence is imposed. -/
inductive RegimePRI
  | art83 (antesDos25 : Bool)
  | art84 (antesDos25 : Bool)
  | art86 (primeiraCondenacao : Bool)
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 85 n.º 2 (vigor 1900-01-01). Years added to the concrete prison to obtain the maximum: 6 (CP 83)
and 4 (CP 84), lowered to 4 and 2 for crimes before the age of 25; under CP 86, 2 on the first conviction and 4 after. -/
def anosAcrescidos : RegimePRI → Nat
  | .art83 jovem => if jovem then 4 else 6
  | .art84 jovem => if jovem then 2 else 4
  | .art86 primeira => if primeira then 2 else 4

/-- Source: DL 48/1995 [corpo] art. 83 n.º 2 (vigor 1998-09-07). Minimum of the indeterminate sentence, times 3: two thirds of the
concrete prison `c`. CP 84 n.º 2 and 86 n.º 2 say the same. -/
def minimoX3 (c : Nat) : Nat := 2 * c

/-- Source: DL 48/1995 [corpo] art. 83 n.º 2 (vigor 1998-09-07); DL 48/1995 [corpo] art. 84 n.º 2 (vigor 1998-09-07);
DL 48/1995 [corpo] art. 86 n.º 2 (vigor 1998-09-07). Maximum: the concrete prison plus the added years, not above 25 years. -/
def maximoPRI (r : RegimePRI) (c : Nat) : Nat := min (c + anosAcrescidos r * year) prisonMaxAbs

/-- The rule that applies to a habitual offender, in the reading that CP 83 prevails over CP 84 when both sets of conditions are
met. -/
def regimeAplicavel (j : Julgamento) : Option RegimePRI :=
  if pressupostos83 j then some (.art83 (antesDos25 j))
  else if pressupostos84 j then some (.art84 (antesDos25 j))
  else none

/-- For every concrete prison allowed by CP 41 the sentence has minimum ≤ concrete prison ≤ maximum, and the indeterminate part
beyond the concrete prison is empty exactly at 25 years. -/
theorem pri_coerente (r : RegimePRI) (c : Nat) (hc : c ≤ prisonMaxAbs) :
    minimoX3 c ≤ 3 * c ∧ c ≤ maximoPRI r c ∧ (maximoPRI r c = c ↔ c = prisonMaxAbs) := by
  have h : 2 ≤ anosAcrescidos r ∧ anosAcrescidos r ≤ 6 := by
    cases r with
    | art83 b => cases b <;> decide
    | art84 b => cases b <;> decide
    | art86 b => cases b <;> decide
  unfold minimoX3 maximoPRI prisonMaxAbs year at *
  omega

/-- CP 84 also covers every CP 83 case with at least four earlier crimes of the CP 83 kind: the two rules then both apply, with
different maxima, and the code does not say which prevails. -/
theorem art83_art84_sobreposicao (j : Julgamento) (h : pressupostos83 j = true)
    (h4 : 4 ≤ ((contados (anosDeRelevancia j) j.dataDoCrime j.anteriores).filter relevante83).length) :
    pressupostos84 j = true := by
  have himp : ∀ c, relevante83 c = true → relevante84 c = true := by
    intro c hc
    unfold relevante83 at hc; unfold relevante84
    cases hj : c.julgadoNoEstrangeiro <;> simp [hj, year] at hc ⊢ <;> refine ⟨?_, ?_⟩ <;> first | omega | (simp [hc]) | skip
    all_goals (first | exact ⟨hc.1.1, by omega⟩ | omega)
  have hlen : ∀ l : List CrimeAnterior, (l.filter relevante83).length ≤ (l.filter relevante84).length := by
    intro l
    induction l with
    | nil => simp
    | cons a t ih =>
      by_cases h3 : relevante83 a = true
      · simp [h3, himp a h3, ih]
      · by_cases h5 : relevante84 a = true
        · simp [h3, h5]; omega
        · simp [h3, h5, ih]
  have hl := hlen (contados (anosDeRelevancia j) j.dataDoCrime j.anteriores)
  simp [pressupostos83, year] at h
  simp only [pressupostos84, h.1.1.1.1, h.1.1.2, h.1.2, Bool.true_and, Bool.and_true, Bool.and_eq_true,
    decide_eq_true_eq]
  omega

/-- The chain reading never counts more crimes than the literal one. -/
theorem cadeia_le_literal (anos : Nat) (d : Date) (l : List CrimeAnterior) :
    (contadosEmCadeia anos d l).length ≤ (contados anos d l).length := by
  induction l with
  | nil => simp [contadosEmCadeia, contados]
  | cons c r ih =>
    by_cases h : emTempo anos c (dataSeguinte d r) = true
    · by_cases h2 : (contadosEmCadeia anos d r).length = r.length
      · simp [contadosEmCadeia, contados, h, h2]; omega
      · simp [contadosEmCadeia, contados, h, h2]; omega
    · simp [contadosEmCadeia, contados, h, ih]

/-- An intentional crime committed on 1 January of `ano`, given 3 years of effective prison. -/
def crimeExemplo (ano : Nat) : CrimeAnterior := ⟨⟨ano, 1, 1⟩, true, 3 * year, none, 0⟩

/-- A person born in 1970, judged for a crime of 2020, with earlier crimes of 2010, 2012 and 2014. -/
def julgamentoExemplo : Julgamento :=
  ⟨⟨1970, 1, 1⟩, ⟨2020, 1, 1⟩, true, 3 * year, true, 0, [crimeExemplo 2010, crimeExemplo 2012, crimeExemplo 2014]⟩

/-- **Finding.** Crimes of 2010, 2012 and 2014, then a new one in 2020. Literally, only that of 2014 is disregarded (6 years to
the next crime), while those of 2010 and 2012, older, still count and satisfy CP 83. Under the chain reading none counts. -/
theorem art83_lacuna_no_meio :
    (contados 5 ⟨2020, 1, 1⟩ julgamentoExemplo.anteriores).map (·.data.y) = [2010, 2012] ∧
    pressupostos83 julgamentoExemplo = true ∧
    contadosEmCadeia 5 ⟨2020, 1, 1⟩ julgamentoExemplo.anteriores = [] := by
  refine ⟨by decide, by decide, ?_⟩
  apply List.eq_nil_of_length_eq_zero
  decide

/-! ## CP 90 — parole and release on probation in the indeterminate sentence -/

/-- Source: DL 48/1995 [corpo] art. 90 n.º 1 (vigor 2007-09-15). Whether the prison administration sent its reasoned opinion on
parole in time: at least two months before the minimum of the sentence is reached. -/
def parecerTempestivo (envio dataDoMinimo : Date) : Bool := decide (addMonths envio 2 ≤ dataDoMinimo)

/-- Source: DL 48/1995 [corpo] art. 90 n.º 1 (vigor 2007-09-15). Parole after `t` days served of a sentence with concrete prison
`c`: consent (CP 61 n.º 1), favourable prognosis, the minimum reached, and at least 6 months served (CP 61 n.º 3). -/
def liberdadeCondicionalPRI (consente prognosticoFavoravel : Bool) (c t : Nat) : Prop :=
  consente = true ∧ prognosticoFavoravel = true ∧ minimoX3 c ≤ 3 * t ∧ 6 * month ≤ t

/-- Source: DL 48/1995 [corpo] art. 90 n.º 2 (vigor 2007-09-15). Duration of parole granted after `t` days: the time left to the
maximum of the sentence, never above 5 years. -/
def duracaoLCPRI (r : RegimePRI) (c t : Nat) : Nat := min (maximoPRI r c - t) (5 * year)

/-- The stage an indeterminate sentence is in. -/
inductive FasePRI
  /-- The concrete prison has not been served: prison. -/
  | pena
  | liberdadeCondicional
  /-- After the concrete prison: the rules on security internment apply (CP 92 n.º 1, 93 n.ºs 1 and 2, 94, 95). -/
  | regimeDeInternamento
  | finda
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 90 n.ºs 2 and 3 (vigor 2007-09-15). Stage on day `t` from the start of the sentence. `lc` is
the day on which parole was granted, if it was granted by then and not revoked; it runs for the period of n.º 2. Without it,
once the concrete prison is served the sentence goes on under the rules on internment, and ends when the dangerousness has
ceased (CP 92 n.º 1) or the maximum is reached. -/
def fasePRI (r : RegimePRI) (c t : Nat) (lc : Option Nat) (cessouPerigosidade : Bool) : FasePRI :=
  match lc with
  | some t0 => if t < t0 + duracaoLCPRI r c t0 then .liberdadeCondicional else .finda
  | none =>
    if maximoPRI r c ≤ t then .finda
    else if t < c then .pena
    else if cessouPerigosidade then .finda
    else .regimeDeInternamento

/-- Source: DL 48/1995 [corpo] art. 90 n.º 3 (vigor 2007-09-15). Review in the internment stage (CP 93 n.ºs 1 and 2): at any time if
a ground for ending it is invoked, and in any case one year after its start or the last decision keeping it. -/
def revisaoDevida (causaInvocada : Bool) (inicioOuUltimaDecisao hoje : Date) : Bool :=
  causaInvocada || decide (addMonths inicioOuUltimaDecisao 12 ≤ hoje)

/-- Source: DL 48/1995 [corpo] art. 90 n.º 3 (vigor 2007-09-15). Admissible period `p` of release on probation in that stage (CP 94
n.º 2) when `resta` days are left to the maximum: 2 to 5 years, but never above what is left, which prevails. -/
def periodoLiberdadeParaProva (resta p : Nat) : Prop := p ≤ resta ∧ p ≤ 5 * year ∧ (2 * year ≤ p ∨ p = resta)

/-- Source: DL 48/1995 [corpo] art. 90 n.º 3 (vigor 2007-09-15). Revocation of release on probation (CP 95 n.º 1): the conduct shows
that internment is indispensable, or a custodial sentence without the conditions for suspending it. -/
def revogaLiberdadeParaProva (internamentoIndispensavel condenadoEmPenaPrivativa pressupostosDaSuspensao : Bool) : Bool :=
  internamentoIndispensavel || (condenadoEmPenaPrivativa && !pressupostosDaSuspensao)

/-- Under CP 83 without the restriction for the young, parole granted as soon as two thirds are served always lasts exactly 5
years, whatever the concrete prison. -/
theorem lc83_dura_sempre_5_anos (c t : Nat) (hc : c ≤ prisonMaxAbs) (ht : 3 * t = minimoX3 c) :
    duracaoLCPRI (.art83 false) c t = 5 * year := by
  simp only [duracaoLCPRI, maximoPRI, anosAcrescidos, minimoX3, prisonMaxAbs, year] at *
  simp
  omega

/-- For a concrete prison below 9 months (possible under CP 84 and 86), parole is not yet possible when the minimum of the
sentence is reached, because CP 61 n.º 3 requires 6 months served. -/
theorem lc_minimo_abaixo_de_6_meses (c t : Nat) (hc : c < 9 * month) (ht : 3 * t = minimoX3 c) (a b : Bool) :
    ¬ liberdadeCondicionalPRI a b c t := by
  unfold liberdadeCondicionalPRI minimoX3 at *; unfold month at *; omega

/-- With only 2 years added (CP 85 n.º 2 for CP 84, CP 86 on a first conviction), release on probation granted even one day
after the concrete prison is served cannot have the 2-year minimum of CP 94: it lasts exactly the time left. -/
theorem prova_inferior_a_2_anos (r : RegimePRI) (hr : anosAcrescidos r = 2) (c t p : Nat) (ht : c < t)
    (hp : periodoLiberdadeParaProva (maximoPRI r c - t) p) : p < 2 * year ∧ p = maximoPRI r c - t := by
  unfold periodoLiberdadeParaProva maximoPRI at *
  rw [hr] at *
  unfold prisonMaxAbs year at *
  omega

end Law.Acts.DL_48_1995.P001
