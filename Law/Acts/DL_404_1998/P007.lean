import Law.Common
import Law.Prazos.Counting

/-!
# DL 404/1998 (split of ANA, E. P. into NAV, E. P. and ANA, S. A.): transitional rules, NAV statutes (anexo I),
# ANA statutes (anexo II)

## Articles formalized
* [decreto] art. 11 (statutes of ANA, S. A.: effects against third parties, 90-day registration period, amendments),
  17 (information to the ministers: 30 days before the annual general meeting; quarterly report of the fiscal único),
  18 (general meeting convened for the 10th business day after entry into force; holdover of the old organs),
  24 (title for registration, two signatories, fee and emolument exemptions, two-year window for capital increases,
  personal emoluments excluded, exemption from court costs), 25 (transitional allocation of the competences of the old
  ANA, E. P.; no removal from the public domain while litigation is pending), 26 (entry into force 30 days after
  publication, n.ºs 2-4 the next day; 15-day period for the preparatory measures; which minister approves which list).
* [anexo] (NAV statutes) art. 5 (board composition, odd size, three-year term, holdover), 6 (15 October / 30 November
  planning deadlines, favourable opinion for financing over 10 years), 9 (fortnightly meetings, quorum, no abstention,
  casting vote, veto with suspension and the 8-day lapse), 11 (conselho fiscal of 3 + 1 alternate, ROC outside it and
  registered at the CMVM, three-year terms, holdover), 12 (prior opinion on obligations above 5 % of net assets unless
  in the approved plan), 14 (tutelage authorization of loans and bonds), 21 (financial plans by 30 November with the
  opinion of the supervisory body), 22 (compulsory reserves; at least 10 % of results to the general reserve).
* [anexo2] (ANA S. A. statutes) art. 10 (remuneration committee of three, three-year term), 11 (three-year term
  counting the election year as complete; holdover), 12 (general meeting authorization above 10 % of share capital),
  21 (weekly board meetings, quorum, one representation per meeting, vote by letter only on urgent matters),
  23 (fiscal único: monthly examination; prior opinion above 10 % of share capital).

## Modelling choices and readings
* Days are `Date.toDays` numbers. Publication date 1998-12-18 is the date shown in the DB header of the act.
  Art. 26 n.º 1 "30 dias após a data da sua publicação": publication + 30 = 1999-01-17 (`entradaEmVigor`).
  Periods are counted nominally (start + n): the act gives no counting rule.
* "dia útil" (art. 18) is `Cal.biz` of `Law.Prazos` for an arbitrary calendar; the theorem holds for every calendar.
  The national calendar `pt` of that module encodes the current holiday list, not the 1998 one, so no concrete date
  is asserted for the 1999 meeting.
* Two years "contados desde" entry into force (art. 24 n.º 4): same day and month two years later.
* Judgment facts ("julgadas necessárias", "consideradas urgentes", "reputem contrárias à lei", the object of a court
  case) are `Bool` inputs.
* Art. 22 n.º 2: "não inferior a 10 % dos resultados": only a positive result produces an allocation (a loss cannot
  fund a reserve); amounts in cents, the minimum is kept exact (no rounding stated).
* Art. 9 n.º 5 "confirmação do acto": main reading is that the "acto" is the veto (n.º 6 speaks of "confirmação do
  veto"). Under that reading the text says nothing about a ministerial *rejection* of the veto within the 8 days: the
  suspension ends only by confirmation or by 8 days "sem que ... tenha emitido qualquer juízo"
  (`rejeicao_veto_nao_regulada`). We model the obvious outcome (rejection lifts the suspension) in `estadoDeliberacao`
  and record the literal gap as a note, since no one would read the deliberation as suspended forever.
* Annex II art. 21 n.º 2-3: whether a represented director counts as "presente" for the quorum is open;
  `quorum_leituras_diferem` gives the case where the two readings differ.

## Notes (not findings)
* Anexo art. 5 n.º 1: "até três vogais" with an odd number of members allows a board of the president alone
  (`board_sizes`), although the board is called "órgão colegial".
* Anexo art. 6 n.º 3 still requires the favourable opinion of the "comissão de fiscalização"; art. 11 (vigor
  2020-09-26) now has a conselho fiscal and a ROC. A stale organ name; art. 6 n.º 2 c) already says "órgão de
  fiscalização". Read as the conselho fiscal.
* Anexo arts. 6 n.º 3 and 14 d) VI both catch loans over 10 years: such a loan needs both the opinion and tutelage
  authorization (`emprestimo_longo_exige_ambos`); a short foreign-currency loan needs only the latter.
* Art. 24 n.º 3 exempts every act "para execução do disposto neste diploma"; a capital increase that is such an act is
  exempt even after the two-year window of n.º 4 (`aumento_execucao_sem_prazo`).
* Anexo art. 6 n.º 2 c) and art. 21 n.º 2 agree on 30 November.
* Annex II art. 23 d) covers every authorization of art. 12 n.º 2 e) (`parecer_cobre_autorizacao`).

## Findings
None.

## Left out
Art. 11 n.º 1 (approval of the statutes), art. 24 n.º 1 (title, refers to art. 7 n.º 3, outside the batch), the
lists of art. 26 n.º 3 (only their approving minister is encoded), the general competences of anexo art. 6 n.º 1-2,
12 n.º 1 a)-e), 12 n.º 2-4, 14 a)-c), d) I-V, VII-X (tutelage powers without a threshold; `TutelaAct` lists them as
needing authorization), annex II art. 12 n.º 1-2 a)-d), f), g) and art. 23 n.º 1, 2 b)-c) (competences only).
-/

namespace Law.Acts.DL_404_1998.P007

open Law Law.Prazos

/-! ## Decree: dates (art. 26, 11, 18) -/

/-- Publication date of DL 404/98 (DR n.º 291/1998, Série I-A, 1998-12-18, as in the DB header). -/
def publicacao : Date := ⟨1998, 12, 18⟩

/-- Source: DL 404/1998 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The diploma enters into force 30 days after
publication, except n.ºs 2-4, in force the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 30

/-- Source: DL 404/1998 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Day on which n.ºs 2 to 4 of art. 26 enter
into force (the day after publication). -/
def vigorNumeros2a4 : Date := publicacao.addDays 1

/-- Source: DL 404/1998 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Last day for the board of ANA, E. P. to adopt
the preparatory measures: 15 days from publication. -/
def prazoMedidas : Date := publicacao.addDays 15

/-- Source: DL 404/1998 [decreto] art. 26 n.º 2 (vigor 1900-01-01). The measures are timely iff adopted on or
before the 15th day after publication. -/
def medidasTempestivas (dia : Date) : Bool := decide (dia ≤ prazoMedidas)

/-- Lists and documents of art. 26 n.º 3. -/
inductive Alinea26 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Who approves. -/
inductive Aprovador | ministroEquipamento | despachoConjuntoFinancasEquipamento
  deriving DecidableEq, Repr

/-- Source: DL 404/1998 [decreto] art. 26 n.º 4 (vigor 1900-01-01). a) and c) are approved by the Minister of
Equipamento alone; b), d), e), f), g) by joint order with the Minister of Finance. -/
def aprovador : Alinea26 → Aprovador
  | .a | .c => .ministroEquipamento
  | _ => .despachoConjuntoFinancasEquipamento

theorem datas_concretas :
    entradaEmVigor = ⟨1999, 1, 17⟩ ∧ vigorNumeros2a4 = ⟨1998, 12, 19⟩ ∧ prazoMedidas = ⟨1999, 1, 2⟩ := by
  decide +kernel

/-- The 15-day period for the preparatory measures ends before the diploma itself is in force. -/
theorem medidas_antes_da_vigencia : prazoMedidas < entradaEmVigor := by decide +kernel

/-- Source: DL 404/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The statutes bind third parties from entry
into force, independently of registration; registration must be requested within the 90 following days. -/
def prazoRegisto : Date := entradaEmVigor.addDays 90

/-- Source: DL 404/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Effects against third parties on day `d`:
from entry into force, whether or not registered. -/
def efeitosTerceiros (d : Date) (_registado : Bool) : Bool := decide (entradaEmVigor ≤ d)

/-- Source: DL 404/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Registration request timely iff filed within
the 90 days after entry into force. -/
def registoTempestivo (pedido : Date) : Bool := decide (pedido ≤ prazoRegisto)

theorem prazoRegisto_valor : prazoRegisto = ⟨1999, 4, 17⟩ := by decide +kernel

/-- Source: DL 404/1998 [decreto] art. 11 n.º 3 (vigor 1900-01-01). An amendment of the statutes produces all its
effects when deliberated under the statutes in force, observing commercial law and this diploma, and reduced to
public deed, registered and published. -/
def alteracaoEficaz (deliberadaEstatutos observaLeiComercial observaDiploma escritura registo publicacao : Bool) :
    Bool :=
  deliberadaEstatutos && observaLeiComercial && observaDiploma && escritura && registo && publicacao

/-- Source: DL 404/1998 [decreto] art. 18 n.º 1 (vigor 1900-01-01). The general meeting of ANA, S. A. meets at the
seat at 15h on the 10th business day after entry into force (days as `toDays`, business days of calendar `C`). -/
def diaAssembleia (C : Cal) : Nat := addC C.biz entradaEmVigor.toDays 10

/-- Source: DL 404/1998 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Hour of the meeting. -/
def horaAssembleia : Nat := 15

/-- For every calendar the meeting falls at least 10 calendar days after entry into force. -/
theorem assembleia_pelo_menos_10_dias (C : Cal) : entradaEmVigor.toDays + 10 ≤ diaAssembleia C :=
  addC_ge _ _ _

/-- Source: DL 404/1998 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The members of the old conselho de gerência
and comissão de fiscalização stay in office until the new office holders take possession. -/
def orgaosAntigosEmFuncoes (dia : Nat) (posse : Option Nat) : Bool :=
  match posse with
  | none => true
  | some p => decide (dia < p)

/-! ## Decree art. 17: information to the ministers -/

/-- Source: DL 404/1998 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The board sends the management report, the
accounts and the other elements at least 30 days before the annual general meeting (days as numbers). -/
def informacaoTempestiva (envio assembleia : Nat) : Bool := decide (envio + 30 ≤ assembleia)

/-- Quarter (1-4) of a date. -/
def trimestre (t : Date) : Nat := (t.m + 2) / 3

/-- Source: DL 404/1998 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The fiscal único sends a report every quarter:
compliant for year `y` iff every quarter of `y` has a report. -/
def relatoriosTrimestraisCumpridos (envios : List Date) (y : Nat) : Bool :=
  [1, 2, 3, 4].all fun q => envios.any fun r => r.y == y && trimestre r == q

/-! ## Decree art. 24: registration and exemptions -/

/-- Source: DL 404/1998 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Registration acts on simple communication
signed by two board members of NAV, E. P. or of ANA, S. A. -/
def comunicacaoValida (assinaturasMesmoConselho : Nat) : Bool := decide (2 ≤ assinaturasMesmoConselho)

/-- Kinds of charge on a notarial or registration act. -/
inductive Encargo | taxa | emolumento | emolumentoPessoal | participacaoEmolumentar
  deriving DecidableEq, Repr

/-- Source: DL 404/1998 [decreto] art. 24 n.º 4 (vigor 1900-01-01). End of the two-year window for exempt
capital increases, counted from entry into force. -/
def fimJanelaAumentoCapital : Date := ⟨entradaEmVigor.y + 2, entradaEmVigor.m, entradaEmVigor.d⟩

/-- Source: DL 404/1998 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Acts for execution of the diploma are exempt
from fees and emoluments owed to national or local entities.
Source: DL 404/1998 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Acts on capital increases of ANA, S. A. are exempt
if the deed is executed within two years of entry into force.
Source: DL 404/1998 [decreto] art. 24 n.º 5 (vigor 1900-01-01). The exemption never covers personal emoluments nor
the emolument share of notaries, registrars and officers. -/
def isento (entidadeNacionalOuLocal actoExecucao aumentoCapital : Bool) (escritura : Date) (e : Encargo) : Bool :=
  entidadeNacionalOuLocal &&
  (e == .taxa || e == .emolumento) &&
  (actoExecucao || (aumentoCapital && decide (escritura ≤ fimJanelaAumentoCapital)))

theorem fimJanela_valor : fimJanelaAumentoCapital = ⟨2001, 1, 17⟩ := by decide +kernel

/-- Personal emoluments and the emolument share are never exempt. -/
theorem pessoais_nunca_isentos (n x a : Bool) (d : Date) :
    isento n x a d .emolumentoPessoal = false ∧ isento n x a d .participacaoEmolumentar = false := by
  cases n <;> cases x <;> cases a <;> simp [isento]

/-- A capital increase that is also an execution act stays exempt after the two-year window (n.º 3 has no
time limit). -/
theorem aumento_execucao_sem_prazo :
    isento true true true ⟨2001, 1, 18⟩ .taxa = true ∧ isento true false true ⟨2001, 1, 18⟩ .taxa = false := by
  decide +kernel

/-- Source: DL 404/1998 [decreto] art. 24 n.º 6 (vigor 1900-01-01). NAV, E. P. and ANA, S. A. are exempt from court
costs in cases pending against ANA, E. P. or brought against them, if the object is ownership of assets under their
management inherent to airport operation and air navigation services.
Source: DL 404/1998 [decreto] art. 24 n.º 7 (vigor 1900-01-01). The exemption extends to all procedural incidents. -/
def isentoCustas (parteNavOuAnaSA pendenteContraAnaEPouContraElas objetoTitularidadeBensExploracao : Bool) : Bool :=
  parteNavOuAnaSA && pendenteContraAnaEPouContraElas && objetoTitularidadeBensExploracao

/-- Source: DL 404/1998 [decreto] art. 24 n.º 7 (vigor 1900-01-01). Bank guarantees given by ANA, E. P. for
preparos are released immediately when the case is exempt. -/
def libertarFianca (parte pendente objeto : Bool) : Bool := isentoCustas parte pendente objeto

/-! ## Decree art. 25: transitional competences -/

/-- Paragraphs a) to f) of n.º 6 of art. 3 of DL 246/79 as referred to in art. 25. -/
inductive Comp | a | b | c | d | e | f
  deriving DecidableEq, Repr

inductive Dominio | navegacaoAerea | aeroportuario
  deriving DecidableEq, Repr

inductive Entidade | navEP | anaSA | inac
  deriving DecidableEq, Repr

/-- Source: DL 404/1998 [decreto] art. 25 n.º 1 (vigor 1999-05-31). Until the transfer to INAC is complete,
a)-d) go to NAV for air-navigation systems and infrastructure and to ANA, S. A. for airport infrastructure; e) and f)
go to NAV. After the transfer, INAC. -/
def titular (transferenciaConcluida : Bool) (comp : Comp) (dom : Dominio) : Entidade :=
  if transferenciaConcluida then .inac else
  match comp, dom with
  | .e, _ | .f, _ => .navEP
  | _, .navegacaoAerea => .navEP
  | _, .aeroportuario => .anaSA

/-- Before the transfer ANA, S. A. never holds e) or f). -/
theorem anaSA_sem_e_f (dom : Dominio) : titular false .e dom = .navEP ∧ titular false .f dom = .navEP := by
  cases dom <;> decide

/-- Source: DL 404/1998 [decreto] art. 25 n.º 2 (vigor 1999-05-31). Public-domain airport assets with a title
dispute pending at entry into force cannot be removed from the public domain until final resolution. -/
def podeDesafetar (litigioPendenteNaVigencia resolvidoDefinitivamente : Bool) : Bool :=
  !litigioPendenteNaVigencia || resolvidoDefinitivamente

/-! ## Anexo I (NAV statutes) art. 5: board -/

/-- Source: DL 404/1998 [anexo] art. 5 n.º 1 (vigor 2025-04-05). President plus up to three vogais, optionally a
vice-president, with an odd number of members. -/
def conselhoValido (vicePresidente : Bool) (vogais : Nat) : Bool :=
  let n := 1 + (if vicePresidente then 1 else 0) + vogais
  decide (vogais ≤ 3) && n % 2 == 1

def tamanho (vp : Bool) (vogais : Nat) : Nat := 1 + (if vp then 1 else 0) + vogais

/-- The valid boards have 1, 3 or 5 members; a one-member board (president alone) is allowed. -/
theorem board_sizes (vp : Bool) (v : Nat) (h : conselhoValido vp v = true) :
    tamanho vp v = 1 ∨ tamanho vp v = 3 ∨ tamanho vp v = 5 := by
  cases vp <;> simp [conselhoValido, tamanho] at h ⊢ <;> omega

theorem presidente_sozinho : conselhoValido false 0 = true := by decide

/-- Source: DL 404/1998 [anexo] art. 5 n.º 3 (vigor 2025-04-05). Three-year renewable term; members stay until
effectively replaced. In office on day `d` (dates) if within the term or not yet replaced. -/
def emFuncoesCA (inicio d : Date) (substituicao : Option Date) : Bool :=
  let fim : Date := ⟨inicio.y + 3, inicio.m, inicio.d⟩
  decide (inicio ≤ d) &&
  (decide (d < fim) || match substituicao with
    | none => true
    | some s => decide (d < s))

/-! ## Anexo I art. 6, 14, 12, 21: planning and financing controls -/

/-- Source: DL 404/1998 [anexo] art. 6 n.º 2 c) (vigor 2003-04-17). Draft activity plan and operating budget to
the supervisory body by 15 October; with its opinion to the ministers by 30 November. -/
def planoTempestivo (y : Nat) (aoFiscal aosMinistros : Date) : Bool :=
  decide (aoFiscal ≤ ⟨y, 10, 15⟩) && decide (aosMinistros ≤ ⟨y, 11, 30⟩)

/-- Source: DL 404/1998 [anexo] art. 21 n.º 2 (vigor 2003-04-17). Financial plans go to the Minister of Finance
and the sector minister, with the opinion of the supervisory body, by 30 November. -/
def planoFinanceiroTempestivo (y : Nat) (envio : Date) (comParecer : Bool) : Bool :=
  comParecer && decide (envio ≤ ⟨y, 11, 30⟩)

/-- Same 30 November deadline in art. 6 n.º 2 c) and art. 21 n.º 2. -/
theorem prazos_novembro_coincidem (y : Nat) (d : Date) (h : planoTempestivo y ⟨y, 1, 1⟩ d = true) :
    planoFinanceiroTempestivo y d true = true := by
  simp [planoTempestivo, planoFinanceiroTempestivo] at h ⊢; exact h.2

/-- A financing operation. Term in months. -/
structure Financiamento where
  prazoMeses : Nat
  moedaEstrangeira : Bool
  emissaoObrigacoes : Bool
  deriving Repr

/-- Source: DL 404/1998 [anexo] art. 6 n.º 3 (vigor 2003-04-17). The board needs a favourable opinion of the
supervisory body to bind the company by any internal or external financing for more than 10 years. -/
def exigeParecerFavoravel (f : Financiamento) : Bool := decide (120 < f.prazoMeses)

/-- Source: DL 404/1998 [anexo] art. 14 d) VI) (vigor 2003-04-17). Tutelage authorization for loans in legal
tender for more than 10 years, any loan in foreign currency, and any bond issue. -/
def exigeAutorizacaoTutela (f : Financiamento) : Bool :=
  decide (120 < f.prazoMeses) || f.moedaEstrangeira || f.emissaoObrigacoes

theorem emprestimo_longo_exige_ambos (f : Financiamento) (h : exigeParecerFavoravel f = true) :
    exigeAutorizacaoTutela f = true := by
  simp [exigeParecerFavoravel, exigeAutorizacaoTutela] at h ⊢; omega

theorem curto_estrangeiro_so_tutela :
    exigeAutorizacaoTutela ⟨12, true, false⟩ = true ∧ exigeParecerFavoravel ⟨12, true, false⟩ = false := by
  decide

/-- Acts subject to tutelage authorization or approval. -/
inductive TutelaAct
  | planosInvestimento | orcamentos | prestacaoContas | taxasAeronauticas | politicaPrecos
  | emprestimo (f : Financiamento) | reavaliacaoAtivo | dotacoesOE | contratosPrograma | outrosLegais

/-- Source: DL 404/1998 [anexo] art. 14 d) (vigor 2003-04-17). Which acts need authorization/approval of the
Minister of Finance and the sector minister (VI only above its thresholds). -/
def precisaTutela : TutelaAct → Bool
  | .emprestimo f => exigeAutorizacaoTutela f
  | _ => true

/-- Source: DL 404/1998 [anexo] art. 12 n.º 1 f) (vigor 2020-09-26). Prior opinion of the conselho fiscal for
financing or acts creating obligations above 5 % of net assets, unless approved in the activity plan and budget
(amounts in cents; 5 % = 5000 milli-percent). -/
def exigeParecerPrevioCF (obrigacao ativoLiquido : Cents) (aprovadoNoPlano : Bool) : Bool :=
  !aprovadoNoPlano && decide (obrigacao * 100000 > ativoLiquido * 5000)

/-- Source: DL 404/1998 [anexo] art. 11 n.º 1 (vigor 2020-09-26). Supervision by a conselho fiscal and a ROC (or
SROC) that is not a member of it, chosen among auditors registered at the CMVM.
Source: DL 404/1998 [anexo] art. 11 n.º 2 (vigor 2020-09-26). Three effective members, one the president, and
one alternate. -/
def fiscalizacaoValida (efetivos suplentes : Nat) (presidenteEntreEfetivos rocMembroCF rocRegistadoCMVM : Bool) :
    Bool :=
  efetivos == 3 && suplentes == 1 && presidenteEntreEfetivos && !rocMembroCF && rocRegistadoCMVM

/-- Source: DL 404/1998 [anexo] art. 11 n.º 3 (vigor 2020-09-26). Members of the conselho fiscal: three-year term.
Source: DL 404/1998 [anexo] art. 11 n.º 4 (vigor 2020-09-26). ROC: three-year term.
Source: DL 404/1998 [anexo] art. 11 n.º 5 (vigor 2020-09-26). When the term ends, office holders remain until
successors are designated. -/
def emFuncoesFiscal (inicio d : Date) (designacaoSubstituto : Option Date) : Bool :=
  let fim : Date := ⟨inicio.y + 3, inicio.m, inicio.d⟩
  decide (inicio ≤ d) &&
  (decide (d < fim) || match designacaoSubstituto with
    | none => true
    | some s => decide (d < s))

/-! ## Anexo I art. 9: board meetings, votes, veto -/

/-- Source: DL 404/1998 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Ordinary meetings at least fortnightly: no gap
of more than 15 days between consecutive ordinary meetings (days as numbers, list in order). -/
def periodicidadeCumprida : List Nat → Bool
  | a :: b :: r => decide (b ≤ a + 15) && periodicidadeCumprida (b :: r)
  | _ => true

/-- Source: DL 404/1998 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Valid deliberation requires the presence of a
majority of the members; no abstention, no vote by correspondence or proxy. -/
def deliberacaoValidaNAV (membros presentes abstencoes votosCorrespondenciaOuProcuracao : Nat) : Bool :=
  decide (2 * presentes > membros) && abstencoes == 0 && votosCorrespondenciaOuProcuracao == 0

/-- Source: DL 404/1998 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Outcome of a vote: majority wins; a tie is
decided by the president's casting vote. -/
def aprovada (aFavor contra : Nat) (presidenteAFavor : Bool) : Bool :=
  decide (aFavor > contra) || (aFavor == contra && presidenteAFavor)

/-- Ministerial reaction to a veto. -/
inductive Reacao | confirmaVeto | rejeitaVeto
  deriving DecidableEq, Repr

inductive Estado | executoria | suspensa | ineficaz
  deriving DecidableEq, Repr

/-- Source: DL 404/1998 [anexo] art. 9 n.º 4 (vigor 1900-01-01). A veto suspends the deliberation until the
minister pronounces.
Source: DL 404/1998 [anexo] art. 9 n.º 5 (vigor 1900-01-01). The suspension ends with the minister's confirmation
or after 8 days from his knowledge without any judgment.
Source: DL 404/1998 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Confirmation of the veto makes the deliberation
ineffective. A rejection (not regulated literally) is taken to lift the suspension. -/
def estadoDeliberacao (vetada : Bool) (conhecimento dia : Nat) (reacao : Option (Reacao × Nat)) : Estado :=
  if !vetada then .executoria else
  match reacao with
  | some (.confirmaVeto, t) => if t ≤ conhecimento + 8 ∧ t ≤ dia then .ineficaz
      else if dia > conhecimento + 8 then .executoria else .suspensa
  | some (.rejeitaVeto, t) => if t ≤ dia ∨ dia > conhecimento + 8 then .executoria else .suspensa
  | none => if dia > conhecimento + 8 then .executoria else .suspensa

/-- Literal n.º 5 (only confirmation or silence ends the suspension). -/
def suspensaoTerminaLiteral (conhecimento dia : Nat) (reacao : Option (Reacao × Nat)) : Bool :=
  match reacao with
  | some (.confirmaVeto, t) => decide (t ≤ dia)
  | some (.rejeitaVeto, _) => false
  | none => decide (dia > conhecimento + 8)

/-- Read literally, a rejection of the veto within the 8 days never ends the suspension. -/
theorem rejeicao_veto_nao_regulada (k d : Nat) : suspensaoTerminaLiteral k d (some (.rejeitaVeto, k)) = false := rfl

/-- Silence for 8 days makes a vetoed deliberation executable; a confirmation in time makes it ineffective. -/
theorem veto_desfechos (k : Nat) :
    estadoDeliberacao true k (k + 9) none = .executoria ∧
    estadoDeliberacao true k (k + 8) none = .suspensa ∧
    estadoDeliberacao true k (k + 9) (some (.confirmaVeto, k + 3)) = .ineficaz := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [estadoDeliberacao]

/-! ## Anexo I art. 22: reserves -/

/-- Source: DL 404/1998 [anexo] art. 22 n.º 1 (vigor 1900-01-01). General reserve, investment reserve and social
fund are compulsory. -/
def reservasObrigatoriasConstituidas (geral investimentos fundoSocial : Bool) : Bool :=
  geral && investimentos && fundoSocial

/-- Source: DL 404/1998 [anexo] art. 22 n.º 2 (vigor 1900-01-01). At least 10 % of each year's result goes to the
general reserve; in units of 10⁻⁵ cent (`scaled`), zero for a loss. -/
def minimoReservaGeral (resultado : Cents) : Int := if resultado > 0 then scaled resultado 10000 else 0

/-- Source: DL 404/1998 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Allocation `afetacao` (cents) is sufficient. -/
def afetacaoSuficiente (resultado afetacao : Cents) : Bool :=
  decide (afetacao * 100000 ≥ minimoReservaGeral resultado)

theorem minimo_monotono (r s : Cents) (h : r ≤ s) : minimoReservaGeral r ≤ minimoReservaGeral s := by
  unfold minimoReservaGeral scaled; unfold Cents at *; split <;> split <;> omega

/-- Source: DL 404/1998 [anexo] art. 22 n.º 3 (vigor 1900-01-01). The general reserve may cover losses of the year:
amount usable is at most the reserve balance. -/
def coberturaPrejuizo (saldoReserva prejuizo : Cents) : Cents := min saldoReserva (max prejuizo 0)

/-! ## Anexo II (ANA, S. A. statutes) -/

/-- Source: DL 404/1998 [anexo2] art. 10 (vigor 1900-01-01). Optional remuneration committee: three members elected
for three years, re-electable. -/
def comissaoRemuneracoesValida (membros mandatoAnos : Nat) : Bool := membros == 3 && mandatoAnos == 3

/-- Source: DL 404/1998 [anexo2] art. 11 n.º 1 (vigor 1900-01-01). Three-year renewable term, the calendar year of
election counting as complete: the term ends on 31 December of year `eleicao + 2`. -/
def ultimoAnoMandato (anoEleicao : Nat) : Nat := anoEleicao + 2

/-- Source: DL 404/1998 [anexo2] art. 11 n.º 2 (vigor 1900-01-01). After the term, members stay until new
elections. -/
def emFuncoesSA (eleicao d : Date) (novaEleicao : Option Date) : Bool :=
  decide (eleicao ≤ d) &&
  (decide (d.y ≤ ultimoAnoMandato eleicao.y) || match novaEleicao with
    | none => true
    | some s => decide (d < s))

/-- Elected on 31 December 1999, the elected term ends on 31 December 2001: 731 days instead of about three years. -/
theorem mandato_eleito_dezembro :
    (Date.toDays ⟨2001, 12, 31⟩ - Date.toDays ⟨1999, 12, 31⟩) = 731 := by decide +kernel

/-- Source: DL 404/1998 [anexo2] art. 12 n.º 2 e) (vigor 1900-01-01). General meeting authorization, with prior
opinion of the fiscal único, for acquisition, sale or encumbrance of real estate and investments above 10 % of share
capital (cents). -/
def exigeAutorizacaoAG (valor capitalSocial : Cents) : Bool := decide (valor * 10 > capitalSocial)

/-- Source: DL 404/1998 [anexo2] art. 23 n.º 2 d) (vigor 1900-01-01). Prior opinion of the fiscal único on the
deliberations of art. 12 n.º 2 e), and on award of works and acquisition of goods and services above 10 % of share
capital, whatever the procurement regime. -/
def exigeParecerFiscalUnico (deliberacao12e adjudicacao : Bool) (valor capitalSocial : Cents) : Bool :=
  (deliberacao12e && exigeAutorizacaoAG valor capitalSocial) ||
  (adjudicacao && decide (valor * 10 > capitalSocial))

theorem parecer_cobre_autorizacao (v c : Cents) (h : exigeAutorizacaoAG v c = true) :
    exigeParecerFiscalUnico true false v c = true := by
  simp [exigeParecerFiscalUnico, h]

/-- Exactly 10 % of share capital does not trigger either rule ("superior a"). -/
theorem dez_por_cento_exato (c : Cents) :
    exigeAutorizacaoAG c (10 * c) = false := by
  unfold exigeAutorizacaoAG; unfold Cents at *; simp; omega

/-- Source: DL 404/1998 [anexo2] art. 23 n.º 2 a) (vigor 1900-01-01). The fiscal único examines the books at least
once a month: every calendar month of year `y` has an examination. -/
def exameMensalCumprido (exames : List Date) (y : Nat) : Bool :=
  (List.range 12).all fun i => exames.any fun e => e.y == y && e.m == i + 1

/-- Source: DL 404/1998 [anexo2] art. 21 n.º 1 (vigor 1900-01-01). Weekly meetings: no gap over 7 days. -/
def reunioesSemanais : List Nat → Bool
  | a :: b :: r => decide (b ≤ a + 7) && reunioesSemanais (b :: r)
  | _ => true

/-- Source: DL 404/1998 [anexo2] art. 21 n.º 1 (vigor 1900-01-01). Extraordinary meeting when convened by the
president at the request of two directors or of the fiscal único. -/
def convocacaoExtraordinariaDevida (pedidosAdministradores : Nat) (pedidoFiscalUnico : Bool) : Bool :=
  decide (2 ≤ pedidosAdministradores) || pedidoFiscalUnico

/-- Source: DL 404/1998 [anexo2] art. 21 n.º 2 (vigor 1900-01-01). No deliberation without a majority of members
present, none of whom may abstain.
Source: DL 404/1998 [anexo2] art. 21 n.º 3 (vigor 1900-01-01). At most one director represented per meeting.
Source: DL 404/1998 [anexo2] art. 21 n.º 4 (vigor 1900-01-01). Vote by letter to the president only for
deliberations he considers urgent. `representadoContaPresente` selects the quorum reading. -/
def deliberacaoValidaSA (representadoContaPresente : Bool)
    (membros presentes representados votosCarta abstencoes : Nat) (urgente : Bool) : Bool :=
  let quorum := if representadoContaPresente then presentes + representados else presentes
  decide (2 * quorum > membros) && decide (representados ≤ 1) && abstencoes == 0 &&
  (votosCarta == 0 || urgente)

theorem quorum_leituras_diferem :
    deliberacaoValidaSA true 5 2 1 0 0 false = true ∧ deliberacaoValidaSA false 5 2 1 0 0 false = false := by
  decide

theorem duas_representacoes_invalidas (r : Bool) (m p c a : Nat) (u : Bool) :
    deliberacaoValidaSA r m p 2 c a u = false := by
  simp [deliberacaoValidaSA]

end Law.Acts.DL_404_1998.P007
