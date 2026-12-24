import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): general part, arts. 3 to 77

## Articles formalized
3 (personal law, transfer of the seat), 4 (companies active in Portugal), 9 (contents of the contract), 18 (registration),
19 (assumption of earlier transactions), 28 (contributions in kind), 29 (purchases from shareholders), 31 (distributions),
44 (action for nullity), 49 (notice to the partner), 57 (void resolutions), 58 and 59 (voidable resolutions), 63 (minutes),
65, 65-A, 67, 68 (accounts), 66-B (non-financial statement), 72, 74 to 77 (liability of the managers).

## Modelling choices and readings
* Money is in cents; shares of capital are compared by cross-multiplication. Periods in months or
  years end on the corresponding day (`Law.Prazos.addMonths`); a period of `n` days after day `d`
  has `d + n` as last day. "Oito dias" (31, 63, 68) and "quinze dias" (18, 28, 59) are counted as
  such; the Código Civil, art. 279 d), treats them as one and two weeks, which end one day
  earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in the
  waiting time of 44, in the durations of 4, 28 n.º 2, 29 and 65-A, nor in the notice periods of 28
  and 63 n.º 6.
* 31 n.º 3, 44, 49, 59 n.º 2 and 3, 68 n.º 2 and 75: the request or action is an act in court, so
  the judicial holidays count as Sundays and the end passes them (Código Civil, art. 279 e),
  second part; `passaFimEmJuizo`). In the other reading an action can be filed during the judicial
  holidays, so they are not like Sundays and the end passes only Sundays and holidays.
* 18 n.º 3: the periods of the commercial registry are continuous, and an end on a Saturday passes
  too (Código do Registo Predial, art. 155 n.º 2 and 3, through the Código do Registo Comercial,
  art. 115; `passaFimNoRegisto`).
* "Antes de decorridos n dias": day `d + n` is still inside the period.
* 3 n.º 5: the 75% is measured on all the votes corresponding to the capital, not on the votes cast.
* 18 n.º 3: a partner may always file the copy, and the notary too after a public deed. In the other
  reading the text divides the task, and after a public deed only the notary files it. The 15 days
  are a condition of the conversion here; the text says only that the copy must be filed in them.
* 18 n.º 5: a company formed with public subscription can only use the ordinary registration.
* 19 n.º 2: the notice to the counterparty within 90 days is treated as a condition; the text only says it is due.
  n.º 4 bars obligations only, as written, and prevails over n.ºs 1 and 2.
* 28 n.º 3: for shares without par value the statement of e) takes the place of the one of d).
* 29 n.º 1 b): the value adds up the purchases of all the periods of c), although the text speaks of
  "o período referido"; the other reading adds up each period apart.
* 29 n.º 3 excludes only the founder who sells; another shareholder who sells is excluded by 384 n.º 6 d).
* 44 n.º 2: "a todo o tempo" may release the Ministério Público only from the three years, or also from the 90 days for
  curing the defect; both readings are kept (`LeituraMP44`).
* 57 n.º 2: the two months are counted from the meeting where the nullity was made known (the text gives no start). The
  duty arises if neither event happened; `leituras57` gives the cases where the literal "ou" differs.
* 59 n.º 2 and 3: the starting points only fix the count, so an action brought before them is in
  time.
* 59 n.º 3: `Leitura59` keeps two readings, an additional option ("pode") or a period that replaces n.º 2.
* 63 n.º 3: the majority is by heads. n.º 6: the five business days use the calendar of `Law.Prazos`
  and count back from the meeting: five from the day of delivery, which counts, to its eve.
* 65-A: the duration runs from the first day to the last day of the financial year, both included.
* 65-A and 9 n.º 1 i) refer to art. 7 of the IRC code, now about gambling income. This is not a finding: DL 198/2001
  art. 2 moves such references to the corresponding provision, today art. 8 of Lei 2/2014 [anexo].
* 66-B n.º 11 b) fixes the limits of DL 158/2009 art. 9 n.º 3 in the wording of 2015. The DB has only the wording in force
  since 2025, so the limits are parameters. The average number of workers is in hundredths.
* 67: the two months run from the end of the period of 65 n.º 5, already passed.
* 72 n.º 3 releases who took no part or was outvoted; who abstained did neither, so stays liable.
* 72: the defences of n.º 1 (no fault) and n.º 2 (business judgment) also protect the manager who failed to oppose (n.º 4).
* 74 n.º 2: a vote cast by a possible defendant makes the resolution invalid here (the text only says they may not vote);
  the majority needed to approve the resolution is in other articles and is an input; the 10% is measured on
  the whole share capital, as written.

## Findings
* `lacuna29`, `lacuna29_assuncao`: 29 n.º 1 c) lists contracts before the signature of the company's contract,
  simultaneous with it, or in the two years after registration. Literally it omits the time between signature and
  registration, although 19 can make the company assume such a purchase.
* `secreto59_ausente`, `secreto59_fora_da_ordem`: 59 n.º 6 says that after a secret vote "apenas" those who recorded a
  vote against count as not having voted with the winning side. Literally a partner who was absent or abstained can never
  bring the action, even where n.º 2 c) gives a period to a partner who learned of the resolution later.

## Left out
The special rules on accounts and minutes in other articles ("salvo casos particulares previstos na lei"), which are
inputs where they matter, and the text of the documents themselves.
-/

namespace Law.Acts.DL_262_1986.P001

open Law Law.Prazos
open Law.Societario.CSC (lda265 saQualified saMinCapitalE)

/-! ## Helpers -/

/-- The end of a period for an act in court, passed from a Sunday, a holiday or a day of the
judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaFimEmJuizo (fim : Date) : Date := Date.ofDays (ccEndJuizo calendario fim.toDays 0)

/-- The end of a period of the commercial registry, passed from a Saturday, Sunday or holiday to the
next working day. Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), through DL
403/1986 [anexo] art. 115 (vigor 1990-01-01). -/
def passaFimNoRegisto (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- `x` is inside the period from `ini` to `fim`, both included. -/
def noPrazo (ini fim x : Date) : Bool := decide (ini ≤ x) && decide (x ≤ fim)

/-- The event happened on or before `t`. -/
def ocorridoAte (x : Option Date) (t : Date) : Bool := x.any fun d => decide (d ≤ t)

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- `parte` is at least `pct` per cent of `total`. -/
def peloMenosPct (parte total pct : Int) : Bool := decide (total * pct ≤ parte * 100)

/-! ## CSC 3 — personal law and transfer of the seat -/

inductive Estado | portugal | outro (n : Nat)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 3 n.º 1 (vigor 2006-06-30). The personal law is the law of the State of the main
and effective seat of the administration, wherever the statutory seat is. -/
def leiPessoal (sedeEfectiva _sedeEstatutaria : Estado) : Estado := sedeEfectiva

/-- Source: DL 262/1986 [anexo] art. 3 n.º 1, second sentence (vigor 2006-06-30). Whether the company may invoke its
personal law against third parties: not if its statutory seat is in Portugal and that law is foreign. -/
def podeOporLeiPessoalATerceiros (sedeEfectiva sedeEstatutaria : Estado) : Bool :=
  !(decide (sedeEstatutaria = .portugal) && decide (leiPessoal sedeEfectiva sedeEstatutaria ≠ .portugal))

/-- What a company that moves its effective seat to Portugal keeps and owes. -/
structure EntradaEmPortugal where
  mantemPersonalidade : Bool
  deveConformarContrato : Bool
  representanteDeveRegistarContrato : Bool
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 3 n.ºs 2 e 3 (vigor 2006-06-30). Transfer of the effective seat to Portugal:
personality is kept if the former law agrees; the contract must be adapted and registered by a representative. -/
def transferenciaParaPortugal (leiAnteriorConvem : Bool) : EntradaEmPortugal := ⟨leiAnteriorConvem, true, true⟩

/-- Source: DL 262/1986 [anexo] art. 3 n.º 4 (vigor 2006-06-30). A company with its effective seat in Portugal may
move it abroad and keep its personality if the law of that country agrees. -/
def saidaMantemPersonalidade (sedeEfectiva : Estado) (leiDoDestinoConvem : Bool) : Bool :=
  decide (sedeEfectiva = .portugal) && leiDoDestinoConvem

/-- The floor of 3 n.º 5: at least 75% of the votes corresponding to the share capital. -/
def piso3 (votosAFavor votosDoCapital : Int) : Prop := 75 * votosDoCapital ≤ 100 * votosAFavor

instance (a b : Int) : Decidable (piso3 a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DL 262/1986 [anexo] art. 3 n.º 5, first sentence (vigor 2006-06-30). The resolution to transfer the seat
abroad needs the requirements for amending the contract and, in any case, the 75% floor. -/
def deliberacaoSaidaValida (requisitosDeAlteracao : Bool) (votosAFavor votosDoCapital : Int) : Bool :=
  requisitosDeAlteracao && decide (piso3 votosAFavor votosDoCapital)

/-- Source: DL 262/1986 [anexo] art. 3 n.º 5, second sentence (vigor 2006-06-30). A partner who
did not vote in favour (against, abstained or absent) may withdraw by notifying the company within
60 days of the publication. A notice given after the resolution and before its publication is in
time. -/
def exoneracaoPelaSaida (votouAFavor : Bool) (deliberacao publicacao notificacao : Date) : Bool :=
  !votouAFavor && noPrazo deliberacao (passaFim (publicacao.addDays 60)) notificacao

/-- Resolution of 1 September 2026, published on the 2nd: day 60 is Sunday 1 November, so the notice
of the Monday is in time and that of the Tuesday is not. Published on the 15th, a notice of the 10th
is in time. -/
example :
    exoneracaoPelaSaida false ⟨2026, 9, 1⟩ ⟨2026, 9, 2⟩ ⟨2026, 11, 2⟩ = true ∧
    exoneracaoPelaSaida false ⟨2026, 9, 1⟩ ⟨2026, 9, 2⟩ ⟨2026, 11, 3⟩ = false ∧
    exoneracaoPelaSaida false ⟨2026, 9, 1⟩ ⟨2026, 9, 15⟩ ⟨2026, 9, 10⟩ = true := by
  decide +kernel

/-- In a sociedade por quotas the floor adds nothing: it equals the three quarters of art. 265 n.º 1. -/
theorem piso3_quotas (favor total : Int) : piso3 favor total ↔ lda265 favor total := by
  unfold piso3 lda265; omega

/-- In a sociedade anónima the floor bites on first and second call: two thirds of a one-third quorum, or one vote on
second call, amend the contract but do not move the seat. -/
theorem piso3_anonimas :
    (saQualified false 90 30 20 10 ∧ ¬ piso3 20 90) ∧ (saQualified true 100 1 1 0 ∧ ¬ piso3 1 100) := by decide

/-! ## CSC 4 — companies with activity in Portugal -/

structure Actividade4 where
  sedeEfectivaEmPortugal : Bool
  inicio : Date
  /-- last intended day of activity in Portugal; `none` if open-ended -/
  ultimoDia : Option Date
  /-- activity under the freedom to provide services (Directiva 2006/123/CE) -/
  livrePrestacaoDeServicos : Bool
  representacaoPermanente : Bool
  registoComercialCumprido : Bool

/-- More than one year: the activity goes on at least until the anniversary of its first day. -/
def maisDeUmAno (inicio : Date) (ultimoDia : Option Date) : Bool :=
  ultimoDia.all fun u => decide (addMonths inicio 12 ≤ u)

/-- Source: DL 262/1986 [anexo] art. 4 n.ºs 1 e 4 (vigor 2010-05-24). Duty to set up a permanent representation and to
comply with the commercial registration rules; none under the freedom to provide services. -/
def deveInstituirRepresentacao (a : Actividade4) : Bool :=
  !a.sedeEfectivaEmPortugal && maisDeUmAno a.inicio a.ultimoDia && !a.livrePrestacaoDeServicos

/-- Breach of art. 4 n.º 1: either half of the duty is missing. -/
def incumprimento4 (a : Actividade4) : Bool :=
  deveInstituirRepresentacao a && !(a.representacaoPermanente && a.registoComercialCumprido)

inductive Responsavel4 | sociedade | quemPraticouOsActos | gerentesOuAdministradores
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 4 n.º 2 (vigor 2010-05-24). Who answers, jointly, for acts done in the company's
name in Portugal: the company always, the others because of the breach. -/
def respondem4 (a : Actividade4) : List Responsavel4 :=
  if incumprimento4 a then [.sociedade, .quemPraticouOsActos, .gerentesOuAdministradores] else [.sociedade]

inductive Requerente4 | interessado | ministerioPublico | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 4 n.º 3 (vigor 2010-05-24). On request of an interested person or the Ministério
Público the court may order the activity to stop and liquidate the assets in Portugal. -/
def tribunalPodeOrdenarCessacao (a : Actividade4) (r : Requerente4) : Bool :=
  incumprimento4 a && decide (r ≠ .outro)

/-! ## CSC 9 — contents of the contract -/

inductive Tipo | nomeColectivo | quotas | anonima | comanditaSimples | comanditaPorAccoes
  deriving DecidableEq

inductive Entrada9 | dinheiro | bens (descritos valoresEspecificados : Bool) | industria
  deriving DecidableEq

structure Socio9 where
  nomeEIdentificacao : Bool
  quotaDeCapitalIndicada : Bool
  naturezaDaEntradaIndicada : Bool
  pagamentosPorContaIndicados : Bool
  entradas : List Entrada9

structure Contrato9 where
  tipo : Tipo
  tipoIndicado : Bool
  fundadores : List Socio9
  firma : Bool
  objecto : Bool
  sede : Bool
  capitalIndicado : Bool
  exercicioCoincideComAnoCivil : Bool
  /-- closing date stated for a financial year that is not the calendar year -/
  encerramento : Option Date

def soIndustria (s : Socio9) : Bool := !s.entradas.isEmpty && s.entradas.all fun e => decide (e = .industria)

/-- Source: DL 262/1986 [anexo] art. 9 n.º 1 f) (vigor 1996-01-08). The share capital must be stated, except in a
sociedade em nome colectivo where all the partners contribute only their work. -/
def capitalObrigatorio (c : Contrato9) : Bool :=
  !(decide (c.tipo = .nomeColectivo) && c.fundadores.all soIndustria)

/-- g): share of capital, nature of the contribution and payments on account. -/
def cumpreG (s : Socio9) : Bool :=
  s.quotaDeCapitalIndicada && s.naturezaDaEntradaIndicada && s.pagamentosPorContaIndicados

/-- h): contributions other than money are described and their values specified. -/
def cumpreH (s : Socio9) : Bool :=
  s.entradas.all fun e => match e with | .bens d v => d && v | _ => true

/-- Last day of a calendar month. -/
def ultimoDiaDoMes (t : Date) : Bool := t.valid && decide (t.d = Date.daysInMonth t.y t.m)

/-- Source: DL 262/1986 [anexo] art. 9 n.º 1 i) (vigor 1996-01-08). A financial year different from the calendar year
needs a stated closing date, on the last day of a calendar month (without prejudice to the IRC code). -/
def cumpreI (c : Contrato9) : Bool :=
  c.exercicioCoincideComAnoCivil || c.encerramento.any ultimoDiaDoMes

/-- Source: DL 262/1986 [anexo] art. 9 n.º 1 (vigor 1996-01-08). The contract has every element of
a) to i), with at least one founder. -/
def contratoCompleto (c : Contrato9) : Bool :=
  !c.fundadores.isEmpty && c.fundadores.all (·.nomeEIdentificacao) && c.tipoIndicado &&
  c.firma && c.objecto && c.sede &&
  (!capitalObrigatorio c || c.capitalIndicado) && c.fundadores.all cumpreG && c.fundadores.all cumpreH && cumpreI c

/-- Source: DL 262/1986 [anexo] art. 9 n.º 2 (vigor 1996-01-08). Clauses on contributions in kind are ineffective unless
they meet g) and h). -/
def clausulaEntradaEmEspecieEficaz (s : Socio9) : Bool := cumpreG s && cumpreH s

inductive Via9 | contrato | deliberacaoDosSocios
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 9 n.º 3 (vigor 1996-01-08). Default rules may be displaced by the contract only,
unless the contract expressly allows it by resolution of the partners. -/
def podeDerrogar (preceitoDispositivo contratoAdmiteDeliberacao : Bool) : Via9 → Bool
  | .contrato => preceitoDispositivo
  | .deliberacaoDosSocios => preceitoDispositivo && contratoAdmiteDeliberacao

/-- A closing date fixed at 28 February meets i) in every year except leap years. -/
theorem encerramento_28_fevereiro (y : Nat) : ultimoDiaDoMes ⟨y, 2, 28⟩ = !Date.isLeap y := by
  cases h : Date.isLeap y <;> simp [ultimoDiaDoMes, Date.valid, Date.daysInMonth, h]

/-! ## CSC 18 — registration of the contract -/

structure Constituicao18 where
  entradasEmEspecie : Bool
  aquisicoesDeBensPelaSociedade : Bool
  anonimaComSubscricaoPublica : Bool

/-- Source: DL 262/1986 [anexo] art. 18 n.ºs 1 e 4 (vigor 2006-06-30). Prior registration, on a request with a complete
draft, is open only without contributions in kind or purchases of assets and without public subscription. -/
def registoPrevioAdmissivel (c : Constituicao18) (requerimento projectoCompleto : Bool) : Bool :=
  !c.entradasEmEspecie && !c.aquisicoesDeBensPelaSociedade && !c.anonimaComSubscricaoPublica &&
  requerimento && projectoCompleto

inductive Apresentante18 | socioSubscritor | notario
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 18 n.ºs 2 e 3 (vigor 2006-06-30). Conversion of the prior
registration: contract in the exact terms of the draft, certified copy filed within 15 days of the
signature by a subscribing partner or, for a public deed, also by the notary. -/
def conversaoEmDefinitivo (contratoIgualAoProjecto escrituraPublica copiaCertificada : Bool)
    (apresentante : Apresentante18) (celebracao apresentacao : Date) : Bool :=
  contratoIgualAoProjecto && copiaCertificada &&
  (decide (apresentante = .socioSubscritor) || escrituraPublica) &&
  noPrazo celebracao (passaFimNoRegisto (celebracao.addDays 15)) apresentacao

/-- Public deed of 4 September 2026: day 15 is Saturday the 19th, and a partner files on the
Monday. -/
example :
    conversaoEmDefinitivo true true true .socioSubscritor ⟨2026, 9, 4⟩ ⟨2026, 9, 21⟩ = true := by
  decide +kernel

inductive Via18 | registoPrevio | registoAposCelebracao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 18 n.º 5 (vigor 2006-06-30). If the process of n.ºs 1 to 3 was not used, the
contract is registered after it is signed in legal form. -/
def viaDeRegisto (c : Constituicao18) (requerimento projectoCompleto : Bool) : Via18 :=
  if registoPrevioAdmissivel c requerimento projectoCompleto then .registoPrevio else .registoAposCelebracao

/-! ## CSC 19 — transactions before the registration -/

structure Negocio19 where
  celebracao : Date
  /-- a) transaction of art. 16 n.º 1 -/
  referidoNoArt16 : Bool
  /-- b) normal operation of a business contributed in kind or bought for the company under the contract -/
  exploracaoNormalDeEstabelecimento : Bool
  /-- c) -/
  anteriorAoActoDeConstituicao : Bool
  especificadoNoActo : Bool
  expressamenteRatificadoNoActo : Bool
  /-- d) -/
  celebradoPorGerentesOuAdministradores : Bool
  autorizadoPorTodosOsSociosNoActo : Bool
  /-- n.º 2 -/
  emNomeDaSociedade : Bool
  /-- n.º 4 -/
  mencionadoNoContratoSocial : Bool
  versaVantagensDespesasEntradasOuAquisicoes : Bool

inductive Posicao19 | direito | obrigacao
  deriving DecidableEq

inductive Assuncao19 | dePlenoDireito | porDecisaoDaAdministracao | naoAssumida
  deriving DecidableEq

/-- The four cases of n.º 1. -/
def caso19n1 (n : Negocio19) : Bool :=
  n.referidoNoArt16 || n.exploracaoNormalDeEstabelecimento ||
  (n.anteriorAoActoDeConstituicao && n.especificadoNoActo && n.expressamenteRatificadoNoActo) ||
  (n.celebradoPorGerentesOuAdministradores && n.autorizadoPorTodosOsSociosNoActo)

/-- Source: DL 262/1986 [anexo] art. 19 n.º 4 (vigor 2006-06-30). Obligations the company cannot assume: special
advantages, formation expenses, contributions in kind or purchases of assets not mentioned in the contract. -/
def assuncaoVedada (n : Negocio19) (p : Posicao19) : Bool :=
  decide (p = .obrigacao) && n.versaVantagensDespesasEntradasOuAquisicoes && !n.mencionadoNoContratoSocial

/-- Source: DL 262/1986 [anexo] art. 19 n.ºs 1, 2 e 4 (vigor 2006-06-30). How a right or obligation passes to the
company: automatically on final registration; otherwise, if done in its name before registration, by a decision of the
administration communicated to the counterparty within 90 days of the registration. -/
def assuncao19 (n : Negocio19) (p : Posicao19) (registoDefinitivo : Date) (decisaoDaAdministracao : Bool)
    (comunicacao : Option Date) : Assuncao19 :=
  if assuncaoVedada n p then .naoAssumida
  else if caso19n1 n then .dePlenoDireito
  else if n.emNomeDaSociedade && decide (n.celebracao < registoDefinitivo) && decisaoDaAdministracao &&
      comunicacao.any (noPrazo registoDefinitivo (passaFim (registoDefinitivo.addDays 90)))
    then .porDecisaoDaAdministracao
  else .naoAssumida

/-- Source: DL 262/1986 [anexo] art. 19 n.º 3 (vigor 2006-06-30). Date from which the assumption has effect: the date of
the transaction. -/
def efeitos19 (n : Negocio19) (a : Assuncao19) : Option Date :=
  if a = .naoAssumida then none else some n.celebracao

/-- Source: DL 262/1986 [anexo] art. 19 n.º 3 (vigor 2006-06-30). The persons of art. 40 are released by the assumption,
unless by law they remain liable. -/
def liberadosDoArt40 (a : Assuncao19) (continuamResponsaveisPorLei : Bool) : Bool :=
  decide (a ≠ .naoAssumida) && !continuamResponsaveisPorLei

/-! ## CSC 28 — verification of contributions in kind -/

/-- What the value found must reach, by case of n.º 3 d) and e). -/
inductive Base28
  | comValorNominal (nominal premioDeEmissao : Cents)
  | contrapartidaDaSociedade (valor : Cents)
  | accoesSemValorNominal (capitalEmitido : Cents)

/-- Source: DL 262/1986 [anexo] art. 28 n.º 3 d) e e) (vigor 2024-01-04). Amount against which the assets are
measured: par value plus issue premium, price to be paid by the company, or capital issued for shares without par
value. -/
def valorAAtingir : Base28 → Cents
  | .comValorNominal n p => n + p
  | .contrapartidaDaSociedade v => v
  | .accoesSemValorNominal c => c

structure Relatorio28 where
  descreveOsBens : Bool
  identificaOsTitulares : Bool
  /-- value found for the assets; `none` if they are not valued -/
  avaliacao : Option Cents
  indicaCriterios : Bool
  /-- the statement of d) or e): `some true` = the values reach the amount -/
  declaracao : Option Bool
  dataDeReferencia : Date
  postoADisposicao : Date
  /-- date the information on relevant changes was made available; `none` if there was nothing to inform -/
  informacaoDeAlteracoes : Option Date

/-- Source: DL 262/1986 [anexo] art. 28 n.º 3 (vigor 2024-01-04). Minimum contents of the report; the statement must
agree with the valuation. -/
def conteudo28 (r : Relatorio28) (b : Base28) : Bool :=
  r.descreveOsBens && r.identificaOsTitulares && r.indicaCriterios &&
  match r.avaliacao, r.declaracao with
  | some v, some d => d == decide (valorAAtingir b ≤ v)
  | _, _ => false

/-- Source: DL 262/1986 [anexo] art. 28 n.ºs 4 e 5 (vigor 2024-01-04). Dates: reference date at most 90 days before the
contract, report available at least 15 days before it, information on changes available until it is signed. -/
def datas28 (r : Relatorio28) (contrato : Date) : Bool :=
  noPrazo r.dataDeReferencia (r.dataDeReferencia.addDays 90) contrato &&
  decide (r.postoADisposicao.addDays 15 ≤ contrato) &&
  r.informacaoDeAlteracoes.all fun d => decide (d ≤ contrato)

structure Revisor28 where
  revisorOficialDeContas : Bool
  temInteressesNaSociedade : Bool
  designadoPorDeliberacaoDosSocios : Bool
  /-- a partner making the contribution voted in the resolution -/
  votouQuemEfectuaEntrada : Bool

/-- Source: DL 262/1986 [anexo] art. 28 n.º 1 (vigor 2024-01-04). The author of the report: independent statutory
auditor appointed by the partners, with those making the contributions barred from voting. -/
def revisorRegular (r : Revisor28) : Bool :=
  r.revisorOficialDeContas && !r.temInteressesNaSociedade && r.designadoPorDeliberacaoDosSocios &&
  !r.votouQuemEfectuaEntrada

/-- Source: DL 262/1986 [anexo] art. 28 n.ºs 1 e 7 (vigor 2024-01-04). The contribution in kind is duly verified; the
article does not apply to resolution instruments, powers and mechanisms. -/
def verificacaoRegular (noAmbitoDeResolucao : Bool) (rev : Revisor28) (r : Relatorio28) (b : Base28)
    (contrato : Date) : Bool :=
  noAmbitoDeResolucao || (revisorRegular rev && conteudo28 r b && datas28 r contrato)

/-- Source: DL 262/1986 [anexo] art. 28 n.º 2 (vigor 2024-01-04). For two years from the registration of the contract
the author of the report may not hold office or work for the company or one in a control or group relation with it. -/
def revisorImpedido (naSociedadeOuEmRelacaoDeDominioOuGrupo : Bool) (registo dia : Date) : Bool :=
  naSociedadeOuEmRelacaoDeDominioOuGrupo && noPrazo registo (addMonths registo 24) dia

inductive Publicidade28 | integral | mencaoDoDeposito | nenhuma
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 28 n.º 6 (vigor 2024-01-04). The report and the information of n.º 4 are subject to
publicity; a mention of the deposit of the report in the commercial register is enough. -/
def publicidadeSuficiente28 (p : Publicidade28) : Bool := decide (p ≠ .nenhuma)

/-! ## CSC 29 — purchase of assets from shareholders -/

/-- Signature of the company's contract, its registration, and registrations of capital increases. -/
structure Marcos29 where
  celebracao : Date
  registo : Date
  registosDeAumento : List Date

/-- Source: DL 262/1986 [anexo] art. 29 n.º 1 c) (vigor 2006-06-30). Period of the purchase contract: before or on the
signature of the company's contract, or in the two years after its registration or that of a capital increase. -/
def periodo29 (m : Marcos29) (d : Date) : Bool :=
  decide (d ≤ m.celebracao) || noPrazo m.registo (addMonths m.registo 24) d ||
  m.registosDeAumento.any fun a => noPrazo a (addMonths a 24) d

/-- A purchase from one person (directly or through an intermediary): date and value. -/
structure Compra29 where
  data : Date
  contravalor : Cents

/-- Total bought from the same person in the periods of c), taken together. -/
def contravalor29 (m : Marcos29) (cs : List Compra29) : Cents :=
  ((cs.filter fun c => periodo29 m c.data).map (·.contravalor)).foldr (· + ·) 0

/-- Source: DL 262/1986 [anexo] art. 29 n.º 1 b) (vigor 2006-06-30). The value exceeds 2% of a capital of 50 000 euros
or more, or 10% of a smaller one, at the time of the contract. -/
def excedeLimiar29 (capital valor : Cents) : Bool :=
  decide ((if 5000000 ≤ capital then 2 else 10) * capital < 100 * valor)

structure Alienante29 where
  fundador : Bool
  /-- date on which the seller became a partner -/
  tornouSeSocio : Option Date

/-- Source: DL 262/1986 [anexo] art. 29 n.º 1 a) (vigor 2006-06-30). The seller is a founder or becomes a partner in the
period of c). -/
def alienanteAbrangido (m : Marcos29) (a : Alienante29) : Bool := a.fundador || a.tornouSeSocio.any (periodo29 m)

structure Excepcoes29 where
  emBolsa : Bool
  emProcessoJudicialExecutivo : Bool
  compreendidaNoObjectoDaSociedade : Bool

/-- Source: DL 262/1986 [anexo] art. 29 n.ºs 1 e 2 (vigor 2006-06-30). A purchase by an SA or a comandita por acções
needs prior approval by the general meeting. `anteriores` are the other purchases from the same person. -/
def exigeAprovacao29 (t : Tipo) (m : Marcos29) (a : Alienante29) (capital : Cents) (c : Compra29)
    (anteriores : List Compra29) (e : Excepcoes29) : Bool :=
  (decide (t = .anonima) || decide (t = .comanditaPorAccoes)) && alienanteAbrangido m a && periodo29 m c.data &&
  excedeLimiar29 capital (contravalor29 m (c :: anteriores)) &&
  !(e.emBolsa || e.emProcessoJudicialExecutivo || e.compreendidaNoObjectoDaSociedade)

/-- Source: DL 262/1986 [anexo] art. 29 n.º 3 (vigor 2006-06-30). The resolution is preceded by the verification of
art. 28, registered and published, and the founder who sells did not vote. -/
def deliberacaoRegular29 (bensVerificados registada publicada votouFundadorAlienante : Bool) : Bool :=
  bensVerificados && registada && publicada && !votouFundadorAlienante

inductive Efeito29 | nulo | ineficaz | eficaz
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 29 n.ºs 4 e 5 (vigor 2006-06-30). Effect of a purchase covered by n.º 1: void if
not in writing, ineffective if not approved by the general meeting. -/
def efeito29 (exigeAprovacao escrito aprovado : Bool) : Efeito29 :=
  if !exigeAprovacao then .eficaz else if !escrito then .nulo else if !aprovado then .ineficaz else .eficaz

/-- FINDING (literal reading of c)). A purchase contract made after the signature of the company's contract and before its registration (and
before any registered capital increase) is outside the literal period of c). -/
theorem lacuna29 (m : Marcos29) (d : Date) (h1 : m.celebracao < d) (h2 : d < m.registo)
    (h3 : ∀ a ∈ m.registosDeAumento, d < a) : periodo29 m d = false := by
  simp only [lt_iff] at h1 h2 h3
  simp only [periodo29, noPrazo, Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not, le_iff,
    List.any_eq_false, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨by omega, Or.inl (by omega)⟩, ?_⟩
  intro a ha hh
  have := h3 a ha
  omega

/-- Such a purchase needs no approval, whatever its value and the seller. -/
theorem lacuna29_sem_aprovacao (t : Tipo) (m : Marcos29) (a : Alienante29) (capital : Cents) (c : Compra29)
    (cs : List Compra29) (e : Excepcoes29) (h1 : m.celebracao < c.data) (h2 : c.data < m.registo)
    (h3 : ∀ r ∈ m.registosDeAumento, c.data < r) : exigeAprovacao29 t m a capital c cs e = false := by
  simp [exigeAprovacao29, lacuna29 m c.data h1 h2 h3]

/-- FINDING (literal reading, with art. 19). If the purchase is mentioned in the company's contract and all the partners authorised the
managers to make it, the company still assumes the price automatically on registration. -/
theorem lacuna29_assuncao (n : Negocio19) (m : Marcos29) (dec : Bool) (com : Option Date)
    (h1 : m.celebracao < n.celebracao) (h2 : n.celebracao < m.registo) (h3 : ∀ r ∈ m.registosDeAumento, n.celebracao < r)
    (hm : n.mencionadoNoContratoSocial = true) (hg : n.celebradoPorGerentesOuAdministradores = true)
    (ha : n.autorizadoPorTodosOsSociosNoActo = true) :
    periodo29 m n.celebracao = false ∧ assuncao19 n .obrigacao m.registo dec com = .dePlenoDireito :=
  ⟨lacuna29 m _ h1 h2 h3, by simp [assuncao19, assuncaoVedada, caso19n1, hm, hg, ha]⟩

/-- The threshold falls as the capital reaches 50 000 euros: a purchase of 4000 euros needs approval at 50 000 euros of
capital but not one cent below. -/
theorem degrau29 : excedeLimiar29 5000000 400000 = true ∧ excedeLimiar29 4999999 400000 = false := by decide

/-- With the minimum capital of art. 276 n.º 5 (read in euros) the 10% branch is never used: 2% always applies. -/
theorem ramo10_sem_uso (capital valor : Cents) (h : saMinCapitalE ≤ capital) :
    excedeLimiar29 capital valor = decide (capital < 50 * valor) := by
  unfold saMinCapitalE at h
  unfold excedeLimiar29
  rw [if_pos h]
  unfold Cents at *
  exact decide_eq_decide.mpr (by omega)

/-! ## CSC 31 — distributions to the partners -/

/-- Source: DL 262/1986 [anexo] art. 31 n.º 1 (vigor 1997-01-05). A distribution needs a resolution of the partners,
except an advance on profits or another case expressly provided by law. -/
def distribuicaoAdmitida (antecipacaoDeLucros outroCasoExpressoNaLei deliberacaoDosSocios : Bool) : Bool :=
  antecipacaoDeLucros || outroCasoExpressoNaLei || deliberacaoDosSocios

/-- Well-founded reasons of the managers to believe one of the facts of n.º 2. -/
structure FundadasRazoes31 where
  /-- a) later changes in the assets would make the resolution unlawful under art. 32 -/
  alteracoesPatrimoniais : Bool
  /-- b) the resolution breaches arts. 32 and 33 -/
  violaArts32e33 : Bool
  /-- c) it rests on approved accounts whose correction would make it unlawful -/
  contasViciadas : Bool

/-- Source: DL 262/1986 [anexo] art. 31 n.º 2 (vigor 1997-01-05). The managers must not carry out the resolution. -/
def naoDevemCumprir (f : FundadasRazoes31) : Bool := f.alteracoesPatrimoniais || f.violaArts32e33 || f.contasViciadas

/-- Source: DL 262/1986 [anexo] art. 31 n.º 3 (vigor 1997-01-05). Last day for the managers who refused the
distribution to request a judicial inquiry: eight days after their decision; `none` if meanwhile the company was
served in an action for invalidity on coinciding grounds. -/
def limiteInquerito31 (decisaoDeNaoDistribuir : Date) (citacaoPorMotivosCoincidentes : Option Date) : Option Date :=
  let fim := passaFimEmJuizo (decisaoDeNaoDistribuir.addDays 8)
  if ocorridoAte citacaoPorMotivosCoincidentes fim then none else some fim

/-- Source: DL 262/1986 [anexo] art. 31 n.º 4 (vigor 1997-01-05). Once the company is served in an
action against the approval of the balance sheet or the distribution, the managers may not
distribute on the basis of that resolution. For use while the action is pending: the text does not
say when the bar ends. -/
def bloqueioPorCitacao (citacao : Option Date) (dia : Date) : Bool := ocorridoAte citacao dia

/-- Source: DL 262/1986 [anexo] art. 31 n.ºs 2 e 4 (vigor 1997-01-05). The managers may carry out the resolution on
`dia`. -/
def podemEfectuar31 (f : FundadasRazoes31) (citacao : Option Date) (dia : Date) : Bool :=
  !naoDevemCumprir f && !bloqueioPorCitacao citacao dia

/-- Source: DL 262/1986 [anexo] art. 31 n.º 5 (vigor 1997-01-05). The claimants are jointly liable to the other
partners for the damage of the delay if the action fails and they are proved to have sued recklessly or in bad faith.
-/
def autoresRespondem31 (improcedente litigaramTemerariamente maFe : Bool) : Bool :=
  improcedente && (litigaramTemerariamente || maFe)

/-! ## CSC 44 — action for nullity of the contract -/

inductive Autor44
  | membroDaAdministracao | membroDoConselhoFiscal | membroDoConselhoGeralESupervisao | socio
  | terceiro (interesseRelevanteESerio : Bool)
  | ministerioPublico
  deriving DecidableEq

/-- The defect: one that can be cured has the date of the notice to the company to cure it, if any. -/
inductive Vicio44 | insanavel | sanavel (interpelacao : Option Date)

/-- Last day of the three years from the registration, passed as an act in court. -/
def limite44 (registo : Date) : Date := passaFimEmJuizo (addMonths registo 36)

/-- Last of the 90 days after the notice to the company. -/
def fimDaEspera44 (interpelacao : Date) : Date := interpelacao.addDays 90

/-- The notice has been given and its 90 days are over on `dia`. -/
def esperaCumprida44 (v : Vicio44) (dia : Date) : Bool :=
  match v with
  | .insanavel => true
  | .sanavel none => false
  | .sanavel (some d) => decide (fimDaEspera44 d < dia)

/-- Two readings of "a todo o tempo" in n.º 2. -/
inductive LeituraMP44 | dispensaSoOsTresAnos | dispensaTambemOs90Dias
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 44 n.ºs 1 e 2 (vigor 2006-06-30). Whether the action may be brought on `dia`:
within three years of the registration, by the listed persons, after the 90 days given to cure a curable defect; by
the Ministério Público at any time. -/
def accaoDeNulidadeAdmissivel (l : LeituraMP44) (a : Autor44) (v : Vicio44) (registo dia : Date) : Bool :=
  let geral := noPrazo registo (limite44 registo) dia && esperaCumprida44 v dia
  match a with
  | .ministerioPublico => decide (l = .dispensaTambemOs90Dias) || esperaCumprida44 v dia
  | .terceiro serio => serio && geral
  | _ => geral

inductive Destinatario44 | sociosDeResponsabilidadeIlimitada | socios | conselhoFiscalOuConselhoGeral
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 44 n.º 3 (vigor 2006-06-30). To whom the managers must report the action as soon as
possible. -/
def comunicacaoDaAccao : Tipo → Destinatario44
  | .quotas => .socios
  | .anonima => .conselhoFiscalOuConselhoGeral
  | _ => .sociosDeResponsabilidadeIlimitada

theorem existeDia (r f e : Date) (hr : r ≤ f) : (∃ d, (r ≤ d ∧ d ≤ f) ∧ e < d) ↔ e < f :=
  ⟨fun ⟨_, ⟨_, h2⟩, h3⟩ => Nat.lt_of_lt_of_le h3 h2, fun h => ⟨f, ⟨hr, Nat.le_refl _⟩, h⟩⟩

/-- For a curable defect a partner has some day on which to sue only if the 90 days of the notice
end before the last day of the three years: a notice given in the last 90 days leaves no day at
all. -/
theorem janela44 (l : LeituraMP44) (registo i : Date) (hr : registo ≤ limite44 registo) :
    (∃ dia, accaoDeNulidadeAdmissivel l .socio (.sanavel (some i)) registo dia = true) ↔
      fimDaEspera44 i < limite44 registo := by
  simp only [accaoDeNulidadeAdmissivel, esperaCumprida44, noPrazo, Bool.and_eq_true, decide_eq_true_eq]
  exact existeDia _ _ _ hr

/-- The two readings of n.º 2 differ exactly for a curable defect whose 90 days are not over. -/
theorem leituras44 (v : Vicio44) (registo dia : Date) :
    accaoDeNulidadeAdmissivel .dispensaSoOsTresAnos .ministerioPublico v registo dia ≠
      accaoDeNulidadeAdmissivel .dispensaTambemOs90Dias .ministerioPublico v registo dia ↔
    esperaCumprida44 v dia = false := by
  simp [accaoDeNulidadeAdmissivel]

/-! ## CSC 49 — notice to the partner to annul or confirm -/

/-- Source: DL 262/1986 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Any interested person may notify the partner who has
a right of annulment or withdrawal under arts. 45, 46 and 48. -/
def podeNotificar49 (interessado direitoDosArts45_46_48 : Bool) : Bool := interessado && direitoDosArts45_46_48

inductive Destinatario49 | socio | sociedade
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 49 n.º 1 (vigor 1900-01-01). The notice goes to the partner and is brought to the
knowledge of the company. -/
def destinatarios49 : List Destinatario49 := [.socio, .sociedade]

/-- Source: DL 262/1986 [anexo] art. 49 n.º 2 (vigor 1900-01-01). On `hoje` the defect is cured: 180 days have passed
since the partner received the notice and no action was brought in that time. -/
def vicioSanado49 (recepcao : Date) (accao : Option Date) (hoje : Date) : Bool :=
  let fim := passaFimEmJuizo (recepcao.addDays 180)
  decide (fim < hoje) && !ocorridoAte accao fim

/-! ## CSC 57 — void resolutions and the supervisory body -/

inductive Incumbido57 | orgaoDeFiscalizacao | qualquerGerente
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 57 n.º 4 (vigor 1900-01-01). Who has the duties of n.ºs 1 to 3: the supervisory
body or, where there is none, any manager. -/
def incumbido57 (temOrgaoDeFiscalizacao : Bool) : Incumbido57 :=
  if temOrgaoDeFiscalizacao then .orgaoDeFiscalizacao else .qualquerGerente

/-- Source: DL 262/1986 [anexo] art. 57 n.º 1 (vigor 1900-01-01). The nullity of any earlier resolution must be made
known to the partners in general meeting. -/
def deveDarAConhecer57 (deliberacaoNula : Bool) : Bool := deliberacaoNula

/-- Source: DL 262/1986 [anexo] art. 57 n.º 2 (vigor 1900-01-01). On `hoje` the action for nullity must be brought
without delay: two months have passed since the meeting was told, without renewal and without the company being
served. -/
def devePromoverAccao57 (deliberacaoNula : Bool) (informacao : Date) (renovacao citacao : Option Date)
    (hoje : Date) : Bool :=
  let fim := passaFim (addMonths informacao 2)
  deliberacaoNula && decide (fim < hoje) && !ocorridoAte renovacao fim && !ocorridoAte citacao fim

/-- Literal reading of "não renovarem ... ou ... não for citada": one omission is enough. -/
def devePromoverAccao57Literal (deliberacaoNula : Bool) (informacao : Date) (renovacao citacao : Option Date)
    (hoje : Date) : Bool :=
  let fim := passaFim (addMonths informacao 2)
  deliberacaoNula && decide (fim < hoje) && (!ocorridoAte renovacao fim || !ocorridoAte citacao fim)

/-- Source: DL 262/1986 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Whoever brings the action must at once propose a
partner to represent the company. -/
def deveProporRepresentante57 (instaurouAccao : Bool) : Bool := instaurouAccao

/-- After the two months the readings differ exactly when one of the two events happened and not the other. The
literal one would require an action against a resolution that was renewed in time. -/
theorem leituras57 (inf hoje : Date) (r c : Option Date) (h : passaFim (addMonths inf 2) < hoje) :
    devePromoverAccao57 true inf r c hoje ≠ devePromoverAccao57Literal true inf r c hoje ↔
      ocorridoAte r (passaFim (addMonths inf 2)) ≠ ocorridoAte c (passaFim (addMonths inf 2)) := by
  simp only [devePromoverAccao57, devePromoverAccao57Literal, h, decide_true, Bool.true_and]
  cases ocorridoAte r (passaFim (addMonths inf 2)) <;>
    cases ocorridoAte c (passaFim (addMonths inf 2)) <;> decide

/-! ## CSC 58 — voidable resolutions -/

/-- What the resolution violates. -/
inductive Violacao58
  | nenhuma
  | lei
  /-- a clause of the contract, which may only repeat a legal rule -/
  | contrato (reproduzPreceitoLegal : Bool)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Breach of a clause that only repeats a legal rule
counts as a direct breach of the law, here and in art. 56. -/
def violacaoRelevante : Violacao58 → Violacao58
  | .contrato true => .lei
  | v => v

structure Deliberacao58 where
  violacao : Violacao58
  /-- if the law is violated, the case is one of nullity under art. 56 -/
  cabeNulidade : Bool
  /-- b) apt to give special advantages to a partner or others, or just to harm, as one partner intends by voting -/
  apropriadaAPropositoAbusivo : Bool
  /-- b) proof that it would have passed even without the abusive votes -/
  provadoQuePassariaSemVotosAbusivos : Bool
  /-- n.º 4 a) -/
  mencoesDoArt377n8 : Bool
  /-- n.º 4 b) -/
  documentosColocadosParaExame : Bool

/-- Source: DL 262/1986 [anexo] art. 58 n.º 1 a) (vigor 1900-01-01). Breach of the law, when it does not lead to
nullity, or of the contract. -/
def anulavelA (d : Deliberacao58) : Bool :=
  match violacaoRelevante d.violacao with
  | .nenhuma => false
  | .lei => !d.cabeNulidade
  | .contrato _ => true

/-- Source: DL 262/1986 [anexo] art. 58 n.º 1 b) (vigor 1900-01-01). Abusive resolution, unless it is proved that it
would have passed without the abusive votes. -/
def anulavelB (d : Deliberacao58) : Bool := d.apropriadaAPropositoAbusivo && !d.provadoQuePassariaSemVotosAbusivos

/-- Source: DL 262/1986 [anexo] art. 58 n.ºs 1 c) e 4 (vigor 1900-01-01). The minimum information was not given: the
mentions of art. 377 n.º 8 and the documents open to inspection. -/
def anulavelC (d : Deliberacao58) : Bool := !(d.mencoesDoArt377n8 && d.documentosColocadosParaExame)

/-- Source: DL 262/1986 [anexo] art. 58 n.º 1 (vigor 1900-01-01). The resolution is voidable. -/
def anulavel58 (d : Deliberacao58) : Bool := anulavelA d || anulavelB d || anulavelC d

/-- Source: DL 262/1986 [anexo] art. 58 n.º 3 (vigor 1900-01-01). A partner who was part of the majority in a
resolution covered by b) is jointly liable for the damage to the company or the other partners. -/
def respondePelaMaioria58 (d : Deliberacao58) (formouMaioria : Bool) : Bool := anulavelB d && formouMaioria

/-! ## CSC 59 — action for annulment -/

inductive Voto59 | noSentidoVencedor | noSentidoVencido | abstencao | ausente
  deriving DecidableEq

/-- Record of a vote against after a secret ballot. -/
inductive Consignacao59 | nenhuma | naAssembleia | peranteNotario (d : Date)

/-- Source: DL 262/1986 [anexo] art. 59 n.º 6 (vigor 1987-07-13). The partner had it recorded that he voted against:
in the meeting, or before a notary in the five days after it. -/
def consignouVotoContra (assembleia : Date) : Consignacao59 → Bool
  | .nenhuma => false
  | .naAssembleia => true
  | .peranteNotario d => noPrazo assembleia (passaFim (assembleia.addDays 5)) d

/-- Source: DL 262/1986 [anexo] art. 59 n.ºs 1 e 6 (vigor 1987-07-13). The partner counts as not having voted with the
winning side; in a secret vote only those who recorded a vote against do. -/
def naoVotouComVencedores (secreto : Bool) (v : Voto59) (assembleia : Date) (c : Consignacao59) : Bool :=
  if secreto then consignouVotoContra assembleia c else decide (v ≠ .noSentidoVencedor)

inductive Autor59
  | orgaoDeFiscalizacao
  | socio (voto : Voto59) (consignacao : Consignacao59) (aprovouDepois : Bool)

/-- Source: DL 262/1986 [anexo] art. 59 n.º 1 (vigor 1987-07-13). Who may challenge: the supervisory body, or a
partner who did not vote with the winning side nor approved the resolution later, expressly or tacitly. -/
def legitimidade59 (secreto : Bool) (assembleia : Date) : Autor59 → Bool
  | .orgaoDeFiscalizacao => true
  | .socio v c depois => naoVotouComVencedores secreto v assembleia c && !depois

/-- The three starting points of n.º 2. -/
inductive Inicio59
  | encerramentoDaAssembleia (d : Date)
  | envioDaActaDoVotoEscrito (d : Date)
  | conhecimentoDeAssuntoForaDaConvocatoria (d : Date)

/-- Source: DL 262/1986 [anexo] art. 59 n.º 2 (vigor 1987-07-13). Day from which the period runs: closing of the
meeting, third day after the minutes of a written vote were sent, or knowledge of a resolution on a matter not in the
notice. -/
def inicio59 : Inicio59 → Date
  | .encerramentoDaAssembleia d => d
  | .envioDaActaDoVotoEscrito d => d.addDays 3
  | .conhecimentoDeAssuntoForaDaConvocatoria d => d

/-- Source: DL 262/1986 [anexo] art. 59 n.º 2 (vigor 1987-07-13). Last day of the action: 30 days
from the start, passed as an act in court. -/
def limite59 (i : Inicio59) : Date := passaFimEmJuizo ((inicio59 i).addDays 30)

/-- Last day of the action of n.º 3, 30 days after the resolution, passed in the same way.
Source: DL 262/1986 [anexo] art. 59 n.º 3 (vigor 1987-07-13). -/
def limiteInterrupcao59 (deliberacao : Date) : Date := passaFimEmJuizo (deliberacao.addDays 30)

inductive Leitura59 | opcaoAdicional | substituiONumero2
  deriving DecidableEq

/-- A resolution passed before the meeting was interrupted, and the days the interruption lasted. -/
structure Interrupcao59 where
  deliberacao : Date
  dias : Nat

/-- Source: DL 262/1986 [anexo] art. 59 n.ºs 2 e 3 (vigor 1987-07-13). The action is in time on `dia`. After an
interruption of more than fifteen days an earlier resolution may be challenged in the 30 days after it was passed. -/
def tempestiva59 (l : Leitura59) (i : Inicio59) (inter : Option Interrupcao59) (dia : Date) : Bool :=
  let n2 := decide (dia ≤ limite59 i)
  match inter with
  | none => n2
  | some p =>
    if 15 < p.dias then
      let n3 := decide (dia ≤ limiteInterrupcao59 p.deliberacao)
      match l with
      | .opcaoAdicional => n2 || n3
      | .substituiONumero2 => n3
    else n2

/-- Source: DL 262/1986 [anexo] art. 59 n.º 4 (vigor 1987-07-13). The action does not need the minutes. If the partner
says he cannot get them, the judge orders those who must sign them to file them in a period of up to 60 days and stays
the case. -/
def suspensaoParaActa (invocaImpossibilidade : Bool) (prazoFixadoDias : Nat) (notificacao : Date)
    (apresentacao : Option Date) (dia : Date) : Option Bool :=
  if !invocaImpossibilidade then some false
  else if 60 < prazoFixadoDias then none
  else some (decide (notificacao ≤ dia) && !ocorridoAte apresentacao dia)

/-- Source: DL 262/1986 [anexo] art. 59 n.º 5 (vigor 1987-07-13). For n.º 4 it is enough that all the partners who
voted with the winning side sign, even if the law requires the signature of all. Each pair is (voted with the winners,
signed). -/
def assinaturasBastam59 (socios : List (Bool × Bool)) : Bool := socios.all fun s => !s.1 || s.2

/-- FINDING (literal reading of "apenas" in n.º 6). After a secret vote a partner who was absent or abstained, and so
has no vote against to record, has no standing; after an open vote the same partner has it. If n.º 6 only concerns
partners who cast a vote, this does not arise for the absent. -/
theorem secreto59_ausente (v : Voto59) (hv : v = .ausente ∨ v = .abstencao) (t : Date) :
    legitimidade59 true t (.socio v .nenhuma false) = false ∧
    legitimidade59 false t (.socio v .nenhuma false) = true := by
  rcases hv with rfl | rfl <;> exact ⟨rfl, rfl⟩

/-- FINDING (same literal reading). n.º 2 c) opens 30 days from knowledge to a partner who learns late of a resolution on a matter not in the
notice, but after a secret vote n.º 6 leaves the absent partner without standing on every one of those days. -/
theorem secreto59_fora_da_ordem (assembleia conhecimento dia : Date)
    (h : dia ≤ limite59 (.conhecimentoDeAssuntoForaDaConvocatoria conhecimento)) :
    tempestiva59 .opcaoAdicional (.conhecimentoDeAssuntoForaDaConvocatoria conhecimento) none dia = true ∧
    legitimidade59 true assembleia (.socio .ausente .nenhuma false) = false :=
  ⟨decide_eq_true h, rfl⟩

/-- If n.º 3 replaced n.º 2, the right to challenge could end before the meeting closes:
resolution of 2 March 2026 (day 30 is in the Easter judicial holidays, so the period ends on 7
April), meeting resumed and closed on 20 April, action on 5 May. -/
theorem leituras59 :
    tempestiva59 .opcaoAdicional (.encerramentoDaAssembleia ⟨2026, 4, 20⟩) (some ⟨⟨2026, 3, 2⟩, 49⟩) ⟨2026, 5, 5⟩ = true ∧
    (limiteInterrupcao59 ⟨2026, 3, 2⟩ = ⟨2026, 4, 7⟩) ∧
    tempestiva59 .substituiONumero2 (.encerramentoDaAssembleia ⟨2026, 4, 20⟩) (some ⟨⟨2026, 3, 2⟩, 49⟩) ⟨2026, 5, 5⟩
      = false := by decide +kernel

/-! ## CSC 63 — minutes -/

/-- How a resolution is documented. -/
inductive Meio63
  | actaDaAssembleia
  | documentoDeDeliberacaoPorEscrito (admitida : Bool)
  | actaEmDocumentoParticularAvulso
  | outro
  deriving DecidableEq

inductive Forca63 | provaDaDeliberacao | principioDeProva | semForca
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 63 n.ºs 1 e 7 (vigor 2006-06-30). Resolutions are proved only by the minutes or,
where written resolutions are allowed, by the documents containing them. Minutes found only in loose private documents
are a beginning of proof, even if signed by every partner who took part. -/
def forcaProbatoria63 (m : Meio63) (_assinadaPorTodos : Bool) : Forca63 :=
  match m with
  | .actaDaAssembleia => .provaDaDeliberacao
  | .documentoDeDeliberacaoPorEscrito adm => if adm then .provaDaDeliberacao else .semForca
  | .actaEmDocumentoParticularAvulso => .principioDeProva
  | .outro => .semForca

structure Acta63 where
  identificacaoLugarDiaHora : Bool
  nomeDoPresidente : Bool
  haSecretarios : Bool
  nomesDosSecretarios : Bool
  nomesEValoresDosSocios : Bool
  leiMandaOrganizarListaDePresencas : Bool
  listaDePresencasAnexa : Bool
  ordemDoDia : Bool
  convocatoriaAnexa : Bool
  referenciaADocumentos : Bool
  teorDasDeliberacoes : Bool
  resultadosDasVotacoes : Bool
  sociosRequereramDeclaracoes : Bool
  sentidoDasDeclaracoes : Bool

/-- Source: DL 262/1986 [anexo] art. 63 n.º 2 (vigor 2006-06-30). Minimum contents of the minutes, a) to h). -/
def actaCompleta (a : Acta63) : Bool :=
  a.identificacaoLugarDiaHora && a.nomeDoPresidente && (!a.haSecretarios || a.nomesDosSecretarios) &&
  (if a.leiMandaOrganizarListaDePresencas then a.listaDePresencasAnexa else a.nomesEValoresDosSocios) &&
  (a.ordemDoDia || a.convocatoriaAnexa) && a.referenciaADocumentos && a.teorDasDeliberacoes &&
  a.resultadosDasVotacoes && (!a.sociosRequereramDeclaracoes || a.sentidoDasDeclaracoes)

/-- Judicial notice to the partners who can sign and did not: date and period given. -/
structure Notificacao63 where
  data : Date
  prazoDias : Nat

/-- Source: DL 262/1986 [anexo] art. 63 n.º 3 (vigor 2006-06-30). Minutes that all the participants must sign have the
force of n.º 1 if all signed or, after a judicial notice giving at least eight days and the end of that period, if the
majority of the participants signed. Those who did not sign may still allege in court that the minutes are false. -/
def actaPorTodosTemForca (participantes assinaram : Nat) (n : Option Notificacao63) (hoje : Date) : Bool :=
  decide (participantes ≤ assinaram) ||
  n.any fun x => decide (8 ≤ x.prazoDias) &&
    decide (passaFim (x.data.addDays x.prazoDias) < hoje) &&
    decide (participantes < 2 * assinaram)

/-- Source: DL 262/1986 [anexo] art. 63 n.º 4 (vigor 2006-06-30). The management must enter in the minute book a
mention of a resolution recorded in a public deed, an instrument outside the notary's books or a loose private
document. -/
def deveInscreverMencao (escrituraPublica instrumentoForaDasNotas documentoParticularAvulso : Bool) : Bool :=
  escrituraPublica || instrumentoForaDasNotas || documentoParticularAvulso

inductive Cargo63 | gerenciaOuAdministracao | presidenteDaMesa | secretario
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 63 n.º 5 (vigor 2006-06-30). Who must take measures against falsification when
the minutes are on loose sheets: the management and, where they exist, the chair of the meeting and the secretary. -/
def devePrevenirFalsificacao (folhasSoltas haPresidenteDaMesa haSecretario : Bool) : Cargo63 → Bool
  | .gerenciaOuAdministracao => folhasSoltas
  | .presidenteDaMesa => folhasSoltas && haPresidenteDaMesa
  | .secretario => folhasSoltas && haSecretario

/-- Request of a partner for notarial minutes (n.º 6). -/
structure Requerimento63 where
  escritoDirigidoAAdministracao : Bool
  entregueNaSede : Bool
  entrega : Date

/-- The request is in writing, delivered at the seat five business days before the meeting, counted
back («com cinco dias úteis de antecedência em relação à data da assembleia geral»).

Source: DL 262/1986 [anexo] art. 63 n.º 6 (vigor 2006-06-30); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def requerimentoValido63 (C : Cal) (assembleia : Date) (r : Requerimento63) : Bool :=
  r.escritoDirigidoAAdministracao && r.entregueNaSede &&
  decide (addC C.biz (r.entrega.toDays - 1) 5 < assembleia.toDays)

/-- For a meeting on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is not.
-/
example :
    requerimentoValido63 pt ⟨2026, 3, 20⟩ ⟨true, true, ⟨2026, 3, 15⟩⟩ = false ∧
    requerimentoValido63 pt ⟨2026, 3, 20⟩ ⟨true, true, ⟨2026, 3, 13⟩⟩ = true := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 63 n.º 6 (vigor 2006-06-30). The minutes are drawn up by a notary if the meeting
so decides at its start or a partner validly requests it. -/
def actaNotarial (C : Cal) (assembleia : Date) (deliberadoNoInicio : Bool) (r : Option Requerimento63) : Bool :=
  deliberadoNoInicio || r.any (requerimentoValido63 C assembleia)

/-- Source: DL 262/1986 [anexo] art. 63 n.º 6, final part (vigor 2006-06-30). The requesting partner pays the notary
when the minutes are notarial because of the request. -/
def despesasDoRequerente (C : Cal) (assembleia : Date) (deliberadoNoInicio : Bool) (r : Option Requerimento63) : Bool :=
  !deliberadoNoInicio && r.any (requerimentoValido63 C assembleia)

/-- Source: DL 262/1986 [anexo] art. 63 n.º 8 (vigor 2006-06-30). A partner can have a duty to sign only minutes in
the proper book or on loose sheets duly numbered and initialled. -/
def podeHaverDeverDeAssinar (noLivro emFolhasSoltas numeradasERubricadas : Bool) : Bool :=
  noLivro || (emFolhasSoltas && numeradasERubricadas)

/-- With two participants n.º 3 never helps: if one refuses, the other is not a majority, whatever the notice. -/
theorem acta_dois_socios (assinaram : Nat) (h : assinaram ≤ 1) (n : Option Notificacao63) (hoje : Date) :
    actaPorTodosTemForca 2 assinaram n hoje = false := by
  have h1 : ¬ (2 ≤ assinaram) := by omega
  have h2 : ¬ (2 < 2 * assinaram) := by omega
  cases n <;> simp [actaPorTodosTemForca, h1, h2]

/-! ## CSC 65 and 67 — management report and accounts -/

/-- Source: DL 262/1986 [anexo] art. 65 n.º 5 (vigor 2017-08-02). Last day to present the management report and
accounts to the competent body and for it to examine them: three months from the end of the financial year, five if
the company must present consolidated accounts or uses the equity method; a special legal case is an input. -/
def limiteContas65 (encerramento : Date) (contasConsolidadas equivalenciaPatrimonial : Bool)
    (casoParticularNaLei : Option Date) : Date :=
  match casoParticularNaLei with
  | some d => d
  | none =>
    let meses := if contasConsolidadas || equivalenciaPatrimonial then 5 else 3
    passaFim (addMonths encerramento meses)

structure Documentos65 where
  relatorioDeGestao : Bool
  /-- the statement of art. 66-B or 508-G is due -/
  demonstracaoNaoFinanceiraAplicavel : Bool
  /-- included in the management report or in a separate report -/
  informacaoNaoFinanceira : Bool
  contasDoExercicio : Bool
  demaisDocumentosLegais : Bool

/-- Source: DL 262/1986 [anexo] art. 65 n.º 1 (vigor 2017-08-02). Documents the managers must draw up and submit for
each financial year. -/
def documentosCompletos65 (d : Documentos65) : Bool :=
  d.relatorioDeGestao && (!d.demonstracaoNaoFinanceiraAplicavel || d.informacaoNaoFinanceira) &&
  d.contasDoExercicio && d.demaisDocumentosLegais

inductive Clausula65 | complementaALei | derrogaALei
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 65 n.º 2 (vigor 2017-08-02). The contract may add to the legal rules on these
documents but not displace them. -/
def clausulaAdmitida65 (c : Clausula65) : Bool := decide (c = .complementaALei)

structure Membro65 where
  emFuncoesAoTempoDaApresentacao : Bool
  assinou : Bool
  recusaJustificadaNoDocumento : Bool
  recusaExplicadaAoOrgao : Bool
  informacoesSolicitadas : Bool
  informacoesPrestadas : Bool

/-- Source: DL 262/1986 [anexo] art. 65 n.ºs 3 e 4 (vigor 2017-08-02). A member in office at the presentation signs,
or justifies the refusal in the document and explains it to the competent body (even if he has since left). A former
member gives the information requested about his period. -/
def membroCumpre65 (m : Membro65) : Bool :=
  if m.emFuncoesAoTempoDaApresentacao then
    m.assinou || (m.recusaJustificadaNoDocumento && m.recusaExplicadaAoOrgao)
  else !m.informacoesSolicitadas || m.informacoesPrestadas

/-- Source: DL 262/1986 [anexo] art. 67 n.º 1 (vigor 1900-01-01). End of the two months that follow the period of art.
65 n.º 5. -/
def termo67 (limite65 : Date) : Date := passaFim (addMonths limite65 2)

/-- Source: DL 262/1986 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Any partner may ask the court for an inquiry on
`hoje`: the documents were not presented by the end of those two months. -/
def podeRequererInquerito67 (limite65 : Date) (apresentacao : Option Date) (hoje : Date) : Bool :=
  decide (termo67 limite65 < hoje) && !ocorridoAte apresentacao (termo67 limite65)

inductive Decisao67
  /-- the managers get a period to present the accounts -/
  | prazoAdequado
  /-- one manager is put in sole charge of drawing them up and submitting them -/
  | nomeacaoDeGerenteExclusivo
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 67 n.º 2 (vigor 1900-01-01). The judge hears the managers and, if their reasons
are good, fixes a suitable period; otherwise appoints a manager for the task. -/
def decisao67 (razoesProcedentes : Bool) : Decisao67 :=
  if razoesProcedentes then .prazoAdequado else .nomeacaoDeGerenteExclusivo

/-- Source: DL 262/1986 [anexo] art. 67 n.º 2, final part (vigor 1900-01-01). The appointed manager may call the
general meeting if it is the competent body. -/
def nomeadoPodeConvocar67 (d : Decisao67) (orgaoCompetenteEAssembleia : Bool) : Bool :=
  decide (d = .nomeacaoDeGerenteExclusivo) && orgaoCompetenteEAssembleia

/-- Source: DL 262/1986 [anexo] art. 67 n.º 3 (vigor 1900-01-01). The appointed manager may submit the dispute to the
judge, in the same case, if the competent body does not approve the documents. -/
def nomeadoPodeSubmeterAoJuiz67 (d : Decisao67) (aprovadas : Bool) : Bool :=
  decide (d = .nomeacaoDeGerenteExclusivo) && !aprovadas

inductive Requerente67 | gerenteOuAdministrador | socio | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 67 n.º 4 (vigor 1900-01-01). A manager or a partner may ask
the court to call the meeting if the documents were presented (the text sets no day for that) but,
without fault of the managers, nothing was decided on them in the period of n.º 1. -/
def convocacaoJudicial67 (r : Requerente67) (limite65 : Date) (culpaDosGerentes : Bool)
    (apresentacao deliberacao : Option Date) (hoje : Date) : Bool :=
  decide (r ≠ .outro) && ocorridoAte apresentacao hoje && !culpaDosGerentes &&
  decide (termo67 limite65 < hoje) &&
  !ocorridoAte deliberacao (termo67 limite65)

inductive Resultado67 | aprovadas | rejeitadas | semDecisao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 67 n.º 5 (vigor 1900-01-01). If the meeting called by the court neither approves
nor rejects the accounts, any interested person may ask for an independent auditor, appointed unless there are reasons
to refuse; the judge then approves the accounts or refuses approval. -/
def revisorIndependente67 (r : Resultado67) (interessado motivosParaIndeferir : Bool) : Bool :=
  decide (r = .semDecisao) && interessado && !motivosParaIndeferir

/-- For the financial year of 2025 the inquiry opens after 1 June 2026, because 31 May is a Sunday.
With consolidated accounts or the equity method the first period ends on that 1 June, so the inquiry
opens after 1 August, a Saturday, which does not move the end. -/
theorem inquerito_exercicio_2025 :
    termo67 (limiteContas65 ⟨2025, 12, 31⟩ false false none) = ⟨2026, 6, 1⟩ ∧
    termo67 (limiteContas65 ⟨2025, 12, 31⟩ true false none) = ⟨2026, 8, 1⟩ ∧
    termo67 (limiteContas65 ⟨2025, 12, 31⟩ false true none) = ⟨2026, 8, 1⟩ := by
  decide +kernel

/-- The two periods counted one after the other may end before five months counted at once: for a
year closed on 30 November 2025, 28 April and not 30 April 2026. They may also end later: for a year
closed on 30 November 2026, 3 May and not 30 April 2027, because both ends pass. -/
theorem prazos_sucessivos67 :
    termo67 (limiteContas65 ⟨2025, 11, 30⟩ false false none) = ⟨2026, 4, 28⟩ ∧
    passaFim (addMonths ⟨2025, 11, 30⟩ 5) = ⟨2026, 4, 30⟩ ∧
    termo67 (limiteContas65 ⟨2026, 11, 30⟩ false false none) = ⟨2027, 5, 3⟩ ∧
    passaFim (addMonths ⟨2026, 11, 30⟩ 5) = ⟨2027, 4, 30⟩ := by
  decide +kernel

/-! ## CSC 65-A — first financial year -/

/-- Source: DL 262/1986 [anexo] art. 65-A (vigor 1996-01-08). In a company whose financial year differs from the
calendar year the first one lasts between 6 and 18 months (without prejudice to the IRC code). `fim` is its last day.
-/
def primeiroExercicioValido (anoCivil : Bool) (inicio fim : Date) : Bool :=
  anoCivil || (decide (addMonths inicio 6 ≤ fim.addDays 1) && decide (fim.addDays 1 ≤ addMonths inicio 18))

/-- IRC code (Lei 2/2014 [anexo] 8 n.ºs 1 and 8), auxiliary: outside liquidation a tax period has at most one year. -/
def periodoIRCAteUmAno (inicio fim : Date) : Bool := decide (fim.addDays 1 ≤ addMonths inicio 12)

/-- A first financial year of 18 months (1 January 2026 to 30 June 2027) is valid here, but cannot be one IRC tax
period: the reservation for the IRC code removes the top of the range for tax purposes. -/
theorem primeiro_exercicio_e_IRC :
    primeiroExercicioValido false ⟨2026, 1, 1⟩ ⟨2027, 6, 30⟩ = true ∧
    periodoIRCAteUmAno ⟨2026, 1, 1⟩ ⟨2027, 6, 30⟩ = false := by decide

/-! ## CSC 66-B — non-financial statement -/

/-- Three sizes of a company at the date of the balance sheet, or the three limits of DL 158/2009, 9 n.º 3. Workers
are an average, in hundredths. -/
structure Dimensao66B where
  totalDoBalanco : Cents
  volumeDeNegocios : Cents
  trabalhadores : Int

/-- Source: DL 262/1986 [anexo] art. 66-B n.º 11 b) (vigor 2017-08-02). Large company: exceeds at least two of the
three limits of art. 9 n.º 3 of DL 158/2009 in the wording of DL 98/2015. -/
def grandeEmpresa (lim e : Dimensao66B) : Bool :=
  decide (2 ≤ (if lim.totalDoBalanco < e.totalDoBalanco then 1 else 0) +
    (if lim.volumeDeNegocios < e.volumeDeNegocios then 1 else 0) +
    (if lim.trabalhadores < e.trabalhadores then 1 else 0))

/-- Source: DL 262/1986 [anexo] art. 66-B n.ºs 1 e 11 a) (vigor 2017-08-02). Company within n.º 1: large, a
public-interest entity (as qualified by the audit supervision regime) and more than 500 workers on average. -/
def abrangida66B (entidadeDeInteressePublico : Bool) (lim e : Dimensao66B) : Bool :=
  entidadeDeInteressePublico && grandeEmpresa lim e && decide (50000 < e.trabalhadores)

/-- The matters of n.º 2. -/
inductive Questao66B
  | ambientais | sociaisETrabalhadores | igualdadeMulheresHomens | naoDiscriminacao | direitosHumanos | corrupcaoESuborno
  deriving DecidableEq

def questoes66B : List Questao66B :=
  [.ambientais, .sociaisETrabalhadores, .igualdadeMulheresHomens, .naoDiscriminacao, .direitosHumanos, .corrupcaoESuborno]

structure Informacao66B where
  /-- a) -/
  modeloEmpresarial : Bool
  /-- sufficient information on the matter -/
  informacaoBastante : Questao66B → Bool
  aplicaPoliticas : Questao66B → Bool
  /-- b) and c): description of the policies, with due diligence, and their results -/
  politicasEResultados : Questao66B → Bool
  /-- n.º 3: clear and reasoned explanation for having no policy -/
  explicacaoDaFalta : Questao66B → Bool
  /-- d) -/
  principaisRiscos : Bool
  /-- e) -/
  indicadoresDeDesempenho : Bool
  /-- n.º 4 -/
  referenciaAMontantesAdequada : Bool
  referenciaAMontantes : Bool
  /-- n.º 6 -/
  recorreASistema : Bool
  sistemaEspecificado : Bool
  /-- n.º 5 -/
  omiteInformacoes : Bool
  /-- the result of `omissaoPermitida66B` -/
  omissaoPermitida : Bool

/-- Source: DL 262/1986 [anexo] art. 66-B n.º 5 (vigor 2017-08-02). Information may be omitted in exceptional cases,
on imminent facts or pending negotiations, with a reasoned and signed opinion that disclosure may seriously harm the
commercial position, if a correct and balanced understanding is not prevented. -/
def omissaoPermitida66B (casoExcepcional factosIminentesOuNegociacao parecerFundamentadoEAssinado prejuizoGrave
    impedeCompreensao : Bool) : Bool :=
  casoExcepcional && factosIminentesOuNegociacao && parecerFundamentadoEAssinado && prejuizoGrave && !impedeCompreensao

/-- Source: DL 262/1986 [anexo] art. 66-B n.ºs 2 a 6 (vigor 2017-08-02). The statement has the required contents: for
each matter the policies and results or, without a policy, an explanation; model, risks, indicators; the framework
used, if any. -/
def conteudo66B (i : Informacao66B) : Bool :=
  i.modeloEmpresarial && i.principaisRiscos && i.indicadoresDeDesempenho &&
  (questoes66B.all fun q => i.informacaoBastante q &&
    if i.aplicaPoliticas q then i.politicasEResultados q else i.explicacaoDaFalta q) &&
  (!i.referenciaAMontantesAdequada || i.referenciaAMontantes) && (!i.recorreASistema || i.sistemaEspecificado) &&
  (!i.omiteInformacoes || i.omissaoPermitida)

structure Isencoes66B where
  filial : Bool
  /-- the information on it and its subsidiaries is in a consolidated report under 508-C and 66-B, or equivalent EU
  rules -/
  incluidaEmRelatorioConsolidado : Bool
  relatorioSeparado : Bool
  mesmoExercicio : Bool
  informacaoDoSeparado : Informacao66B

/-- Source: DL 262/1986 [anexo] art. 66-B n.º 8 (vigor 2017-08-02). A separate report for the same year with the
information of n.º 2, drawn up under n.ºs 3 to 6, replaces the statement. -/
def separadoIsenta66B (i : Isencoes66B) : Bool :=
  i.relatorioSeparado && i.mesmoExercicio && conteudo66B i.informacaoDoSeparado

/-- Source: DL 262/1986 [anexo] art. 66-B n.ºs 1, 7 e 8 (vigor 2017-08-02). The management report must include the
statement. -/
def deveIncluirDemonstracao (entidadeDeInteressePublico : Bool) (lim e : Dimensao66B) (i : Isencoes66B) : Bool :=
  abrangida66B entidadeDeInteressePublico lim e && !(i.filial && i.incluidaEmRelatorioConsolidado) &&
  !separadoIsenta66B i

inductive Divulgacao66B
  | comORelatorioDeGestao
  | sitioNaInternet (disponivelEm : Date) (referidoNoRelatorioDeGestao : Bool)

/-- Source: DL 262/1986 [anexo] art. 66-B n.º 9 (vigor 2017-08-02). The separate report is published with the
management report, or on the company's website within six months of the balance sheet date and mentioned in the
management report. -/
def divulgacaoRegular66B (balanco : Date) : Divulgacao66B → Bool
  | .comORelatorioDeGestao => true
  | .sitioNaInternet d ref => decide (d ≤ passaFim (addMonths balanco 6)) && ref

/-- Source: DL 262/1986 [anexo] art. 66-B n.º 10 (vigor 2017-08-02). Presenting the statement or the separate report
dispenses with the non-financial performance references of art. 66 n.º 3. -/
def dispensaReferenciasDoArt66 (demonstracao relatorioSeparado : Bool) : Bool := demonstracao || relatorioSeparado

/-! ## CSC 68 — refusal to approve the accounts -/

inductive Seguimento68 | novasContas | reformaEmPontosConcretos (soJuizosSemCriterioLegal : Bool)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 68 n.º 1 (vigor 1900-01-01). When the proposal on the accounts is not approved,
the meeting must decide, with reasons, for new accounts or a reform on specific points. -/
def deliberacaoRegular68 (propostaAprovada : Bool) (seguimento : Option Seguimento68) (motivada : Bool) : Bool :=
  propostaAprovada || (seguimento.isSome && motivada)

/-- Source: DL 262/1986 [anexo] art. 68 n.º 2 (vigor 1900-01-01). In the eight days after that resolution the managers
may ask for a judicial inquiry, unless the reform concerns judgments for which the law sets no criteria. -/
def podemRequererInquerito68 (s : Seguimento68) (deliberacao requerimento : Date) : Bool :=
  decide (s ≠ .reformaEmPontosConcretos true) &&
    noPrazo deliberacao (passaFimEmJuizo (deliberacao.addDays 8)) requerimento

/-! ## CSC 72 — liability of the managers to the company -/

/-- Part of the manager in the act or omission: his own, another manager's, or a collective resolution. -/
inductive Participacao72
  | actoProprio | actoDeOutroGerente | naoParticipou | votouVencido | votouComAMaioria | absteveSe
  deriving DecidableEq

structure Facto72 where
  danoParaASociedade : Bool
  /-- act or omission in breach of legal or contractual duties -/
  pretericaoDeDeveres : Bool
  /-- n.º 5: rests on a resolution of the partners, even a voidable one -/
  assentaEmDeliberacaoDosSocios : Bool
  /-- n.º 6 -/
  parecerFavoravelDoOrgaoDeFiscalizacao : Bool

structure Gerente72 where
  participacao : Participacao72
  provouFaltaDeCulpa : Bool
  provouActuacaoInformada : Bool
  provouAusenciaDeInteressePessoal : Bool
  provouRacionalidadeEmpresarial : Bool
  /-- n.º 4: could have used a legal right to oppose the act, and did not -/
  podiaOporSe : Bool
  oposSe : Bool

/-- Source: DL 262/1986 [anexo] art. 72 n.º 2 (vigor 2006-06-30). Business judgment: the manager proves he acted
informed, free of personal interest and by criteria of business rationality (all three). -/
def excluidaPorRacionalidade (g : Gerente72) : Bool :=
  g.provouActuacaoInformada && g.provouAusenciaDeInteressePessoal && g.provouRacionalidadeEmpresarial

/-- Source: DL 262/1986 [anexo] art. 72 n.º 3 (vigor 2006-06-30). A manager who did not take part in the collective
resolution, or was outvoted, is not liable for it; one who abstained is. -/
def imputavel72 (g : Gerente72) : Bool :=
  decide (g.participacao = .actoProprio) || decide (g.participacao = .votouComAMaioria) ||
  decide (g.participacao = .absteveSe)

/-- Source: DL 262/1986 [anexo] art. 72 n.º 4 (vigor 2006-06-30). He answers jointly for acts he could have opposed by
a legal right and did not. -/
def oposicaoOmitida (g : Gerente72) : Bool := g.podiaOporSe && !g.oposSe

/-- Source: DL 262/1986 [anexo] art. 72 n.ºs 1 a 6 (vigor 2006-06-30). The manager is liable to the company. The
favourable opinion or consent of the supervisory body changes nothing. -/
def respondePeranteSociedade (f : Facto72) (g : Gerente72) : Bool :=
  f.danoParaASociedade && f.pretericaoDeDeveres && !f.assentaEmDeliberacaoDosSocios &&
  !g.provouFaltaDeCulpa && !excluidaPorRacionalidade g &&
  (imputavel72 g || oposicaoOmitida g)

inductive Forma72 | livroDeActas | escritoAoOrgaoDeFiscalizacao | peranteNotarioOuConservador
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 72 n.º 3, final part (vigor 2006-06-30). The outvoted manager may record his vote
within five days: in the minute book, in writing to the supervisory body if there is one, or before a notary or
registrar. -/
def declaracaoDeVotoValida (p : Participacao72) (haOrgaoDeFiscalizacao : Bool) (f : Forma72)
    (deliberacao declaracao : Date) : Bool :=
  decide (p = .votouVencido) && (decide (f ≠ .escritoAoOrgaoDeFiscalizacao) || haOrgaoDeFiscalizacao) &&
  noPrazo deliberacao (passaFim (deliberacao.addDays 5)) declaracao

/-- Being outvoted is not always enough: a manager who lost the vote and did not use an available right to oppose the
act is liable like the others. -/
theorem vencido_que_nao_se_opos (f : Facto72) (g : Gerente72) (h1 : f.danoParaASociedade = true)
    (h2 : f.pretericaoDeDeveres = true) (h3 : f.assentaEmDeliberacaoDosSocios = false)
    (h4 : g.provouFaltaDeCulpa = false) (h5 : excluidaPorRacionalidade g = false)
    (hv : g.participacao = .votouVencido) :
    respondePeranteSociedade f g = oposicaoOmitida g := by
  simp [respondePeranteSociedade, imputavel72, *]

/-! ## CSC 74 to 77 — clauses, waiver and actions for liability -/

inductive Clausula74
  | excluiOuLimitaResponsabilidade
  /-- makes the action of art. 77 depend on an opinion or resolution of the partners -/
  | subordinaAccaoDoArt77AosSocios
  /-- makes the action depend on a prior court decision on the cause of liability or the removal of the person liable -/
  | exigeDecisaoJudicialPrevia
  | outra
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 74 n.º 1 (vigor 2006-06-30). Void clauses on the liability of founders and
managers, whether or not in the company's contract. -/
def clausulaNula74 (c : Clausula74) (_insertaNoContratoDeSociedade : Bool) : Bool := decide (c ≠ .outra)

structure Deliberacao74 where
  expressa : Bool
  /-- approved by the majority required in that type of company -/
  aprovada : Bool
  votouPossivelResponsavel : Bool
  /-- share capital of those who voted against -/
  capitalContra : Cents
  capitalSocial : Cents

/-- The votes against represent at least 10% of the share capital. -/
def minoriaVeta74 (d : Deliberacao74) : Bool := peloMenosPct d.capitalContra d.capitalSocial 10

/-- Source: DL 262/1986 [anexo] art. 74 n.º 2 (vigor 2006-06-30). The company may waive or settle its claim only by an
express resolution without the contrary vote of a minority of at least 10% of the capital; those possibly liable do
not vote. -/
def renunciaValida74 (d : Deliberacao74) : Bool :=
  d.expressa && d.aprovada && !d.votouPossivelResponsavel && !minoriaVeta74 d

/-- Source: DL 262/1986 [anexo] art. 74 n.º 3 (vigor 2006-06-30). Approving the accounts or the management is a waiver
only if the facts were expressly made known to the partners before and the vote met the requirements of n.º 2. -/
def aprovacaoDasContasImplicaRenuncia (factosLevadosAoConhecimentoAntes : Bool) (d : Deliberacao74) : Bool :=
  factosLevadosAoConhecimentoAntes && d.aprovada && !d.votouPossivelResponsavel && !minoriaVeta74 d

/-- One vote on the action of art. 75; `visado`: the voter's own liability is at stake. -/
structure Voto75 where
  votos : Int
  aFavor : Bool
  visado : Bool

def somaVotos75 (vs : List Voto75) (sentido : Bool) : Int :=
  ((vs.filter fun v => !v.visado && v.aFavor == sentido).map (·.votos)).foldr (· + ·) 0

/-- Source: DL 262/1986 [anexo] art. 75 n.ºs 1 e 3 (vigor 1900-01-01). The resolution to sue passes by simple majority
of the votes cast, without those whose liability is at stake. -/
def deliberacaoDeAccao75 (vs : List Voto75) : Bool := decide (somaVotos75 vs false < somaVotos75 vs true)

/-- Source: DL 262/1986 [anexo] art. 75 n.º 1 (vigor 1900-01-01). The action of the company needs that resolution and
must be brought within six months of it. -/
def accaoDaSociedade75 (aprovada : Bool) (deliberacao accao : Date) : Bool :=
  aprovada && noPrazo deliberacao (passaFimEmJuizo (addMonths deliberacao 6)) accao

/-- Source: DL 262/1986 [anexo] art. 75 n.º 1, final part (vigor 1900-01-01). The partners may appoint special
representatives to exercise the claim. -/
def sociosPodemDesignarRepresentantes (deliberouExercerDireito : Bool) : Bool := deliberouExercerDireito

/-- Source: DL 262/1986 [anexo] art. 75 n.º 2 (vigor 1900-01-01). The action and the removal of the managers held
liable may be decided if in the notice, or in any case in the meeting that examines the annual accounts. -/
def podeDeliberar75 (constaDaConvocatoria assembleiaDeContas : Bool) : Bool := constaDaConvocatoria || assembleiaDeContas

/-- Source: DL 262/1986 [anexo] art. 75 n.º 2, final part (vigor 1900-01-01). A manager held liable by the meeting
cannot be appointed again while the action is pending. -/
def podeSerDesignado75 (consideradoResponsavel accaoPendente : Bool) : Bool := !(consideradoResponsavel && accaoPendente)

/-- Source: DL 262/1986 [anexo] art. 76 n.º 1 (vigor 1900-01-01). The court appoints other representatives for the
company if it resolved to claim and partners with at least 5% of the capital ask, when the partners appointed nobody
or a replacement is justified. -/
def tribunalNomeia76 (sociedadeDeliberou : Bool) (capitalDosRequerentes capitalSocial : Cents)
    (sociosNomearam justificaSeSubstituicao : Bool) : Bool :=
  sociedadeDeliberou && peloMenosPct capitalDosRequerentes capitalSocial 5 && (!sociosNomearam || justificaSeSubstituicao)

/-- Source: DL 262/1986 [anexo] art. 76 n.º 2 (vigor 1900-01-01). What the court-appointed representatives may claim
from the company in the same case: their expenses and the remuneration fixed by the court. -/
def creditoDosRepresentantes76 (despesas remuneracaoFixada : Cents) : Cents := despesas + remuneracaoFixada

/-- Source: DL 262/1986 [anexo] art. 76 n.º 3 (vigor 1900-01-01). If the company lost entirely, the minority that
asked for the appointment repays the court costs and the other expenses caused by it. -/
def reembolsoDaMinoria76 (decaiuTotalmente : Bool) (custas outrasDespesasDaNomeacao : Cents) : Cents :=
  if decaiuTotalmente then custas + outrasDespesasDaNomeacao else 0

/-- Minimum holding of art. 77 n.º 1, in per cent. -/
def minimo77 (admitidaEmMercadoRegulamentado : Bool) : Int := if admitidaEmMercadoRegulamentado then 2 else 5

/-- Source: DL 262/1986 [anexo] art. 77 n.º 1 (vigor 2006-06-30). One or more partners who together hold at least 5%
of the capital (2% if shares are admitted to a regulated market) may sue the managers for the company's loss when the
company has not. It does not depend on any claim for their own losses. -/
def accaoDosSocios77 (participacoes : List Cents) (capitalSocial : Cents) (admitida sociedadeJaPediu : Bool) : Bool :=
  peloMenosPct (participacoes.foldr (· + ·) 0) capitalSocial (minimo77 admitida) && !sociedadeJaPediu

inductive Suporte77 | socios | sociedade
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 77 n.º 2 (vigor 2006-06-30). The partners may charge one or some of them to
represent them; the cost is theirs. -/
def custoDaRepresentacao77 : Suporte77 := .socios

/-- Source: DL 262/1986 [anexo] art. 77 n.º 3 (vigor 2006-06-30). The case goes on although some of those partners
lose that quality or withdraw while it is pending. -/
def instanciaProssegue77 (propostaRegularmente _perdaDeQualidadeOuDesistencia : Bool) : Bool := propostaRegularmente

/-- Source: DL 262/1986 [anexo] art. 77 n.º 4 (vigor 2006-06-30). The company must be joined, through its
representatives. -/
def sociedadeChamada77 (accaoPropostaPorSocios : Bool) : Bool := accaoPropostaPorSocios

inductive Pedido77 | decisaoPrevia | caucaoDoAutor
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 77 n.º 5 (vigor 2006-06-30). A defendant who alleges that the claimant mainly
pursues interests the law does not protect may ask for a prior decision on that or for security. -/
def pedidosDoReu77 (alegaInteressesDiversos : Bool) : List Pedido77 :=
  if alegaInteressesDiversos then [.decisaoPrevia, .caucaoDoAutor] else []

/-- A minority that can sue for the company cannot always stop it from waiving the claim: with 5% to less than 10% of
the capital it has the action of art. 77 but no veto under art. 74 n.º 2. -/
theorem minoria_accao_sem_veto (x capital : Cents) (d : Deliberacao74) (h1 : capital * 5 ≤ x * 100)
    (h2 : x * 100 < capital * 10) (hc : d.capitalContra = x) (hs : d.capitalSocial = capital) (adm : Bool) :
    accaoDosSocios77 [x] capital adm false = true ∧ minoriaVeta74 d = false := by
  constructor
  · cases adm <;> simp [accaoDosSocios77, peloMenosPct, minimo77] <;> unfold Cents at * <;> omega
  · simp [minoriaVeta74, peloMenosPct, hc, hs]; unfold Cents at *; omega

/-- If those possibly liable hold more than 90% of the capital, the other partners together never reach the 10% veto. -/
theorem veto_inalcancavel (d : Deliberacao74) (capitalDosResponsaveis : Cents)
    (h : d.capitalSocial * 90 < capitalDosResponsaveis * 100)
    (hr : d.capitalContra ≤ d.capitalSocial - capitalDosResponsaveis) : minoriaVeta74 d = false := by
  simp [minoriaVeta74, peloMenosPct]; unfold Cents at *; omega

/-- In a listed company partners with 2% to less than 5% may sue under art. 77, but once the company itself resolves
to claim they cannot ask the court for special representatives under art. 76, which keeps 5% for every company. -/
theorem cotada_77_sem_76 (x capital : Cents) (h1 : capital * 2 ≤ x * 100) (h2 : x * 100 < capital * 5)
    (nomearam justifica : Bool) :
    accaoDosSocios77 [x] capital true false = true ∧ tribunalNomeia76 true x capital nomearam justifica = false := by
  constructor
  · simp [accaoDosSocios77, peloMenosPct, minimo77]; unfold Cents at *; omega
  · have h : ¬ (capital * 5 ≤ x * 100) := by unfold Cents at *; omega
    simp [tribunalNomeia76, peloMenosPct, h]

end Law.Acts.DL_262_1986.P001
