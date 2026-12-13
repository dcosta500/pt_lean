import Law.Common

/-!
# Lei n.º 17/2012 (postal services), batch 002

Unqualified article numbers are those of the act (ctx `decreto`).

## Formalized
* art. 51 (competence for the contraordenação process; split of the coimas), art. 52 (sanção pecuniária compulsória:
  eligible grounds, daily amounts, caps, forum of appeal), art. 54 (dispute resolution: time to request, time to
  decide), art. 55 (refusal of the request and the cumulative conditions to reopen it), art. 59 (existing licences, 60
  days to inform ANACOM).

## Modelling choices and readings
* Money is in `Cents`. Shares of art. 51 are whole percentages; the amount of a share is `amount * percent`, in units of
  1/100 cent, as in `Law.scaled`, because the statute does not say how to round.
* Art. 51 n.º 4 c) and n.º 5: the third share exists "quando este esteja constituído". Without the fund the amount is
  split 50/50 between State and ANACOM.
* Art. 51 n.º 6: the exception applies to the contraordenação of art. 49 n.º 1 p) when it results from breach of art. 7
  n.º 1 d); both facts are inputs. The CNDP then has the competence for instauração, instrução and application, and the
  shares are those of n.º 4 and 5.
* Art. 52 n.º 1: the grounds are the letters of art. 49 n.º 1 listed, represented as strings ("b", ..., "aa", ...). The
  conditions "quando tal se justifique" and "razoabilidade e proporcionalidade" are Bool inputs. "incumprimento de
  decisões" is a Bool input too.
* Art. 52 n.º 4: "variáveis ... no sentido crescente" is read as non-decreasing from day to day. The daily amounts of a
  schedule are a list, one entry per day of delay.
* Art. 54 n.º 2 and art. 55 n.º 3 b): "meses" are calendar months, the same day of the later month (the last day of
  that month when it does not exist). "no prazo máximo de 12 meses" is `≤` that date; "mais de quatro meses e menos de
  seis" is strict at both ends. Days are counted with `Date.toDays`; the decision of n.º 5 is due within 40 days.
* Art. 54 n.º 3: "salvo em circunstâncias excecionais" lifts the four months; n.º 5 (manifest urgency tied to the
  universal service) takes precedence ("sem prejuízo") and has no such exception.
* Art. 59 n.º 3: the 60 days run from the entry into force of the act, an input date.

## What the theorems show
* Art. 52 n.º 3 and 4: the daily maximum times the maximum period (30 days) is 3 000 000 €, above the global cap of
  2 000 000 €, so the cap binds: at most 20 days at the daily maximum fit (`vinte_dias_no_maximo_cabem`,
  `vinte_e_um_dias_no_maximo_nao_cabem`).
* Art. 51: both splits add to 100 % (`partilha_soma_cem`).

## Findings
None.
-/

namespace Law.Acts.Lei_17_2012.P002

open Law

/-! ## Art. 51 -/

/-- Who has the competence for each step of the contraordenação process. -/
inductive Entity where
  | conselhoAdministracaoANACOM
  | servicosANACOM
  | cnpd
  deriving DecidableEq, Repr

/-- Who receives a share of the coimas. -/
inductive Beneficiary where
  | estado
  | anacom
  | fundoCompensacao
  deriving DecidableEq, Repr

/-- Whether the contraordenação falls under the n.º 6 exception: art. 49 n.º 1 p) resulting from breach of art. 7
n.º 1 d). -/
def cnpdCase (alinea49 : String) (breachOfArt7_1d : Bool) : Bool :=
  alinea49 == "p" && breachOfArt7_1d

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Entity competent to start the process (instauração)
and to run the investigation (instrução): ANACOM's board starts, its services investigate; in the n.º 6 case the CNDP
does both. -/
def instauracao (cnpd : Bool) : Entity :=
  if cnpd then Entity.cnpd else Entity.conselhoAdministracaoANACOM

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Entity that runs the instrução. -/
def instrucao (cnpd : Bool) : Entity :=
  if cnpd then Entity.cnpd else Entity.servicosANACOM

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Entity that applies coimas and accessory sanctions
and decides to close (arquivamento): ANACOM's board, or the CNDP in the n.º 6 case (coimas only). -/
def decisao (cnpd : Bool) : Entity :=
  if cnpd then Entity.cnpd else Entity.conselhoAdministracaoANACOM

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 3 (vigor 1900-01-01). The competences of n.º 1 and 2 (of ANACOM's board)
can be delegated, with the possibility of subdelegation. -/
def delegavel (_e : Entity) : Bool := true

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 4 and 5 (vigor 1900-01-01). Percentage of the coimas received by each
beneficiary: 50/30/20 when the fund exists, otherwise equal parts for State and ANACOM (and nothing for the fund). -/
def percentagem (fundoConstituido : Bool) : Beneficiary → Nat
  | .estado => if fundoConstituido then 50 else 50
  | .anacom => if fundoConstituido then 30 else 50
  | .fundoCompensacao => if fundoConstituido then 20 else 0

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 4 and 5 (vigor 1900-01-01). Share of an amount (cents, in units of 1/100
cent) for a beneficiary. -/
def parte (fundoConstituido : Bool) (montante : Cents) (b : Beneficiary) : Int :=
  montante * (percentagem fundoConstituido b : Nat)

/-- Source: Lei 17/2012 [decreto] art. 51 n.º 6 (vigor 1900-01-01). In the CNDP case the money is split as in n.º 4 and
5 ("nas proporções previstas nos n.os 4 e 5"); the money goes to State, to the CNDP ("esta entidade", taking the
share that n.º 4 gives ANACOM, modelled as `.anacom`) and to the fund. -/
def partilhaCnpd (fundoConstituido : Bool) (montante : Cents) (b : Beneficiary) : Int :=
  parte fundoConstituido montante b

theorem partilha_soma_cem (f : Bool) :
    percentagem f .estado + percentagem f .anacom + percentagem f .fundoCompensacao = 100 := by
  cases f <;> decide

/-- Without the fund State and ANACOM receive equal parts. -/
theorem sem_fundo_partes_iguais (m : Cents) :
    parte false m .estado = parte false m .anacom ∧ parte false m .fundoCompensacao = 0 := by
  simp [parte, percentagem]

/-! ## Art. 52 -/

/-- Letters of art. 49 n.º 1 for which a sanção pecuniária compulsória may be imposed. -/
def alineasSPC : List String :=
  ["b", "c", "d", "f", "g", "j", "k", "m", "o", "p", "q", "r", "s", "t", "u", "v", "x", "y", "z", "aa", "bb", "cc",
   "dd", "ff"]

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 1 (vigor 1900-01-01). ANACOM may impose a sanção pecuniária compulsória
when a decision of ANACOM imposing administrative sanctions or ordering conduct on a postal service provider is not
complied with and it is justified, "nomeadamente" in the listed alíneas of art. 49 n.º 1 (the list is illustrative, so
it is not a condition). -/
def spcAdmissivel (decisaoIncumprida justifica : Bool) : Bool :=
  decisaoIncumprida && justifica

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 1 (vigor 1900-01-01). The alíneas of art. 49 n.º 1 the article names. -/
def alineaNomeada (a : String) : Bool := alineasSPC.contains a

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 2 (vigor 1900-01-01). The sanction is a sum for each day of delay beyond
the period fixed for compliance: number of days charged. -/
def diasDeAtraso (prazoFim hoje : Nat) : Nat := hoje - prazoFim

/-- Minimum daily amount: 500 euros. -/
def minimoDiario : Cents := 50000
/-- Maximum daily amount: 100 000 euros. -/
def maximoDiario : Cents := 10000000
/-- Global maximum: 2 000 000 euros. -/
def maximoGlobal : Cents := 200000000
/-- Maximum period: 30 days. -/
def maximoDias : Nat := 30

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Each daily amount lies between 500 € and 100 000 €;
`razoavel` is the judgment of reasonableness and proportionality (turnover of the previous year, negative impact). -/
def diarioValido (razoavel : Bool) (v : Cents) : Prop :=
  razoavel = true ∧ minimoDiario ≤ v ∧ v ≤ maximoDiario

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 4 (vigor 1900-01-01). A schedule of daily amounts (one per day of delay)
is valid when amounts do not decrease from day to day, the total does not exceed 2 000 000 € and the period does not
exceed 30 days. -/
def calendarioValido (razoavel : Bool) (l : List Cents) : Prop :=
  (∀ v ∈ l, diarioValido razoavel v) ∧ l.Pairwise (· ≤ ·) ∧ l.sum ≤ maximoGlobal ∧ l.length ≤ maximoDias

instance (r : Bool) (v : Cents) : Decidable (diarioValido r v) := by
  unfold diarioValido; infer_instance

instance (r : Bool) (l : List Cents) : Decidable (calendarioValido r l) := by
  unfold calendarioValido; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 5 (vigor 1900-01-01). The amount goes to State, ANACOM and the fund as in
art. 51 n.º 4 and 5. -/
def parteSPC (fundoConstituido : Bool) (montante : Cents) (b : Beneficiary) : Int :=
  parte fundoConstituido montante b

/-- Forum of the appeal against ANACOM's acts under art. 52 (n.º 6). -/
inductive Tribunal where
  | concorrenciaRegulacaoSupervisao
  | administrativos
  deriving DecidableEq, Repr

/-- Source: Lei 17/2012 [decreto] art. 52 n.º 6 (vigor 1900-01-01). Appeal goes to the tribunal da concorrência,
regulação e supervisão when the act was done in a contraordenação process, otherwise to the administrative courts. -/
def tribunalRecurso (noProcessoContraordenacao : Bool) : Tribunal :=
  if noProcessoContraordenacao then .concorrenciaRegulacaoSupervisao else .administrativos

theorem vinte_dias_no_maximo_cabem :
    calendarioValido true (List.replicate 20 maximoDiario) := by decide

theorem vinte_e_um_dias_no_maximo_nao_cabem :
    ¬ calendarioValido true (List.replicate 21 maximoDiario) := by decide

/-- The 30-day period at the daily maximum would be above the global cap. -/
theorem trinta_dias_no_maximo_acima_do_teto : maximoDias * maximoDiario > maximoGlobal := by decide

/-! ## Dates in months (art. 54 and 55) -/

/-- Same day `n` calendar months later, clamped to the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + n
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 54 -/

/-- Source: Lei 17/2012 [decreto] art. 54 n.º 1 (vigor 1900-01-01). ANACOM resolves, at the parties' request and by
binding decision, disputes between postal service providers about obligations of the law or of ANACOM's regulations
and deliberations, without prejudice to courts or other extrajudicial means. -/
def competenteParaLitigio (entreOperadoresPostais pedidoDasPartes aboutObligations : Bool) : Bool :=
  entreOperadoresPostais && pedidoDasPartes && aboutObligations

/-- Source: Lei 17/2012 [decreto] art. 54 n.º 2 (vigor 1900-01-01). The request is made by either party within 12
months from the start of the dispute. -/
def pedidoEmTempo (inicioLitigio pedido : Date) : Bool :=
  decide (pedido ≤ addMonths inicioLitigio 12)

/-- Source: Lei 17/2012 [decreto] art. 54 n.º 3 and 5 (vigor 1900-01-01). Last day for ANACOM's decision, if it is not
extended: four months from the request, or 40 days in case of manifest urgency to ensure the universal service. -/
def prazoDecisao (pedido : Date) (urgenciaServicoUniversal : Bool) : Date :=
  if urgenciaServicoUniversal then Date.addDays pedido 40 else addMonths pedido 4

/-- Source: Lei 17/2012 [decreto] art. 54 n.º 3 and 5 (vigor 1900-01-01). The decision is in time when given by the
deadline; outside urgency, exceptional circumstances excuse a later decision. -/
def decisaoEmTempo (pedido decisao : Date) (urgencia circunstanciaExcecional : Bool) : Bool :=
  decide (decisao ≤ prazoDecisao pedido urgencia) || (!urgencia && circunstanciaExcecional)

/-- Source: Lei 17/2012 [decreto] art. 54 n.º 4 (vigor 1900-01-01). The decision must be reasoned, fix a deadline for
its execution, be notified to the parties and published, as long as commercial secrecy is safeguarded. -/
def decisaoRegular (fundamentada fixaPrazoExecucao notificada publicada sigiloSalvaguardado : Bool) : Bool :=
  fundamentada && fixaPrazoExecucao && notificada && (publicada && sigiloSalvaguardado)

/-! ## Art. 55 -/

/-- Source: Lei 17/2012 [decreto] art. 55 n.º 1 (vigor 1900-01-01). ANACOM may refuse a request only when a) no
obligation under the law, its diplomas, regulations or decisions is at stake, b) the 12 months of art. 54 n.º 2 have
passed, or c) it finds other means, including mediation, more appropriate in useful time (`outrosMeiosMaisAdequados`,
a judgment). -/
def podeRecusar (obrigacaoEmCausa : Bool) (inicioLitigio pedido : Date) (outrosMeiosMaisAdequados : Bool) : Bool :=
  !obrigacaoEmCausa || !pedidoEmTempo inicioLitigio pedido || outrosMeiosMaisAdequados

/-- Source: Lei 17/2012 [decreto] art. 55 n.º 2 (vigor 1900-01-01). The refusal is notified to the parties as soon as
possible and, for refusal under c), it also says which means is more appropriate. -/
def notificacaoRecusaCompleta (notificadaPartes : Bool) (motivoC indicaMeio : Bool) : Bool :=
  notificadaPartes && (!motivoC || indicaMeio)

/-- Source: Lei 17/2012 [decreto] art. 55 n.º 3 (vigor 1900-01-01). After a refusal under n.º 1 c), ANACOM may, at the
request of either party, start the process of art. 54 if all of a) to e) hold: the non-judicial mechanism was started,
more than four and less than six months passed since notification of the refusal, the dispute is unresolved, no court
action was brought, and both parties agree to end the non-judicial mechanism. -/
def podeReabrir (recusouPorC : Bool) (notificacaoRecusa hoje : Date)
    (mecanismoIniciado litigioResolvido acaoEmTribunal ambosAcordamExtincao : Bool) : Bool :=
  recusouPorC && mecanismoIniciado &&
  (decide (addMonths notificacaoRecusa 4 < hoje) && decide (hoje < addMonths notificacaoRecusa 6)) &&
  !litigioResolvido && !acaoEmTribunal && ambosAcordamExtincao

/-- The window of n.º 3 b) is not empty: a day between 4 and 6 months after notification satisfies all conditions. -/
theorem janela_reabertura_nao_vazia :
    podeReabrir true ⟨2020, 1, 10⟩ ⟨2020, 6, 1⟩ true false false true = true := by decide

theorem sem_acordo_nao_reabre (n h : Date) (a b c : Bool) :
    podeReabrir true n h a b c false = false := by
  simp [podeReabrir]

/-! ## Art. 59 -/

/-- Source: Lei 17/2012 [decreto] art. 59 n.º 1 (vigor 1900-01-01). ANACOM adapts the licences and authorisations issued
under DL 150/2001 (amended by DL 116/2003), and the corresponding fee is waived: the fee charged is zero. -/
def taxaAdaptacao (_taxaNormal : Cents) : Cents := 0

/-- Source: Lei 17/2012 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Licences and authorisations issued under DL
150/2001 remain in force until the regularisation of n.º 1. -/
def tituloAntigoEmVigor (regularizado : Bool) : Bool := !regularizado

/-- Source: Lei 17/2012 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Providers active on the date of entry into force
must inform ANACOM of the postal services they provide within 60 days of that date. -/
def informacaoEmTempo (entradaEmVigor informou : Date) : Bool :=
  decide (informou.toDays ≤ entradaEmVigor.toDays + 60)

end Law.Acts.Lei_17_2012.P002
