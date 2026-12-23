import Law.Civil.GeralObrigacoes
import Law.Financeiro.RGICSF
import Law.Prazos.Counting

/-!
# RGICSF: impediments to resolvability and MREL (DL 298/1992 [corpo], arts. 138-AK to 138-BA)

"MREL" abbreviates "requisito mínimo de fundos próprios e créditos elegíveis"; "BdP" the Banco de Portugal.

## Formalized
* 138-AK (vigor 2022-12-10): notice of substantial impediments, the 4-month and 15-day proposals, the
  alternative measures, the 1-month implementation plan, the condition for approving the resolution plan.
* 138-AL (vigor 2022-12-10): the group procedure: time limits of the parent, time limits of the joint decision,
  referral to the EBA ("ABE"), individual decision, addressees.
* 138-AM (vigor 1900-01-01): prohibition of distributions above the MREL maximum distributable amount, monthly
  reassessment, the nine-month rule and its "duas condições" exception.
* 138-AO (vigor 2025-03-22): MREL as two percentages, liquidation entities, the 7 % deduction threshold.
* 138-AR (vigor 2025-03-22): eligible elements of subsidiaries, the consolidated cap, the guaranteed commitment.
* 138-AS (vigor 2025-03-22): criteria and the sufficiency test of n.º 2.
* 138-AV (vigor 2025-03-22): the MREL sums of resolution entities, the market-confidence amount, n.º 10.
* 138-BA (vigor 1900-01-01): subordination amount of the other resolution entities and its cap.

## Modelling choices and readings
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte». The
  periods of AK, AL and AM are set in this act and no article of this module has a special rule, so
  weekends and holidays count (`Date.addDays`) and art. 87 c) of the CPA, which suspends the count
  on those days, does not apply. Months end on the corresponding day (`addMonths`, Código Civil 279
  c)). The end of a period for an act (AK n.ºs 2, 3 and 9; AL n.ºs 6, 9, 12 and 15) moves from a
  Sunday or holiday to the next open day (`fimPrazo`, Código Civil 279 e)), for any calendar `C`,
  and is given as a day number. The month of AL n.º 12 a) ii) starts on the day on which the period
  of n.º 6 in fact ends, after any move.
* The «15 dias» of AK n.º 3 and AL n.ºs 9 and 12 b) are counted as 15. Código Civil 279 d) takes
  «quinze dias» as two weeks, but only «em caso de dúvida»; here the number is written and art. 12-A
  n.º 1 says that the days are continuous.
* AL n.º 12 sets «prazos de conciliação na aceção da legislação da União Europeia». They are set in
  this act too, so they are counted in the same way; that legislation is not in the database.
* Art. 12-A n.ºs 2 and 3: the periods «de 30 dias ou de um mês estabelecidos no presente diploma
  para o exercício de competências conferidas ao Banco de Portugal» are interrupted, for at most 60
  days in all, whenever BdP asks the interested parties for information it considers necessary to
  the procedure. They do not reach the month of AK n.º 9 (the entity's) nor that of AL n.º 15 (the
  EBA's). Whether they reach the month of AL n.º 12 a) ii), for a decision that BdP takes jointly
  with other authorities, is not settled by the text; no interruption is added here, nor to the
  monthly reassessments of AM n.ºs 5 and 7, which are a frequency and do not move either.
* The nine months of AM n.º 6 and the maturities of AR n.ºs 1 b) and 6 f) are lengths of time
  between two dates, not periods for an act; they also run by calendar date.
* Amounts taken from Regulation (UE) 575/2013 (total risk exposure, leverage exposure, requirements of its art. 92,
  eligibility under its arts. 72-A to 72-C and 197) are inputs: that text is not in the database.
* Judgments left to the authorities ("eficazmente", "adequado", "exequível e credível", "coerente com a estratégia
  de resolução", "considere") are named `Bool` fields.
* AK n.ºs 2 and 3 are read as cumulative duties with separate deadlines.
* AL n.º 15: the EBA's "prazo de um mês" has no stated start; it is counted from the referral.
* AL n.º 12 a): observations after the period of n.º 6 are treated as not presented. In b),
  measures presented after the 15 days of n.º 9 still open the period of the joint decision: the
  text counts it «da apresentação dos elementos», without asking that they come in time.
* AL n.º 12: observations or measures handed in before the report or the notice was received count
  as presented on the day of receipt, so that the parent is not worse off for coming early. The
  other reading leaves them out, because n.º 6 speaks of the «impedimentos identificados no
  relatório».
* AL n.ºs 12 and 15, joint decision: it counts only if taken within the period of n.º 12, because
  n.º 15 opens the individual decision «na falta de uma decisão conjunta nos prazos referidos no n.º
  12». It is an agreement between authorities, not an answer, so one from before the report counts.
* AL n.º 14, question put to the EBA: «durante os prazos estabelecidos no n.º 12» is read as from
  the receipt of the report or notice to the end of the period. To the letter the start would be
  that of the period of n.º 12, which only begins with the observations, the measures or the end of
  n.º 6. In the procedure of n.º 9 no period runs while the parent has not presented the elements,
  and `questaoTempestiva` refuses the question.
* AL n.ºs 14 and 15: a joint decision taken in time after a question was put to the EBA is applied.
  In the other reading of n.º 14 («aguarda pela decisão […] e decide em conformidade com a mesma»)
  the EBA's decision is awaited all the same. If the EBA is silent for a month, BdP decides
  individually even while the period of n.º 12 still runs: n.º 15 joins the two cases with «ou».
* AM n.º 2 b): "se a obrigação de pagamento tiver sido constituída num momento …" is read as qualifying only the
  payment of variable remuneration, not the creation of new obligations.
* AO n.º 9: "a média dos 12 meses anteriores" is read as applying to both terms of the comparison; the other reading is
  `deducaoDevida_sóDenominador`, and `limiar7_leituras` shows that they can differ.
* AO n.ºs 8 and 9: below 7 % the holding falls back on n.º 7 (no deduction).
* AV n.º 10: a) and b) are cumulative, so the two amounts are added (the excluded credits absorb no loss).
* In the DB text of AO, "liquidação8", "Depósitos9", "n.º 111" are footnote marks glued to the text ("n.º 1").

## Notes (not findings)
Properties that are not defects of the law: `excecao_exige_perturbacao` (138-AM n.º 6),
`situacaoAM_implica_15_dias`, `percentagem_teto_dobro`, `teto_BA_redundante`. (138-AM n.º 6: the
nine months run from the institution's own notice, so `deveExercer` is false without one, although
the discretionary power of n.º 1 does not depend on it.)

## Findings
* `n3b_literal_vazia`, `n3_literal_teto_inutil` (138-AR n.º 3): depends on the reading. The cap
  subtracts two amounts: a) «Os créditos emitidos pela entidade que cumpre o requisito […] e por ela
  subscritos» and b) «O montante dos fundos próprios emitidos nos termos da alínea b) do número
  anterior».
  - to the letter, both are empty for what the subsidiary issues. N.º 2 b) covers only credits that
    satisfy n.º 1 a), and n.º 1 a) iii) requires that they «não são, nem tenham sido, elegíveis para
    os fundos próprios», so no own funds are issued under it; and a) makes the same entity issuer
    and subscriber. Nothing is subtracted and the cap is the whole requirement of the subsidiary;
  - «nos termos da alínea b)» may identify only the subscribers named there, the «acionistas da
    entidade em causa não pertencentes ao mesmo grupo de resolução», so b) is the own funds issued
    to them; and a) may be read like the parallel rule of 138-AQ n.º 6 b), «emitidos ou celebrados a
    favor daquela entidade», as in `termoA_coerente`. Both amounts then exist. No defect.
* `mrel_sem_proposta_sem_prazo`, against `geral_silencio_tem_prazo` (138-AL n.º 12): depends on the
  reading. When the parent stays silent, n.º 12 a) ii) gives the authorities one month «a contar do
  termo do prazo estabelecido no n.º 6»; n.º 12 b) counts its 15 days «a contar da apresentação dos
  elementos referidos no n.º 9» and says nothing about a parent that presents none, although n.º 9
  obliges it to do so within 15 days.
  - to the letter, the period of b) does not start without that presentation, so neither n.º 14 nor
    the individual decision of n.º 15 («Na falta de uma decisão conjunta nos prazos referidos no
    n.º 12») is triggered by the silence. A joint decision remains possible at any time;
  - the 15 days of b) count from the end of the 15 days of n.º 9, as a) ii) does for the general
    procedure: n.ºs 14 and 15 then apply as usual. No defect beyond the missing words in b).
* `periodo_um_ano_divergencia` (138-AV n.º 8 b)): the increase looks at "um período **inferior** a
  um ano", while the amount it adjusts (n.º 6) and the same rule for subsidiaries (138-BD n.º 8 b))
  say "não superior a um ano". Depends on the reading. If the period of n.º 8 b) is the same one as
  in n.º 6 and in 138-BD n.º 8 b), the texts disagree exactly for a period of one year, a drafting
  mismatch of small effect. If each period qualifies another object (n.º 6 the access to financing,
  n.º 8 b) the continuity of the critical functions), each applies as written and the difference is
  one of wording only.

## Left out
* AK n.º 7: the wording of each measure is kept only as a constructor, its stated purpose being one `Bool`.
* AL n.ºs 1, 3, 4, 5 and 13 (joint work in the college, contents of the report, cooperation, forwarding of reports,
  request for EBA assistance): no condition to decide. AL n.º 10 repeats the effectiveness test of AK n.º 5.
* AV n.ºs 5 and 9: they say which data BdP uses (latest reported values, adjusted for the strategy; arts. 145-U and Lei
  63-A/2008); the post-resolution amounts are therefore inputs. AS n.ºs 3 and 4 are revoked.
* 138-AN (how the maximum distributable amount is calculated) and 138-BC (who the subsidiaries are).
-/

namespace Law.Acts.DL_298_1992.P005
open Law
open Law.Civil.GeralObrigacoes (addMonths)
open Law.Prazos (Cal roll ccOpen)

/-- End of a period for an act whose last day is `ultimo` (a day number): that day or, if it is a
Sunday or holiday, the next open day.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazo (C : Cal) (ultimo : Nat) : Nat := roll (ccOpen C) ultimo

/-- Sum of a list of amounts. -/
def soma : List Cents → Cents
  | [] => 0
  | x :: xs => x + soma xs

/-! ## 138-AK: reduction or removal of impediments (single entity) -/

/-- The entity's position as to buffers and MREL, used by AK n.º 3 and AM n.º 1. -/
structure SituacaoReservas where
  /-- meets the combined buffer requirement considered in addition to the requirements of art. 138-AA n.º 7 (and
  each of these) -/
  cumpreComAA7 : Bool
  /-- meets it considered in addition to the MREL set under art. 138-AO n.º 2 a) -/
  cumpreComMREL : Bool
  /-- meets the requirements of arts. 92-A and 494 of Regulation 575/2013 (true when they do not apply to it) -/
  cumpreRegulamento92A : Bool
  /-- meets the MREL itself -/
  cumpreMREL : Bool
  deriving DecidableEq, Repr

inductive DestinatarioAK
  | entidade | autoridadeSupervisao | autoridadesResolucaoSucursaisSignificativas
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 1 (vigor 2022-12-10). The finding of substantial impediments is regular
only after the assessment and, where the ECB is the supervisor of the institution, after consulting it. -/
def determinacaoRegular (avaliacaoFeita bceSupervisor bceConsultado : Bool) : Bool :=
  avaliacaoFeita && (!bceSupervisor || bceConsultado)

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 1 (vigor 2022-12-10). Who is notified when BdP finds substantial
impediments: the entity, the supervisor and the resolution authorities of significant EU branches, if any. -/
def destinatariosN1 (impedimentosSubstanciais temSucursaisSignificativas : Bool) : List DestinatarioAK :=
  if impedimentosSubstanciais then
    [.entidade, .autoridadeSupervisao] ++
      (if temSucursaisSignificativas then [.autoridadesResolucaoSucursaisSignificativas] else [])
  else []

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 3 a) and b) (vigor 2022-12-10). The cases in which the 15-day
proposal is due: a) buffer met on top of the own-funds requirements but not on top of the risk-based MREL; or b) breach
of the requirements of the Regulation or of the MREL. -/
def casoN3 (s : SituacaoReservas) : Bool :=
  (s.cumpreComAA7 && !s.cumpreComMREL) || (!s.cumpreRegulamento92A || !s.cumpreMREL)

inductive Proposta
  /-- n.º 2: "medidas para reduzir ou eliminar os impedimentos identificados" -/
  | reduzirImpedimentos
  /-- n.º 3: "medidas para assegurar o cumprimento" of the MREL and of the combined buffer requirement -/
  | cumprirMREL
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AK n.ºs 2 and 3, with art. 12-A n.º 1 (vigor 2022-12-10).
What the entity must present to BdP and until when, both periods counted from receipt of the notice
of n.º 1: four months, and 15 continuous days in the cases of n.º 3. -/
def propostasDevidas (C : Cal) (rececao : Date) (s : SituacaoReservas) : List (Proposta × Nat) :=
  (.reduzirImpedimentos, fimPrazo C (addMonths rececao 4).toDays) ::
    (if casoN3 s then [(.cumprirMREL, fimPrazo C (rececao.toDays + 15))] else [])

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 4 (vigor 2022-12-10). The proposal of n.º 3 must state the timetable of
the measures, taking into account the grounds of the impediments; n.º 2 has no such requirement. -/
def propostaCompleta (p : Proposta) (calendarioComFundamentos : Bool) : Bool :=
  match p with
  | .reduzirImpedimentos => true
  | .cumprirMREL => calendarioComFundamentos

/-- The thirteen measures of AK n.º 7, a) to m). -/
inductive Medida
  | a_contratosFinanciamentoOuServicos
  | b_limitarExposicoes
  | c_informacaoAdicional
  | d_alienarAtivos
  | e_limitarOuCessarAtividades
  | f_limitarLinhasOuProdutos
  | g_alterarEstruturas
  | h_constituirCompanhiaFinanceiraMae
  | i_planoRestabelecerMREL
  | j_constituirCreditosElegiveis
  | k_outrasMedidasMREL
  | l_alterarVencimentos
  | m_companhiaFinanceiraSeparada
  deriving DecidableEq, Repr

/-- What BdP must weigh before imposing measures (AK n.º 8), each true when weighed. -/
structure PonderacaoN8 where
  /-- a) risks of the impediments for financial stability -/
  riscosEstabilidade : Bool
  /-- b) i) effects on the entity's activity, stability and contribution to the economy -/
  efeitosEntidade : Bool
  /-- b) ii) effects on the internal market for financial services -/
  efeitosMercadoInterno : Bool
  /-- b) iii) effects on financial stability in other Member States and in the Union -/
  efeitosEstadosMembros : Bool
  deriving DecidableEq, Repr

def PonderacaoN8.completa (p : PonderacaoN8) : Bool :=
  p.riscosEstabilidade && p.efeitosEntidade && p.efeitosMercadoInterno && p.efeitosEstadosMembros

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 7 (vigor 2022-12-10). Preconditions of a measure. `finalidade`:
the purpose written in the alínea, where it has one (a, c, g, i to l), is pursued. Alínea m) also requires the entity
to be a subsidiary of a "companhia mista" and the separate holding to be necessary ("caso seja necessário para
facilitar a sua resolução e evitar" negative effects on the non-financial part of the group). -/
def medidaDisponivel (m : Medida) (finalidade filialDeCompanhiaMista necessariaParaResolucao : Bool) : Bool :=
  match m with
  | .a_contratosFinanciamentoOuServicos | .c_informacaoAdicional | .g_alterarEstruturas
  | .i_planoRestabelecerMREL | .j_constituirCreditosElegiveis | .k_outrasMedidasMREL
  | .l_alterarVencimentos => finalidade
  | .m_companhiaFinanceiraSeparada => filialDeCompanhiaMista && necessariaParaResolucao
  | .b_limitarExposicoes | .d_alienarAtivos | .e_limitarOuCessarAtividades | .f_limitarLinhasOuProdutos
  | .h_constituirCompanhiaFinanceiraMae => true

/-- Outcome of the assessment of AK n.ºs 5 and 6. -/
inductive ResultadoAvaliacao
  /-- the proposed measures "reduzem ou eliminam eficazmente os impedimentos" -/
  | medidasAdequadas
  /-- they do not: BdP notifies the entity and requires specific alternative measures -/
  | exigirAlternativas
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AK n.ºs 5 and 6 (vigor 2022-12-10). BdP assesses the measures proposed under
n.ºs 2 and 3; if it finds them ineffective it must notify the entity and require alternatives. -/
def avaliacaoPropostas (eficazes : Bool) : ResultadoAvaliacao :=
  if eficazes then .medidasAdequadas else .exigirAlternativas

/-- Source: DL 298/1992 [corpo] art. 138-AK n.ºs 6, 7, 8 and 10 (vigor 2022-12-10). A requirement of alternative
measures is regular when the proposals were found ineffective, every measure is available, its adequacy, necessity
and reasonableness are reasoned, the weighing of n.º 8 was done and, if the institution carries on financial
intermediation or has instruments admitted to a regulated market, the CMVM was consulted beforehand. -/
def exigenciaRegular (eficazes medidasDisponiveis fundamentaAdequacao fundamentaNecessidade
    fundamentaRazoabilidade : Bool) (p : PonderacaoN8)
    (intermediacaoFinanceira emiteAdmitidosNegociacao cmvmConsultada : Bool) : Bool :=
  decide (avaliacaoPropostas eficazes = .exigirAlternativas) && medidasDisponiveis &&
    (fundamentaAdequacao && fundamentaNecessidade && fundamentaRazoabilidade) && p.completa &&
    (!(intermediacaoFinanceira || emiteAdmitidosNegociacao) || cmvmConsultada)

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 9, with art. 12-A n.º 1 (vigor 2022-12-10). Last day
for the entity's implementation plan: one month after receipt of the notice of n.º 6. -/
def prazoPlanoExecucao (C : Cal) (rececaoN6 : Date) : Nat :=
  fimPrazo C (addMonths rececaoN6 1).toDays

/-- A notice received on 1 April 2026 gives until Saturday 2 May, because 1 May is a holiday. -/
example :
    prazoPlanoExecucao Law.Prazos.pt ⟨2026, 4, 1⟩ = Date.toDays ⟨2026, 5, 2⟩ := by decide +kernel

/-- Source: DL 298/1992 [corpo] art. 138-AK n.º 11 (vigor 2022-12-10). With substantial impediments, the resolution plan
can be approved only if a) the proposed measures were considered adequate or b) alternative measures were required
under n.º 6. `avaliacao` is `none` while BdP has not assessed any proposal. -/
def podeAprovarPlano (impedimentosSubstanciais : Bool) (avaliacao : Option ResultadoAvaliacao)
    (alternativasExigidas : Bool) : Bool :=
  !impedimentosSubstanciais || decide (avaliacao = some .medidasAdequadas) ||
    (decide (avaliacao = some .exigirAlternativas) && alternativasExigidas)

/-! ## 138-AL: groups -/

/-- The two procedures of AL. -/
inductive Via
  /-- n.ºs 3 and 6: report to the parent undertaking -/
  | geral
  /-- n.ºs 7 and 9: impediments of art. 138-AK n.º 3 (buffers / MREL) -/
  | mrel
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AL n.ºs 6, 7 and 9, with art. 12-A n.º 1 (vigor
2022-12-10). Last day for the EU parent undertaking: four months from receipt of the report (it
"pode" present observations and alternative measures), or 15 continuous days from receipt of the
notice of n.º 7 (it must present measures and their timetable). -/
def prazoEmpresaMae (C : Cal) (v : Via) (rececao : Date) : Nat :=
  match v with
  | .geral => fimPrazo C (addMonths rececao 4).toDays
  | .mrel => fimPrazo C (rececao.toDays + 15)

/-- Source: DL 298/1992 [corpo] art. 138-AL n.ºs 2, 8 and 10 (vigor 2022-12-10). Prior consultations: the supervisory
college and the supervision and resolution authorities of significant branches (so far as relevant to them) before the joint decision; the
authority of the resolution entity (when different) and those of its subsidiaries in the resolution group before the
notice of n.º 7; the ECB before assessing the proposals, when it is the supervisor. -/
def consultasPrevias (colegioSupervisao sucursaisRelevantes autoridadesSucursais : Bool) (v : Via)
    (autoridadeEntidadeDiferente autoridadeEntidade autoridadesFiliais bceSupervisor bce : Bool) : Bool :=
  colegioSupervisao && (!sucursaisRelevantes || autoridadesSucursais) &&
    (match v with
      | .geral => true
      | .mrel => (!autoridadeEntidadeDiferente || autoridadeEntidade) && autoridadesFiliais) &&
    (!bceSupervisor || bce)

/-- Source: DL 298/1992 [corpo] art. 138-AL n.º 9 a) and b) (vigor 2022-12-10). What the parent must present in the MREL
procedure: the measures and their timetable, taking into account the grounds of the impediments. -/
def elementosN9 (propostaMedidas calendarioComFundamentos : Bool) : Bool :=
  propostaMedidas && calendarioComFundamentos

/-- Source: DL 298/1992 [corpo] art. 138-AL n.º 12, with art. 12-A n.º 1 (vigor 2022-12-10). Last
day for the joint decision. a) i) four months from the observations of n.º 6; a) ii) without them,
one month from the end of the period of n.º 6; b) 15 continuous days from the elements of n.º 9
(`none`: they were not presented and no period runs).

What was handed in before `rececao` counts from that day. -/
def prazoDecisaoConjunta (C : Cal) (v : Via) (rececao : Date) (apresentacao : Option Date) :
    Option Nat :=
  let inicio := fun entrega : Date => if entrega ≤ rececao then rececao else entrega
  let semObservacoes :=
    fimPrazo C (addMonths (Date.ofDays (prazoEmpresaMae C .geral rececao)) 1).toDays
  match v, apresentacao with
  | .geral, some o =>
      if o.toDays ≤ prazoEmpresaMae C .geral rececao then
        some (fimPrazo C (addMonths (inicio o) 4).toDays)
      else some semObservacoes
  | .geral, none => some semObservacoes
  | .mrel, some o => some (fimPrazo C ((inicio o).toDays + 15))
  | .mrel, none => none

/-- Observations of August 2025 on a report received on 1 January 2026 count from that day: the
period ends on 2 May (1 May is a holiday), not in 2025. Measures of 2 January for a notice received
on the 20th also count from the 20th. -/
example :
    prazoDecisaoConjunta Law.Prazos.pt .geral ⟨2026, 1, 1⟩ (some ⟨2025, 8, 1⟩) =
      some (Date.toDays ⟨2026, 5, 2⟩) ∧
    prazoDecisaoConjunta Law.Prazos.pt .mrel ⟨2026, 1, 20⟩ (some ⟨2026, 1, 2⟩) =
      some (Date.toDays ⟨2026, 2, 4⟩) := by decide +kernel

/-- The period can end after eight months from the receipt of the report, because each end moves on
its own: with a report received on 1 January 2026, observations are still in time on Saturday 2
May, and the joint decision on 2 September. -/
example :
    prazoDecisaoConjunta Law.Prazos.pt .geral ⟨2026, 1, 1⟩ (some ⟨2026, 5, 2⟩) =
      some (Date.toDays ⟨2026, 9, 2⟩) ∧
    addMonths ⟨2026, 1, 1⟩ 8 = ⟨2026, 9, 1⟩ := by decide +kernel

/-- A referral to the EBA and, if already taken, the date of its decision. -/
structure QuestaoABE where
  submissao : Date
  decisao : Option Date
  deriving DecidableEq, Repr

/-- What BdP must do at a given moment. -/
inductive Passo
  | aplicaDecisaoConjunta
  | prossegueConciliacao
  | aguardaABE
  | decideConformeABE
  | decideIndividualmente
  deriving DecidableEq, Repr

/-- Dates of one group procedure. -/
structure ProcessoAL where
  via : Via
  /-- receipt of the report of n.º 3 or of the notice of n.º 7 -/
  rececao : Date
  /-- observations of n.º 6 or elements of n.º 9 -/
  apresentacao : Option Date
  conjunta : Option Date
  abe : Option QuestaoABE

/-- The period for the joint decision as known on `hoje`: what the parent presents later does not
count yet.

Source: DL 298/1992 [corpo] art. 138-AL n.º 12 (vigor 2022-12-10). -/
def ProcessoAL.prazo (C : Cal) (p : ProcessoAL) (hoje : Date) : Option Nat :=
  prazoDecisaoConjunta C p.via p.rececao (p.apresentacao.filter fun o => decide (o ≤ hoje))

/-- On `hoje` there is a joint decision, taken within the period of n.º 12. Where no period runs
(`none`), any joint decision counts.

Source: DL 298/1992 [corpo] art. 138-AL n.ºs 12, 15 (vigor 2022-12-10). -/
def conjuntaNoPrazo (prazo : Option Nat) (conjunta : Option Date) (hoje : Date) : Bool :=
  match conjunta with
  | none => false
  | some d =>
      decide (d ≤ hoje) && (match prazo with | some l => decide (d.toDays ≤ l) | none => true)

/-- A question already put to the EBA by `hoje` counts if put "antes da tomada da decisão conjunta"
and "durante os prazos estabelecidos no n.º 12", here from the receipt of the report or notice on.

Source: DL 298/1992 [corpo] art. 138-AL n.º 14 (vigor 2022-12-10). -/
def questaoTempestiva (C : Cal) (p : ProcessoAL) (q : QuestaoABE) (hoje : Date) : Bool :=
  decide (p.rececao ≤ q.submissao) && decide (q.submissao ≤ hoje) &&
    (match p.prazo C hoje with | some l => decide (q.submissao.toDays ≤ l) | none => false) &&
    (match p.conjunta with | some d => decide (q.submissao < d) | none => true)

/-- Last day for the EBA's decision: one month, counted here from the question.

Source: DL 298/1992 [corpo] art. 138-AL n.º 15, art. 12-A n.º 1 (vigor 2022-12-10). -/
def limiteABE (C : Cal) (q : QuestaoABE) : Nat := fimPrazo C (addMonths q.submissao 1).toDays

/-- By `hoje` the EBA has answered the question, within the month. A decision from before the
question is not an answer to it: «aguarda pela decisão a tomar».

Source: DL 298/1992 [corpo] art. 138-AL n.ºs 14, 15 (vigor 2022-12-10). -/
def respostaABE (C : Cal) (q : QuestaoABE) (hoje : Date) : Bool :=
  match q.decisao with
  | some e =>
      decide (q.submissao ≤ e) && decide (e.toDays ≤ limiteABE C q) && decide (e ≤ hoje)
  | none => false

/-- BdP's next step on day `hoje`. A joint decision taken in time is applied. With a timely question
BdP waits for the EBA and follows its decision; if none comes within one month, it decides
individually. Without a question, it decides individually once the period of n.º 12 is over.

The individual decision is on the alternative measures of 138.º-AK n.ºs 6 and 7.

Source: DL 298/1992 [corpo] art. 138-AL n.ºs 12, 14 and 15 (vigor 2022-12-10). -/
def passo (C : Cal) (p : ProcessoAL) (hoje : Date) : Passo :=
  let prazo := p.prazo C hoje
  let semABE : Passo :=
    match prazo with
    | some l => if hoje.toDays ≤ l then .prossegueConciliacao else .decideIndividualmente
    | none => .prossegueConciliacao
  if conjuntaNoPrazo prazo p.conjunta hoje then .aplicaDecisaoConjunta
  else
    match p.abe with
    | none => semABE
    | some q =>
      if questaoTempestiva C p q hoje then
        if respostaABE C q hoje then .decideConformeABE
        else if hoje.toDays ≤ limiteABE C q then .aguardaABE
        else .decideIndividualmente
      else semABE

/-- Report received on 2 January 2026 and no observations, so the period for the joint decision
ends on 2 June. A joint decision of 20 May counts from that day on, and one of 2027 comes too late.
-/
example :
    let decidida := fun conjunta : Date =>
      passo Law.Prazos.pt ⟨.geral, ⟨2026, 1, 2⟩, none, some conjunta, none⟩
    decidida ⟨2026, 5, 20⟩ ⟨2026, 3, 1⟩ = .prossegueConciliacao ∧
    decidida ⟨2026, 5, 20⟩ ⟨2026, 5, 20⟩ = .aplicaDecisaoConjunta ∧
    decidida ⟨2027, 5, 28⟩ ⟨2027, 5, 28⟩ = .decideIndividualmente := by decide +kernel

/-- In the same procedure, a question of 30 May does not count on 1 March. One of 10 May, answered
on 5 June, is waited for on 12 May. An EBA decision of 2020 is no answer, and a question of 2020 is
outside the period. -/
example :
    let perguntada := fun submissao decisao : Date =>
      passo Law.Prazos.pt ⟨.geral, ⟨2026, 1, 2⟩, none, none, some ⟨submissao, some decisao⟩⟩
    perguntada ⟨2026, 5, 30⟩ ⟨2026, 6, 5⟩ ⟨2026, 3, 1⟩ = .prossegueConciliacao ∧
    perguntada ⟨2026, 5, 10⟩ ⟨2026, 6, 5⟩ ⟨2026, 5, 12⟩ = .aguardaABE ∧
    perguntada ⟨2026, 5, 10⟩ ⟨2026, 6, 5⟩ ⟨2026, 6, 5⟩ = .decideConformeABE ∧
    perguntada ⟨2026, 5, 10⟩ ⟨2020, 1, 1⟩ ⟨2026, 5, 12⟩ = .aguardaABE ∧
    perguntada ⟨2020, 1, 1⟩ ⟨2020, 1, 10⟩ ⟨2026, 3, 1⟩ = .prossegueConciliacao := by decide +kernel

/-- The capacities in which BdP may act under AL n.ºs 14 to 17. -/
inductive Qualidade
  | autoridadeGrupo
  | autoridadeEntidadeResolucao
  | autoridadeFilialNaoIdentificada
  deriving DecidableEq, Repr

inductive DestinatarioAL
  | entidadeEmCausa | filialEmCausa | entidadeResolucaoDoGrupo | autoridadeDaEntidadeResolucao | autoridadeGrupo
  | supervisorConsolidado | abe | autoridadesFiliais | autoridadesSucursaisSignificativas
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AL n.ºs 16 and 17 (vigor 2022-12-10). Who is told of the individual decision.
`autoridadesDiferentes`: the group-level authority is not the authority of the resolution entity. -/
def comunicaDecisaoIndividual (q : Qualidade) (autoridadesDiferentes : Bool) : List DestinatarioAL :=
  match q with
  | .autoridadeGrupo | .autoridadeEntidadeResolucao => [.entidadeEmCausa]
  | .autoridadeFilialNaoIdentificada =>
      [.filialEmCausa, .entidadeResolucaoDoGrupo, .autoridadeDaEntidadeResolucao] ++
        (if autoridadesDiferentes then [.autoridadeGrupo] else [])

/-- Source: DL 298/1992 [corpo] art. 138-AL n.º 11 (vigor 2022-12-10). As group-level authority BdP forwards the
parent's proposals (n.ºs 6 and 9) to these addressees; branches' authorities only so far as relevant to them. -/
def comunicaPropostas (q : Qualidade) (relevantesParaSucursais : Bool) : List DestinatarioAL :=
  match q with
  | .autoridadeGrupo => [.supervisorConsolidado, .abe, .autoridadesFiliais] ++
      (if relevantesParaSucursais then [.autoridadesSucursaisSignificativas] else [])
  | _ => []

/-- Source: DL 298/1992 [corpo] art. 138-AL n.ºs 12, 15 and 18 (vigor 2022-12-10). Joint and individual decisions are
definitive for the authorities, whichever of the two it is; the joint one must be reasoned and notified to the parent,
the individual one reasoned and taken with regard to the other authorities' opinions and reservations. -/
def decisaoDefinitivaRegular (conjunta fundamentada notificadaEmpresaMae atendePareceres : Bool) : Bool :=
  fundamentada && (if conjunta then notificadaEmpresaMae else atendePareceres)

/-- **Finding that depends on the reading.** In the MREL procedure, if the parent presents nothing
and the period of n.º 12 b) starts only with that presentation (`prazoDecisaoConjunta` encodes this
reading), no day comes on which BdP is called to decide individually, even if a question is put to
the EBA. No defect if the period then counts from the end of the 15 days of n.º 9. -/
theorem mrel_sem_proposta_sem_prazo (C : Cal) (rececao hoje : Date) (abe : Option QuestaoABE) :
    passo C ⟨.mrel, rececao, none, none, abe⟩ hoje = .prossegueConciliacao := by
  cases abe <;>
    simp [passo, conjuntaNoPrazo, questaoTempestiva, ProcessoAL.prazo, prazoDecisaoConjunta]

/-- The contrast: in the general procedure the parent's silence leads to an individual decision as
soon as the four months and then the one month have passed. -/
theorem geral_silencio_tem_prazo (C : Cal) (rececao hoje : Date)
    (h : ∀ l, prazoDecisaoConjunta C .geral rececao none = some l → l < hoje.toDays) :
    passo C ⟨.geral, rececao, none, none, none⟩ hoje = .decideIndividualmente := by
  have hl := Nat.not_le.mpr (h _ rfl)
  simp only [passo, conjuntaNoPrazo, ProcessoAL.prazo, Option.filter]
  simp [prazoDecisaoConjunta, hl]

/-! ## 138-AM: restriction of distributions -/

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 1 (vigor 1900-01-01). The situation in which BdP may act: the combined
buffer is met together with each requirement of 138.º-AA n.º 7, but not when the MREL of 138.º-AO n.º 2 a) is
added. -/
def situacaoN1 (s : SituacaoReservas) : Bool := s.cumpreComAA7 && !s.cumpreComMREL

/-- Acts by which value leaves the institution. -/
inductive Acto
  | distribuicaoCET1
  /-- new obligation to pay variable remuneration or discretionary pension benefits -/
  | constituirObrigacaoRemuneracaoOuPensao
  /-- payment of variable remuneration; the field says whether the obligation arose while the combined buffer
  requirement was not met -/
  | pagarRemuneracaoVariavel (obrigacaoConstituidaEmIncumprimento : Bool)
  | pagamentoAT1
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 2 a) to c) (vigor 1900-01-01). The acts that can be prohibited. -/
def Acto.proibivel : Acto → Bool
  | .distribuicaoCET1 | .constituirObrigacaoRemuneracaoOuPensao | .pagamentoAT1 => true
  | .pagarRemuneracaoVariavel emIncumprimento => emIncumprimento
  | .outro => false

/-- Source: DL 298/1992 [corpo] art. 138-AM n.ºs 1 and 2 (vigor 1900-01-01). A set of acts breaches a prohibition that
BdP has validly issued when the covered acts together exceed the MREL maximum distributable amount `mmd` (calculated
under the next article). Without the situation of n.º 1 there is no power, and without its exercise no limit here. -/
def violaProibicao (s : SituacaoReservas) (bdpProibiu : Bool) (mmd : Cents) (actos : List (Acto × Cents)) : Prop :=
  situacaoN1 s = true ∧ bdpProibiu = true ∧
    mmd < soma ((actos.filter (fun x => x.1.proibivel)).map Prod.snd)

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 3 (vigor 1900-01-01). The institution must tell BdP "imediatamente" that
it is in the situation of n.º 1. -/
def deveComunicar (s : SituacaoReservas) (jaComunicou : Bool) : Bool := situacaoN1 s && !jaComunicou

/-- The elements BdP considers under AM n.º 4, each true when considered. -/
structure AvaliacaoN4 where
  /-- a) reason, duration and size of the breach and its impact on resolvability -/
  incumprimento : Bool
  /-- b) evolution of the financial situation and probability of risk of insolvency -/
  evolucaoFinanceira : Bool
  /-- c) prospect of compliance within a reasonable time -/
  perspetivaCumprimento : Bool
  /-- d) whether the inability to replace credits is idiosyncratic or due to market disturbance -/
  causaIncapacidade : Bool
  /-- e) adequacy and proportionality of the exercise of the power -/
  proporcionalidade : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 4 (vigor 1900-01-01). The assessment, due without undue delay, is
complete when a), b), c) and e) were considered, and d) too where the institution cannot replace credits that stop
being eligible. -/
def avaliacaoN4Completa (a : AvaliacaoN4) (incapazDeSubstituirCreditos : Bool) : Bool :=
  a.incumprimento && a.evolucaoFinanceira && a.perspetivaCumprimento &&
    (!incapazDeSubstituirCreditos || a.causaIncapacidade) && a.proporcionalidade

/-- Source: DL 298/1992 [corpo] art. 138-AM n.ºs 5 and 7 (vigor 1900-01-01). Last day for the next reassessment: at least
monthly while the situation of n.º 1 lasts (n.º 5), and monthly for a decision not to exercise the power under n.º 6
(n.º 7). `none`: nothing to reassess. -/
def proximaReavaliacao (s : SituacaoReservas) (naoExercicioN6 : Bool) (ultima : Date) :
    Option Date :=
  if situacaoN1 s || naoExercicioN6 then some (addMonths ultima 1) else none

/-- Facts behind the conditions of AM n.º 6, as BdP considers them. -/
structure FactosN6 where
  /-- a serious disturbance of financial markets caused general tension in several segments -/
  perturbacaoGrave : Bool
  /-- the breach is due to it -/
  incumprimentoDevido : Bool
  /-- it caused more volatile prices of the institution's instruments, or higher costs for it -/
  volatilidadeOuCustos : Bool
  /-- it caused a full or partial market closure that keeps the institution from issuing -/
  encerramentoImpedeEmissao : Bool
  /-- that closure also affects other entities -/
  encerramentoAtingeOutras : Bool
  /-- the disturbance keeps the institution from issuing enough to cure the breach -/
  impedeMontanteSuficiente : Bool
  /-- the exercise of the power harms part of the banking sector, potentially affecting financial stability -/
  repercussoesSetor : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 6 a) to e) (vigor 1900-01-01). The five conditions. b) and d) speak of
"a perturbação a que se refere" a), and c) of "o encerramento" of b), so they presuppose them. -/
def condicoesN6 (f : FactosN6) : List Bool :=
  [f.perturbacaoGrave && f.incumprimentoDevido,
   f.perturbacaoGrave && f.volatilidadeOuCustos && f.encerramentoImpedeEmissao,
   f.perturbacaoGrave && f.encerramentoImpedeEmissao && f.encerramentoAtingeOutras,
   f.perturbacaoGrave && f.impedeMontanteSuficiente,
   f.repercussoesSetor]

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 6 (vigor 1900-01-01). "pelo menos, duas das seguintes condições". -/
def excecaoN6 (f : FactosN6) : Bool := decide (2 ≤ (condicoesN6 f).count true)

/-- Source: DL 298/1992 [corpo] art. 138-AM n.º 6 (vigor 1900-01-01). BdP must exercise the power of n.º 1 when the breach
lasts more than nine months counted from the institution's notice of n.º 3, unless the exception applies. -/
def deveExercer (s : SituacaoReservas) (comunicacao : Option Date) (hoje : Date)
    (f : FactosN6) : Bool :=
  situacaoN1 s && !excecaoN6 f &&
    (match comunicacao with
      | some d => decide (addMonths d 9 < hoje)
      | none => false)

/-- Four of the five conditions depend on a serious market disturbance, so "two of five" cannot be met without one: harm to
the banking sector (e)) is never enough to spare the institution. -/
theorem excecao_exige_perturbacao (f : FactosN6) (h : excecaoN6 f = true) : f.perturbacaoGrave = true := by
  obtain ⟨p, a, b, e, o, i, r⟩ := f
  revert h; revert p a b e o i r; decide

/-- An institution in the situation of AM n.º 1 is always in the case of AK n.º 3 a): if BdP notifies impediments to its
resolvability, it has the 15-day duty as well as the four-month one. -/
theorem situacaoAM_implica_15_dias (C : Cal) (rececao : Date) (s : SituacaoReservas)
    (h : situacaoN1 s = true) :
    (Proposta.cumprirMREL, fimPrazo C (rececao.toDays + 15)) ∈ propostasDevidas C rececao s := by
  have : casoN3 s = true := by
    unfold situacaoN1 at h; unfold casoN3; rw [h]; rfl
  simp [propostasDevidas, this]

/-! ## 138-AO: the requirement -/

/-- Source: DL 298/1992 [corpo] art. 138-AO n.ºs 1 and 2 (vigor 2025-03-22). The MREL set by BdP, met "em base permanente":
on every day the own funds and eligible credits reach both a) `pctRisco` of the total risk exposure and b) `pctExposicao`
of the total exposure measure (milli-percent). -/
def cumpreMREL (pctRisco pctExposicao : Rate) (elementos posicoesRisco exposicaoTotal : Date → Cents) : Prop :=
  ∀ d, scaled (posicoesRisco d) pctRisco ≤ 100000 * elementos d ∧
    scaled (exposicaoTotal d) pctExposicao ≤ 100000 * elementos d

/-- Source: DL 298/1992 [corpo] art. 138-AO n.ºs 3 and 4 (vigor 2025-03-22). When a requirement of amount `m` can be set: for
other institutions always; for a liquidation entity it does not apply, unless BdP considers it adequate (having regard to
financial stability and contagion) and sets, on an individual basis, more than the amount that suffices to absorb losses
(138.º-AS n.º 2 a)). -/
def requisitoAdmissivel (liquidacao consideraAdequado baseIndividual : Bool) (absorcaoPerdas m : Cents) : Prop :=
  liquidacao = false ∨ (consideraAdequado = true ∧ baseIndividual = true ∧ absorcaoPerdas < m)

/-- Elements a liquidation entity may use. -/
inductive ElementoLiquidacao
  | fundosProprios
  /-- credit; the field says whether it meets art. 72-A of Regulation 575/2013, leaving aside art. 72-B n.º 2 b) and d) -/
  | credito72A (cumpre : Bool)
  /-- credit; the field says whether it is one of those of art. 138-AQ n.ºs 2, 3 and 4 -/
  | instrumentoDividaAQ (cumpre : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AO n.º 5 (vigor 2025-03-22). Elements with which a liquidation entity meets a
requirement set under n.º 4 ("um ou mais"). -/
def ElementoLiquidacao.releva : ElementoLiquidacao → Bool
  | .fundosProprios => true
  | .credito72A b => b
  | .instrumentoDividaAQ b => b

/-- Source: DL 298/1992 [corpo] art. 138-AO n.º 6 (vigor 2025-03-22). Arts. 77 n.º 2 and 78-A of Regulation 575/2013 (prior
permission) do not apply to liquidation entities for which no requirement was set. -/
def aplicaAutorizacaoPrevia (liquidacao requisitoDeterminado : Bool) : Bool := !liquidacao || requisitoDeterminado

/-- Monthly averages of AO n.º 9 are compared through the sums over the 12 months: `participacoes` are the aggregate own-funds
holdings in such liquidation entities and `totais` the own funds and credits meeting the criteria of art. 138-AR n.º 1. -/
structure Media12 where
  participacoes : Fin 12 → Cents
  totais : Fin 12 → Cents

def soma12 (f : Fin 12 → Cents) : Cents := soma (List.ofFn f)

/-- Source: DL 298/1992 [corpo] art. 138-AO n.º 9 (vigor 2025-03-22). The deduction applies only if the aggregate holdings are
"igual ou superior a 7 %" of the total, calculated on 31 December as the average of the 12 previous months (both terms
averaged). -/
def deducaoDevida (m : Media12) : Bool := decide (7 * soma12 m.totais ≤ 100 * soma12 m.participacoes)

/-- Other reading of n.º 9: only the total is averaged, and the holdings are those of 31 December (the last month). -/
def deducaoDevida_sóDenominador (m : Media12) : Bool :=
  decide (7 * soma12 m.totais ≤ 100 * (12 * m.participacoes 11))

inductive Tratamento
  /-- general rules of Regulation 575/2013 -/
  | regimeGeral
  /-- n.º 7: "não podem ser deduzidas" -/
  | naoDeduz
  /-- n.º 8: the holding is deducted -/
  | deduz
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AO n.ºs 7, 8 and 9 (vigor 2025-03-22). Treatment of a holding in an instrument issued
by a subsidiary. n.ºs 7 and 8 concern only subsidiaries that are liquidation entities without a requirement: no deduction,
except that an entity not identified as a resolution entity, but subsidiary of one (or of a third-country entity that would
be one), deducts own-funds instruments (not eligible credits) of subsidiaries of the same resolution group, once the 7 %
threshold is reached. -/
def tratamentoParticipacao (filialLiquidacao filialComRequisito : Bool)
    (detentorResolucao detentorFilialDeResolucaoOuEquiparada mesmoGrupoResolucao instrumentoFundosProprios : Bool)
    (m : Media12) : Tratamento :=
  if !filialLiquidacao || filialComRequisito then .regimeGeral
  else if !detentorResolucao && detentorFilialDeResolucaoOuEquiparada && mesmoGrupoResolucao &&
      instrumentoFundosProprios && deducaoDevida m then .deduz
  else .naoDeduz

/-- The two readings of "a média dos 12 meses anteriores" can give opposite results: holdings of 1 for eleven months and 8 in
December, against a constant total of 100, are under 7 % on average but over it at the year end. -/
theorem limiar7_leituras :
    let m : Media12 := ⟨fun i => if i = 11 then 800 else 100, fun _ => 10000⟩
    deducaoDevida m = false ∧ deducaoDevida_sóDenominador m = true := by decide

/-! ## 138-AR: eligible elements of subsidiaries -/

/-- Who subscribed the instrument. -/
inductive Titular
  /-- the resolution entity of the same resolution group, directly -/
  | resolucaoDireta
  /-- the resolution entity, indirectly through entities of the group; the field says whether these are included in the
  consolidation of the entity that meets the requirement on a consolidated basis (only used by n.ºs 2 and 3) -/
  | resolucaoIndireta (viaConsolidacao : Bool)
  /-- another shareholder of the entity, outside the resolution group -/
  | acionistaForaDoGrupo
  | outro
  deriving DecidableEq, Repr

/-- A credit tested against AR n.º 1 a). -/
structure CreditoAR where
  /-- within the scope of bail-in -/
  incluidoRecapitalizacaoInterna : Bool
  titular : Titular
  /-- write-down or conversion (art. 145-I) would endanger the control of the resolution entity over the entity -/
  reducaoAfetaControlo : Bool
  /-- ii) arts. 72-A to 72-C of Regulation 575/2013, without art. 72-B n.º 2 b), c), k), l), m) and n.ºs 3 to 5 -/
  cumpreElegibilidade : Bool
  /-- iii) ranks below the credits that do not meet i) -/
  graduacaoInferior : Bool
  /-- iii) is, or has been, eligible for the entity's own funds -/
  elegivelOuFoiFundosProprios : Bool
  /-- iv) write-down or conversion is consistent with the resolution strategy -/
  coerenteEstrategia : Bool
  /-- v) purchase financed, directly or indirectly, by the entity -/
  financiadoPelaEntidade : Bool
  /-- vi) terms, or the entity otherwise, indicate early repayment outside insolvency or liquidation -/
  indicaReembolsoAntecipado : Bool
  /-- vii) holder may accelerate payments outside insolvency or liquidation -/
  permiteAceleracao : Bool
  /-- viii) interest or dividends vary with the credit quality of the entity or of its parent -/
  remuneracaoSegueRisco : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 1 a) i) (vigor 2025-03-22). The proviso on control is attached to the
instruments held by the other shareholders. -/
def CreditoAR.condicaoI (c : CreditoAR) : Bool :=
  match c.titular with
  | .resolucaoDireta | .resolucaoIndireta _ => true
  | .acionistaForaDoGrupo => !c.reducaoAfetaControlo
  | .outro => false

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 1 a) (vigor 2025-03-22). All of i) to viii); iv) also fails when control
would be endangered ("designadamente por não colocar em causa a relação de controlo"). -/
def CreditoAR.cumpreA (c : CreditoAR) : Bool :=
  c.incluidoRecapitalizacaoInterna && c.condicaoI && c.cumpreElegibilidade &&
    (c.graduacaoInferior && !c.elegivelOuFoiFundosProprios) && (c.coerenteEstrategia && !c.reducaoAfetaControlo) &&
    !c.financiadoPelaEntidade && !c.indicaReembolsoAntecipado && !c.permiteAceleracao && !c.remuneracaoSegueRisco

/-- The kinds of element of AR n.º 1. -/
inductive ElementoAR
  /-- a) -/
  | credito (c : CreditoAR)
  /-- b) tier 2 instruments with their maturity; the first field is compliance with art. 72-A n.º 1 b) of the Regulation -/
  | tier2Residual (cumpre72A : Bool) (vencimento : Date)
  /-- c) -/
  | cet1
  /-- d) additional tier 1 and tier 2 own funds: subscribed by an entity of the same resolution group, or not -/
  | at1OuTier2 (subscritorDoGrupo reducaoAfetaControlo : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 1 (vigor 2025-03-22). Whether an element counts, on day `hoje`, for the own
funds and eligible credits of an entity of 138.º-BC: a) credits; b) tier 2 with residual maturity "superior a um ano";
c) CET1; d) AT1 and tier 2 held in the group, or outside it if control is not endangered. -/
def ElementoAR.releva (hoje : Date) : ElementoAR → Bool
  | .credito x => x.cumpreA
  | .tier2Residual cumpre venc => cumpre && decide (addMonths hoje 12 < venc)
  | .cet1 => true
  | .at1OuTier2 doGrupo afeta => doGrupo || !afeta

/-- The issuer of a liability looked at by AR n.ºs 2 and 3. -/
inductive Emitente
  /-- the subsidiary established in the Union and included in the consolidation -/
  | filial
  /-- the entity that meets the requirement on a consolidated basis -/
  | entidadeConsolidante
  deriving DecidableEq, Repr

/-- A liability with its issuer and amount. -/
structure Emissao where
  emitente : Emitente
  credito : CreditoAR
  montante : Cents
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 2 a) (vigor 2025-03-22). Credits of the subsidiary that meet n.º 1 a) and are
held by the resolution entity directly, or indirectly through entities not included in the consolidation. -/
def Emissao.n2a (e : Emissao) : Bool :=
  decide (e.emitente = .filial) && e.credito.cumpreA &&
    decide (e.credito.titular = .resolucaoDireta ∨ e.credito.titular = .resolucaoIndireta false)

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 2 b) (vigor 2025-03-22). Credits of the subsidiary that meet n.º 1 a) and are
held by its shareholders outside the resolution group. -/
def Emissao.n2b (e : Emissao) : Bool :=
  decide (e.emitente = .filial) && e.credito.cumpreA && decide (e.credito.titular = .acionistaForaDoGrupo)

def total (p : Emissao → Bool) (es : List Emissao) : Cents := soma ((es.filter p).map Emissao.montante)

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 3 (vigor 2025-03-22). Maximum of the credits of n.º 2: the requirement
applicable to the subsidiary minus a) the credits held by the consolidating entity and b) the own funds. Never below zero. -/
def tetoN3 (requisitoFilial termoA termoB : Cents) : Cents := max 0 (requisitoFilial - (termoA + termoB))

/-- Source: DL 298/1992 [corpo] art. 138-AR n.ºs 2 and 3 (vigor 2025-03-22). Credits of a subsidiary included in the amount of
an entity that meets the requirement on a consolidated basis (138.º-BC n.º 4): those of n.º 2 up to the cap of n.º 3. -/
def creditosIncluidos (baseConsolidada : Bool) (es : List Emissao) (teto : Cents) : Cents :=
  if baseConsolidada then min (total (fun e => e.n2a || e.n2b) es) teto else 0

/-- Term a) of n.º 3 read coherently (as in art. 138-AQ n.º 6 b)): credits issued by the subsidiary and held through the
consolidating entity or others within its consolidation. -/
def termoA_coerente (es : List Emissao) : Cents :=
  total (fun e => decide (e.emitente = .filial) && !e.credito.elegivelOuFoiFundosProprios &&
    decide (e.credito.titular = .resolucaoIndireta true)) es

/-- Term a) of n.º 3 as written: "créditos emitidos pela entidade que cumpre o requisito … e por ela subscritos, direta ou
indiretamente, através de outras entidades … incluídas na consolidação". -/
def termoA_literal (es : List Emissao) : Cents :=
  total (fun e => decide (e.emitente = .entidadeConsolidante) && !e.credito.elegivelOuFoiFundosProprios &&
    decide (e.credito.titular = .resolucaoIndireta true)) es

/-- Term b) of n.º 3 as written: own funds issued "nos termos da alínea b) do número anterior", that is, of n.º 2 b). -/
def termoB_literal (es : List Emissao) : Cents :=
  total (fun e => e.credito.elegivelOuFoiFundosProprios && e.n2b) es

theorem soma_filter_falso (p : Emissao → Bool) (es : List Emissao) (h : ∀ e ∈ es, p e = false) : total p es = 0 := by
  have : es.filter p = [] := by
    rw [List.filter_eq_nil_iff]; intro e he; simp [h e he]
  simp [total, this, soma]

/-- **Finding that depends on the reading.** If n.º 3 b) means own funds that are also credits of
n.º 2 b), they do not exist: n.º 2 b) admits only credits meeting n.º 1 a), which excludes
everything that is or was eligible as own funds. The term is not empty if n.º 3 b) takes from n.º 2
b) only who the subscribers are. -/
theorem n3b_literal_vazia (es : List Emissao) : termoB_literal es = 0 := by
  apply soma_filter_falso
  intro e _
  cases h : e.credito.elegivelOuFoiFundosProprios <;> simp [Emissao.n2b, CreditoAR.cumpreA, h]

/-- **Finding that depends on the reading.** With both alíneas read literally, nothing issued by the
subsidiary is ever subtracted: the cap equals the subsidiary's whole requirement, even if own funds
and intragroup credits already cover it. Not so in the reading of `n3b_literal_vazia` without
defect. -/
theorem n3_literal_teto_inutil (req : Cents) (hreq : 0 ≤ req) (es : List Emissao) (h : ∀ e ∈ es, e.emitente = .filial) :
    tetoN3 req (termoA_literal es) (termoB_literal es) = req := by
  have hA : termoA_literal es = 0 := by
    apply soma_filter_falso; intro e he; simp [h e he]
  rw [hA, n3b_literal_vazia]
  unfold tetoN3; unfold Cents at *; omega

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 4 (vigor 2025-03-22). When the joint decision may let an entity of 138.º-BC
meet part of its MREL with instruments subscribed outside the resolution group: consistency with the strategy, and the
resolution entity has not subscribed, directly or indirectly, a sufficient amount. Only part of the requirement. -/
def cumprimentoForaDoGrupo (previstoNaDecisaoConjunta coerenteEstrategia : Bool)
    (subscritoPelaResolucao suficiente requisito foraDoGrupo : Cents) : Prop :=
  previstoNaDecisaoConjunta = true ∧ coerenteEstrategia = true ∧ subscritoPelaResolucao < suficiente ∧
    foraDoGrupo < requisito

/-- The commitment ("compromisso") of the resolution entity and its collateral. -/
structure Compromisso where
  /-- MREL of the subsidiary that the commitment replaces -/
  requisitoSubstituido : Cents
  montante : Cents
  /-- amount of the financial guarantee under DL 105/2004 -/
  garantia : Cents
  /-- collateral meets art. 197 of Regulation 575/2013 -/
  objetoElegivel : Bool
  /-- value of the collateral after sufficiently prudent haircuts -/
  valorAposMargens : Cents
  onerado : Bool
  vencimentoObjeto : Date
  impedimentoExecucao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 6 a), c) to g) (vigor 2025-03-22). Requirements of the commitment on day
`hoje`: amount at least the replaced requirement; guarantee of at least 50 % of the commitment; eligible collateral worth at
least the guarantee after haircuts, unencumbered, maturing in more than one year, enforceable without impediment. -/
def Compromisso.valido (hoje : Date) (k : Compromisso) : Prop :=
  k.requisitoSubstituido ≤ k.montante ∧ k.montante ≤ 2 * k.garantia ∧ k.objetoElegivel = true ∧
    k.garantia ≤ k.valorAposMargens ∧ k.onerado = false ∧
    addMonths hoje 12 < k.vencimentoObjeto ∧
    k.impedimentoExecucao = false

/-- Source: DL 298/1992 [corpo] art. 138-AR n.ºs 5 and 6 (vigor 2025-03-22). BdP may let the MREL of a subsidiary be replaced,
in whole or in part, by the commitment when both entities, of the same resolution group, are established in Portugal and
the resolution entity meets its own MREL. -/
def podePermitirCompromisso (hoje : Date)
    (mesmoGrupoResolucao filialEmPortugal resolucaoEmPortugal resolucaoCumpreMREL : Bool)
    (requisitoFilial : Cents) (k : Compromisso) : Prop :=
  mesmoGrupoResolucao = true ∧ filialEmPortugal = true ∧ resolucaoEmPortugal = true ∧ resolucaoCumpreMREL = true ∧
    k.requisitoSubstituido ≤ requisitoFilial ∧ k.valido hoje

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 6 b) (vigor 2025-03-22). Day on which the commitment becomes payable: the
subsidiary's inability to meet its obligations or the determination under 145.º-I n.º 2, whichever comes first. -/
def exigivelDesde (impossibilidade determinacao : Option Date) : Option Date :=
  match impossibilidade, determinacao with
  | some a, some b => some (if a ≤ b then a else b)
  | some a, none => some a
  | none, b => b

/-- Source: DL 298/1992 [corpo] art. 138-AR n.º 7 (vigor 2025-03-22). If BdP asks for it, the absence of impediments of n.º 6 g)
must be shown by an independent, reasoned legal opinion or in another way. -/
def provaN7 (bdpExige parecerIndependente outraDemonstracao : Bool) : Bool :=
  !bdpExige || parecerIndependente || outraDemonstracao

/-! ## 138-AS: general criteria -/

/-- The criteria of AS n.º 1: a) to c) are results to be ensured, d) and e) are factors to consider. -/
structure CriteriosAS where
  /-- a) the group can be resolved by applying resolution measures to the resolution entity -/
  grupoResoluvel : Bool
  /-- b) the resolution entities and their subsidiaries have enough to absorb losses and restore the ratios needed to keep the
  authorization -/
  suficienciaGrupo : Bool
  /-- c) the plan foresees that certain credits may be excluded from bail-in or transferred -/
  planoPreveExclusaoOuTransferencia : Bool
  /-- c) the resolution entity has enough own funds and other eligible credits for that case -/
  suficienciaComExclusoes : Bool
  /-- d) size, business model, funding model and risk profile were considered -/
  ponderouPerfil : Bool
  /-- e) effects of its failure on financial stability (contagion) were considered -/
  ponderouContagio : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AS n.º 1 (vigor 2025-03-22). A determination respects the criteria; c) matters only
when the resolution plan foresees exclusions or transfers. -/
def CriteriosAS.respeitados (k : CriteriosAS) : Bool :=
  k.grupoResoluvel && k.suficienciaGrupo && (!k.planoPreveExclusaoOuTransferencia || k.suficienciaComExclusoes) &&
    k.ponderouPerfil && k.ponderouContagio

/-- Source: DL 298/1992 [corpo] art. 138-AS n.º 2 (vigor 2025-03-22). If the resolution plan foresees resolution measures or the
powers of 145.º-I, the amount must suffice a) to absorb in full the expected losses and b) to bring own funds back to the
level needed to keep the authorization and the activity for a period (`periodo`, in days, at most a year of `ano` days). The
same euro cannot do both, so the two are added (as 138.º-AV does). -/
def suficienteAS2 (planoPreveMedidas : Bool) (perdasPrevistas reforco : Cents) (periodo ano : Nat) (m : Cents) : Prop :=
  planoPreveMedidas = true → perdasPrevistas + reforco ≤ m ∧ periodo ≤ ano

/-! ## 138-AV: resolution entities -/

/-- Amounts of the requirements of a resolution entity, consolidated at resolution-group level, before and after the preferred
resolution strategy (the latter as estimated by BdP under n.º 5). -/
structure RequisitosAV where
  /-- art. 92 n.º 1 c) of Regulation 575/2013 (total capital ratio), as an amount -/
  fundosTotais : Cents
  /-- additional own-funds requirements -/
  adicionais : Cents
  /-- art. 92 n.º 1 d) of the Regulation (leverage ratio), as an amount -/
  alavancagem : Cents
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AV n.º 7 (vigor 2025-03-22). Adequate market-confidence amount: the combined buffer
requirement minus the institution-specific countercyclical buffer, both after the strategy. -/
def confiancaMercado (reservaCombinadaPos contraciclicaPos : Cents) : Cents := reservaCombinadaPos - contraciclicaPos

/-- What BdP decides on the increase of AV n.º 6. -/
inductive AjusteN6
  /-- no increase (n.º 6 says "pode") -/
  | semAumento
  /-- the amount of n.º 7 -/
  | adequado
  /-- n.º 8 a): a lower amount -/
  | reduzido (x : Cents)
  /-- n.º 8 b): a higher amount -/
  | aumentado (x : Cents)
  deriving DecidableEq, Repr

/-- Amount added to n.º 1 b). -/
def AjusteN6.valor (cm : Cents) : AjusteN6 → Cents
  | .semAumento => 0
  | .adequado => cm
  | .reduzido x => x
  | .aumentado x => x

/-- Source: DL 298/1992 [corpo] art. 138-AV n.ºs 6 and 8 (vigor 2025-03-22). When the increase is valid. Reduced: it is feasible
and credible that the lower amount suffices for autonomous market funding, without extraordinary public support beyond the
Resolution Fund, and for the critical functions. Increased: the higher amount is necessary for both, for a period (days) which
n.º 8 b) wants "inferior a um ano". -/
def AjusteN6.valido (cm : Cents) (menorSuficiente maiorNecessario : Bool) (periodo ano : Nat) : AjusteN6 → Prop
  | .semAumento => True
  | .adequado => periodo ≤ ano
  | .reduzido x => menorSuficiente = true ∧ 0 ≤ x ∧ x < cm ∧ periodo ≤ ano
  | .aumentado x => maiorNecessario = true ∧ cm < x ∧ periodo < ano

/-- Source: DL 298/1992 [corpo] art. 138-AV n.ºs 1 and 6 (vigor 2025-03-22). Risk-based MREL amount: a) total capital and
additional requirements now (loss absorption), plus b) the same after the strategy (recapitalization), plus the increase of
n.º 6, which attaches to b). -/
def montanteN1 (antes depois : RequisitosAV) (cm : Cents) (aj : AjusteN6) : Cents :=
  (antes.fundosTotais + antes.adicionais) + (depois.fundosTotais + depois.adicionais + aj.valor cm)

/-- Source: DL 298/1992 [corpo] art. 138-AV n.º 3 (vigor 2025-03-22). Exposure-based MREL amount: the leverage requirement now
plus the leverage requirement after the strategy. No market-confidence increase exists here. -/
def montanteN3 (antes depois : RequisitosAV) : Cents := antes.alavancagem + depois.alavancagem

/-- Source: DL 298/1992 [corpo] art. 138-AV n.ºs 2 and 4 (vigor 2025-03-22). "p milli-percent" expresses the MREL: the amount of
n.º 1 (n.º 3) divided by the present total risk exposure (total exposure measure) of the resolution entity. Exact, without
rounding, so stated as a relation. -/
def expressaoPercentual (montante base : Cents) (p : Rate) : Prop := 0 < base ∧ scaled base p = 100000 * montante

/-- Source: DL 298/1992 [corpo] art. 138-AV n.º 10 (vigor 2025-03-22). If BdP foresees a reasonable probability that eligible
credits are excluded from bail-in or transferred, the MREL is met with an amount that suffices a) to cover them and b) to
ensure the conditions of 138.º-AS n.º 2. -/
def suficienteN10 (probabilidadeRazoavel : Bool) (excluidosOuTransferidos perdasPrevistas reforco elementos : Cents) :
    Prop :=
  probabilidadeRazoavel = true → excluidosOuTransferidos + (perdasPrevistas + reforco) ≤ elementos

/-- **Finding** (depends on the reading: it holds if the period of n.º 8 b) is the one of n.º 6).
n.º 6 (and 138.º-BD n.º 8 b), for subsidiaries) accept a period "não superior a um ano", n.º 8 b)
only one "inferior a um ano": an increased amount is refused, and the ordinary one accepted, for the
same period exactly when that period is one full year. -/
theorem periodo_um_ano_divergencia (cm x : Cents) (hx : cm < x) (periodo ano : Nat) :
    (AjusteN6.valido cm true true periodo ano .adequado ∧ ¬ AjusteN6.valido cm true true periodo ano (.aumentado x)) ↔
      periodo = ano := by
  simp only [AjusteN6.valido, true_and]; unfold Cents at *; omega

/-- If the capital requirements are the same percentage `r` before and after, and the strategy does not enlarge the risk exposure
(`R' ≤ R`), the MREL of n.º 2 without market-confidence increase is at most twice that percentage, and is exactly twice only
if the balance sheet does not shrink. (`r` is the sum of the total capital and additional requirements.) -/
theorem percentagem_teto_dobro (antes depois : RequisitosAV) (cm : Cents) (R R' r p : Int) (hr : 0 < r) (hR : R' ≤ R)
    (ha : 100000 * (antes.fundosTotais + antes.adicionais) = r * R)
    (hd : 100000 * (depois.fundosTotais + depois.adicionais) = r * R')
    (hp : expressaoPercentual (montanteN1 antes depois cm .semAumento) R p) :
    p ≤ 2 * r ∧ (p = 2 * r ↔ R' = R) := by
  obtain ⟨hR0, hp⟩ := hp
  have e : R * p = r * R + r * R' := by
    simp only [scaled, montanteN1, AjusteN6.valor] at hp; unfold Cents at *; omega
  have hle : r * R' ≤ r * R := Int.mul_le_mul_of_nonneg_left hR (by omega)
  have e2 : R * (2 * r) = r * R + r * R := by rw [Int.mul_comm, Int.mul_assoc]; omega
  refine ⟨?_, ?_, ?_⟩
  · apply Int.le_of_mul_le_mul_left (a := R) _ hR0
    omega
  · intro h; subst h
    have : r * R' = r * R := by omega
    exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hr) this
  · intro h
    rw [h] at e
    exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hR0) (e.trans e2.symm)

/-! ## 138-BA: subordination of other resolution entities -/

/-- Source: DL 298/1992 [corpo] art. 138-BA n.º 1 (vigor 1900-01-01). Entities reached: resolution entities not covered by the
previous article, i.e. neither G-SII, nor subsidiary of one, nor subject to 138.º-AW. -/
def abrangidaBA (entidadeResolucao gsii filialGsii sujeitaAW : Bool) : Bool :=
  entidadeResolucao && !(gsii || filialGsii || sujeitaAW)

/-- Source: DL 298/1992 [corpo] art. 138-BA n.º 3 (vigor 1900-01-01). Element BdP takes into account for the risk of n.º 1 b):
excluded (or probably excluded) credits are more than 10 % of the entity's credits of the same insolvency rank. -/
def indicadorDezPorCento (excluidos totalMesmaGraduacao : Cents) : Bool :=
  decide (totalMesmaGraduacao < 10 * excluidos)

/-- Source: DL 298/1992 [corpo] art. 138-BA n.º 2 (vigor 1900-01-01). Cap, in 10⁻⁵ cent: the higher of the two values of the
previous article's n.º 8, 8 % of total liabilities and own funds `T`, or `2C + 2D + E`. -/
def tetoBA (T C D E : Cents) : Int :=
  Law.Financeiro.RGICSF.tetoAZ8 (Law.Financeiro.RGICSF.az8 T) (100000 * C) (100000 * D) (100000 * E)

/-- Source: DL 298/1992 [corpo] art. 138-BA n.ºs 1 and 2 (vigor 1900-01-01). BdP may require that the amount `m` of the MREL be met
with subordinated elements (138.º-AY) when, cumulatively: a) non-subordinated eligible credits rank equally with credits
excluded, or likely to be excluded, from bail-in; b) their bail-in risks breaching 145.º-D n.º 1 c) (no creditor worse off
than in liquidation); c) `m` does not exceed what is necessary to avoid it. `m` also stays within the cap of n.º 2. -/
def podeDeterminarBA (abrangida mesmaGraduacaoQueExcluidos riscoCredorPior : Bool) (necessario T C D E m : Cents) : Prop :=
  abrangida = true ∧ mesmaGraduacaoQueExcluidos = true ∧ riscoCredorPior = true ∧ m ≤ necessario ∧
    100000 * m ≤ tetoBA T C D E

/-- The cap of BA n.º 2 adds nothing to the MREL itself in the base case: if the requirements are the same after the strategy as
before (C, D) and BdP does not go above the amount of AV n.º 7, an amount that is part of the risk-based MREL is already
within the cap, whatever the size of the balance sheet. The cap can bind only after an increase (AV n.º 8 b)), an increase
in the requirements, or through the exposure-based MREL. -/
theorem teto_BA_redundante (req : RequisitosAV) (E ccyb T m : Cents) (hc : 0 ≤ ccyb) (aj : AjusteN6)
    (haj : aj.valor (confiancaMercado E ccyb) ≤ confiancaMercado E ccyb)
    (hm : m ≤ montanteN1 req req (confiancaMercado E ccyb) aj) :
    100000 * m ≤ tetoBA T req.fundosTotais req.adicionais E := by
  unfold tetoBA Law.Financeiro.RGICSF.tetoAZ8
  unfold montanteN1 at hm
  unfold confiancaMercado at *
  unfold Cents at *
  omega

end Law.Acts.DL_298_1992.P005
