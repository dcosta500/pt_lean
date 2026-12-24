import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Majorias.Votes

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): capital increase and usufruct, comandita, sociedades coligadas, crimes

## Articles formalized
CSC 460 (pre-emption right limited or suppressed), 462 (capital increase and usufruct), 464 (dissolution of the sociedade
anónima); sociedades em comandita: 471 (removal of managers), 473 (dissolution), 476 (amendments);
sociedades coligadas: 483 (simple participation), 485 (reciprocal participations), 489 (supervening total control),
490 (acquisitions aiming at total control), 492 (grupo paritário), 494 (contrato de subordinação), 497 (opposition),
499 (option of the free members), 501 (liability to creditors), 506 (end of the contract), 508-A and 508-G (consolidated
accounts and non-financial statement); crimes: 509 to 514.

## Modelling choices and readings
* Periods in months end on the corresponding day (`Law.Prazos.addMonths`); "nos n dias seguintes"
  to day `d` has `d + n` as last day. "Oito dias" (462 n.º 2) is counted as such; the Código
  Civil, art. 279 d), treats it as one week, which ends one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in the
  durations of 464 n.º 3, 501 n.º 2 and 506, nor in the minimum of 30 days of 490 n.º 5.
* 490 n.º 6 and 497: the action or opposition is an act in court, so the judicial holidays count
  as Sundays and the end passes them (Código Civil, art. 279 e), second part; `passaFimEmJuizo`).
  In the other reading an action can be filed during the judicial holidays, so they are not like
  Sundays and the end passes only Sundays and holidays.
* 499 n.º 1: the option is not an act in court, but it is made "dentro do prazo fixado para a
  oposição", so it ends on the same day. In the other reading only the length of the period is
  taken, and its end passes only Sundays and holidays.
* 460 n.º 4 and 464 n.º 1 use the qualified majority of CSC 383 n.ºs 2-3 and 386 n.ºs 3-5 (`Law.Majorias.Votes`), because a
  capital increase amends the contract. A contract clause can only add to it: a lower one changes nothing.
* 462 n.º 2: the letter is counted from its dispatch, as in CSC 459 n.º 3. The usufrutuário receives the right for what is
  left of the pre-emption period; the text gives no separate period.
* 471: "votos apurados" are the votes counted in the meeting (an input); a simple majority is more than half of them.
* 473 n.ºs 3-4: if both classes are missing, the automatic dissolution of n.º 4 prevails after its 90 days.
* 476: if the contract waives the unanimity, whether its own requirement is met is an input.
* 483: the text reads "uma delas é titular", so a holding in either direction is enough.
* 485 n.º 2: if only one company has communicated, the silent one is treated as the later. n.º 3: the suspended rights are
  those of the shares acquired in breach, limited to the excess over 10 %. They are counted in tenths of the unit, so
  that 10 % of the capital is exact. n.º 4: the exempt acquisitions of CSC 487 n.º 1 stay under n.º 3.
* 490 n.º 5: "oportunamente" needs the six months of n.º 2, which start with the communication. If the communication was
  omitted, `limiteOfertaLiteral` gives no end and `limiteOfertaProtectora` counts as if it had been made on its last
  day; `leituras490` shows that they differ only in that case.
* 492 n.º 4: equal participation is read as the same positive number of seats for each company.
* 497 n.º 3: the contract is forbidden before the period is over "ou" before the known oppositions are decided, so it is
  allowed only when both have happened.
* 490 n.º 6: for lack of an offer the action opens on the day after the period given ends, because
  until then the offer can still be made. In both cases it closes 30 days after the end or the
  receipt.
* 490 n.ºs 1, 2 and 5: the six months of `limiteOfertaProtectora` run from the passed end of the 30
  days.
* 508-G n.º 3: a group with no policy on any matter has no results to state.
* 508-G n.º 8: the exemption is tied to a separate report with the full contents of n.º 2; whether it was also published as
  n.º 9 requires (`publicidadeRegular508G`) is not made a condition of the exemption, which the text does not state.
* 506 n.º 1: an exercise is complete if the contract was in force from its first to its last day. Both companies are
  taken to close their accounts in the same month. n.º 5 repeats the authorization already required by n.º 4.
* 508-G n.º 11 b): the three limits are parameters, because the article refers to the wording of DL 98/2015, and the
  consolidated text of DL 158/2009 now has other amounts. The rule of two consecutive periods of DL 158/2009 (9-A) is applied.
* Crimes: the result is the maximum of the prison term in months; every frame has a fine as alternative (the general limits
  of the Código Penal are not restated). "Em violação da lei" is an input.
* 509 n.º 2: the reservation of a heavier penalty is written only for n.º 2, and is not extended to n.º 3.
* 512 n.º 2: the conduct of the member refers to the redemption described in n.º 1, so it must also be unlawful and lack
  the consent of the holder of the right.
* 513 n.º 1: "acima desse limite" is read as "not below" it, the limit being recalculated with the reduced capital.

## Findings
* `quotas_sem_registo490`: 490 n.º 2 allows a consideration in own quotas, but the deposit of n.º 4 lists only "dinheiro,
  acções ou obrigações". If the list is exhaustive, an acquisition paid in quotas can never be registered.
* `nenhuma_impedida485`: 485 n.º 2 bars only the company that communicated later. If neither has
  communicated, no company is barred.

## Left out
The procedure of the opposition (497 n.º 2, by reference to the merger) beyond the duty to inform; the amount of the
guaranteed profits (CSC 500); attempt, aggravation and waiver of the penalty (CSC 527).
-/

namespace Law.Acts.DL_262_1986.P009

open Law Law.Prazos

/-! ## Helpers -/

/-- The end of a period for an act in court, passed from a Sunday, a holiday or a day of the
judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaFimEmJuizo (fim : Date) : Date := Date.ofDays (ccEndJuizo calendario fim.toDays 0)

/-- `x` is after `d` (or on it) and in the period of `n` days after it, whose end passes. -/
def nosDiasSeguintes (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (d.addDays n))

/-- `x` is after `d` (or on it) and in the period of `n` months after it, whose end passes. -/
def nosMesesSeguintes (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (addMonths d n))

/-- A vote in the general meeting of a sociedade anónima. Shares in `impedidas` belong to holders barred from voting. -/
structure Votacao where
  capital : Nat
  capitalPresente : Nat
  impedidas : Nat
  capitalAFavor : Nat
  votosAFavor : Nat
  votosContra : Nat
  segundaConvocacao : Bool

/-- A higher majority required by the contract, as a fraction `num / den`. -/
inductive ExigenciaContratual
  | nenhuma
  | dosVotosEmitidos (num den : Nat)
  | doCapital (num den : Nat)

/-- Legal majority for the matters of CSC 383 n.º 2, in first or second call (auxiliary: CSC 383 and 386). -/
def maioriaLegalSA (v : Votacao) : Prop :=
  if v.segundaConvocacao then
    Majorias.Votes.saSecondCallQualified v.capital v.capitalPresente v.votosAFavor v.votosContra
  else Majorias.Votes.saFirstCallQualified v.capital v.capitalPresente v.votosAFavor v.votosContra

/-- The contract's own majority. One fixed on the capital leaves out the barred shares (auxiliary: CSC 386 n.º 5). -/
def maioriaContratual (e : ExigenciaContratual) (v : Votacao) : Prop :=
  match e with
  | .nenhuma => True
  | .dosVotosEmitidos num den => num * (v.votosAFavor + v.votosContra) ≤ den * v.votosAFavor
  | .doCapital num den => num * (v.capital - v.impedidas) ≤ den * v.capitalAFavor

/-! ## CSC 460 — pre-emption right -/

/-- The capital increase to which the limitation or suppression refers. -/
inductive Aumento460
  /-- Voted by a general meeting; `mesmaAssembleia`: the one that also decides on the pre-emption right. -/
  | daAssembleia (mesmaAssembleia : Bool)
  /-- Decided, or to be decided, by the management body; `autorizado`: under CSC 456. -/
  | doOrgaoDeAdministracao (autorizado : Bool)

/-- The written report of n.º 5, with its required contents. -/
structure Relatorio460 where
  justificacao : Bool
  modoDeAtribuicao : Bool
  condicoesDeLiberacao : Bool
  precoDeEmissao : Bool
  criteriosDoPreco : Bool

/-- Source: DL 262/1986 [anexo] art. 460 n.º 5 (vigor 1900-01-01). A proposal of the management body needs a written
report with all five contents; a proposal from someone else does not. -/
def relatorioEmOrdem460 (propostaDaAdministracao : Bool) (r : Option Relatorio460) : Bool :=
  !propostaDaAdministracao || r.any fun r =>
    r.justificacao && r.modoDeAtribuicao && r.condicoesDeLiberacao && r.precoDeEmissao && r.criteriosDoPreco

/-- Source: DL 262/1986 [anexo] art. 460 n.ºs 1 to 5 (vigor 1900-01-01). The pre-emption right is validly limited or
suppressed only by the general meeting that votes the increase, or for an increase of the management body; the
company's interest must justify it, and the vote is separate and by the majority required for the increase. -/
def preferenciaLimitavel460 (a : Aumento460) (interesseSocialJustifica emSeparado propostaDaAdministracao : Bool)
    (r : Option Relatorio460) (e : ExigenciaContratual) (v : Votacao) : Prop :=
  (match a with
    | .daAssembleia mesma => mesma = true
    | .doOrgaoDeAdministracao autorizado => autorizado = true) ∧
  interesseSocialJustifica = true ∧ emSeparado = true ∧
  relatorioEmOrdem460 propostaDaAdministracao r = true ∧
  maioriaLegalSA v ∧ maioriaContratual e v

/-! ## CSC 462 — capital increase and usufruct -/

inductive Titular462 | raiz | usufrutuario | ambos
  deriving DecidableEq

/-- How the shareholders were told of the period (CSC 459). -/
inductive Aviso462 | anuncio | comunicacaoEscrita
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 462 n.º 2 (vigor 1986-11-29). Days the titular da raiz has to exercise the right:
8 from the announcement, 10 from the written communication. -/
def diasDaRaiz462 : Aviso462 → Nat
  | .anuncio => 8
  | .comunicacaoEscrita => 10

/-- Minimum pre-emption period (auxiliary: CSC 459 n.º 3). -/
def minimoPreferencia459 : Aviso462 → Nat
  | .anuncio => 15
  | .comunicacaoEscrita => 21

/-- For use while the pre-emption period runs: its end is not checked. `exercicioRaiz` is the day
the titular da raiz exercised the right.
Source: DL 262/1986 [anexo] art. 462 n.ºs 1 and 2 (vigor 1986-11-29). Who may take part in the
increase on day `hoje`: whoever the parties agreed; without agreement the titular da raiz, and the
usufrutuário once the 8 or 10 days have passed without the former exercising the right. -/
def titularDoDireito462 (acordo : Option Titular462) (aviso : Aviso462) (dataAviso : Date)
    (exercicioRaiz : Option Date) (hoje : Date) : Titular462 :=
  match acordo with
  | some t => t
  | none =>
    let limite := passaFim (dataAviso.addDays (diasDaRaiz462 aviso))
    if decide (hoje ≤ limite) || exercicioRaiz.any (fun x => decide (x ≤ limite)) then .raiz else .usufrutuario

/-- Source: DL 262/1986 [anexo] art. 462 n.º 3 (vigor 1986-11-29). A written communication, when required, goes to both. -/
def destinatarios462 (comunicacaoDevida : Bool) : List Titular462 :=
  if comunicacaoDevida then [.raiz, .usufrutuario] else []

/-- The right acquired over the new share. -/
inductive Direito462 | propriedadePlena | sujeitaAUsufruto
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 462 n.º 4 (vigor 1986-11-29). The new share belongs in full ownership to the person
who exercised the right, unless the parties agreed that the usufruct extends to it. -/
def novaAccao462 (quemExerceu : Titular462) (acordoDeUsufruto : Bool) : Titular462 × Direito462 :=
  (quemExerceu, if acordoDeUsufruto then .sujeitaAUsufruto else .propriedadePlena)

/-- Source: DL 262/1986 [anexo] art. 462 n.º 5 (vigor 1986-11-29). Either may sell the rights if neither wants to
exercise the pre-emption. -/
def podeVenderDireitos462 (raizQuerExercer usufrutuarioQuerExercer : Bool) : Bool :=
  !raizQuerExercer && !usufrutuarioQuerExercer

/-- Source: DL 262/1986 [anexo] art. 462 n.º 5 (vigor 1986-11-29). Division of the price `quantia` in proportion to the
value of each right at that moment, stated exactly (no rounding rule is given). -/
def Reparticao462 (quantia valorRaiz valorUsufruto parteRaiz parteUsufruto : Cents) : Prop :=
  parteRaiz + parteUsufruto = quantia ∧ parteRaiz * (valorRaiz + valorUsufruto) = quantia * valorRaiz

/-- If the titular da raiz is silent, the minimum pre-emption period leaves the usufrutuário 7 days
after an announcement and 11 after a letter, counted before any end passes. Fewer may be left when
the end of the titular da raiz passes: after a letter of 1 October 2026 it goes from Sunday the 11th
to Monday the 12th, and 10 days are left until the 22nd. -/
theorem dias_restantes_usufrutuario462 (a : Aviso462) (prazo : Nat) (h : minimoPreferencia459 a ≤ prazo) :
    prazo - diasDaRaiz462 a ≥ match a with | .anuncio => 7 | .comunicacaoEscrita => 11 := by
  cases a
  · have h' : 15 ≤ prazo := h
    show prazo - 8 ≥ 7
    omega
  · have h' : 21 ≤ prazo := h
    show prazo - 10 ≥ 11
    omega

/-! ## CSC 464 — dissolution of the sociedade anónima -/

/-- Source: DL 262/1986 [anexo] art. 464 n.º 1 (vigor 2006-06-30). The resolution to dissolve needs the quorum and the
majority of CSC 383 n.ºs 2-3 and 386 n.ºs 3-5, and any higher majority or other requirement of the contract. -/
def dissolucaoDeliberada464 (e : ExigenciaContratual) (outrosRequisitosCumpridos : Bool) (v : Votacao) : Prop :=
  maioriaLegalSA v ∧ maioriaContratual e v ∧ outrosRequisitosCumpridos = true

/-- Source: DL 262/1986 [anexo] art. 464 n.º 2 (vigor 2006-06-30). A clause that makes the mere will of one or more
members a cause of dissolution has effect only if that will is expressed in the resolution of n.º 1. -/
def causaContratualValida464 (simplesVontadeDeSocios manifestadaNaDeliberacao : Bool) : Bool :=
  !simplesVontadeDeSocios || manifestadaNaDeliberacao

/-- Source: DL 262/1986 [anexo] art. 464 n.º 3 (vigor 2006-06-30). Administrative dissolution: the number of
shareholders has been below the legal minimum for more than one year (since `abaixoDesde`), unless one of them is a
public legal person or an equivalent entity. The minimum (CSC 273) is a parameter. -/
def dissolucaoAdministrativa464 (accionistas minimoLegal : Nat) (abaixoDesde hoje : Date)
    (accionistaPublico : Bool) : Bool :=
  decide (accionistas < minimoLegal) && decide (addMonths abaixoDesde 12 < hoje) && !accionistaPublico

/-! ## CSC 471, 473, 476 — sociedades em comandita -/

/-- Votes of each class: all the votes that belong to it, and those in favour. -/
structure VotosComandita where
  totalComanditados : Nat
  totalComanditarios : Nat
  favorComanditados : Nat
  favorComanditarios : Nat

/-- Two thirds of the votes that belong to each class, not only of those cast. -/
def DoisTercosDeCadaClasse (v : VotosComandita) : Prop :=
  2 * v.totalComanditados ≤ 3 * v.favorComanditados ∧ 2 * v.totalComanditarios ≤ 3 * v.favorComanditarios

inductive Classe | comanditado | comanditario
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 471 n.ºs 1 to 3 (vigor 1900-01-01). Removal of a managing member: a comanditado
without justa causa needs two thirds of the votes of each class; a comanditado with justa causa, and a comanditário
in any case, need only a simple majority of the votes counted in the meeting (`apurados`). -/
def Destituido471 (gerente : Classe) (justaCausa : Bool) (v : VotosComandita) (apurados : Nat) : Prop :=
  if gerente = .comanditado ∧ justaCausa = false then DoisTercosDeCadaClasse v
  else 2 * (v.favorComanditados + v.favorComanditarios) > apurados

/-- A comanditado manager with more than one third of the votes of his class, who does not vote for his own removal,
cannot be removed without justa causa, whatever the comanditários vote. -/
theorem gerente_inamovivel471 (v : VotosComandita) (apurados doGerente : Nat)
    (h : v.favorComanditados + doGerente ≤ v.totalComanditados) (hm : v.totalComanditados < 3 * doGerente) :
    ¬ Destituido471 .comanditado false v apurados := by
  simp only [Destituido471, DoisTercosDeCadaClasse, and_self, if_true]
  omega

/-- Source: DL 262/1986 [anexo] art. 473 n.º 1 (vigor 2006-06-30). Dissolution by resolution: two thirds of the votes
that belong to each class. -/
def DissolucaoDeliberada473 (v : VotosComandita) : Prop := DoisTercosDeCadaClasse v

inductive Efeito473
  | nenhum
  /-- Dissolution by administrative decision is possible. -/
  | dissolucaoAdministrativaPossivel
  /-- Inside the 90 days for regularization. -/
  | prazoDeRegularizacao
  | dissolvida
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 473 n.ºs 2 to 4 (vigor 2006-06-30). Effect of the disappearance of a whole class.
No comanditários: the company may be dissolved administratively. No comanditados since `d`: if not regularized in the
following 90 days, it is dissolved at once; a later regularization comes too late. -/
def efeito473 (faltamComanditarios : Bool) (faltamComanditadosDesde regularizadaEm : Option Date)
    (hoje : Date) : Efeito473 :=
  let soAdministrativa := if faltamComanditarios then Efeito473.dissolucaoAdministrativaPossivel else .nenhum
  match faltamComanditadosDesde with
  | none => soAdministrativa
  | some d =>
    let limite := passaFim (d.addDays 90)
    if regularizadaEm.any (fun r => decide (r ≤ limite) && decide (r ≤ hoje)) then soAdministrativa
    else if limite < hoje then .dissolvida
    else if faltamComanditarios then .dissolucaoAdministrativaPossivel
    else .prazoDeRegularizacao

/-- No comanditados since 3 August 2026: day 90 is Sunday 1 November, so a regularization of the
Monday is in time. -/
example : efeito473 false (some ⟨2026, 8, 3⟩) (some ⟨2026, 11, 2⟩) ⟨2026, 11, 3⟩ = .nenhum := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 476 (vigor 1900-01-01). Amendment, merger, division or transformation: all the
comanditados and comanditários with at least two thirds of the capital held by that class. The contract may waive the
unanimity (`regraPropria = some b`: `b` says if its own requirement is met) or raise the two thirds (`majorada`). -/
def AlteracaoAprovada476 (comanditados comanditadosAFavor : Nat) (capitalComanditarios capitalAFavor : Nat)
    (regraPropria : Option Bool) (majorada : Option (Nat × Nat)) : Prop :=
  (match regraPropria with
    | none => comanditadosAFavor = comanditados
    | some cumprida => cumprida = true) ∧
  2 * capitalComanditarios ≤ 3 * capitalAFavor ∧
  (match majorada with
    | none => True
    | some (num, den) => num * capitalComanditarios ≤ den * capitalAFavor)

/-- Without special clauses, and with one vote per comanditado and per unit of capital, it is easier to dissolve the
company than to amend its contract: a vote that allows the amendment allows the dissolution, and three comanditados
with one against can dissolve but not amend. -/
theorem dissolver_mais_facil_que_alterar :
    (∀ n f c k : Nat, AlteracaoAprovada476 n f c k none none → DissolucaoDeliberada473 ⟨n, c, f, k⟩) ∧
    DissolucaoDeliberada473 ⟨3, 3, 2, 3⟩ ∧ ¬ AlteracaoAprovada476 3 2 3 3 none none := by
  refine ⟨?_, ?_, ?_⟩
  · intro n f c k h
    simp only [AlteracaoAprovada476, DissolucaoDeliberada473, DoisTercosDeCadaClasse] at *
    omega
  · simp [DissolucaoDeliberada473, DoisTercosDeCadaClasse]
  · simp [AlteracaoAprovada476]

/-! ## CSC 483 — simple participation -/

/-- What one company holds in another, with the holdings treated as its own. -/
structure Participacao where
  directa : Nat
  /-- Held by companies dependent on it, directly or indirectly, or in a group with it. -/
  porDependentesOuGrupo : Nat
  /-- Held by a person on behalf of any of these companies. -/
  porConta : Nat
  /-- Capital of the company in which it participates. -/
  capital : Nat

/-- Source: DL 262/1986 [anexo] art. 483 n.º 2 (vigor 1900-01-01). Holding that counts for the 10 %: own shares, those
of dependent or group companies, and those held by someone on behalf of any of them. -/
def montante483 (p : Participacao) : Nat := p.directa + p.porDependentesOuGrupo + p.porConta

/-- At least 10 % of the capital. -/
def atinge10 (montante capital : Nat) : Bool := decide (capital ≤ 10 * montante)

/-- Source: DL 262/1986 [anexo] art. 483 n.º 1 (vigor 1900-01-01). Simple participation: one of the companies holds 10 %
or more of the other, and no reciprocal participation, control or group relation exists between them. -/
def simplesParticipacao483 (aEmB bEmA : Participacao) (reciprocas dominio grupo : Bool) : Bool :=
  (atinge10 (montante483 aEmB) aEmB.capital || atinge10 (montante483 bEmA) bEmA.capital) &&
    !reciprocas && !dominio && !grupo

/-! ## CSC 485 — reciprocal participations -/

/-- Source: DL 262/1986 [anexo] art. 485 n.º 1 (vigor 1987-07-13). The duties start when both holdings reach 10 % of the
capital of the company in which they are held. -/
def reciprocas485 (aEmB capitalB bEmA capitalA : Nat) : Bool := atinge10 aEmB capitalB && atinge10 bEmA capitalA

inductive Sociedade | a | b
  deriving DecidableEq

/-- Two communications of the same day are not told apart, because a `Date` has no hours.
Source: DL 262/1986 [anexo] art. 485 n.º 2 (vigor 1987-07-13). The company that may not
acquire more shares of the other, once the participations are reciprocal (n.º 1): the one that
made the later communication (CSC 484 n.º 1); a silent one counts as later than one that did
communicate. The text names none if neither communicated. -/
def impedida485 (reciprocas : Bool) (comunicacaoA comunicacaoB : Option Date) : Option Sociedade :=
  if !reciprocas then none else
  match comunicacaoA, comunicacaoB with
  | some x, some y => if x < y then some .b else if y < x then some .a else none
  | some _, none => some .b
  | none, some _ => some .a
  | none, none => none

/-- **Finding.** Even with reciprocal participations, no company is barred from new acquisitions if
neither has communicated. -/
theorem nenhuma_impedida485 : impedida485 true none none = none := rfl

/-- What happens to an acquisition. -/
inductive Consequencia485
  | semLimitacao
  | nula
  /-- Valid, but the rights of this number of tenths of a unit of capital cannot be exercised. -/
  | direitosSuspensos (decimos : Nat)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 485 n.ºs 3 and 4 (vigor 1987-07-13). An acquisition in breach of n.º 2 is not null,
but the rights of the shares so acquired are suspended for the part above 10 % of the capital. If the other company also
controls the acquirer, CSC 487 n.º 2 prevails: the act is null, unless bought on the stock exchange, and then the
suspension covers all the shares so acquired. `adquiridas` are the new shares, `total` the holding after them, and
`excepcao487` marks the acquisitions allowed by CSC 487 n.º 1 (gratuitous, in execution, or in division). -/
def consequencia485 (violaN2 adquirenteDominada excepcao487 emBolsa : Bool) (adquiridas total capital : Nat) :
    Consequencia485 :=
  if adquirenteDominada && !excepcao487 then
    if emBolsa then .direitosSuspensos (10 * adquiridas) else .nula
  else if violaN2 then .direitosSuspensos (min (10 * adquiridas) (10 * total - capital))
  else .semLimitacao

inductive Direito485 | voto | lucros | partilhaDaLiquidacao | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 485 n.º 3 (vigor 1987-07-13). In the suspended part only the right to share in the
proceeds of the liquidation can be exercised. -/
def exerciciavel485 (naParteSuspensa : Bool) (d : Direito485) : Bool :=
  !naParteSuspensa || d == .partilhaDaLiquidacao

/-- Source: DL 262/1986 [anexo] art. 485 n.º 3 (vigor 1987-07-13). The obligations attached to the shares remain, and the
directors answer, in general terms, for the damage to the company from creating and keeping the situation. -/
def responsabilidadeAdministradores485 (violaN2 danoDaSociedade pressupostosGerais : Bool) : Bool :=
  violaN2 && danoDaSociedade && pressupostosGerais

/-- The mentions of n.º 5 in a publication or declaration of holdings. -/
structure Mencao485 where
  existencia : Bool
  montante : Bool
  partesSemExercicioDeDireitos : Bool

/-- Source: DL 262/1986 [anexo] art. 485 n.º 5 (vigor 1987-07-13). When the law requires holdings to be published or
declared, it must be said whether reciprocal participations exist and, if so, their amount and the shares whose rights
cannot be exercised. -/
def mencaoCompleta485 (publicacaoImposta haReciprocas : Bool) (m : Mencao485) : Bool :=
  !publicacaoImposta || (m.existencia && (!haReciprocas || (m.montante && m.partesSemExercicioDeDireitos)))

/-- A controlled company that buys on the stock exchange never has fewer shares suspended than it would have under
n.º 3 alone. -/
theorem bolsa_suspende_mais485 (adquiridas total capital : Nat) :
    ∃ m n, consequencia485 true false false true adquiridas total capital = .direitosSuspensos m ∧
      consequencia485 true true false true adquiridas total capital = .direitosSuspensos n ∧ m ≤ n :=
  ⟨_, _, rfl, rfl, Nat.min_le_left _ _⟩

/-! ## CSC 489 — supervening total control -/

inductive Deliberacao489 | dissolucaoDaDependente | alienacao | manutencao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 489 n.º 2 (vigor 1987-07-13). Last day for the management of the controlling company
to call its general meeting: six months from the moment there are no other members. -/
def limiteConvocacao489 (dominioTotal : Date) : Date := passaFim (addMonths dominioTotal 6)

/-- Source: DL 262/1986 [anexo] art. 489 n.º 4 (vigor 1987-07-13). The group relation ends if either company no longer has
its seat in Portugal, if the controlling one is dissolved, or if more than 10 % of the capital of the dependent one
(`capitalFora` of `capital`) belongs to others than the controlling company and the persons of CSC 483 n.º 2. -/
def terminou489 (sedeDominanteEmPortugal sedeDependenteEmPortugal dominanteDissolvida : Bool)
    (capitalFora capital : Nat) : Bool :=
  !sedeDominanteEmPortugal || !sedeDependenteEmPortugal || dominanteDissolvida || decide (capital < 10 * capitalFora)

/-- Source: DL 262/1986 [anexo] art. 489 n.ºs 1 and 3 (vigor 1987-07-13). Total control (direct or through the persons of
CSC 483 n.º 2) creates a group by force of law, and it lasts while no resolution is taken or if the situation is kept;
a resolution to dissolve the dependent company or to sell shares excludes it. `terminou` is the result of n.º 4. -/
def emGrupo489 (dominioTotalOcorreu : Bool) (deliberacao : Option Deliberacao489) (terminou : Bool) : Bool :=
  dominioTotalOcorreu && !terminou &&
    (match deliberacao with
      | none | some .manutencao => true
      | some .dissolucaoDaDependente | some .alienacao => false)

/-- Source: DL 262/1986 [anexo] art. 489 n.º 3 (vigor 1987-07-13). A dependent company in the group is not dissolved for
having a single member. -/
def dissolvePorUnicoSocio489 (emGrupo outraRegraDissolve : Bool) : Bool := !emGrupo && outraRegraDissolve

/-- Source: DL 262/1986 [anexo] art. 489 n.º 5 (vigor 1987-07-13). The controlling company must tell the dependent one, at
once and in writing, that more than 10 % of the capital has left. -/
def comunicarPerda489 (capitalFora capital : Nat) : Bool := decide (capital < 10 * capitalFora)

/-- Source: DL 262/1986 [anexo] art. 489 n.º 6 (vigor 1987-07-13). The management of the dependent company must ask for
registration of the resolution to keep the situation and of the end of the group. -/
def pedirRegisto489 (deliberacao : Option Deliberacao489) (terminou : Bool) : Bool :=
  deliberacao == some .manutencao || terminou

/-! ## CSC 490 — acquisitions aiming at total control -/

/-- At least 90 % of the capital, alone or with the persons of CSC 483 n.º 2. -/
def atinge90 (montante capital : Nat) : Bool := decide (9 * capital ≤ 10 * montante)

/-- Source: DL 262/1986 [anexo] art. 490 n.º 1 (vigor 2022-01-30). A company that comes to hold at least 90 % of another
must tell it so in the 30 days after the day that holding was reached. -/
def comunicacaoTempestiva490 (montante capital : Nat) (atingidaEm comunicacao : Date) : Bool :=
  atinge90 montante capital && nosDiasSeguintes atingidaEm 30 comunicacao

/-- The group by total control survives a loss of shares exactly while the controlling side keeps the 90 % that open the
way to the acquisition of the rest: no holding falls between the two rules. -/
theorem limiar_comum_489_490 (montante fora capital : Nat) (h : montante + fora = capital) :
    terminou489 true true false fora capital = !atinge90 montante capital := by
  simp only [terminou489, atinge90, Bool.not_true, Bool.false_or, ← decide_not, decide_eq_decide]
  omega

inductive Contrapartida490 | dinheiro | quotas | accoes | obrigacoes
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 490 n.º 2 (vigor 2022-01-30). Consideration allowed in the offer: money, or the
controlling company's own quotas, shares or bonds. -/
def admitidaNaOferta490 : Contrapartida490 → Bool
  | .dinheiro | .quotas | .accoes | .obrigacoes => true

/-- Source: DL 262/1986 [anexo] art. 490 n.º 4 (vigor 2022-01-30). Consideration that can be deposited for the
registration: "em dinheiro, acções ou obrigações"; quotas are not in the list. -/
def consignavel490 : Contrapartida490 → Bool
  | .dinheiro | .accoes | .obrigacoes => true
  | .quotas => false

/-- Source: DL 262/1986 [anexo] art. 490 n.º 5 (vigor 2022-01-30). Consideration allowed in the offer demanded by a free
member: money, quotas or shares; bonds are not in the list. -/
def admitidaNaOfertaExigida490 : Contrapartida490 → Bool
  | .dinheiro | .quotas | .accoes => true
  | .obrigacoes => false

/-- The report of n.º 2. -/
structure Relatorio490 where
  rocIndependente : Bool
  depositadoNoRegisto : Bool
  patenteNasDuasSedes : Bool

/-- Source: DL 262/1986 [anexo] art. 490 n.º 2 (vigor 2022-01-30). A timely and regular offer: made in the six months
after the communication, for an allowed consideration, justified by the report of an independent revisor oficial de
contas that is deposited and open to inspection at both seats. -/
def ofertaRegular490 (comunicacao : Option Date) (oferta : Date) (c : Contrapartida490) (r : Relatorio490) : Bool :=
  comunicacao.any (fun d => nosMesesSeguintes d 6 oferta) && admitidaNaOferta490 c &&
    r.rocIndependente && r.depositadoNoRegisto && r.patenteNasDuasSedes

/-- Source: DL 262/1986 [anexo] art. 490 n.º 4 (vigor 2022-01-30). Amount to deposit for `unidades` units: the highest
value per unit in the report. -/
def valorConsignado490 (unidades : Nat) (valoresDoRelatorio : List Nat) : Nat :=
  unidades * valoresDoRelatorio.foldl max 0

/-- Source: DL 262/1986 [anexo] art. 490 n.º 4 (vigor 2022-01-30). The registration can be made only after the
consideration is deposited, in an allowed kind and at least in the required amount. -/
def registavel490 (c : Contrapartida490) (consignado unidades : Nat) (valores : List Nat) : Bool :=
  consignavel490 c && decide (valorConsignado490 unidades valores ≤ consignado)

/-- Source: DL 262/1986 [anexo] art. 490 n.º 3 (vigor 2022-01-30). The controlling company becomes the holder of the free
members' shares if it said so in the (regular) offer and the acquisition is registered and published. -/
def aquisicaoPotestativa490 (ofertaRegular declaradaNaProposta registavel registada publicada : Bool) : Bool :=
  ofertaRegular && declaradaNaProposta && registavel && registada && publicada

/-- **Finding.** n.º 2 allows an offer paid in the controlling company's own quotas, but with that consideration no deposit
meets n.º 4, so the acquisition of n.º 3 is never completed (if the list of n.º 4 is exhaustive). -/
theorem quotas_sem_registo490 (consignado unidades : Nat) (valores : List Nat) (o d r p : Bool) :
    admitidaNaOferta490 .quotas = true ∧
      aquisicaoPotestativa490 o d (registavel490 .quotas consignado unidades valores) r p = false := by
  simp [admitidaNaOferta490, aquisicaoPotestativa490, registavel490, consignavel490]

/-- Source: DL 262/1986 [anexo] art. 490 n.ºs 2 and 5 (vigor 2022-01-30). End of the period for the offer, word for word:
six months from the communication; without a communication it never starts. -/
def limiteOfertaLiteral (_atingidaEm : Date) (comunicacao : Option Date) : Option Date :=
  comunicacao.map fun d => passaFim (addMonths d 6)

/-- Source: DL 262/1986 [anexo] art. 490 n.ºs 1, 2 and 5 (vigor 2022-01-30). The same end if an omitted communication is
treated as made on the last of its 30 days. -/
def limiteOfertaProtectora (atingidaEm : Date) (comunicacao : Option Date) : Option Date :=
  some (passaFim (addMonths (comunicacao.getD (passaFim (atingidaEm.addDays 30))) 6))

/-- The two readings differ exactly when the controlling company never made the communication it owed. -/
theorem leituras490 (atingidaEm : Date) (c : Option Date) :
    limiteOfertaLiteral atingidaEm c = limiteOfertaProtectora atingidaEm c ↔ c ≠ none := by
  cases c <;> simp [limiteOfertaLiteral, limiteOfertaProtectora]

/-- Source: DL 262/1986 [anexo] art. 490 n.º 5 (vigor 2022-01-30). If the offer was not made in time, a free member may, at
any later moment and in writing, demand an offer, giving a period of at least 30 days. `limite` is the end of the
period for the offer in one of the two readings. -/
def exigenciaValida490 (limite : Option Date) (ofertaFeitaEm : Option Date) (exigencia : Date) (porEscrito : Bool)
    (diasConcedidos : Nat) : Bool :=
  limite.any (fun l => decide (l < exigencia) && !(ofertaFeitaEm.any fun o => decide (o ≤ l))) &&
    porEscrito && decide (30 ≤ diasConcedidos)

/-- Why the free member goes to court. -/
inductive FundamentoAccao490
  /-- No offer by the end of the period given under n.º 5 (its last day, as given). -/
  | faltaDeOferta (fimDoPrazoConcedido : Date)
  /-- An offer received and considered insufficient. -/
  | ofertaInsatisfatoria (recepcao : Date)

/-- Source: DL 262/1986 [anexo] art. 490 n.º 6 (vigor 2022-01-30). Last day for the action, passed
as an act in court: 30 days from the receipt of the offer, or from the end of the period given,
which itself passes from a Sunday or holiday. -/
def limiteAccao490 : FundamentoAccao490 → Date
  | .faltaDeOferta fim => passaFimEmJuizo ((passaFim fim).addDays 30)
  | .ofertaInsatisfatoria recepcao => passaFimEmJuizo (recepcao.addDays 30)

/-- First day on which the action can be brought: the day after the end of the period given, passed
from a Sunday or holiday, or that of the receipt of the offer. -/
def inicioAccao490 : FundamentoAccao490 → Date
  | .faltaDeOferta fim => (passaFim fim).addDays 1
  | .ofertaInsatisfatoria recepcao => recepcao

/-- What the court decides for a successful free member. -/
structure Sentenca490 where
  adquiridasDesde : Date
  aPagarEmDinheiro : Cents
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 490 n.º 6 (vigor 2022-01-30). In an action brought in time (in the 30 days that follow) the court declares the
shares acquired by the controlling company from the day the action was brought, fixes their value in money
(`valorFixado`) and orders it paid. -/
def accao490 (f : FundamentoAccao490) (proposta : Date) (valorFixado : Cents) : Option Sentenca490 :=
  if inicioAccao490 f ≤ proposta ∧ proposta ≤ limiteAccao490 f then some ⟨proposta, valorFixado⟩ else none

/-- Period given until 30 September 2026: no action on that day, and an action on the next one. -/
example : accao490 (.faltaDeOferta ⟨2026, 9, 30⟩) ⟨2026, 9, 30⟩ 100 = none ∧
    accao490 (.faltaDeOferta ⟨2026, 9, 30⟩) ⟨2026, 10, 1⟩ 100 = some ⟨⟨2026, 10, 1⟩, 100⟩ := by
  decide +kernel

/-- Period given until Sunday, 4 October 2026: Monday is a holiday, so the offer can still be made
on Tuesday the 6th, and the action opens on the 7th. -/
example : [6, 7].map (fun d => (accao490 (.faltaDeOferta ⟨2026, 10, 4⟩) ⟨2026, 10, d⟩ 100).isSome) =
    [false, true] := by
  decide +kernel

/-! ## CSC 506 — end of the contrato de subordinação -/

/-- Duration agreed in a group contract. -/
inductive Duracao
  | determinada (fim : Date)
  | indeterminada

/-- Last day of the exercise that contains `d`, for accounts closed at the end of month `mes` (auxiliary). -/
def fimExercicio (mes : Nat) (d : Date) : Date :=
  let y := if d.m ≤ mes then d.y else d.y + 1
  ⟨y, mes, Date.daysInMonth y mes⟩

/-- Last day of the exercise after the one that contains `d` (auxiliary). -/
def fimExercicioSeguinte (mes : Nat) (d : Date) : Date :=
  let y := (fimExercicio mes d).y + 1
  ⟨y, mes, Date.daysInMonth y mes⟩

/-- `d` is the first day of an exercise (auxiliary). -/
def primeiroDiaExercicio (mes : Nat) (d : Date) : Bool := d.d == 1 && d.m == mes % 12 + 1

/-- Last day of the first exercise during which the contract was in force from beginning to end. -/
def fimPrimeiroExercicioCompleto (mes : Nat) (inicio : Date) : Date :=
  if primeiroDiaExercicio mes inicio then fimExercicio mes inicio else fimExercicioSeguinte mes inicio

/-- Facts that may end the contract. `aprovada` means: by the general meetings with the requirements for the conclusion of
the contract. -/
inductive Causa506
  | acordo (data : Date) (aprovadaPelasDuasAssembleias : Bool)
  | dissolucaoDeUma (data : Date)
  | fimDoPrazo
  | sentenca (data : Date) (justaCausa : Bool)
  | denuncia (data : Date) (aprovadaPelaAssembleia cartaRegistada : Bool)

/-- Source: DL 262/1986 [anexo] art. 506 n.ºs 1 to 5 (vigor 1987-07-13). Day on which the contract ends through the given
fact, or `none` if the fact does not end it. Agreement: after one complete exercise, voted by both meetings. Termination
by notice: only for a contract without a fixed duration, after five years in force, authorized by the meeting and sent by
registered letter; it has effect at the end of the following exercise. -/
def termo506 (mes : Nat) (inicio : Date) (duracao : Duracao) : Causa506 → Option Date
  | .acordo data aprovada =>
    if aprovada && decide (fimPrimeiroExercicioCompleto mes inicio < data) then some data else none
  | .dissolucaoDeUma data => some data
  | .fimDoPrazo =>
    match duracao with
    | .determinada fim => some fim
    | .indeterminada => none
  | .sentenca data justaCausa => if justaCausa then some data else none
  | .denuncia data aprovada carta =>
    match duracao with
    | .determinada _ => none
    | .indeterminada =>
      if aprovada && carta && decide (addMonths inicio 60 ≤ data) then some (fimExercicioSeguinte mes data) else none

/-- A contract ended by notice ends at the earliest in the sixth calendar year after the one in which it began, although the
text speaks of "cinco anos". -/
theorem denuncia_sexto_ano506 (mes : Nat) (inicio data t : Date) (dur : Duracao) (a c : Bool)
    (hv : data.valid = true) (hi : inicio.valid = true)
    (h : termo506 mes inicio dur (.denuncia data a c) = some t) : inicio.y + 6 ≤ t.y := by
  cases dur with
  | determinada f => simp [termo506] at h
  | indeterminada =>
    simp only [termo506] at h
    split at h
    · rename_i hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      have hk : (addMonths inicio 60).key ≤ data.key := hc.2
      simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv hi
      have hd : Date.daysInMonth data.y data.m ≤ 31 := by
        unfold Date.daysInMonth; split <;> (try split) <;> omega
      simp only [addMonths, Date.key] at hk
      injection h with h
      subst h
      simp only [fimExercicioSeguinte, fimExercicio]
      split <;> omega
    · cases h

/-! ## CSC 492 — grupo paritário -/

/-- One of the companies in the contract, with the facts of n.ºs 1 and 2. -/
structure Interveniente492 where
  /-- Dependent on another party to the contract or on any other company. -/
  dependente : Bool
  propostaDaAdministracao : Bool
  parecerDaFiscalizacao : Bool
  /-- Resolution passed by the majority that the law or the contract requires for a merger. -/
  aprovadaComMaioriaDaFusao : Bool

structure Contrato492 where
  sociedades : List Interveniente492
  direccaoUnitariaEComum : Bool
  escrito : Bool
  duracao : Duracao
  modificaEstruturaLegal : Bool
  /-- Seats of each company in the common body, if one is created. -/
  orgaoComum : Option (List Nat)

/-- Source: DL 262/1986 [anexo] art. 492 n.º 2 (vigor 2006-06-30). The contract, its amendments and its extensions need
writing and, in every company, a resolution on the proposal of its management, with the opinion of its supervisory
body and the majority required for a merger. -/
def formalidades492 (escrito : Bool) (s : List Interveniente492) : Bool :=
  escrito && s.all fun x => x.propostaDaAdministracao && x.parecerDaFiscalizacao && x.aprovadaComMaioriaDaFusao

/-- Source: DL 262/1986 [anexo] art. 492 n.º 4 (vigor 2006-06-30). In a common body every company takes part equally. -/
def participacaoIgual492 (sociedades : Nat) (lugares : List Nat) : Bool :=
  lugares.length == sociedades && lugares.all fun n => decide (0 < n) && n == lugares.headD 0

/-- Source: DL 262/1986 [anexo] art. 492 n.ºs 1 to 4 (vigor 2006-06-30). A valid contract: two or more companies, none
dependent; unitary and common direction; the formalities of n.º 2; a fixed duration; the legal structure of management
and supervision unchanged; equal participation in any common body. Competition law is not affected (n.º 6). -/
def valido492 (c : Contrato492) : Bool :=
  decide (2 ≤ c.sociedades.length) && c.sociedades.all (fun s => !s.dependente) && c.direccaoUnitariaEComum &&
    formalidades492 c.escrito c.sociedades &&
    (match c.duracao with | .determinada _ => true | .indeterminada => false) &&
    !c.modificaEstruturaLegal &&
    (match c.orgaoComum with | none => true | some l => participacaoIgual492 c.sociedades.length l)

/-- Source: DL 262/1986 [anexo] art. 492 n.º 5 (vigor 2006-06-30). The end of this contract follows the rules on the end of
the contrato de subordinação (CSC 506). -/
def termo492 (mes : Nat) (inicio : Date) (c : Contrato492) (causa : Causa506) : Option Date :=
  termo506 mes inicio c.duracao causa

/-- A valid grupo paritário can never be ended by notice: CSC 506 n.º 3 d) requires an indefinite duration, which n.º 3
forbids here. That part of the reference in n.º 5 has no application. -/
theorem paritario_sem_denuncia492 (mes : Nat) (inicio data : Date) (c : Contrato492) (a r : Bool)
    (h : valido492 c = true) : termo492 mes inicio c (.denuncia data a r) = none := by
  unfold termo492
  cases hd : c.duracao with
  | determinada f => rfl
  | indeterminada => simp [valido492, hd] at h

/-! ## CSC 494 — contrato de subordinação: essential duties and free members -/

/-- Source: DL 262/1986 [anexo] art. 494 n.º 1 (vigor 1900-01-01). The directing company must undertake both to acquire the
shares of the free members (for a consideration agreed or fixed under CSC 497) and to guarantee their profits. -/
def conteudoEssencial494 (aquisicaoDasParticipacoes garantiaDeLucros : Bool) : Bool :=
  aquisicaoDasParticipacoes && garantiaDeLucros

/-- A member of the subordinate company and its links. -/
structure Socio494 where
  sociedadeDirectora : Bool
  /-- Related to the directing company under CSC 483 n.º 2. -/
  relacionada483 : Bool
  emGrupoComDirectora : Bool
  dominanteDaDirectora : Bool
  /-- Holding and capital in each of the companies of a), b) and c). -/
  participacoes : List (Nat × Nat)
  sociedadeSubordinada : Bool
  dominadaPelaSubordinada : Bool

/-- Source: DL 262/1986 [anexo] art. 494 n.º 2 (vigor 1900-01-01). Free members are all the members of the subordinate
company except: the directing company; those related to it or in a group with it; the company that controls it; persons
with more than 10 % of the capital of any of these; the subordinate company itself; and companies it controls. -/
def socioLivre494 (s : Socio494) : Bool :=
  !s.sociedadeDirectora && !s.relacionada483 && !s.emGrupoComDirectora && !s.dominanteDaDirectora &&
    !(s.participacoes.any fun p => decide (p.2 < 10 * p.1)) && !s.sociedadeSubordinada && !s.dominadaPelaSubordinada

/-! ## CSC 497 — opposition of the free members -/

/-- How the free member learned of the resolutions. -/
inductive Notificacao497
  | anuncio (ultimaPublicacao : Date)
  | cartaRegistada (recepcao : Date)

/-- Source: DL 262/1986 [anexo] art. 497 n.º 1 (vigor 1900-01-01). Last day for the opposition: 90
days from the last publication of the announcement or from the receipt of the registered letter,
passed as an act in court. -/
def termoOposicao497 : Notificacao497 → Date
  | .anuncio d => passaFimEmJuizo (d.addDays 90)
  | .cartaRegistada d => passaFimEmJuizo (d.addDays 90)

/-- Source: DL 262/1986 [anexo] art. 497 n.º 1 (vigor 1900-01-01). A free member may oppose the contract in that period, for
breach of the law or for an insufficient consideration. -/
def oposicaoAdmissivel497 (n : Notificacao497) (oposicao : Date) (socioLivre violacaoDaLei insuficiencia : Bool) : Bool :=
  socioLivre && decide (oposicao ≤ termoOposicao497 n) && (violacaoDaLei || insuficiencia)

/-- Source: DL 262/1986 [anexo] art. 497 n.º 2 (vigor 1900-01-01). In every opposition the judge orders the directing
company to state what it paid to, or agreed with, other free members. -/
def ordenaInformacao497 (haOposicao : Bool) : Bool := haOposicao

/-- Source: DL 262/1986 [anexo] art. 497 n.º 3 (vigor 1900-01-01). The managements may conclude the contract only after the
period is over for every free member and all the oppositions they know of are decided (`true` in the list). -/
def podeCelebrar497 (notificacoes : List Notificacao497) (oposicoesConhecidas : List Bool) (hoje : Date) : Bool :=
  notificacoes.all (fun n => decide (termoOposicao497 n < hoje)) && oposicoesConhecidas.all id

/-- Source: DL 262/1986 [anexo] art. 497 n.º 4 (vigor 1900-01-01). A consideration (or guaranteed profit) fixed by the court
benefits every free member, whether or not he opposed the contract. -/
def valorDevido497 (oferecido : Cents) (fixadoPeloTribunal : Option Cents) (_deduziuOposicao : Bool) : Cents :=
  fixadoPeloTribunal.getD oferecido

/-! ## CSC 499 — option of the free members and withdrawal of the directing company -/

inductive Opcao499 | alienacao | garantiaDeLucro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 499 n.ºs 1 and 2 (vigor 1900-01-01). Last day for a free member to choose: without
opposition, the end of the opposition period; with opposition, three months after his judgment became final
(`none` while it is not). -/
def limiteOpcao499 (n : Notificacao497) (deduziuOposicao : Bool) (transito : Option Date) : Option Date :=
  if deduziuOposicao then transito.map fun t => passaFim (addMonths t 3)
  else some (termoOposicao497 n)

/-- Source: DL 262/1986 [anexo] art. 499 n.ºs 1 and 2 (vigor 1900-01-01). The choice between sale and guaranteed profit is
effective if communicated in writing to both companies in that period. An opponent chooses only after the final
judgment. -/
def opcaoEficaz499 (n : Notificacao497) (deduziuOposicao : Bool) (transito : Option Date) (o : Opcao499) (data : Date)
    (porEscrito asDuasSociedades : Bool) : Option Opcao499 :=
  if (limiteOpcao499 n deduziuOposicao transito).any (fun l => decide (data ≤ l)) &&
      (!deduziuOposicao || transito.any fun t => decide (t ≤ data)) && porEscrito && asDuasSociedades
  then some o else none

/-- The latest date of a list. -/
def ultima : List Date → Option Date
  | [] => none
  | d :: ds => some (ds.foldl (fun a b => if a ≤ b then b else a) d)

/-- Source: DL 262/1986 [anexo] art. 499 n.º 3 (vigor 1900-01-01). The company that would direct may give up the contract by
written communication to the other, in the 30 days after the last judgment on the oppositions became final.
`transitos` are the dates of the final judgments; `haPendentes`: some opposition is not yet finally decided. -/
def podeDesistir499 (transitos : List Date) (haPendentes : Bool) (data : Date) (porEscrito : Bool) : Bool :=
  !haPendentes && porEscrito && (ultima transitos).any fun t => nosDiasSeguintes t 30 data

/-- If nobody opposed the contract, this right to give it up does not exist. -/
theorem sem_oposicao_sem_desistencia499 (p e : Bool) (data : Date) : podeDesistir499 [] p data e = false := by
  simp [podeDesistir499, ultima]

/-! ## CSC 501 — liability to the creditors of the subordinate company -/

/-- Source: DL 262/1986 [anexo] art. 501 n.º 1 (vigor 1900-01-01). The directing company answers for every obligation of the
subordinate one constituted before or after the contract, up to its end (`termo`, `none` while it is in force). -/
def responde501 (constituicao : Date) (termo : Option Date) : Bool :=
  match termo with
  | none => true
  | some t => decide (constituicao ≤ t)

/-- Source: DL 262/1986 [anexo] art. 501 n.º 2 (vigor 1900-01-01). The liability can be demanded only after 30 days have
passed since the subordinate company fell into default (`mora`). -/
def exigivel501 (constituicao : Date) (termo mora : Option Date) (hoje : Date) : Bool :=
  responde501 constituicao termo && mora.any fun m => decide (m.addDays 30 < hoje)

inductive Devedora501 | directora | subordinada
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 501 n.º 3 (vigor 1900-01-01). An enforceable title against the subordinate company does
not allow execution against the directing one: one against the latter is needed. -/
def execucaoContraDirectora501 (tituloContra : List Devedora501) : Bool := tituloContra.contains .directora

/-! ## CSC 508-A — consolidated accounts -/

/-- Source: DL 262/1986 [anexo] art. 508-A n.º 2 (vigor 2006-06-30). The consolidated documents are presented and considered
within five months of the end of the exercise. -/
def limiteContasConsolidadas508A (encerramento : Date) : Date :=
  passaFim (addMonths encerramento 5)

/-- Source: DL 262/1986 [anexo] art. 508-A n.ºs 1 and 2 (vigor 2006-06-30). On day `hoje` a company
bound by law to consolidate is not in breach: the period still runs, or in it the managers submitted
the consolidated management report, accounts and other documents and the competent bodies considered
them. -/
def cumpre508A (obrigadaAConsolidar relatorio contas demaisDocumentos : Bool) (encerramento : Date)
    (apreciadosEm : Option Date) (hoje : Date) : Bool :=
  let limite := limiteContasConsolidadas508A encerramento
  !obrigadaAConsolidar || decide (hoje ≤ limite) ||
    (relatorio && contas && demaisDocumentos && apreciadosEm.any fun d => decide (d ≤ limite))

/-- Accounts of 2025 not yet considered: no breach on 1 March 2026. The period ends on 1 June,
because 31 May is a Sunday. -/
example : cumpre508A true true true true ⟨2025, 12, 31⟩ none ⟨2026, 3, 1⟩ = true ∧
    limiteContasConsolidadas508A ⟨2025, 12, 31⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 508-A n.º 3 (vigor 2006-06-30). The managers of each subsidiary or associated company in
the consolidation must send, in good time (a judgment), the report and accounts, the legal certification or the
declaration that it is impossible, and the other information needed. -/
def filialCumpre508A (filialOuAssociadaIncluida emTempoUtil relatorioEContas certificacao declaracaoImpossibilidade
    demaisInformacoes : Bool) : Bool :=
  !filialOuAssociadaIncluida ||
    (emTempoUtil && relatorioEContas && (certificacao || declaracaoImpossibilidade) && demaisInformacoes)

/-! ## CSC 508-G — consolidated non-financial statement -/

/-- Consolidated figures of a group in one period, or the limits to compare them with (DL 158/2009, 9 n.º 3). -/
structure Dados508G where
  balanco : Cents
  volumeNegocios : Cents
  trabalhadores : Nat

/-- At least two of the three limits are exceeded. -/
def excedeDois (g l : Dados508G) : Bool :=
  let b := decide (l.balanco < g.balanco)
  let v := decide (l.volumeNegocios < g.volumeNegocios)
  let t := decide (l.trabalhadores < g.trabalhadores)
  (b && v) || (b && t) || (v && t)

/-- Source: DL 262/1986 [anexo] art. 508-G n.º 11 b) (vigor 2017-08-02). Large group: two of the three limits exceeded on a
consolidated basis. The status is gained or lost only after two consecutive preceding periods (`p1`, `p2`) on the same
side; otherwise the former one (`antes`) stays. -/
def grandeGrupo508G (limites : Dados508G) (antes : Bool) (p1 p2 : Dados508G) : Bool :=
  if excedeDois p1 limites && excedeDois p2 limites then true
  else if !excedeDois p1 limites && !excedeDois p2 limites then false
  else antes

/-- Source: DL 262/1986 [anexo] art. 508-G n.º 1 (vigor 2017-08-02). Who owes the statement: the parent company of a large
group that is a public-interest entity and has an average of more than 500 workers in the year. -/
def abrangida508G (empresaMae entidadeInteressePublico grandeGrupo : Bool) (mediaTrabalhadores : Nat) : Bool :=
  empresaMae && entidadeInteressePublico && grandeGrupo && decide (500 < mediaTrabalhadores)

/-- The matters of n.º 2. -/
inductive Questao508G
  | ambientais | sociaisETrabalhadores | igualdadeMulheresHomens | naoDiscriminacao | direitosHumanos | corrupcao
  deriving DecidableEq

def questoes508G : List Questao508G :=
  [.ambientais, .sociaisETrabalhadores, .igualdadeMulheresHomens, .naoDiscriminacao, .direitosHumanos, .corrupcao]

/-- Contents of the statement or of the separate report. -/
structure Demonstracao508G where
  modeloEmpresarial : Bool
  /-- The policy on this matter, with its due diligence, is described. -/
  politica : Questao508G → Bool
  /-- There is a clear and reasoned explanation for having no policy on this matter. -/
  explicacao : Questao508G → Bool
  resultados : Bool
  riscos : Bool
  indicadores : Bool
  /-- Reference to amounts in the accounts is appropriate (n.º 4). -/
  referenciaAdequada : Bool
  referenciaAsContas : Bool
  /-- A national, EU or international framework was used (n.º 6). -/
  recorreASistema : Bool
  sistemaEspecificado : Bool

/-- Source: DL 262/1986 [anexo] art. 508-G n.ºs 2, 3, 4 and 6 (vigor 2017-08-02). Complete
contents: business model, policy on each matter or an explanation for its absence, results of the
policies if there are any, risks and indicators; reference to the accounts if appropriate; and the
name of the framework used, if any. -/
def conteudoCompleto508G (d : Demonstracao508G) : Bool :=
  d.modeloEmpresarial && questoes508G.all (fun q => d.politica q || d.explicacao q) &&
    (d.resultados || !questoes508G.any d.politica) && d.riscos && d.indicadores &&
    (!d.referenciaAdequada || d.referenciaAsContas) && (!d.recorreASistema || d.sistemaEspecificado)

/-- Source: DL 262/1986 [anexo] art. 508-G n.º 5 (vigor 2017-08-02). Information on imminent facts or matters under
negotiation may be left out in exceptional cases, with a reasoned and signed opinion that disclosure may seriously harm
the group's commercial position, and only if a correct and balanced understanding remains possible. -/
def omissaoPermitida508G (casoExcepcional iminenteOuEmNegociacao parecerFundamentadoEAssinado prejuizoGrave
    compreensaoPrejudicada : Bool) : Bool :=
  casoExcepcional && iminenteOuEmNegociacao && parecerFundamentadoEAssinado && prejuizoGrave && !compreensaoPrejudicada

/-- How the separate report is made public (n.º 9). -/
inductive Publicidade508G
  | comORelatorioConsolidado
  | naInternet (data : Date) (referidoNoRelatorio : Bool)

/-- Source: DL 262/1986 [anexo] art. 508-G n.º 9 (vigor 2017-08-02). The separate report is published with the consolidated
management report, or put on the company's site within six months of the balance sheet date and referred to in that
report. -/
def publicidadeRegular508G (balanco : Date) : Publicidade508G → Bool
  | .comORelatorioConsolidado => true
  | .naInternet data referido => decide (data ≤ passaFim (addMonths balanco 6)) && referido

/-- Source: DL 262/1986 [anexo] art. 508-G n.ºs 7 and 8 (vigor 2017-08-02). Exemption: a parent that is also a subsidiary and
whose information, with that of its subsidiaries, is in the consolidated report of another company (under the CSC or
equivalent rules of another Member State); or a parent with a separate, complete report for the same year. -/
def isenta508G (tambemFilial incluidaNoRelatorioDeOutra : Bool) (relatorioSeparado : Option Demonstracao508G)
    (mesmoExercicio : Bool) : Bool :=
  (tambemFilial && incluidaNoRelatorioDeOutra) || (mesmoExercicio && relatorioSeparado.any conteudoCompleto508G)

/-- Source: DL 262/1986 [anexo] art. 508-G n.ºs 1, 7 and 8 (vigor 2017-08-02). The statement is owed by a company covered by
n.º 1 and not exempt. -/
def deveDemonstracao508G (abrangida isenta : Bool) : Bool := abrangida && !isenta

/-- Source: DL 262/1986 [anexo] art. 508-G n.º 10 (vigor 2017-08-02). With the statement or the separate report, the
non-financial performance references of CSC 66 n.º 3 and 508-C n.º 3 are not required. -/
def dispensaReferencias508G (apresentaDemonstracao apresentaRelatorioSeparado : Bool) : Bool :=
  apresentaDemonstracao || apresentaRelatorioSeparado

/-- In a period with more than 500 workers, and for any limit of workers up to 500, the limit of workers is always
exceeded: the group is above two limits exactly when its balance sheet or its turnover is above its own. -/
theorem quinhentos_bastam_mais_um508G (g l : Dados508G) (hl : l.trabalhadores ≤ 500) (hg : 500 < g.trabalhadores) :
    excedeDois g l = true ↔ l.balanco < g.balanco ∨ l.volumeNegocios < g.volumeNegocios := by
  have ht : l.trabalhadores < g.trabalhadores := by omega
  by_cases h1 : l.balanco < g.balanco <;> by_cases h2 : l.volumeNegocios < g.volumeNegocios <;>
    simp [excedeDois, ht, h1, h2]

/-! ## CSC 509 to 514 — crimes -/

inductive Agente | gerente | administrador | socioTitularDaQuota | outro
  deriving DecidableEq

def gerenteOuAdministrador : Agente → Bool
  | .gerente | .administrador => true
  | _ => false

/-- Who suffered the damage. -/
inductive Vitima
  | socio (deuAssentimento : Bool)
  | sociedade
  | titularUsufrutoOuPenhor
  | terceiro
  deriving DecidableEq

/-- Damage, material or moral. -/
structure Dano where
  grave : Bool
  previsivelPeloAutor : Bool
  vitima : Vitima

/-- The usual aggravation: serious damage that the author could foresee, to a member who did not consent to the fact, to
the company or to a third party (the holder of a usufruct or pledge is a third party here). -/
def danoAgravante (d : Dano) : Bool :=
  d.grave && d.previsivelPeloAutor &&
    (match d.vitima with
      | .socio assentiu => !assentiu
      | .sociedade | .terceiro | .titularUsufrutoOuPenhor => true)

/-- Any damage of a list aggravates. -/
def agrava (ds : List Dano) : Bool := ds.any danoAgravante

/-- Source: DL 262/1986 [anexo] art. 509 n.ºs 1 to 3 (vigor 2022-03-21). Failure to collect contributions: a manager or
director who omits, or causes another to omit, the necessary acts. Maximum prison in months: 12; 24 with intent to cause
damage, unless another provision gives a heavier penalty (`outraPena`, its maximum); 36 with serious damage. -/
def pena509 (ag : Agente) (omitiuActosNecessarios intencaoDeCausarDano : Bool) (danos : List Dano)
    (outraPena : Option Nat) : Option Nat :=
  if !(gerenteOuAdministrador ag && omitiuActosNecessarios) then none
  else if agrava danos then some 36
  else if intencaoDeCausarDano then some (max 24 (outraPena.getD 0))
  else some 12

/-- Conduct of 510. -/
inductive Conduta510
  /-- Subscribes or acquires the company's own shares for it. -/
  | subscreverOuAdquirirProprias
  /-- Charges another to do so on behalf of the company, even in his own name. -/
  | encarregarOutrem
  /-- Gives funds or guarantees of the company so that another subscribes or acquires its shares. -/
  | facultarFundosOuGarantias
  /-- Acquires for the company shares of another company, with the relation between them. -/
  | adquirirDeOutraSociedade (participacoesReciprocas dominio : Bool)

/-- Source: DL 262/1986 [anexo] art. 510 n.ºs 1 and 2 (vigor 2022-03-21). Unlawful acquisition of own shares, or of shares
of a company in a relation of reciprocal participations or control: up to 24 months for the manager or director. -/
def pena510 (ag : Agente) (emViolacaoDaLei : Bool) (c : Conduta510) : Option Nat :=
  if gerenteOuAdministrador ag && emViolacaoDaLei &&
      (match c with
        | .adquirirDeOutraSociedade reciprocas dominio => reciprocas || dominio
        | _ => true)
  then some 24 else none

/-- Source: DL 262/1986 [anexo] art. 511 n.ºs 1 and 2 (vigor 2022-03-21). A manager who unlawfully proposes to the members the
redemption, total or partial, of a quota not fully paid: up to 24 months, or 36 with serious damage. -/
def pena511 (ag : Agente) (emViolacaoDaLei propoeAmortizar quotaLiberada : Bool) (danos : List Dano) : Option Nat :=
  if ag == .gerente && emViolacaoDaLei && propoeAmortizar && !quotaLiberada then
    if agrava danos then some 36 else some 24
  else none

/-- Aggravation in 512 n.º 3: the holder of the usufruct or pledge, a member who did not consent, or the company. Other
third parties are not named. -/
def danoAgravante512 (d : Dano) : Bool :=
  d.grave && d.previsivelPeloAutor &&
    (match d.vitima with
      | .socio assentiu => !assentiu
      | .sociedade | .titularUsufrutoOuPenhor => true
      | .terceiro => false)

/-- Conduct of 512 on a quota subject to usufruct or pledge. -/
inductive Conduta512
  /-- The manager proposes the redemption to the members. -/
  | propor
  /-- The member who holds the quota promotes the redemption or consents to it. -/
  | promoverOuAssentir
  /-- That member could have told the holder of the right before execution and maliciously did not. -/
  | naoInformarMaliciosamente
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 512 n.ºs 1 to 3 (vigor 2022-03-21). Redemption, without the consent of the holder of the
usufruct or pledge, of a quota subject to that right: up to 24 months for the manager who unlawfully proposes it and for
the member who holds the quota and promotes, accepts or maliciously hides it; 36 with serious damage. -/
def pena512 (ag : Agente) (c : Conduta512) (emViolacaoDaLei quotaOnerada consentimentoDoTitular : Bool)
    (danos : List Dano) : Option Nat :=
  let agenteCerto := match c with
    | .propor => ag == .gerente
    | .promoverOuAssentir | .naoInformarMaliciosamente => ag == .socioTitularDaQuota
  if agenteCerto && emViolacaoDaLei && quotaOnerada && !consentimentoDoTitular then
    if danos.any danoAgravante512 then some 36 else some 24
  else none

/-- Source: DL 262/1986 [anexo] art. 513 n.º 1 (vigor 2022-03-21). The redemption of a quota leaves the net worth, after the
consideration paid, below capital plus legal reserve, counting a capital reduction voted at the same time
(`reducao`, 0 if none). -/
def abaixoDoLimite513 (situacaoLiquida contrapartida capital reducao reservaLegal : Cents) : Bool :=
  decide (situacaoLiquida - contrapartida < (capital - reducao) + reservaLegal)

/-- Conduct of 513. -/
inductive Conduta513
  | proporAmortizarQuota (situacaoLiquida contrapartida capital reducao reservaLegal : Cents)
  | proporAmortizarAccao (comReducaoDeCapital comFundosNaoDistribuiveis : Bool)

/-- Source: DL 262/1986 [anexo] art. 513 n.ºs 1 to 3 (vigor 2022-03-21). Up to 24 months for the manager who unlawfully
proposes a redemption of a quota that takes the net worth below the limit, and for the director who unlawfully proposes a
redemption of shares without capital reduction or with funds that cannot be distributed; 36 with serious damage. -/
def pena513 (ag : Agente) (emViolacaoDaLei : Bool) (c : Conduta513) (danos : List Dano) : Option Nat :=
  let preenchida := match c with
    | .proporAmortizarQuota s k cap r res => ag == .gerente && abaixoDoLimite513 s k cap r res
    | .proporAmortizarAccao comReducao naoDistribuiveis => ag == .administrador && (!comReducao || naoDistribuiveis)
  if emViolacaoDaLei && preenchida then (if agrava danos then some 36 else some 24) else none

/-- Conduct of 514. -/
inductive Conduta514
  /-- Proposes an unlawful distribution to the members in general meeting; `executada`: in whole or in part. -/
  | proporIlicita (executada : Bool)
  /-- Unlawful distribution executed, in whole or in part, without a resolution of the general meeting. -/
  | ilicitaSemDeliberacao
  /-- Executes, or has another execute, a distribution against a valid resolution of a regular meeting. -/
  | contraDeliberacaoValida
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 514 n.ºs 1 to 5 (vigor 2022-03-21). Unlawful distribution of the company's assets by a
manager or director: up to 12 months for the proposal, 18 if executed, 24 if executed without a resolution or against a
valid one. Serious damage raises only the last two, to 36. -/
def pena514 (ag : Agente) (c : Conduta514) (danos : List Dano) : Option Nat :=
  if !gerenteOuAdministrador ag then none
  else match c with
    | .proporIlicita false => some 12
    | .proporIlicita true => some 18
    | .ilicitaSemDeliberacao | .contraDeliberacaoValida => if agrava danos then some 36 else some 24

/-- Serious damage does not count in an unlawful distribution that the members voted: the maximum stays at 18 months,
while the mere proposal to redeem an unpaid quota goes up to 36 for the same damage. -/
theorem dano_grave_sem_efeito514 (danos : List Dano) (h : agrava danos = true) :
    pena514 .gerente (.proporIlicita true) danos = some 18 ∧
      pena511 .gerente true true false danos = some 36 := by
  simp [pena514, pena511, gerenteOuAdministrador, h]

/-- The same serious damage to a third party other than the holder of the right raises the frame in 511 but not in 512. -/
theorem terceiro_so_agrava_511 :
    pena511 .gerente true true false [⟨true, true, .terceiro⟩] = some 36 ∧
      pena512 .gerente .propor true true false [⟨true, true, .terceiro⟩] = some 24 := by
  decide

end Law.Acts.DL_262_1986.P009
