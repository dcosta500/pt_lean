import Law.Common
import Law.Prazos.Counting

/-!
# Lei 81/2021 (antidopagem), part 1: definitions, competitions, proof, TUE appeal, bodies, costs, control, notification,
# contraordenações and the disciplinary procedure

## Articles formalized
Decree: 2 (definitions that carry a test: j, k, jj, kk, ll), 6 (licence to hold events), 11 (proof in disciplinary
matters), 13 (TUE decision and appeal), 26 (advisory council), 29 (CAUT), 33 (costs), 36 (LAD), 38 (CDA),
43 (control actions), 45 (analysis and notification), 62 (contraordenações), 72 (procedure), 74 (competence and 120-day
limit), 75 (sanctions by the CDA).

## Triaged (see the triage file)
Art. 24 (president of ADoP: representation and powers), art. 34 (refers to annex i).

## Modelling choices and readings
* Periods in days are nominal: the last day is the trigger plus n (`Date.addDays`). Periods in hours or in "dias úteis"
  are inputs counted by the caller (`hoursSince`, `businessDaysSince`); the module does not decide the calendar.
* Art. 2 kk iii): "menor" is an input (`isMinor`), not derived from the age, because the text does not say what a minor is.
  `protegido_iff` shows that if a minor is somebody under 18 then limbs i) and ii) are redundant.
* Art. 2 ll): the lead-in says "pessoa não inscrita numa federação desportiva"; the two limbs are the conditions for the
  five years before the violation.
* Art. 6 n.º 3: "prémios de valor superior a 100 (euro)" is read as: every prize is at most 10 000 cents; a prize of
  exactly 100 EUR is still within the exemption.
* Art. 11 n.º 8: the 10 days start at the later of the notification and the receipt of the copy of the file.
* Art. 11 n.º 11 and 12: the burden shifts only for the four listed breaches and only if the athlete proves that the
  breach could reasonably have caused the violation. n.º 10 means that a breach of any other standard never invalidates.
  "Previstas no número seguinte" is read as n.º 12.
* Art. 13 n.º 5: the 48 hours are counted from the appeal; n.º 6: two days from the constitution of the commission.
* Art. 26 n.º 3: an extraordinary meeting is reached when a third of the members ask; "um terço" of 17 is read as at
  least 6 members (`3 * requests >= size`).
* Art. 29 n.º 6 and art. 38 n.º 3, art. 36 n.º 5 and 8: mandates are counted in months with `Law.Prazos.addMonths`
  (the day is clamped to the end of a shorter month); renewal is unlimited ("por iguais períodos").
* Art. 33: the UC is a parameter. The 60 % / 40 % split rounds the Secretaria-Geral's share down and gives the
  remainder to ADoP (the statute does not say how to round).
* Art. 36 n.º 2 a): the LAD runs analyses within its capacity; n.º 6 h) lets the director accept requests beyond it.
* Art. 38 n.º 1: "cinco ... licenciados em Direito" and "dois ... em outras áreas" are read as exactly five and exactly
  two (seven in all). The president is one of the five.
* Art. 43 n.º 4 and art. 62 n.º 1 e) use the same 7 dias úteis; `federacao_omissao_iff` shows the offence is the breach
  of the duty.
* Art. 45: the 24 hours of n.º 3 start when the violation is indicated; those of n.º 4 start when n.º 3 notification is
  made ("nas 24 horas seguintes"). `ambas_notificacoes_48h` gives the 48 hours end to end when both are on time.
  Art. 45 n.º 7 b): if the B sample was not requested the A result stands (the athlete waived: n.º 4 b)).
* Art. 62 n.º 2 and 3: one contraordenação per athlete who committed a violation and was disciplinarily punished,
  unless the team proves that the conduct was the athlete's sole responsibility.
* Art. 74 n.º 3: "até ao máximo de 120 dias adicionais" is read as the sum of the extensions (so at most 4 extensions of 30).
* Art. 75 n.º 7: simple majority is more votes for than against. Facts left to judgment are `Bool` inputs.

## Findings
None. See the remarks below.

## Remarks that are not findings
* `bAnalysis_custo_silencio`: art. 45 n.º 7 a) only allocates the cost of the B analysis when it is adverse; if it is not,
  the text is silent (the deposit of n.º 4 b) is "no valor dessa análise").
* `subcomissao_maioria_decide`: with three members and no abstention a simple majority always exists, with abstentions it may not.
* `limite_total_max`: the 120-day period of art. 74 n.º 3 can reach 240 days; the 30 days of art. 75 n.º 4 restart after
  additional evidence, but the overall cap of art. 74 n.º 3 still applies.

## Left out
Art. 2 definitions other than those with a test (they are definitions by reference to the WADA Code or to international
standards); art. 6 n.º 2 (duty of the organiser to inform); art. 11 n.º 7 and 9 and n.º 14 (powers of the CDA, CAS and WADA by
reference to the Code; n.º 14 is only the input `conditions of 3.2.5 met`); art. 13 n.º 2 and 3; art. 26 n.º 1, 4 to 7;
art. 29 n.º 2 and 5; art. 36 n.º 1, 3, 4, 7 and 9; art. 38 n.º 4 to 6 and 8; art. 43 n.º 1, 5; art. 45 n.º 1 (only the
trigger), n.º 2, 5, 8 and 9; art. 62 n.º 4 (attempt and negligence are punishable; no decidable condition);
art. 72 n.º 1, 2, 3, 5, 8; art. 74 n.º 1 and 2 (the cancellation of the registration never blocks the proceedings); art. 75
n.º 1, 3 and 8.
-/

namespace Law.Acts.Lei_81_2021.P001

open Law

/-! ## Article 2: definitions with a test -/

/-- Source: Lei 81/2021 [decreto] art. 2 j) k) (vigor 1900-01-01). A sport is collective when substitution of players during the competition is allowed; individual otherwise. -/
def desportoColetivo (substituicaoPermitida : Bool) : Bool := substituicaoPermitida

/-- Source: Lei 81/2021 [decreto] art. 2 k) (vigor 1900-01-01). A sport is individual when it is not collective. -/
def desportoIndividual (substituicaoPermitida : Bool) : Bool := !desportoColetivo substituicaoPermitida

/-- Facts about an athlete used by the definitions of art. 2. -/
structure Atleta where
  age : Nat
  /-- registered in a national federation -/
  inscritoFederacao : Bool
  /-- competes at international level in the sense of its international federation -/
  nivelInternacional : Bool
  /-- competes in a sport at national or international level -/
  competeNacionalOuInternacional : Bool
  inGrupoAlvo : Bool
  /-- has ever competed in an international event -/
  jaCompetiuEventoInternacional : Bool
  isMinor : Bool
  maiorAcompanhado : Bool
  deriving Repr

/-- Source: Lei 81/2021 [decreto] art. 2 jj) (vigor 1900-01-01). National-level athlete: registered in a national federation, competes nationally or internationally, and is not of international level. -/
def nivelNacional (a : Atleta) : Bool :=
  a.inscritoFederacao && a.competeNacionalOuInternacional && !a.nivelInternacional

/-- Source: Lei 81/2021 [decreto] art. 2 kk) (vigor 1900-01-01). Protected athlete at the time of the violation: under 16; or under 18, not in the target group and never in an international event; or a minor or a maior acompanhado. -/
def protegido (a : Atleta) : Bool :=
  decide (a.age < 16)
  || (decide (a.age < 18) && !a.inGrupoAlvo && !a.jaCompetiuEventoInternacional)
  || a.isMinor || a.maiorAcompanhado

/-- If "menor" means somebody under 18, limbs i) and ii) of kk) add nothing to limb iii). -/
theorem protegido_iff (a : Atleta) (h : a.isMinor = decide (a.age < 18)) :
    protegido a = (a.isMinor || a.maiorAcompanhado) := by
  unfold protegido
  rw [h]
  by_cases h1 : a.age < 18 <;> by_cases h2 : a.age < 16 <;> simp [h1, h2] <;> omega

/-- Facts about the last five years before the violation, for art. 2 ll). -/
structure Recreativo where
  inscritaFederacao : Bool
  participaEmEventosOrganizadosPorFederacao : Bool
  /-- in the five years before: was a national or international level athlete -/
  foiNivelNacionalOuInternacional : Bool
  /-- in the five years before: represented a national team in an international event, open category -/
  representouSelecaoEmEventoInternacional : Bool
  /-- in the five years before: was in a target group or other whereabouts system -/
  estevInGrupoAlvoOuLocalizacao : Bool

/-- Source: Lei 81/2021 [decreto] art. 2 ll) (vigor 1900-01-01). Recreational athlete: not registered in a federation, takes part in federation events, and in the last five years was none of the excluded things. -/
def recreativo (r : Recreativo) : Bool :=
  !r.inscritaFederacao && r.participaEmEventosOrganizadosPorFederacao
  && !r.foiNivelNacionalOuInternacional && !r.representouSelecaoEmEventoInternacional
  && !r.estevInGrupoAlvoOuLocalizacao

/-! ## Article 6: events -/

/-- Source: Lei 81/2021 [decreto] art. 6 n.º 1 n.º 3 (vigor 1900-01-01). The licence for an event may be granted only if the federation regulation requires doping control, unless the event is merely recreational and no prize exceeds 100 EUR (10 000 cents). -/
def licencaPodeSerConcedida (regulamentoExigeControlo fimsMeramenteLudicos : Bool) (premios : List Cents) : Bool :=
  regulamentoExigeControlo || (fimsMeramenteLudicos && premios.all (fun p => decide (p ≤ 10000)))

theorem licenca_ludica_sem_regulamento (premios : List Cents) (h : ∀ p ∈ premios, p ≤ 10000) :
    licencaPodeSerConcedida false true premios = true := by
  simp [licencaPodeSerConcedida]
  intro p hp; exact h p hp

theorem licenca_premio_acima (premios : List Cents) (p : Cents) (hp : p ∈ premios) (h : 10000 < p) :
    licencaPodeSerConcedida false true premios = false := by
  have : decide (p ≤ 10000) = false := by simp; omega
  simp only [licencaPodeSerConcedida, Bool.false_or, Bool.true_and]
  rw [Bool.eq_false_iff]
  intro hall
  have := List.all_eq_true.mp hall p hp
  simp at this
  exact absurd (Int.lt_of_lt_of_le h this) (Int.lt_irrefl _)

/-! ## Article 11: proof -/

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 1 n.º 2 (vigor 1900-01-01). ADoP bears the burden, and the proof suffices if a judgment of preponderant probability can be formed, even if short of beyond reasonable doubt. -/
def violacaoProvada (juizoProbabilidadePreponderante : Bool) : Bool := juizoProbabilidadePreponderante

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 3 (vigor 1900-01-01). When the burden is on the athlete or other person, the standard is probability, except the cases of articles 3.2.2 and 3.2.3 of the WADA Code. -/
def padraoProbabilidadeParaAtleta (excecaoCodigo3_2_2ou3_2_3 : Bool) : Bool := !excecaoCodigo3_2_2ou3_2_3

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 6 n.º 8 (vigor 1900-01-01). The athlete must first notify WADA with grounds to rebut the presumption of n.º 5 b); WADA then has 10 days from the later of the notification and the receipt of the file copy. Returns the last day of that period. -/
def prazoIntervencaoAMA (notificacao recepcaoCopia : Date) : Date :=
  Date.addDays (if notificacao.toDays ≤ recepcaoCopia.toDays then recepcaoCopia else notificacao) 10

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 5 b) n.º 6 (vigor 1900-01-01). The presumption of scientific validity of WADA-approved methods may be rebutted only after WADA has been notified with grounds. -/
def podeIlidirValidadeCientifica (notificouAMA apresentouFundamentos : Bool) : Bool := notificouAMA && apresentouFundamentos

/-- The four breaches of international standards listed in art. 11 n.º 12. -/
inductive Incumprimento
  | testesAmostra          -- a) Testing standard, collection or handling of a sample (adverse analytical finding)
  | passaporte             -- b) Results management or Testing standard (adverse passport finding)
  | notificacaoAmostraB    -- c) Results management, notice of the B sample opening date
  | notificacaoLocalizacao -- d) Results management, notice about a whereabouts failure
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 10 n.º 11 n.º 12 (vigor 1900-01-01). A breach of a standard (other than the Laboratories standard) does not invalidate the evidence, unless it is one of the four of n.º 12, the athlete proves it could reasonably have caused the violation, and ADoP then fails to prove that it did not. -/
def resultadoInvalidado (incumprimento : Option Incumprimento)
    (atletaProvaCausaRazoavel adopProvaQueNaoCausou : Bool) : Bool :=
  incumprimento.isSome && atletaProvaCausaRazoavel && !adopProvaQueNaoCausou

theorem sem_prova_do_atleta_nunca_invalida (i : Option Incumprimento) (p : Bool) :
    resultadoInvalidado i false p = false := by simp [resultadoInvalidado]

theorem outro_incumprimento_nunca_invalida (a b : Bool) :
    resultadoInvalidado none a b = false := by simp [resultadoInvalidado]

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 13 (vigor 1900-01-01). Facts established by a final decision of a competent court or disciplinary body are irrebuttable against the person covered, unless the decision violates natural justice. -/
def factoInilidivel (decisaoIrrecorrivel abrangeAPessoa violaJusticaNatural : Bool) : Bool :=
  decisaoIrrecorrivel && abrangeAPessoa && !violaJusticaNatural

/-- Source: Lei 81/2021 [decreto] art. 11 n.º 14 (vigor 1900-01-01). At a hearing the CDA may draw an unfavourable conclusion if the conditions of article 3.2.5 of the WADA Code are met. -/
def inferenciaDesfavoravelPermitida (condicoes3_2_5 : Bool) : Bool := condicoes3_2_5

/-! ## Article 13: therapeutic use exemption -/

inductive NivelPraticante | nacional | internacional
  deriving DecidableEq, Repr

inductive Decisor | adopViaCAUT | federacaoInternacional
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 13 n.º 1 (vigor 1900-01-01). TUE requests of national athletes are decided by ADoP through the CAUT; those of international athletes by their international federation. -/
def quemDecideAUT : NivelPraticante → Decisor
  | .nacional => .adopViaCAUT
  | .internacional => .federacaoInternacional

inductive Designante | ordemMedicos | caut | praticante
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 13 n.º 5 (vigor 1900-01-01). The appeal commission has exactly three members, one designated by each of the Ordem dos Médicos (who presides), the CAUT and the athlete. -/
def comissaoRecursoValida (membros : List Designante) (preside : Designante) : Bool :=
  membros.length == 3
  && membros.count .ordemMedicos == 1 && membros.count .caut == 1 && membros.count .praticante == 1
  && preside == .ordemMedicos

/-- Source: Lei 81/2021 [decreto] art. 13 n.º 5 (vigor 1900-01-01). The president of ADoP must promote the constitution of the commission within 48 hours of the appeal. -/
def constituicaoComissaoNoPrazo (horasDesdeRecurso : Nat) : Bool := decide (horasDesdeRecurso ≤ 48)

/-- Source: Lei 81/2021 [decreto] art. 13 n.º 6 (vigor 1900-01-01). The commission decides within two days of its constitution; returns the last day. -/
def prazoDecisaoComissao (constituicao : Date) : Date := Date.addDays constituicao 2

/-! ## Article 26: advisory council -/

inductive MembroConsultivo
  | presidenteADoP | diretorExecutivo | ipdj | comiteOlimpico | comiteParalimpico | confederacaoDesporto
  | dgs | infarmed | ordemEnfermeiros | ordemFarmaceuticos | ordemMedicos | sicad | policiaJudiciaria
  | comissaoAtletasOlimpicos | comissaoAtletasParalimpicos | regioesAutonomas | asae
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 26 n.º 2 (vigor 1900-01-01). The members of the advisory council, a) to q); the president of ADoP presides. -/
def membrosConsultivo : List MembroConsultivo :=
  [.presidenteADoP, .diretorExecutivo, .ipdj, .comiteOlimpico, .comiteParalimpico, .confederacaoDesporto,
   .dgs, .infarmed, .ordemEnfermeiros, .ordemFarmaceuticos, .ordemMedicos, .sicad, .policiaJudiciaria,
   .comissaoAtletasOlimpicos, .comissaoAtletasParalimpicos, .regioesAutonomas, .asae]

theorem consultivo_tem_17 : membrosConsultivo.length = 17 := by decide

/-- Source: Lei 81/2021 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Ordinary meetings twice a year; an extraordinary meeting when the president wishes or when a third of the members ask. -/
def reuniaoExtraordinariaObrigatoria (pedidos : Nat) : Bool :=
  decide (membrosConsultivo.length ≤ 3 * pedidos)

/-- Source: Lei 81/2021 [decreto] art. 26 n.º 3 (vigor 1900-01-01). At least two ordinary meetings in the year. -/
def reunioesOrdinariasCumpridas (nNoAno : Nat) : Bool := decide (2 ≤ nNoAno)

theorem um_terco_sao_6 : reuniaoExtraordinariaObrigatoria 5 = false ∧ reuniaoExtraordinariaObrigatoria 6 = true := by decide

/-! ## Article 29: CAUT -/

/-- Source: Lei 81/2021 [decreto] art. 29 n.º 3 n.º 4 (vigor 1900-01-01). The CAUT has five members, all with a degree in Medicine and relevant services, proposed by the executive director and appointed by the sports minister. -/
def cautValida (n : Nat) (todosMedicinaComServicosRelevantes nomeadosPeloMinistro : Bool) : Bool :=
  n == 5 && todosMedicinaComServicosRelevantes && nomeadosPeloMinistro

/-- Source: Lei 81/2021 [decreto] art. 29 n.º 6 (vigor 1900-01-01). The CAUT mandate lasts three years (36 months, renewable). -/
def fimMandatoCAUT (inicio : Date) : Date := Law.Prazos.addMonths inicio 36

/-! ## Article 33: costs -/

inductive Procedimento | contraordenacional | disciplinar
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Maximum costs: 5 UC in contraordenação proceedings, 25 UC in disciplinary ones; `uc` is the value of the UC in cents. -/
def custasMaximas (uc : Cents) : Procedimento → Cents
  | .contraordenacional => 5 * uc
  | .disciplinar => 25 * uc

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 2 n.º 3 (vigor 1900-01-01). The costs fixed are valid when they do not exceed the maximum. -/
def custasValidas (uc : Cents) (p : Procedimento) (valor : Cents) : Bool := decide (0 ≤ valor ∧ valor ≤ custasMaximas uc p)

inductive Entidade | adop | cda | secretariaGeralEducacaoCiencia
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 2 (vigor 1900-01-01). ADoP fixes the costs in contraordenação proceedings, the CDA (hearing ADoP) in disciplinary ones. -/
def quemFixaCustas : Procedimento → Entidade
  | .contraordenacional => .adop
  | .disciplinar => .cda

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 5 (vigor 1900-01-01). ADoP collects costs in contraordenação proceedings; the Secretaria-Geral in disciplinary ones. -/
def quemCobraCustas : Procedimento → Entidade
  | .contraordenacional => .adop
  | .disciplinar => .secretariaGeralEducacaoCiencia

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Disciplinary costs go 60 % to the Secretaria-Geral (rounded down) and 40 % to ADoP (the rest). Returns (Secretaria-Geral, ADoP). -/
def repartirCustasDisciplinares (valor : Int) : Int × Int :=
  let sg := valor * 60 / 100
  (sg, valor - sg)

theorem repartir_soma (v : Int) : (repartirCustasDisciplinares v).1 + (repartirCustasDisciplinares v).2 = v := by
  simp only [repartirCustasDisciplinares]; omega

theorem repartir_adop_quase_menor (v : Int) (h : 0 ≤ v) :
    (repartirCustasDisciplinares v).2 ≤ (repartirCustasDisciplinares v).1 + 1 := by
  simp only [repartirCustasDisciplinares]; omega

/-- Source: Lei 81/2021 [decreto] art. 33 n.º 1 (vigor 1900-01-01). ADoP is exempt from judicial costs in proceedings on anti-doping violations. -/
def adopIsentaCustasJudiciais (objetoViolacaoNormaAntidopagem : Bool) : Bool := objetoViolacaoNormaAntidopagem

/-! ## Article 36: LAD -/

/-- Source: Lei 81/2021 [decreto] art. 36 n.º 5 (vigor 2022-05-21). The director of the laboratory is appointed for five years (60 months, renewable). -/
def fimComissaoDiretorLAD (inicio : Date) : Date := Law.Prazos.addMonths inicio 60

/-- Source: Lei 81/2021 [decreto] art. 36 n.º 8 (vigor 2022-05-21). Specialised technicians are appointed for three years (36 months, renewable). -/
def fimComissaoTecnicoLAD (inicio : Date) : Date := Law.Prazos.addMonths inicio 36

/-- Source: Lei 81/2021 [decreto] art. 36 n.º 2 a) n.º 6 h) (vigor 2022-05-21). The LAD accepts an analysis request within its annual operational capacity, and above it only if the director accepts the request. -/
def ladAceitaPedido (pedidosJaAceites capacidade : Nat) (diretorAceitaExcesso : Bool) : Bool :=
  decide (pedidosJaAceites < capacidade) || diretorAceitaExcesso

/-! ## Article 38: CDA -/

structure MembroCDA where
  licenciadoDireito : Bool
  presidente : Bool
  deriving Repr

/-- Source: Lei 81/2021 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The CDA has seven members: five with a law degree, one of them the president, and two with a degree in other relevant areas. -/
def cdaComposicaoValida (ms : List MembroCDA) : Bool :=
  ms.length == 7
  && (ms.filter (·.licenciadoDireito)).length == 5
  && (ms.filter (·.presidente)).length == 1
  && ms.all (fun m => !m.presidente || m.licenciadoDireito)

/-- Source: Lei 81/2021 [decreto] art. 38 n.º 3 (vigor 1900-01-01). The CDA mandate lasts three years (36 months, renewable). -/
def fimMandatoCDA (inicio : Date) : Date := Law.Prazos.addMonths inicio 36

/-- A subcommission member's role and degree. -/
structure MembroSub where
  coordenador : Bool
  relator : Bool
  licenciadoDireito : Bool
  deriving Repr

/-- Source: Lei 81/2021 [decreto] art. 38 n.º 7 (vigor 1900-01-01). The CDA sits and deliberates in a subcommission of three: a coordinator and a relator with a law degree and a member with a degree in another relevant area. -/
def subcomissaoValida (ms : List MembroSub) : Bool :=
  ms.length == 3
  && (ms.filter (·.coordenador)).length == 1 && (ms.filter (·.relator)).length == 1
  && ms.all (fun m => !(m.coordenador || m.relator) || m.licenciadoDireito)
  && (ms.filter (fun m => !m.coordenador && !m.relator && !m.licenciadoDireito)).length == 1

/-! ## Article 43: control actions -/

/-- Source: Lei 81/2021 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Doping control is carried out on all athletes in ADoP's target group (including high-performance and national team athletes). -/
def controloObrigatorio (inGrupoAlvo : Bool) : Bool := inGrupoAlvo

/-- Source: Lei 81/2021 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Further controls may be made when the ADoP president, the COP or CPP, an agreement or convention, or the promoter of a non-federated event (as fixed by despacho) so requests. -/
def controloAdicionalPermitido (presidenteDetermina pedidoComites pedidoPorAcordoOuConvencao pedidoPromotorNaoFederado : Bool) : Bool :=
  presidenteDetermina || pedidoComites || pedidoPorAcordoOuConvencao || pedidoPromotorNaoFederado

/-- Source: Lei 81/2021 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Federations must inform ADoP within seven business days of changes about target-group athletes. `dias` counts business days since the change. -/
def federacaoInformouNoPrazo (informou : Bool) (diasUteisDesdeAlteracao : Nat) : Bool :=
  informou && decide (diasUteisDesdeAlteracao ≤ 7)

/-! ## Article 45: analysis and notification -/

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 1 (vigor 1900-01-01). ADoP checks ADAMS and WADA for prior violations once the A sample indicates a violation and there is no TUE and no breach of an international standard behind the finding. -/
def verificarAntecedentes (amostraAIndicaViolacao temAUT incumprimentoNormaInternacional : Bool) : Bool :=
  amostraAIndicaViolacao && !temAUT && !incumprimentoNormaInternacional

inductive Destinatario
  | federacaoNacional | federacaoInternacional | ama | autoridadeAntidopagemEstrangeira
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The notified bodies: national and international federation, WADA, and, for a foreigner with a foreign licence or official residence abroad, the foreign anti-doping authority. -/
def destinatariosN3 (estrangeiroComLicencaOuResidenciaNoEstrangeiro : Bool) : List Destinatario :=
  [.federacaoNacional, .federacaoInternacional, .ama]
    ++ (if estrangeiroComLicencaOuResidenciaNoEstrangeiro then [.autoridadeAntidopagemEstrangeira] else [])

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The notification to the bodies is due within 24 hours of the indication of the violation. -/
def notificacaoOrgaosNoPrazo (horasDesdeIndicacao : Nat) : Bool := decide (horasDesdeIndicacao ≤ 24)

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The athlete and the club are notified in the 24 hours following the notification of n.º 3. -/
def notificacaoAtletaNoPrazo (horasDesdeNotificacaoN3 : Nat) : Bool := decide (horasDesdeNotificacaoN3 ≤ 24)

theorem ambas_notificacoes_48h (h1 h2 : Nat) (a : notificacaoOrgaosNoPrazo h1 = true)
    (b : notificacaoAtletaNoPrazo h2 = true) : h1 + h2 ≤ 48 := by
  simp [notificacaoOrgaosNoPrazo, notificacaoAtletaNoPrazo] at a b; omega

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 4 b) (vigor 1900-01-01). The athlete may ask for the B analysis by depositing, before the date set, the amount of that analysis; otherwise the right is waived. -/
def analiseBRequerida (pediu cauçaoPaga : Bool) (antesDaData : Bool) : Bool := pediu && cauçaoPaga && antesDaData

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 6 (vigor 1900-01-01). The federation may be represented at the opening of the B sample, with a translator if needed, with the authorisation of the director of the accredited laboratory. -/
def federacaoPodeAssistirAmostraB (diretorLabAutoriza : Bool) : Bool := diretorLabAutoriza

inductive Pagador | titularDaAmostra
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 7 a) (vigor 1900-01-01). If the B analysis is requested and is adverse, its costs are borne by the holder; the text says nothing when it is not adverse. -/
def custoAnaliseB (requerida adversa : Bool) : Option Pagador :=
  if requerida && adversa then some .titularDaAmostra else none

theorem bAnalysis_custo_silencio : custoAnaliseB true false = none := by decide

/-- Source: Lei 81/2021 [decreto] art. 45 n.º 7 b) (vigor 1900-01-01). When B is requested, sporting and disciplinary consequences follow only if it confirms A; without a request (waiver) the A result stands. -/
def consequenciasDesencadeadas (bRequerida bConfirmaA : Bool) : Bool := !bRequerida || bConfirmaA

/-! ## Article 62: contraordenações -/

/-- Source: Lei 81/2021 [decreto] art. 62 n.º 1 b) (vigor 1900-01-01). Possession offence: in competition of any prohibited substance or method, out of competition of one prohibited out of competition, by the athlete or a connected person, unless a TUE or other acceptable justification is shown. -/
def posseIlicita (emCompeticao proibidoEmCompeticao proibidoForaCompeticao praticanteOuLigado temAUTouJustificacao : Bool) : Bool :=
  praticanteOuLigado && !temAUTouJustificacao
    && (if emCompeticao then proibidoEmCompeticao else proibidoForaCompeticao)

/-- Source: Lei 81/2021 [decreto] art. 62 n.º 1 e) (vigor 1900-01-01). Offence of the federation that does not inform ADoP of target-group changes within seven business days (art. 43 n.º 4). -/
def contraordenacaoFederacaoInformacao (informou : Bool) (diasUteisDesdeAlteracao : Nat) : Bool :=
  !federacaoInformouNoPrazo informou diasUteisDesdeAlteracao

theorem federacao_omissao_iff (i : Bool) (d : Nat) :
    contraordenacaoFederacaoInformacao i d = true ↔ federacaoInformouNoPrazo i d = false := by
  simp [contraordenacaoFederacaoInformacao]

/-- Source: Lei 81/2021 [decreto] art. 62 n.º 1 f) (vigor 1900-01-01). Offence of the federation that does not verify and follow compliance with sanctions or provisional suspensions of its athletes, including those imposed in another sport. -/
def contraordenacaoFederacaoSancoes (verificouEAcompanhou : Bool) : Bool := !verificouEAcompanhou

/-- One athlete of a team, for art. 62 n.º 2 and 3. -/
structure AtletaEquipa where
  violouNormaEPunidoDisciplinarmente : Bool
  equipaProvaResponsabilidadeExclusivaDoAtleta : Bool

/-- Source: Lei 81/2021 [decreto] art. 62 n.º 2 n.º 3 (vigor 1900-01-01). A team, club or SAD in official competitions commits one contraordenação per athlete disciplinarily punished for a violation, unless it proves the athlete's sole responsibility. -/
def contraordenacoesEquipa (disputaCompeticoesOficiais : Bool) (atletas : List AtletaEquipa) : Nat :=
  if disputaCompeticoesOficiais then
    (atletas.filter (fun a => a.violouNormaEPunidoDisciplinarmente && !a.equipaProvaResponsabilidadeExclusivaDoAtleta)).length
  else 0

theorem contraordenacoesEquipa_le (d : Bool) (as : List AtletaEquipa) :
    contraordenacoesEquipa d as ≤ as.length := by
  unfold contraordenacoesEquipa
  split
  · exact List.length_filter_le _ _
  · exact Nat.zero_le _

/-! ## Article 72: procedure -/

/-- Source: Lei 81/2021 [decreto] art. 72 n.º 6 (vigor 1900-01-01). The accusation must state the facts and the circumstances of time, manner and place. -/
def acusacaoValida (factos tempo modo lugar : Bool) : Bool := factos && tempo && modo && lugar

/-- Source: Lei 81/2021 [decreto] art. 72 n.º 7 (vigor 1900-01-01). After the accusation is served, the agent has 10 business days for a written defence and evidence request. -/
def defesaTempestiva (diasUteisDesdeNotificacao : Nat) : Bool := decide (diasUteisDesdeNotificacao ≤ 10)

/-- Source: Lei 81/2021 [decreto] art. 72 n.º 4 n.º 9 (vigor 1900-01-01). The investigator drafts the final report, and ADoP sends it to the CDA, only after the defence phase has ended. -/
def podeRemeterRelatorioFinal (faseDefesaTerminada : Bool) : Bool := faseDefesaTerminada

/-! ## Article 74: the 120-day limit -/

/-- Source: Lei 81/2021 [decreto] art. 74 n.º 3 (vigor 1900-01-01). At most 120 days between communicating the violation and imposing the sanction; in specially complex cases extensions of 30 days, up to 120 additional days (at most 4 extensions); returns the limit in days. -/
def limiteDiasSancao (prorrogacoes : Nat) (casoComplexo : Bool) : Option Nat :=
  if prorrogacoes = 0 then some 120
  else if casoComplexo && prorrogacoes * 30 ≤ 120 then some (120 + 30 * prorrogacoes)
  else none

/-- Source: Lei 81/2021 [decreto] art. 74 n.º 3 (vigor 1900-01-01). The sanction is timely if imposed within the limit for the extensions granted. -/
def sancaoTempestiva (comunicacao sancao : Date) (prorrogacoes : Nat) (casoComplexo : Bool) : Bool :=
  match limiteDiasSancao prorrogacoes casoComplexo with
  | some l => decide (comunicacao.toDays ≤ sancao.toDays ∧ sancao.toDays ≤ comunicacao.toDays + l)
  | none => false

theorem limite_total_max (p : Nat) (c : Bool) (l : Nat) (h : limiteDiasSancao p c = some l) : l ≤ 240 := by
  unfold limiteDiasSancao at h
  split at h
  · cases h; omega
  · split at h
    · rename_i h2; simp at h2; cases h; omega
    · cases h

theorem limite_240_atingivel : limiteDiasSancao 4 true = some 240 := by decide

theorem sem_complexidade_sem_prorrogacao (p : Nat) (hp : p ≠ 0) : limiteDiasSancao p false = none := by
  simp [limiteDiasSancao, hp]

/-! ## Article 75: sanctions by the CDA -/

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 2 (vigor 1900-01-01). The CDA president constitutes the subcommission within 48 hours of receiving the file. -/
def subcomissaoConstituidaNoPrazo (horasDesdeRecebimento : Nat) : Bool := decide (horasDesdeRecebimento ≤ 48)

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 4 (vigor 1900-01-01). The subcommission has 30 days from receipt of the file, or from the result of additional evidence if it was requested, to deliberate and notify; returns the last day. -/
def prazoDeliberacao (recepcaoProcesso : Date) (resultadoDiligencias : Option Date) : Date :=
  Date.addDays (resultadoDiligencias.getD recepcaoProcesso) 30

inductive DestinatarioDeliberacao
  | adop | praticanteOuOutraPessoa | mandatario | federacaoNacional | ama | federacaoInternacional
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 4 (vigor 1900-01-01). The deliberation is notified to ADoP, the athlete or other person, counsel, the national federation, WADA and the international federation. -/
def destinatariosDeliberacao : List DestinatarioDeliberacao :=
  [.adop, .praticanteOuOutraPessoa, .mandatario, .federacaoNacional, .ama, .federacaoInternacional]

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 5 n.º 6 (vigor 1900-01-01). The hearing is public if requested by the athlete, other person or ADoP and the athlete or other person consents in writing; the coordinator may bar the public with reasons (morals, public order, national security, minors, privacy). -/
def audienciaPublica (requerida consentimentoEscrito exclusaoDecidida exclusaoFundamentada : Bool) : Bool :=
  requerida && consentimentoEscrito && !(exclusaoDecidida && exclusaoFundamentada)

theorem audiencia_sem_consentimento_nunca_publica (r e f : Bool) : audienciaPublica r false e f = false := by
  simp [audienciaPublica]

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 7 (vigor 1900-01-01). The subcommission decides by simple majority: more votes for than against. -/
def maioriaSimples (favor contra : Nat) : Bool := decide (contra < favor)

theorem subcomissao_maioria_decide (f c : Nat) (h : f + c = 3) :
    maioriaSimples f c = true ∨ maioriaSimples c f = true := by
  simp [maioriaSimples]; omega

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 9 (vigor 1900-01-01). A deliberation on violating a suspension or provisional suspension must state why the maximum sanction was not applied, when it was not. -/
def fundamentacaoSuspensaoCompleta (violacaoDeSuspensao sancaoMaximaAplicada indicouFundamentosNaoMaxima : Bool) : Bool :=
  !violacaoDeSuspensao || sancaoMaximaAplicada || indicouFundamentosNaoMaxima

inductive Lingua | portugues | ingles | frances | outra
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [decreto] art. 75 n.º 10 (vigor 1900-01-01). The summary sent to WADA and the international federation with a copy of the deliberation must be in English or French. -/
def resumoLinguaValida : Lingua → Bool
  | .ingles | .frances => true
  | _ => false

end Law.Acts.Lei_81_2021.P001
