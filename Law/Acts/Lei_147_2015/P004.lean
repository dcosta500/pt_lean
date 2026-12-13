import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# RJASR (Lei 147/2015, annex I): general representative, third-country branches, free provision of services, groups

## Articles formalized
222.º (general representative), 225.º (reporting of branches of third-country undertakings), 229.º (tacit opinion in
portfolio transfers), 233.º (Swiss non-life insurers), 235.º and 236.º (communication for free provision of services,
and refusal), 243.º (compulsory motor insurance), 258.º (group solvency), 270.º (accounting consolidation method),
271.º (group internal model), 276.º to 278.º (subsidiaries: joint decisions, capital requirement, non-compliance), 284.º
(group supervisor), 287.º (cooperation), 292.º, 293.º (access to and verification of information), 296.º (group
reporting).
Triaged: 252.º (definitions that are all anchored in other provisions and in the authorities' opinion).

## Modelling choices and readings
* Periods in months run by calendar date (`addMonths`, Código Civil 279.º c)): the last day still belongs to the period,
  and "decorrido o prazo" is the day after it. Periods in days and weeks are calendar days (`Date.addDays`); the transfer
  of a term that ends on a Sunday or holiday is not modelled. `Option Date` is `none` while the event has not happened.
* Assessments left to the ASF or other authorities ("dúvidas fundadas", "desvio significativo", "resposta adequada",
  "circunstâncias excecionais") are Boolean inputs. A `pode...` definition says that the legal conditions of a power are
  met, not that it must be used.
* 225.º n.º 2: "até 15 de abril" is 15 April of the year after the financial year to which the documents refer.
  296.º n.º 3: "até 15 de junho" is 15 June of the same year, the year after the financial year.
* 229.º and 233.º n.º 4: the period runs from receipt of the request; an answer that arrives after the period does not
  change the tacit favourable opinion already formed.
* 235.º, 236.º: both periods of one month run from the notification of art. 234.º, which is not in this batch and is an
  input. The law sets no consequence for the ASF doing nothing within the month; a conduct of "nothing" is irregular.
* 258.º n.º 5: "nos três meses subsequentes" is an input (`riscoNosTresMeses`), not computed.
* 270.º n.º 4 b): "a parte proporcional" of the minimum capital requirement of each subsidiary is a quota in milli-percent
  (100 % = 100000); the floor is kept exact, in units of 10⁻⁵ cent.
* 271.º, 276.º, 284.º: the common mechanism is `decisor`. The group supervisor and the authorities seek a joint decision in
  the period; any authority may refer the matter to EIOPA, within the same period, if there is no joint decision yet; EIOPA
  decides "no prazo de um mês", which is read as one month counted from the end of the period for the joint decision
  (the period is "considerado o prazo de conciliação", and the month follows it). A joint decision reached after the
  period, or an EIOPA decision after its month, does not count; the fallback decision-maker then decides. If a joint
  decision falls inside the period it prevails, even if it follows a referral. In 271.º n.º 11 and 276.º n.º 9 the
  decision "na falta de decisão conjunta" belongs to the group supervisor; this is read as not covering a case already
  referred to EIOPA, which is governed by n.º 7 of 271.º and n.º 5 of 276.º (the supervisor conforms to EIOPA).
  In 276.º the period of three months runs from the receipt of the complete request "por todas" the authorities of the
  college, that is, from the latest receipt (`ultimaData`). In 284.º the fallback is the authority identified by n.º 3
  (n.º 13), not "the group supervisor".
* 271.º in the DB: n.º 8 contains a stray second sentence labelled "8 - A decisão adotada nos termos dos n.os 6 ou 7 ..."
  and n.º 9 repeats it with "7 ou 8"; this looks like an artefact of the amendment and does not change the model.
* 277.º n.º 6, 278.º n.ºs 9 to 11: the EIOPA referral windows are counted from the dates the text names (presentation of the
  proposals; the finding of non-compliance for the four months of 278.º n.º 2; the notification of the measures for the
  month of n.º 6). EIOPA's month is counted from the referral in 278.º n.º 10 (the text says so) and in 277.º n.º 7
  (the text only says "no prazo de um mês"). The emergency bar of 278.º n.º 11 c) refers to "n.º 5" (measures to deal with a
  deterioration) and so applies only to a dispute about measures, not about the recovery plan.
* 284.º n.º 4: "derrogar os critérios estabelecidos no número anterior" is read literally: the derogation replaces the
  criteria of n.º 3 and has no effect when n.º 2 already designates the single competent authority.
* 284.º n.º 5: "não mais de uma análise por ano" can be read as a calendar year or as any period of twelve months; both are
  defined (`revisaoPermitidaAnoCivil284`, `revisaoPermitida12Meses284`) and differ on a pair of dates.
* 287.º n.º 6 and 293.º n.º 6: "no prazo de duas semanas" is read as 14 days from the request, attached to the "não tenha
  seguimento" limb only (the other limbs have no period).
* 292.º n.ºs 3 e 4: "sempre que todas as empresas ... beneficiem" is a universal condition over the group's undertakings;
  with no undertaking it holds vacuously.

## Findings
None. The `parecerEfetivo`, `decisor` and periodicity definitions behave as the text reads; the points of reading above
(EIOPA's month, calendar year or twelve months in 284.º n.º 5) are noted and tested, but they are gaps in
drafting, not contradictions.

## Other properties
* `acordo_antes_do_prazo_recuperacao`: in 278.º the four months to agree on the recovery plan end before the six months
  to restore compliance.
* `piso_cresce`, `scr_consolidado_ge_piso`, `solvencia_nao_negativa_iff`: the consolidated capital requirement is never
  below the sum of the minimum requirements, which grows with each subsidiary; group solvency is non-negative exactly when
  258.º is met.
* `prazo296_dia_de_corte`: the 15-day limit after the general meeting binds only up to 31 May; after that the
  15 June limit does.
* `revisao_ano_civil_vs_12_meses`: the two readings of 284.º n.º 5 differ on 31 December / 1 January.

## Left out
* 222.º: nothing beyond n.º 4 (who is "responsável máximo", not decidable). 225.º n.º 4 and 296.º n.º 6 (the ASF's
  regulatory competence to set the publication of accounts) are noted in the docstrings only.
* 233.º n.º 5 (the capital requirements of the Directive do not apply to these branches; the home-country regime
  applies) and n.º 7 (the general regime applies otherwise). 235.º n.º 2 (what the host State may require).
* 271.º n.ºs 1, 2, 4, 10, 12, 16, 276.º n.ºs 1, 8, 10, 277.º n.ºs 4, 5, 8 (who files, transmits, discusses, reasons).
* 287.º n.ºs 1 to 4, 292.º n.ºs 1, 2, 293.º n.º 1 as a list of the premises that may be inspected (every listed
  category is covered), n.º 3 options a) to c), n.º 7, 296.º n.º 1 (who reports) and the content of the certification of n.º 4 (only the duty is encoded).
-/

namespace Law.Acts.Lei_147_2015.P004
open Law
open Law.Civil.GeralObrigacoes (addMonths addMonths_strict)

/-! ## Dates and periods -/

theorem le_iff_key (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff_key (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- A period of `k` months can only end later when `k` is larger. -/
theorem addMonths_mono (t : Date) {a b : Nat} (h : a ≤ b) : addMonths t a ≤ addMonths t b := by
  rcases Nat.lt_or_ge a b with h1 | h1
  · have h2 : (addMonths t a).key < (addMonths t b).key := addMonths_strict t h1
    exact (le_iff_key _ _).mpr (Nat.le_of_lt h2)
  · have : a = b := Nat.le_antisymm h h1
    subst this
    exact Nat.le_refl _

/-- `t` is not later than the limit date. -/
def ate (limite t : Date) : Bool := decide (t ≤ limite)

/-- The event, if it has happened, is not later than the limit. -/
def dentro (limite : Date) : Option Date → Bool
  | some d => ate limite d
  | none => false

/-- Every consecutive pair of the (chronological) dates is at most `k` months apart. -/
def periodicidade (k : Nat) : List Date → Bool
  | a :: b :: rest => ate (addMonths a k) b && periodicidade k (b :: rest)
  | _ => true

/-- A periodic duty "no mínimo de `j` em `j` meses" is also met for any longer interval. -/
theorem periodicidade_mono {j k : Nat} (h : j ≤ k) :
    ∀ l : List Date, periodicidade j l = true → periodicidade k l = true
  | [], _ => rfl
  | [_], _ => rfl
  | a :: b :: rest, hh => by
    simp only [periodicidade, ate, Bool.and_eq_true, decide_eq_true_eq] at hh ⊢
    exact ⟨(le_iff_key _ _).mpr (Nat.le_trans ((le_iff_key _ _).mp hh.1)
      ((le_iff_key _ _).mp (addMonths_mono a h))), periodicidade_mono h (b :: rest) hh.2⟩

/-- No follow-up within 14 days of the request: the answer came later than 14 days, or has not come and 14 days have gone. -/
def semSeguimento14 (pedido : Date) (seguimento : Option Date) (hoje : Date) : Bool :=
  match seguimento with
  | some s => decide (Date.addDays pedido 14 < s)
  | none => decide (Date.addDays pedido 14 < hoje)

/-! ## Art. 222.º: general representative -/

/-- The requirements of 222.º n.º 1 for a natural person. -/
structure Pessoa222 where
  /-- a) Habitual residence in Portugal. -/
  residenciaPT : Bool
  /-- b) Meets 67.º to 70.º. -/
  cumpre67a70 : Bool
  /-- c) Registered under 43.º. -/
  registado43 : Bool

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 1 (vigor 1900-01-01). A natural person meets all three requirements a) to c). -/
def requisitosPessoa222 (p : Pessoa222) : Bool := p.residenciaPT && p.cumpre67a70 && p.registado43

/-- Natural person, or legal person, as general representative. A substitute or representative that was not designated is `none`. -/
inductive Mandatario222
  | singular (titular : Pessoa222) (substituto : Option Pessoa222)
  | coletiva (portuguesa objetoExclusivo sedePrincipalPT : Bool) (representante substituto : Option Pessoa222)

/-- An optional natural person is designated and meets the requirements. -/
def pessoaOpcionalOk (p : Option Pessoa222) : Bool :=
  match p with
  | some x => requisitosPessoa222 x
  | none => false

/-- Source: Lei 147/2015 [anexo] art. 222 n.ºs 1, 2 (vigor 1900-01-01). A natural person needs a designated substitute and both
meet n.º 1; a legal person is Portuguese, with the exclusive object of representing foreign insurers or reinsurers, has
its head office in Portugal and designates a natural person and a substitute who both meet n.º 1. -/
def mandatarioValido222 : Mandatario222 → Bool
  | .singular t s => requisitosPessoa222 t && pessoaOpcionalOk s
  | .coletiva a b c r s => a && b && c && pessoaOpcionalOk r && pessoaOpcionalOk s

/-- The powers of 222.º n.º 3. -/
structure Poderes222 where
  contratosSeguro : Bool
  contratosResseguro : Bool
  contratosTrabalho : Bool
  representacaoJudicialExtrajudicial : Bool

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 3 (vigor 1900-01-01). All the powers to bind the undertaking by insurance,
reinsurance and employment contracts and to represent it in and out of court are held. -/
def poderesCompletos222 (p : Poderes222) : Bool :=
  p.contratosSeguro && p.contratosResseguro && p.contratosTrabalho && p.representacaoJudicialExtrajudicial

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 3 (vigor 1900-01-01). The general representative has the powers; so does the
substitute, but only when the representative is a natural person. -/
def poderesValidos222 (m : Mandatario222) (doMandatario doSubstituto : Poderes222) : Bool :=
  match m with
  | .singular _ _ => poderesCompletos222 doMandatario && poderesCompletos222 doSubstituto
  | .coletiva .. => poderesCompletos222 doMandatario

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 5 (vigor 1900-01-01). The mandate may be revoked only if a new general
representative is designated at the same time. -/
def revogacaoPermitida222 (designaNovoSimultaneamente : Bool) : Bool := designaNovoSimultaneamente

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 6 (vigor 1900-01-01). Last day to regularise after the insolvency or the end of
functions of the representative or of the person who represents it (15 days from the event). -/
def prazoRegularizacao222 (ocorrencia : Date) : Date := Date.addDays ocorrencia 15

/-- Source: Lei 147/2015 [anexo] art. 222 n.º 6 (vigor 1900-01-01). The situation was regularised within the 15 days. -/
def regularizadoEmTempo222 (ocorrencia regularizacao : Date) : Bool := ate (prazoRegularizacao222 ocorrencia) regularizacao

/-- A natural-person representative with no designated substitute never satisfies 222.º, whatever his own qualities. -/
theorem singular_sem_substituto_invalido (t : Pessoa222) : mandatarioValido222 (.singular t none) = false := by
  simp [mandatarioValido222, pessoaOpcionalOk]

/-- A valid legal-person representative has designated both a natural person and a substitute. -/
theorem coletiva_valida_designa_ambos (a b c : Bool) (r s : Option Pessoa222)
    (h : mandatarioValido222 (.coletiva a b c r s) = true) : r.isSome = true ∧ s.isSome = true := by
  cases r <;> cases s <;> simp_all [mandatarioValido222, pessoaOpcionalOk]

/-! ## Art. 225.º: reporting of branches of third-country undertakings -/

/-- Source: Lei 147/2015 [anexo] art. 225 n.º 2 (vigor 1900-01-01). Last day to send the annual accounts and other documents of
the financial year `exercicio`: 15 April of the following year. -/
def prazoAnual225 (exercicio : Nat) : Date := ⟨exercicio + 1, 4, 15⟩

/-- Source: Lei 147/2015 [anexo] art. 225 n.º 2 (vigor 1900-01-01). The documents of the financial year were sent by 15 April. -/
def entregaAnualEmTempo225 (exercicio : Nat) (entrega : Date) : Bool := ate (prazoAnual225 exercicio) entrega

/-- Source: Lei 147/2015 [anexo] art. 225 n.º 1 b) (vigor 1900-01-01). The statement of financial position and the profit and
loss account are drawn up at least every three months (the dates of successive statements, in order). -/
def demonstracoesTrimestrais225 (datas : List Date) : Bool := periodicidade 3 datas

/-- What a branch of a third-country undertaking must send. -/
inductive Elemento225
  | prestacaoContas
  | demonstracoesTrimestrais
  | documentacaoSupervisao (situacaoA31Dezembro : Bool)

/-- Source: Lei 147/2015 [anexo] art. 225 n.º 3 (vigor 1900-01-01). The accounts and the elements of n.º 1 a) must be
certified by a statutory auditor, and so must the information of n.º 1 c) that refers to the situation on 31 December. -/
def exigeCertificacaoROC225 : Elemento225 → Bool
  | .prestacaoContas => true
  | .demonstracoesTrimestrais => false
  | .documentacaoSupervisao a31 => a31

/-! ## Arts. 229.º, 233.º n.º 4: opinions that become favourable by silence -/

/-- Source: Lei 147/2015 [anexo] art. 229 (vigor 1900-01-01). The opinion or agreement of an authority consulted on a portfolio
transfer: its answer `(date, favourable)` counts if it came within `meses` months of receipt of the request (three in 229.º
and 233.º n.º 4); once the period has gone without answer, the opinion is taken as favourable; `none` while it is open. -/
def parecerEfetivo (meses : Nat) (rececao : Date) (resposta : Option (Date × Bool)) (hoje : Date) : Option Bool :=
  let fim := addMonths rececao meses
  match resposta with
  | some (d, fav) => if ate fim d && ate hoje d then some fav else if decide (fim < hoje) then some true else none
  | none => if decide (fim < hoje) then some true else none

/-- Source: Lei 147/2015 [anexo] art. 229 (vigor 1900-01-01). The opinion or agreement of an authority consulted on a
portfolio transfer, with the period of three months. -/
def parecerTransferencia229 (rececao : Date) (resposta : Option (Date × Bool)) (hoje : Date) : Option Bool :=
  parecerEfetivo 3 rececao resposta hoje

/-- Once the period is over there is always an opinion: no consulted authority can keep the transfer pending by silence. -/
theorem parecer_tacito (m : Nat) (rec hoje : Date) (r : Option (Date × Bool)) (h : addMonths rec m < hoje) :
    (parecerEfetivo m rec r hoje).isSome = true := by
  unfold parecerEfetivo
  cases r with
  | none => simp [h]
  | some p =>
    obtain ⟨d, f⟩ := p
    by_cases hc : (ate (addMonths rec m) d && ate hoje d) = true
    · simp [hc]
    · simp [hc, h]

/-- An answer after the period, even a negative one, leaves the tacit favourable opinion. -/
theorem resposta_tardia_ignorada (m : Nat) (rec hoje d : Date) (f : Bool)
    (hd : addMonths rec m < d) (h : addMonths rec m < hoje) :
    parecerEfetivo m rec (some (d, f)) hoje = some true := by
  have hn : ate (addMonths rec m) d = false := by
    simp only [ate, decide_eq_false_iff_not, le_iff_key, lt_iff_key] at *
    omega
  simp [parecerEfetivo, hn, h]

/-! ## Art. 233.º: Swiss insurers (non-life) -/

/-- An application of a Swiss insurer to open a branch in Portugal. -/
structure Requerimento233 where
  habilitadaDireitoNacional : Bool
  cond215_1b : Bool
  cond215_1d : Bool
  cond215_1g : Bool
  cond215_1h : Bool
  cond215_1i : Bool
  cond215_2 : Bool
  /-- n.º 3 a): the elements of 216.º. -/
  elementos216 : Bool
  /-- n.º 3 b): the programme of activities with the solvency margin and the listed elements of 217.º. -/
  programaAtividades : Bool
  /-- n.º 3 c) i): certificate of the Swiss authority on the guarantee fund and solvency margin. -/
  certificadoFundoMargem : Bool
  /-- n.º 3 c) ii): certificate on the means to meet the set-up expenses. -/
  certificadoMeios : Bool

/-- Source: Lei 147/2015 [anexo] art. 233 n.º 2 (vigor 1900-01-01). The undertaking is entitled to carry on insurance under its
national law and meets the conditions of 215.º n.º 1 b), d), g), h), i) and n.º 2. -/
def condicoes233 (r : Requerimento233) : Bool :=
  r.habilitadaDireitoNacional && r.cond215_1b && r.cond215_1d && r.cond215_1g && r.cond215_1h && r.cond215_1i && r.cond215_2

/-- Source: Lei 147/2015 [anexo] art. 233 n.º 3 (vigor 1900-01-01). The application is accompanied by all of a) to c). -/
def instruido233 (r : Requerimento233) : Bool :=
  r.elementos216 && r.programaAtividades && r.certificadoFundoMargem && r.certificadoMeios

/-- Source: Lei 147/2015 [anexo] art. 233 n.ºs 1, 2, 3 (vigor 1900-01-01). The ASF may authorise the branch when the
conditions are met and the application is complete. -/
def autorizavel233 (r : Requerimento233) : Bool := condicoes233 r && instruido233 r

/-- Source: Lei 147/2015 [anexo] art. 233 n.º 4 (vigor 1900-01-01). The opinion of the Swiss authority on the programme of
activities: three months from receipt, silence is a favourable opinion. -/
def parecerSuica233 (rececao : Date) (resposta : Option (Date × Bool)) (hoje : Date) : Option Bool :=
  parecerEfetivo 3 rececao resposta hoje

/-- Source: Lei 147/2015 [anexo] art. 233 n.º 6 (vigor 1900-01-01). The ASF may decide to revoke the branch's authorisation
only after consulting the Swiss authority. -/
def revogacaoRegular233 (consultouAutoridadeSuica : Bool) : Bool := consultouAutoridadeSuica

/-- An application missing the certificate of the Swiss authority on the guarantee fund cannot be authorised. -/
theorem sem_certificado_nao_autorizavel (r : Requerimento233) (h : r.certificadoFundoMargem = false) :
    autorizavel233 r = false := by
  simp [autorizavel233, instruido233, h]

/-! ## Arts. 235.º, 236.º: communication to the host State, and refusal -/

/-- Source: Lei 147/2015 [anexo] art. 235 n.º 1 (vigor 1900-01-01). Last day for the ASF to communicate (or to refuse): one month
from the notification of the intention to operate in free provision of services. -/
def prazo235 (notificacao : Date) : Date := addMonths notificacao 1

/-- The content of the communication of 235.º n.º 1. -/
structure Comunicacao235 where
  certidaoSCReMCR : Bool
  ramosAutorizados : Bool
  naturezaRiscos : Bool
  /-- n.º 3: the undertaking is notified at the same time. -/
  notificadaEmSimultaneo : Bool

/-- Source: Lei 147/2015 [anexo] art. 235 n.ºs 1, 3 (vigor 1900-01-01). The communication has the certificate of solvency and
minimum capital, the classes authorised and the nature of the risks, and is notified at the same time to the undertaking. -/
def comunicacaoCompleta235 (c : Comunicacao235) : Bool :=
  c.certidaoSCReMCR && c.ramosAutorizados && c.naturezaRiscos && c.notificadaEmSimultaneo

/-- Source: Lei 147/2015 [anexo] art. 236 n.º 1 (vigor 1900-01-01). The ASF does not communicate when it has well-founded doubts
on the governance system or on the financial situation. -/
def naoComunica236 (duvidaGovernacao duvidaFinanceira : Bool) : Bool := duvidaGovernacao || duvidaFinanceira

/-- What the ASF did. -/
inductive Conduta235
  | comunicou (data : Date) (c : Comunicacao235)
  | recusou (data : Date) (fundamentada : Bool)
  | nada

/-- Source: Lei 147/2015 [anexo] art. 236 n.º 2 (vigor 1900-01-01). Regular conduct of the ASF, judged once the month is over:
without doubts, a complete communication within the month; with doubts, a notification of the refusal with reasons within
the month. -/
def condutaRegular235 (notificacao : Date) (duvidaGovernacao duvidaFinanceira : Bool) : Conduta235 → Bool
  | .comunicou d c => !naoComunica236 duvidaGovernacao duvidaFinanceira && ate (prazo235 notificacao) d && comunicacaoCompleta235 c
  | .recusou d f => naoComunica236 duvidaGovernacao duvidaFinanceira && ate (prazo235 notificacao) d && f
  | .nada => false

/-- With well-founded doubts a communication is never regular; without them a refusal never is. -/
theorem comunicar_ou_recusar (n : Date) (g f : Bool) (d : Date) (c : Comunicacao235) (fund : Bool) :
    (naoComunica236 g f = true → condutaRegular235 n g f (.comunicou d c) = false) ∧
    (naoComunica236 g f = false → condutaRegular235 n g f (.recusou d fund) = false) := by
  constructor <;> intro h <;> simp [condutaRegular235, h]

/-! ## Art. 243.º: compulsory motor insurance in free provision of services -/

/-- The undertaking intends to cover, in free provision of services in Portugal, the risk of 8.º j) as compulsory insurance. -/
def aplica243 (riscoAlineaJ seguroObrigatorio livrePrestacao : Bool) : Bool := riscoAlineaJ && seguroObrigatorio && livrePrestacao

/-- Source: Lei 147/2015 [anexo] art. 243 a) (vigor 1900-01-01). The declaration in Portuguese that the undertaking is a member of
the Gabinete Português da Carta Verde, with the commitment to supply the data. -/
def declaracaoValida243 (redigidaEmPortugues membroGabinete compromissoDados : Bool) : Bool :=
  redigidaEmPortugues && membroGabinete && compromissoDados

/-- Source: Lei 147/2015 [anexo] art. 243 a) (vigor 1900-01-01). The name of the insurer of a vehicle in an accident is given
within 10 days of the request. -/
def identificacaoEmTempo243 (pedido resposta : Date) : Bool := ate (Date.addDays pedido 10) resposta

/-- Source: Lei 147/2015 [anexo] art. 243 (vigor 1900-01-01). An undertaking in the situation of the lead-in meets the article
when it has the declaration, follows the rules on aggravated risks and ensures that claimants are not worse off. -/
def cumpre243 (aplica declaracao riscosAgravados igualdadeTratamento : Bool) : Bool :=
  !aplica || (declaracao && riscosAgravados && igualdadeTratamento)

/-! ## Arts. 258.º, 270.º: group solvency -/

/-- Source: Lei 147/2015 [anexo] art. 258 n.ºs 2, 3 (vigor 1900-01-01). The eligible own funds available in the group are at
least the group solvency capital requirement. -/
def cumpreSolvenciaGrupo258 (fundosElegiveis scrGrupo : Cents) : Bool := decide (scrGrupo ≤ fundosElegiveis)

/-- Source: Lei 147/2015 [anexo] art. 258 n.º 5 (vigor 1900-01-01). The participating undertaking must inform the group supervisor
at once when the requirement is no longer met or when non-compliance is at risk within the next three months. -/
def deveInformarSupervisor258 (fundosElegiveis scrGrupo : Cents) (riscoNosTresMeses : Bool) : Bool :=
  !cumpreSolvenciaGrupo258 fundosElegiveis scrGrupo || riscoNosTresMeses

/-- Source: Lei 147/2015 [anexo] art. 270 n.º 1 (vigor 1900-01-01). Group solvency on consolidated accounts: eligible own funds
minus the group solvency capital requirement. -/
def solvenciaGrupo270 (fundosElegiveis scrGrupo : Cents) : Int := fundosElegiveis - scrGrupo

/-- Source: Lei 147/2015 [anexo] art. 270 n.º 4 (vigor 1900-01-01). The floor of the consolidated requirement: the minimum
capital requirement of the participating undertaking plus the proportional share (quota in milli-percent) of that of each
subsidiary. In units of 10⁻⁵ cent. -/
def piso270 (mcrParticipante : Cents) (participadas : List (Cents × Rate)) : Int :=
  mcrParticipante * 100000 + (participadas.map (fun p => p.1 * p.2)).sum

/-- Source: Lei 147/2015 [anexo] art. 270 n.ºs 3, 4 (vigor 1900-01-01). The consolidated requirement: the amount calculated by
the standard formula or the approved internal model, but at least the floor. In units of 10⁻⁵ cent. -/
def scrConsolidado270 (calculado mcrParticipante : Cents) (participadas : List (Cents × Rate)) : Int :=
  max (calculado * 100000) (piso270 mcrParticipante participadas)

/-- Source: Lei 147/2015 [anexo] art. 270 n.º 5 (vigor 1900-01-01). The floor is covered by eligible basic own funds. -/
def pisoCoberto270 (fundosBaseElegiveis mcrParticipante : Cents) (participadas : List (Cents × Rate)) : Bool :=
  decide (piso270 mcrParticipante participadas ≤ fundosBaseElegiveis * 100000)

theorem scr_consolidado_ge_piso (c m : Cents) (ps : List (Cents × Rate)) : piso270 m ps ≤ scrConsolidado270 c m ps := by
  exact Int.le_max_right _ _

theorem scr_consolidado_ge_calculado (c m : Cents) (ps : List (Cents × Rate)) :
    c * 100000 ≤ scrConsolidado270 c m ps :=
  Int.le_max_left _ _

/-- A further subsidiary, with non-negative minimum requirement and quota, never lowers the floor. -/
theorem piso_cresce (m : Cents) (ps : List (Cents × Rate)) (mcr : Cents) (q : Rate) (h1 : 0 ≤ mcr) (h2 : 0 ≤ q) :
    piso270 m ps ≤ piso270 m ((mcr, q) :: ps) := by
  have := Int.mul_nonneg h1 h2
  simp only [piso270, List.map_cons, List.sum_cons]
  omega

/-- Group solvency of 270.º is non-negative exactly when 258.º is met. -/
theorem solvencia_nao_negativa_iff (f s : Cents) :
    0 ≤ solvenciaGrupo270 f s ↔ cumpreSolvenciaGrupo258 f s = true := by
  simp [solvenciaGrupo270, cumpreSolvenciaGrupo258]

/-- Any breach of the requirement imposes the duty to inform. -/
theorem incumprimento_implica_dever (f s : Cents) (r : Bool) (h : cumpreSolvenciaGrupo258 f s = false) :
    deveInformarSupervisor258 f s r = true := by
  simp [deveInformarSupervisor258, h]

/-! ## Arts. 271.º, 276.º, 284.º: joint decisions with the fallback to EIOPA and the supervisor -/

/-- The course of an application or request decided jointly by several supervisors. -/
structure Processo where
  /-- Receipt of the complete application (by all the authorities, in 276.º). -/
  recepcao : Date
  /-- Date of the joint decision, if there is one. -/
  conjunta : Option Date
  /-- Date of the referral to EIOPA, if any. -/
  remessa : Option Date
  /-- Date of EIOPA's decision, if any. -/
  decisaoEIOPA : Option Date

/-- Who decides. -/
inductive Decisor
  | conjunta
  | eiopa
  | supervisorDoGrupo
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 271 n.ºs 3, 5, 6, 7, 11 (vigor 2021-07-01). Who decides after `meses` months (six in 271.º,
three in 276.º and 284.º): the joint decision if taken within the period; otherwise EIOPA, if the matter was referred within
the period and EIOPA decided within one month after it; otherwise the group supervisor (or, in 284.º, the authority of
n.º 3), once the period, or EIOPA's month, is over. `none` while this is open. -/
def decisor (meses : Nat) (p : Processo) (hoje : Date) : Option Decisor :=
  let fim := addMonths p.recepcao meses
  let fimEIOPA := addMonths fim 1
  if dentro fim p.conjunta then some .conjunta
  else if dentro fim p.remessa then
    if dentro fimEIOPA p.decisaoEIOPA then some .eiopa
    else if decide (fimEIOPA < hoje) then some .supervisorDoGrupo else none
  else if decide (fim < hoje) then some .supervisorDoGrupo else none

/-- Source: Lei 147/2015 [anexo] art. 271 n.º 3 (vigor 2021-07-01). The decision on a group internal model, six months from the
receipt of the complete application by the group supervisor. -/
def decisor271 (p : Processo) (hoje : Date) : Option Decisor := decisor 6 p hoje

/-- Latest of a list of dates. -/
def ultimaData (d : Date) (ds : List Date) : Date := ds.foldl (fun a b => if a < b then b else a) d

theorem ultimaData_ge (ds : List Date) : ∀ d : Date, d ≤ ultimaData d ds := by
  induction ds with
  | nil => intro d; exact Nat.le_refl _
  | cons x xs ih =>
    intro d
    have h := ih (if d < x then x else d)
    unfold ultimaData at *
    simp only [List.foldl_cons]
    refine (le_iff_key _ _).mpr (Nat.le_trans ?_ ((le_iff_key _ _).mp h))
    by_cases hx : d < x
    · simp only [hx, if_true]; exact Nat.le_of_lt hx
    · simp only [hx, if_false]; exact Nat.le_refl _

/-- Source: Lei 147/2015 [anexo] art. 276 n.º 2 (vigor 2021-07-01). The time for a joint decision on a subsidiary's request starts
at the receipt of the complete request by every authority of the college: the latest receipt. -/
def recepcaoCompleta276 (primeira : Date) (outras : List Date) : Date := ultimaData primeira outras

/-- Source: Lei 147/2015 [anexo] art. 276 n.ºs 2, 3, 4, 6, 9 (vigor 2021-07-01). Who decides on a subsidiary's request: three
months from the latest receipt, then EIOPA or the group supervisor as in `decisor`. -/
def decisor276 (primeira : Date) (outras : List Date) (conjunta remessa decisaoEIOPA : Option Date) (hoje : Date) :
    Option Decisor :=
  decisor 3 ⟨recepcaoCompleta276 primeira outras, conjunta, remessa, decisaoEIOPA⟩ hoje

/-- Once the period and EIOPA's month are over somebody has decided. -/
theorem decisor_determinado (m : Nat) (p : Processo) (hoje : Date)
    (h1 : addMonths p.recepcao m < hoje) (h2 : addMonths (addMonths p.recepcao m) 1 < hoje) :
    (decisor m p hoje).isSome = true := by
  unfold decisor
  dsimp only
  repeat' split
  all_goals simp_all

/-- A joint decision after the period is not a joint decision for the article. -/
theorem conjunta_tardia_nao_conta (m : Nat) (p : Processo) (hoje d : Date) (hd : p.conjunta = some d)
    (hl : addMonths p.recepcao m < d) : decisor m p hoje ≠ some .conjunta := by
  have hn : dentro (addMonths p.recepcao m) p.conjunta = false := by
    simp only [dentro, ate, hd, decide_eq_false_iff_not, le_iff_key, lt_iff_key] at *
    omega
  unfold decisor
  dsimp only
  repeat' split
  all_goals simp_all

/-- Without a joint decision, a referral and EIOPA's decision on time, the supervisor decides when the period is over. -/
theorem sem_remessa_decide_supervisor (m : Nat) (p : Processo) (hoje : Date) (hc : p.conjunta = none) (hr : p.remessa = none)
    (h : addMonths p.recepcao m < hoje) : decisor m p hoje = some .supervisorDoGrupo := by
  simp [decisor, dentro, hc, hr, h]

/-- Source: Lei 147/2015 [anexo] art. 271 n.º 13 (vigor 2021-07-01). An authority may impose an add-on to the solvency capital
requirement derived from the group internal model when the risk profile of the undertaking under its supervision deviates
significantly from the model's assumptions and the undertaking has not responded adequately to its reservations. -/
def podeAcrescimoModelo271 (desvioSignificativo respostaAdequada : Bool) : Bool := desvioSignificativo && !respostaAdequada

/-- Source: Lei 147/2015 [anexo] art. 271 n.º 14 (vigor 2021-07-01). In exceptional circumstances, when the add-on is not
appropriate, the authority may require the undertaking to calculate its requirement by the standard formula (same premises
as the add-on). -/
def podeExigirFormulaPadrao271 (desvioSignificativo respostaAdequada acrescimoAdequado circunstanciaExcecional : Bool) : Bool :=
  podeAcrescimoModelo271 desvioSignificativo respostaAdequada && !acrescimoAdequado && circunstanciaExcecional

/-- Source: Lei 147/2015 [anexo] art. 271 n.º 15 (vigor 2021-07-01). In the cases of 29.º n.º 1 a) and c) the authority may impose an
add-on to the requirement under the standard formula. -/
def podeAcrescimoFormulaPadrao271 (caso29_1a caso29_1c : Bool) : Bool := caso29_1a || caso29_1c

/-- Requiring the standard formula needs the same premises as the add-on of n.º 13. -/
theorem formula_padrao_exige_premissas (d r a e : Bool) (h : podeExigirFormulaPadrao271 d r a e = true) :
    podeAcrescimoModelo271 d r = true := by
  simp_all [podeExigirFormulaPadrao271]

/-! ## Art. 277.º: capital requirement of subsidiaries -/

/-- The situation in which a subsidiary's authority considers that the risk profile deviates from the model or formula. -/
structure Desvio277 where
  desvioSignificativo : Bool
  respostaAdequada : Bool
  casoArt29 : Bool
  circunstanciaExcecional : Bool
  /-- The add-on is not appropriate (n.º 2). -/
  acrescimoInadequado : Bool

/-- The common premises of n.ºs 2 and 3. -/
def base277 (d : Desvio277) : Bool := d.desvioSignificativo && !d.respostaAdequada

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 2 (vigor 1900-01-01). Subsidiary under an approved group internal model: the authority
may propose an add-on in the cases of 29.º. -/
def podeProporAcrescimoModelo277 (d : Desvio277) : Bool := base277 d && d.casoArt29

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 2 (vigor 1900-01-01). Subsidiary under an approved group internal model: in exceptional
circumstances where the add-on is not appropriate, the authority may demand the standard formula. -/
def podeExigirFormulaPadrao277 (d : Desvio277) : Bool := base277 d && d.acrescimoInadequado && d.circunstanciaExcecional

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 3 a) (vigor 1900-01-01). Subsidiary under the standard formula: in exceptional
circumstances the authority may propose undertaking-specific parameters for the underwriting risk modules. -/
def podeProporParametros277 (d : Desvio277) : Bool := base277 d && d.circunstanciaExcecional

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 3 b) (vigor 1900-01-01). Subsidiary under the standard formula: in exceptional
circumstances and in the cases of 29.º, the authority may propose an add-on. -/
def podeProporAcrescimoFormula277 (d : Desvio277) : Bool := base277 d && d.circunstanciaExcecional && d.casoArt29

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 6 (vigor 1900-01-01). The dispute between the authority and the group supervisor may
go to EIOPA within one month of the presentation of the proposals, and only if no agreement of the college has been reached. -/
def podeSubmeterEIOPA277 (desacordo acordoObtido : Bool) (propostas submissao : Date) : Bool :=
  desacordo && !acordoObtido && ate (addMonths propostas 1) submissao

/-- Source: Lei 147/2015 [anexo] art. 277 n.º 7 (vigor 1900-01-01). EIOPA's decision, to which the authority conforms, is expected
within one month of the referral. -/
def prazoEIOPA277 (submissao : Date) : Date := addMonths submissao 1

/-- The add-on proposal for a subsidiary under the standard formula is allowed only where one under the internal model is. -/
theorem acrescimo_formula_implica_modelo (d : Desvio277) :
    podeProporAcrescimoFormula277 d = true → podeProporAcrescimoModelo277 d = true := by
  simp [podeProporAcrescimoFormula277, podeProporAcrescimoModelo277]
  intro h1 h2 h3; exact ⟨h1, h3⟩

/-! ## Art. 278.º: non-compliance by subsidiaries -/

/-- Source: Lei 147/2015 [anexo] art. 278 n.º 1 (vigor 1900-01-01). Last day to restore eligible own funds or reduce the risk profile
after a breach of the solvency capital requirement: six months from the finding. -/
def prazoRecuperacao278 (constatacao : Date) : Date := addMonths constatacao 6

/-- Source: Lei 147/2015 [anexo] art. 278 n.º 2 (vigor 1900-01-01). Last day of the college's effort to agree on the recovery plan:
four months from the finding. -/
def prazoAcordoPlano278 (constatacao : Date) : Date := addMonths constatacao 4

/-- Source: Lei 147/2015 [anexo] art. 278 n.º 8 a) (vigor 1900-01-01). Last day to restore the eligible own funds under the short-term
finance plan after a breach of the minimum capital requirement: three months from the finding. -/
def prazoFinanciamento278 (constatacao : Date) : Date := addMonths constatacao 3

/-- Source: Lei 147/2015 [anexo] art. 278 n.º 6 (vigor 1900-01-01). Last day of the college's effort to agree on measures against a
deterioration of financial conditions: one month from the notification. -/
def prazoAcordoMedidas278 (notificacao : Date) : Date := addMonths notificacao 1

/-- What the dispute is about. -/
inductive Objeto278
  | planoRecuperacao (constatacao : Date)
  | medidas (notificacao : Date) (emergencia : Bool)

/-- Source: Lei 147/2015 [anexo] art. 278 n.ºs 9, 11 (vigor 1900-01-01). The authority or the group supervisor may refer a disagreement
on the plan or on the measures to EIOPA, within the period of agreement (four months, one month), if no agreement was
reached and, for measures, it is not an emergency. -/
def podeSubmeterEIOPA278 (o : Objeto278) (desacordo acordoObtido : Bool) (submissao : Date) : Bool :=
  desacordo && !acordoObtido &&
    match o with
    | .planoRecuperacao c => ate (prazoAcordoPlano278 c) submissao
    | .medidas n emerg => !emerg && ate (prazoAcordoMedidas278 n) submissao

/-- Source: Lei 147/2015 [anexo] art. 278 n.º 10 (vigor 1900-01-01). EIOPA decides within one month of the request. -/
def prazoEIOPA278 (pedido : Date) : Date := addMonths pedido 1

/-- The four months to agree on the recovery plan end before the six months to restore compliance. -/
theorem acordo_antes_do_prazo_recuperacao (c : Date) : prazoAcordoPlano278 c < prazoRecuperacao278 c :=
  addMonths_strict c (by decide)

/-- The month to agree on measures does not run in an emergency: no referral. -/
theorem emergencia_impede_remessa (n : Date) (d a : Bool) (s : Date) :
    podeSubmeterEIOPA278 (.medidas n true) d a s = false := by
  simp [podeSubmeterEIOPA278]

/-- Emergency is irrelevant for a dispute about the recovery plan: the plan has no emergency bar. -/
theorem plano_sem_barra_de_emergencia (c : Date) (d a : Bool) (s : Date) :
    podeSubmeterEIOPA278 (.planoRecuperacao c) d a s = (d && !a && ate (prazoAcordoPlano278 c) s) := by
  simp [podeSubmeterEIOPA278]

/-! ## Art. 284.º: group supervisor -/

/-- Structure of the group, as far as 284.º n.º 3 distinguishes. Authorities are identified by a number. -/
inductive Estrutura284
  /-- a) Led by an insurer: the authority that authorised it. -/
  | liderPorSeguradora (autorizou : Nat)
  /-- b) i) The parent of the insurer is a holding company: the authority that authorised that insurer. -/
  | holdingUmaSeguradora (autorizou : Nat)
  /-- b) ii) and iv) More than one EU insurer with the same parent holding: the authority of the Member State of the holding's seat
  if one of them was authorised there (ii), otherwise the one that authorised the insurer with the highest balance sheet (iv). -/
  | holdingVariasMesmaHolding (autoridadeEstadoSede : Option Nat) (balancoMaisElevado : Nat)
  /-- b) iii) Several holdings in different Member States, an insurer in each: the one with the highest balance sheet. -/
  | holdingsEstadosDiferentes (balancoMaisElevado : Nat)
  /-- b) v) No parent, or anything else: the one with the highest balance sheet. -/
  | outra (balancoMaisElevado : Nat)

/-- Source: Lei 147/2015 [anexo] art. 284 n.º 3 (vigor 2018-01-01). The authority designated by the criteria of n.º 3. -/
def porCriterios284 : Estrutura284 → Nat
  | .liderPorSeguradora a => a
  | .holdingUmaSeguradora a => a
  | .holdingVariasMesmaHolding (some a) _ => a
  | .holdingVariasMesmaHolding none b => b
  | .holdingsEstadosDiferentes b => b
  | .outra b => b

/-- Source: Lei 147/2015 [anexo] art. 284 n.º 4 (vigor 2018-01-01). The authorities may derogate from the criteria of n.º 3 only in a
specific case, where n.º 2 does not already designate a single authority, at the request of one of them, by joint decision, when
applying the criteria would be inappropriate. -/
def podeDerrogar284 (autoridadeUnica : Option Nat) (pedido criteriosInadequados decisaoConjunta : Bool) : Bool :=
  autoridadeUnica.isNone && pedido && criteriosInadequados && decisaoConjunta

/-- Source: Lei 147/2015 [anexo] art. 284 n.ºs 2, 3, 4, 13 (vigor 2018-01-01). The group supervisor: the single competent
authority if there is one; otherwise the authority jointly designated by derogation, if lawfully made; otherwise the
authority of n.º 3. -/
def supervisorGrupo284 (autoridadeUnica : Option Nat) (e : Estrutura284) (derrogacao : Option Nat) (derrogacaoValida : Bool) : Nat :=
  match autoridadeUnica with
  | some a => a
  | none => if derrogacaoValida then (derrogacao.getD (porCriterios284 e)) else porCriterios284 e

/-- Source: Lei 147/2015 [anexo] art. 284 n.º 6 (vigor 2018-01-01). Last day of the effort to take a joint decision on the choice of
the group supervisor: three months from the request for discussion. -/
def prazoDecisaoConjunta284 (pedido : Date) : Date := addMonths pedido 3

/-- Source: Lei 147/2015 [anexo] art. 284 n.ºs 6, 8, 9, 10, 13 (vigor 2018-01-01). Who settles the choice: the joint decision within
three months, EIOPA's decision on referral within the period (conformed to by the joint decision), or, absent both, the authority
of n.º 3 (`supervisorDoGrupo`). -/
def decisor284 (p : Processo) (hoje : Date) : Option Decisor := decisor 3 p hoje

/-- Source: Lei 147/2015 [anexo] art. 284 n.º 5 (vigor 2018-01-01). A joint review of the criteria is allowed if none was held in the
same calendar year (reading 1). -/
def revisaoPermitidaAnoCivil284 (anteriores : List Date) (nova : Date) : Bool := anteriores.all (fun d => d.y != nova.y)

/-- Source: Lei 147/2015 [anexo] art. 284 n.º 5 (vigor 2018-01-01). A joint review is allowed if none was held in the twelve months
before it (reading 2; the earlier reviews are not later than the new one). -/
def revisaoPermitida12Meses284 (anteriores : List Date) (nova : Date) : Bool :=
  anteriores.all (fun d => decide (addMonths d 12 < nova))

/-- With a single competent authority, a derogation has no effect. -/
theorem derrogacao_irrelevante_com_autoridade_unica (a : Nat) (e : Estrutura284) (d : Option Nat) (v : Bool) :
    supervisorGrupo284 (some a) e d v = a := rfl

/-- Without a lawful derogation and with no single authority, the criteria of n.º 3 decide (also the fallback of n.º 13). -/
theorem sem_derrogacao_criterios (e : Estrutura284) (d : Option Nat) :
    supervisorGrupo284 none e d false = porCriterios284 e := rfl

/-- A derogation can never be lawful if a single authority is competent for all the undertakings. -/
theorem derrogacao_exige_ausencia_de_autoridade_unica (a : Nat) (p c j : Bool) : podeDerrogar284 (some a) p c j = false := by
  simp [podeDerrogar284]

/-- The two readings of "uma análise por ano" differ: a review on 31 December blocks one on 1 January only under the
twelve-month reading. -/
theorem revisao_ano_civil_vs_12_meses :
    revisaoPermitidaAnoCivil284 [⟨2024, 12, 31⟩] ⟨2025, 1, 1⟩ = true ∧
    revisaoPermitida12Meses284 [⟨2024, 12, 31⟩] ⟨2025, 1, 1⟩ = false := by
  decide

/-! ## Art. 287.º: cooperation and exchange of information -/

/-- Source: Lei 147/2015 [anexo] art. 287 n.º 5 (vigor 1900-01-01). A meeting of all the supervisors involved must be convened at once
when there is a significant breach of the solvency capital requirement or any breach of the minimum capital requirement of a
member undertaking, a significant breach of the group requirement, or other exceptional circumstances. -/
def deveConvocarReuniao287 (incumprimentoSignificativoSCR incumprimentoMCR incumprimentoSignificativoGrupo outrasCircunstancias : Bool) : Bool :=
  incumprimentoSignificativoSCR || incumprimentoMCR || incumprimentoSignificativoGrupo || outrasCircunstancias

/-- Source: Lei 147/2015 [anexo] art. 287 n.º 6 (vigor 1900-01-01). An authority may refer the matter to EIOPA when relevant
information was not communicated, or when a request for cooperation was rejected or had no follow-up within two weeks (14 days). -/
def podeSubmeterEIOPA287 (naoComunicouInformacao pedidoRejeitado : Bool) (pedido : Date) (seguimento : Option Date) (hoje : Date) : Bool :=
  naoComunicouInformacao || pedidoRejeitado || semSeguimento14 pedido seguimento hoje

/-- A request answered on the 14th day has had follow-up; on the 15th it has not. -/
theorem catorze_dias_exemplo :
    semSeguimento14 ⟨2026, 3, 1⟩ (some ⟨2026, 3, 15⟩) ⟨2026, 4, 1⟩ = false ∧
    semSeguimento14 ⟨2026, 3, 1⟩ (some ⟨2026, 3, 16⟩) ⟨2026, 4, 1⟩ = true := by
  decide

/-! ## Arts. 292.º, 293.º: access to and verification of information -/

/-- Source: Lei 147/2015 [anexo] art. 292 n.º 3 (vigor 1900-01-01). The group supervisor may limit, at group level, the regular
reporting of periodicity below one year when every insurance and reinsurance undertaking of the group benefits from the limitation
of 82.º n.ºs 1 to 4. -/
def podeLimitarPeriodicidade292 (beneficiamDaLimitacao : List Bool) : Bool := beneficiamDaLimitacao.all id

/-- Source: Lei 147/2015 [anexo] art. 292 n.º 4 (vigor 1900-01-01). The group supervisor may waive the item-by-item reporting at group
level when every undertaking of the group benefits from the waiver of 82.º n.ºs 5 to 8. -/
def podeDispensarElementoAElemento292 (beneficiamDaDispensa : List Bool) : Bool := beneficiamDaDispensa.all id

/-- Source: Lei 147/2015 [anexo] art. 292 n.º 5 (vigor 1900-01-01). The authorities may approach the group's undertakings directly only
if the information was first requested from the insurer under group supervision and was not given within a reasonable time. -/
def podeDirigirDiretamente292 (pediuAoSujeitoASupervisaoDeGrupo prestouEmPrazoRazoavel : Bool) : Bool :=
  pediuAoSujeitoASupervisaoDeGrupo && !prestouEmPrazoRazoavel

/-- How the ASF verifies information on an undertaking of the group. -/
inductive Via293
  | diretaOuMandatados
  | solicitarAutoridadeOutroEstado

/-- Source: Lei 147/2015 [anexo] art. 293 n.ºs 1, 2 (vigor 1900-01-01). On Portuguese territory the ASF verifies directly or through
mandated persons; for an undertaking situated in another Member State it asks that State's authority to do so (and may take
part). -/
def via293 (empresaEmTerritorioPortugues : Bool) : Via293 :=
  if empresaEmTerritorioPortugues then .diretaOuMandatados else .solicitarAutoridadeOutroEstado

/-- Source: Lei 147/2015 [anexo] art. 293 n.º 6 (vigor 1900-01-01). A dispute may be referred to EIOPA when the request for a
verification had no follow-up in two weeks, or when an authority is prevented from taking part. -/
def podeSubmeterEIOPA293 (pedido : Date) (seguimento : Option Date) (hoje : Date) (impedidaDeParticipar : Bool) : Bool :=
  semSeguimento14 pedido seguimento hoje || impedidaDeParticipar

/-! ## Art. 296.º: reporting of the group's accounts -/

/-- Source: Lei 147/2015 [anexo] art. 296 n.º 3 (vigor 2018-01-01). Last day, whether or not the accounts have been approved:
15 June of the year after the financial year `exercicio`. -/
def limite15Junho296 (exercicio : Nat) : Date := ⟨exercicio + 1, 6, 15⟩

/-- Source: Lei 147/2015 [anexo] art. 296 n.ºs 2, 3 (vigor 2018-01-01). Last day to send the consolidated accounts: 15 days after
the annual general meeting that approves them, but never after 15 June. -/
def prazo296 (exercicio : Nat) (assembleia : Option Date) : Date :=
  match assembleia with
  | some a => if decide (Date.addDays a 15 < limite15Junho296 exercicio) then Date.addDays a 15 else limite15Junho296 exercicio
  | none => limite15Junho296 exercicio

/-- Source: Lei 147/2015 [anexo] art. 296 n.ºs 2, 3 (vigor 2018-01-01). The consolidated accounts were sent by the last day. -/
def entregaEmTempo296 (exercicio : Nat) (assembleia : Option Date) (entrega : Date) : Bool :=
  ate (prazo296 exercicio assembleia) entrega

/-- Source: Lei 147/2015 [anexo] art. 296 n.º 5 (vigor 2018-01-01). The consolidated statement of financial position and profit and
loss account are drawn up at least every six months (the dates, in order). -/
def demonstracoesSemestrais296 (datas : List Date) : Bool := periodicidade 6 datas

/-- Source: Lei 147/2015 [anexo] art. 296 n.º 4 (vigor 2018-01-01). The accounts and elements to be defined are presented certified by a
statutory auditor. -/
def exigeCertificacaoROC296 : Bool := true

/-- The deadline never passes 15 June. -/
theorem prazo296_ate_15_junho (e : Nat) (a : Option Date) : prazo296 e a ≤ limite15Junho296 e := by
  unfold prazo296
  cases a with
  | none => exact Nat.le_refl _
  | some d =>
    simp only []
    split
    · rename_i h; exact Nat.le_of_lt (of_decide_eq_true h)
    · exact Nat.le_refl _

/-- The cut-off: a general meeting on 31 May 2027 gives exactly 15 June; one on 1 June gives 15 June and not 16 June. -/
theorem prazo296_dia_de_corte :
    prazo296 2026 (some ⟨2027, 5, 31⟩) = ⟨2027, 6, 15⟩ ∧
    prazo296 2026 (some ⟨2027, 5, 30⟩) = ⟨2027, 6, 14⟩ ∧
    prazo296 2026 (some ⟨2027, 6, 1⟩) = ⟨2027, 6, 15⟩ := by
  decide

/-- A quarterly duty (225.º) is a fortiori met in the six-monthly rhythm of 296.º n.º 5. -/
theorem trimestral_implica_semestral (l : List Date) (h : demonstracoesTrimestrais225 l = true) :
    demonstracoesSemestrais296 l = true :=
  periodicidade_mono (by decide) l h

end Law.Acts.Lei_147_2015.P004
