import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): publicity, limitation, sociedades em nome colectivo, quotas

## Articles formalized
CSC 165 (liquidation after invalidity of the contract), 168 (missing registration or publication), 174 (limitation);
sociedades em nome colectivo: 180 (non-competition), 183 (execution against a partner), 184 (death), 185 (withdrawal),
186 (exclusion), 189 (resolutions), 193 (management), 194 (amendments), 196 (return to activity);
sociedades por quotas: 203 (time of contributions), 205 (sale of the excluded member's quota), 207 (liability of the
other members), 211 (supplementary payments), 217 (profits), 221 (division of quotas), 222 to 224 (co-owned quotas),
225 and 226 (transmission on death), 229 (clauses on transfer).

## Modelling choices and readings
* Money is in cents, percentages in milli-percent (`Law.Common`). Periods in months or years end
  on the corresponding day (`Law.Prazos.addMonths`); a period of `n` days after day `d` has
  `d + n` as last day. "Quinze dias" (183 n.º 2) is counted as such; the Código Civil, art. 279
  d), treats it as two weeks, which end one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in
  168 n.º 3, in the durations of 185 and 229, in the minimum of 211 n.º 1, nor in the day a
  credit falls due (217).
* The end of the limitation of 174 passes from a Sunday or holiday too (`termo174`; Código Civil
  arts. 279 e) and 296), because the right is claimed by an act. The other reading: a prescription
  is a duration, and its end does not pass.
* 183 n.º 2 and 196 n.º 1: the request is an act in court, so the judicial holidays count as Sundays
  and the end passes them (Código Civil, art. 279 e), second part; `ateFimEmJuizo`). In the other
  reading a request can be filed during the judicial holidays, so they are not like Sundays and the
  end passes only Sundays and holidays.
* An act dated after `hoje` does not exist yet: it is left out before the period is checked.
* An exact share "na proporção de" is the relation `Proporcional` (cross-multiplication), so no rounding is invented.
* 165: the liquidation has to be finished within the period, so its end passes, as in 150 n.º 1. The
  extension by the court has no maximum in the text; its new end is an input. An extension voted by
  the partners, possible in a normal liquidation (CSC 150 n.º 2), has no effect here.
* 168: registration, publication, knowledge and impossibility are judged at the date of the operation. "Antes de terem
  decorrido dezasseis dias" is read with the Código Civil 279 b): day 16 after publication is still inside the period.
* 174 n.º 1 b): the period starts when both events have happened: end of the conduct (or its disclosure, if hidden) and
  first damage. n.º 5 replaces the length of the period, not its start; whether the act is a crime is an input.
* 180 n.º 5 creates a presumption, so there is an input for its rebuttal.
* 183: n.º 3 is applied whether or not the creditor asked for the liquidation of the part; n.º 4 only after a request.
* 184 n.º 1: the option for dissolution belongs to the case where the contract stipulates nothing
  to the contrary. n.º 5: the second 90 days follow the first, counted from their end already
  passed; a choice voted before the first period ends is accepted.
* 185 n.º 2 is read as the definition of "justa causa". n.º 4: effective on the later of the end of the financial year and
  three months after the communication; `efectiva185_leituras` gives the cases where "the end of the following year"
  would differ. The ten years of membership are counted to the date of the communication.
* 186 n.º 3: the 90 days of n.º 2 are attached to the resolution; the text gives no period for the court action. n.º 4 fixes
  the value at the resolution, and the text does not name the moment when the court decides; `direito186` covers n.º 4 only.
* 193: "maioria dos gerentes" is more than half of all managers. The text does not say what happens if neither side
  reaches it, and the result `semDecisao` says only that (`empate193`).
* 194 n.º 1: a clause allowing a majority below three quarters is treated as no authorization (unanimity applies).
* 203 n.º 1: "o prazo equivalente a metade da duração da sociedade" is a period of that length counted from the same event as the
  five years (the contract, or the resolution to increase the capital).
* 203 n.º 1 gives the last day of the period: "a partir do momento em que se cumpra" is the end of
  that day. 229 n.º 1, "uma vez decorridos", is true only from the next day on.
* 217 n.º 2, "vence-se decorridos 30 dias": `vencimento217` is the last of those days, when the
  company still pays in time; it is late from the next day on. The day does not pass, because it is
  when the credit falls due. The other reading takes "a extensão daquele prazo" as naming a period
  for the act of paying, so its end passes from a Sunday or holiday.
* 205 n.º 4: any opposition filed in time blocks the sale until the final judgment; whether the price reached the real
  value (n.º 3) is the merit of the opposition.
* 217 n.º 2: an extension voted for more than 60 days counts as 60.
* 222 n.º 4: "desde que representem, pelo menos, metade do valor" is read of the majority, as in the Código Civil 1407
  n.º 1, whose "maioria" is more than half of the heads (Código Civil 985 n.º 4); `leituras222` shows a case where reading it of all those present differs.
* 225 n.º 4: the contract may change how the price is fixed and paid; the suspension until payment is kept in any case.
* 226 n.º 1: without a declaration in time the quota is treated as transmitted; the text does not say so expressly.

## Findings
None.

## Left out
The valuation itself (CSC 105 n.º 2, Código Civil 1021); the pre-conditions of supplementary payments (CSC 210);
the cases of withdrawal or exclusion "previstos na lei ou no contrato", which are `Bool` inputs.
-/

namespace Law.Acts.DL_262_1986.P004

open Law Law.Prazos

/-! ## Helpers -/

/-- `x` happened no later than `n` days after `d`. -/
def ateDias (d : Date) (n : Nat) (x : Date) : Bool := decide (x ≤ d.addDays n)

/-- `x` is not later than `n` days after `d`, for an act: the end passes from a Sunday or holiday to
the next working day. -/
def atoEmDias (d : Date) (n : Nat) (x : Date) : Bool := decide (x ≤ passaFim (d.addDays n))

/-- `some x` with `x` on or before `t`. -/
def ocorridoAte (x : Option Date) (t : Date) : Bool := x.any fun d => decide (d ≤ t)

def maisTarde (a b : Date) : Date := if a ≤ b then b else a
def maisCedo (a b : Date) : Date := if a ≤ b then a else b

/-- `parte` is the share of `total` that belongs to weight `peso` out of `soma`, exactly. -/
def Proporcional (total peso soma parte : Int) : Prop := parte * soma = total * peso

/-- CSC 188 n.º 1 (auxiliary): the part may be liquidated only if the company is dissolved or its net worth does not
fall below the share capital. Its negation is the input `provaImpossivel188` of `rumo183`; its value is `liquidavel188` in
`direito186`. -/
def parteLiquidavel (dissolvida : Bool) (situacaoLiquida capital valorDaParte : Cents) : Bool :=
  dissolvida || decide (capital ≤ situacaoLiquida - valorDaParte)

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

/-! ## CSC 165 — liquidation when the contract is null or annulled -/

/-- Who granted an extension of the liquidation period. -/
inductive Orgao | tribunal | socios
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 165 n.º 1 b) (vigor 1900-01-01). Last day of the out-of-court liquidation: two
years from the declaration of nullity or annulment; only an extension granted by the court counts.
The end passes from a Sunday or holiday. -/
def termo165 (declaracao : Date) (prorrogacao : Option (Orgao × Date)) : Date :=
  passaFim (match prorrogacao with
    | some (.tribunal, novo) => novo
    | _ => addMonths declaracao 24)

/-- Declared on 4 October 2024: the two years end on Sunday, 4 October 2026, and Monday is a
holiday, so the last day is Tuesday the 6th. An extension voted by the partners changes nothing. -/
example : [none, some (.socios, ⟨2027, 10, 4⟩)].map (termo165 ⟨2024, 10, 4⟩) =
    [⟨2026, 10, 6⟩, ⟨2026, 10, 6⟩] := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 165 n.º 1 a) (vigor 1900-01-01). Liquidators must be appointed unless the company
had not started its activity. -/
def nomearLiquidatarios165 (actividadeIniciada : Bool) : Bool := actividadeIniciada

/-- Which form or rules apply. -/
inductive Regras165 | sociedadeEmNomeColectivo | doContrato | supletivas
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 165 n.º 1 c) (vigor 1900-01-01). Resolutions follow the form of the sociedades em
nome colectivo, whatever the type of the company. -/
def formaDeliberacoes165 : Regras165 := .sociedadeEmNomeColectivo

/-- Source: DL 262/1986 [anexo] art. 165 n.º 1 d) (vigor 1900-01-01). The division follows the rules of the (invalid)
contract, unless those rules are themselves invalid. -/
def regrasPartilha165 (regrasInvalidasEmSiMesmas : Bool) : Regras165 :=
  if regrasInvalidasEmSiMesmas then .supletivas else .doContrato

/-- Source: DL 262/1986 [anexo] art. 165 n.º 1 e) (vigor 1900-01-01). Acts are registered only if the constitution of the
company is registered (`sujeito`: the act is otherwise subject to registration). -/
def haRegisto165 (constituicaoRegistada sujeito : Bool) : Bool := constituicaoRegistada && sujeito

/-- Persons who may want a judicial liquidation. -/
inductive Requerente165
  | socio | credorDaSociedade | credorDeSocioIlimitado | credorDeSocioLimitado | outro
  deriving DecidableEq

/-- The two requests of n.º 2. -/
inductive Pedido165 | liquidacaoJudicial | continuacaoJudicial
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 165 n.º 2 (vigor 1900-01-01). The request open on day `hoje`: judicial liquidation
before the partners start it; judicial continuation if it was started and did not end within the legal period. -/
def pedido165 (quem : Requerente165) (iniciada terminada : Bool) (termo hoje : Date) : Option Pedido165 :=
  match quem with
  | .socio | .credorDaSociedade | .credorDeSocioIlimitado =>
    if !iniciada then some .liquidacaoJudicial
    else if !terminada && decide (termo < hoje) then some .continuacaoJudicial
    else none
  | _ => none

/-! ## CSC 168 — missing registration or publication -/

/-- What the law says about an act that is not registered and published. -/
inductive RegimeDaFalta
  | nadaDiz | privaDeTodosOsEfeitos | especificaEfeitos (efeitoIncluido : Bool)

/-- Source: DL 262/1986 [anexo] art. 168 n.º 1 (vigor 1900-01-01). Whether a third party may rely on an act whose
registration and publication were not made. -/
def terceiroPodePrevalecerSe : RegimeDaFalta → Bool
  | .nadaDiz => true
  | .privaDeTodosOsEfeitos => false
  | .especificaEfeitos incluido => incluido

/-- An act of the company, as it stands toward one third party. -/
structure Acto168 where
  publicacaoObrigatoria : Bool
  sujeitoARegisto : Bool
  registo : Option Date
  publicacao : Option Date
  /-- The company proves that the third party knows the act (n.º 2). -/
  provaConhecimento : Bool
  /-- The third party proves that during the period of n.º 3 it could not learn of the publication. -/
  provaImpossibilidade : Bool

/-- Source: DL 262/1986 [anexo] art. 168 n.ºs 2, 3, 4 (vigor 1900-01-01). Whether the company may oppose the act to the
third party for an operation made on day `op`. -/
def oponivel168 (a : Acto168) (op : Date) : Bool :=
  if a.publicacaoObrigatoria then
    match a.publicacao with
    | some p =>
      if p ≤ op then !(ateDias p 16 op && a.provaImpossibilidade)
      else ocorridoAte a.registo op && a.provaConhecimento
    | none => ocorridoAte a.registo op && a.provaConhecimento
  else if a.sujeitoARegisto then ocorridoAte a.registo op
  else true

/-- Actions about resolutions of the partners. -/
inductive Accao168 | declaracaoDeNulidade | anulacao | suspensao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 168 n.º 5 (vigor 1900-01-01). Without proof that registration was requested, nullity and
annulment actions cannot proceed; a suspension action proceeds. -/
def podeProsseguir168 (a : Accao168) (provaDoPedidoDeRegisto : Bool) : Bool :=
  provaDoPedidoDeRegisto || decide (a = .suspensao)

/-- Source: DL 262/1986 [anexo] art. 168 n.º 5 (vigor 1900-01-01). No decision is given in any of them without that proof. -/
def podeSerDecidida168 (_ : Accao168) (provaDoPedidoDeRegisto : Bool) : Bool := provaDoPedidoDeRegisto

/-- If a third party that knows the act cannot also prove the impossibility of n.º 3, then publishing on or before the
day of the operation never makes an act less opposable. -/
theorem publicar_nao_prejudica (a : Acto168) (p op : Date) (hp : p ≤ op)
    (hc : a.provaConhecimento = true → a.provaImpossibilidade = false)
    (h : oponivel168 { a with publicacao := none } op = true) :
    oponivel168 { a with publicacao := some p } op = true := by
  unfold oponivel168 at *
  cases h1 : a.publicacaoObrigatoria <;> simp_all

/-! ## CSC 174 — limitation -/

/-- Moment of CSC 174 n.º 1 b): end of the conduct, or its disclosure if it was hidden, and the first damage (which need
not be complete). `none` while one of the two is missing. -/
structure Ilicito174 where
  termoDaConduta : Option Date
  ocultada : Bool
  revelacao : Option Date
  primeiroDano : Option Date

/-- Source: DL 262/1986 [anexo] art. 174 n.º 1 b) (vigor 2006-06-30). Start of the period for the duty to indemnify. -/
def inicioIlicito174 (i : Ilicito174) : Option Date :=
  match (if i.ocultada then i.revelacao else i.termoDaConduta), i.primeiroDano with
  | some c, some d => some (maisTarde c d)
  | _, _ => none

/-- Source: DL 262/1986 [anexo] art. 174 n.ºs 1, 2, 3, 4 (vigor 2006-06-30). The rights covered, with the fact from which the
period runs. -/
inductive Direito174
  /-- n.º 1 a): contribution or supplementary payment, from the start of the default. -/
  | entradaOuPrestacaoSuplementar (inicioDaMora : Option Date)
  /-- n.º 1 b): indemnity due to the company by founder, manager, director, auditor, liquidator, etc. -/
  | indemnizacaoSociedade (i : Ilicito174)
  /-- n.º 1 c): liability of the transferor, from the day the transfer is effective toward the company. -/
  | transmitente (eficazParaSociedade : Date)
  /-- n.º 1 d): any other obligation between the company and those persons, from its due date. -/
  | outraObrigacao (vencimento : Date)
  /-- n.º 1 e): acts in the name of a company irregular for lack of form or registration. -/
  | actoSociedadeIrregular (pratica : Date)
  /-- n.º 2: rights of partners and third parties against the same persons, and partners under CSC 82 and 83. -/
  | indemnizacaoSociosOuTerceiros (i : Ilicito174)
  /-- n.º 3: credits under CSC 163 and 164, from registration of the extinction; `outroTermo` is the end of the period
  given by other provisions, which prevails if earlier. -/
  | aposExtincao (registoDaExtincao : Date) (outroTermo : Option Date)
  /-- n.º 4: indemnity for a merger (CSC 114), from its definitive registration. -/
  | fusao (registoDefinitivo : Date)

/-- Source: DL 262/1986 [anexo] art. 174 n.ºs 1, 2, 3, 4 (vigor 2006-06-30). Day from which the period runs, if it has started. -/
def inicio174 : Direito174 → Option Date
  | .entradaOuPrestacaoSuplementar m => m
  | .indemnizacaoSociedade i | .indemnizacaoSociosOuTerceiros i => inicioIlicito174 i
  | .transmitente d | .outraObrigacao d | .actoSociedadeIrregular d | .aposExtincao d _ | .fusao d => some d

/-- Source: DL 262/1986 [anexo] art. 174 n.ºs 1 a 5 (vigor 2006-06-30). Length in months: five years, or the limitation
period of the crime if the unlawful act is one and that period is longer (`crime`, in months). -/
def meses174 (crime : Option Nat) : Nat :=
  match crime with
  | some c => if 60 < c then c else 60
  | none => 60

/-- Source: DL 262/1986 [anexo] art. 174 n.ºs 1 a 5 (vigor 2006-06-30). Nominal last day of the
limitation period, before it is passed; `none` if it has not started. -/
def ultimoDia174 (d : Direito174) (crime : Option Nat) : Option Date :=
  let t := (inicio174 d).map fun i => addMonths i (meses174 crime)
  match d with
  | .aposExtincao _ (some o) => t.map (maisCedo · o)
  | _ => t

/-- Source: DL 262/1986 [anexo] art. 174 n.ºs 1 a 5 (vigor 2006-06-30). Last day of the limitation
period, passed from a Sunday or holiday; `none` if it has not started. -/
def termo174 (d : Direito174) (crime : Option Nat) : Option Date :=
  (ultimoDia174 d crime).map passaFim

/-- The five years from a merger registered on 9 March 2020 end on Sunday, 9 March 2025. -/
example : ultimoDia174 (.fusao ⟨2020, 3, 9⟩) none = some ⟨2025, 3, 9⟩ ∧
    termo174 (.fusao ⟨2020, 3, 9⟩) none = some ⟨2025, 3, 10⟩ := by
  decide +kernel

/-- Hidden conduct that was never disclosed does not start the period, however old. -/
theorem ocultada_nao_prescreve (i : Ilicito174) (c : Option Nat) (h1 : i.ocultada = true) (h2 : i.revelacao = none) :
    termo174 (.indemnizacaoSociedade i) c = none := by
  simp [termo174, ultimoDia174, inicio174, inicioIlicito174, h1, h2]

/-- The criminal period can only postpone the nominal last day of the merger claim (and, by the same
step, of the others), before it is passed from a Sunday or holiday. -/
theorem crime_so_alonga_nominal (r : Date) (c : Option Nat) :
    ∃ t, ultimoDia174 (.fusao r) c = some t ∧ addMonths r 60 ≤ t := by
  refine ⟨addMonths r (meses174 c), rfl, addMonths_mono r ?_⟩
  unfold meses174; split <;> (try split) <;> omega

/-! ## CSC 180 — non-competition (sociedade em nome colectivo) -/

/-- On whose account the partner acts. -/
inductive Conta | propria | alheia
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 180 n.ºs 1, 3, 4 (vigor 1900-01-01). What the partner does outside the company.
`noObjecto`: the activity falls in the company's object, even if the company does not in fact carry it on (n.º 3). -/
inductive Facto180
  | actividade (conta : Conta) (noObjecto : Bool)
  /-- Limited-liability holding in another company; `noObjecto` refers to the activity of that company. -/
  | participacaoLimitada (capital lucros : Rate) (noObjecto : Bool)
  | socioDeResponsabilidadeIlimitada

/-- Source: DL 262/1986 [anexo] art. 180 n.ºs 1, 3, 4 (vigor 1900-01-01). Facts that need consent: a competing activity on
any account, a holding of at least 20 % of capital or profits in a competitor, and unlimited liability in any company. -/
def abrangido180 : Facto180 → Bool
  | .actividade _ noObjecto => noObjecto
  | .participacaoLimitada capital lucros noObjecto => noObjecto && (decide (20000 ≤ capital) || decide (20000 ≤ lucros))
  | .socioDeResponsabilidadeIlimitada => true

/-- Source: DL 262/1986 [anexo] art. 180 n.ºs 1, 5 (vigor 1900-01-01). Express consent of all the other partners, or consent
presumed because the fact is older than the partner's entry and all the others know it (unless rebutted). -/
def consentido180 (expressoDeTodosOsOutros anteriorAEntrada conhecidoDeTodosOsOutros presuncaoIlidida : Bool) : Bool :=
  expressoDeTodosOsOutros || (anteriorAEntrada && conhecidoDeTodosOsOutros && !presuncaoIlidida)

/-- Source: DL 262/1986 [anexo] art. 180 n.º 1 (vigor 1900-01-01). Breach of the prohibition. -/
def viola180 (f : Facto180) (consentido : Bool) : Bool := abrangido180 f && !consentido

/-- What the company may claim. -/
inductive Remedio180
  | indemnizacao
  /-- The business counts as made for the company. -/
  | negocioPorContaDaSociedade
  /-- Delivery of the partner's own earnings from the business. -/
  | entregaDosProventos
  /-- Assignment of the partner's rights to those earnings. -/
  | cessaoDosDireitos
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 180 n.º 2 (vigor 1900-01-01). Alternatives for one business made in breach: damages, or
instead of them the measure that fits the account on which it was made. -/
def remedios180 (violou : Bool) : Conta → List Remedio180
  | .propria => if violou then [.indemnizacao, .negocioPorContaDaSociedade] else []
  | .alheia => if violou then [.indemnizacao, .entregaDosProventos, .cessaoDosDireitos] else []

/-! ## CSC 183 — execution against a partner -/

/-- The assets a partner's creditor may want to seize. -/
inductive Bem183 | parteSocial | direitoAosLucros | quotaDeLiquidacao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 183 n.º 1 (vigor 1987-07-13). Only the right to profits and the liquidation share can
be executed, not the part itself. -/
def executavel183 : Bem183 → Bool
  | .parteSocial => false
  | .direitoAosLucros | .quotaDeLiquidacao => true

/-- Source: DL 262/1986 [anexo] art. 183 n.º 2 (vigor 1987-07-13). The creditor asks, in the 15 days after being notified of the
seizure, that the company be notified to liquidate the part. -/
def pedidoTempestivo183 (notificacaoDaPenhora : Date) (pedido : Option Date) : Bool :=
  pedido.any (ateFimEmJuizo (notificacaoDaPenhora.addDays 15))

/-- Notified on 8 July 2026: the end falls in the judicial holidays and passes to 1 September. -/
example : [1, 2].map (fun d => pedidoTempestivo183 ⟨2026, 7, 8⟩ (some ⟨2026, 9, d⟩)) =
    [true, false] := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 183 n.º 2 (vigor 1987-07-13). The period given to the company must be reasonable and not
longer than 180 days. -/
def prazoLiquidacaoValido183 (dias : Nat) (razoavel : Bool) : Bool := razoavel && decide (dias ≤ 180)

/-- Course of the execution. -/
inductive Rumo183
  | sobreOutrosBens
  | sociedadeLiquidaAParte
  | sobreLucrosEQuota (credorPodeRequererDissolucao : Bool)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 183 n.ºs 2, 3, 4 (vigor 1987-07-13). Other sufficient assets shown by the company come first;
after a request in time the company liquidates the part, unless it proves that CSC 188 forbids it: then the execution
stays on profits and liquidation share and the creditor may ask for dissolution. -/
def rumo183 (outrosBensSuficientes pedidoTempestivo provaImpossivel188 : Bool) : Rumo183 :=
  if outrosBensSuficientes then .sobreOutrosBens
  else if pedidoTempestivo then
    if provaImpossivel188 then .sobreLucrosEQuota true else .sociedadeLiquidaAParte
  else .sobreLucrosEQuota false

/-- Source: DL 262/1986 [anexo] art. 183 n.º 5 (vigor 1987-07-13). On sale or adjudication of those rights the other partners
have pre-emption; those who exercise it (parts `partes`) receive `quinhoes` in proportion to the value of their parts. -/
def preferencia183 (objecto : Int) (partes quinhoes : List Int) : Prop :=
  quinhoes.length = partes.length ∧ ∀ x ∈ partes.zip quinhoes, Proporcional objecto x.1 partes.sum x.2

/-! ## CSC 184 — death of a partner -/

/-- What happens to the part of the deceased. -/
inductive Destino184
  /-- The surviving partners or the company pay the value of the part to the successor. -/
  | pagamentoDoValor
  | dissolucao
  | continuacaoComSucessor
  /-- Any other result set by the contract. -/
  | outroDoContrato
  deriving DecidableEq

/-- Choice made by the surviving partners. -/
inductive Escolha184
  | nenhuma
  /-- Dissolution, with the day on which it was communicated to the successor. -/
  | dissolver (comunicacao : Option Date)
  | continuar

/-- Title by which the part passes. n.º 8 puts the spouse's share of the common property under the same rules, so
no definition below depends on it. -/
inductive Titulo184 | sucessor | meacaoDoConjuge

/-- Facts of CSC 184 n.ºs 1 and 2. -/
structure Morte184 where
  titulo : Titulo184
  /-- Stipulation of the contract, if any. -/
  clausula : Option Destino184
  /-- Day on which the surviving partners learned of the death. -/
  conhecimento : Date
  escolha : Escolha184
  /-- Express consent of the successor to become a partner. -/
  consentimentoDoSucessor : Bool

/-- Source: DL 262/1986 [anexo] art. 184 n.ºs 1, 2 (vigor 2006-06-30). Result when the survivors make no effective choice: the
contract, or else payment of the value. A clause of continuation needs the successor's consent, which it cannot waive. -/
def supletivo184 (m : Morte184) : Destino184 :=
  match m.clausula with
  | none => .pagamentoDoValor
  | some .continuacaoComSucessor => if m.consentimentoDoSucessor then .continuacaoComSucessor else .pagamentoDoValor
  | some d => d

/-- Source: DL 262/1986 [anexo] art. 184 n.ºs 1, 2, 8 (vigor 2006-06-30). Result for the part: payment of its value by default;
dissolution if chosen and communicated to the successor within 90 days of knowledge of the death; continuation with the
successor if he expressly consents. -/
def destino184 (m : Morte184) : Destino184 :=
  match m.escolha with
  | .nenhuma => supletivo184 m
  | .dissolver c =>
    if m.clausula.isNone && c.any (atoEmDias m.conhecimento 90) then .dissolucao else supletivo184 m
  | .continuar => if m.consentimentoDoSucessor then .continuacaoComSucessor else supletivo184 m

/-- Source: DL 262/1986 [anexo] art. 184 n.º 3 (vigor 2006-06-30). Several successors may split the part freely or give it to one or
some of them: any list of shares that adds up to the part (zero for those left out). -/
def divisao184 (parte : Nat) (quinhoes : List Nat) : Prop := quinhoes.sum = parte

/-- Second choice of the partners when a successor is incapable (n.º 5). -/
inductive Opcao184 | dissolucao | liquidacaoDaParte
  deriving DecidableEq

/-- State of the company when a successor cannot become a partner with unlimited liability. -/
inductive Estado184
  | podeTransformar | transformada | deveOptar | optou (o : Opcao184)
  | representanteRequerExoneracao | representanteRequerDissolucao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 184 n.ºs 4, 5, 6, 8 (vigor 2006-06-30). Incapable successor: 90 days from knowledge to transform
the company so that he has limited liability; then 90 days to choose dissolution or liquidation of the part; then his
representative must ask for judicial withdrawal or, if not legally possible, administrative dissolution. -/
def incapaz184 (conhecimento : Date) (transformacao : Option Date) (opcao : Option (Date × Opcao184))
    (exoneracaoPossivel : Bool) (hoje : Date) : Estado184 :=
  let fim1 := passaFim (conhecimento.addDays 90)
  let fim2 := passaFim (fim1.addDays 90)
  if transformacao.any (fun d => decide (d ≤ hoje) && decide (d ≤ fim1)) then .transformada
  else match opcao.filter (fun x => decide (x.1 ≤ hoje) && decide (x.1 ≤ fim2)) with
    | some x => .optou x.2
    | none =>
      if hoje ≤ fim1 then .podeTransformar
      else if hoje ≤ fim2 then .deveOptar
      else if exoneracaoPossivel then .representanteRequerExoneracao
      else .representanteRequerDissolucao

/-- Known on 31 August 2026: the first period ends on Sunday, 29 November, and passes to the 30th.
The second, counted from there, ends on Sunday, 28 February, and passes to 1 March. -/
example :
    incapaz184 ⟨2026, 8, 31⟩ none none true ⟨2026, 11, 30⟩ = .podeTransformar ∧
    incapaz184 ⟨2026, 8, 31⟩ none none true ⟨2027, 3, 1⟩ = .deveOptar ∧
    incapaz184 ⟨2026, 8, 31⟩ none none true ⟨2027, 3, 2⟩ = .representanteRequerExoneracao := by
  decide +kernel

/-- A transformation dated 1 November does not count on 1 October. -/
example : incapaz184 ⟨2026, 9, 1⟩ (some ⟨2026, 11, 1⟩) none true ⟨2026, 10, 1⟩ =
    .podeTransformar := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 184 n.º 7 (vigor 2006-06-30). When the company is dissolved or the part is liquidated, the rights
and duties of the part end on the day of death, and the successor has only the right to the proceeds, valued at that
day (Código Civil 1021). The result is that reference day, if the rule applies. -/
def dataDeReferencia184 (morte : Date) (d : Destino184) : Option Date :=
  match d with
  | .dissolucao | .pagamentoDoValor => some morte
  | _ => none

/-- No successor becomes a partner without his consent, whatever the contract or the survivors decide. -/
theorem sem_consentimento_nao_continua (m : Morte184) (h : m.consentimentoDoSucessor = false) :
    destino184 m ≠ .continuacaoComSucessor := by
  obtain ⟨t, cl, k, e, c⟩ := m
  simp only at h; subst h
  cases e <;> cases cl <;> simp [destino184, supletivo184] <;> (try split) <;> simp_all <;> split <;> simp_all

/-! ## CSC 185 — withdrawal of a partner -/

/-- Duration of the company in the contract. -/
inductive Duracao185
  | naoFixada | vidaDeUmSocio | prazo (inicio fim : Date)

/-- Source: DL 262/1986 [anexo] art. 185 n.º 1 a) (vigor 1900-01-01). Duration not fixed, for the life of a partner, or longer
than 30 years. -/
def duracaoLonga185 : Duracao185 → Bool
  | .naoFixada | .vidaDeUmSocio => true
  | .prazo i f => decide (addMonths i 360 < f)

/-- Facts of n.º 2 a), b) and c). -/
inductive Facto185
  | naoDestituirGerente (haviaJustaCausa : Bool)
  | naoExcluirSocio (haviaJustaCausa : Bool)
  | destituicaoDoProprioDaGerencia

/-- Source: DL 262/1986 [anexo] art. 185 n.º 2 (vigor 1900-01-01). Just cause for withdrawal: one of the three facts, against the
express vote of the partner who leaves. -/
def justaCausa185 (contraVotoExpresso : Bool) (f : Facto185) : Bool :=
  contraVotoExpresso && match f with
    | .naoDestituirGerente j | .naoExcluirSocio j => j
    | .destituicaoDoProprioDaGerencia => true

/-- Ground invoked by the partner. -/
inductive Fundamento185
  | leiOuContrato (previsto : Bool)
  | duracao (d : Duracao185) (entrada : Date)
  | justaCausa (contraVotoExpresso : Bool) (f : Facto185) (conhecimento : Date)

/-- Source: DL 262/1986 [anexo] art. 185 n.ºs 1, 2, 3 (vigor 1900-01-01). Right to withdraw by a communication on day `com`: cases of
the law or contract; long duration and at least ten years as a partner; just cause used within 90 days of knowledge. -/
def podeExonerar185 (com : Date) : Fundamento185 → Bool
  | .leiOuContrato p => p
  | .duracao d entrada => duracaoLonga185 d && decide (addMonths entrada 120 ≤ com)
  | .justaCausa v f k => justaCausa185 v f && atoEmDias k 90 com

/-- Source: DL 262/1986 [anexo] art. 185 n.ºs 4, 5 (vigor 1900-01-01). Day on which withdrawal takes effect, also the reference day for
the value of the part: the end of the financial year of the communication, never before three months have passed. -/
def efectiva185 (com fimDoAnoSocial : Date) : Date := maisTarde fimDoAnoSocial (addMonths com 3)

/-- Other reading of n.º 4: always the end of a financial year, the following one if three months do not fit. -/
def efectiva185B (com fimDoAnoSocial fimDoAnoSeguinte : Date) : Date :=
  if addMonths com 3 ≤ fimDoAnoSocial then fimDoAnoSocial else fimDoAnoSeguinte

/-- With a financial year equal to the calendar year, the two readings of n.º 4 differ exactly for communications made from
October to December. -/
theorem efectiva185_leituras (com : Date) (hm : 1 ≤ com.m ∧ com.m ≤ 12) :
    efectiva185 com ⟨com.y, 12, 31⟩ ≠ efectiva185B com ⟨com.y, 12, 31⟩ ⟨com.y + 1, 12, 31⟩ ↔ 10 ≤ com.m := by
  have hd := daysInMonth_le (com.y + (com.m - 1 + 3) / 12) ((com.m - 1 + 3) % 12 + 1)
  have hle : addMonths com 3 ≤ (⟨com.y, 12, 31⟩ : Date) ↔ com.m ≤ 9 := by
    rw [le_iff]; simp only [addMonths, Date.key]; omega
  unfold efectiva185 efectiva185B maisTarde
  by_cases h9 : com.m ≤ 9
  · have h1 := hle.mpr h9
    rw [if_pos h1]
    constructor
    · intro hne
      exfalso; apply hne
      split
      · rename_i h2
        have h3 := (le_iff _ _).mp h1
        have h4 := (le_iff _ _).mp h2
        simp only [addMonths, Date.key] at h3 h4 ⊢
        simp only [Date.mk.injEq]; omega
      · rfl
    · intro h; omega
  · have h1 : ¬ addMonths com 3 ≤ (⟨com.y, 12, 31⟩ : Date) := fun h => h9 (hle.mp h)
    rw [if_neg h1]
    have h2 : (⟨com.y, 12, 31⟩ : Date) ≤ addMonths com 3 := by
      rw [le_iff] at h1 ⊢; omega
    rw [if_pos h2]
    constructor
    · intro _; omega
    · intro _ heq
      have := congrArg Date.m heq
      simp only [addMonths] at this; omega

/-! ## CSC 186 — exclusion of a partner -/

/-- Source: DL 262/1986 [anexo] art. 186 n.º 1 (vigor 2019-02-10). Grounds for exclusion. -/
inductive Fundamento186
  | leiOuContrato (previsto : Bool)
  /-- a), first part: serious breach of duties to the company, such as CSC 180. -/
  | violacaoGrave (imputavel grave : Bool)
  /-- a), second part: removal from management for just cause consisting in a culpable fact able to harm the company. -/
  | destituicaoDaGerencia (justaCausa factoCulposo susceptivelDePrejuizo : Bool)
  /-- b): support measure for an adult whose judicial decision so provides. -/
  | acompanhamentoDeMaior (resultaDaDecisao : Bool)
  /-- b): declaration of insolvency. -/
  | insolvencia
  /-- c): industry partner who becomes unable to provide the promised services. -/
  | impossibilidadeDeServicos (socioDeIndustria : Bool)

/-- Source: DL 262/1986 [anexo] art. 186 n.º 1 (vigor 2019-02-10). Whether the ground exists. -/
def fundamentoVerificado186 : Fundamento186 → Bool
  | .leiOuContrato p => p
  | .violacaoGrave i g => i && g
  | .destituicaoDaGerencia j c p => j && c && p
  | .acompanhamentoDeMaior r => r
  | .insolvencia => true
  | .impossibilidadeDeServicos s => s

/-- Who decides the exclusion. -/
inductive Via186 | deliberacao | tribunal
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 186 n.º 3 (vigor 2019-02-10). In a company with only two partners, exclusion on grounds a) and c)
is decided by the court alone. -/
def via186 (numeroDeSocios : Nat) : Fundamento186 → Via186
  | .violacaoGrave .. | .destituicaoDaGerencia .. | .impossibilidadeDeServicos .. =>
    if numeroDeSocios = 2 then .tribunal else .deliberacao
  | _ => .deliberacao

/-- `favor` reaches three quarters of `total`, or the higher majority `contrato` (a lower one is ignored). -/
def tresQuartosOuMais (contrato : Option Rate) (favor total : Nat) : Bool :=
  let r : Rate := match contrato with
    | some c => if 75000 < c then c else 75000
    | none => 75000
  decide (r * total ≤ 100000 * favor)

/-- Source: DL 262/1986 [anexo] art. 186 n.ºs 1, 2, 3 (vigor 2019-02-10). Valid exclusion by resolution: a ground that does not need
the court, three quarters of the votes of the remaining partners (or the higher majority of the contract), within 90 days
of the day on which one of the managers learned of the fact. -/
def exclusaoPorDeliberacao186 (numeroDeSocios : Nat) (f : Fundamento186) (contrato : Option Rate)
    (favor votosDosRestantes : Nat) (conhecimentoDeGerente deliberacao : Date) : Bool :=
  fundamentoVerificado186 f && decide (via186 numeroDeSocios f = .deliberacao) &&
    tresQuartosOuMais contrato favor votosDosRestantes &&
    atoEmDias conhecimentoDeGerente 90 deliberacao

/-- Source: DL 262/1986 [anexo] art. 186 n.ºs 4, 5 (vigor 2019-02-10). Right of the excluded partner: the value of the part at the
moment of the resolution (valued under CSC 105 n.º 2). If CSC 188 forbids liquidation, he has again the right to profits and
to the liquidation share until he is paid. -/
inductive Direito186 | valorEm (referencia : Date) | lucrosEQuotaAtePagamento (referencia : Date) | pago

/-- Source: DL 262/1986 [anexo] art. 186 n.ºs 4, 5 (vigor 2019-02-10). See `Direito186`. -/
def direito186 (deliberacao : Date) (liquidavel188 pago : Bool) : Direito186 :=
  if pago then .pago
  else if liquidavel188 then .valorEm deliberacao
  else .lucrosEQuotaAtePagamento deliberacao

/-- With one vote each, three quarters of up to three voters means all of them; from four voters on, all but one is enough. So in
a company of up to four partners a single remaining partner can prevent an exclusion (n.º 2). -/
theorem tresQuartos_unanimidade (favor n : Nat) (h : favor ≤ n) :
    (n ≤ 3 → (tresQuartosOuMais none favor n = true ↔ favor = n)) ∧
    (4 ≤ n → tresQuartosOuMais none (n - 1) n = true) := by
  unfold tresQuartosOuMais
  simp only [decide_eq_true_eq, Rate]
  constructor
  · intro _
    constructor <;> intro h1 <;> omega
  · intro _; omega

/-! ## CSC 189 — resolutions -/

/-- Source: DL 262/1986 [anexo] art. 189 n.º 1 (vigor 1900-01-01). Rule on resolutions and general meetings: what the law or the contract
provides for the sociedade em nome colectivo, or else the rule of the sociedades por quotas. -/
def regraAplicavel189 {α : Type} (leiOuContrato : Option α) (regraDasQuotas : α) : α := leiOuContrato.getD regraDasQuotas

/-- Source: DL 262/1986 [anexo] art. 189 n.º 2 (vigor 1900-01-01). Simple majority of the votes cast (abstentions do not count), unless
the law or the contract sets another test. -/
def aprovada189 (outraRegra : Option (Nat → Nat → Bool)) (favor contra : Nat) : Bool :=
  regraAplicavel189 outraRegra (fun f c => decide (c < f)) favor contra

/-- Matters listed in n.º 3. -/
inductive Materia189
  | relatorioDeGestao | documentosDePrestacaoDeContas | aplicacaoDosResultados
  /-- Bringing, settling or dropping actions of the company against partners or managers. -/
  | accoesContraSociosOuGerentes
  | nomeacaoDeGerentesDeComercio | consentimento180
  | outra (mencionadaNaLeiOuNoContrato : Bool)

/-- Source: DL 262/1986 [anexo] art. 189 n.º 3 (vigor 1900-01-01). Matters that must be decided by the partners. -/
def deliberacaoNecessaria189 : Materia189 → Bool
  | .outra m => m
  | _ => true

/-- Relation of a proxy to the partner. -/
inductive Representante189 | conjuge | ascendente | descendente | outroSocio | estranho
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 189 n.º 4 (vigor 1900-01-01). Valid representation at a general meeting: spouse, ascendant, descendant
or another partner; a letter addressed to the company is enough (`cartaASociedade`: that letter, or a more solemn act). -/
def representacaoValida189 (r : Representante189) (cartaASociedade : Bool) : Bool :=
  cartaASociedade && decide (r ≠ .estranho)

/-- Source: DL 262/1986 [anexo] art. 189 n.º 5 (vigor 1900-01-01). The minutes are signed by every partner, or proxy, who took part;
the list says for each participant whether he signed. -/
def actaAssinada189 (participantes : List Bool) : Bool := participantes.all id

/-! ## CSC 193 — management -/

/-- Decision of the managers on an opposition. -/
inductive Oposicao193 | procedente | improcedente | semDecisao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 193 n.º 1 (vigor 1987-07-13). The majority of the `n` managers decides on the merit of an
opposition; `apoiam` support it and `rejeitam` reject it. -/
def decisaoOposicao193 (n apoiam rejeitam : Nat) : Oposicao193 :=
  if n < 2 * apoiam then .procedente else if n < 2 * rejeitam then .improcedente else .semDecisao

/-- Source: DL 262/1986 [anexo] art. 193 n.º 1 (vigor 1987-07-13). Whether one manager alone may do an act: by default yes, with equal
and independent powers, unless another manager opposed it and the opposition was not rejected. `convencao` is a different rule
of the contract. -/
def podeAgirSozinho193 (convencao : Option Bool) (oposicao : Option Oposicao193) : Bool :=
  convencao.getD (match oposicao with
    | none | some .improcedente => true
    | some .procedente | some .semDecisao => false)

/-- Source: DL 262/1986 [anexo] art. 193 n.º 2 (vigor 1987-07-13). The opposition counts against a third party only if he knew of it. -/
def oposicaoOponivelATerceiro193 (terceiroConhecia : Bool) : Bool := terceiroConhecia

/-- An opposition stays undecided exactly when neither side has more than half of the managers. With two managers who disagree
this always happens. -/
theorem empate193 (n a r : Nat) :
    (decisaoOposicao193 n a r = .semDecisao ↔ 2 * a ≤ n ∧ 2 * r ≤ n) ∧ decisaoOposicao193 2 1 1 = .semDecisao := by
  refine ⟨?_, by decide⟩
  unfold decisaoOposicao193
  split
  · simp; omega
  · split
    · simp; omega
    · simp; omega

/-! ## CSC 194 — amendments and admission of partners -/

/-- Matters of CSC 194. -/
inductive Materia194 | alteracaoDoContrato | fusao | cisao | transformacao | dissolucao | admissaoDeNovoSocio
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 194 n.ºs 1, 2 (vigor 1900-01-01). Approval with `favor` of the `total` votes of all partners: unanimity,
or the majority authorized by the contract if it is at least three quarters. A new partner is admitted only by unanimity. -/
def aprovada194 (m : Materia194) (maioriaDoContrato : Option Rate) (favor total : Nat) : Bool :=
  match m, maioriaDoContrato with
  | .admissaoDeNovoSocio, _ => decide (favor = total)
  | _, some c => if 75000 ≤ c then decide (c * total ≤ 100000 * favor) else decide (favor = total)
  | _, none => decide (favor = total)

/-! ## CSC 196 — return to activity, opposition of creditors -/

/-- Response of the company to the opposition, with its date. -/
inductive Resposta196 | excluirSocio | continuarLiquidacao
  deriving DecidableEq

/-- Position of the partner's creditor. -/
inductive Estado196
  | semOposicao
  | aguardaSociedade
  | sociedadeDecidiu (r : Resposta196)
  | credorPodeExigirLiquidacaoDaParte
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 196 n.ºs 1, 2 (vigor 1900-01-01). Opposition in time: by judicial notification (notificação judicial
avulsa) requested in the 30 days after publication of the resolution to return to activity. -/
def oposicaoTempestiva196 (publicacao requerimento : Date) (notificacaoJudicialAvulsa : Bool) : Bool :=
  notificacaoJudicialAvulsa && ateFimEmJuizo (publicacao.addDays 30) requerimento

/-- Source: DL 262/1986 [anexo] art. 196 n.ºs 2, 3 (vigor 1900-01-01). After receiving the notification the company has 60 days to exclude
the partner or to continue the liquidation; otherwise the creditor may demand in court the liquidation of his debtor's part. -/
def estado196 (tempestiva : Bool) (recepcao : Date) (resposta : Option (Date × Resposta196)) (hoje : Date) : Estado196 :=
  if !tempestiva then .semOposicao
  else match resposta.filter (fun x => decide (x.1 ≤ hoje) && atoEmDias recepcao 60 x.1) with
    | some x => .sociedadeDecidiu x.2
    | none =>
      if hoje ≤ passaFim (recepcao.addDays 60) then .aguardaSociedade
      else .credorPodeExigirLiquidacaoDaParte

/-- Received on 1 September 2026: an answer dated 20 October does not count on 1 October. -/
example :
    let resposta := some (⟨2026, 10, 20⟩, Resposta196.excluirSocio)
    estado196 true ⟨2026, 9, 1⟩ resposta ⟨2026, 10, 1⟩ = .aguardaSociedade ∧
    estado196 true ⟨2026, 9, 1⟩ resposta ⟨2026, 10, 20⟩ = .sociedadeDecidiu .excluirSocio := by
  decide +kernel

/-! ## CSC 203 — time of the contributions -/

/-- Source: DL 262/1986 [anexo] art. 203 n.º 1 (vigor 2011-04-06). How a deferred contribution may be fixed: a certain date, or a certain and
determined fact (with the day it happened, if it did). Anything else is not allowed. -/
inductive Diferimento203
  | dataCerta (d : Date) | factoCertoEDeterminado (ocorreu : Option Date) | outro

/-- Source: DL 262/1986 [anexo] art. 203 n.º 1 (vigor 2011-04-06). Whether the clause has an allowed form. -/
def diferimentoValido203 : Diferimento203 → Bool
  | .outro => false
  | _ => true

/-- Half of the duration of the company, in days. -/
def metadeDaDuracao (inicio fim : Date) : Nat := (fim.toDays - inicio.toDays) / 2

/-- Source: DL 262/1986 [anexo] art. 203 n.º 1 (vigor 2011-04-06). Latest day from which the contribution may be demanded in any case: five
years after the contract (or the resolution to increase the capital), or a period of half the company's duration counted from the same
event, if that ends earlier. -/
def limite203 (contratoOuAumento : Date) (duracao : Option (Date × Date)) : Date :=
  let cinco := addMonths contratoOuAumento 60
  match duracao with
  | some (i, f) => maisCedo cinco (contratoOuAumento.addDays (metadeDaDuracao i f))
  | none => cinco

/-- Source: DL 262/1986 [anexo] art. 203 n.º 1 (vigor 2011-04-06). Whether the contribution may be demanded on day `hoje`. -/
def exigivel203 (d : Diferimento203) (contratoOuAumento : Date) (duracao : Option (Date × Date)) (hoje : Date) : Bool :=
  decide (limite203 contratoOuAumento duracao ≤ hoje) || match d with
    | .dataCerta x => decide (x ≤ hoje)
    | .factoCertoEDeterminado o => ocorridoAte o hoje
    | .outro => false

/-- Source: DL 262/1986 [anexo] art. 203 n.º 2 (vigor 2011-04-06). Instalments of two members (quotas `q1`, `q2`, amounts `p1`, `p2`, days
`d1`, `d2`) are simultaneous and equal fractions of each quota, unless otherwise agreed. -/
def prestacoesConformes203 (acordoEmContrario : Bool) (q1 p1 q2 p2 : Cents) (d1 d2 : Date) : Prop :=
  acordoEmContrario = true ∨ (d1 = d2 ∧ p1 * q2 = p2 * q1)

/-- Source: DL 262/1986 [anexo] art. 203 n.º 3 (vigor 2011-04-06). First day of default: only after a demand by the company that gives between 30
and 60 days to pay, whatever the dates in the contract. `interpelacao` is the day of the demand and the days given. -/
def inicioDaMora203 (interpelacao : Option (Date × Nat)) : Option Date :=
  match interpelacao with
  | some (d, n) => if 30 ≤ n ∧ n ≤ 60 then some ((passaFim (d.addDays n)).addDays 1) else none
  | none => none

/-- Without a demand by the company (or with a period outside 30 to 60 days) the limitation period of CSC 174 n.º 1 a) for the
contribution never starts, even after the five years of n.º 1. -/
theorem entrada_sem_interpelacao_nao_prescreve (c : Option Nat) (d : Date) (n : Nat) (h : n < 30 ∨ 60 < n) :
    termo174 (.entradaOuPrestacaoSuplementar (inicioDaMora203 none)) c = none ∧
    termo174 (.entradaOuPrestacaoSuplementar (inicioDaMora203 (some (d, n)))) c = none := by
  have : ¬ (30 ≤ n ∧ n ≤ 60) := by omega
  simp [termo174, ultimoDia174, inicio174, inicioDaMora203, this]

/-! ## CSC 205 — sale of the quota of the excluded member -/

/-- "Soma do montante em dívida com a prestação já efectuada por conta da quota". -/
def limiar205 (emDivida jaPrestado : Cents) : Cents := emDivida + jaPrestado

/-- Ways of selling the quota lost to the company. -/
inductive Venda205
  | hastaPublica
  /-- To third parties in another way, by resolution of the members, at this price. -/
  | terceirosPorOutroModo (preco : Cents)

/-- Source: DL 262/1986 [anexo] art. 205 n.º 1 (vigor 2011-04-06). Public auction is the default (`haOutraDeliberacao`: the members
resolved to sell to third parties in another way). A sale in another way below the unpaid amount plus what was paid needs the consent of
the excluded member. -/
def vendaAdmitida205 (haOutraDeliberacao : Bool) (emDivida jaPrestado : Cents) (consentimentoDoExcluido : Bool) :
    Venda205 → Bool
  | .hastaPublica => !haOutraDeliberacao
  | .terceirosPorOutroModo preco =>
    haOutraDeliberacao &&
      (decide (limiar205 emDivida jaPrestado ≤ preco) || consentimentoDoExcluido)

/-- Source: DL 262/1986 [anexo] art. 205 n.º 2 a) (vigor 2011-04-06). Division of the quota among the remaining members in proportion to their
quotas, each new quota being at least 1 € (CSC 219 n.º 3). -/
def divisaoProporcional205 (quota : Cents) (restantes novas : List Cents) : Prop :=
  novas.length = restantes.length ∧ novas.sum = quota ∧
  (∀ x ∈ restantes.zip novas, Proporcional quota x.1 restantes.sum x.2) ∧
  ∀ q ∈ novas, Law.Societario.CSC.minQuota ≤ q

/-- Source: DL 262/1986 [anexo] art. 205 n.º 2 b) (vigor 2011-04-06). Sale to all, some or one of the members, whole or divided otherwise:
three quarters of the votes of the capital (CSC 265 n.º 1, or more if the contract requires: `maioriaDoContrato`), the other
requirements of the contract, and the proportional share given to every member who demanded it. -/
def deliberacao205b (favor votosDoCapital : Int) (maioriaDoContrato : Option Int) (outrosRequisitos : Bool)
    (pedidosProporcionaisSatisfeitos : Bool) : Prop :=
  Law.Societario.CSC.lda265 favor votosDoCapital ∧ (∀ m, maioriaDoContrato = some m → m ≤ favor) ∧
  outrosRequisitos = true ∧ pedidosProporcionaisSatisfeitos = true

/-- A sale to members and the reaction of the excluded member. -/
structure VendaASocios205 where
  precoTotal : Cents
  emDivida : Cents
  jaPrestado : Cents
  /-- Real value of the quota (Código Civil 1021) when the resolution was passed. -/
  valorReal : Cents
  /-- Day on which the company told the excluded member the price, by registered letter. -/
  comunicacao : Option Date
  /-- Day on which he declared his opposition. -/
  oposicao : Option Date
  /-- Final judgment, asked for by a member, that declares the opposition ineffective. -/
  oposicaoIneficazTransitada : Option Date

/-- Source: DL 262/1986 [anexo] art. 205 n.º 3 (vigor 2011-04-06). The price is below the unpaid amount plus what was paid, so there may be an
opposition. -/
def precoInferior205 (v : VendaASocios205) : Bool := decide (v.precoTotal < limiar205 v.emDivida v.jaPrestado)

/-- Source: DL 262/1986 [anexo] art. 205 n.º 3 (vigor 2011-04-06). Opposition declared within 30 days of the communication of the price. -/
def oposicaoTempestiva205 (v : VendaASocios205) : Bool :=
  match v.comunicacao, v.oposicao with
  | some c, some o => atoEmDias c 30 o
  | _, _ => false

/-- Source: DL 262/1986 [anexo] art. 205 n.º 3 (vigor 2011-04-06). Merit of the opposition: in time, price below the sum, and price below the
real value of the quota. -/
def oposicaoFundada205 (v : VendaASocios205) : Bool :=
  precoInferior205 v && oposicaoTempestiva205 v && decide (v.precoTotal < v.valorReal)

/-- Source: DL 262/1986 [anexo] art. 205 n.ºs 3, 4 (vigor 2011-04-06). Whether the resolution may be executed on day `hoje`: the price must have been
communicated; if it is below the sum, the 30 days must have passed and, if there was an opposition, a final judgment must have declared it
ineffective. -/
def executavel205 (v : VendaASocios205) (hoje : Date) : Bool :=
  match v.comunicacao with
  | none => false
  | some c => decide (c ≤ hoje) &&
    (!precoInferior205 v ||
      (decide (passaFim (c.addDays 30) < hoje) &&
        (!oposicaoTempestiva205 v || ocorridoAte v.oposicaoIneficazTransitada hoje)))

/-- Price below the sum, told on 11 September 2026: the 30 days end on Sunday, 11 October, and the
opposition of Monday still blocks the sale. -/
example : executavel205 ⟨50, 60, 40, 80, some ⟨2026, 9, 11⟩, some ⟨2026, 10, 12⟩, none⟩
      ⟨2026, 10, 13⟩ = false ∧
    executavel205 ⟨50, 60, 40, 80, some ⟨2026, 9, 11⟩, some ⟨2026, 10, 13⟩, none⟩
      ⟨2026, 10, 13⟩ = true := by decide +kernel

/-- The quota cannot be divided among the remaining members (n.º 2 a)) if it is worth fewer euros than there are remaining members. -/
theorem divisao205_impossivel (quota : Cents) (restantes novas : List Cents) (h : quota < 100 * (restantes.length : Int)) :
    ¬ divisaoProporcional205 quota restantes novas := by
  rintro ⟨h1, h2, _, h4⟩
  have h5 : ∀ l : List Int, Law.Societario.CSC.ldaCapital l = l.sum := by
    intro l; induction l with
    | nil => rfl
    | cons a l ih => simp [Law.Societario.CSC.ldaCapital, ih]
  have h6 := Law.Societario.CSC.lda_capital_ge_members novas h4
  rw [h5, h2, h1] at h6
  simp only [Cents] at *
  omega

/-- A price that reaches the real value but not the sum of n.º 1: the excluded member can veto a private sale to third parties, but has no
founded opposition to the same price paid by the members. -/
theorem terceiros_e_socios (v : VendaASocios205) (h1 : v.precoTotal < v.emDivida + v.jaPrestado)
    (h2 : v.valorReal ≤ v.precoTotal) :
    vendaAdmitida205 true v.emDivida v.jaPrestado false
      (.terceirosPorOutroModo v.precoTotal) = false ∧
    oposicaoFundada205 v = false := by
  constructor
  · simpa [vendaAdmitida205, limiar205] using h1
  · have : ¬ v.precoTotal < v.valorReal := Int.not_lt.mpr h2
    simp [oposicaoFundada205, this]

/-! ## CSC 207 — liability of the other members -/

/-- Source: DL 262/1986 [anexo] art. 207 n.ºs 1, 4 (vigor 1986-11-29). What makes the other members liable: exclusion, or loss of part of the
quota to the company (whether or not the quota was sold); or, if the company made none of the declarations of CSC 204 n.º 2, an
execution against the defaulting member that could not recover the debt. -/
inductive Causa207
  | exclusaoOuPerdaParcial (deliberacao : Date)
  | execucaoFrustrada (proposituraDaAccao : Date) (semDeclaracao204 impossivelCobrar : Bool)

/-- Source: DL 262/1986 [anexo] art. 207 n.º 5 (vigor 1986-11-29). Day that decides who the other members are: the resolution, or the filing of
the execution. `none` if there is no liability. -/
def dataDeterminante207 : Causa207 → Option Date
  | .exclusaoOuPerdaParcial d => some d
  | .execucaoFrustrada d s i => if s && i then some d else none

/-- The unpaid contribution belongs to an old quota or to one created in a capital increase. -/
inductive Quota207 | antiga | novaDoAumento
  deriving DecidableEq

/-- A member other than the defaulting one. -/
structure Socio207 where
  entrada : Date
  saida : Option Date
  /-- Member before the capital increase. -/
  antigo : Bool
  quotaLiberada : Bool
  /-- Day on which he was called to pay. -/
  interpelacao : Date
  /-- Day on which he put his quota at the company's disposal. -/
  quotaADisposicao : Option Date

/-- Source: DL 262/1986 [anexo] art. 207 n.º 2 (vigor 1986-11-29). An old member whose quota is paid up frees himself from the debts of the new
quotas by putting his quota at the company's disposal within 30 days of being called to pay. No clause can exclude or limit this. -/
def desobrigado207 (q : Quota207) (s : Socio207) : Bool :=
  decide (q = .novaDoAumento) && s.antigo && s.quotaLiberada &&
    s.quotaADisposicao.any (atoEmDias s.interpelacao 30)

/-- Source: DL 262/1986 [anexo] art. 207 n.ºs 1, 2, 4, 5 (vigor 1986-11-29). Whether the member answers to the company. Old members answer for new
quotas and new members for old ones. -/
def responsavel207 (c : Causa207) (q : Quota207) (s : Socio207) : Bool :=
  match dataDeterminante207 c with
  | none => false
  | some d => decide (s.entrada ≤ d) && !(s.saida.any fun x => decide (x ≤ d)) && !desobrigado207 q s

/-- Source: DL 262/1986 [anexo] art. 207 n.º 1 (vigor 1986-11-29). Toward the company each liable member owes the whole unpaid part (joint and
several liability). -/
def devidoASociedade207 (c : Causa207) (q : Quota207) (s : Socio207) (emDivida : Cents) : Cents :=
  if responsavel207 c q s then emDivida else 0

/-- Source: DL 262/1986 [anexo] art. 207 n.º 1 (vigor 1986-11-29). Between themselves the liable members bear the debt in proportion to their quotas. -/
def partesInternas207 (emDivida : Cents) (quotas partes : List Cents) : Prop :=
  partes.length = quotas.length ∧ ∀ x ∈ quotas.zip partes, Proporcional emDivida x.1 quotas.sum x.2

/-- Source: DL 262/1986 [anexo] art. 207 n.º 3 (vigor 1986-11-29). A member who paid may take the place of the company against the excluded member
and his predecessors (CSC 206), up to what he paid. -/
def subRogacao207 (pago : Cents) : Cents := if 0 < pago then pago else 0

/-! ## CSC 211 — supplementary payments -/

/-- Resolution that calls for supplementary payments. -/
structure Deliberacao211 where
  data : Date
  fixaMontante : Bool
  /-- Days given to pay, if fixed. -/
  prazo : Option Nat
  comunicacaoAosSocios : Date
  /-- Day by which all the members had been called to pay up their quotas in full. -/
  todosInterpelados : Option Date

/-- Source: DL 262/1986 [anexo] art. 211 n.ºs 1, 2 (vigor 1900-01-01). Valid call: it fixes the amount and a period of at least 30 days from the
communication to the members, and all members had been called to pay up their quotas. -/
def deliberacaoValida211 (d : Deliberacao211) : Bool :=
  d.fixaMontante && d.prazo.any (fun n => decide (30 ≤ n)) && ocorridoAte d.todosInterpelados d.data

/-- Source: DL 262/1986 [anexo] art. 211 n.ºs 1, 2, 3 (vigor 1900-01-01). Whether payment can be demanded on day `hoje`: a valid call whose period
has ended, and a company not dissolved, whatever the cause. -/
def exigivel211 (d : Option Deliberacao211) (dissolucao : Option Date) (hoje : Date) : Bool :=
  match d with
  | none => false
  | some d => deliberacaoValida211 d &&
      d.prazo.any (fun n => decide (passaFim (d.comunicacaoAosSocios.addDays n) < hoje)) &&
      !ocorridoAte dissolucao hoje

/-! ## CSC 217 — right to the profits of the year -/

/-- Source: DL 262/1986 [anexo] art. 217 n.º 1 (vigor 1987-07-13). Minimum to distribute out of the distributable profit: half, unless the contract
sets another minimum (`clausula`) or a meeting called for the purpose decides otherwise with three quarters of the votes of the capital. -/
def minimoADistribuir217 (distribuivel : Cents) (clausula : Option Cents) (convocadaParaOEfeito : Bool)
    (favor votosDoCapital : Int) : Cents :=
  if convocadaParaOEfeito ∧ 3 * votosDoCapital ≤ 4 * favor then 0
  else clausula.getD (Law.Societario.CSC.mandatoryDividend distribuivel)

/-- Source: DL 262/1986 [anexo] art. 217 n.º 2 (vigor 1987-07-13). Days after the resolution at which the credit falls due: 30, plus up to 60 if
the members so resolve because of an exceptional situation of the company. -/
def diasVencimento217 (extensao : Option Nat) (situacaoExcepcional : Bool) : Nat :=
  30 + (if situacaoExcepcional then min (extensao.getD 0) 60 else 0)

/-- Source: DL 262/1986 [anexo] art. 217 n.º 2 (vigor 1987-07-13). Due day of the member's credit,
the last of the period; a deferral he consented to prevails. -/
def vencimento217 (deliberacao : Date) (extensao : Option Nat) (situacaoExcepcional : Bool)
    (diferimentoConsentido : Option Date) : Date :=
  diferimentoConsentido.getD (deliberacao.addDays (diasVencimento217 extensao situacaoExcepcional))

/-- Source: DL 262/1986 [anexo] art. 217 n.º 3 (vigor 1987-07-13). A share of the profits granted by the contract to managers or auditors is paid only
after the profits of the members are put to payment. -/
def podePagarParticipacao217 (previstaNoContrato lucrosDosSociosAPagamento : Bool) : Bool :=
  previstaNoContrato && lucrosDosSociosAPagamento

/-- Without the member's consent the wait is between 30 and 90 days, whatever the members vote. -/
theorem vencimento217_limites (e : Option Nat) (s : Bool) :
    30 ≤ diasVencimento217 e s ∧ diasVencimento217 e s ≤ 90 := by
  unfold diasVencimento217; split <;> omega

/-- With no clause, a minority with more than a quarter of the votes can always force the distribution of half of the profit. -/
theorem minoria217 (dp : Cents) (conv : Bool) (favor contra total : Int) (h1 : favor + contra ≤ total)
    (h2 : total < 4 * contra) :
    minimoADistribuir217 dp none conv favor total = Law.Societario.CSC.mandatoryDividend dp := by
  have : ¬ 3 * total ≤ 4 * favor := by omega
  simp [minimoADistribuir217, this]

/-! ## CSC 221 — division of quotas -/

/-- Ways in which a quota may be divided. -/
inductive Modo221
  | amortizacaoParcial
  | transmissaoParceladaOuParcial
  | partilhaOuDivisaoEntreContitulares
  /-- n.º 8: resolution of the company under CSC 204 n.º 2 (partial loss by a defaulting member). -/
  | deliberacao204
  | outro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 221 n.ºs 1, 2, 8 (vigor 2006-06-30). Valid division: an allowed way, in writing, into quotas that add up to
the old one and are each worth at least 1 € (CSC 219 n.º 3). -/
def divisaoValida221 (m : Modo221) (escrito : Bool) (quota : Cents) (novas : List Cents) : Prop :=
  m ≠ .outro ∧ escrito = true ∧ 2 ≤ novas.length ∧ Law.Societario.CSC.ldaCapital novas = quota ∧
  ∀ q ∈ novas, Law.Societario.CSC.minQuota ≤ q

/-- Source: DL 262/1986 [anexo] art. 221 n.º 3 (vigor 2006-06-30). A clause that forbids division is valid if it does not prevent the partition
between co-owners for more than five years (`mesesDeImpedimento`, `none` = without limit). -/
def proibicaoValida221 (impedePartilha : Bool) (mesesDeImpedimento : Option Nat) : Bool :=
  !impedePartilha || mesesDeImpedimento.any fun n => decide (n ≤ 60)

/-- Buyers of part of a quota, as far as the final part of CSC 228 n.º 2 matters. -/
inductive Adquirente | conjuge | ascendenteOuDescendente | socio | terceiro
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 221 n.ºs 4, 5, 6 (vigor 2006-06-30). Effect of the division toward the company: division by transfer needs the
consent of the company, given by resolution of the members (it covers transfer and division together), unless the contract provides
otherwise (`regraDoContrato`: `some true` it requires consent even for the free cases, `some false` it dispenses with it) or the transfer is between spouses, ascendants and descendants, or members. -/
def eficazParaSociedade221 (m : Modo221) (regraDoContrato : Option Bool) (a : Adquirente)
    (consentimentoPorDeliberacaoDosSocios : Bool) : Bool :=
  if m = .transmissaoParceladaOuParcial then
    !(regraDoContrato.getD (decide (a = .terceiro))) || consentimentoPorDeliberacaoDosSocios
  else true

/-- Source: DL 262/1986 [anexo] art. 221 n.º 7 (vigor 2006-06-30). An amendment that excludes or hinders division is effective only with the consent
of all the members affected (one entry for each). -/
def alteracaoEficaz221 (excluiOuDificulta : Bool) (consentimentoDosAfectados : List Bool) : Bool :=
  !excluiOuDificulta || consentimentoDosAfectados.all id

/-- A quota cannot be divided into more quotas than the number of euros it is worth; a quota below 2 € is indivisible. -/
theorem maximo_de_quotas221 (m : Modo221) (e : Bool) (q : Cents) (novas : List Cents) (h : divisaoValida221 m e q novas) :
    100 * (novas.length : Int) ≤ q ∧ 200 ≤ q := by
  obtain ⟨_, _, h2, h3, h4⟩ := h
  have h5 := Law.Societario.CSC.lda_capital_ge_members novas h4
  rw [h3] at h5
  simp only [Cents] at *
  omega

/-! ## CSC 222 to 224 — co-owned quotas -/

/-- A co-owner present at the vote: value of his share of the quota and how he wants to vote. -/
structure Contitular where
  valor : Nat
  voto : Bool

def valorDe (ps : List Contitular) (v : Bool) : Nat := ((ps.filter (·.voto == v)).map (·.valor)).sum
def cabecasDe (ps : List Contitular) (v : Bool) : Nat := (ps.filter (·.voto == v)).length

/-- Source: DL 262/1986 [anexo] art. 223 n.º 1 (vigor 1900-01-01) and art. 224 n.º 1 (vigor 1987-07-13). Majority of the co-owners under the Código
Civil 1407 n.º 1: more than half of them, who also hold at least half of the total value. -/
def maioria1407 (contitulares favor : Nat) (valorTotal valorFavor : Nat) : Bool :=
  decide (contitulares < 2 * favor) && decide (valorTotal ≤ 2 * valorFavor)

/-- Addressee of the company's communications. -/
inductive Destinatario222 | representanteComum | umDosContitulares
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 222 n.º 2 (vigor 1900-01-01). Communications go to the common representative or, if there is none, to one of the
co-owners. -/
def destinatario222 (haRepresentante : Bool) : Destinatario222 :=
  if haRepresentante then .representanteComum else .umDosContitulares

/-- Source: DL 262/1986 [anexo] art. 222 n.º 3 (vigor 1900-01-01). Each co-owner answers for the whole of the obligations of the quota (joint and several
liability). -/
def devidoPorCadaContitular222 (obrigacao : Cents) : Cents := obrigacao

/-- Result of a vote attached to a co-owned quota. -/
inductive Voto222
  /-- n.º 1: the common representative exercises the right. -/
  | peloRepresentante
  | porAcordo (v : Bool)
  | porMaioria (v : Bool)
  /-- No valid vote. -/
  | semVoto
  /-- Case not regulated by n.º 4 (fewer than two co-owners present). -/
  | naoRegulado
  deriving DecidableEq

/-- `v` wins among those present: more than half of them, holding at least half of the total value of the quota. -/
def vence222 (valorTotal : Nat) (ps : List Contitular) (v : Bool) : Bool :=
  decide (ps.length < 2 * cabecasDe ps v) && decide (valorTotal ≤ 2 * valorDe ps v)

/-- Source: DL 262/1986 [anexo] art. 222 n.ºs 1, 4 (vigor 1900-01-01). Vote of a co-owned quota. Rights are exercised by the common representative; if
he is prevented, or could be but was not yet appointed by the court (`semRepresentante`), the co-owners present vote: by agreement or,
failing it, by the majority of those present with at least half of the value, except where the consent of all is needed (CSC 224 n.º 1). -/
def voto222 (semRepresentante exigeTodos todosPresentes : Bool) (valorTotal : Nat) (ps : List Contitular) : Voto222 :=
  if !semRepresentante then .peloRepresentante
  else if ps.length < 2 then .naoRegulado
  else if ps.all (·.voto) then (if exigeTodos && !todosPresentes then .semVoto else .porAcordo true)
  else if ps.all (!·.voto) then (if exigeTodos && !todosPresentes then .semVoto else .porAcordo false)
  else if exigeTodos then .semVoto
  else if vence222 valorTotal ps true then .porMaioria true
  else if vence222 valorTotal ps false then .porMaioria false
  else .semVoto

/-- Other reading of n.º 4: the half of the value is counted over all those present. -/
def vence222B (valorTotal : Nat) (ps : List Contitular) (v : Bool) : Bool :=
  decide (ps.length < 2 * cabecasDe ps v) && decide (valorTotal ≤ 2 * (valorDe ps true + valorDe ps false))

/-- The readings differ when the majority by heads is poor in value: two co-owners with 10 each against one with 80. -/
theorem leituras222 : vence222 100 [⟨10, true⟩, ⟨10, true⟩, ⟨80, false⟩] true = false ∧
    vence222B 100 [⟨10, true⟩, ⟨10, true⟩, ⟨80, false⟩] true = true ∧
    voto222 true false true 100 [⟨10, true⟩, ⟨10, true⟩, ⟨80, false⟩] = .semVoto := by decide

/-- Two co-owners who disagree can never vote under n.º 4, whatever their shares. -/
theorem dois_em_desacordo (V a b : Nat) (e t : Bool) :
    voto222 true e t V [⟨a, true⟩, ⟨b, false⟩] = .semVoto := by
  simp [voto222, vence222, cabecasDe]

/-- The vote of n.º 4 counts those present, so it can pass without the majority of all co-owners of CSC 224 n.º 1 (read with the
Código Civil 985 n.º 4, "mais de metade"): two of three present out of five. -/
theorem presentes_sem_maioria_de_todos :
    voto222 true false false 100 [⟨30, true⟩, ⟨30, true⟩, ⟨10, false⟩] = .porMaioria true ∧
    maioria1407 5 2 100 60 = false := by decide

/-- How the common representative was designated. -/
inductive Origem223 | lei | testamento | contitulares | tribunal
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 223 n.º 1 (vigor 1900-01-01). Appointment or removal by the co-owners, when law or will does not designate the
representative: the majority of `maioria1407`, or another rule agreed between them and communicated to the company (its result). -/
def deliberacaoContitulares223 (designadoPorLeiOuTestamento : Bool) (outraRegraComunicada : Option Bool)
    (contitulares favor valorTotal valorFavor : Nat) : Bool :=
  !designadoPorLeiOuTestamento && outraRegraComunicada.getD (maioria1407 contitulares favor valorTotal valorFavor)

/-- Person chosen. -/
inductive Pessoa223 | contitular | conjugeDeContitular | estranho
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 223 n.º 2 (vigor 1900-01-01). Who may be designated by the co-owners: one of them or the spouse of one; a stranger only if
the contract expressly allows it or lets members be represented by strangers in resolutions. -/
def designavel223 (p : Pessoa223) (contratoAutoriza contratoPermiteRepresentacaoPorEstranho : Bool) : Bool :=
  decide (p ≠ .estranho) || contratoAutoriza || contratoPermiteRepresentacaoPorEstranho

/-- Source: DL 262/1986 [anexo] art. 223 n.º 3 (vigor 1900-01-01). Any co-owner may ask the court for the appointment when it cannot be obtained under
n.ºs 1 and 2. -/
def podePedirNomeacao223 (requerenteContitular nomeacaoImpossivel : Bool) : Bool := requerenteContitular && nomeacaoImpossivel

/-- Source: DL 262/1986 [anexo] art. 223 n.º 3 (vigor 1900-01-01). Any co-owner may ask the court to remove, for just cause, a representative not directly
designated by law. -/
def podePedirDestituicao223 (requerenteContitular justaCausa : Bool) (o : Origem223) : Bool :=
  requerenteContitular && justaCausa && decide (o ≠ .lei)

/-- Source: DL 262/1986 [anexo] art. 223 n.º 4 (vigor 1900-01-01). Appointment and removal must be communicated in writing, unless the company waives it, even
tacitly. -/
def comunicacaoCumprida223 (porEscrito dispensada : Bool) : Bool := porEscrito || dispensada

/-- Acts of the representative. -/
inductive Acto223
  /-- Any power of the quota not in n.º 6. -/
  | ordinario
  /-- Extinction, sale or charge of the quota, increase of obligations, waiver or reduction of the members' rights. -/
  | dispositivo
  deriving DecidableEq

/-- Who may grant powers of disposal (n.º 6). -/
inductive Atribuicao223
  | lei | testamento | tribunal | todosOsContitulares (comunicadaPorEscrito : Bool)

/-- Source: DL 262/1986 [anexo] art. 223 n.ºs 5, 6 (vigor 1900-01-01). Whether the representative may do the act toward the company. Ordinary powers may be
reduced, but only with written communication; acts of disposal need powers granted by law, will, court or all the co-owners, the
last communicated in writing. -/
def podePraticar223 (a : Acto223) (reducaoAbrangeOActo reducaoComunicadaPorEscrito : Bool)
    (atribuicao : Option Atribuicao223) : Bool :=
  match a with
  | .ordinario => !(reducaoAbrangeOActo && reducaoComunicadaPorEscrito)
  | .dispositivo => match atribuicao with
    | some (.todosOsContitulares c) => c
    | some _ => true
    | none => false

/-- Source: DL 262/1986 [anexo] art. 224 n.º 1 (vigor 1987-07-13). Resolution of the co-owners on their rights: majority, or the consent of all for extinction,
sale or charge of the quota, increase of obligations, waiver or reduction of the members' rights. -/
def aprovada224 (a : Acto223) (contitulares favor valorTotal valorFavor : Nat) : Bool :=
  match a with
  | .ordinario => maioria1407 contitulares favor valorTotal valorFavor
  | .dispositivo => decide (favor = contitulares)

/-- For whom a resolution of the co-owners has effect. -/
inductive Alcance224
  /-- Only between the co-owners, and for the representative toward them. -/
  | interno
  /-- Consent of all: n.º 2 does not limit its effect. -/
  | semLimiteDoN2
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 224 n.º 2 (vigor 1987-07-13). A resolution by majority has no effect toward the company. -/
def alcance224 : Acto223 → Alcance224
  | .ordinario => .interno
  | .dispositivo => .semLimiteDoN2

/-! ## CSC 225 and 226 — transmission of the quota on death -/

/-- Measures open to the company. -/
inductive Medida225 | amortizacao | aquisicaoPelaSociedade | aquisicaoPorSocioOuTerceiro
  deriving DecidableEq

/-- Choice of the interested persons if the price is not paid in time (n.º 5). -/
inductive Escolha225 | efectivarCredito | ineficaciaDaAlienacao
  deriving DecidableEq

/-- State of the price due by the buyer. -/
inductive Pagamento225
  | pago | aindaEmPrazo | faltaTempestiva (escolha : Option Escolha225)

/-- Legal situation of the quota after the death. -/
inductive Situacao225
  | transmitidaAosSucessores
  /-- The 90 days are running. -/
  | pendente
  | amortizada
  | alienada (m : Medida225)
  /-- The sale has no effect until the price is paid. -/
  | alienacaoSuspensa (m : Medida225)
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 225 n.º 3 (vigor 2006-06-30). The contract of purchase by a member or third party is signed by the representative of the
company and by the buyer, not by the successors. -/
def contratoOutorgado225 (representanteDaSociedade adquirente : Bool) : Bool := representanteDaSociedade && adquirente

/-- Source: DL 262/1986 [anexo] art. 225 n.ºs 4, 5 (vigor 2006-06-30). Effect of the measure taken. A purchase is suspended until payment; if payment fails, the
interested persons choose to enforce their credit or to treat the sale as ineffective, and then the quota is transmitted to them. -/
def efeitoDaMedida225 (m : Medida225) (p : Pagamento225) : Situacao225 :=
  match m, p with
  | .amortizacao, _ => .amortizada
  | m, .pago => .alienada m
  | _, .faltaTempestiva (some .ineficaciaDaAlienacao) => .transmitidaAosSucessores
  | m, _ => .alienacaoSuspensa m

/-- Source: DL 262/1986 [anexo] art. 225 n.ºs 1, 2, 4, 5 (vigor 2006-06-30). Situation of the quota on day `hoje`. `clausulaImpede`: the contract excludes the
transmission, or sets requirements that are not met. The company must then amortize, buy or find a buyer within 90 days of the day
on which one of the managers learned of the death; otherwise the quota is transmitted. -/
def situacao225 (clausulaImpede : Bool) (conhecimentoDeGerente : Option Date) (medida : Option (Date × Medida225))
    (pagamento : Pagamento225) (hoje : Date) : Situacao225 :=
  if !clausulaImpede then .transmitidaAosSucessores
  else match medida.filter (fun x => decide (x.1 ≤ hoje)), conhecimentoDeGerente with
    | some (d, m), some k =>
      if atoEmDias k 90 d then efeitoDaMedida225 m pagamento
      else .transmitidaAosSucessores
    | some (_, m), none => efeitoDaMedida225 m pagamento
    | none, some k =>
      if hoje ≤ passaFim (k.addDays 90) then .pendente else .transmitidaAosSucessores
    | none, none => .pendente

/-- Known on 1 September 2026: on 1 October, a measure dated 1 November or 15 December does not
count, and the 90 days are still running. -/
example : [⟨2026, 11, 1⟩, ⟨2026, 12, 15⟩].map (fun d => situacao225 true (some ⟨2026, 9, 1⟩)
    (some (d, .amortizacao)) .pago ⟨2026, 10, 1⟩) = [.pendente, .pendente] := by decide +kernel

/-- Position of the successors who may refuse the transmission. -/
inductive Estado226
  /-- No declaration in time: the quota is transmitted. -/
  | transmitida
  /-- The company still has time to act. -/
  | aguardaSociedade
  | medidaTomada (m : Medida225)
  /-- The successor may ask for the administrative dissolution of the company. -/
  | podeRequererDissolucao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 226 n.º 1 (vigor 2006-06-30). Refusal in time: declared in writing to the company within 90 days of knowledge of the death,
when the contract gives the successors a right to amortization or makes the transmission depend on their will. -/
def recusaValida226 (clausula : Bool) (conhecimentoDoObito : Date) (declaracao : Option Date) (porEscrito : Bool) : Bool :=
  clausula && porEscrito && declaracao.any (atoEmDias conhecimentoDoObito 90)

/-- Source: DL 262/1986 [anexo] art. 226 n.º 2 (vigor 2006-06-30). After receiving the declaration
the company has 30 days to amortize the quota, buy it or have it bought; otherwise the successor
may ask for administrative dissolution. To be used once the refusal was made or its 90 days are
over: before that, "no refusal" does not yet mean `transmitida`. -/
def estado226 (recusaValida : Bool) (recepcao : Date) (medida : Option (Date × Medida225)) (hoje : Date) : Estado226 :=
  if !recusaValida then .transmitida
  else match medida.filter (fun x => decide (x.1 ≤ hoje) && atoEmDias recepcao 30 x.1) with
    | some x => .medidaTomada x.2
    | none =>
      if hoje ≤ passaFim (recepcao.addDays 30) then .aguardaSociedade else .podeRequererDissolucao

/-- Received on 1 September 2026: a measure dated the 20th does not count on the 10th. -/
example : estado226 true ⟨2026, 9, 1⟩ (some (⟨2026, 9, 20⟩, .amortizacao)) ⟨2026, 9, 10⟩ =
    .aguardaSociedade := by decide +kernel

/-- Obstacles to payment of the price after a measure under CSC 226. -/
inductive Obstaculo226
  /-- CSC 236 n.º 1 does not let the company pay; the successor may choose to wait. -/
  | sociedadeNaoPodePagar (optaPelaEspera : Bool)
  /-- The buyer did not pay in time; the company may take his place (CSC 236 n.º 1). -/
  | adquirenteNaoPagou (sociedadeSubstituiuSe : Bool)

/-- Source: DL 262/1986 [anexo] art. 226 n.º 3 (vigor 2006-06-30). By reference to CSC 240 n.ºs 6 and 7, the successor may also ask for administrative dissolution if
the price cannot be paid and he does not wait, or if the buyer does not pay in time. -/
def dissolucaoPorFaltaDePagamento226 : Obstaculo226 → Bool
  | .sociedadeNaoPodePagar espera => !espera
  | .adquirenteNaoPagou substituiu => !substituiu

/-- Source: DL 262/1986 [anexo] art. 226 n.º 3 (vigor 2006-06-30). By reference to CSC 225 n.º 4, a purchase has no effect until the price is paid. -/
def efeitoDaMedida226 (m : Medida225) (pago : Bool) : Situacao225 :=
  efeitoDaMedida225 m (if pago then .pago else .aindaEmPrazo)

/-- The same inaction of the company has opposite results: under CSC 225 the successor gets the quota; under CSC 226 he can have the company
dissolved. -/
theorem inercia_da_sociedade (k r hoje : Date) (p : Pagamento225)
    (h1 : ¬ hoje ≤ passaFim (k.addDays 90)) (h2 : ¬ hoje ≤ passaFim (r.addDays 30)) :
    situacao225 true (some k) none p hoje = .transmitidaAosSucessores ∧
    estado226 true r none hoje = .podeRequererDissolucao := by
  simp [situacao225, estado226, h1, h2]

/-! ## CSC 229 — clauses on the transfer of quotas -/

/-- Source: DL 262/1986 [anexo] art. 229 n.º 1 (vigor 1900-01-01). A clause that forbids transfers is valid, but gives the member a right to withdraw once ten years
have passed since he joined. -/
def exoneracao229 (cessaoProibida : Bool) (ingresso hoje : Date) : Bool :=
  cessaoProibida && decide (addMonths ingresso 120 < hoje)

/-- Joined on 1 March 2016: 1 March 2026 is still the last day of the ten years. -/
example : exoneracao229 true ⟨2016, 3, 1⟩ ⟨2026, 3, 1⟩ = false ∧
    exoneracao229 true ⟨2016, 3, 1⟩ ⟨2026, 3, 2⟩ = true := by decide

/-- What the contract says about the consent of the company for the transfer at hand. -/
inductive Clausula229 | silencio | dispensa | exige
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 229 n.ºs 2, 3 (vigor 1900-01-01). Whether the transfer needs the consent of the company. By default (CSC 228 n.º 2) it does,
except between spouses, ascendants and descendants, or members; the contract may waive it, in general or for some cases, or
require it for those excepted transfers. -/
def precisaConsentimento229 (c : Clausula229) (a : Adquirente) : Bool :=
  match c with
  | .silencio => decide (a = .terceiro)
  | .dispensa => false
  | .exige => true

/-- Source: DL 262/1986 [anexo] art. 229 n.º 4 (vigor 1900-01-01). An amendment that forbids or hinders transfers is effective only with the consent of all the
members affected (one entry for each). -/
def alteracaoEficaz229 (proibeOuDificulta : Bool) (consentimentoDosAfectados : List Bool) : Bool :=
  !proibeOuDificulta || consentimentoDosAfectados.all id

/-- Source: DL 262/1986 [anexo] art. 229 n.º 5 (vigor 1900-01-01). Requirements a contract may try to impose. -/
inductive Requisito229
  /-- The effects of the transfer depend on something other than the consent of the company. -/
  | diferenteDoConsentimento
  /-- a): the individual will of members or of a stranger; `credorComClausula`: he is a creditor and the aim is to fulfil a
  contract clause that assures him that certain members stay. -/
  | vontadeIndividual (credorComClausula : Bool)
  /-- b): payments by seller or buyer for the benefit of the company or of members. -/
  | prestacoesEmProveito
  /-- c): the buyer takes on obligations that are not set for members in general. -/
  | obrigacoesNaoGerais
  /-- Any other specific requirement for the consent. -/
  | outroRequisitoEspecifico

/-- Source: DL 262/1986 [anexo] art. 229 n.º 5 (vigor 1900-01-01). Whether the requirement is allowed. -/
def requisitoValido229 : Requisito229 → Bool
  | .diferenteDoConsentimento | .prestacoesEmProveito | .obrigacoesNaoGerais => false
  | .vontadeIndividual credor => credor
  | .outroRequisitoEspecifico => true

/-- Source: DL 262/1986 [anexo] art. 229 n.º 6 (vigor 1900-01-01). A penalty set by the contract applies to a transfer made without the prior consent of the company,
when that consent is needed. -/
def penalidade229 (previstaNoContrato : Bool) (c : Clausula229) (a : Adquirente) (consentimentoPrevio : Bool) : Bool :=
  previstaNoContrato && precisaConsentimento229 c a && !consentimentoPrevio

end Law.Acts.DL_262_1986.P004
