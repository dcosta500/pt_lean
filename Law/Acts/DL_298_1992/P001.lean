import Law.Common
import Law.Prazos.Counting

/-!
# DL 298/1992 (RGICSF), part 1: access to the activity of credit institutions, governance, branches abroad

## Articles formalized
Approving decree: 3 (transitional rules). Regime Geral: 1-A (large investment firms as credit institutions), 13-A
(attribution of voting rights), 13-C (limits on voting rights in the articles of association), 17 (content of the
application), 19 (decision), 21 (caducity), 21-A and 23-B (special authorization and revocation of investment firms),
22 (revocation), 29-A and 29-B (CMVM and ASF), 30-B (assessment by the Banco de Portugal, "BdP"), 31-A (independence),
32-A (provisional suspension), 33 (accumulation of posts), 34 (changes to the articles), 35-A (voluntary dissolution),
35-E, 35-F, 35-G (financial holding companies), 37, 40, 42 (branches abroad).

## Modelling choices and readings
* Periods in months or years run between calendar dates with `Law.Prazos.addMonths`; periods in days use consecutive day
  numbers (12.º-A n.º 1: "contínuos"), periods in business days use `Law.Prazos.addC` over a
  calendar. The interruption of 30-day and one-month BdP periods (12.º-A n.ºs 2-3) is modelled in
  `Law.Financeiro.RGICSF`; here it appears as the `suspensao` input of 33 n.º 11, 34 n.º 2 and 40
  n.º 2 (the one-month period). It is not applied to the 30 days of 32-A n.º 3 d): they run «sem
  que seja instaurado procedimento», and 12.º-A n.º 2 speaks of information needed «à instrução do
  respetivo procedimento». To the letter they may also be a period for the exercise of a power of
  the BdP, and then a request for information would interrupt them. The 60 days of 12.º-A n.º 3
  limit how long they can take only if «interrompem-se» is read as a suspension; if the count
  restarts, there is no limit (`Law.Financeiro.RGICSF`, `prazo12A_interrupcao_ilimitado`).
* The end of a period for an act moves from a Sunday or holiday to the next open day (`fimPrazo`,
  Código Civil 279 e)), for any calendar `C`; stopped days are added first. This includes the «nunca
  depois de decorridos 12 meses» of 19 n.º 1, which n.º 2 calls one of the «prazos referidos no
  número anterior», and the two months of 35-F n.º 3 as the limit of n.º 8.
* What is not a period for an act does not move: the three or five years for which a holding above
  25 % can be kept (3 n.º 3), the periods of five years of 13-C, the six months without activity of
  22 n.º 1 d), and the minimum notices (33 n.º 11, 35-A n.º 1, 40 n.º 1, 42 n.º 6). A notice in
  months counts back from the change (`mesesAntes`). The 30 days of 33 n.º 11 are also the period
  for the BdP to decide («na falta de decisão dentro desse prazo»), and only as such do they move.
* 32-A n.º 3 d): the suspension ends «Pelo decurso de 30 dias», read as a duration, so the 30th day
  does not move. If they were a period for opening the procedure, it would.
* The 15 days of 40 n.º 2 are counted as 15, because art. 12-A n.º 1 makes the periods of this act
  continuous, with no exception for this one. In the other reading, Código Civil 279 d) applies,
  «quinze dias» are two weeks, and the period ends one day earlier.
* Facts left to judgment are `Bool` inputs. "Pode" is encoded as what is open to the authority, not as a result.
* Decree 3 n.º 3: "daquela data" is read as the date of publication, the only date the paragraph mentions.
* 1-A: each group company has its own total assets and its contribution to the consolidated total. n.º 3 (branches in the
  Union of a third-country group) is expressly limited to 1-A n.º 2 b) and c); for 21-A the reading is a parameter.
* 13-A i): attribution in one further step, from a person named in a) to h) to the votes attributable to that person
  under a) to h). Longer chains are not included, because i) refers only to the "alíneas anteriores".
* 13-A n.º 2 excludes the votes «para efeitos do disposto na alínea b)». It is also applied when
  control is the first step of i): otherwise the votes that the manager casts for a fund would reach
  the controlling company through i), and 13-B n.º 8 makes that depend on a declaration of the BdP.
* 13-A n.º 6 b): the limit used is the three trading days of 16.º-A n.º 1 b) of the Código dos
  Valores Mobiliários (see Findings).
* 17 n.º 5: the waiver is given for each of the items a) to d) of n.º 4.
* 13-C: "cada período de cinco anos" is read as successive fixed periods and, for comparison, as at most five years
  between resolutions.
* 19 and 35-E: when several items of information were requested, the relevant date is that of the last one received.
  While any is missing, only the overall limit applies (12 months in 19, the six of n.º 1 in 35-E).
* 21-A n.º 1 b): «individualmente têm um total de ativos inferior a 30 mil milhões de euros» is
  tested month by month (`eventoB`) or, as «calculados como média» also allows, on the average of
  each company (`eventoBMediaPorEmpresa`). The other definitions of 21-A use the first reading; with
  constant figures the two agree.
* An act that answers a request, or ends a suspension, counts only from the day of the request or of
  the suspension on. A procedure already open when a suspension starts does count (32-A n.º 3 d)).
  The joint decision of 35-F n.º 3 is not an answer to a request: one taken before the assessment
  is received counts as an agreement.
* 21: the text does not say when the 12 months start; the start is an input.
* 22 n.º 5: the BdP can waive liquidation only if every ground invoked is that of d) or i).
* 23-B n.º 1 b): "limiares" is read both as covering the group threshold of 1-A n.º 2 b) and as a test of the firm's own
  assets only; the average is taken over the whole five years.
* 33 n.º 4: a set of posts counted as one is executive if it contains an executive post. Whether the supervision perimeter
  and the qualified holdings form one set or two is left as two readings.

## Findings
* 13-A n.º 6 b) (outdated reference): for «ciclo curto e habitual de liquidação» it applies «o
  disposto no n.º 2 do artigo 16.º-A» of the Código dos Valores Mobiliários. That paragraph is now
  about something else: «A participação referida nas alíneas d) e e) do número anterior é calculada
  de acordo com legislação da União Europeia sobre participações qualificadas.» The cycle is in
  n.º 1 b): «cuja duração máxima é três dias de negociação a contar da operação». The other
  reference, to 18.º n.º 1 (trading days), is right.
* 13-A n.º 6 d) (`criadorMercado_mais_votos_menos_participacao`): depends on the reading. The count
  leaves out the market-making stakes «que atinjam ou ultrapassem 5 % dos direitos de voto
  correspondentes ao capital social».
  - only those stakes are left out, so a smaller one counts in full: with 6 % of other votes, 4 %
    held as market maker makes a qualified holding of 10 %, while 5 % does not;
  - a rule that leaves out the larger stake leaves out, a fortiori, the smaller one held on the same
    terms (no part in the management). No defect.
* 21-A n.º 1 (`art21A_alinea_c_sem_evento`, `art21A_alinea_c_exemplo`): a firm that is a credit
  institution only by the decision of 1-A n.º 2 c) need not ever meet event a) or b), and then no
  date is set for its application. It depends on:
  - the reading of b). Tested month by month, neither event ever occurs for such a firm. On the
    average of each company, b) can occur when the figures vary
    (`art21A_alinea_c_evento_pela_media`); with constant figures it does not either;
  - the two events being exhaustive, as "o primeiro dos seguintes eventos" suggests;
  - the supervisor's decision not itself fixing a date.

  Whether n.º 2 ("nas situações previstas no número anterior") lets such a firm go on meanwhile is
  open: it does if the "situation" is being a firm referred to in n.º 1, not if it is the
  occurrence of an event. The transitional rule of DL 109-H/2021, 17.º does not fill the gap: it
  concerns firms already active on 24 December 2019.

## Other properties
`art3_n4_n5_mesma_sancao`, `art13C_leituras`, `art23B_leituras`, `art33_peso_executivo`, `art33_leituras`,
`dissolucao_tacita_ate_ao_dia_aberto`, `art21A_alinea_b_leituras`,
`art21A_alinea_c_evento_pela_media`,
`carteira_gerida_com_independencia`, `indeferimento_com_informacoes_em_falta`,
`atos_anteriores_nao_contam`.

## Left out
1-A: composition of the "colégio de supervisão". 17 n.º 3: the technical criteria of the articles cited. 22 n.º 4: the
procedure of 145.º-AI and 145.º-AJ. 30-B n.ºs 6 and 10, 33 n.ºs 2, 8 and 9, 35-F n.º 4, 37 n.º 2: means of assessment,
exchange of information and content of communications. 21-A n.º 3: simplicity of the procedure. 31-A n.º 1: purpose of the
requirement. 35-G n.º 3: reservation of two other diplomas. 32-A n.º 3 d): the duty to notify the start of the procedure.
-/

namespace Law.Acts.DL_298_1992.P001

open Law.Prazos (addMonths addC Cal ccOpen pt roll)

/-- End of a period for an act whose last day is `ultimo` (a day number): that day or, if it is a
Sunday or holiday, the next open day.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazo (C : Cal) (ultimo : Nat) : Nat := roll (ccOpen C) ultimo

/-- The same for a period whose last day is the date `ultimo`.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazoData (C : Cal) (ultimo : Date) : Date := Date.ofDays (fimPrazo C ultimo.toDays)

/-- Date `k` months before `t`: the last day for an act due `k` months ahead of `t`.

Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def mesesAntes (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let ano := total / 12
  let mes := total % 12 + 1
  ⟨ano, mes, min t.d (Date.daysInMonth ano mes)⟩

/-- The earlier of two dates. -/
def maisCedo (a b : Date) : Date := if a ≤ b then a else b

/-- An act was done on or before `limite`. -/
def feitoAte (ato : Option Date) (limite : Date) : Bool :=
  match ato with
  | some d => decide (d ≤ limite)
  | none => false

/-- Same test on day numbers. -/
def feitoAteDia (ato : Option Nat) (limite : Nat) : Bool :=
  match ato with
  | some d => decide (d ≤ limite)
  | none => false

/-- An act was done from `inicio` to `limite`, both included. -/
def feitoEntre (ato : Option Date) (inicio limite : Date) : Bool :=
  match ato with
  | some d => decide (inicio ≤ d) && decide (d ≤ limite)
  | none => false

/-- Same test on day numbers. -/
def feitoEntreDia (ato : Option Nat) (inicio limite : Nat) : Bool :=
  match ato with
  | some d => decide (inicio ≤ d) && decide (d ≤ limite)
  | none => false

/-! ## Approving decree, 3 — transitional rules -/

/-- Date of publication of the decree (Diário da República of 1992-12-31). -/
def publicacao : Date := ⟨1992, 12, 31⟩
/-- Entry into force of the Regime Geral (decree, 2.º). -/
def entradaEmVigor : Date := ⟨1993, 1, 1⟩

/-- Source: DL 298/1992 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Shares must meet 14.º n.º 1 d) (minimum capital,
registered shares) by 31 December 1993: is the institution in breach of the duty to adapt on day `t`? -/
def art3AcoesEmFalta (conformes14d : Bool) (t : Date) : Bool := !conformes14d && decide ((⟨1993, 12, 31⟩ : Date) < t)

/-- A breach of 100.º n.ºs 1 and 3 or 113.º n.ºs 1 and 2 that existed on 1 January 1993 must be
cured within one year of that date; any other breach has no period of grace.

Source: DL 298/1992 [corpo] art. 3 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c), e)
(vigor 1900-01-01). -/
def art3DesconformidadeTolerada (C : Cal) (existiaEm1Jan1993 : Bool) (t : Date) : Bool :=
  existiaEm1Jan1993 && decide (t ≤ fimPrazoData C (addMonths entradaEmVigor 12))

/-- Source: DL 298/1992 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Last day on which a holding above 25 % of the votes
(101.º n.º 1) can be kept: five years from publication if it was held at that date, otherwise the general three years
(counted here from the acquisition, as an uninterrupted holding). -/
def art3LimiteParticipacao (detidaNaPublicacao : Bool) (aquisicao : Date) : Date :=
  if detidaNaPublicacao then addMonths publicacao 60 else addMonths aquisicao 36

/-- The sanctioning law that governs a fact. -/
inductive Lei | nova | anterior
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Facts of 210.º and 211.º committed before the Regime Geral
and already punishable: the new law (201.º to 232.º) applies unless the earlier one is more favourable. `sevNova` and
`sevAnterior` order the two laws by severity in the case. `dos210ou211`: the fact is one of those of 210.º and 211.º.
`none`: the paragraph does not apply. -/
def art3LeiFactosAnteriores (facto : Date) (dos210ou211 jaPunivel : Bool) (sevNova sevAnterior : Nat) :
    Option Lei :=
  if facto < entradaEmVigor ∧ dos210ou211 = true ∧ jaPunivel = true then some (if sevAnterior < sevNova then .anterior else .nova) else none

/-- Source: DL 298/1992 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Proceedings pending on 1 January 1993: the earlier
substantive and procedural law applies unless the new one is more favourable. -/
def art3LeiProcessoPendente (pendenteEm1Jan1993 : Bool) (sevNova sevAnterior : Nat) : Option Lei :=
  if pendenteEm1Jan1993 then some (if sevNova < sevAnterior then .nova else .anterior) else none

/-- Severity of the law chosen. -/
def severidade (sevNova sevAnterior : Nat) : Lei → Nat
  | .nova => sevNova
  | .anterior => sevAnterior

/-- Decree 3 n.ºs 4 and 5 start from opposite laws, and both apply to an earlier punishable fact in a pending case. The
proviso on the more favourable law makes them agree on the severity of the sanction in every case. -/
theorem art3_n4_n5_mesma_sancao (facto : Date) (n a : Nat) (h : facto < entradaEmVigor) :
    (art3LeiFactosAnteriores facto true true n a).map (severidade n a) =
      (art3LeiProcessoPendente true n a).map (severidade n a) := by
  simp only [art3LeiFactosAnteriores, art3LeiProcessoPendente, h, true_and, if_true, Option.map_some]
  congr 1
  split <;> split <;> simp only [severidade] <;> omega

/-! ## 1-A, 21-A and 23-B — investment firms that are credit institutions -/

/-- 30 000 million euros, in cents. -/
def limiar30mM : Cents := 3000000000000

/-- A company of the group. -/
structure Empresa where
  /-- Its own total assets. -/
  ativos : Cents
  /-- What it adds to the consolidated total of the group. -/
  ativosConsolidados : Cents
  /-- Deals on own account, underwrites, or places instruments on a firm commitment basis. -/
  exerceAtividade : Bool

/-- A group, the firm under test being one of `empresas`. -/
structure Grupo where
  empresas : List Empresa
  dePaisTerceiro : Bool := false
  /-- Total assets of each branch of the third-country group authorized in the Union. -/
  sucursaisUE : List Cents := []

/-- Sum of amounts. -/
def soma (l : List Cents) : Cents := l.foldr (· + ·) 0

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 3 (vigor 2022-02-01). Assets of the branches in the Union of a third-country
group, added to the combined total of the group; `conta` is whether the rule applies. -/
def ativosSucursais (conta : Bool) (g : Grupo) : Cents := if conta && g.dePaisTerceiro then soma g.sucursaisUE else 0

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 b) (vigor 2022-02-01). Consolidated assets of the group companies that carry
on one of the activities and individually have less than 30 000 million euros. -/
def totalPequenas (contaSucursais : Bool) (g : Grupo) : Cents :=
  soma ((g.empresas.filter (fun e => e.exerceAtividade && decide (e.ativos < limiar30mM))).map (·.ativosConsolidados))
    + ativosSucursais contaSucursais g

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 c) (vigor 2022-02-01). The same total without the individual ceiling. -/
def totalTodas (g : Grupo) : Cents :=
  soma ((g.empresas.filter (·.exerceAtividade)).map (·.ativosConsolidados)) + ativosSucursais true g

/-- Facts about the firm at one moment. -/
structure Firma where
  recebeDepositosDoPublico : Bool := false
  concedeCreditoContaPropria : Bool := false
  /-- Commodity and emission allowance dealer, collective investment undertaking, or insurance undertaking. -/
  tipoExcluido : Bool := false
  /-- Deals on own account, underwrites, or places instruments on a firm commitment basis. -/
  exerceAtividade : Bool := false
  ativos : Cents
  /-- Its own consolidated assets. -/
  ativosConsolidados : Cents
  grupo : Option Grupo := none
  /-- Decision of the consolidating supervisor, after consulting the college, for the reasons stated in c). -/
  decisaoSupervisorConsolidacao : Bool := false

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 a) (vigor 2022-02-01). -/
def alineaA (f : Firma) : Bool := decide (limiar30mM ≤ f.ativosConsolidados)

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 b), n.º 3 (vigor 2022-02-01). The firm is below the threshold but the small
active companies of its group together reach it. -/
def alineaB (f : Firma) : Bool :=
  decide (f.ativos < limiar30mM) &&
    match f.grupo with
    | some g => decide (limiar30mM ≤ totalPequenas true g)
    | none => false

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 c), n.º 3 (vigor 2022-02-01). The firm is below the threshold, all the active
companies of its group together reach it, and the consolidating supervisor so decides. -/
def alineaC (f : Firma) : Bool :=
  decide (f.ativos < limiar30mM) && f.decisaoSupervisorConsolidacao &&
    match f.grupo with
    | some g => decide (limiar30mM ≤ totalTodas g)
    | none => false

/-- Source: DL 298/1992 [corpo] art. 1-A n.º 2 (vigor 2022-02-01). Credit institution by size and investment activity. -/
def empresaArt1An2 (f : Firma) : Bool := !f.tipoExcluido && f.exerceAtividade && (alineaA f || alineaB f || alineaC f)

/-- Source: DL 298/1992 [corpo] art. 1-A n.ºs 1 and 2 (vigor 2022-02-01). Credit institution: takes repayable funds from the
public and grants credit on own account, or is a firm of n.º 2. -/
def instituicaoDeCredito (f : Firma) : Bool :=
  (f.recebeDepositosDoPublico && f.concedeCreditoContaPropria) || empresaArt1An2 f

/-- Sum of `f` over the `n` consecutive months that start at month `i`. -/
def somaMeses (f : Nat → Cents) (i : Nat) : Nat → Cents
  | 0 => 0
  | n + 1 => somaMeses f i n + f (i + n)

/-- Monthly history of an investment firm. -/
structure Historico where
  /-- Total assets in each month. -/
  ativos : Nat → Cents
  /-- The group in each month, if the firm belongs to one. -/
  grupo : Option (Nat → Grupo) := none

/-- Source: DL 298/1992 [corpo] art. 21-A n.º 1 a) (vigor 2022-02-01). The average of total assets over the 12 months from
month `i` is at least 30 000 million euros (compared as a sum, so without rounding). -/
def eventoA (h : Historico) (i : Nat) : Bool := decide (12 * limiar30mM ≤ somaMeses h.ativos i 12)

/-- Source: DL 298/1992 [corpo] art. 21-A n.º 1 b) (vigor 2022-02-01). The firm's average is below 30 000 million euros but
that of the small active companies of its group is not. `contaSucursais`: whether 1-A n.º 3 is
carried over. Which companies are small is decided month by month; see `eventoBMediaPorEmpresa`. -/
def eventoB (contaSucursais : Bool) (h : Historico) (i : Nat) : Bool :=
  decide (somaMeses h.ativos i 12 < 12 * limiar30mM) &&
    match h.grupo with
    | some g => decide (12 * limiar30mM ≤ somaMeses (fun m => totalPequenas contaSucursais (g m)) i 12)
    | none => false

/-- Monthly figures of one company of the group. -/
structure HistoricoEmpresa where
  ativos : Nat → Cents
  ativosConsolidados : Nat → Cents
  exerceAtividade : Bool

/-- Source: DL 298/1992 [corpo] art. 21-A n.º 1 b) (vigor 2022-02-01), second reading: a company is
small if its own 12-month average is below 30 000 million euros. `ativosFirma`: assets of the firm
under test; `sucursais`: assets of the branches of 1-A n.º 3, if they count. -/
def eventoBMediaPorEmpresa (ativosFirma : Nat → Cents) (empresas : List HistoricoEmpresa)
    (sucursais : Nat → Cents) (i : Nat) : Bool :=
  let pequenas := empresas.filter fun e =>
    e.exerceAtividade && decide (somaMeses e.ativos i 12 < 12 * limiar30mM)
  decide (somaMeses ativosFirma i 12 < 12 * limiar30mM) &&
    decide (12 * limiar30mM ≤
      soma (pequenas.map (somaMeses ·.ativosConsolidados i 12)) + somaMeses sucursais i 12)

/-- The two readings of 21-A n.º 1 b) differ. The firm has 2 000 million; the other company has
31 000 million in the first month and 29 000 million in the next eleven. Month by month it is left
out of the first month, and the average of the group is below the threshold; on its own average the
company is small in the whole period, and the average of the group is above. -/
theorem art21A_alinea_b_leituras :
    let firma : Nat → Cents := fun _ => 200000000000
    let outra : Nat → Cents := fun m => if m = 0 then 3100000000000 else 2900000000000
    let grupo : Nat → Grupo := fun m =>
      { empresas := [⟨firma m, firma m, true⟩, ⟨outra m, outra m, true⟩] }
    eventoB true ⟨firma, some grupo⟩ 0 = false ∧
      eventoBMediaPorEmpresa firma [⟨firma, firma, true⟩, ⟨outra, outra, true⟩] (fun _ => 0) 0 =
        true := by
  decide

/-- Either event of 21-A n.º 1, for the 12 months from month `i`. -/
def evento (contaSucursais : Bool) (h : Historico) (i : Nat) : Bool := eventoA h i || eventoB contaSucursais h i

/-- Source: DL 298/1992 [corpo] art. 21-A n.º 1 (vigor 2022-02-01). A firm of 1-A already authorized as an investment firm
must apply to the BdP at the end of the first 12-month window in which either event occurs; `i` is the first month of that
window. -/
def devePedirAutorizacao (contaSucursais jaAutorizadaEmpresaInvestimento empresaDo1A : Bool) (h : Historico)
    (i : Nat) : Bool :=
  jaAutorizadaEmpresaInvestimento && empresaDo1A && evento contaSucursais h i &&
    (List.range i).all (fun j => !evento contaSucursais h j)

/-- Source: DL 298/1992 [corpo] art. 21-A n.º 2 (vigor 2022-02-01). Once in a situation of n.º 1, the firm can go on with an
activity inside its existing authorization until it obtains the new one. -/
def podeContinuarAtividade (situacaoDoN1 dentroDaAutorizacao novaAutorizacaoObtida : Bool) : Bool :=
  situacaoDoN1 && dentroDaAutorizacao && !novaAutorizacaoObtida

/-- Source: DL 298/1992 [corpo] art. 21-A n.ºs 4 and 5; art. 23-B n.º 3 (vigor 2022-02-01). The authorization as investment
firm is suspended when the one of 21-A is granted, and the suspension ends if the latter is revoked under 23-B. -/
def autorizacaoInvestimentoSuspensa (concedida21A revogada23B : Bool) : Bool := concedida21A && !revogada23B

theorem somaMeses_lt (f : Nat → Cents) (L : Cents) (i : Nat) (h : ∀ m, f m < L) :
    ∀ n : Nat, somaMeses f i (n + 1) < (n + 1 : Nat) * L := by
  intro n
  induction n with
  | zero => have := h i; simp [somaMeses]; exact this
  | succ n ih =>
    have h1 := h (i + (n + 1))
    have e : somaMeses f i (n + 1 + 1) = somaMeses f i (n + 1) + f (i + (n + 1)) := rfl
    rw [e, show ((n + 1 + 1 : Nat) : Int) * L = ((n + 1 : Nat) : Int) * L + L by
      rw [Int.natCast_add (n + 1) 1, Int.add_mul]; simp]
    exact Int.add_lt_add ih h1

/-- **Finding that depends on the reading (21-A n.º 1).** While the firm's own assets and the total
of the small active companies of its group stay below the threshold, neither event of 21-A n.º 1
ever occurs, if b) is tested month by month. This is the position of every firm that is a credit
institution only through 1-A n.º 2 c), so the article sets no date for its application (unless the
supervisor's decision under 1-A n.º 2 c) itself fixes one, which the text does not say). On the
average of each company, b) can occur: see `art21A_alinea_c_evento_pela_media`. -/
theorem art21A_alinea_c_sem_evento (h : Historico) (g : Nat → Grupo) (hg : h.grupo = some g) (r : Bool)
    (h1 : ∀ m, h.ativos m < limiar30mM) (h2 : ∀ m, totalPequenas r (g m) < limiar30mM) (i : Nat) :
    evento r h i = false := by
  have a := somaMeses_lt h.ativos limiar30mM i h1 11
  have b := somaMeses_lt (fun m => totalPequenas r (g m)) limiar30mM i h2 11
  simp only [evento, eventoA, eventoB, hg, Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  simp only [Nat.reduceAdd] at a b
  exact ⟨Int.not_le.mpr a, Or.inr (Int.not_le.mpr b)⟩

/-- The limit of `art21A_alinea_c_sem_evento`. The firm has 900 million; the other company has
31 000 million in the first month and 29 000 million in the next eleven. In no month do the small
companies reach the threshold, but on the average of each company event b) occurs. -/
theorem art21A_alinea_c_evento_pela_media :
    let firma : Nat → Cents := fun _ => 90000000000
    let outra : Nat → Cents := fun m => if m = 0 then 3100000000000 else 2900000000000
    let grupo : Nat → Grupo := fun m =>
      { empresas := [⟨firma m, firma m, true⟩, ⟨outra m, outra m, true⟩] }
    (∀ m, totalPequenas true (grupo m) < limiar30mM) ∧
      eventoBMediaPorEmpresa firma [⟨firma, firma, true⟩, ⟨outra, outra, true⟩] (fun _ => 0) 0 =
        true := by
  refine ⟨fun m => ?_, by decide⟩
  by_cases h : m = 0
  · simp only [h, if_true]
    decide
  · simp only [h, if_false]
    decide

/-- A group with a large bank (40 000 million) and a dealer (10 000 million), both dealing on own account. -/
def grupoComBanco : Grupo :=
  { empresas := [⟨4000000000000, 4000000000000, true⟩, ⟨1000000000000, 1000000000000, true⟩] }

/-- The dealer of `grupoComBanco`, after the decision of 1-A n.º 2 c). -/
def corretora : Firma :=
  { exerceAtividade := true, ativos := 1000000000000, ativosConsolidados := 1000000000000,
    grupo := some grupoComBanco, decisaoSupervisorConsolidacao := true }

/-- The case of `art21A_alinea_c_sem_evento` exists: this dealer is a credit institution under 1-A n.º 2 c) alone, and with
constant figures it never has to apply under 21-A n.º 1. -/
theorem art21A_alinea_c_exemplo :
    (empresaArt1An2 corretora = true ∧ alineaA corretora = false ∧ alineaB corretora = false) ∧
      ∀ r i, devePedirAutorizacao r true true ⟨fun _ => corretora.ativos, some fun _ => grupoComBanco⟩ i = false := by
  refine ⟨by decide, fun r i => ?_⟩
  have := art21A_alinea_c_sem_evento ⟨fun _ => corretora.ativos, some fun _ => grupoComBanco⟩ (fun _ => grupoComBanco)
    rfl r (fun _ => show corretora.ativos < limiar30mM by decide)
    (fun _ => show totalPequenas r grupoComBanco < limiar30mM by cases r <;> decide) i
  simp [devePedirAutorizacao, this]

/-- Source: DL 298/1992 [corpo] art. 23-B n.º 1 b) (vigor 2022-02-01). Average total assets below the thresholds of 1-A
n.º 2 over the five years (60 months) from month `i`. With `limiarDeGrupo` the group threshold of 1-A n.º 2 b) must also be
missed; without it only the firm's own assets are tested. -/
def mediaCincoAnosAbaixo (limiarDeGrupo : Bool) (h : Historico) (i : Nat) : Bool :=
  decide (somaMeses h.ativos i 60 < 60 * limiar30mM) &&
    (!limiarDeGrupo ||
      match h.grupo with
      | some g => decide (somaMeses (fun m => totalPequenas true (g m)) i 60 < 60 * limiar30mM)
      | none => true)

/-- Source: DL 298/1992 [corpo] art. 23-B n.ºs 1 and 2 (vigor 2022-02-01). The BdP proposes the revocation of an authorization
of 21-A if the firm uses it only for the activities of 1-A n.º 2, its average assets were below the thresholds for five
years, and no other ground of revocation exists. -/
def bdpPropoeRevogacao (limiarDeGrupo autorizadaPelo21A soAtividadesDo1An2 outroFundamento : Bool) (h : Historico)
    (i : Nat) : Bool :=
  autorizadaPelo21A && soAtividadesDo1An2 && mediaCincoAnosAbaixo limiarDeGrupo h i && !outroFundamento

/-- Effects of a revocation. -/
structure EfeitosRevogacao where
  dissolucaoELiquidacao : Bool
  podeContinuarComoEmpresaDeInvestimento : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 23-B n.º 3 (vigor 2022-02-01). Revocation under this article does not produce the effects
laid down for liquidation, and the firm can go on as an investment firm. -/
def efeitos23B : EfeitosRevogacao := ⟨false, true⟩

/-- 23-B n.º 1 b), two readings. If only the firm's own assets are tested, a firm that entered by 21-A n.º 1 b) and stays
small meets the condition after five years even though its group never fell below the threshold, so that event b) occurs
again at once. If "limiares" covers the group threshold, it does not. -/
theorem art23B_leituras :
    let h : Historico := ⟨fun _ => 2000000000000,
      some fun _ => { empresas := [⟨2000000000000, 2000000000000, true⟩, ⟨2000000000000, 2000000000000, true⟩] }⟩
    mediaCincoAnosAbaixo false h 0 = true ∧ mediaCincoAnosAbaixo true h 0 = false ∧ eventoB true h 60 = true := by
  decide

/-! ## 13-A — attribution of voting rights -/

/-- Relation between the participant and the holder of the votes: 13-A n.º 1 a) to h), with the facts each one tests. -/
inductive Criterio where
  /-- a) held in the holder's own name but on the participant's account. -/
  | porContaDoParticipante
  /-- b) holder in a control or group relation with the participant. -/
  | dominioOuGrupo
  /-- c) voting agreement; the flag says that it binds the participant to follow a third party's instructions. -/
  | acordoDeVoto (participanteVinculadoATerceiro : Bool)
  /-- d) holder is a member of the board or the supervisory body; the flag says that the participant is a company. -/
  | membroDosOrgaos (participanteSociedade : Bool)
  /-- e) the participant can acquire the votes under an agreement with their holder. -/
  | direitoDeAquisicao
  /-- f) shares pledged to, managed by or deposited with the participant; the flag says the votes were given to it. -/
  | garantiaAdministracaoOuDeposito (votosAtribuidos : Bool)
  /-- g) the holder gave the participant discretionary powers to vote. -/
  | poderesDiscricionarios
  /-- h) agreement aimed at acquiring control, at frustrating a change of control, or otherwise an instrument of concerted
  influence; `transmissibilidade`: agreement on the transferability of the shares; `ilidida`: presumption rebutted. -/
  | acordoConcertado (adquirirDominio frustrarAlteracao influenciaConcertada transmissibilidade ilidida : Bool)

/-- Source: DL 298/1992 [corpo] art. 13-A n.º 1 a) to h), n.ºs 3 and 4 (vigor 1900-01-01). Whether the relation attributes the
votes. An agreement on transferability is presumed to be an instrument of concerted influence until the presumption is
rebutted before the BdP. -/
def Criterio.imputa : Criterio → Bool
  | .porContaDoParticipante | .dominioOuGrupo | .direitoDeAquisicao | .poderesDiscricionarios => true
  | .acordoDeVoto vinculado => !vinculado
  | .membroDosOrgaos sociedade => sociedade
  | .garantiaAdministracaoOuDeposito atribuidos => atribuidos
  | .acordoConcertado dom frus conc transm ilidida => dom || frus || conc || (transm && !ilidida)

/-- The relation is that of b), control or group. -/
def Criterio.porDominio : Criterio → Bool
  | .dominioOuGrupo => true
  | _ => false

/-- Capacity in which a block is held, for the exclusions of 13-A n.º 6. -/
inductive Qualidade where
  | ordinaria
  /-- a) underwriting or firm-commitment placing by an investment firm or credit institution. -/
  | tomadaFirme (usadosParaIntervirNaGestao : Bool) (aquisicao : Date)
  /-- b) traded only for clearing and settlement, over the given number of trading days. -/
  | compensacao (exclusivamente : Bool) (diasDeNegociacao : Nat)
  /-- c) custodian that can vote only on instructions given in writing or by electronic means. -/
  | custodia (soComInstrucoes : Bool)
  /-- d) financial intermediary acting as market maker. -/
  | criadorDeMercado (intervemNaGestao influenciaAquisicaoOuPreco : Bool)

/-- A block of voting rights in the company. -/
structure Bloco where
  id : Nat
  votos : Nat
  titular : Nat
  usufrutuario : Option Nat := none
  qualidade : Qualidade := .ordinaria
  /-- Entity of those in n.º 2 that manages the fund or portfolio the shares are in, if any. -/
  gestora : Option Nat := none
  /-- Companies associated with the pension fund the shares are in, if they are in one. -/
  associadas : List Nat := []
  /-- The managing entity votes independently of the controlling or associated companies (conditions in 13.º-B). -/
  votoIndependente : Bool := false

/-- A relation of 13-A n.º 1 a) to h) and the blocks it concerns (possibly none, when the holder only leads to others). -/
structure Elo where
  participante : Nat
  titular : Nat
  criterio : Criterio
  blocos : List Nat

/-- Source: DL 298/1992 [corpo] art. 13-A n.º 2 (vigor 1900-01-01). The manager of the fund or
portfolio the block is in votes independently, and `p` controls that manager or is a company
associated with the pension fund. -/
def derrogacaoCarteira (elos : List Elo) (p : Nat) (b : Bloco) : Bool :=
  b.votoIndependente && (b.associadas.contains p || elos.any fun e =>
    e.participante == p && e.criterio.porDominio && b.gestora == some e.titular)

/-- Source: DL 298/1992 [corpo] art. 13-A n.ºs 1 and 2 (vigor 1900-01-01). Block attributable to `p`
by one of a) to h); b) does not attribute the votes covered by n.º 2. -/
def imputadoDireto (elos : List Elo) (p : Nat) (b : Bloco) : Bool :=
  elos.any fun e => e.participante == p && e.criterio.imputa && e.blocos.contains b.id &&
    !(e.criterio.porDominio && derrogacaoCarteira elos p b)

/-- Source: DL 298/1992 [corpo] art. 13-A n.º 1 i), n.º 2 (vigor 1900-01-01). Block attributable, by
one of a) to h), to a person to whom `p` is linked by one of a) to h). Control does not carry the
votes covered by n.º 2 here either (see the header). -/
def imputadoPorTerceiro (elos : List Elo) (p : Nat) (b : Bloco) : Bool :=
  elos.any fun e => e.participante == p && e.criterio.imputa && imputadoDireto elos e.titular b &&
    !(e.criterio.porDominio && derrogacaoCarteira elos p b)

/-- Blocks left out of the count on day `t`: a) underwriting, if not used to intervene in management
and only within a year of acquisition; b) clearing and settlement within the short cycle (three
trading days); c) custody on instructions; d) market maker whose stake reaches 5 % of the votes and
who neither intervenes in management nor exerts influence.

Source: DL 298/1992 [corpo] art. 13-A n.º 6 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def excluido (C : Cal) (blocos : List Bloco) (totalVotos : Nat) (t : Date) (b : Bloco) : Bool :=
  match b.qualidade with
  | .ordinaria => false
  | .tomadaFirme usados aquisicao => !usados && decide (t ≤ fimPrazoData C (addMonths aquisicao 12))
  | .compensacao exclusivamente dias => exclusivamente && decide (dias ≤ 3)
  | .custodia soComInstrucoes => soComInstrucoes
  | .criadorDeMercado intervem influencia =>
    let posicao := ((blocos.filter fun c => c.titular == b.titular &&
      match c.qualidade with | .criadorDeMercado _ _ => true | _ => false).map (·.votos)).foldr (· + ·) 0
    !intervem && !influencia && decide (totalVotos ≤ 20 * posicao)

/-- Source: DL 298/1992 [corpo] art. 13-A n.ºs 1, 2 and 6 (vigor 1900-01-01). Votes counted for participant `p`: those of
shares it owns or has in usufruct and those attributed to it, less the exclusions. -/
def votosComputados (C : Cal) (blocos : List Bloco) (elos : List Elo) (totalVotos : Nat)
    (t : Date) (p : Nat) : Nat :=
  ((blocos.filter fun b =>
    (b.titular == p || b.usufrutuario == some p || imputadoDireto elos p b || imputadoPorTerceiro elos p b) &&
      !excluido C blocos totalVotos t b).map (·.votos)).foldr (· + ·) 0

/-- 13-A n.º 2 in its typical case. Company 1 controls the manager 2, which votes at its discretion
the 12 shares of fund 3. The manager has the 12 votes. The controlling company has none if the
manager votes independently, and 12 if it does not.

If the fund has a manager from outside the group (9) and it is the holder 3 that company 1 controls,
n.º 2 protects company 1 only if it is associated with that pension fund and the manager votes
independently. -/
theorem carteira_gerida_com_independencia :
    let fundo (independente : Bool) : List Bloco :=
      [{ id := 0, votos := 12, titular := 3, gestora := some 2, votoIndependente := independente }]
    let elos : List Elo := [⟨2, 3, .poderesDiscricionarios, [0]⟩, ⟨1, 2, .dominioOuGrupo, [0]⟩]
    let deFora (associadas : List Nat) (independente : Bool) : List Bloco :=
      [{ id := 0, votos := 12, titular := 3, gestora := some 9, associadas := associadas,
         votoIndependente := independente }]
    let dominaTitular : List Elo := [⟨1, 3, .dominioOuGrupo, [0]⟩]
    votosComputados pt (fundo true) elos 100 ⟨2026, 1, 1⟩ 2 = 12 ∧
      votosComputados pt (fundo true) elos 100 ⟨2026, 1, 1⟩ 1 = 0 ∧
      votosComputados pt (fundo false) elos 100 ⟨2026, 1, 1⟩ 1 = 12 ∧
      votosComputados pt (deFora [] true) dominaTitular 100 ⟨2026, 1, 1⟩ 1 = 12 ∧
      votosComputados pt (deFora [1] true) dominaTitular 100 ⟨2026, 1, 1⟩ 1 = 0 ∧
      votosComputados pt (deFora [1] false) dominaTitular 100 ⟨2026, 1, 1⟩ 1 = 12 := by
  decide

/-- Source: DL 298/1992 [corpo] art. 13-A n.º 5 (vigor 1900-01-01). The base is the total of votes attached to shares with
voting rights, whether or not their exercise is suspended. -/
def baseDeCalculo (votosExerciveis votosSuspensos : Nat) : Nat := votosExerciveis + votosSuspensos

/-- The holding reaches the 10 % of votes of the definition of qualified holding (2.º-A kk); the tests by capital and by
significant influence are not repeated here. -/
def atinge10 (votos totalVotos : Nat) : Bool := decide (totalVotos ≤ 10 * votos)

/-- Votes counted for a participant that owns `o` votes and holds `m` more as a market maker that does not intervene. -/
def comMercado (o m totalVotos : Nat) : Nat :=
  votosComputados pt [{ id := 0, votos := o, titular := 0 },
    { id := 1, votos := m, titular := 0, qualidade := .criadorDeMercado false false }] []
    totalVotos ⟨2026, 1, 1⟩ 0

theorem comMercado_valor (o m T : Nat) : comMercado o m T = if T ≤ 20 * m then o else o + m := by
  by_cases h : T ≤ 20 * m <;> simp [comMercado, votosComputados, excluido, imputadoDireto, imputadoPorTerceiro, h]

/-- **Finding that depends on the reading (13-A n.º 6 d)).** If only stakes of 5 % or more are left
out, holding more votes as market maker can undo a qualified holding. For every total of votes and
every `o` below 10 %: with a market-making stake `m` under 5 % that brings the sum to 10 % the
holding is qualified, and with any stake `m'` of 5 % or more it is not. The second part gives 6 % +
4 % against 6 % + 5 %. No defect if the smaller stake is left out a fortiori. -/
theorem criadorMercado_mais_votos_menos_participacao :
    (∀ o m m' T : Nat, 10 * o < T → 20 * m < T → T ≤ 10 * (o + m) → T ≤ 20 * m' →
      atinge10 (comMercado o m T) T = true ∧ atinge10 (comMercado o m' T) T = false) ∧
    (atinge10 (comMercado 6 4 100) 100 = true ∧ atinge10 (comMercado 6 5 100) 100 = false) := by
  refine ⟨fun o m m' T h1 h2 h3 h4 => ?_, by decide⟩
  simp only [comMercado_valor, atinge10, if_pos h4, if_neg (Nat.not_le.mpr h2), decide_eq_true_eq,
    decide_eq_false_iff_not]
  omega

/-! ## 13-C — limits on voting rights in the articles of association -/

/-- What the shareholders resolved about the limits. -/
inductive Deliberacao where
  | mantem
  | altera
  | revoga
  /-- A proposal to change or revoke the limits was rejected. -/
  | rejeitaAlteracaoOuRevogacao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 13-C n.º 4 (vigor 1900-01-01). Maintenance can be express, or tacit by the rejection of a
proposal to change or revoke. -/
def Deliberacao.mantemLimites : Deliberacao → Bool
  | .mantem | .rejeitaAlteracaoOuRevogacao => true
  | .altera | .revoga => false

/-- Source: DL 298/1992 [corpo] art. 13-C n.ºs 1, 3 and 5 (vigor 1900-01-01). Limits in force on day `t`, with successive
five-year periods from `inicio`: they lapse at the end of a period with no resolution on the matter, and end if revoked.
Mutual agricultural credit banks and savings banks (`caixa`) are outside the rule, so nothing lapses. Up to `horizonte`
periods are examined. Limits adopted again after a revocation need a new `inicio`. -/
def limitesEmVigor (caixa : Bool) (inicio : Date) (ds : List (Date × Deliberacao)) (t : Date)
    (horizonte : Nat := 40) : Bool :=
  ds.all (fun d => !(d.2 == .revoga && decide (d.1 ≤ t))) &&
    (caixa || (List.range horizonte).all fun k =>
      decide (t ≤ addMonths inicio (60 * (k + 1))) ||
        ds.any fun d => decide (addMonths inicio (60 * k) < d.1) && decide (d.1 ≤ addMonths inicio (60 * (k + 1))))

/-- Source: DL 298/1992 [corpo] art. 13-C n.ºs 1 and 3 (vigor 1900-01-01), second reading: at most five years between one
resolution (or the start) and the next, and between the last one and `t`. `ds` in order of date. -/
def limitesEmVigorMovel (inicio : Date) : List (Date × Deliberacao) → Date → Bool
  | [], t => decide (t ≤ addMonths inicio 60)
  | d :: ds, t =>
    if t < d.1 then decide (t ≤ addMonths inicio 60)
    else decide (d.1 ≤ addMonths inicio 60) && d.2 != .revoga && limitesEmVigorMovel d.1 ds t

/-- Source: DL 298/1992 [corpo] art. 13-C n.ºs 2 and 5 (vigor 1900-01-01). Votes a shareholder can cast in the resolution: the
limit does not apply if the proposal comes from the board (unless the institution is a `caixa`). -/
def votosNaDeliberacao (caixa propostaDaAdministracao : Bool) (votos limite : Nat) : Nat :=
  if propostaDaAdministracao && !caixa then votos else min votos limite

/-- Source: DL 298/1992 [corpo] art. 13-C n.ºs 2 and 5 (vigor 1900-01-01). Quorum or majority required: only the legal one if
the proposal comes from the board, otherwise the higher one of the articles of association, if any. -/
def exigenciaNaDeliberacao (caixa propostaDaAdministracao : Bool) (legal estatutaria : Nat) : Nat :=
  if propostaDaAdministracao && !caixa then legal else max legal estatutaria

/-- The two readings of "cada período de cinco anos" differ: resolutions at the start of one period and at the end of the next
keep the limits alive for almost ten years between votes under fixed periods, but not under a five-year maximum interval. -/
theorem art13C_leituras :
    let ds := [((⟨2020, 1, 2⟩ : Date), Deliberacao.mantem), (⟨2029, 12, 31⟩, .mantem)]
    limitesEmVigor false ⟨2020, 1, 1⟩ ds ⟨2030, 1, 2⟩ = true ∧
      limitesEmVigorMovel ⟨2020, 1, 1⟩ ds ⟨2030, 1, 2⟩ = false := by
  decide

/-! ## 17 and 19 — application and decision -/

/-- The items a) to d) of 17 n.º 4. -/
inductive ElementoColetivo
  | contratoEOrgaoAdministracao
  | contas
  | relacaoSocios
  | relacaoParticipadas
  deriving DecidableEq

/-- Information on a legal person with a qualified holding in the institution to be set up (17 n.º 4). -/
structure AcionistaColetivo where
  contratoEOrgaoAdministracao : Bool
  /-- How many of the last three years the balance sheets and accounts cover. -/
  anosDeContas : Nat
  relacaoSociosQualificados : Bool
  relacaoParticipadasEEstruturaDoGrupo : Bool
  /-- Items that the BdP waived because it already knows them (n.º 5). -/
  dispensados : List ElementoColetivo := []

/-- Source: DL 298/1992 [corpo] art. 17 n.ºs 4 and 5 (vigor 2022-12-10). Each item on one such
shareholder was delivered or waived. -/
def AcionistaColetivo.completo (a : AcionistaColetivo) : Bool :=
  (a.contratoEOrgaoAdministracao || a.dispensados.contains .contratoEOrgaoAdministracao) &&
    (decide (3 ≤ a.anosDeContas) || a.dispensados.contains .contas) &&
    (a.relacaoSociosQualificados || a.dispensados.contains .relacaoSocios) &&
    (a.relacaoParticipadasEEstruturaDoGrupo || a.dispensados.contains .relacaoParticipadas)

/-- The file submitted with the application (17 n.º 1). -/
structure Pedido where
  tipoEProjetoDeContrato : Bool
  programaDeAtividades : Bool
  /-- Years of activity with projected accounts. -/
  anosContasPrevisionais : List Nat
  totalAcionistas : Nat
  titularesParticipacaoQualificada : Nat
  /-- Holders identified with the amounts held and the beneficial owners. -/
  titularesIdentificados : Nat
  /-- How many of the largest shareholders are identified. -/
  maioresAcionistasIdentificados : Nat
  exposicaoEstruturaAcionista : Bool
  compromissoDepositoDoCapital : Bool
  /-- Organizational structure; risk processes; internal control; remuneration policies (n.º 2 a) to d)). -/
  governo : Bool × Bool × Bool × Bool
  /-- The systems are complete and proportionate to the risks (n.º 3). -/
  governoProporcional : Bool
  orgaosIdentificadosEJustificados : Bool
  empresasMaeECompanhiasFinanceiras : Bool
  acionistasColetivos : List AcionistaColetivo

/-- Source: DL 298/1992 [corpo] art. 17 n.º 1 c) (vigor 2022-12-10). All holders of qualified holdings are identified or, if
there is none, the twenty largest shareholders (all of them if there are fewer). -/
def identificacaoAcionistas (p : Pedido) : Bool :=
  if p.titularesParticipacaoQualificada = 0 then decide (min 20 p.totalAcionistas ≤ p.maioresAcionistasIdentificados)
  else decide (p.titularesParticipacaoQualificada ≤ p.titularesIdentificados)

/-- Source: DL 298/1992 [corpo] art. 17 n.ºs 1 to 5 (vigor 2022-12-10). The file has every element required. The BdP can still
ask for more information (n.º 6). -/
def pedidoCompleto (p : Pedido) : Bool :=
  p.tipoEProjetoDeContrato && p.programaDeAtividades && [1, 2, 3].all (p.anosContasPrevisionais.contains ·) &&
  identificacaoAcionistas p && p.exposicaoEstruturaAcionista && p.compromissoDepositoDoCapital &&
  (p.governo.1 && p.governo.2.1 && p.governo.2.2.1 && p.governo.2.2.2) && p.governoProporcional &&
  p.orgaosIdentificadosEJustificados && p.empresasMaeECompanhiasFinanceiras && p.acionistasColetivos.all (·.completo)

/-- Information that the application lacked or that the BdP asked for (19 and 35-E). -/
inductive Informacoes
  | naoPedidas
  /-- Asked for before the period ran out; at least one item has not arrived yet. -/
  | porReceber
  /-- Day on which the last item arrived. -/
  | recebidas (ultima : Date)
  deriving DecidableEq

/-- Day from which the period to decide runs: `none` while information is missing. Information
cannot arrive before the application. -/
def inicioDaContagem (pedido : Date) : Informacoes → Option Date
  | .naoPedidas => some pedido
  | .porReceber => none
  | .recebidas d => some (if d ≤ pedido then pedido else d)

/-- Last day to notify the decision: six months from the application or from the information asked
for, and never after 12 months from the application, the only limit while information is missing.

Source: DL 298/1992 [corpo] art. 19 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c), e)
(vigor 1900-01-01). -/
def limiteDecisao (C : Cal) (pedido : Date) (informacoes : Informacoes) : Date :=
  fimPrazoData C (match inicioDaContagem pedido informacoes with
    | some d => maisCedo (addMonths d 6) (addMonths pedido 12)
    | none => addMonths pedido 12)

/-- Source: DL 298/1992 [corpo] art. 19 n.º 2 (vigor 1900-01-01). On day `t` the application is
presumed refused, because no decision on it was notified in time. -/
def indeferimentoTacito (C : Cal) (pedido : Date) (informacoes : Informacoes)
    (notificacao : Option Date) (t : Date) : Bool :=
  let limite := limiteDecisao C pedido informacoes
  decide (limite < t) && !feitoEntre notificacao pedido limite

/-- Application of 10 January 2026. With nothing asked for, it is presumed refused on 1 August. With
information asked for and still missing, there is no presumption before the 12 months end. If the
information arrives on 15 August, the last day is not 15 February 2027: the 12 months end first, on
10 January, a Sunday, and the last day is Monday the 11th. -/
theorem indeferimento_com_informacoes_em_falta :
    let pedido : Date := ⟨2026, 1, 10⟩
    indeferimentoTacito pt pedido .naoPedidas none ⟨2026, 8, 1⟩ = true ∧
      indeferimentoTacito pt pedido .porReceber none ⟨2026, 8, 1⟩ = false ∧
      indeferimentoTacito pt pedido (.recebidas ⟨2026, 8, 15⟩) none ⟨2026, 9, 1⟩ = false ∧
      limiteDecisao pt pedido (.recebidas ⟨2026, 8, 15⟩) = ⟨2027, 1, 11⟩ ∧
      indeferimentoTacito pt pedido .porReceber none ⟨2027, 1, 11⟩ = false ∧
      indeferimentoTacito pt pedido .porReceber none ⟨2027, 1, 12⟩ = true := by
  decide +kernel

/-! ## 21 and 22 — caducity and revocation -/

/-- Last day to start activity: 12 months, extended by the same period if the BdP grants a request
of the interested parties.

Source: DL 298/1992 [corpo] art. 21 n.ºs 1 and 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c), e) (vigor 1900-01-01). -/
def limiteInicioAtividade (C : Cal) (inicioDoPrazo : Date) (prorrogadoAPedido : Bool) : Date :=
  let fim := addMonths inicioDoPrazo 12
  fimPrazoData C (if prorrogadoAPedido then addMonths fim 12 else fim)

/-- Source: DL 298/1992 [corpo] art. 21 (vigor 1900-01-01). The authorization has lapsed on day `t`: activity not started in time,
or institution dissolved (acts needed for the liquidation remain possible). -/
def autorizacaoCaducou (C : Cal) (inicioDoPrazo : Date) (prorrogadoAPedido : Bool)
    (inicioAtividade dissolucao : Option Date) (t : Date) : Bool :=
  let limite := limiteInicioAtividade C inicioDoPrazo prorrogadoAPedido
  (decide (limite < t) && !feitoAte inicioAtividade limite) || feitoAte dissolucao t

/-- Prudential requirement breached, for ground l). -/
inductive Requisito where
  /-- Own funds, large exposures or liquidity rules of Parts III, IV or VI of Regulation 575/2013. -/
  | fundosPropriosGrandesRiscosOuLiquidez
  /-- 92.º-A or 92.º-B of the Regulation. -/
  | artigo92Aou92B
  /-- Additional own funds of 116.º-C n.º 2 a). -/
  | fundosPropriosAdicionais
  /-- Specific liquidity requirements of 116.º-AG. -/
  | liquidezEspecifica
  deriving DecidableEq

/-- Ground of revocation (22 n.º 1), with the facts it tests. -/
inductive Fundamento where
  | a (falsasDeclaracoesOuExpedientesIlicitos : Bool)
  | b (faltaCondicaoDeAutorizacao : Bool)
  | c (atividadeForaDoObjeto : Bool)
  /-- Day on which activity ceased or fell to an insignificant level, if not resumed. -/
  | d (cessouOuReduziuEm : Option Date)
  | e (irregularidadesGraves : Bool)
  | f (naoHonraCompromissos : Bool)
  /-- Duties towards the deposit guarantee fund, the resolution fund or the investor compensation scheme. -/
  | g (incumpreObrigacoesFundos : Bool)
  /-- Breach of laws or regulations, or disregard of BdP orders, and whether it endangers creditors or markets. -/
  | h (violaLeisOuDeterminacoes poeEmRisco : Bool)
  | i (renunciaExpressa dissolucaoVoluntaria : Bool)
  /-- The board or supervisory body as a whole gives no guarantee of sound management, and whether this follows from
  non-compliance with the measures of 32.º (n.º 2). -/
  | j (semGarantiasNoConjunto porIncumprirMedidasDo32 : Bool)
  /-- Breach of the rules against money laundering and terrorist financing, serious or repeated. -/
  | k (viola graveOuReiterada : Bool)
  | l (incumpridos : List Requisito)
  | m (infracaoDo211 : Bool)
  /-- The requirements of 145.º-E n.º 2 a), b) and c), as assessed by the BdP. -/
  | n (requisitoA requisitoB requisitoC : Bool)

/-- Source: DL 298/1992 [corpo] art. 22 n.ºs 1 and 2 (vigor 2022-12-10). Whether the ground exists on day `t`, so that the
authorization can be revoked. Other grounds may be laid down elsewhere. -/
def Fundamento.existe (t : Date) : Fundamento → Bool
  | .a x | .b x | .c x | .e x | .f x | .g x | .m x => x
  | .d (some desde) => decide (addMonths desde 6 < t)
  | .d none => false
  | .h viola risco => viola && risco
  | .i renuncia dissolucao => renuncia && !dissolucao
  | .j sem porIncumprir => sem && porIncumprir
  | .k viola grave => viola && grave
  | .l rs => rs.any (· != .artigo92Aou92B)
  | .n ra rb rc => ra && rb && !rc

/-- Source: DL 298/1992 [corpo] art. 22 n.º 3 (vigor 2022-12-10). Whether the prior step towards the supervisors of other Member
States is met: none without branches there, otherwise consultation or, in extreme urgency, information with a
justification. -/
def passoPrevioEstadosMembros (temSucursaisNaUE consultou extremaUrgencia informouComJustificacao : Bool) : Bool :=
  !temSucursaisNaUE || consultou || (extremaUrgencia && informouComJustificacao)

/-- Source: DL 298/1992 [corpo] art. 22 n.º 5 (vigor 2022-12-10). Revocation entails dissolution and liquidation unless the
grounds invoked are those of d) and i) and the BdP waives it. -/
def implicaLiquidacao (invocados : List Fundamento) (bdpDispensa : Bool) : Bool :=
  !(bdpDispensa && !invocados.isEmpty && invocados.all fun f => match f with | .d _ | .i _ _ => true | _ => false)

/-! ## 29-A and 29-B — CMVM and ASF -/

/-- Source: DL 298/1992 [corpo] art. 29-A n.º 1 (vigor 1900-01-01). The BdP must ask the CMVM about the suitability of the
shareholders before deciding; `false` means a decision in breach of this step. -/
def consultaCMVMCumprida (objetoIncluiIntermediacao solicitouAntesDeDecidir : Bool) : Bool :=
  !objetoIncluiIntermediacao || solicitouAntesDeDecidir

/-- Last day for the CMVM to give the information, two months from the request; the text attaches no
effect to silence.

Source: DL 298/1992 [corpo] art. 29-A n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteCMVM (C : Cal) (solicitacao : Date) : Date := fimPrazoData C (addMonths solicitacao 2)

/-- Source: DL 298/1992 [corpo] art. 29-A n.º 3 (vigor 1900-01-01). On revocation the CMVM must be told at once, and it notifies
the ESMA. -/
def comunicaRevogacaoACMVM (objetoIncluiIntermediacao revogada : Bool) : Bool := objetoIncluiIntermediacao && revogada

/-- Links between the credit institution to be set up and an insurer supervised by the ASF. -/
structure LigacaoSeguros where
  filialDeSeguradora : Bool
  filialDaEmpresaMaeDeSeguradora : Bool
  /-- Controlled by the same natural or legal persons that control an insurer. -/
  mesmosDominantes : Bool

/-- Source: DL 298/1992 [corpo] art. 29-B n.ºs 1 and 2 (vigor 1900-01-01). Authorization must be preceded by consultation of the
ASF. -/
def exigeConsultaASF (l : LigacaoSeguros) : Bool :=
  l.filialDeSeguradora || l.filialDaEmpresaMaeDeSeguradora || l.mesmosDominantes

/-- Last day for the ASF to give the information, two months from the request; the text attaches no
effect to silence.

Source: DL 298/1992 [corpo] art. 29-B n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteASF (C : Cal) (solicitacao : Date) : Date := fimPrazoData C (addMonths solicitacao 2)

/-! ## 30-B, 31-A and 32-A — members of the board and of the supervisory body -/

/-- Why the BdP is asked to assess a member. -/
inductive Motivo | autorizacaoDaInstituicao | alteracao | renovacaoDeMandato | previaADesignacao
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 30-B n.º 7 (vigor 2022-12-10). Last day for the BdP to decide: 90 business days from receipt
of a duly documented request, extended by reasoned decision by one or more periods that total at most 30 business days.
`none`: the extensions exceed the maximum. -/
def limiteAvaliacao (C : Cal) (pedidoInstruido : Nat) (prorrogacoes : List Nat) : Option Nat :=
  let p := prorrogacoes.foldr (· + ·) 0
  if p ≤ 30 then some (addC C.biz pedidoInstruido (90 + p)) else none

/-- Source: DL 298/1992 [corpo] art. 30-B n.º 7 (vigor 2022-12-10). On day `t` the change of member
or the renewal of a term is deemed authorized: the BdP did not decide between the duly documented
request and `limite` (from `limiteAvaliacao`). The rule names no other case. -/
def autorizacaoTacita (m : Motivo) (pedidoInstruido limite : Nat) (pronuncia : Option Nat)
    (t : Nat) : Bool :=
  (m == .alteracao || m == .renovacaoDeMandato) && decide (limite < t) &&
    !feitoEntreDia pronuncia pedidoInstruido limite

/-- An authorization given before the appointment lapses 60 days after it was issued if registration
was not requested by then; a request comes after the authorization.

Source: DL 298/1992 [corpo] art. 30-B n.º 3 (vigor 2022-12-10); art. 69 n.º 1 (vigor 2014-11-23); DL
47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def autorizacaoPreviaCaducou (C : Cal) (emissao : Nat) (pedidoDeRegisto : Option Nat)
    (t : Nat) : Bool :=
  let limite := fimPrazo C (emissao + 60)
  decide (limite < t) && !feitoEntreDia pedidoDeRegisto emissao limite

/-- Source: DL 298/1992 [corpo] art. 30-B n.º 5 (vigor 2022-12-10). Curable defects lead to refusal only if the interested parties
were notified to cure them within a reasonable period and did not. -/
def recusaPorInsuficiencia (insuficienciaSuprivel notificadosComPrazoRazoavel supriram : Bool) : Bool :=
  insuficienciaSuprivel && notificadosComPrazoRazoavel && !supriram

/-- Source: DL 298/1992 [corpo] art. 30-B n.ºs 2, 4, 8 and 9 (vigor 2022-12-10). Taking up the post, and definitive entry in the
commercial register, both need an authorization, express or tacit; managers of branches and representative offices are
treated in the same way. -/
def podeExercerERegistar (autorizacaoExpressa tacita : Bool) : Bool := autorizacaoExpressa || tacita

/-- Source: DL 298/1992 [corpo] art. 30-B n.º 11 (vigor 2022-12-10). Consulting the CMVM is mandatory when the institution's
activity includes intermediation in financial instruments; otherwise the exchange of information is optional. -/
def consultaCMVMObrigatoria (atividadeIncluiIntermediacao : Bool) : Bool := atividadeIncluiIntermediacao

/-- Source: DL 298/1992 [corpo] art. 30-B n.º 12 (vigor 2022-12-10). Holders of essential functions need an authorization only if
a BdP regulation so provides. -/
def funcaoEssencialExigeAutorizacao (regulamentacaoAssimDispoe : Bool) : Bool := regulamentacaoAssimDispoe

/-- A member of the supervisory body, with the facts tested by 414.º n.º 5 of the Código das Sociedades Comerciais. -/
structure MembroFiscalizacao where
  associadoAGrupoDeInteresses : Bool
  /-- Holds, or acts for holders of, 2 % or more of the share capital. -/
  ligadoAParticipacaoDe2 : Bool
  /-- How many terms the person was re-elected for, consecutive or not. -/
  reeleicoes : Nat
  outraCircunstanciaQueAfeteIsencao : Bool

/-- Source: DL 262/1986 [anexo] art. 414 n.º 5 (vigor 2006-06-30). Independent member: no link to a specific interest group and no
circumstance that can affect impartiality, such as a 2 % holding or re-election for more than two terms. -/
def MembroFiscalizacao.independente (m : MembroFiscalizacao) : Bool :=
  !m.associadoAGrupoDeInteresses && !m.ligadoAParticipacaoDe2 && decide (m.reeleicoes ≤ 2) &&
    !m.outraCircunstanciaQueAfeteIsencao

/-- Source: DL 298/1992 [corpo] art. 31-A n.º 4 (vigor 2022-12-10). The supervisory body must have a majority (more than half) of
independent members. -/
def fiscalizacaoIndependente (ms : List MembroFiscalizacao) : Bool :=
  decide (ms.length < 2 * (ms.filter (·.independente)).length)

/-- Situations weighed in the assessment of independence. -/
inductive Situacao where
  | cargoEmInstituicaoDeCredito
  /-- Family, professional or economic ties with other members of the bodies of the institution, its parent or
  subsidiaries. -/
  | relacaoComMembros
  /-- The same ties with a person who has a qualified holding in any of them. -/
  | relacaoComParticipanteQualificado
  | funcoesEmEntidadeAssociada
  /-- The list is not exhaustive ("nomeadamente"). -/
  | outraSuscetivelDeAfetar
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 31-A n.ºs 2 and 3 (vigor 2022-12-10). Whether there is anything that can indicate lack of
independence: functions in associated entities do not, on their own. The conclusion itself is left to judgment. -/
def haIndicioContraIndependencia (ss : List Situacao) : Bool := ss.any (· != .funcoesEmEntidadeAssociada)

/-- Source: DL 298/1992 [corpo] art. 32-A n.º 1 (vigor 2014-11-23). The BdP can order the provisional suspension of a member. -/
def podeSuspender (urgenciaJustificada riscoDeGraveDanoGestao riscoEstabilidadeFinanceira : Bool) : Bool :=
  urgenciaJustificada && (riscoDeGraveDanoGestao || riscoEstabilidadeFinanceira)

/-- Source: DL 298/1992 [corpo] art. 32-A n.º 2 (vigor 2014-11-23). The communication to the institution and to the member must
state that the suspension is preventive. -/
def comunicacaoRegular (aInstituicao aoTitular mencionaCaraterPreventivo : Bool) : Bool :=
  aInstituicao && aoTitular && mencionaCaraterPreventivo

/-- Course of a provisional suspension, in day numbers. -/
structure Suspensao where
  inicio : Nat
  levantadaPeloBdP : Option Nat := none
  autorizacaoRevogada : Option Nat := none
  /-- One of the measures of 32.º n.º 4 was adopted. -/
  medidaDo32 : Option Nat := none
  /-- A procedure to adopt one of the decisions of b) and c) was opened. -/
  procedimentoInstaurado : Option Nat := none

/-- Source: DL 298/1992 [corpo] art. 32-A n.º 3 (vigor 2014-11-23). The suspension has effect on day
`t`. It ends by an act of a) to c) done since it began, or once 30 days pass without a procedure;
one already open when it began also prevents that end. -/
def Suspensao.vigora (s : Suspensao) (t : Nat) : Bool :=
  let cessou := [s.levantadaPeloBdP, s.autorizacaoRevogada, s.medidaDo32].any
    (feitoEntreDia · s.inicio t)
  let semProcedimento :=
    decide (s.inicio + 30 < t) && !feitoAteDia s.procedimentoInstaurado (s.inicio + 30)
  decide (s.inicio ≤ t) && !cessou && !semProcedimento

/-! ## 33 — accumulation of posts -/

/-- Relation of the entity where the post is held with the credit institution (33 n.º 4). -/
inductive Enquadramento where
  /-- Same perimeter of consolidated supervision (the institution itself included). -/
  | perimetro
  /-- The institution has a qualified holding in the entity. -/
  | participacaoQualificada
  | autonoma
  deriving DecidableEq

/-- A post in a board or supervisory body. -/
structure Cargo where
  executivo : Bool
  enquadramento : Enquadramento
  /-- The entity's main object is not commercial. -/
  objetoNaoComercial : Bool := false
  /-- Serious risk of conflict of interests or of lack of availability (n.º 6, final part). -/
  riscoGrave : Bool := false

/-- Source: DL 298/1992 [corpo] art. 33 n.º 6 (vigor 2015-03-31). Posts in non-commercial entities do not count, unless they show
a serious risk. -/
def Cargo.conta (c : Cargo) : Bool := !c.objetoNaoComercial || c.riscoGrave

/-- A set of posts that counts as one: (executive, non-executive). -/
def comoUm (cs : List Cargo) : Nat × Nat := if cs.isEmpty then (0, 0) else if cs.any (·.executivo) then (1, 0) else (0, 1)

/-- Source: DL 298/1992 [corpo] art. 33 n.ºs 4 and 6 (vigor 2015-03-31). Number of executive and non-executive posts after
grouping. `conjuntoUnico`: the perimeter and the qualified holdings form a single post; otherwise one post each. -/
def contagem (conjuntoUnico : Bool) (cs : List Cargo) : Nat × Nat :=
  let cs := cs.filter (·.conta)
  let per := cs.filter (·.enquadramento == .perimetro)
  let qual := cs.filter (·.enquadramento == .participacaoQualificada)
  let aut := cs.filter (·.enquadramento == .autonoma)
  let exec := (aut.filter (·.executivo)).length
  let naoExec := (aut.filter (!·.executivo)).length
  if conjuntoUnico then
    let g := comoUm (per ++ qual)
    (g.1 + exec, g.2 + naoExec)
  else
    let g := comoUm per
    let q := comoUm qual
    (g.1 + q.1 + exec, g.2 + q.2 + naoExec)

/-- Source: DL 298/1992 [corpo] art. 33 n.ºs 3 and 7 (vigor 2015-03-31). At most one executive post with two non-executive ones, or
four non-executive ones; the BdP can authorize one more non-executive post. -/
def dentroDoLimite (autorizadoAdicional : Bool) (exec naoExec : Nat) : Bool :=
  let extra := if autorizadoAdicional then 1 else 0
  decide ((exec ≤ 1 ∧ naoExec ≤ 2 + extra) ∨ (exec = 0 ∧ naoExec ≤ 4 + extra))

/-- Source: DL 298/1992 [corpo] art. 33 n.ºs 3 to 7 (vigor 2015-03-31). Accumulation allowed: the limit binds only members of
significant institutions, and not those appointed in the context of extraordinary public financial support. -/
def acumulacaoPermitida (conjuntoUnico significativa designadoNoApoioPublico autorizadoAdicional : Bool)
    (cs : List Cargo) : Bool :=
  !significativa || designadoNoApoioPublico ||
    dentroDoLimite autorizadoAdicional (contagem conjuntoUnico cs).1 (contagem conjuntoUnico cs).2

/-- Whether the BdP can still oppose the new functions on day `t`, when it considers the
accumulation harmful to the functions already held. In an entity it supervises, it does so in the
authorization procedure; elsewhere, within 30 days of the communication, after which silence is
non-opposition. `suspensao`: days for which the 30 days were interrupted by BdP requests for
information (12.º-A n.ºs 2 and 3, at most 60).

Source: DL 298/1992 [corpo] art. 33 n.ºs 1, 10 and 11 (vigor 2015-03-31); DL 47344/1966 [anexo] art.
279 e) (vigor 1900-01-01). -/
def podeOporSe (C : Cal) (prejudicaFuncoes entidadeSupervisionada pedidoPendente : Bool)
    (comunicacao t : Nat) (suspensao : Nat := 0) : Bool :=
  prejudicaFuncoes && (if entidadeSupervisionada then pedidoPendente
    else decide (t ≤ fimPrazo C (comunicacao + 30 + suspensao)))

/-- Source: DL 298/1992 [corpo] art. 33 n.º 11 (vigor 2015-03-31). The institution told the BdP at least 30 days before the new
functions were due to start. -/
def comunicacaoAtempada (comunicacao inicioFuncoes : Nat) : Bool := decide (comunicacao + 30 ≤ inicioFuncoes)

/-- The limits of 33 n.ºs 3 and 7 amount to a budget in which an executive post weighs exactly two non-executive ones: four
units, or five with the additional authorization, and never two executive posts. -/
theorem art33_peso_executivo (adicional : Bool) (e n : Nat) :
    dentroDoLimite adicional e n = true ↔ e ≤ 1 ∧ 2 * e + n ≤ 4 + (if adicional then 1 else 0) := by
  cases adicional <;> simp [dentroDoLimite] <;> omega

/-- The two readings of 33 n.º 4 differ: an executive of the institution with a non-executive post in a company where it has a
qualified holding and two more elsewhere is within the limit if those two sets form one post, and over it otherwise. -/
theorem art33_leituras :
    let cs : List Cargo := [⟨true, .perimetro, false, false⟩, ⟨false, .participacaoQualificada, false, false⟩,
      ⟨false, .autonoma, false, false⟩, ⟨false, .autonoma, false, false⟩]
    acumulacaoPermitida true true false false cs = true ∧ acumulacaoPermitida false true false false cs = false := by
  decide

/-! ## 34 and 35-A — changes to the articles of association and dissolution -/

/-- A change to the articles of association. -/
inductive Alteracao where
  | firma
  | objeto (mudaTipoDeInstituicao : Bool)
  | sede (mesmoConcelho concelhoLimitrofe : Bool)
  | capital (antes depois : Cents)
  | categoriasDeAcoes
  | estruturaAdministracaoOuFiscalizacao
  | limitacaoDePoderes
  | dissolucao
  | outra
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Changes that need prior authorization of the BdP. A new seat
does not if it is in the same or a neighbouring municipality; capital only if reduced. -/
def Alteracao.exigeAutorizacao : Alteracao → Bool
  | .sede mesmo limitrofe => !(mesmo || limitrofe)
  | .capital antes depois => decide (depois < antes)
  | .outra => false
  | _ => true

/-- How the request is decided. -/
inductive Regime34 | livre | silencioAutoriza | regimeDeAutorizacaoInicial
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 34 n.º 2 (vigor 1900-01-01). A change of object that changes the type of institution follows
the rules on initial authorization; in the other cases silence authorizes. -/
def Alteracao.regime (a : Alteracao) : Regime34 :=
  if !a.exigeAutorizacao then .livre
  else match a with
    | .objeto true => .regimeDeAutorizacaoInicial
    | _ => .silencioAutoriza

/-- Last day for the BdP to object: 30 days from receipt of the request, plus the time the period
was stopped by requests for information (12.º-A n.ºs 2 and 3, at most 60 days).

Source: DL 298/1992 [corpo] art. 34 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def limiteObjecao34 (C : Cal) (pedido suspensao : Nat) : Nat :=
  fimPrazo C (pedido + 30 + suspensao)

/-- Source: DL 298/1992 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The change is deemed authorized on
day `t`: no objection from the request to the end of the period. -/
def alteracaoAutorizadaTacitamente (C : Cal) (a : Alteracao) (pedido suspensao : Nat)
    (objecao : Option Nat) (t : Nat) : Bool :=
  a.regime == .silencioAutoriza && decide (limiteObjecao34 C pedido suspensao < t) &&
    !feitoEntreDia objecao pedido (limiteObjecao34 C pedido suspensao)

/-- Projects that must be communicated under 35-A. -/
inductive Projeto where
  | dissolucaoVoluntaria
  /-- Closing of a branch of a credit institution; the flag says its seat is outside the European Union. -/
  | encerramentoDeSucursal (sedeForaDaUE : Bool)
  | outro

/-- Source: DL 298/1992 [corpo] art. 35-A (vigor 1900-01-01). First day on which the project can take effect after it is
communicated to the BdP: 90 days later for a voluntary dissolution and for the closing of a branch of a third-country
institution; `none` if the article does not apply. -/
def primeiroDiaEfetivacao (comunicacao : Nat) : Projeto → Option Nat
  | .dissolucaoVoluntaria | .encerramentoDeSucursal true => some (comunicacao + 90)
  | _ => none

/-- 34 and 35-A almost fit together. If the authorization to dissolve is requested on the day the
project is communicated, the last day to object is, at the latest, the first day on which the
dissolution can take effect or, if that is a Sunday or holiday, the next open day. This holds even
with the full 60 days of stoppage that 12.º-A n.º 3 allows (read as a suspension). -/
theorem dissolucao_tacita_ate_ao_dia_aberto (C : Cal) (d susp e : Nat) (h : susp ≤ 60)
    (he : primeiroDiaEfetivacao d .dissolucaoVoluntaria = some e) :
    limiteObjecao34 C d susp ≤ fimPrazo C e := by
  simp only [primeiroDiaEfetivacao, Option.some.injEq] at he
  exact Law.Prazos.roll_mono _ (by omega)

/-- With the 60 days of stoppage the last day to object can fall after the dissolution can take
effect: for a project of 3 March 2026 the 90th day is Monday 1 June, but for one of 2 March it is
Sunday 31 May, and the BdP can still object on the Monday. -/
example :
    let d := Date.toDays ⟨2026, 3, 2⟩
    primeiroDiaEfetivacao d .dissolucaoVoluntaria = some (Date.toDays ⟨2026, 5, 31⟩) ∧
      limiteObjecao34 pt d 60 = Date.toDays ⟨2026, 6, 1⟩ ∧
      limiteObjecao34 pt (d + 1) 60 = Date.toDays ⟨2026, 6, 1⟩ := by
  decide +kernel

/-! ## 35-E, 35-F and 35-G — financial holding companies -/

/-- Last day to decide on the authorization or the waiver: six months from receipt of the request.

Source: DL 298/1992 [corpo] art. 35-E n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteDecisao35E (C : Cal) (pedido : Date) : Date := fimPrazoData C (addMonths pedido 6)

/-- Last day to notify a reasoned refusal: four months from the request or, if it was incomplete,
from the complete information, and never after the period of n.º 1, the only limit while information
is missing.

Source: DL 298/1992 [corpo] art. 35-E n.º 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteNotificacaoRecusa35E (C : Cal) (pedido : Date) (informacoes : Informacoes) : Date :=
  match inicioDaContagem pedido informacoes with
  | some d => maisCedo (fimPrazoData C (addMonths d 4)) (limiteDecisao35E C pedido)
  | none => limiteDecisao35E C pedido

/-- Source: DL 298/1992 [corpo] art. 35-E n.ºs 2 and 4 (vigor 2022-12-10). Authorization must be refused if the requirements of
35.º-B n.º 3 are not met; the second component says whether the measures of 35.º-H can accompany the decision. -/
def recusa35E (requisitos35Bn3 medidasNecessarias : Bool) : Bool × Bool :=
  (!requisitos35Bn3, !requisitos35Bn3 && medidasNecessarias)

/-- Source: DL 298/1992 [corpo] art. 35-F n.º 1 (vigor 2022-12-10). The two authorities must act in concert: the consolidating
supervisor is not the competent authority of the Member State where the company is established. -/
def exigeDecisaoConjunta (supervisorConsolidacao autoridadeDoEstabelecimento : Nat) : Bool :=
  supervisorConsolidacao != autoridadeDoEstabelecimento

/-- Source: DL 298/1992 [corpo] art. 35-F n.º 2 (vigor 2022-12-10). When it is the consolidating supervisor, the BdP must assess the
requirements and send the assessment to the other authority. -/
def bdpTransmiteAvaliacao (bdp supervisorConsolidacao autoridadeDoEstabelecimento : Nat) : Bool :=
  exigeDecisaoConjunta supervisorConsolidacao autoridadeDoEstabelecimento && supervisorConsolidacao == bdp

/-- End of the two months from receipt of the assessment in which the authorities make every effort
to reach a joint decision.

Source: DL 298/1992 [corpo] art. 35-F n.º 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteDecisaoConjunta (C : Cal) (avaliacaoRecebida : Date) : Date :=
  fimPrazoData C (addMonths avaliacaoRecebida 2)

/-- Course of the joint procedure. -/
structure Processo35F where
  avaliacaoRecebida : Date
  decisaoConjunta : Option Date := none
  /-- Day on which the disagreement was referred to the EBA. -/
  submissaoEBA : Option Date := none
  /-- Day of the EBA decision. -/
  decisaoEBA : Option Date := none

/-- Source: DL 298/1992 [corpo] art. 35-F n.ºs 3, 5 and 8 (vigor 2022-12-10). The referral to the
EBA is admissible: within the two months that start with the assessment, and not after a joint
decision. -/
def submissaoAdmissivel (C : Cal) (p : Processo35F) : Bool :=
  match p.submissaoEBA with
  | none => false
  | some s => decide (p.avaliacaoRecebida ≤ s) &&
      decide (s ≤ limiteDecisaoConjunta C p.avaliacaoRecebida) &&
      match p.decisaoConjunta with
      | some c => decide (s ≤ c)
      | none => true

/-- Last day for the EBA decision, one month from receipt.

Source: DL 298/1992 [corpo] art. 35-F n.º 6 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteEBA (C : Cal) (rececao : Date) : Date := fimPrazoData C (addMonths rececao 1)

/-- State of the joint procedure after the two months. -/
inductive Desfecho35F where
  /-- Joint decision by agreement. -/
  | acordo
  /-- The authorities must adopt a joint decision in line with that of the EBA (n.º 7). -/
  | conformeEBA
  | aguardaEBA
  /-- No agreement and no admissible referral: the article names nobody to decide. -/
  | semDecisor
  deriving DecidableEq, Repr

/-- The EBA decided the matter referred to it: its decision is not from before the referral. -/
def decidiuEBA (p : Processo35F) : Bool :=
  match p.submissaoEBA, p.decisaoEBA with
  | some s, some d => decide (s ≤ d)
  | _, _ => false

/-- Source: DL 298/1992 [corpo] art. 35-F n.ºs 3 and 5 to 8 (vigor 2022-12-10). Outcome once the two
months are over. -/
def desfecho35F (C : Cal) (p : Processo35F) : Desfecho35F :=
  if submissaoAdmissivel C p then (if decidiuEBA p then .conformeEBA else .aguardaEBA)
  else if p.decisaoConjunta.isSome then .acordo else .semDecisor

/-- Source: DL 298/1992 [corpo] art. 35-G n.º 1 (vigor 2022-12-10). The coordinator's agreement is needed for a decision on a
mixed financial holding company under 35.º-B n.º 3, 35.º-D n.ºs 1 and 4 or 35.º-H, if the consolidating supervisor or the
competent authority of the Member State of establishment is not the coordinator. -/
def exigeAcordoDoCoordenador (companhiaMista decisaoAbrangida : Bool)
    (supervisorConsolidacao autoridadeDoEstabelecimento coordenador : Nat) : Bool :=
  companhiaMista && decisaoAbrangida &&
    (supervisorConsolidacao != coordenador || autoridadeDoEstabelecimento != coordenador)

/-- Last day for the EBA or the EIOPA to settle a disagreement with the coordinator, one month from
receipt; `none` if no referral is due.

Source: DL 298/1992 [corpo] art. 35-G n.º 2 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def limiteDesacordoCoordenador (C : Cal) (acordoNecessario coordenadorConcorda : Bool)
    (rececao : Date) : Option Date :=
  if acordoNecessario && !coordenadorConcorda then some (fimPrazoData C (addMonths rececao 1))
  else none

/-! ## 37, 40 and 42 — branches abroad -/

/-- Outcome for the institution that wants to open a branch or change its elements. -/
inductive Resposta | pendente | comunicada | recusada | recusaPresumida
  deriving DecidableEq, Repr

/-- Last day for the BdP to pass the information to the host supervisor: three months from receipt,
or one month for a change to the elements communicated (plus any interruption under 12.º-A n.º 2,
which covers one-month periods).

Source: DL 298/1992 [corpo] art. 37 n.º 1 (vigor 2014-11-23); art. 40 n.º 2 (vigor 2014-11-23); DL
47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def limiteComunicacao (C : Cal) (alteracao : Bool) (rececao : Date) (suspensao : Nat := 0) : Date :=
  fimPrazoData C
    (if alteracao then (addMonths rececao 1).addDays suspensao else addMonths rececao 3)

/-- Last day for the CMVM opinion, which the BdP must request before the communication if the
programme includes intermediation in financial instruments: one month, or 15 days for a change.
`none`: no opinion needed.

Source: DL 298/1992 [corpo] art. 37 n.º 3 (vigor 2014-11-23); art. 40 n.º 2 (vigor 2014-11-23); DL
47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def limiteParecerCMVM (C : Cal) (programaIncluiIntermediacao alteracao : Bool)
    (pedidoDeParecer : Date) : Option Date :=
  if !programaIncluiIntermediacao then none
  else some (fimPrazoData C
    (if alteracao then pedidoDeParecer.addDays 15 else addMonths pedidoDeParecer 1))

/-- Source: DL 298/1992 [corpo] art. 37 n.º 1 (vigor 2014-11-23); art. 40 n.º 2 (vigor 2014-11-23).
Position on day `t`. A communication or a refusal counts if made from the receipt to the end of
the period.

After it, the communication is presumed refused (38.º n.º 3, which 40 n.º 2 also applies to
changes). `suspensao`: days for which the one month of a change was interrupted by BdP requests for
information (12.º-A n.ºs 2 and 3, at most 60; the three months of 37.º n.º 1 are not covered by
12.º-A n.º 2). -/
def respostaUE (C : Cal) (alteracao : Bool) (rececao : Date) (comunicacao recusa : Option Date)
    (t : Date) (suspensao : Nat := 0) : Resposta :=
  let lim := limiteComunicacao C alteracao rececao suspensao
  if feitoEntre comunicacao rececao lim && feitoAte comunicacao t then .comunicada
  else if feitoEntre recusa rececao lim && feitoAte recusa t then .recusada
  else if lim < t then .recusaPresumida else .pendente

/-- Elements communicated about a branch. -/
inductive Elemento where
  | pais
  | programaDeAtividades
  | endereco
  | gerentes
  /-- Deposit guarantee scheme that protects the depositors of the branch (37 n.º 2). -/
  | sistemaGarantiaDepositos
  deriving DecidableEq

/-- Notice of a change. -/
structure Aviso where
  data : Date
  escrito : Bool
  aoBdP : Bool
  aAutoridadeDeAcolhimento : Bool

/-- Branch in the European Union: a change to the programme, the address, the managers or the
deposit guarantee scheme must be notified in writing, at least one month ahead, to the BdP and to
the host supervisor.

Source: DL 298/1992 [corpo] art. 40 n.º 1 (vigor 2014-11-23); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def avisoRegularUE (e : Elemento) (modificacao : Date) (a : Option Aviso) : Bool :=
  e == .pais || match a with
    | some a => a.escrito && a.aoBdP && a.aAutoridadeDeAcolhimento &&
        decide (a.data ≤ mesesAntes modificacao 1)
    | none => false

/-- Branch in a third country: the same for the programme, the address and the managers, with notice
to the BdP only.

Source: DL 298/1992 [corpo] art. 42 n.º 6 (vigor 2014-11-23); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def avisoRegularPaisTerceiro (e : Elemento) (modificacao : Date) (a : Option Aviso) : Bool :=
  e == .pais || e == .sistemaGarantiaDepositos || match a with
    | some a => a.escrito && a.aoBdP && decide (a.data ≤ mesesAntes modificacao 1)
    | none => false

/-- For a change on 28 February 2026 the notice is due by 28 January. One of 31 January is late,
although one month counted from it also ends on 28 February. -/
example :
    let aviso (d : Nat) : Option Aviso := some ⟨⟨2026, 1, d⟩, true, true, true⟩
    avisoRegularUE .endereco ⟨2026, 2, 28⟩ (aviso 28) = true ∧
      avisoRegularUE .endereco ⟨2026, 2, 28⟩ (aviso 31) = false ∧
      avisoRegularPaisTerceiro .endereco ⟨2026, 2, 28⟩ (aviso 31) = false := by
  decide

/-- Position of a request for a branch in a third country. -/
inductive Resposta42 | pendente | aceite | recusada | recusadaPorSilencio
  deriving DecidableEq, Repr

/-- The decision is taken within three months of the request (notified with the elements of 36.º);
after that, silence means refusal. `decisao`: day, and whether favourable. A decision presupposes
the request, so an earlier one is not one on it.

Source: DL 298/1992 [corpo] art. 42 n.ºs 1 and 3 (vigor 2014-11-23); DL 47344/1966 [anexo] art. 279
c), e) (vigor 1900-01-01). -/
def resposta42 (C : Cal) (pedido : Date) (decisao : Option (Date × Bool)) (t : Date) : Resposta42 :=
  let lim := fimPrazoData C (addMonths pedido 3)
  match decisao with
  | some (d, favoravel) =>
    if pedido ≤ d ∧ d ≤ lim ∧ d ≤ t then (if favoravel then .aceite else .recusada)
    else if lim < t then .recusadaPorSilencio else .pendente
  | none => if lim < t then .recusadaPorSilencio else .pendente

/-- Source: DL 298/1992 [corpo] art. 42 n.ºs 2 and 4 (vigor 2014-11-23). An express refusal is valid if it rests on a well-founded
reason (such as inadequate structures or finances, or obstacles to supervision), is reasoned, and is notified. -/
def recusaExpressaValida42 (motivoFundado fundamentada notificada : Bool) : Bool :=
  motivoFundado && fundamentada && notificada

/-- Source: DL 298/1992 [corpo] art. 42 n.º 5 (vigor 2014-11-23). The branch can only carry out operations that the institution is
authorized to carry out in Portugal and that are in the programme of activities. -/
def operacaoPermitida42 (autorizadaEmPortugal constaDoPrograma : Bool) : Bool := autorizadaEmPortugal && constaDoPrograma

/-! ## Acts before the event -/

/-- An act from before the request, or from before the suspension, changes nothing. -/
theorem atos_anteriores_nao_contam :
    let antigo : Date := ⟨2020, 1, 1⟩
    let pedido : Date := ⟨2026, 1, 10⟩
    indeferimentoTacito pt pedido .naoPedidas (some antigo) ⟨2026, 8, 1⟩ = true ∧
      autorizacaoTacita .alteracao 100 230 (some 99) 231 = true ∧
      autorizacaoPreviaCaducou pt 100 (some 99) 170 = true ∧
      alteracaoAutorizadaTacitamente pt .firma 100 0 (some 99) 140 = true ∧
      submissaoAdmissivel pt { avaliacaoRecebida := pedido, submissaoEBA := some antigo } = false ∧
      desfecho35F pt { avaliacaoRecebida := pedido, submissaoEBA := some ⟨2026, 2, 10⟩,
                       decisaoEBA := some antigo } = .aguardaEBA ∧
      respostaUE pt false pedido (some antigo) none ⟨2026, 5, 1⟩ = .recusaPresumida ∧
      resposta42 pt pedido (some (antigo, true)) ⟨2026, 5, 1⟩ = .recusadaPorSilencio ∧
      Suspensao.vigora { inicio := 100, levantadaPeloBdP := some 99 } 110 = true := by
  decide +kernel

end Law.Acts.DL_298_1992.P001
