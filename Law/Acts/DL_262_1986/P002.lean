import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): capital increase, creditors on reduction, mergers

## Articles formalized
Capital: 87 (resolution and conversion of shareholder loans), 89 (contributions), 91 (incorporation of reserves),
96 (creditors after a reduction).
Internal mergers: 97 (who may merge, cash limit), 98 (merger plan and balance sheet), 100 (registration and meeting),
101 (documents), 101-A to 101-D (opposition of creditors, bondholders, holders of other securities), 105 (exit),
115 (special representative), 116 (subsidiary held at 90 %), 117 (nullity).
Cross-border mergers: 117-C (plan and report), 117-F (approval and members' rights), 117-G (control of legality),
117-I (wholly owned subsidiary).

## Triaged as superseded
107, 108, 109 and 110 are still printed as in force, but DL 76-A/2006 (decreto) art. 61 b) revokes them expressly.
Their subject is now in 101-A, 101-B, 101-C and 101-D.

## Modelling choices and readings
* Money is in cents. A period in months ends on the corresponding day (`Law.Prazos.addMonths`), that day included.
  A period of `n` days after day `d` has `d + n` as last day, and "há pelo menos `n` dias" is true from day `d + n` on.
  "Oito" and "quinze" days are counted as such; the Código Civil, art. 279 d), treats them as one
  and two weeks, which end one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in a
  duration (91), in the lapse of a resolution (89 n.º 3), nor in the periods to bring an action
  (101-B, 117 n.º 2).
* 96, 101-A and 117-F n.º 7 and 11: the request or opposition is an act in court, so the judicial
  holidays count as Sundays and the end passes them (Código Civil, art. 279 e), second part;
  `ateFimEmJuizo`). A Saturday does not move it.
* 117-G n.º 5, 9 and 13: the periods of the commercial registry, and those to ask it for an act,
  are continuous, and an end on a Saturday passes too (Código do Registo Predial, art. 155 n.º 2 and
  3, through the Código do Registo Comercial, art. 115; `fimNoRegisto`).
* 117-G n.º 9: the extension makes the same period longer, so the months are added in one count from
  the complete request. The other reading counts them from the end of the first three months.
* 96 n.º 1, 101-A, 115 n.º 4 and 116 n.º 3 d): a request or claim made before the publication or
  notice is accepted, because no text excludes it. The other reading takes "após a publicação" as
  the start.
* 87 n.º 5: for the same reason, an opposition made before the communication counts.
* "Decorrido um mês" (100 n.º 2) is true only after the corresponding day has ended (Código Civil 279 c)).
* Business days depend on a calendar `Cal` (input). "Até cinco dias úteis antes" means that at least five business days
  lie between the act (its own day counted) and the date of the meeting (not counted).
* Sections I and II of the merger chapter do not apply to resolution instruments (CSC 96-A, 117-A n.º 4 c)); this is
  assumed. 87 and 96 carry their own exclusions, which are inputs.
* 87 n.º 3: "enquanto não estiver definitivamente registado um aumento anterior nem estiverem vencidas todas as
  prestações" is read as two requirements, both needed. `leituras87` gives the cases where the other reading (one of
  them is enough) differs. "Vencidas" means due, not paid.
* 87 n.º 4: the majority is the one of CSC 265 (three quarters, or more if the contract says so), with the vote of a
  particular member if the contract requires it (265 n.º 2). n.º 5: the 10 days of the management are counted from the
  communication it receives; the text gives no consequence for a late one, so it does not affect the state of the increase.
* 89 n.º 3: the year is counted from the resolution. n.º 4: the chartered accountant's declaration is enough only when
  the audit is not compulsory; then the statutory auditor must sign.
* 91 n.º 5 (and 87 n.º 6, 96 n.º 4) are read as lifting the restrictions during the restructuring.
* 96 n.º 3: the text does not say when the ban caused by a creditor's request ends; whether it is still pending is an input.
* 97 n.º 3 gives no end for the bar that starts with the insolvency petition. n.º 5: the limit is applied to each
  member; `limite97_agregado` and `limite97_agregado_nao_basta` compare it with a limit on the total. For shares without
  nominal value the issue value is used (DL 49/2010 art. 5).
* 98 n.º 2 b): "trimestre anterior à data do projeto" is read as the three months before the plan. The calendar-quarter
  reading is `trimestreCivil98`; it accepts more (`leitura_trimestre98`).
* 101-C n.º 3: bondholders may oppose only if their meeting did not approve the merger (inferred: the text says what
  happens when the meeting does not approve, and is silent on the other case).
* 101-B: a successful opposition does not lift the block by itself; it is lifted by payment, security or deposit.
* 105 n.º 4: "o prazo" is the period for the second valuation. CSC 105 does not fix it but sends to the Código de
  Processo Civil (its art. 487 n.º 1: 10 days from knowledge of the first result), so its length is an input.
  "Nos termos do Código de Processo Civil" is read as covering the count too: the period stops in
  the judicial holidays and its end passes (CPC 138). The other reading counts running days,
  because the first valuation is made out of court.
* 115: the text does not say how to share an insufficient indemnity among the creditors; only the totals are computed.
  Expenses and remuneration (n.º 5) are fixed by the court and are outside the computation.
* 116 n.º 3 d) and n.º 4: holdings are measured on the capital of the incorporated company; "detentores de 5%" is
  read as at least 5 %.
* 117 n.º 2: the period runs from the publication of the merger; when the ground is the invalidity of a resolution, it
  runs from the later of that publication and the publication of the judgment.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* 117-G n.º 8 is an incomplete sentence: it opens with "se [...] os serviços do registo comercial
  detetarem indícios de que a fusão prossegue fins abusivos" and ends without a main clause, so it
  does not say what the registry must or may do. The defect is one of drafting, seen in the text in
  any reading; no theorem proves it. The effects the text does state are in n.º 7 b) (abuse
  verified, "avaliação caso a caso") and n.º 9 (longer period). `indicios_sem_estatuicao117G` only
  records a modelling choice: the signs have no effect on the decision, only on the period.

## Left out
89 n.º 1 and 5, 98 n.º 4, 100 n.º 5, 100 n.º 6 as to other forms of notice, 115 n.º 5, 117 n.º 4, 117-C n.º 12,
117-F n.º 3 (sends to 102 and 103) and n.º 9 (exit request by e-mail), 117-G n.º 3 and 4 (documents and information the
registry examines for the certificate) and the consultation powers of n.º 5: references, publicity and formal options.
117-C n.º 4 and 5 (what the sections of the report must explain) and 100 n.º 1 (register and publish at once) are only
reflected in flags. CSC
117-L (a cross-border merger already effective cannot be declared null) limits 117 and is not modelled.
-/

namespace Law.Acts.DL_262_1986.P002

open Law Law.Prazos

/-! ## Helpers -/

/-- `x` is not later than the end of the period of `n` months that starts on `d`. -/
def ateMeses (d : Date) (n : Nat) (x : Date) : Bool := decide (d ≤ x) && decide (x ≤ addMonths d n)

/-- `x` is within the `n` days that follow `d`. -/
def ateDias (d : Date) (n : Nat) (x : Date) : Bool := decide (d ≤ x) && decide (x.toDays ≤ d.toDays + n)

/-- As `ateMeses`, for an act: the end passes from a Sunday or holiday to the next working day. -/
def atoEmMeses (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (addMonths d n))

/-- As `ateDias`, for an act: the end passes from a Sunday or holiday to the next working day. -/
def atoEmDias (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (d.addDays n))

/-- `x` is not later than the end `fim` of a period for a request to the court. The end passes
from a Sunday, a holiday or a day of the judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def ateFimEmJuizo (fim x : Date) : Bool :=
  decide (x.toDays ≤ ccEndJuizo calendario fim.toDays 0)

theorem ateFimEmJuizo_self (d : Date) : ateFimEmJuizo d d = true :=
  decide_eq_true (roll_ge (ccJuizoOpen calendario) d.toDays)

/-- Last day of a period of `n` months for an act of the commercial registry or before it, passed to
the next working day. Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), through DL
403/1986 [anexo] art. 115 (vigor 1990-01-01). -/
def fimNoRegisto (d : Date) (n : Nat) : Date :=
  Date.ofDays (roll calendario.opn (addMonths d n).toDays)

/-- On day `x`, event `d` happened at least `n` days ago. -/
def haPeloMenos (n : Nat) (d x : Date) : Bool := decide (d.toDays + n ≤ x.toDays)

/-- Business days from day `x` (counted) to day `a` (not counted). -/
def diasUteisAte (C : Cal) (x a : Date) : Nat :=
  ((List.range (a.toDays - x.toDays)).filter fun i => C.biz (x.toDays + i)).length

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem daysInMonth_bounds (y m : Nat) : 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- A period of one month has 28 to 31 days. -/
theorem um_mes (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 28 ≤ (addMonths t 1).toDays ∧ (addMonths t 1).toDays ≤ t.toDays + 31 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, addMonths, Date.toDays, h1, Nat.min_def] at hv ⊢ <;> (repeat' split) <;> omega

/-- A period of three months has at least 89 days. -/
theorem tres_meses (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 89 ≤ (addMonths t 3).toDays := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;> cases h2 : Date.isLeap (y + 1) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, addMonths, Date.toDays, h1, h2, Nat.min_def] at hv ⊢ <;> (repeat' split) <;> omega

/-! ## CSC 87 — resolution to increase the capital -/

/-- Who takes part in the increase, by the generic descriptions of n.º 2, or persons named one by one. -/
inductive Participantes87
  | sociosComPreferencia | soSociosSemPreferencia | subscricaoPublica | pessoasIdentificadas
  deriving DecidableEq

/-- What the resolution mentions. `prazos`: periods for the contributions; `prazosSupridos89`: they are missing, but
only as to when deferrable cash contributions fall due, which CSC 89 n.º 2 supplies. -/
structure Mencoes87 where
  modalidade : Bool
  montante : Bool
  nominalNovas : Bool
  naturezaEntradas : Bool
  agio : Bool
  prazos : Bool
  prazosSupridos89 : Bool
  pessoas : Option Participantes87

/-- Source: DL 262/1986 [anexo] art. 87 n.º 6 (vigor 2024-01-04). The article does not apply within resolution
instruments, nor while a restructuring under the CIRE is pending. -/
def aplicavel87 (resolucao reestruturacaoPendente : Bool) : Bool := !resolucao && !reestruturacaoPendente

/-- Source: DL 262/1986 [anexo] art. 87 n.º 1, 2 and 6 (vigor 2024-01-04). The resolution has all
the mentions: the premium only if there is one; the participants by name or by the generic
description that fits the case. `aplicavel`: see `aplicavel87`. -/
def mencoesCompletas87 (aplicavel haAgio : Bool) (caso : Participantes87) (m : Mencoes87) : Bool :=
  !aplicavel ||
  (m.modalidade && m.montante && m.nominalNovas && m.naturezaEntradas && (m.agio || !haAgio) &&
    (m.prazos || m.prazosSupridos89) &&
    (decide (m.pessoas = some .pessoasIdentificadas) || decide (m.pessoas = some caso)))

/-- Source: DL 262/1986 [anexo] art. 87 n.º 3 and 6 (vigor 2024-01-04). An increase by new
contributions may be voted only if no earlier increase waits for definitive registration and all
instalments of capital are due. Other increases are free. -/
def podeDeliberar87
    (aplicavel novasEntradas aumentoAnteriorPorRegistar prestacoesPorVencer : Bool) : Bool :=
  !aplicavel || !novasEntradas || (!aumentoAnteriorPorRegistar && !prestacoesPorVencer)

/-- The other reading of n.º 3: the ban lasts only while both obstacles exist ("não [...] nem [...]"). -/
def podeDeliberar87Alternativa
    (aplicavel novasEntradas aumentoAnteriorPorRegistar prestacoesPorVencer : Bool) : Bool :=
  !aplicavel || !novasEntradas || !(aumentoAnteriorPorRegistar && prestacoesPorVencer)

/-- The readings differ exactly where the article applies, for new contributions with one, and only
one, of the two obstacles. -/
theorem leituras87 (a n r p : Bool) :
    podeDeliberar87 a n r p ≠ podeDeliberar87Alternativa a n r p ↔
      a = true ∧ n = true ∧ r ≠ p := by
  revert a n r p; decide

/-- Source: DL 262/1986 [anexo] art. 87 n.º 4 (vigor 2024-01-04). In a sociedade por quotas, a member who alone or with
others has the votes needed to amend the contract may communicate to the management an increase by conversion of his own
loans recorded in the last approved balance sheet. `votosContrato`: votes required by the contract (0 if none);
`votoEspecialReunido`: the vote of a particular member required by the contract, if any, is in the group. -/
def podeConverterSuprimentos87 (sociedadePorQuotas : Bool) (votos votosTotais votosContrato : Int)
    (votoEspecialReunido : Bool) (suprimentosPropriosNoBalanco montante : Cents) : Prop :=
  sociedadePorQuotas = true ∧ Societario.CSC.lda265 votos votosTotais ∧ votosContrato ≤ votos ∧
  votoEspecialReunido = true ∧ 0 < montante ∧ montante ≤ suprimentosPropriosNoBalanco

/-- Source: DL 262/1986 [anexo] art. 87 n.º 5 (vigor 2024-01-04). The management writes to the members who did not take
part, within 10 days, with the warning that the increase depends on no express opposition. -/
def comunicacaoRegular87 (recebidaPelaGerencia enviada : Date) (escrita comAdvertencia : Bool) : Bool :=
  atoEmDias recebidaPelaGerencia 10 enviada && escrita && comAdvertencia

/-- A member who did not take part: when the conversion was communicated to him, and when he opposed it expressly and
in writing. -/
structure NaoParticipante where
  comunicado : Option Date
  oposicao : Option Date

/-- By `hoje` he opposed it, not later than the 10 days that follow the communication.
Source: DL 262/1986 [anexo] art. 87 n.º 5 (vigor 2024-01-04). -/
def opostoEmTempo (hoje : Date) (s : NaoParticipante) : Bool :=
  s.oposicao.any fun o =>
    decide (o ≤ hoje) && s.comunicado.all fun c => decide (o ≤ passaFim (c.addDays 10))

def prazoFindoSemOposicao (hoje : Date) (s : NaoParticipante) : Bool :=
  match s.comunicado with
  | some c => decide (passaFim (c.addDays 10) < hoje) && !opostoEmTempo hoje s
  | none => false

inductive Estado87 | ineficaz | pendente | eficaz
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 87 n.º 5 (vigor 2024-01-04). State of the conversion on day `hoje`: ineffective if
any non-participating member has already opposed it in time; effective when all were told and their
periods ended without opposition; pending otherwise. (The date of the increase itself is in CSC 88 n.º 2.) -/
def estado87 (hoje : Date) (outros : List NaoParticipante) : Estado87 :=
  if outros.any (opostoEmTempo hoje) then .ineficaz
  else if outros.all (prazoFindoSemOposicao hoje) then .eficaz
  else .pendente

/-- Told on 10 March 2027. An opposition of the 9th counts from the start; one dated the 15th does
not count on the 12th. The 10 days end on Saturday, 20 March, which does not pass. -/
example :
    estado87 ⟨2027, 3, 22⟩ [⟨some ⟨2027, 3, 10⟩, some ⟨2027, 3, 9⟩⟩] = .ineficaz ∧
    estado87 ⟨2027, 3, 12⟩ [⟨some ⟨2027, 3, 10⟩, some ⟨2027, 3, 15⟩⟩] = .pendente ∧
    estado87 ⟨2027, 3, 21⟩ [⟨some ⟨2027, 3, 10⟩, none⟩] = .eficaz := by decide +kernel

/-- While one member has not received the communication the conversion is never effective: there is no default date. -/
theorem sem_comunicacao_nao_eficaz87 (hoje : Date) (outros : List NaoParticipante) (s : NaoParticipante)
    (hs : s ∈ outros) (hc : s.comunicado = none) : estado87 hoje outros ≠ .eficaz := by
  unfold estado87
  split
  · decide
  · split
    · rename_i h
      have := List.all_eq_true.mp h s hs
      simp [prazoFindoSemOposicao, hc] at this
    · decide

/-! ## CSC 89 — contributions in a capital increase -/

/-- Source: DL 262/1986 [anexo] art. 89 n.º 2 (vigor 2017-07-01). Date from which deferrable cash contributions may be
demanded: the one fixed by the resolution or, if it is silent, the definitive registration of the increase. -/
def exigivelDesde89 (fixadaNaDeliberacao : Option Date) (registoDefinitivo : Date) : Date :=
  fixadaNaDeliberacao.getD registoDefinitivo

/-- Source: DL 262/1986 [anexo] art. 89 n.º 3 (vigor 2017-07-01). The resolution has lapsed on day `hoje`: one year has
passed and the declaration of 88 n.º 2 was not issued in it because contributions were not made. Defaulting subscribers
still owe any compensation due. -/
def caducou89 (deliberacao : Date) (declaracao88 : Option Date) (porFaltaDeEntradas : Bool) (hoje : Date) : Bool :=
  porFaltaDeEntradas && !(declaracao88.any (ateMeses deliberacao 12)) && decide (addMonths deliberacao 12 < hoje)

/-- Who signs the declaration of n.º 4. -/
inductive Declarante89 | contabilistaCertificado | revisorOficialDeContas
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 89 n.º 4 (vigor 2017-07-01). In a conversion of shareholder loans the contribution is
verified by a declaration that the amount is in the accounts, with its origin and date, signed by the auditor when the
audit is compulsory and otherwise by the auditor or the chartered accountant. -/
def declaracaoSuficiente89 (quem : Declarante89) (revisaoObrigatoria : Bool)
    (constaDaContabilidade proveniencia data : Bool) : Bool :=
  (decide (quem = .revisorOficialDeContas) || !revisaoObrigatoria) && constaDaContabilidade && proveniencia && data

/-! ## CSC 91 — increase by incorporation of reserves -/

/-- How the reserves must be shown. -/
inductive Comprovacao91 | contasPorAprovar | contasDoExercicio | balancoEspecial
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 91 n.º 2 (vigor 2022-04-11). The accounts of the year before the resolution must be
approved. If more than six months have passed since that approval, only a special balance sheet, drawn up and approved
like the annual one, can show the reserves. -/
def comprovacao91 (aprovacaoContas : Option Date) (deliberacao : Date) : Comprovacao91 :=
  match aprovacaoContas with
  | none => .contasPorAprovar
  | some a => if deliberacao < a then .contasPorAprovar
      else if ateMeses a 6 deliberacao then .contasDoExercicio else .balancoEspecial

/-- Source: DL 262/1986 [anexo] art. 91 n.º 1, 2, 3 and 5 (vigor 2022-04-11). The increase may be made: reserves available
for it cover the amount and are shown as n.º 2 requires, and all instalments of capital are due. These limits do not
apply while a restructuring under the CIRE is pending. -/
def podeIncorporar91 (reestruturacaoPendente : Bool) (reservasDisponiveis montante : Cents)
    (aprovacaoContas : Option Date) (deliberacao : Date) (balancoEspecialAprovado prestacoesPorVencer : Bool) : Bool :=
  reestruturacaoPendente ||
  (decide (montante ≤ reservasDisponiveis) && !prestacoesPorVencer &&
    match comprovacao91 aprovacaoContas deliberacao with
    | .contasPorAprovar => false
    | .contasDoExercicio => true
    | .balancoEspecial => balancoEspecialAprovado)

/-- Source: DL 262/1986 [anexo] art. 91 n.º 4 and 5 (vigor 2022-04-11). The resolution mentions the type of increase, its
amount and the reserves used, unless a restructuring is pending. -/
def mencoesCompletas91 (reestruturacaoPendente modalidade montante reservas : Bool) : Bool :=
  reestruturacaoPendente || (modalidade && montante && reservas)

/-! ## CSC 96 — creditors after a reduction of capital -/

/-- A creditor's request to the court, with the earlier demand to the company. -/
structure PedidoCredor where
  solicitacao : Date
  atendida : Bool
  pedido : Date

/-- Source: DL 262/1986 [anexo] art. 96 n.º 1, 2 and 4 (vigor 2024-01-04). The creditor may ask the court to ban or limit
distributions within one month of the publication of the registration of the reduction, if he asked the company for
payment or security at least 15 days before, without success. `aplicavel`: no resolution and no pending restructuring. -/
def pedidoAdmissivel96 (aplicavel : Bool) (publicacao : Date) (p : PedidoCredor) : Bool :=
  aplicavel && ateFimEmJuizo (addMonths publicacao 1) p.pedido &&
    haPeloMenos 15 p.solicitacao p.pedido && !p.atendida

/-- Registration published on 10 March 2027: a request of the 9th is accepted. Published on 22 June
2026: the month ends in the judicial holidays and passes to 1 September. -/
example : pedidoAdmissivel96 true ⟨2027, 3, 10⟩ ⟨⟨2027, 2, 1⟩, false, ⟨2027, 3, 9⟩⟩ = true ∧
    pedidoAdmissivel96 true ⟨2026, 6, 22⟩ ⟨⟨2026, 6, 25⟩, false, ⟨2026, 9, 1⟩⟩ = true ∧
    pedidoAdmissivel96 true ⟨2026, 6, 22⟩ ⟨⟨2026, 6, 25⟩, false, ⟨2026, 9, 2⟩⟩ = false := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 96 n.º 1 (vigor 2024-01-04). The ban or limit is avoided by paying the credit if it is
already due, and by adequate security in the other cases. -/
def evitaProibicao96 (exigivel satisfeito garantido : Bool) : Bool := if exigivel then satisfeito else garantido

/-- Source: DL 262/1986 [anexo] art. 96 n.º 3 and 4 (vigor 2024-01-04). On day `t` the company may not distribute available
reserves or profits of the year: the creditors' month, with its end passed as in n.º 1, has not
ended, or the company knows of a request still pending. -/
def distribuicaoVedada96 (aplicavel : Bool) (publicacao : Date) (conhecimentoDePedido : Option Date)
    (pedidoPendente : Bool) (t : Date) : Bool :=
  aplicavel && (ateFimEmJuizo (addMonths publicacao 1) t ||
    (pedidoPendente && conhecimentoDePedido.any fun c => decide (c ≤ t)))

/-- The ban lasts as long as the creditors may still ask: here, until 1 September. -/
example : distribuicaoVedada96 true ⟨2026, 6, 22⟩ none false ⟨2026, 9, 1⟩ = true ∧
    distribuicaoVedada96 true ⟨2026, 6, 22⟩ none false ⟨2026, 9, 2⟩ = false := by decide +kernel

/-- A creditor who makes his demand to the company up to 13 days after the publication can always go to court in time. -/
theorem solicitacao_a_tempo96 (pub s : Date) (hv : pub.valid = true) (hy : 1 ≤ pub.y)
    (hs : s.toDays ≤ pub.toDays + 13) : ∃ x, pedidoAdmissivel96 true pub ⟨s, false, x⟩ = true := by
  refine ⟨addMonths pub 1, ?_⟩
  have h1 := um_mes pub hv hy
  simp [pedidoAdmissivel96, haPeloMenos, ateFimEmJuizo_self]
  omega

/-- The 13 days cannot be extended: for a publication on 1 February 2027, a demand made on the 14th
day after it leaves only 1 March, a Monday, when 14 days have passed. -/
theorem solicitacao_limite96 : haPeloMenos 15 ⟨2027, 2, 14⟩ (addMonths ⟨2027, 2, 1⟩ 1) = true ∧
    haPeloMenos 15 ⟨2027, 2, 15⟩ (addMonths ⟨2027, 2, 1⟩ 1) = false := by decide

/-! ## CSC 97 — who may merge, and the cash limit -/

/-- State of a company that wants to merge. `regressoPossivel`: it meets the conditions for a return to activity (CSC 161);
`distribuicaoIniciada`: in liquidation, it has begun to distribute assets to the members. -/
structure Sociedade97 where
  dissolvida : Bool
  regressoPossivel : Bool
  distribuicaoIniciada : Bool
  pedidoInsolvencia : Option Date

/-- Source: DL 262/1986 [anexo] art. 97 n.º 2 and 3 (vigor 1900-01-01). A dissolved company may merge if it could return to
activity (and, in a cross-border merger, has not begun to distribute assets: 117-A n.º 4 b)). No company may merge from the
date of the insolvency petition, its own or another's. -/
def podeFundir97 (transfronteirica : Bool) (hoje : Date) (s : Sociedade97) : Bool :=
  (!s.dissolvida || (s.regressoPossivel && !(transfronteirica && s.distribuicaoIniciada))) &&
  !(s.pedidoInsolvencia.any fun p => decide (p ≤ hoje))

/-- Source: DL 262/1986 [anexo] art. 97 n.º 1 (vigor 1900-01-01). A merger needs two or more companies, of any type, each of
them able to merge. -/
def fusaoPossivel97 (transfronteirica : Bool) (hoje : Date) (participantes : List Sociedade97) : Bool :=
  decide (2 ≤ participantes.length) && participantes.all (podeFundir97 transfronteirica hoje)

/-- Source: DL 262/1986 [anexo] art. 97 n.º 4 (vigor 1900-01-01). The two ways to merge. -/
inductive Modalidade97 | incorporacao | novaSociedade
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 97 n.º 4 (vigor 1900-01-01). The whole estate of these companies passes to the other
one: in an incorporation, of all but the incorporating company; with a new company, of every participant. Their members
receive holdings in the company that receives the estate. -/
def transmitePatrimonio97 (m : Modalidade97) (eIncorporante : Bool) : Bool :=
  match m with
  | .incorporacao => !eIncorporante
  | .novaSociedade => true

/-- Source: DL 262/1986 [anexo] art. 97 n.º 5 (vigor 1900-01-01). Besides the holdings, a member may receive cash up to 10 % of
the nominal value of the holdings given to him. -/
def dinheiroPermitido97 (nominalAtribuido dinheiro : Int) : Prop := 0 ≤ dinheiro ∧ 10 * dinheiro ≤ nominalAtribuido

/-- If each member respects the limit, so does the total. -/
theorem limite97_agregado (l : List (Int × Int)) (h : ∀ p ∈ l, dinheiroPermitido97 p.1 p.2) :
    dinheiroPermitido97 (l.map (·.1)).sum (l.map (·.2)).sum := by
  induction l with
  | nil => simp [dinheiroPermitido97]
  | cons a t ih =>
    have h1 := h a (by simp)
    have h2 := ih fun p hp => h p (by simp [hp])
    simp only [dinheiroPermitido97, List.map_cons, List.sum_cons] at *
    omega

/-- The converse fails: the total may be within 10 % while one member is bought out almost only in cash. -/
theorem limite97_agregado_nao_basta :
    dinheiroPermitido97 (100000 + 100) (0 + 10000) ∧ ¬ dinheiroPermitido97 100 10000 := by
  unfold dinheiroPermitido97; omega

/-! ## CSC 98 — the merger plan -/

/-- The items a) to m) of n.º 1 (the Portuguese list has no k)). -/
inductive Elemento98
  | a_modalidadeMotivosCondicoesObjetivos | b_identificacaoDasSociedades | c_participacoesReciprocas
  | d_balancos | e_participacoesDinheiroERelacaoDeTroca | f_projetoDeContratoOuAlteracao
  | g_protecaoDeTerceirosNaoSocios | h_protecaoDosCredores | i_dataContabilistica
  | j_contrapartidaEDireitosEspeciais | l_vantagensEspeciais | m_entregaDasAcoes
  deriving DecidableEq

def elementos98 : List Elemento98 :=
  [.a_modalidadeMotivosCondicoesObjetivos, .b_identificacaoDasSociedades, .c_participacoesReciprocas, .d_balancos,
   .e_participacoesDinheiroERelacaoDeTroca, .f_projetoDeContratoOuAlteracao, .g_protecaoDeTerceirosNaoSocios,
   .h_protecaoDosCredores, .i_dataContabilistica, .j_contrapartidaEDireitosEspeciais, .l_vantagensEspeciais,
   .m_entregaDasAcoes]

/-- Source: DL 262/1986 [anexo] art. 98 n.º 1, 3 and 5 (vigor 1900-01-01). The plan is complete: all items, m) only if the
incorporating or new company is anónima; the valuation criteria and the bases of the exchange ratio (in the plan or an
annex); and, if the securities are given in what counts as a public offer, the prospectus content or its equivalent.
`consta e`: the plan deals with item `e`, also by saying that there is nothing to report. -/
def projetoCompleto98 (resultanteAnonima : Bool) (consta : Elemento98 → Bool) (criteriosEBases : Bool)
    (ofertaPublica conteudoDeProspetoOuEquivalente : Bool) : Bool :=
  (elementos98.all fun e => consta e || (decide (e = .m_entregaDasAcoes) && !resultanteAnonima)) && criteriosEBases &&
  (!ofertaPublica || conteudoDeProspetoOuEquivalente)

/-- The balance sheet attached to the plan. -/
inductive Balanco98
  /-- Balance sheet of the last financial year, closed on this day. -/
  | ultimoExercicio (encerrado : Date)
  /-- Balance sheet drawn up at this date. -/
  | reportado (data : Date)
  /-- Balance sheet of the first half of the financial year in which the plan is dated. -/
  | primeiroSemestreEmCurso (obrigadaAContasSemestrais : Bool)

/-- Source: DL 262/1986 [anexo] art. 98 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Balance sheets that may be used: of the last year, if closed
in the six months before the plan; one at a date not earlier than the three months before the
plan; of the first half of the current year, if the company must publish half-yearly accounts. -/
def balancoAdmitido98 (projeto : Date) : Balanco98 → Bool
  | .ultimoExercicio e => decide (mesesAntes projeto 6 ≤ e) && decide (e ≤ projeto)
  | .reportado d => decide (mesesAntes projeto 3 ≤ d) && decide (d ≤ projeto)
  | .primeiroSemestreEmCurso obrigada => obrigada

/-- Closed on 28 February: a plan of 31 August may use the accounts of the year, and one of 31 May
the balance sheet at that date. -/
example :
    balancoAdmitido98 ⟨2026, 8, 31⟩ (.ultimoExercicio ⟨2026, 2, 28⟩) = true ∧
    balancoAdmitido98 ⟨2026, 8, 31⟩ (.ultimoExercicio ⟨2026, 2, 27⟩) = false ∧
    balancoAdmitido98 ⟨2026, 5, 31⟩ (.reportado ⟨2026, 2, 28⟩) = true ∧
    balancoAdmitido98 ⟨2026, 5, 31⟩ (.reportado ⟨2026, 2, 27⟩) = false := by decide

/-- Number of the calendar quarter of a date. -/
def trimestre (d : Date) : Nat := 4 * d.y + (d.m - 1) / 3

/-- The other reading of 98 n.º 2 b): the date is not earlier than the previous calendar quarter. -/
def trimestreCivil98 (projeto data : Date) : Bool :=
  decide (data ≤ projeto) && decide (trimestre projeto ≤ trimestre data + 1)

/-- Every balance sheet accepted by the three-month reading is accepted by the calendar-quarter reading. -/
theorem leitura_trimestre98 (p d : Date) (hp : p.valid = true) (hd : d.valid = true)
    (h : balancoAdmitido98 p (.reportado d) = true) : trimestreCivil98 p d = true := by
  have hb := daysInMonth_bounds d.y d.m
  have hc := daysInMonth_bounds ((p.y * 12 + (p.m - 1) - 3) / 12)
    ((p.y * 12 + (p.m - 1) - 3) % 12 + 1)
  simp [Date.valid] at hp hd
  simp [balancoAdmitido98, trimestreCivil98, le_iff, trimestre] at h ⊢
  simp only [mesesAntes, Date.key] at h
  simp only [Date.key]
  omega

/-- A company whose year is the calendar year can use its annual balance sheet only in plans dated
up to 30 June. -/
theorem balanco_anual_ate_junho98 (y : Nat) (p : Date) (hp : p.valid = true) :
    balancoAdmitido98 p (.ultimoExercicio ⟨y, 12, 31⟩) = true ↔
      (⟨y, 12, 31⟩ : Date) ≤ p ∧ p ≤ (⟨y + 1, 6, 30⟩ : Date) := by
  have hb := daysInMonth_bounds p.y p.m
  have hc := daysInMonth_bounds ((p.y * 12 + (p.m - 1) - 6) / 12)
    ((p.y * 12 + (p.m - 1) - 6) % 12 + 1)
  have junho : p.m = 6 → Date.daysInMonth p.y p.m = 30 := by
    intro h
    simp [h, Date.daysInMonth]
  simp [Date.valid] at hp
  simp only [balancoAdmitido98, Bool.and_eq_true, decide_eq_true_eq, le_iff, mesesAntes, Date.key]
  omega

/-! ## CSC 100 — registration of the plan and the meeting -/

/-- Contents of the notice of the meeting (n.º 3). -/
structure Convocatoria100 where
  consultaDeDocumentos : Bool
  avisoDeObservacoes : Bool
  dataDaReuniao : Bool

/-- Source: DL 262/1986 [anexo] art. 100 n.º 3 (vigor 1900-01-01). The notice says that the documents may be consulted, that
observations may be sent up to five business days before the meeting, and the date of the meeting. -/
def convocatoriaCompleta100 (c : Convocatoria100) : Bool := c.consultaDeDocumentos && c.avisoDeObservacoes && c.dataDaReuniao

/-- Source: DL 262/1986 [anexo] art. 100 n.º 1, 2 and 6 (vigor 1900-01-01). The meeting is regular: the plan was registered, the
notice was published after that, and a full month has passed since the publication; or the members resolve under CSC 54. -/
def assembleiaRegular100 (registoDoProjeto publicacaoConvocatoria assembleia : Date) (c : Convocatoria100)
    (deliberacaoNosTermosDo54 : Bool) : Bool :=
  deliberacaoNosTermosDo54 ||
  (decide (registoDoProjeto ≤ publicacaoConvocatoria) && convocatoriaCompleta100 c &&
    decide (addMonths publicacaoConvocatoria 1 < assembleia))

/-- Source: DL 262/1986 [anexo] art. 100 n.º 4 (vigor 1900-01-01). The notice is published automatically, free of charge and
together with the registration of the plan, if its contents were given in the request for registration. -/
def publicacaoAutomatica100 (indicadosNoPedidoDeRegisto : Convocatoria100) : Bool :=
  convocatoriaCompleta100 indicadosNoPedidoDeRegisto

/-- Source: DL 262/1986 [anexo] art. 100 n.º 3 b) (vigor 1900-01-01). Members, creditors and workers' representatives (or the
workers, if there are none) may send observations on the plan up to five business days before the meeting. -/
def observacaoEmTempo100 (C : Cal) (observacao assembleia : Date) : Bool :=
  decide (5 ≤ diasUteisAte C observacao assembleia)

/-! ## CSC 101 — consultation of documents -/

/-- Persons who may want to consult the documents of the merger. -/
inductive Interessado | socio | credor | representanteDosTrabalhadores | trabalhador | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 101 n.º 1 and 5 (vigor 1900-01-01). From the publication of the registration of the plan,
members, creditors and workers' representatives of any participant, or the workers where there are no representatives, may
consult at the seat of each company the plan, the reports and opinions, and the accounts of the last three years. This
right remains when the documents are on the website. -/
def podeConsultar101 (quem : Interessado) (haRepresentantes : Bool) (publicacao t : Date) : Bool :=
  decide (publicacao ≤ t) &&
  match quem with
  | .socio | .credor | .representanteDosTrabalhadores => true
  | .trabalhador => !haRepresentantes
  | .outro => false

/-- Source: DL 262/1986 [anexo] art. 101 n.º 4 (vigor 1900-01-01). The website replaces the copies if the documents are on it, in
a format that can be read, saved and printed faithfully, from the registration of the plan until one year after the
meeting. -/
def sitioDispensaCopias101 (registo assembleia disponivelDesde disponivelAte : Date) (formatoFidedigno : Bool) : Bool :=
  formatoFidedigno && decide (disponivelDesde ≤ registo) && decide (addMonths assembleia 12 ≤ disponivelAte)

/-- Source: DL 262/1986 [anexo] art. 101 n.º 1, 4 and 6 (vigor 1900-01-01). The company must give free copies to those who may
consult, unless the website replaces them and is not down for technical reasons. -/
def deveCopias101 (podeConsultar sitioDispensa indisponibilidadeTecnica : Bool) : Bool :=
  podeConsultar && (!sitioDispensa || indisponibilidadeTecnica)

/-- Source: DL 262/1986 [anexo] art. 101 n.º 3 (vigor 1900-01-01). Copies may be sent by e-mail only to members who agreed before
to electronic communication. -/
def copiaPorCorreioEletronico101 (quem : Interessado) (consentimentoPrevio : Bool) : Bool :=
  decide (quem = .socio) && consentimentoPrevio

/-- Source: DL 262/1986 [anexo] art. 101 n.º 2 (vigor 1900-01-01). An opinion of the workers' representatives received up to the
date of the meeting is attached to the report. -/
def anexarParecer101 (recebido assembleia : Date) : Bool := decide (recebido ≤ assembleia)

/-! ## CSC 101-A and 101-B — opposition of the creditors -/

/-- Source: DL 262/1986 [anexo] art. 101-A (vigor 1900-01-01). A creditor may oppose the merger in court within three months of
the publication of the registration of the plan if his credit is older than that publication, the merger harms his
rights, and he asked the company for payment or security at least 15 days before, without success. -/
def oposicaoAdmissivel101A (publicacao constituicaoDoCredito : Date) (prejuizo : Bool) (p : PedidoCredor) : Bool :=
  decide (constituicaoDoCredito < publicacao) && prejuizo &&
  ateFimEmJuizo (addMonths publicacao 3) p.pedido &&
  haPeloMenos 15 p.solicitacao p.pedido && !p.atendida

/-- A creditor who makes his demand up to 74 days after the publication can always oppose in time; the three months do not
protect one who waits for the last two weeks to address the company. -/
theorem solicitacao_a_tempo101A (pub cred s : Date) (hv : pub.valid = true) (hy : 1 ≤ pub.y) (hc : cred < pub)
    (hs : s.toDays ≤ pub.toDays + 74) : ∃ x, oposicaoAdmissivel101A pub cred true ⟨s, false, x⟩ = true := by
  refine ⟨addMonths pub 3, ?_⟩
  have h1 := tres_meses pub hv hy
  simp [oposicaoAdmissivel101A, haPeloMenos, hc, ateFimEmJuizo_self]
  omega

/-- Where an opposition stands. -/
inductive Oposicao101B
  | pendente
  | improcedenteTransitada
  /-- Dismissal without a decision on the merits, on this day; new action, if any, on the second day. -/
  | absolvicaoDaInstancia (data : Date) (novaAcao : Option Date)
  /-- The opposition was upheld and the debt is not yet paid, secured or deposited. -/
  | procedentePorCumprir
  | desistencia
  | satisfeitoOuCaucaoPrestada
  | consentimentoNaInscricao
  | consignacaoEmDeposito

/-- Source: DL 262/1986 [anexo] art. 101-B n.º 1 (vigor 1900-01-01). The opposition no longer blocks the definitive
registration: it failed by a final decision; it was dismissed on procedural grounds and no new action came within 30 days;
the creditor withdrew, was paid or given the security agreed or fixed, consented, or the sum was deposited. -/
def levantada101B (hoje : Date) : Oposicao101B → Bool
  | .pendente | .procedentePorCumprir => false
  | .improcedenteTransitada | .desistencia | .satisfeitoOuCaucaoPrestada | .consentimentoNaInscricao
  | .consignacaoEmDeposito => true
  | .absolvicaoDaInstancia d nova => decide (d.toDays + 30 < hoje.toDays) && !(nova.any (ateDias d 30))

/-- Source: DL 262/1986 [anexo] art. 101-B n.º 1 (vigor 1900-01-01). The opposition of any creditor is enough to prevent the
definitive registration of the merger. -/
def inscricaoImpedida101B (hoje : Date) (oposicoes : List Oposicao101B) : Bool :=
  oposicoes.any fun o => !levantada101B hoje o

/-- What the court orders. -/
inductive Condenacao101B | reembolso | caucao

/-- Source: DL 262/1986 [anexo] art. 101-B n.º 2 (vigor 1900-01-01). If the opposition succeeds, the court orders repayment or,
if the credit cannot be demanded yet, security. -/
def condenacao101B (creditoExigivel : Bool) : Condenacao101B := if creditoExigivel then .reembolso else .caucao

/-- Source: DL 262/1986 [anexo] art. 101-B n.º 3 (vigor 1900-01-01). A contract clause that gives the creditor immediate payment
if the debtor merges applies whether or not he could oppose the merger. -/
def pagamentoImediato101B (clausulaContratual devedoraFundiuSe : Bool) : Bool := clausulaContratual && devedoraFundiuSe

/-! ## CSC 101-C and 101-D — bondholders and holders of other securities -/

/-- Source: DL 262/1986 [anexo] art. 101-C n.º 2 (vigor 1900-01-01). The meeting of bondholders of each company decides by absolute
majority of those present and represented. -/
def aprovada101C (presentesERepresentados favor : Nat) : Prop := 2 * favor > presentesERepresentados

/-- Kinds of holders in this article. -/
inductive Titular101C
  | obrigacionista
  /-- Convertible bonds or bonds with subscription rights; `direitoEspecifico`: a right was given to them for a merger. -/
  | convertivel (direitoEspecifico : Bool)

/-- Source: DL 262/1986 [anexo] art. 101-C n.º 1, 3 and 4 (vigor 1900-01-01). Bondholders may oppose (under 101-A and 101-B) only
if their meeting did not approve the merger, and only together, through a representative elected by it. Holders of
convertible bonds have the same right only if no specific right was given to them for a merger. -/
def podeOpor101C (t : Titular101C) (assembleiaAprovou atravesDeRepresentanteEleito : Bool) : Bool :=
  !assembleiaAprovou && atravesDeRepresentanteEleito &&
  match t with
  | .obrigacionista => true
  | .convertivel direitoEspecifico => !direitoEspecifico

/-- The majority of 101-C is stricter than the general rule for these meetings (majority of the votes cast, 355 n.º 7): it
implies it, but abstentions count against approval. -/
theorem abstencoes101C :
    (∀ favor contra abst : Nat, aprovada101C (favor + contra + abst) favor → contra < favor) ∧
    ¬ aprovada101C (4 + 1 + 5) 4 := by
  unfold aprovada101C
  exact ⟨fun f c a h => by omega, by omega⟩

/-- A meeting of holders of one species of securities. `total`: securities of that species. `presentes` and `favor` are
counted in securities for a) and in holders for c), as each paragraph says. -/
structure Especie101D where
  total : Nat
  presentes : Nat
  favor : Nat

/-- Source: DL 262/1986 [anexo] art. 101-D a) (vigor 1900-01-01). Absolute majority of the number of securities of each species. -/
def alteracaoDeliberada101D (especies : List Especie101D) : Prop :=
  especies ≠ [] ∧ ∀ e ∈ especies, 2 * e.favor > e.total

/-- Source: DL 262/1986 [anexo] art. 101-D c) (vigor 1900-01-01). Majority of the holders present and represented. -/
def aquisicaoAprovada101D (especies : List Especie101D) : Prop :=
  especies ≠ [] ∧ ∀ e ∈ especies, 2 * e.favor > e.presentes

/-- Source: DL 262/1986 [anexo] art. 101-D (vigor 1900-01-01). Holders of securities with special rights, other than shares, keep
rights at least equivalent, unless a) the meeting voted that they may be changed; b) no special meeting exists in the law or
the contract and every holder agreed; c) the plan provides for the purchase of the securities and the meeting approved
its terms. -/
def mantemDireitosEquivalentes101D (votacaoAlteracao votacaoAquisicao : Option (List Especie101D))
    (assembleiaEspecialPrevista todosConsentiram projetoPreveAquisicao : Bool) : Prop :=
  ¬ ((∃ v, votacaoAlteracao = some v ∧ alteracaoDeliberada101D v) ∨
     (assembleiaEspecialPrevista = false ∧ todosConsentiram = true) ∨
     (projetoPreveAquisicao = true ∧ ∃ v, votacaoAquisicao = some v ∧ aquisicaoAprovada101D v))

/-- Purchase is much easier to approve than a change of rights: in any species of two or more securities, one holder of a
single security, alone at the meeting, approves the purchase of all, but cannot approve a change. -/
theorem aquisicao_com_um_presente101D (n : Nat) (h : 2 ≤ n) :
    aquisicaoAprovada101D [⟨n, 1, 1⟩] ∧ ¬ alteracaoDeliberada101D [⟨n, 1, 1⟩] := by
  refine ⟨⟨by simp, fun e he => ?_⟩, fun h' => ?_⟩
  · simp at he; subst he; simp
  · have := h'.2 _ (List.mem_singleton.mpr rfl)
    simp at this; omega

/-! ## CSC 105 — exit of members who voted against -/

/-- Source: DL 262/1986 [anexo] art. 105 n.º 1 (vigor 1900-01-01). A member who voted against the plan, and to whom the law or the
contract gives the right to leave, may demand within one month of the resolution that the company buys his holding or has
it bought. -/
def podeExigirAquisicao105 (direitoNaLeiOuNoContrato votouContra : Bool) (deliberacao exigencia : Date) : Bool :=
  direitoNaLeiOuNoContrato && votouContra && atoEmMeses deliberacao 1 exigencia

/-- Resolution of 28 January 2027: the month ends on Sunday, 28 February, and passes to Monday. -/
example : podeExigirAquisicao105 true true ⟨2027, 1, 28⟩ ⟨2027, 3, 1⟩ = true ∧
    podeExigirAquisicao105 true true ⟨2027, 1, 28⟩ ⟨2027, 3, 2⟩ = false := by decide +kernel

/-- Who computes the price. -/
inductive Avaliador105 | conformeEstipulado | revisorPorAcordo | revisorDesignadoPelaOrdem
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 105 n.º 2 (vigor 1900-01-01). Unless the contract or the parties say otherwise, the price is
computed under the Código Civil 1021, at the moment of the resolution, by an auditor chosen by agreement or, failing that, by
an independent one appointed by the Ordem at the request of any interested party. -/
def avaliador105 (estipulacaoDiversa acordoNoRevisor : Bool) : Avaliador105 :=
  if estipulacaoDiversa then .conformeEstipulado
  else if acordoNoRevisor then .revisorPorAcordo else .revisorDesignadoPelaOrdem

/-- Last day (as a day number) to ask for the second valuation, which either party may do. `prazo`:
its length in days under the Código de Processo Civil. It starts with the knowledge of the first
result or, if the company offered no price or not regularly, 20 days after the member's demand.
Source: DL 262/1986 [anexo] art. 105 n.º 3 and 4 (vigor 1900-01-01); Lei 41/2013 [anexo] art. 138
(vigor 1900-01-01). -/
def fimSegundaAvaliacao105 (prazo : Nat) (contrapartidaRegular : Bool)
    (conhecimentoDaPrimeira exigencia : Date) : Nat :=
  let inicio :=
    if contrapartidaRegular then conhecimentoDaPrimeira.toDays else exigencia.toDays + 20
  cpcEnd calendario false inicio prazo

/-- Known on 18 December 2026: the ten days stop in the judicial holidays and end on 11 January. -/
example : Date.ofDays (fimSegundaAvaliacao105 10 true ⟨2026, 12, 18⟩ ⟨2026, 11, 2⟩) =
    ⟨2027, 1, 11⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 105 n.º 5 (vigor 1900-01-01). The member may also sell his holding to others; if he does it
within the month of n.º 1, the limits of the contract on transfers do not bind him. `socioComDireito`: he has the right to
leave of n.º 1. -/
def limitesDoContratoOponiveis105 (socioComDireito : Bool) (deliberacao alienacao : Date) : Bool :=
  !(socioComDireito && atoEmMeses deliberacao 1 alienacao)

/-! ## CSC 115 — claims of the extinguished company -/

/-- A creditor of the extinguished company: what is still neither paid nor secured, and when he claimed. -/
structure Reclamante115 where
  porPagar : Nat
  reclamou : Option Date

/-- Source: DL 262/1986 [anexo] art. 115 n.º 1 and 2 (vigor 1900-01-01). The rights are exercised by a special representative, whose
appointment any member or creditor may ask of the court; the period he gives for claims has at least 30 days. -/
def prazoValido115 (dias : Nat) : Bool := decide (30 ≤ dias)

/-- Source: DL 262/1986 [anexo] art. 115 n.º 4 (vigor 1900-01-01). Only those who claimed in the period take part. -/
def emTempo115 (aviso : Date) (dias : Nat) (r : Reclamante115) : Bool :=
  r.reclamou.any fun x => decide (x ≤ passaFim (aviso.addDays dias))

/-- Source: DL 262/1986 [anexo] art. 115 n.º 3 and 4 (vigor 1900-01-01). Division of an indemnity in cents: first the creditors who
claimed in time, for what is not paid or secured; the rest to the members who claimed in time, by the rules for the
division of the assets in a liquidation. Result: (to creditors, to members). -/
def reparticao115 (indemnizacao : Nat) (aviso : Date) (dias : Nat) (credores : List Reclamante115) : Nat × Nat :=
  let devido := ((credores.filter (emTempo115 aviso dias)).map (·.porPagar)).sum
  (min indemnizacao devido, indemnizacao - devido)

/-! ## CSC 116 — incorporation of a company held at 90 % or more -/

/-- Source: DL 262/1986 [anexo] art. 116 n.º 1 (vigor 1900-01-01). The simplified merger applies if the incorporating company holds
at least 90 % of the other, directly or through persons who hold for it in their own name. -/
def simplificada116 (capital detidoDiretamente detidoPorContaDela : Int) : Prop :=
  10 * (detidoDiretamente + detidoPorContaDela) ≥ 9 * capital

/-- Groups of rules of the merger chapter. -/
inductive Regras116 | trocaDeParticipacoes | relatoriosDeOrgaosEPeritos | responsabilidadeDeOrgaosEPeritos | restantes
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 116 n.º 2 (vigor 1900-01-01). Rules on exchange of holdings, on reports of company bodies and
experts, and on their liability do not apply to the simplified merger. -/
def aplicaveis116 (r : Regras116) : Bool := decide (r = .restantes)

/-- Source: DL 262/1986 [anexo] art. 116 n.º 3 d) (vigor 1900-01-01). Members with 5 % of the capital asked for a meeting on the
merger within 15 days of the publication of the registration of the plan. -/
def assembleiaRequerida116 (capital detidoPelosRequerentes : Int) (publicacao pedido : Date) : Prop :=
  20 * detidoPelosRequerentes ≥ capital ∧ pedido ≤ passaFim (publicacao.addDays 15)

/-- The merger may be registered on day `registo` without a resolution of the general meetings: the
plan says so; the members could see the documents at the seat from, at the latest, the 8th day after
the publication, and were told of it in the plan or together with it; and the 15 days of d) are over
with no meeting requested. Source: DL 262/1986 [anexo] art. 116 n.º 3 (vigor 1900-01-01). -/
def semAssembleia116 (indicadoNoProjeto : Bool) (publicacao documentosDesde : Date)
    (sociosAvisados assembleiaRequerida : Bool) (registo : Date) : Bool :=
  indicadoNoProjeto && decide (documentosDesde.toDays ≤ publicacao.toDays + 8) && sociosAvisados &&
    !assembleiaRequerida && decide (passaFim (publicacao.addDays 15) < registo)

/-- Published on 1 March 2027: the members may ask for the meeting until the 16th. -/
example : [5, 16, 17].map (fun d => semAssembleia116 true ⟨2027, 3, 1⟩ ⟨2027, 3, 1⟩ true false
    ⟨2027, 3, d⟩) = [false, false, true] := by decide +kernel

/-- Right to leave, under CSC 105 and so within one month of the resolution: members with 10 % or
less of the incorporated company who voted against the plan in a meeting requested under n.º 3 d).
Source: DL 262/1986 [anexo] art. 116 n.º 4 and 5 (vigor 1900-01-01). -/
def podeExonerarse116 (capital detido : Int) (assembleiaConvocadaPelaAlineaD votouContra : Bool)
    (deliberacao exigencia : Date) : Prop :=
  10 * detido ≤ capital ∧ assembleiaConvocadaPelaAlineaD = true ∧ votouContra = true ∧
    atoEmMeses deliberacao 1 exigencia = true

/-- The limit of 10 % never excludes anyone: where the simplified merger applies, no other member can hold more. -/
theorem limite_de_10_nao_exclui116 (capital d p q : Int) (hs : simplificada116 capital d p) (hq : d + p + q ≤ capital) :
    10 * q ≤ capital := by
  unfold simplificada116 at hs; omega

/-- Above 95 % the minority loses the meeting and with it the exit of n.º 4: all the other members together do not reach
the 5 % needed to ask for it. (In quotas and shares they keep the right to demand a purchase offer of CSC 490 n.º 5.) -/
theorem minoria_sem_assembleia116 (capital d p q : Int) (h95 : 100 * (d + p) > 95 * capital) (hq : d + p + q ≤ capital)
    (pub ped : Date) : ¬ assembleiaRequerida116 capital q pub ped := by
  unfold assembleiaRequerida116; omega

/-! ## CSC 117 — nullity of the merger -/

/-- Source: DL 262/1986 [anexo] art. 117 n.º 1 (vigor 1900-01-01). The only grounds, always by a court decision: the legal form was not
observed, or a resolution of a participant's general meeting was already declared null or annulled (final judgment
published on this day). -/
inductive Fundamento117
  | faltaDeForma
  | deliberacaoInvalida (publicacaoDaSentenca : Date)

def maisTarde (a b : Date) : Date := if a ≤ b then b else a

/-- Start of the six months of n.º 2. -/
def inicio117 (publicacaoDaFusao : Date) : Fundamento117 → Date
  | .faltaDeForma => publicacaoDaFusao
  | .deliberacaoInvalida s => maisTarde publicacaoDaFusao s

/-- Source: DL 262/1986 [anexo] art. 117 n.º 2 (vigor 1900-01-01). The action may be brought only while the defects are not cured, and
never after six months from the publication of the registered merger or of the final judgment on the resolution. -/
def acaoAdmissivel117 (publicacaoDaFusao : Date) (f : Fundamento117) (viciosSanados : Bool) (acao : Date) : Bool :=
  !viciosSanados && decide (acao ≤ addMonths (inicio117 publicacaoDaFusao f) 6)

/-- Source: DL 262/1986 [anexo] art. 117 n.º 1 and 3 (vigor 1900-01-01). The court does not declare the nullity if the defect is cured
within the period it fixes. -/
def declaraNulidade117 (acaoAdmissivel fundamentoProvado sanadoNoPrazoDoTribunal : Bool) : Bool :=
  acaoAdmissivel && fundamentoProvado && !sanadoNoPrazoDoTribunal

/-- Companies of a merger declared null. -/
inductive Sociedade117 | incorporante | incorporada | nova | fundida
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117 n.º 5 (vigor 1900-01-01). Acts done between the registration of the merger and the decision
stay valid. For the debts contracted in that time by the incorporating or new company, the incorporated or merged
companies are jointly liable with it. -/
def respondePorDivida117 (quem devedora : Sociedade117) (inscricao decisao contraida : Date) : Bool :=
  decide (quem = devedora) ||
  (decide (inscricao ≤ contraida) && decide (contraida < decisao) &&
    ((decide (devedora = .incorporante) && decide (quem = .incorporada)) ||
     (decide (devedora = .nova) && decide (quem = .fundida))))

/-! ## CSC 117-C — common plan and report of a cross-border merger -/

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 1 (vigor 2024-01-04). The common plan has the items of CSC 98 and: the rules for the
transfer of the shares; the closing date of the accounts used; the procedures for the workers' involvement, if any; the likely
effects on employment; and the draft contract or amendment, with the statutes if any. -/
def projetoComumCompleto117C (elementosDo98 regrasDeTransferencia dataDasContas : Bool)
    (haProcedimentosDeParticipacao procedimentosDescritos : Bool) (repercussoesNoEmprego projetoDeContrato : Bool) : Bool :=
  elementosDo98 && regrasDeTransferencia && dataDasContas && (!haProcedimentosDeParticipacao || procedimentosDescritos) &&
  repercussoesNoEmprego && projetoDeContrato

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 3, 4 and 9 (vigor 2024-01-04). The section for the members (price, exchange ratio,
consequences, their rights) is required unless all members, and all holders of other voting securities, of all the
participating companies waive it. -/
def seccaoSociosExigida117C (todosDispensaram : Bool) : Bool := !todosDispensaram

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 3, 5 and 10 (vigor 2024-01-04). The section for the workers (employment relations,
changes of conditions or places, branches) is required only if the company, with its branches, has more workers than
members of the management body. -/
def seccaoTrabalhadoresExigida117C (trabalhadoresComFiliais membrosDaAdministracao : Nat) : Bool :=
  decide (membrosDaAdministracao < trabalhadoresComFiliais)

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 2 and 11 (vigor 2024-01-04). The report of the management is not required when neither
section is. -/
def relatorioExigido117C (todosDispensaram : Bool) (trabalhadoresComFiliais membrosDaAdministracao : Nat) : Bool :=
  seccaoSociosExigida117C todosDispensaram || seccaoTrabalhadoresExigida117C trabalhadoresComFiliais membrosDaAdministracao

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 6 (vigor 2024-01-04). The report and the common plan are made available electronically
to the members and the workers' representatives (or the workers, if there are none) at least six weeks before the
meeting. -/
def disponibilizadoEmTempo117C (disponivel assembleia : Date) : Bool := haPeloMenos 42 disponivel assembleia

/-- What the management must do with an opinion of the workers. -/
structure DeveresParecer117C where
  informarSociosEAnexar : Bool
  respostaFundamentadaAteAAssembleia : Bool
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-C n.º 7 and 8 (vigor 2024-01-04). If the opinion of the workers' representatives (or the workers)
arrives by the date of the meeting, the management tells the members, attaches it to the report, and gives a reasoned answer
by the same date. -/
def deveresParecer117C (recebido : Option Date) (assembleia : Date) : DeveresParecer117C :=
  let b := recebido.any fun r => decide (r ≤ assembleia)
  ⟨b, b⟩

/-- Six weeks are longer than the month of the notice (CSC 100 n.º 2): if the meeting is on the first day allowed by the notice,
the report must have been available at least 10 days before the notice was published. -/
theorem relatorio_antes_da_convocatoria117C (disp conv a : Date) (hv : conv.valid = true) (hy : 1 ≤ conv.y)
    (ha : a.toDays = (addMonths conv 1).toDays + 1) (hd : disponibilizadoEmTempo117C disp a = true) :
    disp.toDays + 10 ≤ conv.toDays := by
  have := um_mes conv hv hy
  simp [disponibilizadoEmTempo117C, haPeloMenos] at hd
  omega

/-! ## CSC 117-F — approval of the cross-border merger and protection of the members -/

/-- A document that may or may not exist, and whether the meeting knew of it. -/
structure Documento where
  existe : Bool
  conhecido : Bool

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 2 (vigor 2024-01-04). The meeting may resolve only after it knows, if they exist, the report
of the management, the report of the auditor and the observations sent under CSC 100 n.º 3 b). -/
def podeDeliberar117F (relatorioDaAdministracao relatorioDoRevisor observacoes : Documento) : Bool :=
  [relatorioDaAdministracao, relatorioDoRevisor, observacoes].all fun d => !d.existe || d.conhecido

/-- A participant's vote: both drafts of n.º 1 approved, and the condition of n.º 4, if it was imposed, met. -/
structure Aprovacao117F where
  projetoComum : Bool
  projetoDeContrato : Bool
  condicaoDeParticipacaoDosTrabalhadores : Bool
  disposicoesDeParticipacaoAprovadas : Bool

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 1 and 4 (vigor 2024-01-04). Every participating company approves the common plan and the
draft contract or amendment. A meeting may make the merger depend on its approval of the workers' participation rules. -/
def fusaoAprovada117F (sociedades : List Aprovacao117F) : Bool :=
  !sociedades.isEmpty && sociedades.all fun s => s.projetoComum && s.projetoDeContrato &&
    (!s.condicaoDeParticipacaoDosTrabalhadores || s.disposicoesDeParticipacaoAprovadas)

/-- Grounds to attack the approval. -/
inductive Impugnacao117F
  | relacaoDeTrocaInadequada | contrapartidaInadequada | informacaoIrregularSobreTrocaOuContrapartida | outroVicio
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 5 (vigor 2024-01-04). An inadequate exchange ratio, an inadequate price, or irregular
information on them are not by themselves grounds to attack the approval; the general rules on invalidity remain. -/
def fundamentoAutonomo117F (i : Impugnacao117F) : Bool := decide (i = .outroVicio)

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 6 (vigor 2024-01-04). The resulting company pays all the prices offered in the plan up to
this day: two months after the definitive registration. -/
def fimPagamento117F (inscricaoDefinitiva : Date) : Date :=
  passaFim (addMonths inscricaoDefinitiva 2)

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 7 (vigor 2024-01-04). Any member of a participant with seat in Portugal who finds the price
offered in the plan inadequate may ask the court, within six months of the resolution, to fix an adequate one (CSC 105, at the
moment of the resolution). -/
def podePedirContrapartida117F (sedeEmPortugal consideraInadequada : Bool) (deliberacao pedido : Date) : Bool :=
  sedeEmPortugal && consideraInadequada && decide (deliberacao ≤ pedido) &&
    ateFimEmJuizo (addMonths deliberacao 6) pedido

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 8 and 10 (vigor 2024-01-04). Besides the cases in the law and the contract, a member of a
participant with seat in Portugal who voted against may leave for an adequate price, if he demands it within one month of the
resolution and the merger gives him holdings governed by the law of another Member State. CSC 105 applies. -/
def podeExonerarse117F (sedeEmPortugal votouContra recebeParticipacoesSobLeiDeOutroEstadoMembro : Bool)
    (deliberacao exigencia : Date) : Bool :=
  sedeEmPortugal && votouContra && recebeParticipacoesSobLeiDeOutroEstadoMembro &&
    atoEmMeses deliberacao 1 exigencia

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 11 (vigor 2024-01-04). A member who asked to leave and finds the price badly fixed may ask
the court for a supplement within six months of the resolution. -/
def podePedirSuplemento117F (pediuExoneracao consideraMalFixada : Bool) (deliberacao pedido : Date) : Bool :=
  pediuExoneracao && consideraMalFixada && decide (deliberacao ≤ pedido) &&
    ateFimEmJuizo (addMonths deliberacao 6) pedido

/-- Resolution of 26 January 2026: 26 July is in the judicial holidays. -/
example : podePedirSuplemento117F true true ⟨2026, 1, 26⟩ ⟨2026, 9, 1⟩ = true ∧
    podePedirSuplemento117F true true ⟨2026, 1, 26⟩ ⟨2026, 9, 2⟩ = false := by decide +kernel

/-- Claims of creditors and members while the registration is pending. -/
inductive Litigio117F | oposicaoDeCredor (o : Oposicao101B) | pedidoDeSocio

/-- Source: DL 262/1986 [anexo] art. 117-F n.º 12 (vigor 2024-01-04). The members' claims of n.º 7 to 11 never prevent the definitive
registration, unlike the opposition of a creditor (101-B). -/
def impedeInscricao117F (hoje : Date) : Litigio117F → Bool
  | .oposicaoDeCredor o => !levantada101B hoje o
  | .pedidoDeSocio => false

/-! ## CSC 117-G — prior certificate and registration of the cross-border merger -/

/-- The two controls by the commercial registry. -/
inductive Controlo117G | certificadoPrevio | fiscalizacaoNoRegisto
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-G n.º 1 and 2 (vigor 2024-01-04). The Portuguese registry issues the certificate for each
participant with seat in Portugal, at its request, and checks the merger at registration if the resulting company has its seat
in Portugal. -/
def competencia117G (c : Controlo117G) (participanteComSedeEmPortugal pedido resultanteComSedeEmPortugal : Bool) : Bool :=
  match c with
  | .certificadoPrevio => participanteComSedeEmPortugal && pedido
  | .fiscalizacaoNoRegisto => resultanteComSedeEmPortugal

/-- Length of the control for the certificate, in months: three, plus an extension of up to three
when signs of abusive, fraudulent or criminal purposes make further information or inquiries
necessary. Source: DL 262/1986 [anexo] art. 117-G n.º 5 and 9 (vigor 2024-01-04). -/
def mesesDeControlo117G (indicios diligenciasNecessarias : Bool) (mesesDeProrrogacao : Nat) : Nat :=
  if indicios && diligenciasNecessarias then 3 + min mesesDeProrrogacao 3 else 3

/-- Last day of that control, counted from the receipt of the request with all its documents and
passed to the next working day. Source: DL 262/1986 [anexo] art. 117-G n.º 5 and 9 (vigor
2024-01-04). -/
def fimControlo117G (pedidoCompleto : Date) (indicios diligenciasNecessarias : Bool)
    (mesesDeProrrogacao : Nat) : Date :=
  fimNoRegisto pedidoCompleto
    (mesesDeControlo117G indicios diligenciasNecessarias mesesDeProrrogacao)

/-- Request of 30 November 2026, with the three months more: 30 May 2027 is a Sunday. Request of 10
April 2026: 10 July is a Friday. Request of 11 April: Saturday passes to Monday. -/
example : fimControlo117G ⟨2026, 11, 30⟩ true true 3 = ⟨2027, 5, 31⟩ ∧
    fimControlo117G ⟨2026, 4, 10⟩ false false 0 = ⟨2026, 7, 10⟩ ∧
    fimControlo117G ⟨2026, 4, 11⟩ false false 0 = ⟨2026, 7, 13⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 117-G n.º 10 (vigor 2024-01-04). If complexity prevents a
decision in time, the registry must tell the companies why before the period ends: its last day is
still in time. The text gives no new end and no tacit decision. -/
def informouAtraso117G (fim informacao : Date) : Bool := decide (informacao ≤ fim)

/-- What the registry knows when it decides. -/
structure Situacao117G where
  atosEFormalidadesCumpridos : Bool
  /-- n.º 7 b): purposes verified as abusive, fraudulent or criminal. -/
  finsIlicitosVerificados : Bool
  /-- n.º 8: signs of such purposes. -/
  indicios : Bool

inductive Decisao117G | emite | recusaComPrazoParaSuprir | recusa
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-G n.º 3, 6, 7 and 8 (vigor 2024-01-04). The certificate is issued if all prior acts and formalities were
done. It is refused if one is missing (reasons are given, and a period to correct it may be allowed) or if unlawful purposes
are verified. n.º 8 (signs only) adds no decision, because its sentence has no main clause. -/
def decisao117G (s : Situacao117G) (concedePrazo : Bool) : Decisao117G :=
  if s.finsIlicitosVerificados then .recusa
  else if s.atosEFormalidadesCumpridos then .emite
  else if concedePrazo then .recusaComPrazoParaSuprir else .recusa

/-- Modelling choice for the incomplete sentence of n.º 8 (it does not prove the gap, which is in
the text): signs of abuse do not change the decision; their only effect is on the period (n.º 9),
where an extension needs them. -/
theorem indicios_sem_estatuicao117G :
    (∀ atos fins i j c, decisao117G ⟨atos, fins, i⟩ c = decisao117G ⟨atos, fins, j⟩ c) ∧
    fimControlo117G ⟨2026, 1, 15⟩ true true 3 ≠ fimControlo117G ⟨2026, 1, 15⟩ false true 3 := by
  refine ⟨fun _ _ _ _ _ => rfl, by decide +kernel⟩

theorem controlo_ate_seis_meses117G (i d : Bool) (n : Nat) : mesesDeControlo117G i d n ≤ 6 := by
  unfold mesesDeControlo117G
  split <;> omega

/-- Source: DL 262/1986 [anexo] art. 117-G n.º 12 (vigor 2024-01-04). Control at registration: all participants approved the common plan in the
same terms, and the workers' participation rules are fixed where they are necessary. -/
def fiscalizacao117G (aprovadoNosMesmosTermosPorTodas participacaoNecessaria participacaoFixada : Bool) : Bool :=
  aprovadoNosMesmosTermosPorTodas && (!participacaoNecessaria || participacaoFixada)

/-- Source: DL 262/1986 [anexo] art. 117-G n.º 11 and 13 (vigor 2024-01-04). The participants ask for the registration within six months of the
issue of the certificate, with the certificate (which the registry accepts as proof for a company of another Member State too)
and the common plan approved by the meeting. `certificados`: day of issue for each participant. -/
def pedidoDeRegisto117G (certificados : List (Option Date)) (projetoAprovadoJunto : Bool) (pedido : Date) : Bool :=
  projetoAprovadoJunto && !certificados.isEmpty &&
    certificados.all fun c => c.any fun e =>
      decide (e ≤ pedido) && decide (pedido ≤ fimNoRegisto e 6)

/-- Certificate of 13 August 2026: 13 February 2027 is a Saturday and passes to Monday, the 15th. -/
example : pedidoDeRegisto117G [some ⟨2026, 8, 13⟩] true ⟨2027, 2, 15⟩ = true ∧
    pedidoDeRegisto117G [some ⟨2026, 8, 13⟩] true ⟨2027, 2, 16⟩ = false := by decide +kernel

/-! ## CSC 117-I — cross-border incorporation of a wholly owned company -/

/-- Source: DL 262/1986 [anexo] art. 117-I n.º 1 (vigor 2024-01-04). The simplified regime applies if the incorporating company is the only
holder, directly or through persons who hold for it in their own name, of all the capital of each incorporated company
(`incorporadas`: capital, part held) and gives no new holdings in the merger. -/
def simplificada117I (incorporadas : List (Int × Int)) (atribuiNovasParticipacoes : Bool) : Prop :=
  (∀ s ∈ incorporadas, s.2 = s.1) ∧ atribuiNovasParticipacoes = false

/-- Rules on cross-border mergers that n.º 2 sets aside or leaves. -/
inductive Regras117I
  | trocaEContrapartida | relatorioDaAdministracaoDaIncorporada | relatoriosDePeritosDaIncorporada
  | sociosDaIncorporadaTornamSeSocios | restantes
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-I n.º 2 (vigor 2024-01-04). No rules on exchange and price, no reports of the management or experts of the
incorporated company, and its members do not become members of the incorporating company. -/
def aplicaveis117I (r : Regras117I) : Bool := decide (r = .restantes)

inductive Parte117I | incorporante | incorporada
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 117-I n.º 3 (vigor 2024-01-04). The general meetings of the incorporated companies need not approve the plan;
that of the incorporating company may be spared too if all the requirements of CSC 116 n.º 3 are met. -/
def aprovacaoExigida117I (p : Parte117I) (requisitosDo116 : Bool) : Bool :=
  match p with
  | .incorporada => false
  | .incorporante => !requisitosDo116

/-- Source: DL 262/1986 [anexo] art. 117-I n.º 4 (vigor 2024-01-04); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. When no general meeting approves, the plan, the notice about
observations and the reports that exist are available at least one month before the decision.
`disponiveis`: for each of these documents, the first day on which it was available. -/
def disponibilizacao117I (nenhumaAssembleiaAprova : Bool) (disponiveis : List Date) (decisao : Date) : Bool :=
  !nenhumaAssembleiaAprova ||
    (!disponiveis.isEmpty && disponiveis.all fun d => decide (d ≤ mesesAntes decisao 1))

/-- Available on 31 January for a decision on 28 February: the last day was 28 January. -/
example : disponibilizacao117I true [⟨2026, 1, 31⟩] ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 262/1986 [anexo] art. 117-I n.º 4 b) (vigor 2024-01-04). Members, creditors and workers' representatives may send observations up to
five business days before the date of the decision. -/
def observacaoEmTempo117I (C : Cal) (observacao decisao : Date) : Bool := decide (5 ≤ diasUteisAte C observacao decisao)

end Law.Acts.DL_262_1986.P002
