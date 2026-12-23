import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes
import Law.Financeiro.SegurosFundos
import Law.Processo.Administrativo

/-!
# RJASR (Lei 147/2015, annex I): internal model, statutes, voting rights, revocation, portfolio transfers, branches

## Articles formalized
134.º (approval of the internal model), 161.º (changes to the statutes), 166.º (imputation of voting rights), 175.º
(revocation), 179.º, 180.º, 182.º (portfolio transfers), 184.º to 187.º (branches of insurers in other Member States),
192.º (the same for reinsurers), 196.º, 197.º (outside the Union), 200.º to 202.º (branches in Portugal of insurers of
other Member States), 215.º, 216.º, 218.º, 219.º, 221.º (branches of third-country undertakings).
Triaged: 121.º (the annex formula is missing from the DB), 126.º (no formula).

## Modelling choices and readings
* Counting: [anexo] art. 13, «Salvo disposição especial, os prazos estabelecidos no presente regime
  e respetiva regulamentação são contados nos termos do Código do Procedimento Administrativo» (DL
  4/2015 [anexo] art. 87). The day of the event is left out; the five days of 161.º n.º 2 leave out
  Saturdays, Sundays and holidays; an end on a day the service is closed moves to the next working
  day. `C` is any calendar.
* Months end on the corresponding date (`addMonths`, Código Civil 279.º c); that this is so under
  the CPA, which only speaks of days and hours, is a reading). The last day still belongs to the
  period, and "decorrido o prazo" is the day after it. `Option Date` is `none` while the event has
  not happened.
* The end moves (`fimMeses`) in the periods for an act of the ASF or before it: 134.º, 179.º and
  180.º n.º 4, 184.º, 185.º, 192.º, 196.º, 200.º, 218.º and 219.º. The two months of 186.º c) and
  201.º b) are the time the authority has to answer, so they are read as ending with it, on the
  moved day; the alternative is that the branch may start as soon as the two months are over by the
  calendar.
* The end does not move (`emMeses`, `decorridos`) where no act before a service ends the period: the
  time a lot is held (166.º n.º 6 a)), inactivity and compliance with the plan (175.º, 221.º), the
  month in which policyholders may terminate their contracts (182.º n.º 2) and the years of activity
  (215.º). The notices «pelo menos um mês antes» of 187.º, 192.º n.º 6, 197.º and 202.º are counted
  back from a change, which is not an act before a service either.
* Assessments left to the ASF or to other authorities are Boolean inputs. A `pode...` definition says that the legal
  conditions of a power are met, not that it must be used.
* 166.º n.º 1 i): "critério constante de alguma das outras alíneas" may mean any criterion of a) to h) (broad reading), or
  one other than the one that links the intermediate person to the participant (narrow reading). Both are defined; i) is
  applied once, not to itself.
* 166.º n.º 2: the tests of independence of 167.º are one Boolean input.
* 166.º n.º 6 a): while the lot is still held, the exclusion lasts until one year after the acquisition. Item b): that the
  trade is within the usual short settlement cycle is an input. The item refers for this to 16.º-A n.º 2 of the Código dos
  Valores Mobiliários, but in the text now in force the cap of three trading days is in 16.º-A n.º 1 b), and n.º 2 deals
  with other exemptions.
* 175.º n.º 1 e) and 221.º n.º 1 g): the three months are the time given to comply with the approved plan. An undertaking
  that submits no plan at all is not covered by these items (`sem_plano_sem_alinea_e`), but can be by those on
  the conditions of the activity (c)) or breach of the law.
* 179.º/180.º n.º 4: the period runs, for each authority, from the receipt of the request. An answer after the three
  months no longer counts. The authority of the State of the branch (n.º 3) is only consulted: its negative opinion does
  not block the transfer.
* 180.º n.º 2 a): the silence rule speaks of "parecer" and "acordo", not of the solvency certificate. Whether it also
  covers the certificate is a parameter (`certificadoTacito`).
* 186.º c) and 201.º b) apply "na falta" of the earlier communications, so the branch may start at the first of the three
  (two) moments.
* 187.º, 192.º n.º 6, 197.º, 202.º: "pelo menos um mês antes" is counted back from the change
  (`mesesAntes`): the last day is the corresponding one, or the end of that month. Only written
  notices are entered.
* 215.º n.º 1 e): the absolute lower limit of 147.º n.º 3 is an input, since 17.º revises it; `limite147` gives the base
  amounts. The text does not say whether the deposit counts among the assets; the two amounts are separate inputs.
* 219.º n.º 1: the 12 months count from the initial filing, taken as the date of receipt of the application.

## Findings
* `oponivel_antes_da_publicacao`, `oponibilidade_intermitente`: depends on the reading. 182.º n.º 1
  makes the transfer opposable «a partir da respetiva autorização»; n.º 2 gives one month «contado a
  partir da publicação» to terminate, «prazo durante o qual a transferência não lhes é oponível».
  181.º sets no time limit for the publication.
  - literal (`oponivel182`): only that month is suspended, so the transfer is opposable to the
    policyholders between the authorisation and the publication, stops being so for a month, and is
    so again afterwards;
  - purposive (`oponivel182Finalista`): for the contracts of n.º 2 the transfer is opposable only
    when the month after the publication is over. No defect.
* `inicio_com_prazo_do_acolhimento_em_curso`: depends on the reading. In 186.º c) the branch may
  start «decorrido o prazo de dois meses a partir da comunicação referida no n.º 1 do artigo 184.º»;
  in 184.º n.º 3 the host authority has two months «a contar da data da receção da comunicação».
  - «a partir da comunicação» is its sending: if it is received later, the branch may start before
    the host authority's period to send the conditions ends, unless both ends move to the same
    working day (`acolhimento_em_curso_exemplo` has dates where they do not);
  - «a partir da comunicação» is its receipt, so that the two months are those of 184.º n.º 3, as
    for branches in Portugal, where both run from receipt (`inicio201_respeita_prazo`). No defect.
* `criador_mercado_contado_iff`, `criador_mercado_inversao`: depends on the reading. 166.º n.º 6 d)
  leaves out the holdings of market makers «que atinjam ou ultrapassem 5 % dos direitos de voto».
  - literal: a holding below 5 % counts and a larger one does not, so that buying more shares can
    end a qualifying holding;
  - by its purpose, the exclusion is for the market maker's holdings up to that limit, and the
    larger ones count. No such inversion, but the words say the opposite.
  The same words are in other texts of the DB (e.g. DL 298/1992 13.º-A d)), so they are not an
  artefact of this entry.

## Other properties
* `silencio192`: the ASF has one month to communicate the reinsurer's branch, but three to notify a refusal.
* `presuncao_antes_do_fim_218`: when the file is completed in the eleventh calendar month after
  filing or later, the cap of 219.º n.º 1 ends before the three months of 218.º n.º 3. In the tenth
  month the two ends can move to the same working day (`presuncao_decimo_mes_mesmo_dia`).
* `irregularidades221_implica_175`, `irregularidades175_mais_ampla`: 221.º n.º 1 d) is narrower than 175.º n.º 1 d).

## Left out
* 134.º n.º 1: the content of the documentation. 184.º n.º 2, 192.º n.º 3 and 200.º n.º 2: simultaneous information and
  publication on the website, without a further effect (192.º n.º 5 is encoded).
* 218.º n.º 2 (power to investigate) and n.º 4 (content of the reasons); 221.º n.º 5 (application of 175.º and 176.º "com
  as devidas adaptações").
-/

namespace Law.Acts.Lei_147_2015.P003
open Law
open Law.Civil.GeralObrigacoes
  (addMonths addMonths_eq monthIndex monthIndex_addMonths WF wf_addMonths)
open Law.Processo.Administrativo (F leapCount leapCount_succ toDays_F)
open Law.Prazos (Cal cpaEnd roll roll_ge pt mesesAntes)
open Law.Financeiro.SegurosFundos (Perfil pisoMCR pisoResseguro)

/-! ## Dates -/

/-- `t` is within the period of `k` months counted from `s`. -/
def emMeses (s : Date) (k : Nat) (t : Date) : Bool := decide (t ≤ addMonths s k)

/-- The period of `k` months counted from `s` is over on day `t`. -/
def decorridos (s : Date) (k : Nat) (t : Date) : Bool := decide (addMonths s k < t)

/-- The event has happened by day `t`. -/
def ocorreu (e : Option Date) (t : Date) : Bool :=
  match e with
  | some d => decide (d ≤ t)
  | none => false

theorem decorridos_iff (s : Date) (k : Nat) (t : Date) : decorridos s k t = !emMeses s k t := by
  have h : (addMonths s k < t) ↔ ¬ (t ≤ addMonths s k) := by
    show (addMonths s k).key < t.key ↔ ¬ (t.key ≤ (addMonths s k).key)
    omega
  simp [decorridos, emMeses, h]

/-- Last day (day number) of a period of `k` months counted from `s`, moved to the next working day
when the service is closed. -/
def fimMeses (C : Cal) (s : Date) (k : Nat) : Nat := roll C.opn (addMonths s k).toDays

/-- Day `t` is not after the end of the period of `fimMeses`. -/
def noPrazo (C : Cal) (s : Date) (k : Nat) (t : Date) : Bool := decide (t.toDays ≤ fimMeses C s k)

/-- Day `t` is from the event `s` to the end of the period of `fimMeses`: the test for an act that
answers what was received on `s`. -/
def noPrazoDesde (C : Cal) (s : Date) (k : Nat) (t : Date) : Bool :=
  decide (s ≤ t) && noPrazo C s k t

/-- The period of `fimMeses` is over on day `t`. -/
def prazoFindo (C : Cal) (s : Date) (k : Nat) (t : Date) : Bool :=
  decide (fimMeses C s k < t.toDays)

theorem prazoFindo_iff (C : Cal) (s : Date) (k : Nat) (t : Date) :
    prazoFindo C s k t = !noPrazo C s k t := by
  simp [prazoFindo, noPrazo, ← Nat.not_le]

/-- A calendar month has at least 28 days (`F` numbers the first day of each month). -/
theorem F_add (S n : Nat) : F S + 28 * n ≤ F (S + n) := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    have h1 : F (S + n) + 28 ≤ F (S + n + 1) := by
      generalize S + n = M
      have l := leapCount_succ (M / 12)
      unfold F
      by_cases h : M % 12 = 11
      · have hq : (M + 1) / 12 = M / 12 + 1 := by omega
        have hr : (M + 1) % 12 = 0 := by omega
        rw [hq, hr]
        omega
      · have hq : (M + 1) / 12 = M / 12 := by omega
        have hr : (M + 1) % 12 = M % 12 + 1 := by omega
        rw [hq, hr]
        omega
    have e : S + (n + 1) = S + n + 1 := rfl
    rw [e]
    omega

/-- Two dates with a whole calendar month between their months are at least 26 days apart. -/
theorem dias_entre_meses {a b : Date} (hy : 1 ≤ a.y) (ha : WF a) (hb : WF b)
    (h : monthIndex a + 2 ≤ monthIndex b) : a.toDays + 26 ≤ b.toDays := by
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  simp only [WF, monthIndex] at *
  rw [toDays_F y m d hy ha.1 ha.2.1, toDays_F y' m' d' (by omega) hb.1 hb.2.1]
  have h1 := F_add (12 * y + m - 3) (12 * y' + m' - 3 - (12 * y + m - 3))
  have e : 12 * y + m - 3 + (12 * y' + m' - 3 - (12 * y + m - 3)) = 12 * y' + m' - 3 := by omega
  rw [e] at h1
  omega

/-- On a calendar where the service is never closed for 26 days in a row, a period that ends two
calendar months later still ends later once both ends have moved. -/
theorem fimMeses_lt (C : Cal) (hC : ∀ e, roll C.opn e ≤ e + 25) (s r : Date) (j k : Nat)
    (hy : 1 ≤ s.y) (h : monthIndex s + j + 2 ≤ monthIndex r + k) :
    fimMeses C s j < fimMeses C r k := by
  have h1 : 1 ≤ (addMonths s j).y := by
    simp only [addMonths_eq, monthIndex]
    omega
  have h2 := dias_entre_meses h1 (wf_addMonths s j) (wf_addMonths r k) (by
    rw [monthIndex_addMonths, monthIndex_addMonths]
    exact h)
  have h3 := hC (addMonths s j).toDays
  have h4 := roll_ge C.opn (addMonths r k).toDays
  unfold fimMeses
  omega

/-! ## Art. 134.º: approval of the internal model -/

/-- An application for approval of an internal model, as assessed by the ASF. -/
structure PedidoModelo where
  /-- The model is partial (n.º 2). -/
  parcial : Bool
  /-- The documents proving that the requirements are met came with the application (n.º 1). -/
  documentado : Bool
  /-- The systems to identify, measure, monitor, manage and report risks are adequate (n.º 4). -/
  sistemasAdequados : Bool
  /-- The requirements of 139.º to 144.º are met. -/
  cumpre139a144 : Bool
  /-- The same requirements, adapted to the limited scope of a partial model, are met. -/
  cumpreAdaptados : Bool

/-- Source: Lei 147/2015 [anexo] art. 134 n.ºs 1, 2 (vigor 1900-01-01). The requirements the model must meet: those of
139.º to 144.º, adapted when the model is partial. -/
def requisitos134 (p : PedidoModelo) : Bool := if p.parcial then p.cumpreAdaptados else p.cumpre139a144

/-- Source: Lei 147/2015 [anexo] art. 134 n.ºs 1, 4 (vigor 1900-01-01). The ASF approves when the application is
documented, the risk systems are adequate and the model meets the requirements. -/
def aprova134 (p : PedidoModelo) : Bool := p.documentado && p.sistemasAdequados && requisitos134 p

/-- Source: Lei 147/2015 [anexo] art. 134 n.ºs 3, 4, 5, art. 13 (vigor 1900-01-01). A decision of
day `decisao` is regular when it is taken within six months of receipt of the complete application,
approves exactly when n.º 4 says so, and, if it is a refusal, states reasons. -/
def decisaoRegular134 (C : Cal) (p : PedidoModelo) (rececaoCompleto decisao : Date)
    (aprovado fundamentada : Bool) : Bool :=
  noPrazoDesde C rececaoCompleto 6 decisao && (aprovado == aprova134 p) &&
    (aprovado || fundamentada)

/-! ## Art. 161.º: changes to the statutes -/

/-- Corporate acts covered by 161.º. `outraAlteracao` is any change to the statutes not listed in n.º 1. -/
inductive AtoSocietario
  | firmaOuDenominacao | objeto | reducaoCapital | permissaoPrestacoesSuplementares | categoriasAcoes
  | estruturaOrgaos | limitacaoPoderesOrgaos | dissolucao
  | outraAlteracao
  | restituicaoPrestacoesSuplementares
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 161 n.ºs 1, 3 (vigor 1900-01-01). Acts that need the authorisation of the ASF: the
changes of n.º 1 a) to h) (prior authorisation) and the resolution to return supplementary capital contributions. -/
def carecAutorizacao161 : AtoSocietario → Bool
  | .outraAlteracao => false
  | _ => true

/-- Source: Lei 147/2015 [anexo] art. 161 n.ºs 1, 2, 3, art. 13 (vigor 1900-01-01). Whether the act
is regular towards the ASF. Day numbers: `aprovacao` (by the company), `autorizacao` and
`comunicacao` (of and to the ASF), `efeito` (the act is carried out). Listed changes and the return
of contributions need prior authorisation; others are communicated within five days of approval.

The communication is not made before the approval: the acts with a prior step are those of n.º 1,
and n.º 2 says «após a respetiva aprovação». -/
def regular161 (C : Cal) (a : AtoSocietario) (aprovacao efeito : Nat)
    (autorizacao comunicacao : Option Nat) : Bool :=
  if carecAutorizacao161 a then autorizacao.any (fun d => decide (d ≤ efeito))
  else comunicacao.any fun d => decide (aprovacao ≤ d) && decide (d ≤ cpaEnd C false aprovacao 5)

/-! ## Art. 166.º: imputation of voting rights -/

/-- The facts of 166.º n.ºs 1 to 4 that link the holder of some voting rights to a person `P` (the participant, or an
intermediate person for item i)). -/
structure Ligacao where
  /-- a) held in the holder's own name but on behalf of `P`. -/
  porContaDe : Bool := false
  /-- b) the holder is a company in a control or close relationship with `P`. -/
  dominioOuEstreita : Bool := false
  /-- n.º 2: `P` controls the fund manager or the authorised portfolio manager, or is an associated company of the
  pension fund. -/
  dominaGestoraOuAssociada : Bool := false
  /-- n.º 2: the shares are of an insurance or reinsurance undertaking and belong to the funds or portfolios managed. -/
  acoesEmFundoOuCarteiraGerida : Bool := false
  /-- n.º 2: the manager votes independently of the controlling or associated company (tests of 167.º). -/
  votoIndependente : Bool := false
  /-- c) agreement with `P` on the exercise of the vote. -/
  acordoDeVoto : Bool := false
  /-- c) by that agreement, `P` is bound to follow the instructions of a third party. -/
  vinculadoATerceiro : Bool := false
  /-- d) `P` is a company. -/
  participanteSociedade : Bool := false
  /-- d) the holder is a member of the management or supervisory bodies of `P`. -/
  membroDosOrgaos : Bool := false
  /-- e) `P` may acquire the votes under an agreement with the holder. -/
  podeAdquirirPorAcordo : Bool := false
  /-- f) the shares are held by `P` as security, managed by `P`, or deposited with `P`. -/
  garantiaAdministracaoDeposito : Bool := false
  /-- f) the votes were given to `P`. -/
  votosAtribuidos : Bool := false
  /-- g) the holder gave `P` discretionary powers to vote. -/
  poderesDiscricionarios : Bool := false
  /-- h) agreement with `P` aimed at acquiring control of the company. -/
  acordoAdquirirDominio : Bool := false
  /-- h) agreement with `P` aimed at frustrating a change of control. -/
  acordoFrustrarAlteracao : Bool := false
  /-- h) agreement with `P` that is otherwise an instrument of concerted influence. -/
  instrumentoConcertado : Bool := false
  /-- n.º 3: agreement with `P` on the transferability of the shares of the company. -/
  acordoTransmissibilidade : Bool := false
  /-- n.º 4: proof before the ASF that the relationship is independent of any influence, actual or potential. -/
  presuncaoIlidida : Bool := false

/-- Items a) to h) of 166.º n.º 1. -/
inductive Alinea | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

def alineas : List Alinea := [.a, .b, .c, .d, .e, .f, .g, .h]

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 2 (vigor 1900-01-01). The votes of shares in managed funds or portfolios are
not imputed under item b) when the manager votes independently. -/
def derrogacao166 (l : Ligacao) : Bool :=
  l.dominaGestoraOuAssociada && l.acoesEmFundoOuCarteiraGerida && l.votoIndependente

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 1 a) a h), n.ºs 2 a 4 (vigor 1900-01-01). Whether each item links the votes to
the person, with the exception of n.º 2 to item b) and the rebuttable presumption of n.º 3 for item h). -/
def criterio166 (l : Ligacao) : Alinea → Bool
  | .a => l.porContaDe
  | .b => l.dominioOuEstreita && !derrogacao166 l
  | .c => l.acordoDeVoto && !l.vinculadoATerceiro
  | .d => l.participanteSociedade && l.membroDosOrgaos
  | .e => l.podeAdquirirPorAcordo
  | .f => l.garantiaAdministracaoDeposito && l.votosAtribuidos
  | .g => l.poderesDiscricionarios
  | .h => l.acordoAdquirirDominio || l.acordoFrustrarAlteracao || l.instrumentoConcertado ||
      (l.acordoTransmissibilidade && !l.presuncaoIlidida)

/-- Readings of "alguma das outras alíneas" in item i). -/
inductive LeituraI | ampla | restrita
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 1 i) (vigor 1900-01-01). Votes imputable to an intermediate person `Q` are
imputed to the participant `P`. `qp` links `Q` to `P`, `vq` links the votes to `Q`. In the narrow reading the two
criteria must be different items. -/
def alineaI166 (r : LeituraI) (qp vq : Ligacao) : Bool :=
  alineas.any fun x => alineas.any fun y =>
    criterio166 qp x && criterio166 vq y && (r == .ampla || x != y)

/-- The narrow reading never imputes more than the broad one. -/
theorem alineaI_restrita_implica_ampla (qp vq : Ligacao) (h : alineaI166 .restrita qp vq = true) :
    alineaI166 .ampla qp vq = true := by
  simp only [alineaI166, List.any_eq_true] at h ⊢
  obtain ⟨x, hx, y, hy, hc⟩ := h
  refine ⟨x, hx, y, hy, ?_⟩
  cases a : criterio166 qp x <;> cases b : criterio166 vq y <;> simp_all

/-- The readings differ on a chain of two nominees: the holder acts on behalf of `Q`, who acts on behalf of `P`. -/
theorem alineaI_leituras_diferem :
    alineaI166 .ampla { porContaDe := true } { porContaDe := true } = true ∧
    alineaI166 .restrita { porContaDe := true } { porContaDe := true } = false := by decide

/-- The situations of 166.º n.º 6 in which a lot may be left out. -/
inductive Exclusao
  /-- a) held by an investment firm or credit institution after firm underwriting or placing with guarantee. -/
  | tomadaFirme (empresaInvestimentoOuCredito votosExercidosOuGestao : Bool) (aquisicao : Date)
  /-- b) traded only for clearing and settlement, within the usual short settlement cycle. -/
  | liquidacao (exclusivamente cicloCurto : Bool)
  /-- c) held by a custodian as such, able to vote only on instructions given in writing or electronically. -/
  | custodia (nessaQualidade soComInstrucoes : Bool)
  /-- d) holding of `participacao` votes of a financial intermediary acting as market maker. -/
  | criadorMercado (participacao : Nat) (intervemNaGestao influenciaCompraOuPreco : Bool)

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 6 (vigor 1900-01-01). Whether the lot is left out on day `t`; `total` is the
number of votes of the share capital. Item d) is encoded as written: only holdings that reach or exceed 5 % qualify. -/
def excluido166 (total : Nat) (t : Date) : Exclusao → Bool
  | .tomadaFirme inst usados aq => inst && !usados && emMeses aq 12 t
  | .liquidacao excl ciclo => excl && ciclo
  | .custodia qual instr => qual && instr
  | .criadorMercado p interv infl => decide (total ≤ 20 * p) && !interv && !infl

/-- A lot of voting rights, seen from the participant. -/
structure Lote where
  direitos : Nat
  /-- The participant owns the shares or has their usufruct. -/
  titularOuUsufrutuario : Bool := false
  /-- Links of the holder to the participant. -/
  direta : Ligacao := {}
  /-- Intermediate persons: link of the person to the participant, and of the votes to that person. -/
  indiretas : List (Ligacao × Ligacao) := []
  exclusao : Option Exclusao := none

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 1 (vigor 1900-01-01). Votes considered: those of the shares the participant
owns or has in usufruct, and those imputed by items a) to i). -/
def imputado166 (r : LeituraI) (x : Lote) : Bool :=
  x.titularOuUsufrutuario || alineas.any (criterio166 x.direta) ||
    x.indiretas.any (fun p => alineaI166 r p.1 p.2)

/-- Source: Lei 147/2015 [anexo] art. 166 n.ºs 1, 6 (vigor 1900-01-01). Votes of the participant on day `t`: the considered
lots that n.º 6 does not leave out. -/
def computo166 (r : LeituraI) (total : Nat) (t : Date) (lotes : List Lote) : Nat :=
  ((lotes.filter fun x => imputado166 r x && !(x.exclusao.any (excluido166 total t))).map (·.direitos)).sum

/-- Source: Lei 147/2015 [anexo] art. 166 n.º 5 (vigor 1900-01-01). Denominator: all shares with voting rights, those whose
exercise is suspended included. -/
def total166 (ativos suspensos : Nat) : Nat := ativos + suspensos

/-- Source: Lei 147/2015 [anexo] art. 6 n.º 1 f), art. 166 n.ºs 1, 5, 6 (vigor 1900-01-01). Qualifying holding through voting
rights: at least 10 % of them. (The capital and significant-influence alternatives of 6.º are not covered.) -/
def qualificadaPorVotos (r : LeituraI) (ativos suspensos : Nat) (t : Date) (lotes : List Lote) : Bool :=
  decide (Law.Financeiro.SegurosFundos.atinge (computo166 r (total166 ativos suspensos) t lotes)
    (total166 ativos suspensos) 6)

/-- Finding that depends on the reading of 166.º n.º 6 d). To the letter, the votes of a market
maker that does not interfere count exactly when they are *below* 5 % of the total. No defect if the
exclusion is read, by its purpose, as covering the holdings up to that limit. -/
theorem criador_mercado_contado_iff (total p : Nat) (t : Date) :
    excluido166 total t (.criadorMercado p false false) = false ↔ 20 * p < total := by
  simp [excluido166]

/-- Example of the same literal reading. An intermediary with 7 % outside its market making has a
qualifying holding with 4 % more as market maker (11 % count), and no longer has one with 5 % (only
7 % count). -/
theorem criador_mercado_inversao (r : LeituraI) (t : Date) :
    let carteira (mm : Nat) : List Lote :=
      [{ direitos := 7, titularOuUsufrutuario := true },
       { direitos := mm, titularOuUsufrutuario := true, exclusao := some (.criadorMercado mm false false) }]
    qualificadaPorVotos r 100 0 t (carteira 4) = true ∧ qualificadaPorVotos r 100 0 t (carteira 5) = false := by
  cases r <;> exact ⟨rfl, rfl⟩

/-! ## Arts. 175.º and 221.º: revocation of the authorisation -/

/-- A reduction of the activity (175.º n.º 2, 221.º n.º 2). -/
structure Reducao where
  premiosAntes : Nat
  premiosDepois : Nat
  estrategicamenteProgramada : Bool
  impostaPelaASF : Bool
  /-- It endangers the interests of policyholders, insured persons or beneficiaries. -/
  poeEmRisco : Bool

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 2 (vigor 1900-01-01); Lei 147/2015 [anexo] art. 221 n.º 2 (vigor 2021-07-01).
Significant reduction: premiums fall by at least 50 %, the fall is neither planned nor imposed by the ASF, and it
endangers the protected interests. -/
def reducaoSignificativa (r : Reducao) : Bool :=
  decide (r.premiosDepois < r.premiosAntes ∧ 2 * r.premiosDepois ≤ r.premiosAntes) &&
    !r.estrategicamenteProgramada && !r.impostaPelaASF && r.poeEmRisco

/-- Whose interests are endangered by an irregularity or breach. -/
structure Risco where
  /-- Policyholders, insured persons or beneficiaries. -/
  tomadores : Bool
  terceirosLesados : Bool
  /-- The normal conditions of the insurance market. -/
  mercado : Bool

/-- A breach of the minimum capital requirement that still lasts. -/
structure FaltaMCR where
  /-- Day on which the breach was found ("verificação do incumprimento"). -/
  verificacao : Date
  /-- The ASF considers the submitted financing plan manifestly inadequate. -/
  planoManifestamenteInadequado : Bool
  planoAprovado : Bool
  planoCumprido : Bool

/-- The facts on which revocation may rest, for an undertaking (175.º) or a branch (221.º). -/
structure Factos where
  falsasDeclaracoesOuIlicito : Bool
  /-- Day since which the activity has ceased, if it has. -/
  cessacaoDesde : Option Date
  /-- Day since which the activity is reduced, and the reduction. -/
  reducaoDesde : Option (Date × Reducao)
  /-- Some condition of access to or exercise of the activity is no longer met. -/
  condicaoEmFalta : Bool
  /-- Serious irregularities in governance, accounting organisation or internal control. -/
  irregularidadesGraves : Bool
  /-- Serious irregularities in market conduct. -/
  irregularidadesConduta : Bool
  riscoIrregularidades : Risco
  faltaMCR : Option FaltaMCR
  /-- The communication of a person subject to registration (43.º) was not made, or the designation was refused. -/
  pessoaNaoComunicadaOuRecusada : Bool
  /-- That person's activity may jeopardise the sound and prudent management. -/
  pessoaPrejudicaGestao : Bool
  /-- Within the time set by the ASF, the communication was made or another, accepted person was designated. -/
  pessoaRegularizada : Bool
  violacaoDeNormas : Bool
  riscoViolacao : Risco
  /-- 221.º n.º 1 f): the home country revoked the authorisation on which the activity depends. -/
  revogadaNoPaisDaSede : Bool
  /-- 221.º n.º 1 h): the overall solvency fixed by the Member States that agreed to the request of 224.º is not met. -/
  solvenciaGlobalEmFalta : Bool

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 1 b) (vigor 1900-01-01); Lei 147/2015 [anexo] art. 221 n.º 1 b) (vigor
2021-07-01). The activity has been stopped, or significantly reduced, for more than six months on day `t`. -/
def inatividade (f : Factos) (t : Date) : Bool :=
  f.cessacaoDesde.any (fun d => decorridos d 6 t) ||
    f.reducaoDesde.any (fun p => reducaoSignificativa p.2 && decorridos p.1 6 t)

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 1 e) (vigor 1900-01-01); Lei 147/2015 [anexo] art. 221 n.º 1 g) (vigor
2021-07-01). Breach of the minimum capital requirement together with a manifestly inadequate plan, or with an approved
plan not complied with within three months of the finding of the breach. -/
def planoFalhado (f : Factos) (t : Date) : Bool :=
  f.faltaMCR.any fun m => m.planoManifestamenteInadequado ||
    (m.planoAprovado && !m.planoCumprido && decorridos m.verificacao 3 t)

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 1 f), n.º 3 (vigor 1900-01-01); Lei 147/2015 [anexo] art. 221 n.º 1 e), n.º 3
(vigor 2021-07-01). Person not communicated or refused whose activity may jeopardise the management, unless this was put
right in the time set by the ASF. -/
def pessoaIrregular (f : Factos) : Bool :=
  f.pessoaNaoComunicadaOuRecusada && f.pessoaPrejudicaGestao && !f.pessoaRegularizada

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 1 g) (vigor 1900-01-01); Lei 147/2015 [anexo] art. 221 n.º 1 i) (vigor
2021-07-01). Breach of the rules of the activity that endangers policyholders, insured persons or beneficiaries, or the
insurance market. -/
def violacaoPerigosa (f : Factos) : Bool := f.violacaoDeNormas && (f.riscoViolacao.tomadores || f.riscoViolacao.mercado)

/-- Source: Lei 147/2015 [anexo] art. 175 n.º 1 d) (vigor 1900-01-01). Serious irregularities, market conduct included, that
endanger policyholders, insured persons, beneficiaries, injured third parties or the insurance market. -/
def irregularidades175 (f : Factos) : Bool :=
  (f.irregularidadesGraves || f.irregularidadesConduta) &&
    (f.riscoIrregularidades.tomadores || f.riscoIrregularidades.terceirosLesados || f.riscoIrregularidades.mercado)

/-- Source: Lei 147/2015 [anexo] art. 221 n.º 1 d) (vigor 2021-07-01). The same for a branch: market conduct and injured
third parties are not mentioned. -/
def irregularidades221 (f : Factos) : Bool :=
  f.irregularidadesGraves && (f.riscoIrregularidades.tomadores || f.riscoIrregularidades.mercado)

/-- Source: Lei 147/2015 [anexo] art. 175 n.ºs 1 a 3 (vigor 1900-01-01). The authorisation may be revoked, wholly or in part,
at the request of the undertaking or on one of the grounds a) to g). -/
def podeRevogar175 (aPedido : Bool) (f : Factos) (t : Date) : Bool :=
  aPedido || f.falsasDeclaracoesOuIlicito || inatividade f t || f.condicaoEmFalta || irregularidades175 f ||
    planoFalhado f t || pessoaIrregular f || violacaoPerigosa f

/-- Source: Lei 147/2015 [anexo] art. 221 n.ºs 1 a 3 (vigor 2021-07-01). The authorisation of a branch of a third-country
undertaking may be revoked, wholly or in part, at its request or on one of the grounds a) to i). -/
def podeRevogar221 (aPedido : Bool) (f : Factos) (t : Date) : Bool :=
  aPedido || f.falsasDeclaracoesOuIlicito || inatividade f t || f.condicaoEmFalta || irregularidades221 f ||
    pessoaIrregular f || f.revogadaNoPaisDaSede || planoFalhado f t || f.solvenciaGlobalEmFalta || violacaoPerigosa f

/-- Source: Lei 147/2015 [anexo] art. 221 n.º 4 (vigor 2021-07-01). When the decision rests on item h), the ASF informs the
authorities of the other Member States, which must also revoke their authorisations. -/
def revogacaoNosOutrosEstados (revogada fundadaNaAlineaH : Bool) : Bool := revogada && fundadaNaAlineaH

/-- Every irregularity that counts for a branch would count for a Portuguese undertaking. -/
theorem irregularidades221_implica_175 (f : Factos) (h : irregularidades221 f = true) :
    irregularidades175 f = true := by
  simp only [irregularidades221, irregularidades175, Bool.and_eq_true, Bool.or_eq_true] at h ⊢
  rcases h with ⟨h1, h2 | h2⟩ <;> simp [h1, h2]

/-- The converse fails for every case of irregularities in market conduct alone, and when only injured third parties are
endangered. (221.º n.º 5 applies 175.º "com as devidas adaptações".) -/
theorem irregularidades175_mais_ampla (f : Factos) :
    (irregularidades175 f = true ∧ irregularidades221 f = false) ↔
      (irregularidades175 f = true ∧ (f.irregularidadesGraves = false ∨
        (f.riscoIrregularidades.tomadores = false ∧ f.riscoIrregularidades.mercado = false))) := by
  simp [irregularidades221]
  intro _
  cases f.irregularidadesGraves <;> simp

/-- A breach of the minimum capital requirement without any submitted or approved plan is never, by itself, the ground of
175.º n.º 1 e) / 221.º n.º 1 g), however long it lasts. -/
theorem sem_plano_sem_alinea_e (f : Factos) (v t : Date) (c : Bool)
    (h : f.faltaMCR = some ⟨v, false, false, c⟩) : planoFalhado f t = false := by
  simp [planoFalhado, h]

/-! ## Arts. 179.º, 180.º, 182.º: portfolio transfers -/

/-- A consultation of a supervisory authority: the day it received the request, and its answer (day, favourable). -/
structure Consulta where
  rececaoPedido : Date
  resposta : Option (Date × Bool)

/-- Source: Lei 147/2015 [anexo] art. 179 n.º 4, art. 13 (vigor 1900-01-01); Lei 147/2015 [anexo]
art. 180 n.º 4 (vigor 1900-01-01). The answer in force on day `t`: `none` while pending; an answer
given within the three months from the receipt of the request counts as given; without one, the
opinion or agreement is deemed favourable once the three months are over. -/
def respostaVigente (C : Cal) (c : Consulta) (t : Date) : Option Bool :=
  let tacito := if prazoFindo C c.rececaoPedido 3 t then some true else none
  match c.resposta with
  | some (d, fav) =>
    if noPrazoDesde C c.rececaoPedido 3 d then (if d ≤ t then some fav else none) else tacito
  | none => tacito

/-- The transfer of the whole or part of a portfolio by an undertaking with head office in Portugal. -/
structure Transferencia where
  /-- The transferor is an insurer (false: a reinsurer). -/
  empresaDeSeguros : Bool
  /-- Eligible own funds and solvency capital requirement of the transferee, taking the transfer into account. -/
  fundosElegiveis : Nat
  scr : Nat
  /-- Authorities of the Member States of the risks or of the commitment. -/
  estadosRiscoOuCompromisso : List Consulta
  /-- Authority of the Member State of the branch, when the portfolio is that of a branch of an insurer. -/
  estadoSucursal : Option Consulta

/-- Agreement of the authorities (n.º 2 b), insurers only) and consultation of that of the branch (n.º 3). -/
def autoridadesOk (C : Cal) (x : Transferencia) (t : Date) : Bool :=
  (!x.empresaDeSeguros ||
      x.estadosRiscoOuCompromisso.all (fun c => respostaVigente C c t == some true)) &&
    x.estadoSucursal.all (fun c => (respostaVigente C c t).isSome)

/-- Source: Lei 147/2015 [anexo] art. 179 n.ºs 1 a 4 (vigor 1900-01-01). Transferee with head office in Portugal: the ASF may
authorise if it finds that the transferee covers its solvency capital requirement after the transfer, the authorities of
the risks or commitment agree (insurers), and that of the branch was consulted. -/
def podeAutorizar179 (C : Cal) (x : Transferencia) (t : Date) : Bool :=
  decide (x.scr ≤ x.fundosElegiveis) && autoridadesOk C x t

/-- Source: Lei 147/2015 [anexo] art. 180 n.ºs 1 a 4 (vigor 1900-01-01). Transferee established in another Member State: the
solvency must be certified by the authorities of its home Member State (`certificado`). `certificadoTacito` chooses the
reading in which the silence rule of n.º 4 also covers the certificate. -/
def podeAutorizar180 (C : Cal) (certificadoTacito : Bool) (x : Transferencia)
    (certificado : Consulta) (t : Date) : Bool :=
  (if certificadoTacito then respostaVigente C certificado t == some true
   else certificado.resposta.any (fun p => p.2 && decide (p.1 ≤ t))) && autoridadesOk C x t

/-- Once the three months are over, a refusal sent late has no effect: the agreement is already deemed given. -/
theorem recusa_tardia_ineficaz (C : Cal) (rec d t : Date) (fav : Bool)
    (hd : prazoFindo C rec 3 d = true) (ht : prazoFindo C rec 3 t = true) :
    respostaVigente C ⟨rec, some (d, fav)⟩ t = some true := by
  rw [prazoFindo_iff] at hd
  have hd' : noPrazo C rec 3 d = false := by simpa using hd
  simp [respostaVigente, noPrazoDesde, hd', ht]

/-- The two readings of 180.º n.º 4 part when the home authority stays silent: after three months one allows the transfer
without any certificate of solvency, the other never does. -/
theorem certificado_tacito_leituras (C : Cal) (x : Transferencia) (rec t : Date)
    (ht : prazoFindo C rec 3 t = true) (ha : autoridadesOk C x t = true) :
    podeAutorizar180 C true x ⟨rec, none⟩ t = true ∧
      podeAutorizar180 C false x ⟨rec, none⟩ t = false := by
  simp [podeAutorizar180, respostaVigente, ht, ha]

/-- An authorised transfer (by the ASF or by the authorities of another home Member State) and its publication on the
website of the ASF (181.º). -/
structure Autorizada where
  /-- Risks situated in Portugal, or Portugal is the Member State of the commitment. -/
  contratosPortugal : Bool
  autorizacao : Date
  publicacao : Option Date

/-- Source: Lei 147/2015 [anexo] art. 182 n.º 2 (vigor 1900-01-01). Policyholders and insured persons of the contracts linked
to Portugal may terminate them within one month counted from the publication. -/
def podeResolver182 (a : Autorizada) (t : Date) : Bool :=
  a.contratosPortugal && a.publicacao.any (fun p => decide (p ≤ t) && emMeses p 1 t)

/-- Source: Lei 147/2015 [anexo] art. 182 n.ºs 1, 2 (vigor 1900-01-01). Literal reading: the transfer is opposable from its
authorisation, except during the month of n.º 2 ("prazo durante o qual a transferência não lhes é oponível"). -/
def oponivel182 (a : Autorizada) (t : Date) : Bool := decide (a.autorizacao ≤ t) && !podeResolver182 a t

/-- Source: Lei 147/2015 [anexo] art. 182 n.ºs 1, 2 (vigor 1900-01-01). Purposive reading: for the contracts linked to
Portugal, the transfer becomes opposable only when the month of n.º 2 is over. -/
def oponivel182Finalista (a : Autorizada) (t : Date) : Bool :=
  decide (a.autorizacao ≤ t) && (!a.contratosPortugal || a.publicacao.any (fun p => decorridos p 1 t))

/-- Finding that depends on the reading of 182.º. The readings differ exactly from the authorisation
until the publication: in that time the literal text makes the transfer opposable to persons who
cannot yet terminate. No defect in the purposive one. -/
theorem oponivel_antes_da_publicacao (a : Autorizada) (t : Date) :
    (oponivel182 a t = true ∧ oponivel182Finalista a t = false) ↔
      (a.contratosPortugal = true ∧ a.autorizacao ≤ t ∧ ocorreu a.publicacao t = false ∧
        a.publicacao.any (fun p => decorridos p 1 t) = false) := by
  obtain ⟨c, s, p⟩ := a
  cases p with
  | none => cases c <;> simp [oponivel182, oponivel182Finalista, podeResolver182, ocorreu]
  | some p =>
    have e := decorridos_iff p 1 t
    cases c <;> simp [oponivel182, oponivel182Finalista, podeResolver182, ocorreu, e]
    by_cases h1 : s ≤ t <;> by_cases h2 : p ≤ t <;> cases h3 : emMeses p 1 t <;> simp [h1, h2]

/-- Example of the literal reading. Authorised on 1 March, published on 1 June 2026: opposable on
15 April, not on 15 June, and again on 15 July. -/
theorem oponibilidade_intermitente :
    let a : Autorizada := ⟨true, ⟨2026, 3, 1⟩, some ⟨2026, 6, 1⟩⟩
    oponivel182 a ⟨2026, 4, 15⟩ = true ∧ oponivel182 a ⟨2026, 6, 15⟩ = false ∧ oponivel182 a ⟨2026, 7, 15⟩ = true := by
  decide

/-! ## Arts. 184.º to 187.º: branch of a Portuguese insurer in another Member State -/

/-- The well-founded doubts of the ASF. -/
structure Duvidas where
  governacao : Bool
  situacaoFinanceira : Bool
  /-- A plan under 306.º n.º 2 and 307.º n.º 2 was requested. -/
  planoSolicitado : Bool
  /-- The ASF considers that the rights of policyholders, insured persons and beneficiaries are still at risk. -/
  direitosEmRisco : Bool
  /-- Fitness, propriety, availability and independence of the general agent (67.º to 70.º). -/
  mandatarioGeral : Bool

/-- Source: Lei 147/2015 [anexo] art. 185 n.º 1 (vigor 1900-01-01). The ASF does not make the communication when it has
well-founded doubts on governance, the financial situation (in particular while a requested recovery or financing plan
leaves the rights of the insured at risk) or the general agent. -/
def recusa185 (d : Duvidas) : Bool :=
  d.governacao || d.situacaoFinanceira || (d.planoSolicitado && d.direitosEmRisco) || d.mandatarioGeral

/-- Source: Lei 147/2015 [anexo] art. 184 n.º 1, art. 185 n.º 1, art. 13 (vigor 1900-01-01). A
communication to the host authority on day `com` is regular when there is no ground for refusal, it
is made within three months of receipt of the elements of 183.º, and it certifies that both capital
requirements are met. -/
def comunicacaoRegular184 (C : Cal) (d : Duvidas) (rececao com : Date)
    (cumpreSCR cumpreMCR : Bool) : Bool :=
  !recusa185 d && noPrazoDesde C rececao 3 com && cumpreSCR && cumpreMCR

/-- Source: Lei 147/2015 [anexo] art. 185 n.ºs 1, 2, art. 13 (vigor 1900-01-01). A refusal is
regular when a ground exists, it is reasoned, and it is notified within three months of receipt of
the elements. -/
def recusaRegular185 (C : Cal) (d : Duvidas) (rececao notificacao : Date)
    (fundamentada : Bool) : Bool :=
  recusa185 d && noPrazoDesde C rececao 3 notificacao && fundamentada

/-- Source: Lei 147/2015 [anexo] art. 185 n.º 3, art. 13 (vigor 1900-01-01). An appeal lies against
the refusal, and against the omission of the communication, here once the three months of 184.º n.º
1 are over without it. -/
def cabeRecurso185 (C : Cal) (recusada : Bool) (rececao : Date) (comunicacao : Option Date)
    (t : Date) : Bool :=
  recusada || (prazoFindo C rececao 3 t && !ocorreu comunicacao t)

/-- Source: Lei 147/2015 [anexo] art. 184 n.º 3, art. 13 (vigor 1900-01-01). The ASF passes on to
the insurer the conditions of general interest if the host authority informs it of them within two
months of *receiving* the communication. -/
def condicoesTempestivas184 (C : Cal) (rececaoPeloAcolhimento informacao : Date) : Bool :=
  noPrazoDesde C rececaoPeloAcolhimento 2 informacao

/-- Source: Lei 147/2015 [anexo] art. 186, art. 13 (vigor 1900-01-01). The branch may start from a)
the receipt by the ASF of the conditions, b) the receipt by the insurer of the information that
there are none, or c) without either, once two months from the communication of 184.º n.º 1 are
over. Without that communication it may not start. -/
def podeIniciar186 (C : Cal)
    (comunicacao condicoesRecebidasASF semCondicoesRecebidaEmpresa : Option Date)
    (t : Date) : Bool :=
  comunicacao.any fun c =>
    ocorreu condicoesRecebidasASF t || ocorreu semCondicoesRecebidaEmpresa t || prazoFindo C c 2 t

/-- Finding that depends on the reading (184.º n.º 3 against 186.º c)). With the period of 186.º
c) counted from the sending, on every day `t` after its end and not after the end of the period
counted from the receipt the branch may already start, while the host authority, which has
received the communication, may still validly send the conditions. No defect if both periods run
from the receipt. -/
theorem inicio_com_prazo_do_acolhimento_em_curso (C : Cal) (com rec t : Date) (hr : rec ≤ t)
    (h1 : fimMeses C com 2 < t.toDays) (h2 : t.toDays ≤ fimMeses C rec 2) :
    podeIniciar186 C (some com) none none t = true ∧
      condicoesTempestivas184 C rec t = true := by
  simp [podeIniciar186, prazoFindo, condicoesTempestivas184, noPrazoDesde, noPrazo, hr, h1, h2]

/-- Such days exist: sent on 2 March 2026 and received on the 6th, the first period ends on Monday 4
May (2 May is a Saturday) and the second on the 6th. -/
theorem acolhimento_em_curso_exemplo :
    podeIniciar186 pt (some ⟨2026, 3, 2⟩) none none ⟨2026, 5, 5⟩ = true ∧
      condicoesTempestivas184 pt ⟨2026, 3, 6⟩ ⟨2026, 5, 5⟩ = true := by
  decide +kernel

/-- Items of 183.º: a) Member State, b) programme of activities, c) address, d) general agent, e) membership of the
national bureau and guarantee fund. -/
inductive Elemento183 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Who must be notified of a change. -/
inductive Destinatario | asf | autoridadeAcolhimento | autoridadeOrigem
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. The change of day
`alteracao` was notified in writing to every addressee at least one month before. -/
def notificada (dest : List Destinatario) (notificacao : Destinatario → Option Date) (alteracao : Date) : Bool :=
  dest.all fun x => (notificacao x).any (fun n => decide (n ≤ mesesAntes alteracao 1))

/-- Notice on 31 January for a change on 28 February: the last day was 28 January. -/
example : notificada [.asf] (fun _ => some ⟨2026, 1, 31⟩) ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 147/2015 [anexo] art. 187 (vigor 1900-01-01). Addressees of a change by an insurer with a branch in another
Member State: items b) to d) go to the ASF and to the host authority. -/
def destinatarios187 : Elemento183 → List Destinatario
  | .b | .c | .d => [.asf, .autoridadeAcolhimento]
  | .a | .e => []

/-- Source: Lei 147/2015 [anexo] art. 187 (vigor 1900-01-01). The insurer gives written notice at least one month before
the change. -/
def alteracaoRegular187 (x : Elemento183) (notificacao : Destinatario → Option Date) (alteracao : Date) : Bool :=
  notificada (destinatarios187 x) notificacao alteracao

/-! ## Art. 192.º: branch of a Portuguese reinsurer in another Member State -/

/-- Source: Lei 147/2015 [anexo] art. 192 n.ºs 1, 2 (vigor 1900-01-01). Items the reinsurer must notify to the ASF (a) to d)),
and whether the ASF passes them on to the host authority (a), c) and d)). -/
def elementos192 : Elemento183 → Bool × Bool
  | .a | .c | .d => (true, true)
  | .b => (true, false)
  | .e => (false, false)

/-- Source: Lei 147/2015 [anexo] art. 192 n.ºs 2, 4, art. 13 (vigor 1900-01-01). The communication
to the host authority is regular without a ground of 185.º n.º 1 and within one month of receipt of
the elements. -/
def comunicacaoRegular192 (C : Cal) (d : Duvidas) (rececao com : Date) : Bool :=
  !recusa185 d && noPrazoDesde C rececao 1 com

/-- Source: Lei 147/2015 [anexo] art. 192 n.º 4, art. 13 (vigor 1900-01-01). The refusal rests on a
ground of 185.º n.º 1, is reasoned, and is notified within three months of receipt of the
elements. -/
def recusaRegular192 (C : Cal) (d : Duvidas) (rececao notificacao : Date)
    (fundamentada : Bool) : Bool :=
  recusa185 d && noPrazoDesde C rececao 3 notificacao && fundamentada

/-- Source: Lei 147/2015 [anexo] art. 192 n.ºs 3, 5 (vigor 1900-01-01). The branch may start once the reinsurer has received
the information of n.º 3, that the ASF made the communication; no period replaces it. -/
def podeIniciar192 (informacaoRecebida : Option Date) (t : Date) : Bool := ocorreu informacaoRecebida t

/-- Source: Lei 147/2015 [anexo] art. 192 n.º 6 (vigor 1900-01-01). Addressees of a change by the reinsurer: the ASF for a)
to d), and also the host authority for the items communicated to it. -/
def destinatarios192 (x : Elemento183) : List Destinatario :=
  (if (elementos192 x).1 then [.asf] else []) ++ (if (elementos192 x).2 then [.autoridadeAcolhimento] else [])

/-- Source: Lei 147/2015 [anexo] art. 192 n.º 6 (vigor 1900-01-01). The reinsurer gives written notice at least one month
before the change. -/
def alteracaoRegular192 (x : Elemento183) (notificacao : Destinatario → Option Date) (alteracao : Date) : Bool :=
  notificada (destinatarios192 x) notificacao alteracao

/-- After the month for the communication, a reasoned refusal is still in time until the end of the
three months: the silence of the ASF in between does not tell the reinsurer which of the two it will
be. The first period always ends earlier (`fimMeses_lt`). -/
theorem silencio192 (C : Cal) (hC : ∀ e, roll C.opn e ≤ e + 25) (d : Duvidas) (rececao t : Date)
    (hy : 1 ≤ rececao.y) (hr : rececao ≤ t) (h : recusa185 d = true)
    (ht : t.toDays = fimMeses C rececao 3) :
    prazoFindo C rececao 1 t = true ∧ recusaRegular192 C d rececao t true = true := by
  have h1 := fimMeses_lt C hC rececao rececao 1 3 hy (by omega)
  simp [prazoFindo, recusaRegular192, noPrazoDesde, noPrazo, hr, h, ht, h1]

/-! ## Arts. 196.º, 197.º: branch outside the Union -/

/-- Source: Lei 147/2015 [anexo] art. 196 n.ºs 1, 2, art. 13 (vigor 1900-01-01). A decision on a
branch or other representation outside the Union is regular when it is reasoned, notified within
three months of receipt of the elements of 195.º, and does not authorise in a situation of 185.º n.º
1. -/
def decisaoRegular196 (C : Cal) (d : Duvidas) (rececao notificacao : Date)
    (autoriza fundamentada : Bool) : Bool :=
  noPrazoDesde C rececao 3 notificacao && fundamentada && !(autoriza && recusa185 d)

/-- Source: Lei 147/2015 [anexo] art. 197 (vigor 1900-01-01). Changes of items b) to d) are notified to the ASF only. -/
def destinatarios197 : Elemento183 → List Destinatario
  | .b | .c | .d => [.asf]
  | .a | .e => []

/-- Source: Lei 147/2015 [anexo] art. 197 (vigor 1900-01-01). Written notice to the ASF at least one month before the
change. -/
def alteracaoRegular197 (x : Elemento183) (notificacao : Destinatario → Option Date) (alteracao : Date) : Bool :=
  notificada (destinatarios197 x) notificacao alteracao

/-! ## Arts. 200.º to 202.º: branch in Portugal of an insurer of another Member State -/

/-- Source: Lei 147/2015 [anexo] art. 200 n.º 1, art. 13 (vigor 1900-01-01). The ASF informs the
home authority of the conditions of general interest within two months of receiving its
communication. -/
def informacaoRegular200 (C : Cal) (rececaoPelaASF informacao : Date) : Bool :=
  noPrazoDesde C rececaoPelaASF 2 informacao

/-- Source: Lei 147/2015 [anexo] art. 200 n.º 3 (vigor 1900-01-01). Conditions of general interest: always those of chapter IV
of title III and its regulations, besides those made public by the ASF by regulation. -/
def condicaoInteresseGeral200 (capituloIVTituloIIIOuRegulamentacao divulgadaPorNormaRegulamentar : Bool) : Bool :=
  capituloIVTituloIIIOuRegulamentacao || divulgadaPorNormaRegulamentar

/-- Source: Lei 147/2015 [anexo] art. 201, art. 13 (vigor 1900-01-01). The branch may start from a)
the receipt by the home authority of the information of 200.º n.º 1, or b) without it, once two
months from the receipt of the communication by the ASF are over. -/
def podeIniciar201 (C : Cal) (rececaoPelaASF informacaoRecebidaOrigem : Option Date)
    (t : Date) : Bool :=
  rececaoPelaASF.any fun r => ocorreu informacaoRecebidaOrigem t || prazoFindo C r 2 t

/-- Unlike under 186.º c), without the information the branch can never start while the host authority (here the ASF) may
still send it in time. -/
theorem inicio201_respeita_prazo (C : Cal) (rec t : Date)
    (h : podeIniciar201 C (some rec) none t = true) : informacaoRegular200 C rec t = false := by
  simp only [podeIniciar201, ocorreu, Option.any_some, Bool.false_or, prazoFindo_iff] at h
  have h' : noPrazo C rec 2 t = false := by simpa using h
  simp [informacaoRegular200, noPrazoDesde, h']

/-- Source: Lei 147/2015 [anexo] art. 202 (vigor 1900-01-01). A change of the elements communicated by the home authority is
notified in writing to that authority and to the ASF at least one month before. -/
def alteracaoRegular202 (notificacao : Destinatario → Option Date) (alteracao : Date) : Bool :=
  notificada [.autoridadeOrigem, .asf] notificacao alteracao

/-! ## Arts. 215.º, 216.º, 218.º, 219.º: branch in Portugal of a third-country undertaking -/

/-- Kind of undertaking, for the absolute lower limit of the minimum capital requirement. -/
inductive Empresa
  | seguros (p : Perfil)
  | resseguros (cativa : Bool)

/-- Base amounts in cents of 147.º n.º 3 (before the five-yearly revision of 17.º): 2 500 000 € or 3 700 000 € for non-life,
3 700 000 € for life, their sum for both, 3 600 000 € for reinsurers and 1 200 000 € for captive ones. -/
def limite147 : Empresa → Nat
  | .seguros p => pisoMCR p
  | .resseguros cativa => if cativa then 120000000 else pisoResseguro

/-- Source: Lei 147/2015 [anexo] art. 215 n.º 1 e) (vigor 1900-01-01). Assets in Portugal of at least half the absolute lower
limit, and a quarter of it deposited as security. `dispensada`: the deposit is waived under 224.º n.º 1 b). -/
def meios215 (limite ativosEmPortugal caucao : Nat) (dispensada : Bool) : Bool :=
  decide (limite ≤ 2 * ativosEmPortugal) && (dispensada || decide (limite ≤ 4 * caucao))

/-- An application of a third-country undertaking to open a branch. Classes of insurance and Member States are numbered. -/
structure Candidatura where
  /-- Day since which its national law allows it to carry on the business. -/
  habilitadaDesde : Date
  objetoExclusivo : Bool
  comprometeContabilidadeERegistos : Bool
  /-- A general agent who meets 222.º is designated. -/
  mandatarioGeral222 : Bool
  limiteInferior : Nat
  ativosEmPortugal : Nat
  caucao : Nat
  caucaoDispensada : Bool
  comprometeSCReMCR : Bool
  /-- An insurer that intends to cover class j) of 8.º, other than the liability of the carrier. -/
  cobreRCAutomovel : Bool
  outrosEstadosMembros : List Nat
  estadosComRepresentante : List Nat
  programaAtividades217 : Bool
  governacao63a80 : Bool
  /-- Classes and types requested, and those authorised in the country of the head office. -/
  ramosPedidos : List Nat
  ramosAutorizadosNaSede : List Nat
  exerceVida : Bool
  exerceNaoVida : Bool
  /-- The undertaking is in the situation of 89.º n.º 1 (authorised for both life and non-life). -/
  cumulacao89 : Bool

/-- Source: Lei 147/2015 [anexo] art. 215 n.º 1 g) (vigor 1900-01-01). An insurer that intends to cover motor liability
designates a claims representative in each of the other Member States. -/
def representantes215 (c : Candidatura) : Bool :=
  !c.cobreRCAutomovel || c.outrosEstadosMembros.all (fun s => c.estadosComRepresentante.contains s)

/-- Source: Lei 147/2015 [anexo] art. 215 n.º 2 (vigor 1900-01-01). Only classes authorised in the country of the head office,
and not life and non-life at the same time, without prejudice to 89.º n.º 1. -/
def ramosAdmissiveis215 (c : Candidatura) : Bool :=
  c.ramosPedidos.all (fun r => c.ramosAutorizadosNaSede.contains r) &&
    (!(c.exerceVida && c.exerceNaoVida) || c.cumulacao89)

/-- Source: Lei 147/2015 [anexo] art. 215 n.ºs 1, 2 (vigor 1900-01-01). The authorisation may be granted on day `t` only if all
conditions a) to i) are met, among them more than five years of activity, and the classes are admissible. -/
def podeAutorizar215 (c : Candidatura) (t : Date) : Bool :=
  decorridos c.habilitadaDesde 60 t && c.objetoExclusivo && c.comprometeContabilidadeERegistos &&
    c.mandatarioGeral222 && meios215 c.limiteInferior c.ativosEmPortugal c.caucao c.caucaoDispensada &&
    c.comprometeSCReMCR && representantes215 c && c.programaAtividades217 && c.governacao63a80 &&
    ramosAdmissiveis215 c

/-- The documents that come with the application. -/
structure Instrucao where
  exposicaoRazoes : Bool
  memoriaInternacional : Bool
  estatutos : Bool
  identificacaoMandatario : Bool
  /-- Number of most recent financial years, without gaps, for which the statements and accounts are attached. -/
  exerciciosComContas : Nat
  /-- Day of issue of the certificate of the authority of the head office. -/
  certificadoEmitido : Option Date
  /-- The certificate attests the legal constitution and operation, and the authorised classes and types. -/
  certificadoCompleto : Bool
  descricaoGovernacao : Bool
  /-- Name and address of the claims representative, who meets the law of compulsory motor insurance. -/
  representanteSinistros : Bool
  programaAtividades : Bool
  parecerAtuario : Bool

/-- Source: Lei 147/2015 [anexo] art. 216 n.ºs 1, 2 (vigor 1900-01-01). The application of day `pedido` is complete: all the
documents, accounts of the last three years, a certificate issued less than three months before, and the claims
representative when 215.º n.º 1 g) requires one. -/
def instruido216 (cobreRCAutomovel : Bool) (i : Instrucao) (pedido : Date) : Bool :=
  i.exposicaoRazoes && i.memoriaInternacional && i.estatutos && i.identificacaoMandatario &&
    decide (3 ≤ i.exerciciosComContas) &&
    i.certificadoEmitido.any (fun e => decide (e ≤ pedido) && decide (pedido < addMonths e 3)) && i.certificadoCompleto &&
    i.descricaoGovernacao && (!cobreRCAutomovel || i.representanteSinistros) && i.programaAtividades && i.parecerAtuario

/-- State of the file under 218.º n.º 1. -/
inductive EstadoProcesso
  /-- In order since the given day. -/
  | conforme (desde : Date)
  | pendente
  /-- Lapsed and archived. -/
  | caducado
  deriving DecidableEq

/-- Source: Lei 147/2015 [anexo] art. 218 n.º 1, art. 13 (vigor 1900-01-01). A file that does not
meet 216.º and 217.º is put right within one month of the information given by the ASF to the
representative; otherwise it lapses and is archived when the month ends.

A file put right before the information was given does not lapse: the text gives the month «para as
suprir, sob pena de caducidade», and nothing is left to put right. -/
def estado218 (C : Cal) (rececao : Date) (conformeInicial : Bool)
    (informacao suprimento : Option Date) (t : Date) : EstadoProcesso :=
  if conformeInicial then .conforme rececao else
  match informacao with
  | none => .pendente
  | some i =>
    match suprimento with
    | some s =>
      if noPrazo C i 1 s ∧ s ≤ t then .conforme s
      else if noPrazo C i 1 t then .pendente else .caducado
    | none => if noPrazo C i 1 t then .pendente else .caducado

/-- Source: Lei 147/2015 [anexo] art. 218 n.º 3, art. 13 (vigor 1900-01-01). Last day (day number)
for the decision of the ASF: three months from the day on which the file is correct and complete
(the elements asked under n.º 2 included). -/
def limite218 (C : Cal) (instrucaoCompleta : Date) : Nat := fimMeses C instrucaoCompleta 3

/-- Source: Lei 147/2015 [anexo] art. 219 n.º 1, art. 13 (vigor 1900-01-01). Last day (day number)
to notify the decision: six months from receipt of the application or, if additional information was
asked, from receipt of that information, but never later than 12 months from the initial filing. -/
def limite219 (C : Cal) (entrega : Date) (complementares : Option Date) : Nat :=
  min (fimMeses C (complementares.getD entrega) 6) (fimMeses C entrega 12)

/-- Source: Lei 147/2015 [anexo] art. 219 n.º 2, art. 13 (vigor 1900-01-01). Tacit refusal is
presumed on day `t` (day number) when the period of n.º 1 is over and no decision was notified
from the filing to its end, even if more information was asked for in between. -/
def indeferimentoTacito219 (C : Cal) (entrega : Date) (complementares notificacao : Option Date)
    (t : Nat) : Bool :=
  decide (limite219 C entrega complementares < t) &&
    !notificacao.any fun d => decide (entrega ≤ d) &&
      decide (d.toDays ≤ limite219 C entrega complementares)

/-- A notification of 2025 is not the decision on an application of 10 March 2026. -/
theorem decisao_anterior_ao_pedido_nao_conta :
    indeferimentoTacito219 pt ⟨2026, 3, 10⟩ none (some ⟨2025, 3, 10⟩)
        (Date.mk 2026 10 1).toDays = true ∧
      indeferimentoTacito219 pt ⟨2026, 3, 10⟩ none (some ⟨2026, 3, 10⟩)
        (Date.mk 2026 10 1).toDays = false := by
  decide +kernel

/-- If the information that completes the file arrives in the eleventh calendar month after filing
or later, the refusal is presumed while the ASF is still within the three months of 218.º n.º 3
(here, on their last day), on a calendar where the ASF is never closed for 26 days in a row. -/
theorem presuncao_antes_do_fim_218 (C : Cal) (hC : ∀ e, roll C.opn e ≤ e + 25) (entrega c : Date)
    (hy : 1 ≤ entrega.y) (h : monthIndex entrega + 11 ≤ monthIndex c) :
    indeferimentoTacito219 C entrega (some c) none (limite218 C c) = true := by
  have h1 : fimMeses C entrega 12 < fimMeses C c 3 := fimMeses_lt C hC entrega c 12 3 hy (by omega)
  have h2 : limite219 C entrega (some c) ≤ fimMeses C entrega 12 := Nat.min_le_right _ _
  have h3 : limite219 C entrega (some c) < fimMeses C c 3 := Nat.lt_of_le_of_lt h2 h1
  simp [indeferimentoTacito219, limite218, h3]

/-- In the tenth month it can fail: filed on 31 January 2026 and completed on 1 November, both
periods end on Monday 1 February 2027, since 31 January is a Sunday. -/
theorem presuncao_decimo_mes_mesmo_dia :
    limite219 pt ⟨2026, 1, 31⟩ (some ⟨2026, 11, 1⟩) = limite218 pt ⟨2026, 11, 1⟩ := by
  decide +kernel

end Law.Acts.Lei_147_2015.P003
