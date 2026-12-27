import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares
import Law.Penal.Frames
import Law.Penal.ExecucaoPenas

/-!
# Código Penal (DL 48/1995): penalties of legal persons, security measures, loss of assets, complaint, limitation

## Articles formalized
* 90-A, 90-C, 90-D, 90-E: which penalties a legal person may receive; the three substitutes for a fine.
* 90-H, 90-I, 90-J, 90-L, 90-M: duration and conditions of the accessory penalties; publication.
* 91, 93, 94, 96, 99, 106: internment: minimum stay, yearly review, trial release, re-examination before
  execution, internment combined with prison, mental illness arising after the crime.
* 100, 101, 103: ban on activities, withdrawal of driving and pilot titles, early end of the measures.
* 112-A, 112-B, 112-D: limitation and survival of the loss of assets.
* 116, 120, 124: withdrawal of the complaint; suspension of limitation; limitation of security measures.

## Modelling choices and readings
* Periods fixed by a court are in months. Periods that run from a date use `Law.Prazos.addMonths`
  (corresponding day, or last day of the month).
* Only last days of periods for an act pass to the next working day (Código Civil art. 279 e),
  `Law.Prazos.calendario`). The date fixed to give the bond (90-D n.º 4), the next report to the
  court (90-E n.º 4) and the 20 days of the court office (art. 69.º n.º 4) are read as acts in
  court, where the judicial holidays count as Sundays. The 10 days to hand in the title are not:
  any police station may receive it. Other readings: the judicial holidays do not count for the
  first three; or these periods follow criminal procedure (CPP art. 104.º n.º 1, CPC art. 138.º),
  suspended in the judicial holidays and with a Saturday moving the end too. Not encoded.
* Durations, minimum periods, periods of good conduct or probation, the year of art. 96.º and
  limitation do not pass. The calendar has the national holidays, not the municipal ones.
* Prison arithmetic (arts. 99, 106) is in days with 30-day months and 360-day years, as in
  `Law.Penal.Frames`; `Law.Penal.ExecucaoPenas` counts half-days, so its predicates take doubled values.
* Judgments of the court ("fundado receio", "adequado e suficiente", "compatível com a defesa da ordem
  jurídica") are `Bool` inputs. Where the law says "pode", the definition says when the court may.
* "crime punido com pena de multa superior a 600 dias" (90-J n.º 2, 90-L n.º 2): the fine of the legal
  frame or the fine imposed (`Medida600`).
* "novo crime pelo qual venha a ser condenada no decurso do prazo" (90-D n.º 2): the period may cover the
  crime or the conviction (`Leitura90D`).
* 90-E n.º 2: a ground of its own, or subject to the 600 days of n.º 1 (`Leitura90E`).
* 99 n.ºs 3 and 4, "até ao máximo de 1 ano": work replaces at most one year of the missing time
  (`trabalhoEmFalta`). The stricter reading, under which work is excluded when more than a year is
  missing, is `trabalhoSoSeCouber`; they differ exactly when more than a year is missing.
* 94 n.º 2: the time left to the maximum prevails over the two-year minimum ("todavia").
* 100 n.º 2: "prorrogado por outro período até 3 anos" is read as one extension only (`prorrogacaoAdmissivel`).
* 120: the cap is applied to one continuous suspension for each cause; overlaps are not added up here.

## Findings
* `vigilancia_n2_sem_limite`: art. 90-E n.º 1 allows supervision instead of a fine only up to 600 days;
  n.º 2 allows the same substitute, for the same period, without any limit. Depends on reading n.º 2 as
  a ground of its own; under the other reading its limit must be supplied from n.º 1.
* `perda_cai_nos_crimes_mais_graves`: art. 112-B keeps the loss of assets alive after limitation only if
  the limitation period is under 15 years, so it is lost for the gravest crimes (and the corruption
  list of art. 118 n.º 1 a)) and kept for the lesser ones. Limited to proceedings that end by limitation
  after the accusation (or the committal decision): CPP art. 398-L ties the conversion into autonomous
  loss proceedings to the grounds of art. 112-B, whereas CPP art. 398-K lets the Ministério Público
  start them for cases that end in inquiry or instruction, whatever the length of the period (unless
  limitation had run before the inquiry was opened). Depends on art. 112-B being the only basis for
  loss at that stage.
* `cassacao_piloto_prescreve_no_dobro`, `sem_titulo_prescreve_no_dobro`: art. 124 n.º 2 (5 years) speaks
  only of "cassação da licença de condução". Withdrawal of a pilot's title and the ban imposed on someone
  without a title (both art. 101) fall in the 10 years of n.º 1. Depends on the literal reading.

## Observations (not claimed as errors)
* `publicacao_obrigatoria_na_admoestacao`: publication is compulsory with the mildest penalty
  (admonition) and optional with dissolution.
* `definitivo_com_admoestacao`: if the 600 days are those of the legal frame, a permanent closure may
  accompany an admonition; `definitivo_concreto_exclui_substituicao`: if they are those imposed, it
  excludes every substitute except that of 90-E n.º 2.
* `cinco_sextos_sem_efeito`: the reference of art. 99 n.º 5 to art. 61 n.º 4 adds no case to art. 99 n.º 4.
* `sem_minimo_de_seis_meses`: release at half under art. 99 n.º 2 lacks the six months of art. 61 n.º 2.
* `prova_abaixo_do_minimo`: trial release lasts under two years exactly when less than that is left.

## Left out
* 90-M n.º 3 (content of the extract), 93 n.º 1 beyond the fact that review is possible at any time,
  94 n.º 3 and 106 n.º 2 (rules of conduct and supervision of art. 98), 101 n.ºs 3 and 4 as to art. 69
  n.ºs 5 to 7 (foreign titles), 112-A n.º 2 (revoked).
-/

namespace Law.Acts.DL_48_1995.P002
open Law Law.Date Law.Prazos

/-- `n` years after `t`, to the corresponding day. -/
def anos (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- A period in months lies between two bounds, both included. -/
def entre (lo hi m : Nat) : Bool := decide (lo ≤ m) && decide (m ≤ hi)

/-! ## Penalties of legal persons -/

inductive Principal | multa | dissolucao
  deriving DecidableEq, Repr

inductive Acessoria
  | injuncaoJudiciaria | interdicaoAtividade | proibicaoContratos | privacaoSubsidios
  | encerramento | publicidade
  deriving DecidableEq, Repr

inductive Substituicao | admoestacao | caucao | vigilancia
  deriving DecidableEq, Repr

/-- Where the crime of the legal person is provided for. -/
inductive Origem | catalogoArt11 | legislacaoEspecial
  deriving DecidableEq, Repr

structure Sentenca where
  origem : Origem
  principal : Principal
  /-- replaces the main penalty, if any -/
  substituicao : Option Substituicao
  acessorias : List Acessoria

/-- Source: DL 48/1995 [corpo] art. 90-A n.ºs 1 a 3 (vigor 2022-03-21). Kinds of penalty: fine or dissolution for
the crimes of art. 11.º n.º 2 (for other crimes the special law says: `previstaNaLeiEspecial`); the six
accessory penalties for both groups; a substitute only "em alternativa à pena de multa". -/
def penasAdmissiveis (previstaNaLeiEspecial : Principal → Bool) (s : Sentenca) : Bool :=
  (match s.origem with
    | .catalogoArt11 => true
    | .legislacaoEspecial => previstaNaLeiEspecial s.principal) &&
  (s.substituicao.isNone || s.principal == .multa)

/-- What the court weighs for special mitigation. -/
structure Atenuantes where
  /-- compliance programme adopted and implemented before the crime, adequate to prevent it -/
  programaAntesDoCrime : Bool
  /-- other circumstances of art. 72.º are present -/
  outras : Bool

/-- Source: DL 48/1995 [corpo] art. 90-A n.º 4 (vigor 2022-03-21). Special mitigation is compulsory in the cases the
law names and whenever the circumstances, the earlier programme among them, markedly reduce
unlawfulness, guilt or need of punishment (`diminuiAcentuadamente`, art. 72.º n.º 1). -/
def atenuaEspecialmente (casoExpresso : Bool) (diminuiAcentuadamente : Atenuantes → Bool)
    (c : Atenuantes) : Bool :=
  casoExpresso || diminuiAcentuadamente c

/-- Source: DL 48/1995 [corpo] art. 90-A n.º 4 (vigor 2022-03-21). "nos termos do artigo 73.º": a fine frame up to `hi` days
becomes one from the legal minimum up to two thirds of `hi` (art. 73.º n.º 1 c)). -/
def multaAtenuadaAdmissivel (minimoLegal hi dias : Nat) : Bool :=
  decide (minimoLegal ≤ dias) && decide (3 * dias ≤ 2 * hi)

/-- Source: DL 48/1995 [corpo] art. 90-A n.º 5 (vigor 2022-03-21). An accessory penalty is compulsory, with the main or
the substitute penalty, when adequate and necessary; the court judges both knowing whether an
adequate compliance programme is still missing. -/
def deveAplicarAcessoria (adequada necessaria : Bool → Bool) (faltaPrograma : Bool) : Bool :=
  adequada faltaPrograma && necessaria faltaPrograma

/-- Source: DL 48/1995 [corpo] art. 90-A n.º 6 (vigor 2022-03-21). Replacement of the fine is compulsory when an available
substitute serves the purposes of punishment adequately and sufficiently, judged knowing whether a
compliance programme was adopted or implemented. -/
def deveSubstituirMulta (disponivel : Bool) (adequadaESuficiente : Bool → Bool)
    (programa : Bool) : Bool :=
  disponivel && adequadaESuficiente programa

/-- Facts for the admonition (art. 60.º n.ºs 2 and 3 apply to legal persons through art. 90-C n.º 1). -/
structure Caso90C where
  /-- fine that should be imposed, in days -/
  dias : Nat
  danoReparado : Bool
  finalidadesRealizadas : Bool
  facto : Date
  /-- dates of earlier convictions in any penalty, admonition included -/
  condenacoes : List Date
  /-- the court departs from the "em regra" of art. 60.º n.º 3 -/
  afastaRegra : Bool

/-- A conviction within the three years before the fact. -/
def condenadoNosTresAnos (facto : Date) (cs : List Date) : Bool :=
  cs.any fun c => decide (c ≤ facto) && decide (facto ≤ anos c 3)

/-- Source: DL 48/1995 [corpo] art. 90-C n.º 1 (vigor 2007-09-15). The court may stop at an admonition: fine of at most
240 days, damage repaired, purposes of punishment served and, as a rule, no conviction in the three
years before the fact. -/
def admoestacaoAdmissivel (c : Caso90C) : Bool :=
  decide (c.dias ≤ 240) && c.danoReparado && c.finalidadesRealizadas &&
    (!condenadoNosTresAnos c.facto c.condenacoes || c.afastaRegra)

inductive Destinatario | representanteLegal | outraPessoaEmLideranca
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-C n.º 2 (vigor 2007-09-15). The oral censure is addressed in the hearing to the legal
representative or, failing one, to another person in a leading position. -/
def destinatarioDaCensura (haRepresentante : Bool) : Destinatario :=
  if haRepresentante then .representanteLegal else .outraPessoaEmLideranca

/-- Source: DL 48/1995 [corpo] art. 90-D n.º 1 (vigor 2007-09-15). The court may replace a fine of at most 600 days by a good
conduct bond of 1 000 € to 1 000 000 €, for one to five years. -/
def caucaoAdmissivel (diasMulta : Nat) (valor : Cents) (meses : Nat) : Bool :=
  decide (diasMulta ≤ 600) && decide (100000 ≤ valor) && decide (valor ≤ 100000000) && entre 12 60 meses

/-- What has to fall within the period of the bond. -/
inductive Leitura90D | crimeNoPrazo | condenacaoNoPrazo
  deriving DecidableEq, Repr

structure NovoCrime where
  pratica : Date
  /-- date of the conviction, if there was one -/
  condenacao : Option Date

/-- Source: DL 48/1995 [corpo] art. 90-D n.º 2 (vigor 2007-09-15). The bond is lost to the State on a new crime committed
after it started and leading to a conviction, under each reading of "no decurso do prazo"; otherwise
it is returned. -/
def caucaoPerdida (l : Leitura90D) (inicio : Date) (meses : Nat) (c : NovoCrime) : Bool :=
  match c.condenacao with
  | none => false
  | some k => decide (inicio ≤ c.pratica) && decide (c.pratica ≤ addMonths inicio meses) &&
      (l == .crimeNoPrazo || decide (k ≤ addMonths inicio meses))

inductive FormaCaucao | deposito | penhor | hipoteca | fiancaBancaria | fianca
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-D n.ºs 3 e 4 (vigor 2007-09-15). The bond is given in one of
the five forms by the date fixed; otherwise, once that date has passed, it is revoked and the fine
of the judgment must be paid. The date passes from a Sunday, a holiday or the judicial holidays. -/
def revogadaPorFaltaDeCaucao (prazo hoje : Date) (prestada : Option (FormaCaucao × Date)) : Bool :=
  emFalta (passaFimEmJuizo prazo) hoje (prestada.map Prod.snd)

/-- A date fixed for 25 December 2026 ends on Monday, 4 January 2027: only from the 5th is the bond
missing, and one given on that day comes too late. -/
example : [4, 5].map (fun d => revogadaPorFaltaDeCaucao ⟨2026, 12, 25⟩ ⟨2027, 1, d⟩ none) =
      [false, true] ∧
    [4, 5].map (fun d => revogadaPorFaltaDeCaucao ⟨2026, 12, 25⟩ ⟨2027, 1, 5⟩
      (some (.deposito, ⟨2027, 1, d⟩))) = [false, true] := by
  decide +kernel

/-- The two readings of "no decurso do prazo" differ exactly for a crime committed within the period
and followed by a conviction after it: only the first reading forfeits the bond. -/
theorem leituras_da_perda_da_caucao (inicio : Date) (meses : Nat) (c : NovoCrime) :
    caucaoPerdida .crimeNoPrazo inicio meses c ≠ caucaoPerdida .condenacaoNoPrazo inicio meses c ↔
      ∃ k, c.condenacao = some k ∧ inicio ≤ c.pratica ∧ c.pratica ≤ addMonths inicio meses ∧
        ¬ k ≤ addMonths inicio meses := by
  rcases c with ⟨p, _ | k⟩
  · simp [caucaoPerdida]
  · simp [caucaoPerdida]

/-- Ground for judicial supervision: n.º 1 (control of the activity and of actual compliance with a
programme) or n.º 2 (control of the adoption or implementation of a programme). -/
inductive Fundamento90E | n1 | n2
  deriving DecidableEq, Repr

/-- Whether n.º 2 stands alone or takes the 600-day limit from n.º 1. -/
inductive Leitura90E | autonomo | comLimiteDoN1
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-E n.ºs 1 e 2 (vigor 2022-03-21). The court may stop at supervision by a judicial
representative for one to five years; n.º 1 requires a fine of at most 600 days, n.º 2 states no limit. -/
def vigilanciaAdmissivel (l : Leitura90E) (f : Fundamento90E) (diasMulta meses : Nat) : Bool :=
  entre 12 60 meses &&
    (match f, l with
      | .n2, .autonomo => true
      | _, _ => decide (diasMulta ≤ 600))

/-- Source: DL 48/1995 [corpo] art. 90-E n.º 3 (vigor 2022-03-21). The judicial representative supervises but has no
management powers. -/
def representantePodeGerir : Bool := false

/-- Source: DL 48/1995 [corpo] art. 90-E n.º 4 (vigor 2022-03-21). Latest date of the next report to
the court: six months after the last one (or after the start), passed from a Sunday, a holiday or
the judicial holidays. An earlier report is always possible. -/
def proximoRelatorio (ultimo : Date) : Date := passaFimEmJuizo (addMonths ultimo 6)

/-- Six months from 1 June end on 1 December, a holiday; from 5 February, in August. -/
example : proximoRelatorio ⟨2026, 6, 1⟩ = ⟨2026, 12, 2⟩ ∧
    proximoRelatorio ⟨2026, 2, 5⟩ = ⟨2026, 9, 1⟩ := by
  decide +kernel

/-- Source: DL 48/1995 [corpo] art. 90-E n.º 5 (vigor 2022-03-21). Supervision is revoked, and the fine becomes due, on a) a
later crime with conviction that also shows the purposes of supervision could not be reached, or
b) failure to adopt or implement the compliance programme. -/
def vigilanciaRevogada (crimePosteriorComCondenacao finalidadesFrustradas naoAdotouPrograma : Bool) : Bool :=
  (crimePosteriorComCondenacao && finalidadesFrustradas) || naoAdotouPrograma

/-- FINDING. Read as a ground of its own, n.º 2 of art. 90-E lets supervision replace a fine of any
size, while n.º 1 refuses the same substitute for the same period above 600 days. -/
theorem vigilancia_n2_sem_limite (dias meses : Nat) (hd : 600 < dias) (hm : entre 12 60 meses = true) :
    vigilanciaAdmissivel .autonomo .n2 dias meses = true ∧
    vigilanciaAdmissivel .autonomo .n1 dias meses = false := by
  simp [vigilanciaAdmissivel, hm]; omega

/-! ### Accessory penalties -/

/-- Source: DL 48/1995 [corpo] art. 90-H (vigor 2007-09-15). Ban on certain contracts, or on contracts with certain
entities: one to five years. -/
def proibicaoContratosAdmissivel (meses : Nat) : Bool := entre 12 60 meses

/-- Source: DL 48/1995 [corpo] art. 90-I (vigor 2007-09-15). Loss of the right to subsidies, grants or incentives given by the
State and other public legal persons: one to five years. Other grantors are not covered. -/
def privacaoSubsidiosAdmissivel (outorganteEPublico : Bool) (meses : Nat) : Bool :=
  outorganteEPublico && entre 12 60 meses

/-- Which fine is compared with 600 days: that of the legal frame, or the one imposed. -/
inductive Medida600 | abstrata | concreta
  deriving DecidableEq, Repr

structure MultaDoCrime where
  /-- maximum of the frame applicable to the legal person, in days -/
  maximo : Nat
  /-- fine fixed (before any replacement), in days -/
  aplicada : Nat

def MultaDoCrime.superior600 (m : MultaDoCrime) : Medida600 → Bool
  | .abstrata => decide (600 < m.maximo)
  | .concreta => decide (600 < m.aplicada)

inductive Duracao | temporaria (meses : Nat) | definitiva
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-J n.ºs 1 e 2 (vigor 2007-09-15). Ban on certain activities: three months to five years if
the crime was committed in their exercise; permanent if the crime is punished with a fine over 600 days. -/
def interdicaoAdmissivel (l : Medida600) (m : MultaDoCrime) (cometidoNaAtividade : Bool) : Duracao → Bool
  | .temporaria meses => cometidoNaAtividade && entre 3 60 meses
  | .definitiva => m.superior600 l

/-- Source: DL 48/1995 [corpo] art. 90-J n.º 3 (vigor 2007-09-15). Rehabilitation from a permanent ban: five years of conduct,
after the main penalty is served, that make new crimes unlikely. -/
def podeReabilitar (d : Duracao) (penaPrincipalCumprida hoje : Date) (condutaFavoravel : Bool) : Bool :=
  d == .definitiva && decide (anos penaPrincipalCumprida 5 ≤ hoje) && condutaFavoravel

/-- Source: DL 48/1995 [corpo] art. 90-L n.ºs 1 e 2 (vigor 2007-09-15). Closure of the establishment: three months to five years if
the offence was committed within its activity; permanent if the crime is punished with a fine over 600 days. -/
def encerramentoAdmissivel (l : Medida600) (m : MultaDoCrime) (noAmbitoDaAtividade : Bool) : Duracao → Bool
  | .temporaria meses => noAmbitoDaAtividade && entre 3 60 meses
  | .definitiva => m.superior600 l

/-- Source: DL 48/1995 [corpo] art. 90-L n.º 3 (vigor 2007-09-15). Rehabilitation and reopening after a permanent closure, on the
same terms as art. 90-J n.º 3. -/
def podeReabrir (d : Duracao) (penaPrincipalCumprida hoje : Date) (condutaFavoravel : Bool) : Bool :=
  podeReabilitar d penaPrincipalCumprida hoje condutaFavoravel

/-- Source: DL 48/1995 [corpo] art. 90-L n.º 4 (vigor 2007-09-15). A transfer of the establishment, or of rights over it, made
after the proceedings began or after the crime bars the closure only if the acquirer is in good faith. (An earlier
transfer is outside this rule: `none`.) -/
def transmissaoObsta (depoisDoProcessoOuDoCrime adquirenteDeBoaFe : Bool) : Option Bool :=
  if depoisDoProcessoOuDoCrime then some adquirenteDeBoaFe else none

inductive MedidaLaboral | despedimentoComJustaCausa | suspensaoDaRetribuicao | reducaoDaRetribuicao
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-L n.º 5 (vigor 2007-09-15). The closure is no ground for dismissal with cause, nor for
suspending or reducing pay. -/
def encerramentoFundamenta : MedidaLaboral → Bool
  | .despedimentoComJustaCausa => false
  | .suspensaoDaRetribuicao => false
  | .reducaoDaRetribuicao => false

inductive Pena
  | principal (p : Principal) | acessoria (a : Acessoria) | substituicao (s : Substituicao)
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 90-M n.º 1 (vigor 2007-09-15). Publication is compulsory with the penalties of arts. 90-C
(admonition), 90-J (ban on activities) and 90-L (closure); in all other cases it is optional. -/
def publicacaoObrigatoria (ps : List Pena) : Bool :=
  ps.any fun p => p == .substituicao .admoestacao || p == .acessoria .interdicaoAtividade ||
    p == .acessoria .encerramento

/-- Source: DL 48/1995 [corpo] art. 90-M n.º 2 (vigor 2007-09-15). The penalty of publication is carried out at the expense of the
convicted person, both in a medium chosen by the court and by a notice posted for at least 30 days at the
establishment or place of activity, clearly visible. -/
def publicidadeEfetivada (aExpensasDaCondenada emMeioDeComunicacao editalBemVisivelNoLocal : Bool)
    (diasDeEdital : Nat) : Bool :=
  aExpensasDaCondenada && emMeioDeComunicacao && editalBemVisivelNoLocal && decide (30 ≤ diasDeEdital)

/-- The mildest penalty carries compulsory publication; dissolution and the other substitutes do not. -/
theorem publicacao_obrigatoria_na_admoestacao :
    publicacaoObrigatoria [.principal .multa, .substituicao .admoestacao] = true ∧
    publicacaoObrigatoria [.principal .dissolucao] = false ∧
    publicacaoObrigatoria [.principal .multa, .substituicao .caucao] = false ∧
    publicacaoObrigatoria [.principal .multa, .substituicao .vigilancia] = false := by decide

/-- If the 600 days are those of the legal frame, a permanent closure is open together with an
admonition: for example a frame up to 960 days (8 years of prison) and a fine of 240. -/
theorem definitivo_com_admoestacao :
    encerramentoAdmissivel .abstrata ⟨960, 240⟩ true .definitiva = true ∧
    admoestacaoAdmissivel ⟨240, true, true, ⟨2026, 1, 1⟩, [], false⟩ = true := by decide

/-- If they are those of the fine imposed, a permanent ban or closure excludes the admonition, the bond
and supervision under n.º 1 of art. 90-E. -/
theorem definitivo_concreto_exclui_substituicao (m : MultaDoCrime) (b : Bool)
    (h : encerramentoAdmissivel .concreta m b .definitiva = true ∨
      interdicaoAdmissivel .concreta m b .definitiva = true) :
    (∀ c : Caso90C, c.dias = m.aplicada → admoestacaoAdmissivel c = false) ∧
    (∀ v k, caucaoAdmissivel m.aplicada v k = false) ∧
    (∀ l k, vigilanciaAdmissivel l .n1 m.aplicada k = false) := by
  have h' : 600 < m.aplicada := by
    simpa [encerramentoAdmissivel, interdicaoAdmissivel, MultaDoCrime.superior600] using h
  refine ⟨fun c hc => ?_, fun v k => ?_, fun l k => ?_⟩
  · have : ¬ c.dias ≤ 240 := by omega
    simp [admoestacaoAdmissivel, this]
  · have : ¬ m.aplicada ≤ 600 := by omega
    simp [caucaoAdmissivel, this]
  · have : ¬ m.aplicada ≤ 600 := by omega
    cases l <;> simp [vigilanciaAdmissivel, this]

/-- With a frame converted from prison (10 days of fine per month, art. 90-B n.º 2), the permanent ban
is open, on the first reading, exactly for crimes with more than five years of prison. -/
theorem definitivo_acima_de_cinco_anos (mesesPrisao aplicada : Nat) :
    interdicaoAdmissivel .abstrata ⟨10 * mesesPrisao, aplicada⟩ true .definitiva = true ↔
      60 < mesesPrisao := by
  simp [interdicaoAdmissivel, MultaDoCrime.superior600]; omega

/-! ## Internment -/

/-- Source: DL 48/1995 [corpo] art. 91 n.º 1 (vigor 1900-01-01). Internment is compulsory for an unlawful typical act by a person
not criminally responsible (art. 20.º) when the mental anomaly and the gravity of the act give good
reason to fear further acts of the same kind. -/
def internamentoDevido (factoIlicitoTipico inimputavel fundadoReceio : Bool) : Bool :=
  factoIlicitoTipico && inimputavel && fundadoReceio

inductive TipoDeCrime | contraPessoas | perigoComum | outro
  deriving DecidableEq, Repr

/-- The act and the internment ordered for it. -/
structure Internamento where
  inicio : Date
  crime : TipoDeCrime
  /-- maximum prison for the crime, in months -/
  prisaoMaxima : Nat

/-- Source: DL 48/1995 [corpo] art. 91 n.º 2 (vigor 1900-01-01). Crimes against persons or of common danger punishable with more
than five years of prison: the internment has a minimum of three years. -/
def temMinimoDeTresAnos (i : Internamento) : Bool :=
  (i.crime == .contraPessoas || i.crime == .perigoComum) && decide (60 < i.prisaoMaxima)

/-- Source: DL 48/1995 [corpo] art. 91 n.º 2 (vigor 1900-01-01). Whether the minimum stay allows release on day `d`: no minimum applies,
three years have passed, or release is compatible with legal order and social peace. -/
def minimoPermiteLibertacao (i : Internamento) (d : Date) (compativel : Bool) : Bool :=
  !temMinimoDeTresAnos i || decide (anos i.inicio 3 ≤ d) || compativel

/-- Source: DL 48/1995 [corpo] art. 93 n.ºs 1 e 2 (vigor 2023-08-20). The court must examine the case at any time if a ground for
ending the internment is raised and, without any request, one year after the start or after the last
decision that maintained it. -/
def apreciacaoObrigatoria (inicio : Date) (ultimaManutencao : Option Date) (hoje : Date)
    (causaInvocada : Bool) : Bool :=
  causaInvocada || decide (anos (ultimaManutencao.getD inicio) 1 ≤ hoje)

/-- Source: DL 48/1995 [corpo] art. 93 n.º 3 (vigor 2023-08-20). A review ends the internment if the dangerousness is over, but
always subject to the minimum stay of art. 91.º n.º 2. -/
def revisaoFazCessar (i : Internamento) (d : Date) (perigosidadeCessou compativel : Bool) : Bool :=
  perigosidadeCessou && minimoPermiteLibertacao i d compativel

/-- In the cases of art. 91.º n.º 2, a review before three years can end the internment only if release
is also compatible with legal order and social peace, even if the danger is over. -/
theorem revisao_antes_dos_tres_anos (i : Internamento) (d : Date) (c : Bool)
    (h : temMinimoDeTresAnos i = true) (hd : ¬ anos i.inicio 3 ≤ d) :
    revisaoFazCessar i d true c = c := by
  simp [revisaoFazCessar, minimoPermiteLibertacao, h, hd]

/-- Source: DL 48/1995 [corpo] art. 94 n.º 1 (vigor 1900-01-01). Trial release is compulsory when the review gives reason to expect that
the purpose of the measure can be reached in the open. -/
def liberdadeParaProvaDevida (resultaDaRevisao finalidadeEmMeioAberto : Bool) : Bool :=
  resultaDaRevisao && finalidadeEmMeioAberto

/-- Source: DL 48/1995 [corpo] art. 94 n.º 2 (vigor 1900-01-01). Admissible length of the trial release, in months: two to five years,
never beyond the time left to the maximum of the internment, which prevails over the minimum. -/
def periodoDeProvaAdmissivel (restante meses : Nat) : Bool :=
  entre (min 24 restante) (min 60 restante) meses

/-- There is always an admissible length, and it falls under two years exactly when less is left. -/
theorem prova_abaixo_do_minimo (restante : Nat) :
    periodoDeProvaAdmissivel restante (min 24 restante) = true ∧
    ((∃ m, periodoDeProvaAdmissivel restante m = true ∧ m < 24) ↔ restante < 24) := by
  constructor
  · simp [periodoDeProvaAdmissivel, entre]; omega
  · constructor
    · rintro ⟨m, h, hm⟩
      simp [periodoDeProvaAdmissivel, entre] at h; omega
    · intro h
      exact ⟨restante, by simp [periodoDeProvaAdmissivel, entre]; omega, h⟩

inductive Desfecho94 | aguarda | extinta | revogada
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 94 n.º 4 (vigor 1900-01-01). Outcome at date `hoje`: the measure is extinguished at the end of the
period if nothing leads to revocation; if a case or incident that may lead to it is then pending, only
when that ends without revocation (`fimDoIncidente`). -/
def desfechoDaProva (fimDaProva hoje : Date) (motivosDeRevogacao incidentePendenteNoFim : Bool)
    (fimDoIncidente : Option Date) : Desfecho94 :=
  if motivosDeRevogacao then .revogada
  else if hoje < fimDaProva then .aguarda
  else if incidentePendenteNoFim then
    match fimDoIncidente with
    | some f => if f ≤ hoje then .extinta else .aguarda
    | none => .aguarda
  else .extinta

inductive Reexame | confirma | suspende | revoga
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 96 (vigor 2023-08-20). Execution of the internment may start on `inicio` if less than a year has
passed since the decision that ordered it; otherwise only if its conditions were re-examined and the
measure confirmed (the court may also suspend or revoke it). -/
def podeIniciarExecucao (decisao inicio : Date) (reexame : Option Reexame) : Bool :=
  decide (inicio < anos decisao 1) || reexame == some .confirma

/-! ### Internment and prison (arts. 99, 106) -/

/-- State of a person with an internment and a prison sentence. Days; a month is 30, a year 360. -/
structure Caso99 where
  /-- prison sentence -/
  pena : Nat
  /-- part served, the internment included (it comes first and is deducted from the sentence) -/
  cumprido : Nat
  /-- the internment must end -/
  internamentoCessa : Bool
  /-- release compatible with legal order and social peace -/
  compativel : Bool
  /-- consent of the convicted person (art. 61.º n.º 1, through n.º 5) -/
  consente : Bool

/-- Source: DL 48/1995 [corpo] art. 99 n.º 1 (vigor 2021-12-24). Internment is executed before the prison and deducted from it: the
prison still to serve. -/
def prisaoRestante (pena internado : Nat) : Nat := pena - internado

/-- Source: DL 48/1995 [corpo] art. 99 n.ºs 2 e 5 (vigor 2021-12-24). Conditional release when the internment ends: half of the sentence
served, release compatible, and consent. -/
def lcMetade (c : Caso99) : Bool :=
  c.internamentoCessa && c.consente && decide (c.pena ≤ 2 * c.cumprido) && c.compativel

/-- Source: DL 48/1995 [corpo] art. 99 n.ºs 4 e 5 (vigor 2021-12-24). If not released earlier, the person is released at two thirds of the
sentence, with consent and no further assessment. -/
def lcDoisTercos (c : Caso99) : Bool :=
  c.internamentoCessa && c.consente && decide (2 * c.pena ≤ 3 * c.cumprido)

/-- Source: DL 48/1995 [corpo] art. 99 n.º 5 (vigor 2021-12-24). Art. 61.º n.º 4 applied: sentence above six years, five sixths served,
with consent, once the internment ends (as n.ºs 2 and 4 of this article require). -/
def lcCincoSextos (c : Caso99) : Bool :=
  c.internamentoCessa && c.consente && decide (2160 < c.pena) && decide (5 * c.pena ≤ 6 * c.cumprido)

/-- Days missing to half of the sentence, rounded up to a whole day. -/
def faltaParaMetade (pena cumprido : Nat) : Nat := (pena + 1) / 2 - cumprido

/-- Days missing to two thirds of the sentence, rounded up to a whole day. -/
def faltaParaDoisTercos (pena cumprido : Nat) : Nat := (2 * pena + 2) / 3 - cumprido

/-- Source: DL 48/1995 [corpo] art. 99 n.ºs 3 e 4 (vigor 2021-12-24). Prison days that community work may replace: the missing time, at
most one year. -/
def trabalhoEmFalta (falta : Nat) : Nat := min falta 360

/-- Source: DL 48/1995 [corpo] art. 99 n.ºs 3 e 4 (vigor 2021-12-24). Stricter reading: no replacement when more than a year is missing. -/
def trabalhoSoSeCouber (falta : Nat) : Nat := if falta ≤ 360 then falta else 0

/-- Source: DL 48/1995 [corpo] art. 99 n.º 3 (vigor 2021-12-24). The court may replace the time missing to half by work if the internment
ends before half, the convicted person asks, and it is compatible with legal order and social peace. Once the
work is done, conditional release follows. -/
def trabalhoAteMetadeAdmissivel (c : Caso99) (requerimento : Bool) : Bool :=
  c.internamentoCessa && requerimento && c.compativel && decide (2 * c.cumprido < c.pena)

/-- Source: DL 48/1995 [corpo] art. 99 n.º 4 (vigor 2021-12-24). The time missing to two thirds may be replaced by work, on request, for
someone not released under the earlier paragraphs. -/
def trabalhoAteDoisTercosAdmissivel (c : Caso99) (requerimento : Bool) : Bool :=
  c.internamentoCessa && requerimento && !lcMetade c && decide (3 * c.cumprido < 2 * c.pena)

inductive Escolha99 | cumprirPena | continuarInternamento
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 99 n.º 6 (vigor 2021-12-24). When the work or the conditional release is revoked, the court chooses
between the rest of the sentence and internment; either lasts the same time. -/
def restoAposRevogacao (pena cumprido : Nat) (e : Escolha99) : Escolha99 × Nat :=
  (e, pena - cumprido)

/-- The reference of n.º 5 to the five sixths adds nothing: whoever meets it already had to be
released at two thirds. -/
theorem cinco_sextos_sem_efeito (c : Caso99) (h : lcCincoSextos c = true) : lcDoisTercos c = true := by
  simp [lcCincoSextos, lcDoisTercos] at *
  refine ⟨h.1.1, ?_⟩; omega

/-- Release at half after internment lacks the six-month minimum of art. 61.º n.º 2: with the other
conditions met, the two rules differ exactly when less than 180 days have been served. -/
theorem sem_minimo_de_seis_meses (p t : Nat) (h : p ≤ 2 * t) :
    lcMetade ⟨p, t, true, true, true⟩ = true ∧
    (¬ Law.Penal.ExecucaoPenas.lcHalf (2 * p) (2 * t) ↔ t < 180) := by
  constructor
  · simp [lcMetade]; exact h
  · unfold Law.Penal.ExecucaoPenas.lcHalf; omega

/-- The two readings of "até ao máximo de 1 ano" differ exactly when more than a year is missing. -/
theorem leituras_do_maximo_de_um_ano (falta : Nat) :
    trabalhoEmFalta falta ≠ trabalhoSoSeCouber falta ↔ 360 < falta := by
  unfold trabalhoEmFalta trabalhoSoSeCouber; split <;> omega

/-- Source: DL 48/1995 [corpo] art. 106 n.º 1 (vigor 1900-01-01). Execution of the prison sentence is suspended, until the condition
ceases, when a mental anomaly arises after the crime without making the offender dangerous in the
terms that would require the internment of a person not criminally responsible. -/
def execucaoSuspensa (anomaliaPosteriorAoCrime perigosoComoArt91 estadoMantemSe : Bool) : Bool :=
  anomaliaPosteriorAoCrime && !perigosoComoArt91 && estadoMantemSe

/-- Source: DL 48/1995 [corpo] art. 106 n.ºs 3 e 4 (vigor 1900-01-01). Days of sentence left after a suspension of `suspenso` days:
the suspension is deducted, and the length of the sentence is never exceeded. -/
def restanteAposSuspensao (pena cumprido suspenso : Nat) : Nat := pena - cumprido - suspenso

/-- Source: DL 48/1995 [corpo] art. 106 n.º 4 (vigor 1900-01-01). Longest effective suspension: the sentence left when it started. -/
def duracaoDaSuspensao (pena cumprido ateCessarOEstado : Nat) : Nat :=
  min ateCessarOEstado (pena - cumprido)

/-- Source: DL 48/1995 [corpo] art. 106 n.º 3 (vigor 1900-01-01). Arts. 99.º n.ºs 2 to 5 apply as if the suspension were the internment: it
counts as time served. State on the day the suspension ends. -/
def casoAposSuspensao (pena cumprido suspenso : Nat) (compativel consente : Bool) : Caso99 :=
  ⟨pena, cumprido + suspenso, true, compativel, consente⟩

/-- Time served, suspension and the rest add up to the sentence, whatever the length of the illness. -/
theorem suspensao_nao_excede_a_pena (p t e : Nat) (h : t ≤ p) :
    t + duracaoDaSuspensao p t e + restanteAposSuspensao p t (duracaoDaSuspensao p t e) = p := by
  unfold duracaoDaSuspensao restanteAposSuspensao; omega

/-! ## Ban on activities and withdrawal of titles -/

/-- Source: DL 48/1995 [corpo] art. 100 n.º 1 (vigor 1900-01-01). The ban is compulsory for a crime with serious abuse of a profession, trade or
industry, or gross breach of its duties, on conviction or on acquittal only for lack of criminal responsibility, if there is
good reason to fear further acts of the same kind. -/
def interdicaoDevida (abusoGrave violacaoGrosseira condenado absolvidoSoPorInimputabilidade
    fundadoReceio : Bool) : Bool :=
  (abusoGrave || violacaoGrosseira) && (condenado || absolvidoSoPorInimputabilidade) && fundadoReceio

/-- Source: DL 48/1995 [corpo] art. 100 n.º 2 (vigor 1900-01-01). Length: one to five years. -/
def periodoInterdicaoAdmissivel (meses : Nat) : Bool := entre 12 60 meses

/-- Source: DL 48/1995 [corpo] art. 100 n.º 2 (vigor 1900-01-01). One extension of up to three years, if the court finds at the end that the
period was not enough to remove the danger. -/
def prorrogacaoAdmissivel (periodoFindo perigoMantemSe jaProrrogada : Bool) (meses : Nat) : Bool :=
  periodoFindo && perigoMantemSe && !jaProrrogada && decide (meses ≤ 36)

/-- Source: DL 48/1995 [corpo] art. 100 n.ºs 3 e 4 (vigor 1900-01-01). Day number on which the ban ends: the period runs from the final judgment, less the
days of provisional ban for the same act, plus the days of deprivation of liberty, during which it is suspended. -/
def fimInterdicao (transito : Date) (meses diasProvisorios diasSuspensos : Nat) : Nat :=
  max (toDays transito) (toDays (addMonths transito meses) + diasSuspensos - diasProvisorios)

/-- Source: DL 48/1995 [corpo] art. 100 n.º 4 (vigor 1900-01-01). A suspension of two years or more obliges the court to re-examine the measure, to confirm or
revoke it. -/
def reexameObrigatorio (inicioSuspensao fimSuspensao : Date) : Bool :=
  decide (anos inicioSuspensao 2 ≤ fimSuspensao)

/-- Crimes of art. 101.º n.º 2 a) to c). -/
inductive FactoAC
  /-- art. 200.º, with or without foreseeable serious harm to life, body or health -/
  | omissaoDeAuxilio (danoGravePrevisivel : Bool)
  /-- art. 291.º -/
  | conducaoPerigosaRodoviaria
  /-- art. 289.º -/
  | conducaoPerigosaMeioAereo
  /-- arts. 292.º and 292.º-A: drunkenness or drugs, on the road or flying -/
  | conducaoOuPilotagemSobInfluencia

inductive Facto101
  | ac (f : FactoAC)
  /-- art. 295.º: unlawful act committed in a state of drunkenness; `some f` if it is one of a) to c) -/
  | embriaguez (praticado : Option FactoAC)
  | outro

def FactoAC.indicia : FactoAC → Bool
  | .omissaoDeAuxilio dano => dano
  | _ => true

/-- Source: DL 48/1995 [corpo] art. 101 n.º 2 (vigor 2023-09-05). Acts listed as capable of revealing unfitness. The list is open ("de entre outros") and
does not bind the court. -/
def indiciaInaptidao : Facto101 → Bool
  | .ac f => f.indicia
  | .embriaguez (some f) => f.indicia
  | .embriaguez none => false
  | .outro => false

structure Caso101 where
  /-- crime committed while driving or flying, or related to driving a motor vehicle -/
  naConducaoOuPilotagem : Bool
  /-- gross breach of the duties of a driver or pilot -/
  violacaoGrosseira : Bool
  condenado : Bool
  absolvidoSoPorInimputabilidade : Bool
  fundadoReceio : Bool
  inapto : Bool
  /-- holds a driving title or a pilot's title or licence -/
  titular : Bool

/-- Conditions common to the withdrawal and to the ban on a new title. -/
def Caso101.pressupostos (c : Caso101) : Bool :=
  (c.naConducaoOuPilotagem || c.violacaoGrosseira) &&
    (c.condenado || c.absolvidoSoPorInimputabilidade) && (c.fundadoReceio || c.inapto)

inductive Medida101
  /-- withdrawal, with a ban on any new title of any category while it lasts -/
  | cassacaoComInterdicao
  /-- only the ban on being granted a title -/
  | interdicaoDeConcessao
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 101 n.ºs 1, 3 e 4 (vigor 2023-09-05). The measure is compulsory on a crime linked to driving or flying, or a gross breach of
the duties, with a) fear of further acts or b) unfitness: withdrawal and ban for a holder, ban alone
for someone without a title. -/
def medida101 (c : Caso101) : Option Medida101 :=
  if c.pressupostos then some (if c.titular then .cassacaoComInterdicao else .interdicaoDeConcessao)
  else none

/-- Source: DL 48/1995 [corpo] art. 101 n.º 6 (vigor 2023-09-05). An earlier ban on being granted a title counts if ordered in the five years before the act. -/
def interdicaoAnteriorRecente (facto : Date) (interdicoesAnteriores : List Date) : Bool :=
  interdicoesAnteriores.any fun d => decide (d ≤ facto) && decide (facto ≤ anos d 5)

/-- Source: DL 48/1995 [corpo] art. 101 n.ºs 5 e 6 (vigor 2023-09-05). Length in months: that of art. 100.º n.º 2 (one to five years), with a minimum of two years after an
earlier ban. Extension, counting and suspension follow `prorrogacaoAdmissivel`, `fimInterdicao` and
`reexameObrigatorio`. -/
def periodo101Admissivel (interdicaoAnterior : Bool) (meses : Nat) : Bool :=
  entre (if interdicaoAnterior then 24 else 12) 60 meses

/-- Source: DL 48/1995 [corpo] art. 101 n.º 3 (vigor 2023-09-05). Through art. 69.º n.ºs 3 and 4:
the holder hands in the title within 10 days of the final judgment, unless already seized, and the
court office notifies the issuing authority within 20 days. The pair of last days. -/
def prazosDeEntregaEComunicacao (transito : Date) (jaApreendido : Bool) : Option Date × Date :=
  (if jaApreendido then none else some (passaFim (transito.addDays 10)),
    passaFimEmJuizo (transito.addDays 20))

/-- The 10th day after 21 November 2026 is the holiday of 1 December. After 15 July, the 10th is a
Saturday, which stays, and the 20th, in August, goes to 1 September. -/
example : prazosDeEntregaEComunicacao ⟨2026, 11, 21⟩ false =
      (some ⟨2026, 12, 2⟩, ⟨2026, 12, 11⟩) ∧
    prazosDeEntregaEComunicacao ⟨2026, 7, 15⟩ false =
      (some ⟨2026, 7, 25⟩, ⟨2026, 9, 1⟩) := by
  decide +kernel

inductive Autoridade | imt | anac
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 101 n.º 4 (vigor 2023-09-05). Where there was no title, the judgment is sent to the IMT (driving) or to the ANAC (flying). -/
def autoridadeComunicada (pilotagem : Bool) : Autoridade := if pilotagem then .anac else .imt

/-- Source: DL 48/1995 [corpo] art. 101 n.º 7 (vigor 2023-09-05). After a withdrawal of a driving title, a new one always requires a special examination. -/
def exameEspecialExigido (m : Medida101) (tituloDeConducao : Bool) : Bool :=
  m == .cassacaoComInterdicao && tituloDeConducao

/-- Non-custodial measures of section IV. -/
inductive MedidaNaoPrivativa | interdicaoArt100 | tituloArt101 | regrasDeCondutaArt102
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 103 (vigor 1900-01-01). The person banned may ask for the measure to be ended, if its grounds are gone, only under arts. 100.º and 102.º, once the
minimum period (12 months, counted as the ban itself is) has run, and not within one year of a refusal. -/
def pedidoAdmissivel (m : MedidaNaoPrivativa) (transito : Date) (diasProvisorios diasSuspensos : Nat)
    (ultimoIndeferimento : Option Date) (pedido : Date) : Bool :=
  m != .tituloArt101 &&
    decide (fimInterdicao transito 12 diasProvisorios diasSuspensos ≤ toDays pedido) &&
    (match ultimoIndeferimento with
      | none => true
      | some i => decide (anos i 1 ≤ pedido))

/-- Source: DL 48/1995 [corpo] art. 103 n.º 1 (vigor 1900-01-01). On an admissible request, the court declares the measure extinct if its grounds no longer exist. -/
def declaraExtinta (pedidoAdmitido pressupostosSubsistem : Bool) : Bool :=
  pedidoAdmitido && !pressupostosSubsistem

/-! ## Loss of assets -/

/-- Source: DL 48/1995 [corpo] art. 112-A n.º 1 (vigor 1900-01-01). Where payment of the value replaces loss in kind (arts. 109.º n.º 3, 110.º n.º 4, 111.º n.º 3 or special law), the loss is time-barred
15 years after the decision ordering it becomes final. `none`: this article sets no period. -/
def prescricaoDaPerda (substituidaPorValor : Bool) (transito : Date) : Option Date :=
  if substituidaPorValor then some (anos transito 15) else none

/-- Why the criminal proceedings or the criminal liability ended. -/
inductive CausaDeExtincao
  /-- limitation of the proceedings, with the limitation period in months -/
  | prescricao (prazo : Nat)
  | doencaDoAgente | amnistia | morteDoAgente | outra
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 112-B (vigor 2026-09-01). Once proceedings were started, instruments, products and advantages are still declared lost if they end by limitation with a period under 15 years,
or by illness, amnesty or death of the offender. -/
def perdaSubsiste (procedimentoInstaurado : Bool) (c : CausaDeExtincao) : Bool :=
  procedimentoInstaurado &&
    (match c with
      | .prescricao prazo => decide (prazo < 180)
      | .doencaDoAgente | .amnistia | .morteDoAgente => true
      | .outra => false)

/-- Limitation period in months: 15 years for the crimes listed in art. 118.º n.º 1 a) ii) to viii),
otherwise by the maximum prison `hi` (days, 360-day year). -/
def prazo118 (noCatalogo : Bool) (hi : Nat) : Nat :=
  if noCatalogo then 180 else 12 * Law.Penal.Frames.presc118 hi

/-- FINDING (for proceedings ending by limitation after the accusation; before it CPP art. 398-K is wider).
After limitation, the assets are still lost exactly for crimes outside the 15-year list with at most ten
years of prison: the gravest crimes are the ones for which art. 112-B does not keep the loss. -/
theorem perda_cai_nos_crimes_mais_graves (cat : Bool) (hi : Nat) :
    perdaSubsiste true (.prescricao (prazo118 cat hi)) = true ↔ cat = false ∧ hi ≤ 10 * 360 := by
  cases cat
  · simp [perdaSubsiste, prazo118, Law.Penal.Frames.presc118, Law.Penal.Frames.year]
    (repeat' split) <;> omega
  · simp [perdaSubsiste, prazo118]

/-- Grounds that suspend the limitation of the separate loss proceedings. -/
inductive Suspensao112D
  /-- n.º 2 a): no legal authorization, or a judgment of another court is needed -/
  | impedimentoLegal
  /-- n.º 2 b): the decision of loss was notified but is not yet final -/
  | decisaoNotificadaNaoTransitada
  /-- n.º 3: the assets are, directly or not, in a jurisdiction classed as risky by the EU or the FATF -/
  | bensEmJurisdicaoDeRisco
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 112-D n.ºs 2 e 3 (vigor 2026-09-01). End of a suspension that began on `ini` and whose ground ceased on `cessa`: only the one for
a decision not yet final is capped, at five years. -/
def fimSuspensao112D (s : Suspensao112D) (ini cessa : Date) : Date :=
  match s with
  | .decisaoNotificadaNaoTransitada => if cessa ≤ anos ini 5 then cessa else anos ini 5
  | _ => cessa

/-- Source: DL 48/1995 [corpo] art. 112-D n.º 1 (vigor 2026-09-01). Day number at which the separate loss proceedings are time-barred: the earlier of 15 years after the closing or
extinction of the criminal case became final (if it has) and 20 years after the act, each extended by the days
suspended since its own start. -/
def prescricaoPerdaAutonoma (facto : Date) (arquivamento : Option Date)
    (suspensosDesdeFacto suspensosDesdeArquivamento : Nat) : Nat :=
  let b := toDays (anos facto 20) + suspensosDesdeFacto
  match arquivamento with
  | none => b
  | some a => min (toDays (anos a 15) + suspensosDesdeArquivamento) b

theorem daysInMonth_ge (y m : Nat) : 28 ≤ daysInMonth y m := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Which term decides: when the criminal case closes five years or more after the act, the 20 years
from the act come no later than the 15 years from the closing (days 29 to 31 left aside). -/
theorem vinte_anos_prevalecem (f a : Date) (hf : f.d ≤ 28) (ha : a.d ≤ 28)
    (mf : 1 ≤ f.m ∧ f.m ≤ 12) (ma : 1 ≤ a.m ∧ a.m ≤ 12) :
    anos f 5 ≤ a ↔ anos f 20 ≤ anos a 15 := by
  obtain ⟨fy, fm, fd⟩ := f
  obtain ⟨ay, am, ad⟩ := a
  simp only at hf ha mf ma
  have e : ∀ y m d n, 1 ≤ m ∧ m ≤ 12 → d ≤ 28 → anos ⟨y, m, d⟩ n = ⟨y + n, m, d⟩ := by
    intro y m d n hm hd
    have h1 : (m - 1 + 12 * n) / 12 = n := by omega
    have h2 : (m - 1 + 12 * n) % 12 + 1 = m := by omega
    have h3 := daysInMonth_ge (y + n) m
    simp only [anos, addMonths, h1, h2]
    rw [Nat.min_eq_left (by omega)]
  rw [e fy fm fd 5 mf hf, e fy fm fd 20 mf hf, e ay am ad 15 ma ha]
  show key _ ≤ key _ ↔ key _ ≤ key _
  simp only [key]; omega

/-! ## Complaint -/

/-- Source: DL 48/1995 [corpo] art. 116 n.º 1 (vigor 2022-03-21). The right to complain is lost by express waiver or by acts that necessarily imply one. -/
def queixaPodeSerExercida (renunciaExpressa factosDeRenuncia : Bool) : Bool :=
  !renunciaExpressa && !factosDeRenuncia

/-- Source: DL 48/1995 [corpo] art. 116 n.º 2 (vigor 2022-03-21). Withdrawal is possible until the first-instance judgment is published, if the defendant does not object. -/
def desistenciaAdmissivel (sentencaPublicada oposicaoDoArguido : Bool) : Bool :=
  !sentencaPublicada && !oposicaoDoArguido

/-- Source: DL 48/1995 [corpo] art. 116 n.º 2 (vigor 2022-03-21). After a withdrawal the complaint cannot be renewed. -/
def queixaRenovavel (houveDesistencia : Bool) : Bool := !houveDesistencia

/-- Another participant in the crime. Under n.º 4 the same holds between a natural person and a legal
person liable for the same crime. -/
structure Comparticipante where
  /-- this participant, too, can be prosecuted only on complaint -/
  dependeDeQueixa : Bool
  opoeSe : Bool

/-- Source: DL 48/1995 [corpo] art. 116 n.ºs 3 e 4 (vigor 2022-03-21). A withdrawal for one participant benefits another who can be prosecuted only on complaint and does not object; likewise
between natural and legal persons with cumulative liability. -/
def desistenciaAproveita (c : Comparticipante) : Bool := c.dependeDeQueixa && !c.opoeSe

/-- How the proceedings started. -/
inductive OrigemDoProcesso
  /-- complaint by the legal representative or relatives (art. 113.º n.º 4) -/
  | queixaDoRepresentante
  /-- started by the public prosecutor for a minor or person without discernment (art. 113.º n.º 5 a)) -/
  | ministerioPublicoAlineaA
  /-- started by the public prosecutor because the right belonged only to the offender (n.º 5 b)) -/
  | ministerioPublicoAlineaB
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 116 n.º 5 (vigor 2022-03-21). From the age of 16 the victim may ask for the case to end, on the conditions of n.ºs 2 and 3 (for
other participants, `desistenciaAproveita`), if the complaint was made for them
or the prosecutor started the case under art. 113.º n.º 5 a). -/
def ofendidoPodePorTermo (idade : Nat) (o : OrigemDoProcesso)
    (sentencaPublicada oposicaoDoArguido : Bool) : Bool :=
  decide (16 ≤ idade) && (o == .queixaDoRepresentante || o == .ministerioPublicoAlineaA) &&
    desistenciaAdmissivel sentencaPublicada oposicaoDoArguido

/-! ## Limitation -/

inductive Causa120
  /-- a) legal authorization, judgment of a non-criminal court or preliminary question -/
  | impedimentoLegal
  /-- b) pending since notice of the accusation, of the committal decision or of the summary request -/
  | pendenteAposAcusacao
  /-- c) declaration of contumacy in force -/
  | contumacia
  /-- d) judgment cannot be notified to a defendant tried in absence -/
  | sentencaNaoNotificavel
  /-- e) conviction notified and not yet final -/
  | condenacaoNaoTransitada
  /-- f) offender serving a custodial penalty or measure abroad -/
  | penaNoEstrangeiro
  /-- g) hearing interrupted or postponed because the defence counsel is replaced -/
  | substituicaoDoDefensor
  deriving DecidableEq, Repr

structure Processo120 where
  /-- normal limitation period of the crime, in months -/
  prazoNormal : Nat
  excecionalComplexidade : Bool
  recursoParaTC : Bool

/-- Source: DL 48/1995 [corpo] art. 120 n.ºs 1 a 5 (vigor 2026-09-01). Longest suspension for each cause, in months: b) 3 years; c) the normal period; e) 5 years, or 10 with exceptional complexity, doubled by an
appeal to the Constitutional Court; none for the others. -/
def tetoSuspensao (p : Processo120) : Causa120 → Option Nat
  | .pendenteAposAcusacao => some 36
  | .contumacia => some p.prazoNormal
  | .condenacaoNaoTransitada =>
      some ((if p.excecionalComplexidade then 120 else 60) * (if p.recursoParaTC then 2 else 1))
  | _ => none

/-- Source: DL 48/1995 [corpo] art. 120 n.º 6 (vigor 2026-09-01). Day from which limitation runs again: when the cause ceases, or when its cap is reached. -/
def retomaPrescricao (p : Processo120) (c : Causa120) (ini cessa : Date) : Date :=
  match tetoSuspensao p c with
  | none => cessa
  | some m => if cessa ≤ addMonths ini m then cessa else addMonths ini m

/-- Suspension under c) can at most double the normal period; the capped causes b), c) and e), one
after the other, can add up to 23 years to it, plus a second normal period. -/
theorem soma_dos_tetos (p : Processo120) :
    ((tetoSuspensao p .pendenteAposAcusacao).getD 0 + (tetoSuspensao p .contumacia).getD 0 +
      (tetoSuspensao p .condenacaoNaoTransitada).getD 0) ≤ p.prazoNormal + 12 * 23 := by
  rcases p with ⟨n, a, b⟩
  cases a <;> cases b <;> simp [tetoSuspensao] <;> omega

/-- Security measures, with the titles of art. 101.º split by kind. -/
inductive MedidaDeSeguranca
  | internamento
  | interdicaoDeAtividade
  | regrasDeConduta
  | cassacaoConducao
  | cassacaoPilotagem
  /-- ban on being granted a title, for someone who has none (art. 101.º n.º 4) -/
  | interdicaoDeConcessaoIsolada
  deriving DecidableEq, Repr

def MedidaDeSeguranca.privativa : MedidaDeSeguranca → Bool
  | .internamento => true
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 124 (vigor 1900-01-01). Limitation of security measures, in years: 15 if custodial, 10 if not, and 5 for "cassação da licença de condução", read literally. -/
def prescricaoMedida (m : MedidaDeSeguranca) : Nat :=
  if m = .cassacaoConducao then 5 else if m.privativa then 15 else 10

/-- FINDING. Withdrawal of a pilot's title, ordered on the same grounds as that of a driving title,
takes twice as long to be time-barred. -/
theorem cassacao_piloto_prescreve_no_dobro :
    prescricaoMedida .cassacaoPilotagem = 2 * prescricaoMedida .cassacaoConducao := by decide

/-- FINDING. For the same act, the driver without a title is exposed to the measure for twice as long
as the driver who had one and lost it. -/
theorem sem_titulo_prescreve_no_dobro :
    prescricaoMedida .interdicaoDeConcessaoIsolada = 2 * prescricaoMedida .cassacaoConducao := by decide

end Law.Acts.DL_48_1995.P002
