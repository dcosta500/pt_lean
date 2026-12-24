import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Majorias.Votes

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): cross-border division and transformation, dissolution, liquidation

## Articles formalized
Cross-border merger: 117-J. Cross-border division: 129-A (scope and forms), 129-D (report of the management), 129-E (expert
examination), 129-G (members), 129-H (creditors), 129-I (prior certificate). Transformation: 132 (report and balance
sheet), 137 (withdrawal). Cross-border transformation: 140-D (draft), 140-E (report), 140-F (expert), 140-G (registration and
meeting), 140-I (members), 140-J (creditors), 140-K (certificate and registration). Dissolution: 141, 142, 143. Liquidation:
146, 149, 150, 157, 161 (return to activity).

## Modelling choices and readings
* Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`, Código Civil 279 c)); the day of the event is
  not counted.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in the
  period to bring an action (140-J n.º 4).
* 129-G n.º 1 and 6, 129-H n.º 1, 140-I n.º 5 and 140-J n.º 1: the request is an act in court, so
  the judicial holidays count as Sundays and the end passes them (Código Civil, art. 279 e), second
  part; `ateFimEmJuizo`). A Saturday does not move it.
* "Oito" and "quinze" days, where the Code has them, are one and two weeks for the Código Civil,
  art. 279 d). No period of this module has that length.
* 129-I and 140-K: the periods of the commercial registry, and those to ask it for an act, are
  continuous, and an end on a Saturday passes too (Código do Registo Predial, art. 155 n.º 2 and 3,
  through the Código do Registo Comercial, art. 115; `fimNoRegisto`).
* 140-I n.º 5 sends to arts. 1068 and 1069 of the Código de Processo Civil. It is read as a
  reference to those two articles only. The other reading makes it a period of that Code (art. 138):
  the six months would not stop in the judicial holidays, and the end would pass a Saturday too.
* 129-H n.º 1 and 140-J n.º 1: a request made before the publication is accepted, because the text
  does not exclude it. The other reading takes "a contar da publicação" as the start of the right.
* Any other right "no prazo de ... a contar de" an event is open from the day of the event to the
  last day, both included.
* "Com a antecedência mínima de" / "pelo menos ... antes": the period is counted back from the
  meeting. In months (`Law.Prazos.mesesAntes`) the last day is the corresponding one, or the end of
  that month. "Decorrido, pelo menos, um mês" (140-G n.º 2): the meeting is after the last day of
  the month. "Seis semanas" = 42 days.
* An extension by the registry, of up to three months, makes the same period longer: the months are
  added in one count from the receipt (129-I n.º 6, 140-K n.º 8).
* 129-A n.ºs 3 and 4: one participant of another type, or one excluded, puts the whole operation outside the section.
* 129-A n.º 2 c): no cash payment is foreseen in a division by separation, so it must be zero.
* 129-D n.º 7, 129-E n.º 7, 140-E n.º 4, 140-F n.º 5: lists of `Bool`, one entry for each person whose waiver is needed.
  An empty list is no waiver.
* 129-I n.ºs 4 and 5, 140-K n.ºs 6 and 7: an abusive, fraudulent or criminal purpose prevents the certificate even if all the
  formalities were fulfilled.
* 132 n.º 1: the consolidated text prints two versions of alínea a). The first is the one given by art. 2 of DL 76-A/2006, which
  replaced alínea a); the second is the older wording. `balancoAdmissivel132` follows the first;
  `alineas_a_132_divergem` shows where the two differ. This is an error of the consolidated text, not of the law.
* 140-E n.º 6 exempts a company with no workers other than the members of the management; 129-D n.º 8 compares numbers
  (`isencao140E_implica_129D`, `isencao129D_mais_larga`).
* 140-I n.º 5: "o sócio" is the member who used the right of n.º 1, the only one who receives the compensation.
* 142 n.º 1: "com fundamento em facto previsto na lei ou no contrato e quando" is read as a list of alternative grounds.
* 150 n.º 2: the extension is added to the period that applies under n.º 1 (two years, or the shorter one agreed); one longer than
  a year is not valid and adds nothing.
* 157 n.º 4: the text does not say when the five years start; the start is an input.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `letra129H_nao_protege_credor` (depends on the reading): 129-H n.º 3, under the heading "Proteção
  dos credores", makes the other companies "solidariamente responsáveis perante a sociedade à qual é
  atribuído o elemento passivo". Read literally, the creditor has no claim against another
  beneficiary under n.º 3: the claim belongs to the company that owes the debt. Read with the
  heading (`Leitura129H.protecaoDosCredores`), the creditor has it. Art. 122 n.ºs 1 and 2 (joint
  liability for debts, applicable subsidiarily through 129-B n.º 1) may also give it.
* `letra140K_impede_entrada`: 140-K n.º 11 asks, for a transformation into Portugal, for the "certificado referido na alínea a)" of
  n.º 2, which is the one issued in Portugal as State of departure. Depends on reading the cross-reference as to the certificate issued by
  the Portuguese registry; read as to the kind of certificate (the prior certificate of the State of departure, 140-C n.º 2), as 117-G
  n.º 11 does for mergers, the request can succeed. A drafting imprecision, not a proven impossibility.
* `remissao149_sem_destino`: 149 n.º 3 refers to articles 1500 and 1501 of the Código de Processo Civil; the Code in force (Lei 41/2013)
  ends at 1139. The same procedure (investidura em cargos sociais) is now in its articles 1070 and 1071. Out-of-date cross-reference;
  Lei 41/2013 art. 2 maps only the forms of declarative process, not article numbers.

Not claimed: the cross-reference of 129-J n.º 1 a) ii) and b) ii) (outside this batch) to "n.º 1 do artigo 129.º-G". It is not shown to be
empty: n.º 1 itself speaks of the "aquisição das suas participações sociais".

## Left out
The calculation of the price (105 n.º 2, Código Civil 1021); rules with no condition to evaluate: requests by e-mail (129-G n.º 3,
140-I n.º 2), access through the interconnection of registers (140-G n.º 6), automatic publication of the notice (140-G n.º 4), the
auditor's right to information (140-F n.º 4), exclusive jurisdiction of the Portuguese courts (140-I n.º 6), the rules kept for public
creditors (140-J n.º 5), other rights of information (129-D n.º 10, 140-E n.º 10), the continued legal personality and the rules
that apply during liquidation (146 n.ºs 2 and 5), and consultation of other authorities (140-K n.º 5, second part).
-/

namespace Law.Acts.DL_262_1986.P003

open Law Law.Prazos

/-! ## Helpers -/

/-- `x` is inside the period of `n` months that starts with the event of day `d`. -/
def noPrazoMeses (d : Date) (n : Nat) (x : Date) : Bool := decide (d ≤ x) && decide (x ≤ addMonths d n)

/-- As `noPrazoMeses`, for an act: the end passes from a Sunday or holiday to the next working
day. -/
def atoEmMeses (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (addMonths d n))

/-- Length in months of a control by the registry: three, plus an extension of up to three. Source:
DL 262/1986 [anexo] art. 129-I n.ºs 2, 6 and art. 140-K n.ºs 5, 8 (vigor 1900-01-01). -/
def mesesDeControlo (informacoesOuInvestigacao : Bool) (mesesDeProrrogacao : Nat) : Nat :=
  if informacoesOuInvestigacao then 3 + min mesesDeProrrogacao 3 else 3

/-- `x` is not later than the end `fim` of a period for a request to the court. The end passes
from a Sunday, a holiday or a day of the judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def ateFimEmJuizo (fim x : Date) : Bool :=
  decide (x.toDays ≤ ccEndJuizo calendario fim.toDays 0)

/-- Last day of a period of `n` months for an act of the commercial registry or before it, passed to
the next working day. Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), through DL
403/1986 [anexo] art. 115 (vigor 1990-01-01). -/
def fimNoRegisto (d : Date) (n : Nat) : Date :=
  Date.ofDays (roll calendario.opn (addMonths d n).toDays)

/-- Every item of `l` that is required is present. -/
def completo {α : Type} (l : List α) (exigido presente : α → Bool) : Bool := l.all fun e => !exigido e || presente e

/-- All the persons concerned agree (one entry for each, and at least one). -/
def todos (l : List Bool) : Bool := !l.isEmpty && l.all id

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- A longer period in months never ends earlier. -/
theorem addMonths_mono (t : Date) {j k : Nat} (h : j ≤ k) : addMonths t j ≤ addMonths t k := by
  rw [le_iff]
  rcases Nat.lt_or_ge j k with hlt | hge
  · have h1 := daysInMonth_le (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)
    simp only [addMonths, Date.key]
    omega
  · have : j = k := by omega
    subst this; exact Nat.le_refl _

/-! ## CSC 117-J — cross-border merger by a company that holds 90 % -/

/-- Holding of the absorbing company in one absorbed company, in nominal value (cents). -/
structure Participacao117J where
  detido : Nat
  capital : Nat

/-- Source: DL 262/1986 [anexo] art. 117-J (vigor 2009-06-11). Cases covered: cross-border merger by acquisition in which the
absorbing company holds at least 90 % of the capital of each absorbed company. -/
def abrangida117J (fusaoTransfronteirica : Bool) (ps : List Participacao117J) : Bool :=
  fusaoTransfronteirica && !ps.isEmpty && ps.all fun p => decide (90 * p.capital ≤ 100 * p.detido)

/-- Source: DL 262/1986 [anexo] art. 117-J (vigor 2009-06-11). In those cases the expert reports and the documents needed for the
supervision are always required, whether or not the law of the absorbing company with seat in another State waives them
(`dispensaNoutroEstado`). `none`: outside the article. -/
def relatoriosEDocumentosExigidos117J (fusaoTransfronteirica : Bool) (ps : List Participacao117J)
    (_dispensaNoutroEstado : Bool) : Option Bool :=
  if abrangida117J fusaoTransfronteirica ps then some true else none

/-- CSC 117-I n.ºs 1 and 2 (auxiliary): no expert reports of the absorbed company if the absorbing company is the only holder and
issues no new shares. -/
def semPeritos117I (p : Participacao117J) (novasParticipacoes : Bool) : Bool :=
  decide (p.detido = p.capital) && !novasParticipacoes

/-- A holding of 100 % is also "pelo menos 90 %", so the words of 117-I and of 117-J both cover it. For the expert reports of the absorbed
company 117-I n.º 2 says the rules on them do not apply, while 117-J says they are "sempre exigidos". The text of 117-J overrides only waivers
under the law of a company with seat in another State, so the two may be reconciled; this module does not decide whether 117-J also
overrides the Portuguese waiver of 117-I. -/
theorem sobreposicao_117I_117J (c : Nat) (d : Bool) :
    semPeritos117I ⟨c, c⟩ false = true ∧ relatoriosEDocumentosExigidos117J true [⟨c, c⟩] d = some true := by
  have h : 90 * c ≤ 100 * c := by omega
  simp [semPeritos117I, relatoriosEDocumentosExigidos117J, abrangida117J, h]

/-! ## CSC 129-A — cross-border division: scope and forms -/

/-- A company that takes part in the division. -/
structure Sociedade129A where
  sedeEmPortugal : Bool
  constituidaSegundoLeiDeEstadoMembro : Bool
  /-- Registered office, central administration or principal place of business in the European Union. -/
  sedeEstatutariaNaUE : Bool
  administracaoCentralNaUE : Bool
  estabelecimentoPrincipalNaUE : Bool
  /-- Of one of the types of annex II of Directive (EU) 2017/1132. -/
  tipoDoAnexoII : Bool
  /-- Investment fund in securities in the form of a company. -/
  organismoDeInvestimentoColectivo : Bool
  emLiquidacao : Bool
  iniciouDistribuicaoDeActivos : Bool
  /-- Subject to resolution instruments, powers and mechanisms. -/
  objectoDeResolucao : Bool

/-- Two different members of the list, one with `p` and the other with `q`. -/
def existePar {α : Type} (p q : α → Bool) : List α → Bool
  | [] => false
  | x :: xs => (p x && xs.any q) || (q x && xs.any p) || existePar p q xs

/-- Source: DL 262/1986 [anexo] art. 129-A n.º 1 (vigor 1900-01-01). The second company: formed under the law of a Member State,
with registered office, central administration or principal place of business in the Union. -/
def ligadaAUniao129A (s : Sociedade129A) : Bool :=
  s.constituidaSegundoLeiDeEstadoMembro &&
    (s.sedeEstatutariaNaUE || s.administracaoCentralNaUE || s.estabelecimentoPrincipalNaUE)

/-- Source: DL 262/1986 [anexo] art. 129-A n.º 4 (vigor 1900-01-01). Excluded: investment funds; companies in liquidation that have
started to distribute assets; companies under resolution. -/
def excluida129A (s : Sociedade129A) : Bool :=
  s.organismoDeInvestimentoColectivo || (s.emLiquidacao && s.iniciouDistribuicaoDeActivos) || s.objectoDeResolucao

/-- Source: DL 262/1986 [anexo] art. 129-A n.ºs 1, 3, 4 (vigor 1900-01-01). Whether the section applies: one participant with seat in
Portugal and another one linked to the Union, all of the listed types, none excluded. -/
def regimeAplicavel129A (ss : List Sociedade129A) : Bool :=
  existePar (·.sedeEmPortugal) ligadaAUniao129A ss && ss.all (fun s => s.tipoDoAnexoII && !excluida129A s)

/-- The three forms of n.º 2. -/
inductive Modalidade129A | parcial | total | separacao
  deriving DecidableEq

structure Operacao129A where
  modalidade : Modalidade129A
  transfereTodoOPatrimonio : Bool
  beneficiarias : Nat
  /-- The shares go to the members of the divided company; `false`: to the divided company itself. -/
  atribuidasAosSocios : Bool
  /-- All the shares given are in the beneficiary companies. -/
  soParticipacoesDasBeneficiarias : Bool
  dissolvidaSemLiquidacao : Bool
  /-- Cash paid to the members, in cents. -/
  dinheiro : Nat
  /-- Nominal value of the shares given; `none` if they have none. -/
  valorNominal : Option Nat
  valorContabilistico : Nat

/-- Source: DL 262/1986 [anexo] art. 129-A n.º 2 a), b) (vigor 1900-01-01). Limit of the cash payment: 10 % of the nominal value or, if
there is none, of the book value of the shares. -/
def dinheiroNoLimite129A (o : Operacao129A) : Bool :=
  decide (100 * o.dinheiro ≤ 10 * o.valorNominal.getD o.valorContabilistico)

/-- Source: DL 262/1986 [anexo] art. 129-A n.º 2 (vigor 1900-01-01). Whether the operation fits the form chosen: a) partial, with
shares in any of the companies involved; b) total, with dissolution without liquidation and at least two beneficiaries; c) by
separation, with the shares given to the divided company. -/
def permitida129A (o : Operacao129A) : Bool :=
  match o.modalidade with
  | .parcial => !o.transfereTodoOPatrimonio && !o.dissolvidaSemLiquidacao &&
      decide (1 ≤ o.beneficiarias) && o.atribuidasAosSocios && dinheiroNoLimite129A o
  | .total => o.transfereTodoOPatrimonio && decide (2 ≤ o.beneficiarias) && o.atribuidasAosSocios &&
      o.soParticipacoesDasBeneficiarias && o.dissolvidaSemLiquidacao && dinheiroNoLimite129A o
  | .separacao => !o.transfereTodoOPatrimonio && !o.dissolvidaSemLiquidacao &&
      decide (1 ≤ o.beneficiarias) && !o.atribuidasAosSocios &&
      o.soParticipacoesDasBeneficiarias && decide (o.dinheiro = 0)

/-- N.º 1 says "um Estado-Membro", not "outro Estado-Membro": two Portuguese companies satisfy its conditions, and only the word
"transfronteiriça" keeps a domestic division out. -/
theorem duas_sociedades_portuguesas (s t : Sociedade129A) (h1 : s.sedeEmPortugal = true)
    (h2 : t.constituidaSegundoLeiDeEstadoMembro = true) (h3 : t.sedeEstatutariaNaUE = true) :
    existePar (·.sedeEmPortugal) ligadaAUniao129A [s, t] = true := by
  simp [existePar, ligadaAUniao129A, h1, h2, h3]

/-! ## CSC 129-D — report of the management on the division -/

/-- Content of the section for the members (n.º 3). -/
inductive PontoSocios129D
  /-- a) -/ | contrapartidaEMetodo
  /-- b) -/ | relacaoDeTroca
  /-- b), second part -/ | metodosDaRelacaoDeTroca
  /-- c) -/ | implicacoesParaOsSocios
  /-- d) -/ | direitosDosSocios

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 3 (vigor 1900-01-01). The section for the members has all its points; the method used for
the exchange ratio only "se for caso disso" (`haMetodo`). -/
def seccaoSociosCompleta129D (haMetodo : Bool) (presente : PontoSocios129D → Bool) : Bool :=
  completo [.contrapartidaEMetodo, .relacaoDeTroca, .metodosDaRelacaoDeTroca, .implicacoesParaOsSocios, .direitosDosSocios]
    (fun | .metodosDaRelacaoDeTroca => haMetodo | _ => true) presente

/-- Content of the section for the workers (129-D n.º 4; the same in 140-E n.º 5). -/
inductive PontoTrabalhadores
  /-- a) -/ | implicacoesParaAsRelacoesDeTrabalho
  /-- a), second part -/ | medidasDeSalvaguarda
  /-- b) -/ | alteracoesDasCondicoesOuDosLocais
  /-- c) -/ | efeitosNasFiliais

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 4 (vigor 1900-01-01). The section for the workers has all its points; protective
measures, important changes and effects on subsidiaries when they exist. -/
def seccaoTrabalhadoresCompleta129D (haMedidas haAlteracoes haFiliais : Bool) (presente : PontoTrabalhadores → Bool) : Bool :=
  completo [.implicacoesParaAsRelacoesDeTrabalho, .medidasDeSalvaguarda, .alteracoesDasCondicoesOuDosLocais, .efeitosNasFiliais]
    (fun | .medidasDeSalvaguarda => haMedidas | .alteracoesDasCondicoesOuDosLocais => haAlteracoes
         | .efeitosNasFiliais => haFiliais | _ => true) presente

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 7 (vigor 1900-01-01). The section for the members is required unless all the members and
all the holders of other voting securities of the divided company waive it. -/
def seccaoSociosExigida129D (dispensas : List Bool) : Bool := !todos dispensas

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 8 (vigor 1900-01-01). The section for the workers is required if the company, with its
subsidiaries, has more workers than members of its management body. -/
def seccaoTrabalhadoresExigida129D (trabalhadoresComFiliais membrosDaAdministracao : Nat) : Bool :=
  decide (membrosDaAdministracao < trabalhadoresComFiliais)

/-- Source: DL 262/1986 [anexo] art. 129-D n.ºs 1, 2, 9 (vigor 1900-01-01). The report (one or two documents) is required unless both
sections are waived. -/
def relatorioExigido129D (dispensas : List Bool) (trabalhadoresComFiliais membrosDaAdministracao : Nat) : Bool :=
  seccaoSociosExigida129D dispensas || seccaoTrabalhadoresExigida129D trabalhadoresComFiliais membrosDaAdministracao

inductive Destinatario | socios | representantesDosTrabalhadores | trabalhadores
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 5 (vigor 1900-01-01). Who receives the report and the draft: the members and the
representatives of the workers or, if there are none, the workers. -/
def destinatarios129D (haRepresentantes : Bool) : List Destinatario :=
  [.socios, if haRepresentantes then .representantesDosTrabalhadores else .trabalhadores]

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 5 (vigor 1900-01-01). Report and draft are made available by electronic means at least six
weeks before the meeting that approves the draft. -/
def disponibilizacaoTempestiva129D (porViaElectronica : Bool) (disponibilizacao assembleia : Date) : Bool :=
  porViaElectronica && decide (disponibilizacao.addDays 42 ≤ assembleia)

/-- Source: DL 262/1986 [anexo] art. 129-D n.º 6 (vigor 1900-01-01). The members are told of an opinion of the workers, and it is
attached to the report, if it arrives by the day of the meeting. -/
def informarEAnexarParecer129D (recepcaoDoParecer : Option Date) (assembleia : Date) : Bool :=
  recepcaoDoParecer.any fun d => decide (d ≤ assembleia)

/-! ## CSC 129-E — expert examination of the division -/

/-- Source: DL 262/1986 [anexo] art. 129-E n.ºs 2, 7, 8 (vigor 1900-01-01). The examination is required unless all the members of the
divided company wish otherwise; never in a division by separation. -/
def exameExigido129E (m : Modalidade129A) (dispensasDosSociosDaCindida : List Bool) : Bool :=
  decide (m ≠ .separacao) && !todos dispensasDosSociosDaCindida

/-- Source: DL 262/1986 [anexo] art. 129-E n.ºs 1, 8 (vigor 1900-01-01). Paragraphs of art. 99 that apply to the participants with seat
in Portugal: 1, 4, 5 and 6, except in a division by separation. -/
def numeroDo99Aplicavel129E (m : Modalidade129A) (sedeEmPortugal : Bool) (numero : Nat) : Bool :=
  decide (m ≠ .separacao) && sedeEmPortugal && [1, 4, 5, 6].contains numero

/-- Source: DL 262/1986 [anexo] art. 129-E n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The management arranges the examination at least one month
before the meeting of the divided company, by an auditor or audit firm independent of all the
companies involved. -/
def exameRegular129E (revisorOuSociedadeDeRevisores independenteDeTodas : Bool) (promocao assembleia : Date) : Bool :=
  revisorOuSociedadeDeRevisores && independenteDeTodas &&
  decide (promocao ≤ mesesAntes assembleia 1)

/-- Arranged on 31 January for a meeting on 28 February: the last day was 28 January. -/
example : exameRegular129E true true ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Content of the report (n.ºs 3 and 4). -/
inductive PontoRelatorio129E
  /-- n.º 3: reasoned opinion on the exchange ratio and the price -/ | parecerFundamentado
  /-- n.º 3: market price before the announcement, or value of the companies without the effect of the division -/ | valorDeReferencia
  /-- a) -/ | metodosDaRelacaoDeTroca
  /-- b) -/ | metodosDaContrapartida
  /-- c) -/ | justificacaoValoresEImportanciaRelativa
  /-- c), last part -/ | justificacaoDeMetodosDiferentes
  /-- d) -/ | dificuldadesEspeciais

/-- Source: DL 262/1986 [anexo] art. 129-E n.ºs 3, 4 (vigor 1900-01-01). Minimum content of the report; the last two points only when
different methods were used, or special difficulties were found. -/
def relatorioCompleto129E (metodosDiferentes haDificuldades : Bool) (presente : PontoRelatorio129E → Bool) : Bool :=
  completo [.parecerFundamentado, .valorDeReferencia, .metodosDaRelacaoDeTroca, .metodosDaContrapartida,
      .justificacaoValoresEImportanciaRelativa, .justificacaoDeMetodosDiferentes, .dificuldadesEspeciais]
    (fun | .justificacaoDeMetodosDiferentes => metodosDiferentes | .dificuldadesEspeciais => haDificuldades | _ => true) presente

/-- How the single auditor is appointed. -/
inductive Designacao129E
  | exameUnicoNaoPermitido
  /-- By the Ordem dos Revisores Oficiais de Contas, at the joint request of the companies. -/
  | ordemDosRevisores
  | escolhaDasSociedades
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 129-E n.ºs 5, 6 (vigor 1900-01-01). One examination and one report for all the companies need the
wish of every participant; if the choice is a Portuguese auditor or audit firm, the Ordem makes the appointment. -/
def designacaoDoRevisorUnico129E (vontadeDasSociedades : List Bool) (revisorPortugues : Bool) : Designacao129E :=
  if !todos vontadeDasSociedades then .exameUnicoNaoPermitido
  else if revisorPortugues then .ordemDosRevisores
  else .escolhaDasSociedades

/-! ## CSC 129-G — protection of the members -/

/-- A member of a company that takes part in the division. -/
structure Socio129G where
  sociedadeComSedeEmPortugal : Bool
  votouContra : Bool
  /-- Because of the division he received shares of a beneficiary ruled by the law of another Member State. -/
  recebeuParticipacoesDeLeiEstrangeira : Bool
  consideraContrapartidaInadequada : Bool

/-- Source: DL 262/1986 [anexo] art. 129-G n.ºs 1, 7 (vigor 1900-01-01). Any member, however he voted, may ask the court for an adequate
price within six months from the resolution; not in a division by separation. -/
def fixacaoJudicial129G (m : Modalidade129A) (s : Socio129G) (deliberacao pedido : Date) : Bool :=
  decide (m ≠ .separacao) && s.sociedadeComSedeEmPortugal && s.consideraContrapartidaInadequada &&
    decide (deliberacao ≤ pedido) && ateFimEmJuizo (addMonths deliberacao 6) pedido

/-- Resolution of 26 January 2026: 26 July is in the judicial holidays, which end on 31 August. -/
example : [1, 2].map (fun d => fixacaoJudicial129G .total ⟨true, false, false, true⟩
    ⟨2026, 1, 26⟩ ⟨2026, 9, d⟩) = [true, false] := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 129-G n.ºs 2, 4, 7 (vigor 1900-01-01). Right to have the shares acquired for an adequate price: vote
against, shares now ruled by the law of another Member State, request within one month from the resolution. It adds to the cases of
withdrawal in the law or in the contract. Art. 105 applies. -/
def aquisicaoDaParticipacao129G (m : Modalidade129A) (s : Socio129G) (deliberacao pedido : Date) : Bool :=
  decide (m ≠ .separacao) && s.sociedadeComSedeEmPortugal && s.votouContra && s.recebeuParticipacoesDeLeiEstrangeira &&
    atoEmMeses deliberacao 1 pedido

/-- Source: DL 262/1986 [anexo] art. 129-G n.ºs 5, 7 (vigor 1900-01-01). Last day for the resulting company to pay the price stated in the
draft: two months from the registration of the division. -/
def termoDoPagamento129G (m : Modalidade129A) (inscricao : Date) : Option Date :=
  if m = .separacao then none else some (passaFim (addMonths inscricao 2))

/-- Source: DL 262/1986 [anexo] art. 129-G n.ºs 6, 7 (vigor 1900-01-01). The member who decided to sell may ask the court for a supplementary
price within six months from the resolution. -/
def contrapartidaSuplementar129G (m : Modalidade129A) (s : Socio129G) (exerceuDireitoDeAlienar : Bool)
    (deliberacao pedido : Date) : Bool :=
  decide (m ≠ .separacao) && exerceuDireitoDeAlienar && s.consideraContrapartidaInadequada &&
    decide (deliberacao ≤ pedido) && ateFimEmJuizo (addMonths deliberacao 6) pedido

/-! ## CSC 129-H — protection of the creditors -/

/-- Source: DL 262/1986 [anexo] art. 129-H n.º 1 (vigor 1900-01-01). A creditor may ask the court for adequate guarantees within three months
from the publication of the draft, if he shows that the division endangers his claim and that the company did not offer them. -/
def pedidoDeGarantias129H (demonstraPerigoParaOCredito garantiasAdequadasOferecidas : Bool) (publicacao pedido : Date) : Bool :=
  demonstraPerigoParaOCredito && !garantiasAdequadasOferecidas &&
    ateFimEmJuizo (addMonths publicacao 3) pedido

/-- Draft published on 10 March 2027: a request of the 9th is accepted. Published on 20 April 2026:
20 July is in the judicial holidays, and the end passes to 1 September. -/
example : pedidoDeGarantias129H true false ⟨2027, 3, 10⟩ ⟨2027, 3, 9⟩ = true ∧
    pedidoDeGarantias129H true false ⟨2026, 4, 20⟩ ⟨2026, 9, 1⟩ = true ∧
    pedidoDeGarantias129H true false ⟨2026, 4, 20⟩ ⟨2026, 9, 2⟩ = false := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 129-H n.º 2 (vigor 1900-01-01). The guarantees are due only once the division takes effect. -/
def garantiasDevidas129H (reconhecidas cisaoProduziuEfeitos : Bool) : Bool := reconhecidas && cisaoProduziuEfeitos

inductive Sociedade129H | cindida | beneficiaria (i : Nat)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 129-H n.º 3 (vigor 1900-01-01). Companies jointly liable for a liability given to `devedora`: the other
beneficiaries and, in a partial division or one by separation, the divided company. -/
def solidaria129H (m : Modalidade129A) (devedora s : Sociedade129H) : Bool :=
  decide (s ≠ devedora) && match s with
    | .beneficiaria _ => true
    | .cindida => decide (m ≠ .total)

/-- Toward whom the liability of n.º 3 exists. -/
inductive Leitura129H
  /-- As written: "perante a sociedade à qual é atribuído o elemento passivo". -/
  | letra
  /-- Following the heading "Proteção dos credores": toward the creditor, together with that company. -/
  | protecaoDosCredores
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 129-H n.º 3 (vigor 1900-01-01). Amount (cents) the creditor may claim from `s`: the whole debt from the
company it was given to; from the others up to the net value of the assets (`activoLiquido`), under the reading that protects him. -/
def exigivelPeloCredor129H (l : Leitura129H) (m : Modalidade129A) (devedora s : Sociedade129H) (divida activoLiquido : Nat) : Nat :=
  if s = devedora then divida
  else if solidaria129H m devedora s && decide (l = .protecaoDosCredores) then min divida activoLiquido
  else 0

/-- Source: DL 262/1986 [anexo] art. 129-H n.º 3 (vigor 1900-01-01). Amount (cents) the company that received the liability may claim from
`s` by force of this paragraph, under the words as written. -/
def exigivelPelaDevedora129H (l : Leitura129H) (m : Modalidade129A) (devedora s : Sociedade129H) (divida activoLiquido : Nat) : Nat :=
  if solidaria129H m devedora s && decide (l = .letra) then min divida activoLiquido else 0

/-- **Finding (depends on reading "perante" literally).** Read as written, n.º 3 gives the creditor
nothing against another beneficiary, and gives a claim to the company that owes the debt. (Art. 122,
through art. 129-B n.º 1, may give the creditor the joint liability of domestic divisions.) -/
theorem letra129H_nao_protege_credor (m : Modalidade129A) (devedora : Sociedade129H) (i divida activo : Nat)
    (h : Sociedade129H.beneficiaria i ≠ devedora) :
    exigivelPeloCredor129H .letra m devedora (.beneficiaria i) divida activo = 0 ∧
    exigivelPelaDevedora129H .letra m devedora (.beneficiaria i) divida activo = min divida activo := by
  simp [exigivelPeloCredor129H, exigivelPelaDevedora129H, solidaria129H, h]

/-! ## CSC 129-I — certificate before the division -/

/-- Last day for the registry to control the legality: three months from the receipt of the
documents on the approval, extended by at most three more if further information or enquiries are
needed. Source: DL 262/1986 [anexo] art. 129-I n.ºs 2, 6 (vigor 1900-01-01). -/
def termoDoControlo129I (recepcao : Date) (informacoesOuInvestigacao : Bool)
    (mesesDeProrrogacao : Nat) : Date :=
  fimNoRegisto recepcao (mesesDeControlo informacoesOuInvestigacao mesesDeProrrogacao)

/-- Received on 12 January 2027. One more month ends on Wednesday, 12 May; three end on 12 July. -/
example : termoDoControlo129I ⟨2027, 1, 12⟩ true 1 = ⟨2027, 5, 12⟩ ∧
    termoDoControlo129I ⟨2027, 1, 12⟩ true 5 = ⟨2027, 7, 12⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 129-I n.º 3 (vigor 1900-01-01). What the registry must examine: the documents and, if it applies, the
information that the procedure for the participation of the workers has started. -/
def elementosCompletos129I (documentos participacaoAplicavel informacaoDeInicio : Bool) : Bool :=
  documentos && (!participacaoAplicavel || informacaoDeInicio)

/-- Result of the control of legality. -/
inductive Certificado
  | emitido
  /-- The company is told the reasons and may get a reasonable period to comply. -/
  | recusadoPorFaltaDeFormalidades
  /-- Abusive, fraudulent or criminal purpose. -/
  | recusadoPelosFins
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 129-I n.ºs 4, 5 (vigor 1900-01-01). The certificate is issued if all acts and formalities were fulfilled
and the division has no abusive, fraudulent or criminal purpose. -/
def certificado129I (formalidadesCumpridas finsAbusivosFraudulentosOuCriminosos : Bool) : Certificado :=
  if finsAbusivosFraudulentosOuCriminosos then .recusadoPelosFins
  else if formalidadesCumpridas then .emitido
  else .recusadoPorFaltaDeFormalidades

/-- Source: DL 262/1986 [anexo] art. 129-I n.º 7 (vigor 1900-01-01). If the control will not be done in time because of its technical
complexity, the applicant is told the reasons before the period ends. -/
def notificacaoDoAtraso129I (recepcao : Date) (prorrogado : Bool) (mesesDeProrrogacao : Nat)
    (notificacao : Date) : Bool :=
  decide (notificacao ≤ termoDoControlo129I recepcao prorrogado mesesDeProrrogacao)

/-! ## CSC 132 — report on the transformation -/

/-- First day of the third month before that of `t`. -/
def primeiroDiaDoTerceiroMesAnterior (t : Date) : Date :=
  let n := t.y * 12 + (t.m - 1) - 3
  ⟨n / 12, n % 12 + 1, 1⟩

inductive Balanco132
  /-- Balance sheet of the last financial year. -/
  | ultimoExercicio (encerramento : Date) (aprovado : Bool)
  /-- Balance sheet referred to another day. -/
  | reportadoA (data : Date)

/-- Source: DL 262/1986 [anexo] art. 132 n.º 1 a) (vigor 1900-01-01), first version; DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. The balance sheet of the last year, closed in
the six months before the resolution, or one referred to a day not before the first day of the third
month before the resolution. -/
def balancoAdmissivel132 (b : Balanco132) (deliberacao : Date) : Bool :=
  match b with
  | .ultimoExercicio e _ => decide (mesesAntes deliberacao 6 ≤ e) && decide (e ≤ deliberacao)
  | .reportadoA d => decide (primeiroDiaDoTerceiroMesAnterior deliberacao ≤ d) && decide (d ≤ deliberacao)

/-- Closed on 28 February, for a resolution of 31 August. -/
example :
    balancoAdmissivel132 (.ultimoExercicio ⟨2026, 2, 28⟩ true) ⟨2026, 8, 31⟩ = true ∧
    balancoAdmissivel132 (.ultimoExercicio ⟨2026, 2, 27⟩ true) ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 262/1986 [anexo] art. 132 n.º 1 a) (vigor 1900-01-01), second (older) version,
still printed in the consolidated text; DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01),
counted back. The balance sheet of the last year, duly approved and closed less than six months
before, or one made specially, with no limit of date. -/
def balancoAdmissivel132Antigo (b : Balanco132) (deliberacao : Date) : Bool :=
  match b with
  | .ultimoExercicio e aprovado =>
      aprovado && decide (mesesAntes deliberacao 6 < e) && decide (e ≤ deliberacao)
  | .reportadoA _ => true

/-- «Menos de seis meses»: a resolution of 28 February may use the accounts closed on 31 August, but
not those closed on the 28th. -/
example :
    balancoAdmissivel132Antigo (.ultimoExercicio ⟨2025, 8, 31⟩ true) ⟨2026, 2, 28⟩ = true ∧
    balancoAdmissivel132Antigo (.ultimoExercicio ⟨2025, 8, 28⟩ true) ⟨2026, 2, 28⟩ = false := by
  decide

/-- The two versions of alínea a) disagree on every balance sheet referred to a day before the limit of the first. -/
theorem alineas_a_132_divergem (d deliberacao : Date) (h : ¬ primeiroDiaDoTerceiroMesAnterior deliberacao ≤ d) :
    balancoAdmissivel132 (.reportadoA d) deliberacao = false ∧
    balancoAdmissivel132Antigo (.reportadoA d) deliberacao = true := by
  simp [balancoAdmissivel132, balancoAdmissivel132Antigo, h]

/-- Source: DL 262/1986 [anexo] art. 132 n.ºs 1, 2 (vigor 1900-01-01). The report justifies the transformation, comes with an admissible
balance sheet and the draft contract, and states either that there was no significant change since the balance sheet or which. -/
def relatorioRegular132 (justificativo projectoDoContrato : Bool) (b : Balanco132) (deliberacao : Date)
    (houveModificacoesSignificativas asseguraQueNaoHouve indicaAsQueHouve : Bool) : Bool :=
  justificativo && projectoDoContrato && balancoAdmissivel132 b deliberacao &&
    (if houveModificacoesSignificativas then indicaAsQueHouve else asseguraQueNaoHouve)

/-- Source: DL 262/1986 [anexo] art. 132 n.ºs 3, 4 (vigor 1900-01-01). Documents at the disposal of the members from the day the meeting is
called; for a resolution under art. 54, with the notice foreseen for calling the meeting (`ultimoDiaParaConvocar`: the last day on
which it could have been called). Arts. 99 and 101 apply. -/
def documentosDisponiveis132 (nosTermosDo54 : Bool) (disponibilizacao convocacao ultimoDiaParaConvocar : Date) : Bool :=
  decide (disponibilizacao ≤ if nosTermosDo54 then ultimoDiaParaConvocar else convocacao)

/-! ## CSC 137 — withdrawal on a (domestic) transformation -/

/-- Source: DL 262/1986 [anexo] art. 137 n.º 1 (vigor 1900-01-01). The member may demand that the company acquire his share if the law or the
contract gives that right to those who voted against, he did so, and he asks within one month from the approval. -/
def exoneracao137 (direitoNaLeiOuNoContrato votouContra : Bool) (aprovacao pedido : Date) : Bool :=
  direitoNaLeiOuNoContrato && votouContra && atoEmMeses aprovacao 1 pedido

/-- Source: DL 262/1986 [anexo] art. 137 n.º 2 (vigor 1900-01-01). The member who withdraws receives the value of his share under art. 105
(`valorSegundo105`, cents). -/
def valorAReceber137 (exonerado : Bool) (valorSegundo105 : Cents) : Cents := if exonerado then valorSegundo105 else 0

/-! ## CSC 140-D — draft of the cross-border transformation -/

inductive Elemento140D
  /-- a) -/ | formaFirmaESedeNoEstadoDePartida
  /-- b) -/ | formaDenominacaoESedeNoEstadoDeDestino
  /-- c) -/ | actoConstitutivo
  /-- c), second part -/ | estatutos
  /-- d) -/ | calendarioIndicativo
  /-- e) -/ | direitosEspeciaisEOutrosTitulos
  /-- f) -/ | garantiasAosCredores
  /-- g) -/ | vantagensDosMembrosDosOrgaos
  /-- h) -/ | incentivosOuSubsidios
  /-- i) -/ | compensacaoPecuniaria
  /-- j) -/ | repercussoesNasRelacoesDeTrabalho
  /-- k) -/ | participacaoDosTrabalhadores

/-- An incentive or subsidy received in the State of departure. -/
structure Incentivo where
  data : Date
  valor : Cents

/-- Incentives and subsidies to state: those received in the State of departure in the five years
before the draft.

Source: DL 262/1986 [anexo] art. 140-D h) (vigor 1900-01-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def incentivosADeclarar140D (projecto : Date) (recebidos : List Incentivo) : List Incentivo :=
  recebidos.filter fun i =>
    decide (mesesAntes projecto 60 ≤ i.data) && decide (i.data ≤ projecto)

/-- Draft of 29 February 2028: the five years before start on 28 February 2023. -/
example :
    let subsidio (d : Date) : Incentivo := ⟨d, 100⟩
    (incentivosADeclarar140D ⟨2028, 2, 29⟩
      [subsidio ⟨2023, 2, 28⟩, subsidio ⟨2023, 2, 27⟩]).length = 1 := by decide

/-- Facts on which some elements depend. -/
structure Contexto140D where
  /-- "se for o caso" -/
  haActoConstitutivo : Bool
  estatutosEmActoSeparado : Bool
  haDireitosEspeciaisOuOutrosTitulos : Bool
  haGarantias : Bool
  haVantagensEspeciais : Bool
  projecto : Date
  incentivos : List Incentivo
  participacaoAplicavel : Bool

/-- Source: DL 262/1986 [anexo] art. 140-D (vigor 1900-01-01). Whether each element must be in the draft. -/
def exigido140D (c : Contexto140D) : Elemento140D → Bool
  | .actoConstitutivo => c.haActoConstitutivo
  | .estatutos => c.estatutosEmActoSeparado
  | .direitosEspeciaisEOutrosTitulos => c.haDireitosEspeciaisOuOutrosTitulos
  | .garantiasAosCredores => c.haGarantias
  | .vantagensDosMembrosDosOrgaos => c.haVantagensEspeciais
  | .incentivosOuSubsidios => !(incentivosADeclarar140D c.projecto c.incentivos).isEmpty
  | .participacaoDosTrabalhadores => c.participacaoAplicavel
  | _ => true

/-- Source: DL 262/1986 [anexo] art. 140-D (vigor 1900-01-01). The draft, made by the management, has every required element. -/
def projectoCompleto140D (c : Contexto140D) (presente : Elemento140D → Bool) : Bool :=
  completo [.formaFirmaESedeNoEstadoDePartida, .formaDenominacaoESedeNoEstadoDeDestino, .actoConstitutivo, .estatutos,
    .calendarioIndicativo, .direitosEspeciaisEOutrosTitulos, .garantiasAosCredores, .vantagensDosMembrosDosOrgaos,
    .incentivosOuSubsidios, .compensacaoPecuniaria, .repercussoesNasRelacoesDeTrabalho, .participacaoDosTrabalhadores]
    (exigido140D c) presente

/-! ## CSC 140-E — report of the management on the transformation -/

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 3 (vigor 1900-01-01). Content of the section for the members: compensation and its method,
implications, rights under 140-I. -/
def seccaoSociosCompleta140E (compensacaoEMetodo implicacoes direitos : Bool) : Bool := compensacaoEMetodo && implicacoes && direitos

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 5 (vigor 1900-01-01). Content of the section for the workers: the same points as in 129-D
n.º 4. -/
def seccaoTrabalhadoresCompleta140E (haMedidas haAlteracoes haFiliais : Bool) (presente : PontoTrabalhadores → Bool) : Bool :=
  completo [.implicacoesParaAsRelacoesDeTrabalho, .medidasDeSalvaguarda, .alteracoesDasCondicoesOuDosLocais, .efeitosNasFiliais]
    (fun | .medidasDeSalvaguarda => haMedidas | .alteracoesDasCondicoesOuDosLocais => haAlteracoes
         | .efeitosNasFiliais => haFiliais | _ => true) presente

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 4 (vigor 1900-01-01). The section for the members is required unless all of them resolved to
waive it, or the company has a single member. -/
def seccaoSociosExigida140E (dispensas : List Bool) (unipessoal : Bool) : Bool := !(todos dispensas || unipessoal)

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 6 (vigor 1900-01-01). The section for the workers is required if the company or its
subsidiaries have any worker who is not a member of the management body. -/
def seccaoTrabalhadoresExigida140E (trabalhadoresQueNaoSaoMembros : Nat) : Bool := decide (0 < trabalhadoresQueNaoSaoMembros)

/-- Source: DL 262/1986 [anexo] art. 140-E n.ºs 1, 2, 7 (vigor 1900-01-01). The report (one or two documents) is required unless both sections
are waived. -/
def relatorioExigido140E (dispensas : List Bool) (unipessoal : Bool) (trabalhadoresQueNaoSaoMembros : Nat) : Bool :=
  seccaoSociosExigida140E dispensas unipessoal || seccaoTrabalhadoresExigida140E trabalhadoresQueNaoSaoMembros

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 8 (vigor 1900-01-01). Report and draft are made available by electronic means at least six weeks
before the meeting. -/
def disponibilizacaoTempestiva140E (porViaElectronica : Bool) (disponibilizacao assembleia : Date) : Bool :=
  porViaElectronica && decide (disponibilizacao.addDays 42 ≤ assembleia)

/-- Source: DL 262/1986 [anexo] art. 140-E n.º 9 (vigor 1900-01-01). An opinion of the workers' representatives, or of the workers if there are
none, received in good time is announced to the members and attached to the report. -/
def informarEAnexarParecer140E (haRepresentantes dosRepresentantes dosTrabalhadores emTempoUtil : Bool) : Bool :=
  emTempoUtil && (if haRepresentantes then dosRepresentantes else dosTrabalhadores)

/-- `fora` workers are not members of the management body and `dentro` are, out of `membros` members. If 140-E n.º 6 exempts the company,
129-D n.º 8 would too. -/
theorem isencao140E_implica_129D (fora dentro membros : Nat) (h : dentro ≤ membros)
    (hi : seccaoTrabalhadoresExigida140E fora = false) : seccaoTrabalhadoresExigida129D (fora + dentro) membros = false := by
  simp [seccaoTrabalhadoresExigida140E, seccaoTrabalhadoresExigida129D] at *; omega

/-- The converse fails exactly when there are such workers but, in total, no more workers than members: exempt in a division, not in a
transformation. -/
theorem isencao129D_mais_larga (fora dentro membros : Nat) :
    (seccaoTrabalhadoresExigida129D (fora + dentro) membros = false ∧ seccaoTrabalhadoresExigida140E fora = true) ↔
    (0 < fora ∧ fora + dentro ≤ membros) := by
  simp [seccaoTrabalhadoresExigida140E, seccaoTrabalhadoresExigida129D]; omega

/-! ## CSC 140-F — expert examination of the transformation -/

/-- Source: DL 262/1986 [anexo] art. 140-F n.º 5 (vigor 1900-01-01). The examination and its report are required unless all the members resolved
to waive them, or the company has a single member. -/
def exameExigido140F (dispensas : List Bool) (unipessoal : Bool) : Bool := !(todos dispensas || unipessoal)

/-- Source: DL 262/1986 [anexo] art. 140-F n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Examination by an independent auditor or audit firm; its report
is at the disposal of the members at least one month before the meeting. -/
def exameRegular140F (revisorOuSociedadeDeRevisores independente : Bool) (disponibilizacao assembleia : Date) : Bool :=
  revisorOuSociedadeDeRevisores && independente &&
  decide (disponibilizacao ≤ mesesAntes assembleia 1)

inductive PontoRelatorio140F
  /-- n.º 2: opinion on the compensation -/ | parecerSobreACompensacao
  /-- n.º 2: market price before the announcement, or value of the company without the effect of the operation -/ | valorDeReferencia
  /-- n.º 3 a) -/ | metodos
  /-- n.º 3 b) -/ | adequacaoValoresEImportanciaRelativa
  /-- n.º 3 c) -/ | dificuldadesEspeciais

/-- Source: DL 262/1986 [anexo] art. 140-F n.ºs 2, 3 (vigor 1900-01-01). Content of the report; special difficulties only if there were any. -/
def relatorioCompleto140F (haDificuldades : Bool) (presente : PontoRelatorio140F → Bool) : Bool :=
  completo [.parecerSobreACompensacao, .valorDeReferencia, .metodos, .adequacaoValoresEImportanciaRelativa, .dificuldadesEspeciais]
    (fun | .dificuldadesEspeciais => haDificuldades | _ => true) presente

/-! ## CSC 140-G — registration, publication and meeting -/

/-- Source: DL 262/1986 [anexo] art. 140-G n.ºs 1, 2, 3 (vigor 1900-01-01). The draft is registered
and published, the notice says that it can be consulted at the seat, and the meeting takes place
only after at least one month has passed since the publication of the notice. -/
def assembleiaRegular140G (projectoRegistado projectoPublicado convocatoriaIndicaConsulta : Bool)
    (publicacaoDaConvocatoria assembleia : Date) : Bool :=
  projectoRegistado && projectoPublicado && convocatoriaIndicaConsulta &&
    decide (addMonths publicacaoDaConvocatoria 1 < assembleia)

/-- Source: DL 262/1986 [anexo] art. 140-G n.ºs 3, 7 (vigor 1900-01-01). Persons who may consult the draft and its documents at the seat, as the
notice must say: members, creditors, and the workers' representatives or, if there are none, the workers. -/
def podeConsultar140G (socio credor representanteDosTrabalhadores trabalhador haRepresentantes : Bool) : Bool :=
  socio || credor || representanteDosTrabalhadores || (trabalhador && !haRepresentantes)

/-- Business days from `x` to the eve of `a` (both as day numbers). -/
def diasUteisAntes (C : Cal) (x a : Nat) : Nat := ((List.range (a - x)).filter fun i => C.biz (x + i)).length

/-- Source: DL 262/1986 [anexo] art. 140-G n.º 5 (vigor 1900-01-01). Comments on the draft may be given to the company up to five business days
before the meeting, by the persons of n.º 3 (the workers only if they have no representatives). -/
def observacoesTempestivas140G (C : Cal) (legitimado : Bool) (apresentacao assembleia : Date) : Bool :=
  legitimado && decide (5 ≤ diasUteisAntes C apresentacao.toDays assembleia.toDays)

/-! ## CSC 140-I — protection of the members -/

/-- Source: DL 262/1986 [anexo] art. 140-I n.ºs 1, 3 (vigor 1900-01-01). Any member who voted against may, within one month from the resolution,
give up his shares for the cash compensation of the draft; art. 105 n.ºs 1 and 5 apply. It adds to the cases in the law or contract. -/
def alienacao140I (votouContra : Bool) (deliberacao pedido : Date) : Bool :=
  votouContra && atoEmMeses deliberacao 1 pedido

/-- Source: DL 262/1986 [anexo] art. 140-I n.º 4 (vigor 1900-01-01). Last day to pay the compensation: two months after the registration of the
transformation. -/
def termoDoPagamento140I (inscricao : Date) : Date := passaFim (addMonths inscricao 2)

/-- The member who gave up his shares and finds the compensation inadequate may ask the court for a
supplement within six months from the resolution.
Source: DL 262/1986 [anexo] art. 140-I n.º 5 (vigor 1900-01-01). -/
def contrapartidaSuplementar140I (exerceuODireito consideraInadequada : Bool)
    (deliberacao pedido : Date) : Bool :=
  exerceuODireito && consideraInadequada && decide (deliberacao ≤ pedido) &&
    ateFimEmJuizo (addMonths deliberacao 6) pedido

/-- Resolution of 14 August 2026: 14 February 2027 is a Sunday, and the request of Monday is in
time. -/
example : [15, 16].map (fun d =>
    contrapartidaSuplementar140I true true ⟨2026, 8, 14⟩ ⟨2027, 2, d⟩) = [true, false] := by
  decide +kernel

/-- With no ground in the law or in the contract, the member who votes against may leave in a cross-border transformation but not in a
domestic one. -/
theorem saida_so_na_transfronteirica (d p : Date) (h : atoEmMeses d 1 p = true) :
    alienacao140I true d p = true ∧ exoneracao137 false true d p = false := by
  simp [alienacao140I, exoneracao137, h]

/-! ## CSC 140-J — protection of the creditors -/

/-- A claim against the company to be transformed. -/
structure Credito140J where
  constituicao : Date
  /-- `none`: the claim has no due date and was not demanded yet. -/
  vencimento : Option Date

/-- Source: DL 262/1986 [anexo] art. 140-J n.º 1 (vigor 1900-01-01). Within three months from the publication of the draft, creditors whose claim is
older and not yet due on that day may ask the court for adequate guarantees, if they find those of the draft insufficient and the
transformation harms the satisfaction of their rights. -/
def pedidoDeGarantias140J (c : Credito140J) (consideraInsuficientes prejuizoDaTransformacao : Bool) (publicacao pedido : Date) : Bool :=
  decide (c.constituicao < publicacao) && c.vencimento.all (fun v => decide (publicacao < v)) &&
    consideraInsuficientes && prejuizoDaTransformacao &&
    ateFimEmJuizo (addMonths publicacao 3) pedido

/-- Source: DL 262/1986 [anexo] art. 140-J n.ºs 2, 3 (vigor 1900-01-01). Guarantees of the draft or ordered by the court depend on the
transformation taking effect. -/
def garantiasDevidas140J (previstasNoProjecto ordenadasPeloTribunal transformacaoProduziuEfeitos : Bool) : Bool :=
  (previstasNoProjecto || ordenadasPeloTribunal) && transformacaoProduziuEfeitos

/-- Source: DL 262/1986 [anexo] art. 140-J n.º 4 (vigor 1900-01-01). Creditors with claims older than the publication may sue the company in the
Portuguese courts in the two years after the transformation takes effect, besides any other rule of jurisdiction. -/
def accaoEmPortugal140J (c : Credito140J) (publicacao producaoDeEfeitos accao : Date) (outraRegraDeCompetencia : Bool) : Bool :=
  (decide (c.constituicao < publicacao) && noPrazoMeses producaoDeEfeitos 24 accao) || outraRegraDeCompetencia

/-- A claim already due when the draft is published never gives guarantees under n.º 1; if older than the publication, it keeps the two years
of n.º 4. -/
theorem credito_vencido140J (c : Credito140J) (i p : Bool) (pub pedido ef v accao : Date)
    (h1 : c.constituicao < pub) (hv : c.vencimento = some v) (h2 : ¬ pub < v)
    (h3 : noPrazoMeses ef 24 accao = true) :
    pedidoDeGarantias140J c i p pub pedido = false ∧
    accaoEmPortugal140J c pub ef accao false = true := by
  simp [pedidoDeGarantias140J, accaoEmPortugal140J, h1, hv, h2, h3]

/-! ## CSC 140-K — certificate and registration of the transformation -/

/-- Direction of the transformation. -/
inductive Sentido | saidaDePortugal | entradaEmPortugal
  deriving DecidableEq

/-- The two acts of control by the commercial registry. -/
inductive Acto140K | certificadoPrevio | fiscalizacaoDaTransformacao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 140-K n.ºs 1, 2 (vigor 1900-01-01). What the registry does: the certificate when Portugal is the State of
departure; the control of the transformation when the company moves its registration and seat to Portugal. -/
def acto140K : Sentido → Acto140K
  | .saidaDePortugal => .certificadoPrevio
  | .entradaEmPortugal => .fiscalizacaoDaTransformacao

/-- Source: DL 262/1986 [anexo] art. 140-K n.ºs 3, 4 (vigor 1900-01-01). What is examined for the certificate: formalities, conformity of the
elements of art. 74-C n.º 2 of the Código do Registo Comercial and, if it applies, the start of the participation of the workers. -/
def verificacao140K (formalidadesPrevias elementosConformes participacaoAplicavel informacaoDeInicio : Bool) : Bool :=
  formalidadesPrevias && elementosConformes && (!participacaoAplicavel || informacaoDeInicio)

/-- Last day of the control for the certificate: three months from the receipt of the request with
all its documents, extended by at most three more if further information or enquiries are needed.
Source: DL 262/1986 [anexo] art. 140-K n.ºs 5, 8 (vigor 1900-01-01). -/
def termoDoControlo140K (recepcaoDoPedidoCompleto : Date) (informacoesOuInvestigacao : Bool)
    (mesesDeProrrogacao : Nat) : Date :=
  fimNoRegisto recepcaoDoPedidoCompleto
    (mesesDeControlo informacoesOuInvestigacao mesesDeProrrogacao)

/-- Source: DL 262/1986 [anexo] art. 140-K n.ºs 6, 7 (vigor 1900-01-01). The certificate is issued if all acts and formalities were fulfilled and the
transformation has no abusive, fraudulent or criminal purpose. -/
def certificado140K (formalidadesCumpridas finsAbusivosFraudulentosOuCriminosos : Bool) : Certificado :=
  if finsAbusivosFraudulentosOuCriminosos then .recusadoPelosFins
  else if formalidadesCumpridas then .emitido
  else .recusadoPorFaltaDeFormalidades

/-- Source: DL 262/1986 [anexo] art. 140-K n.º 9 (vigor 1900-01-01). If the control cannot be done in time because of its complexity, the company is
told the reasons before the period ends. -/
def informacaoDoAtraso140K (recepcao : Date) (prorrogado : Bool) (mesesDeProrrogacao : Nat)
    (informacao : Date) : Bool :=
  decide (informacao ≤ termoDoControlo140K recepcao prorrogado mesesDeProrrogacao)

/-- Source: DL 262/1986 [anexo] art. 140-K n.º 10 (vigor 1900-01-01). Points checked for a transformation into Portugal: approval of the draft by the
meeting and, when needed, the rules on the participation of the workers. -/
def fiscalizacaoDeEntrada140K (projectoAprovado participacaoNecessaria disposicoesFixadas : Bool) : Bool :=
  projectoAprovado && (!participacaoNecessaria || disposicoesFixadas)

/-- Who issued the prior certificate. -/
inductive Emissor | registoPortugues | autoridadeDoEstadoDePartida
  deriving DecidableEq

/-- The issuer of the prior certificate is the authority of the State of departure (140-K n.º 2 a), 140-C n.º 2). -/
def emissorDoCertificado : Sentido → Emissor
  | .saidaDePortugal => .registoPortugues
  | .entradaEmPortugal => .autoridadeDoEstadoDePartida

/-- Source: DL 262/1986 [anexo] art. 140-K n.º 11 (vigor 1900-01-01). Request to register a transformation into Portugal: made by the company, with the
certificate and the approved draft, within six months after the certificate was issued. `aLetra`: only the certificate of n.º 2 a), issued
by the Portuguese registry, counts. -/
def pedidoDeRegisto140K (aLetra : Bool) (emissor : Emissor) (apresentadoPelaSociedade projectoAprovadoJunto : Bool)
    (emissaoDoCertificado pedido : Date) : Bool :=
  apresentadoPelaSociedade && projectoAprovadoJunto && (!aLetra || decide (emissor = .registoPortugues)) &&
    decide (emissaoDoCertificado ≤ pedido) && decide (pedido ≤ fimNoRegisto emissaoDoCertificado 6)

/-- **Finding (depends on the literal reading).** N.º 11 asks for the "certificado referido na alínea a) do mesmo número". If that means the
certificate issued by the Portuguese registry as State of departure (`aLetra`), a company that comes from another Member State cannot have it
and no request could succeed. The sensible reading is the certificate of the State of departure (140-C n.º 2; compare 117-G n.º 11). -/
theorem letra140K_impede_entrada (a b : Bool) (e p : Date) :
    pedidoDeRegisto140K true (emissorDoCertificado .entradaEmPortugal) a b e p = false := by
  simp [pedidoDeRegisto140K, emissorDoCertificado]

/-! ## CSC 141 — immediate dissolution -/

inductive Causa141
  /-- A case in the contract; `efeitoImediatoClaro = false` if the sense of the contract is doubtful (142 n.º 2). -/
  | previstaNoContrato (efeitoImediatoClaro : Bool)
  /-- a) -/ | decursoDoPrazo (termo hoje : Date)
  /-- b) -/ | deliberacaoDosSocios
  /-- c) -/ | realizacaoDoObjecto (completa : Bool)
  /-- d) -/ | ilicitudeSuperveniente
  /-- e) -/ | insolvencia (liquidacaoDecidida : Bool)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 141 n.º 1 (vigor 2022-04-11). Whether the fact dissolves the company at once. Insolvency does so only when
liquidation is decided; the period of the contract, once it has passed. -/
def dissolveImediatamente141 : Causa141 → Bool
  | .previstaNoContrato claro => claro
  | .decursoDoPrazo termo hoje => decide (termo < hoje)
  | .deliberacaoDosSocios => true
  | .realizacaoDoObjecto completa => completa
  | .ilicitudeSuperveniente => true
  | .insolvencia liquidacao => liquidacao

/-- Source: DL 262/1986 [anexo] art. 141 n.º 2 (vigor 2022-04-11). Causes that may be recognized by the members or by justification: a), c), d). -/
def admiteReconhecimento141 : Causa141 → Bool
  | .decursoDoPrazo .. | .realizacaoDoObjecto _ | .ilicitudeSuperveniente => true
  | _ => false

/-- Simple majority: more votes for than against. -/
def maioriaSimples (favor contra : Nat) : Bool := decide (contra < favor)

/-- Source: DL 262/1986 [anexo] art. 141 n.º 2 (vigor 2022-04-11). The members may recognize the dissolution by simple majority of the votes cast in
the meeting. -/
def reconhecimentoPelosSocios141 (c : Causa141) (favor contra : Nat) : Bool :=
  dissolveImediatamente141 c && admiteReconhecimento141 c && maioriaSimples favor contra

inductive Interessado141
  | socio | sucessorDeSocio | credorDaSociedade | credorDeSocioIlimitado | credorDeSocioLimitado | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 141 n.º 2 (vigor 2022-04-11). Who may start the notarial justification or the simplified procedure. -/
def podePromoverJustificacao141 (c : Causa141) (q : Interessado141) : Bool :=
  dissolveImediatamente141 c && admiteReconhecimento141 c &&
    match q with
    | .credorDeSocioLimitado | .outro => false
    | _ => true

/-! ## CSC 142 — administrative dissolution or dissolution by the members -/

structure Situacao142 where
  /-- A fact that the law or the contract makes a ground of dissolution. -/
  outroFactoPrevisto : Bool
  /-- Day since which the number of members is below the legal minimum, without a break. -/
  abaixoDoMinimoDesde : Option Date
  /-- A member is a public legal person or an entity treated as one for this purpose. -/
  socioPublico : Bool
  objectoImpossivelDeFacto : Bool
  /-- Last day with activity, if the company has none since then. For a company that never had any,
  the day it was formed. -/
  ultimaActividade : Option Date
  actividadeForaDoObjecto : Bool

/-- Source: DL 262/1986 [anexo] art. 142 n.º 1 a) (vigor 2006-06-30). Fewer members than the legal minimum for more than a year, unless one of them is
a public entity. -/
def faltaDeSocios142 (s : Situacao142) (hoje : Date) : Bool :=
  !s.socioPublico && s.abaixoDoMinimoDesde.any fun d => decide (addMonths d 12 < hoje)

/-- Source: DL 262/1986 [anexo] art. 142 n.º 1 c) (vigor 2006-06-30). No activity for two years in a row. -/
def inactividade142 (s : Situacao142) (hoje : Date) : Bool :=
  s.ultimaActividade.any fun d => decide (addMonths d 24 < hoje)

/-- Source: DL 262/1986 [anexo] art. 142 n.º 1 (vigor 2006-06-30). Whether the administrative dissolution may be requested. -/
def fundamento142 (s : Situacao142) (hoje : Date) : Bool :=
  s.outroFactoPrevisto || faltaDeSocios142 s hoje || s.objectoImpossivelDeFacto || inactividade142 s hoje || s.actividadeForaDoObjecto

/-- What the law or the contract says about the effect of a ground of dissolution. -/
inductive Efeito142 | imediato | naoImediato | leiOmissaOuContratoDuvidoso
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 142 n.º 2 (vigor 2006-06-30). If the law is silent or the contract is doubtful, the dissolution is not immediate. -/
def dissolucaoImediata142 : Efeito142 → Bool
  | .imediato => true
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 142 n.º 3 (vigor 2006-06-30). With one of those grounds the members may dissolve the company by absolute majority of
the votes cast ("votos expressos"). `abstencoesSaoVotos`: whether abstentions count as cast. -/
def dissolucaoPelosSocios142 (s : Situacao142) (hoje : Date) (abstencoesSaoVotos : Bool) (favor contra abstencoes : Nat) : Bool :=
  fundamento142 s hoje && decide (favor + contra + (if abstencoesSaoVotos then abstencoes else 0) < 2 * favor)

/-- Challenge in court of the resolution of n.º 3. -/
inductive Impugnacao142
  | semImpugnacao
  | pendente
  /-- Final judgment on that day; `mantida`: the resolution stands. -/
  | julgada (transito : Date) (mantida : Bool)

/-- Source: DL 262/1986 [anexo] art. 142 n.º 4 (vigor 2006-06-30). Day of the dissolution: that of the resolution or, if it is challenged, that on which
the judgment becomes final (if the resolution stands). -/
def dataDaDissolucao142 (deliberacao : Date) : Impugnacao142 → Option Date
  | .semImpugnacao => some deliberacao
  | .pendente => none
  | .julgada transito mantida => if mantida then some transito else none

/-- "Maioria simples dos votos produzidos" (141 n.º 2) and "maioria absoluta dos votos expressos" (142 n.º 3) are the same condition if abstentions
are not votes cast. If they are, the results differ exactly when the margin is positive but not above the abstentions. -/
theorem maiorias_141_142 (s : Situacao142) (hoje : Date) (f c a : Nat) (h : fundamento142 s hoje = true) :
    dissolucaoPelosSocios142 s hoje false f c a = maioriaSimples f c ∧
    ((maioriaSimples f c = true ∧ dissolucaoPelosSocios142 s hoje true f c a = false) ↔ c < f ∧ f ≤ c + a) := by
  constructor
  · simp only [dissolucaoPelosSocios142, maioriaSimples, h, Bool.true_and]
    congr 1; apply propext; simp; omega
  · simp [dissolucaoPelosSocios142, maioriaSimples, h]; omega

/-- In a sociedade anónima a resolution to dissolve needs two thirds of the votes cast (464 n.º 1, 386 n.º 3; the
exception of 386 n.º 4, on second call with half the capital present, is not considered). With a ground of 142 n.º 1, the majority of
142 n.º 3 is lower: it is enough in all the cases of the two thirds, and also in those between one half and two thirds. -/
theorem maioria142_mais_baixa (s : Situacao142) (hoje : Date) (f c a : Nat) (h : fundamento142 s hoje = true) (hv : 0 < f + c) :
    (Law.Majorias.Votes.saTwoThirdsCast f c → dissolucaoPelosSocios142 s hoje false f c a = true) ∧
    ((dissolucaoPelosSocios142 s hoje false f c a = true ∧ ¬ Law.Majorias.Votes.saTwoThirdsCast f c) ↔ c < f ∧ f < 2 * c) := by
  simp [dissolucaoPelosSocios142, Law.Majorias.Votes.saTwoThirdsCast, h]; omega

/-! ## CSC 143 — dissolution started by the registry -/

structure Situacao143 where
  jaIniciadoPelosInteressados : Bool
  /-- Number of years in a row without deposit of the accounts. -/
  anosSeguidosSemDeposito : Nat
  /-- The tax administration reported that no income tax return was filed for the same period. -/
  comunicadaFaltaDaDeclaracaoNoMesmoPeriodo : Bool
  comunicadaAusenciaDeActividadeEfectiva : Bool
  comunicadaCessacaoOficiosa : Bool

/-- Source: DL 262/1986 [anexo] art. 143 (vigor 2006-06-30). Whether the registry must start the administrative dissolution: a) two years in a row without
accounts and without tax returns, the latter reported by the tax administration; b) no real activity, or c) end of activity declared by
the tax administration, when reported. Not if the interested persons have started it. -/
def instauracaoOficiosa143 (s : Situacao143) : Bool :=
  !s.jaIniciadoPelosInteressados &&
    ((decide (2 ≤ s.anosSeguidosSemDeposito) && s.comunicadaFaltaDaDeclaracaoNoMesmoPeriodo) ||
      s.comunicadaAusenciaDeActividadeEfectiva || s.comunicadaCessacaoOficiosa)

/-! ## CSC 146 — general rules of the liquidation -/

/-- Source: DL 262/1986 [anexo] art. 146 n.º 1 (vigor 2006-06-30). The dissolved company enters liquidation at once, unless the law says otherwise. -/
def entraEmLiquidacao146 (dissolvida leiDispoeDeFormaDiversa : Bool) : Bool := dissolvida && !leiDispoeDeFormaDiversa

/-- Source: DL 262/1986 [anexo] art. 146 n.º 1 (vigor 2006-06-30). The procedural laws also apply in insolvency and in the cases of judicial liquidation
that the law expressly foresees. -/
def aplicaLeisDeProcesso146 (insolvencia liquidacaoJudicialPrevistaNaLei : Bool) : Bool := insolvencia || liquidacaoJudicialPrevistaNaLei

/-- Source: DL 262/1986 [anexo] art. 146 n.º 3 (vigor 2006-06-30). From the dissolution on, the name must have one of the two additions. -/
def mencaoNaFirma146 (dissolvida : Bool) (aditamento : Option String) : Bool :=
  !dissolvida || aditamento == some "sociedade em liquidação" || aditamento == some "em liquidação"

inductive Via146
  /-- Started by the registry. -/
  | administrativaOficiosa
  | administrativa
  /-- By the liquidators, under the general rules. -/
  | comum
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 146 n.ºs 4, 6 (vigor 2006-06-30). Route of the liquidation: started by the registry after an administrative
dissolution that the registry started; administrative if the contract says so or the members so resolve with the majority needed to amend
the contract. -/
def via146 (dissolucaoAdministrativaOficiosa estipuladaNoContrato deliberacaoComMaioriaDeAlteracao : Bool) : Via146 :=
  if dissolucaoAdministrativaOficiosa then .administrativaOficiosa
  else if estipuladaNoContrato || deliberacaoComMaioriaDeAlteracao then .administrativa
  else .comum

/-! ## CSC 149 — before the liquidation -/

/-- Source: DL 262/1986 [anexo] art. 149 n.º 1 (vigor 1900-01-01). The liquidation starts only after the accounts, referred to the day of the dissolution,
are prepared and approved. -/
def podeIniciarLiquidacao149 (contasOrganizadas contasAprovadas : Bool) (referencia dissolucao : Date) : Bool :=
  contasOrganizadas && contasAprovadas && decide (referencia = dissolucao)

inductive Obrigado149 | administracao | liquidatarios
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 149 n.º 2 (vigor 1900-01-01). Who must prepare them, while this is not done: the management in the 60 days after the
dissolution, then the liquidators. -/
def obrigadoAsContas149 (dissolucao hoje : Date) (cumprido : Bool) : Option Obrigado149 :=
  if cumprido then none
  else if hoje ≤ passaFim (dissolucao.addDays 60) then some .administracao
  else some .liquidatarios

/-- Source: DL 262/1986 [anexo] art. 149 n.º 3 (vigor 1900-01-01). A refusal to hand over to the liquidators all the books, documents and assets is an
impediment to the exercise of their office (for the purposes of the Código de Processo Civil provisions on investiture). Read as: refusing any of the
three classes is such a refusal. -/
def impedimentoAoCargo149 (recusouLivros recusouDocumentos recusouHaveres : Bool) : Bool :=
  recusouLivros || recusouDocumentos || recusouHaveres

/-- Last article of the Código de Processo Civil in force (Lei 41/2013, anexo). -/
def ultimoArtigoDoCPC : Nat := 1139

/-- The articles of the Código de Processo Civil named in 149 n.º 3. -/
def remissao149 : List Nat := [1500, 1501]

/-- **Finding.** 149 n.º 3 refers to "artigos 1500.º e 1501.º do Código de Processo Civil"; the Code in force has no such articles. The procedure
("Investidura em cargos sociais") is now in its articles 1070 and 1071. -/
theorem remissao149_sem_destino : ∀ n ∈ remissao149, ultimoArtigoDoCPC < n := by decide

/-! ## CSC 150 — length of the liquidation -/

/-- Source: DL 262/1986 [anexo] art. 150 n.º 2 (vigor 2006-06-30). An extension needs a resolution of the members and cannot exceed one year. -/
def prorrogacaoValida150 (porDeliberacaoDosSocios : Bool) (meses : Nat) : Bool := porDeliberacaoDosSocios && decide (meses ≤ 12)

/-- Source: DL 262/1986 [anexo] art. 150 n.ºs 1, 2 (vigor 2006-06-30). Length of the period in months: two years, or the shorter one set by the contract or by
resolution, plus a valid extension. -/
def meses150 (convencionado : Option Nat) (prorrogacao : Option (Bool × Nat)) : Nat :=
  min 24 (convencionado.getD 24) +
    match prorrogacao with
    | some (deliberada, n) => if prorrogacaoValida150 deliberada n then n else 0
    | none => 0

/-- Source: DL 262/1986 [anexo] art. 150 n.ºs 1, 2 (vigor 2006-06-30). Last day to close the liquidation and approve the division of the assets, counted from
the day on which the company is considered dissolved. -/
def termo150 (dissolucao : Date) (convencionado : Option Nat) (prorrogacao : Option (Bool × Nat)) : Date :=
  passaFim (addMonths dissolucao (meses150 convencionado prorrogacao))

/-- Source: DL 262/1986 [anexo] art. 150 n.º 3 (vigor 2006-06-30). The registry itself starts the administrative liquidation when the periods have passed and
the registration of the closing has not been requested. -/
def liquidacaoOficiosa150 (termo hoje : Date) (registoDoEncerramentoRequerido : Bool) : Bool :=
  decide (termo < hoje) && !registoDoEncerramentoRequerido

/-- Dissolved on 14 March 2025: the two years end on Sunday, 14 March 2027, and pass to Monday. The
registry acts from Tuesday on. -/
example : [15, 16].map (fun d => liquidacaoOficiosa150 (termo150 ⟨2025, 3, 14⟩ none none)
    ⟨2027, 3, d⟩ false) = [false, true] := by decide +kernel

theorem meses150_le (conv : Option Nat) (pr : Option (Bool × Nat)) :
    meses150 conv pr ≤ 36 := by
  unfold meses150 prorrogacaoValida150
  split
  · split
    · rename_i hv
      simp at hv
      omega
    · omega
  · omega

/-- Whatever the contract says and the members resolve, the period ends at most three years after
the dissolution, before any passing of the end. -/
theorem prazo_ate_tres_anos150 (d : Date) (conv : Option Nat) (pr : Option (Bool × Nat)) :
    addMonths d (meses150 conv pr) ≤ addMonths d 36 :=
  addMonths_mono d (meses150_le conv pr)

/-! ## CSC 157 — final accounts -/

structure ContasFinais157 where
  /-- n.º 1 -/
  relatorioCompleto : Bool
  projectoDePartilha : Bool
  /-- n.º 2: the rights of the creditors are satisfied or secured. -/
  declaraCredoresSatisfeitosOuAcautelados : Bool
  declaraDocumentosExaminaveis : Bool
  /-- n.º 3 -/
  discriminaResultados : Bool
  mapaDaPartilha : Bool

/-- Source: DL 262/1986 [anexo] art. 157 n.ºs 1, 2, 3 (vigor 1900-01-01). Content of the final accounts and of the report of the liquidators. -/
def contasRegulares157 (c : ContasFinais157) : Bool :=
  c.relatorioCompleto && c.projectoDePartilha && c.declaraCredoresSatisfeitosOuAcautelados && c.declaraDocumentosExaminaveis &&
    c.discriminaResultados && c.mapaDaPartilha

/-- Source: DL 262/1986 [anexo] art. 157 n.º 4 (vigor 1900-01-01). Report and accounts go to a resolution of the members, who also name the depositary of the
books, documents and other records. -/
def deliberacaoCompleta157 (relatorioEContasSubmetidos depositarioDesignado : Bool) : Bool :=
  relatorioEContasSubmetidos && depositarioDesignado

/-- Source: DL 262/1986 [anexo] art. 157 n.º 4 (vigor 1900-01-01). Last day of the duty to keep the records: five years from `inicio`, a day that the text does
not fix. -/
def termoDaConservacao157 (inicio : Date) : Date := addMonths inicio 60

/-! ## CSC 161 — return to activity -/

structure Regresso161 where
  votosAFavor : Nat
  /-- Votes that the law or the contract requires to dissolve the company. -/
  votosExigidosParaDissolver : Nat
  /-- Higher majority set by the contract for the return, if any. -/
  maioriaSuperiorEstipulada : Option Nat
  outrosRequisitosCumpridos : Bool
  /-- Debts not yet paid under art. 154; cents. -/
  passivoPorLiquidar : Nat
  /-- Part of it whose holders expressly gave up repayment in the liquidation; only that part may remain unpaid. -/
  dispensado : Nat
  causaDeDissolucaoSubsiste : Bool
  /-- The resolution itself takes the steps needed to end that cause (n.º 4). -/
  tomaProvidenciasParaACessar : Bool
  saldoDeLiquidacao : Int
  /-- Share capital, after the reduction if there is one. -/
  capitalAposReducao : Int
  /-- The company was dissolved by the death of a member. -/
  dissolucaoPorMorte : Bool
  votoConcordanteDosSucessores : Bool

/-- Source: DL 262/1986 [anexo] art. 161 n.º 2 (vigor 1987-07-13). Votes: as many as for the dissolution, or the higher majority set for this purpose, with any
other requirement of the contract. -/
def votacaoSuficiente161 (r : Regresso161) : Bool :=
  decide (max r.votosExigidosParaDissolver (r.maioriaSuperiorEstipulada.getD 0) ≤ r.votosAFavor) && r.outrosRequisitosCumpridos

/-- Source: DL 262/1986 [anexo] art. 161 n.ºs 1, 2, 3, 4 (vigor 1987-07-13). Whether the members may end the liquidation and resume the activity: a) debts paid,
except those whose holders waive it; b) no cause of dissolution left, or steps taken to end it; c) balance not below the capital, after any
reduction; and, after a dissolution by death, also the agreement of the successors. -/
def podeDeliberar161 (r : Regresso161) : Bool :=
  votacaoSuficiente161 r &&
    decide (r.passivoPorLiquidar ≤ r.dispensado) &&
    (!r.causaDeDissolucaoSubsiste || r.tomaProvidenciasParaACessar) &&
    decide (r.capitalAposReducao ≤ r.saldoDeLiquidacao) &&
    (!r.dissolucaoPorMorte || r.votoConcordanteDosSucessores)

/-- Source: DL 262/1986 [anexo] art. 161 n.º 4 (vigor 1987-07-13). Day on which the resolution takes effect: in the cases of 142 n.º 1 a) and 464 n.º 3 (too few
members) only when the legal number has in fact been restored. -/
def eficacia161 (faltaDeSocios : Bool) (deliberacao : Date) (numeroReconstituido : Option Date) : Option Date :=
  if faltaDeSocios then numeroReconstituido.map fun d => if deliberacao ≤ d then d else deliberacao
  else some deliberacao

/-- Source: DL 262/1986 [anexo] art. 161 n.º 5 (vigor 1987-07-13). If the resolution comes after the division of the assets has started, the member whose share is
materially reduced against the one he had may withdraw and receives what the division would give him (cents). -/
def exoneracao161 (partilhaIniciada : Option Date) (deliberacao : Date) (participacaoRelevantementeReduzida : Bool)
    (parteNaPartilha : Cents) : Option Cents :=
  if (partilhaIniciada.any fun d => decide (d ≤ deliberacao)) && participacaoRelevantementeReduzida then some parteNaPartilha else none

end Law.Acts.DL_262_1986.P003
