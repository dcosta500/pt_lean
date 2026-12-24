import Law.Common
import Law.Prazos.Counting

/-!
# Mediação e angariação imobiliária (DL 69/2011): licences, registrations, deadlines, remuneration, contract, duties,
# warnings, precautionary measures and the frames of the coimas

## Articles formalized
Anexo I (the regime of the contra-ordenações of the InCI): 41 (precautionary measures), 45 (collection of the coimas and
publicity of the sanctions), 46 (destination of the coimas).
Anexo II (mediação e angariação imobiliária): 5, 6, 9, 10, 11, 12, 13 (licence of the mediation companies), 18, 19 (remuneration
and contract), 21 (duties towards the InCI), 24, 25, 26, 28, 29, 30, 35 (registration of the angariadores), 40 (warning),
43 (precautionary measures), 44 (frames of the coimas).
Anexo I art. 44 (competence) is in the triage file.

## Modelling choices and readings
* Dates are `Law.Date`; a period "de um ano / três anos / dois anos" is `Law.Prazos.addMonths` (Código Civil artigo 279.º c)).
  An act is in time through the end of the last day of the period; a fact lasting "um ano" lasts
  through the anniversary day.
* Periods in days: annex I has a general rule, its art. 55 («Na contagem de todos os prazos fixados
  no presente diploma aplicam-se as regras do Código do Procedimento Administrativo»), but its arts.
  41, 45 and 46 set none in days. That rule belongs to the regime republished in annex I (DL
  12/2004). Annex II republishes another act (DL 211/2004), whose art. 55 is on the «caução», and
  has no rule.
* The periods of the procedures before the InCI (arts. 9, 10, 13, 28 and 30) are counted under the
  CPA (art. 72 of the Code of 1991, now art. 87 of that of 2015): the day of the event is not
  counted, the period is suspended on Saturdays, Sundays and holidays, and an end on a day when the
  service is closed passes to the next working day (`fimProcedimento`; `C : Cal` is any calendar of
  holidays and closed days). Three texts say so:
  - the preamble of DL 69/2011, on this activity: «reduzem-se os prazos de apreciação dos pedidos,
    nomeadamente quanto ao prazo final de decisão que passa de 30 dias para 20 dias úteis». Those
    are the «20 dias» of arts. 9 n.º 4 and 28 n.º 4, which do not say «úteis»;
  - arts. 9 n.º 5 and 28 n.º 5 hear the interested parties «nos termos previstos no Código do
    Procedimento Administrativo», and the InCI is a public institute (CPA of 1991 art. 2 n.º 2 b));
  - Código Civil art. 296 applies art. 279 only «na falta de disposição especial em contrário», and
    the CPA is that provision.
  The 30 days of art. 10 n.º 2 b) and the eight of arts. 13 n.º 1 and 30 n.º 2 run from a
  notification by the InCI, for an act before it: nothing in them supports continuous days.
* The communications of arts. 21 and 35 (15 and 30 days) are a duty outside any open procedure,
  which neither the preamble nor art. 9 reaches. There the rule is an argument (`Contagem`):
  - `administrativa`: the act is done before a public institute, so the CPA applies as above;
  - `civil`: Código Civil arts. 279 and 296. The days are continuous, eight and fifteen days count
    as one and two weeks (279 d)), and an end on a Sunday or holiday passes to the first working day
    (`ccEnd`). The start day is not counted either.
* The periods in months and years are validities, durations of a measure, a suspension or a
  contract, the two years for which a principal sanction stays published (art. 45 n.º 4 a)), times
  that must pass before a fact stops counting, and the five calendar years for which the contracts
  are kept (anexo II arts. 21 n.º 2 and 35 n.º 2, `conservacaoExigivel`). None is for an act before
  a service, so the end is not transferred: it may be a Sunday or a holiday.
* Money is in cents. Facts left to judgment ("formação adequada", "motivo", whether the gravity justifies a measure) are `Bool`
  inputs. The minimum compulsory schooling (artigo 26.º) is an input (it changes with the person).
* Anexo I 41 n.º 1: the two conditions ("necessário para a instrução" or "fortes indícios") are alternatives; measure a) also
  needs a violation of the artigos 4.º n.º 1 or 6.º n.º 1 of annex I (those articles are not in this batch, so it is an input).
  N.º 2: "notificação pessoal e via postal" is read as both, or alternatively editais. N.º 3/4 (and annex II 43 n.º 2/3): the measure
  lasts from the decision, until lifting (by the president or by a court) or until the accessory sanction starts, and in any case
  through the anniversary day one year after the decision; lifting and start of the sanction are read as ending the measure on
  that day.
* Anexo I 45 n.º 4 a): "da definitividade ou do trânsito em julgado" is read as the trânsito em julgado if there was a judicial
  appeal, and the definitiveness of the decision otherwise (`transito` is `none` without appeal).
* Anexo I 46: the 60 % / 40 % split is exact (milli-percent, units of 10^-5 cent); the text gives no rounding.
* Anexo II 6 n.º 1: after the revocation of alínea g) the list has no alínea on idoneidade; idoneidade enters through n.º 3 and
  artigo 12.º f). `requisitosLicenca` follows n.º 1 literally and `n1_nao_exige_idoneidade` shows what that means.
  N.º 4 and 5: the count of punishments in each alínea is an input; the two years of n.º 5 run from the full compliance with
  the last sanction of that alínea, and the alínea counts again nothing after the anniversary day. Alíneas h) and i) are limited
  by their own period ("durante o período desta interdição"). N.º 5 does not lift the criminal convictions of l) to t).
  N.º 6 only softens the indications of n.º 4, not the legal impediments of n.º 3.
* Anexo II 6 n.º 4 and 25 n.º 2 share one list of facts (`Antecedentes`); the 25 n.º 2 list has no insolvency alínea. A "crime
  doloso contra o património" is `Crime.patrimonio`; for the crimes whose text says "no âmbito do exercício das actividades" the
  conviction counts only if committed in that scope.
* Anexo II 9 / 28: a request with deficiencies, or without proof of payment of the coimas, is notified within 10 days; the InCI
  fixes at least 15 days (counted from the notification) "sob pena de indeferimento". A notification after the 10 days is not
  said to release the applicant. The 20 days of n.º 4 start at the receipt, or at the delivery of the elements, or (if not delivered
  in time) at the end of the period given. A decision after the 20 days does not undo the tacit approval.
* Anexo II 10 n.º 1 and 29 n.º 1: "oficiosamente revalidada" needs the requirements of the licence (art. 6) or registration
  (art. 25), payment of the fee and of the coimas definitively applied and of other fees owed, and no communication of the
  holder that does not wish to renew.
* Anexo II 12 d): the cessation of the activity cancels the licence unless the company has asked to be suspended under 11 n.º 1 a)
  (this is how "sem prejuízo do disposto na alínea a) do n.º 1 do artigo anterior" is read).
* Anexo II 13 n.º 1 counts the eight days from "a sua notificação", n.º 3 forbids the activity from the "recepção da notificação":
  two dates that can differ (inputs). Anexo II 30 n.º 2 and 4 are the same for the registration.
* Anexo II 18 n.º 2 b) is read as one more case in which the remuneration is due, when the parties so agree. N.º 5: the limit of
  10 % applies to the total of the advances.
* Anexo II 21 / 35: the duties are listed by the letters of n.º 1 (there is no alínea k); a duty with a number of days is counted
  from the occurrence. The contracts are kept "durante os cinco anos civis subsequentes ao da celebração": through the last
  day of the fifth calendar year after the year of the contract.
* Anexo II 40: "punível com coima até" is the maximum of the frame (art. 44), and `reduzida` (n.º 2 of artigo 44.º, attempt and
  negligence) is applied to it: `advertencia_alcance` shows what that reading changes. The two years of n.º 4 run from the
  previous warning for the same infraction.
* Anexo II 43 n.º 1: read as "(fortes indícios of an infraction with maximum ≥ 15 000 €) or (danger ...)", the second `quando`
  being an alternative; the other reading (fortes indícios always needed) is `pressupostoAlternativo` and the two differ
  (`leituras_diferem`). "Considerando a gravidade e a culpa" is an input.
* Anexo II 44: an infraction is identified by article, number and alínea (`Disp`); `classeDe` is the list of the seven alíneas.
  N.º 2: attempt and negligence halve both limits.

## Findings
None. Anexo II republishes the DL 211/2004 (DL 69/2011 art. 12 n.º 2: «É republicado, no anexo ii do
presente decreto-lei […] o Decreto-Lei n.º 211/2004, de 20 de Agosto»), which Lei 15/2013 art. 43.º
a) revoked («O Decreto-Lei n.º 211/2004, de 20 de agosto, alterado pelo Decreto-Lei n.º 69/2011, de
15 de junho»); the base prints it without that mark. The remarks below are about the text of 2011.
Remarks that are not findings:
* `n1_nao_exige_idoneidade`: see above; artigo 11.º n.º 1 b) and 12.º f) show that idoneidade is treated as a requirement of
  artigo 6.º, so the omission in n.º 1 reads as a drafting leftover of the revoked alínea g).
* `art4n2_e_art20_sem_coima`: artigo 6.º n.º 4 c)/e) and 25.º n.º 2 b)/d) name the artigo 4.º n.º 2
  (revoked) and the artigo 20.º n.º 1 to 5, which have no frame in artigo 44.º n.º 1 (the artigo
  20.º infractions are punished under the legislation of the livro de reclamações, per artigo 20.º
  n.º 7). Withdrawn as a finding: it concerns the text of the DL 211/2004, revoked by Lei 15/2013.
* `partilha_21_35`: every alínea of artigos 21.º and 35.º n.º 1 and of 32.º n.º 1 has exactly one frame in artigo 44.º n.º 1.
* `classes_sem_duplicados`, `quadros_consecutivos_sobrepoem`: no provision is in two classes; the frames overlap.
* `leituras_diferem` (43), `advertencia_alcance` (40), `teto_15000` (43): see above.
* `copia_dgc_em_falta_anula`: artigo 19.º n.º 8 makes the contract null also for not sending the
  cláusulas contratuais gerais to the Direcção-Geral do Consumidor (n.º 7), «não podendo esta,
  contudo, ser invocada pela empresa de mediação»: a nullity in the client's favour, a property of
  the rule and not a defect. The text is that of the DL 211/2004, revoked by Lei 15/2013.

## Left out
Anexo I 44 (competence, triaged); anexo II 5 n.º 2 (issue of the cards, only the validity is modelled); 6 n.º 2 (the capital is
determined by the POC: input); 10 n.º 2 a) and n.º 3 only as predicates; 13 n.º 2 as a predicate; 19 n.º 4 (the exclusive right is
stated, not a decidable condition) and n.º 6 as a predicate; 43 n.º 4 (competent court); 45 (publicity) places of publication.
-/

namespace Law.Acts.DL_69_2011.P002

set_option linter.constructorNameAsVariable false

open Law
open Law.Prazos (addMonths Cal ccEnd cpaEnd)

/-- `a` is on or before `b`. -/
def naoDepois (a b : Date) : Bool := decide (a.toDays ≤ b.toDays)

/-- `a` is strictly before `b`. -/
def antes (a b : Date) : Bool := decide (a.toDays < b.toDays)

/-- Source: DL 4/2015 [anexo] art. 87 (vigor 1900-01-01), art. 72 in the Code of 1991. Last day of a
period of `dias` days of a procedure before the InCI, counted from `inicio`. -/
def fimProcedimento (C : Cal) (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd C false inicio.toDays dias)

/-- The rule for counting the communications of arts. 21 and 35, on which annex II is silent. -/
inductive Contagem
  /-- continuous days, Código Civil arts. 279 and 296 -/
  | civil
  /-- working days, CPA art. 87 (art. 72 of the Code of 1991) -/
  | administrativa
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] arts. 279 and 296 (`civil`) or DL 4/2015 [anexo] art. 87
(`administrativa`). Last day of a period of `dias` days counted from `inicio`. -/
def fimPrazo (C : Cal) (regra : Contagem) (inicio : Date) (dias : Nat) : Date :=
  match regra with
  | .civil => Date.ofDays (ccEnd C inicio.toDays dias)
  | .administrativa => fimProcedimento C inicio dias

/-! ## Precautionary measures, annex I art. 41 and annex II art. 43 -/

/-- The two precautionary measures of annex I art. 41 n.º 1. -/
inductive MedidaCautelarI
  | suspensaoPreventiva | suspensaoApreciacao
  deriving DecidableEq, Repr

/-- Facts for annex I art. 41 n.º 1. -/
structure PressupostosI where
  necessariaInstrucao : Bool
  fortesIndicios : Bool
  violaArt4n1ouArt6n1 : Bool

/-- Source: DL 69/2011 [anexo] art. 41 n.º 1 (vigor 1900-01-01). The InCI may order the measure if it is necessary for the
instruction or there are strong indications of the infraction; the preventive suspension of the activity also needs a violation of
n.º 1 of the artigos 4.º or 6.º of the annex. -/
def medidaAdmissivelI (p : PressupostosI) : MedidaCautelarI → Bool
  | .suspensaoPreventiva => (p.necessariaInstrucao || p.fortesIndicios) && p.violaArt4n1ouArt6n1
  | .suspensaoApreciacao => p.necessariaInstrucao || p.fortesIndicios

/-- Source: DL 69/2011 [anexo] art. 41 n.º 2 (vigor 1900-01-01). The suspension of the activity is applied by personal and postal
notification, or by notices at the premises or at the access to the building sites. -/
def aplicacaoSuspensaoValida (notificacaoPessoal viaPostal editais : Bool) : Bool :=
  (notificacaoPessoal && viaPostal) || editais

/-- A precautionary measure in time. `levantamento` is the day of lifting by the president or by a court;
`inicioSancaoAcessoria` the day the accessory sanction of interdiction (or of closing of the establishment) starts. -/
structure Cautelar where
  decisao : Date
  levantamento : Option Date
  inicioSancaoAcessoria : Option Date

/-- Source: DL 69/2011 [anexo] art. 41 n.º 3 e 4; DL 69/2011 [anexo2] art. 43 n.º 2 e 3 (vigor 1900-01-01). The measure is in force
from the decision until lifted or until the accessory sanction starts, and never beyond one year counted from the decision. -/
def Cautelar.vigora (m : Cautelar) (dia : Date) : Bool :=
  naoDepois m.decisao dia && naoDepois dia (addMonths m.decisao 12) &&
  (match m.levantamento with | none => true | some l => antes dia l) &&
  (match m.inicioSancaoAcessoria with | none => true | some s => antes dia s)

/-- No precautionary measure is in force after the anniversary day of the decision, whatever else happens. -/
theorem Cautelar.nao_vigora_apos_um_ano (m : Cautelar) (dia : Date)
    (h : (addMonths m.decisao 12).toDays < dia.toDays) : m.vigora dia = false := by
  have : ¬ dia.toDays ≤ (addMonths m.decisao 12).toDays := by omega
  simp [Cautelar.vigora, naoDepois, this]

/-- Without lifting and without accessory sanction a measure decided on 2025-03-10 is in force on 2026-03-10 and not on 2026-03-11. -/
theorem cautelar_exemplo :
    (Cautelar.mk ⟨2025, 3, 10⟩ none none).vigora ⟨2026, 3, 10⟩ = true ∧
    (Cautelar.mk ⟨2025, 3, 10⟩ none none).vigora ⟨2026, 3, 11⟩ = false ∧
    (Cautelar.mk ⟨2025, 3, 10⟩ (some ⟨2025, 6, 1⟩) none).vigora ⟨2025, 6, 1⟩ = false := by
  decide +kernel

/-- The two precautionary measures of annex II art. 43 n.º 1. -/
inductive MedidaCautelarII
  | encerramentoPreventivo | suspensaoApreciacao
  deriving DecidableEq, Repr

/-- Facts for annex II art. 43 n.º 1. `tetoCoima` is the maximum of the frame of the infraction, in cents. -/
structure PressupostosII where
  fortesIndicios : Bool
  tetoCoima : Cents
  perigoDestruicaoProvas : Bool
  perigoContinuacao : Bool

/-- Source: DL 69/2011 [anexo2] art. 43 n.º 1 (vigor 1900-01-01). Condition of the measures: strong indications of an infraction
whose maximum coima is 15 000 € or more, or danger of destruction of evidence or of continuing the infraction. -/
def pressupostoLiteral (p : PressupostosII) : Bool :=
  (p.fortesIndicios && decide (1500000 ≤ p.tetoCoima)) || p.perigoDestruicaoProvas || p.perigoContinuacao

/-- The other reading of annex II art. 43 n.º 1: strong indications are always needed, and then either the 15 000 € maximum or one
of the dangers. -/
def pressupostoAlternativo (p : PressupostosII) : Bool :=
  p.fortesIndicios && (decide (1500000 ≤ p.tetoCoima) || p.perigoDestruicaoProvas || p.perigoContinuacao)

/-- Source: DL 69/2011 [anexo2] art. 43 n.º 1 a) e b) (vigor 1900-01-01). With the condition met and the gravity and culpa
justifying it (input), the preventive closing needs a violation of artigo 5.º n.º 1 or an infraction tied to the functioning of the
establishment (input); the suspension of the appreciation of a request is always available. -/
def medidaAdmissivelII (p : PressupostosII) (gravidadeECulpaJustificam violaArt5n1ouFuncionamento : Bool) :
    MedidaCautelarII → Bool
  | .encerramentoPreventivo => pressupostoLiteral p && gravidadeECulpaJustificam && violaArt5n1ouFuncionamento
  | .suspensaoApreciacao => pressupostoLiteral p && gravidadeECulpaJustificam

/-- The alternative reading is stricter than the literal one, and they differ: danger of continuing the infraction without strong
indications satisfies only the literal reading. -/
theorem leituras_diferem :
    (∀ p, pressupostoAlternativo p = true → pressupostoLiteral p = true) ∧
    (∃ p, pressupostoLiteral p = true ∧ pressupostoAlternativo p = false) := by
  refine ⟨?_, ⟨⟨false, 0, false, true⟩, by decide, by decide⟩⟩
  intro ⟨a, b, c, d⟩
  cases a <;> cases c <;> cases d <;> simp [pressupostoAlternativo, pressupostoLiteral]

/-! ## Annex I art. 45 and 46: collection, publicity, destination of the coimas -/

/-- Source: DL 69/2011 [anexo] art. 45 n.º 1 (vigor 1900-01-01). A coima applied in a contra-ordenação process and not paid is
collected coercively. -/
def cobrancaCoerciva (aplicada paga : Bool) : Bool := aplicada && !paga

/-- Source: DL 69/2011 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Sanctions and precautionary measures applied in the regulated activity
by a definitive decision are published on the InCI website. -/
def devePublicitar (decisaoDefinitiva : Bool) : Bool := decisaoDefinitiva

/-- What is published (annex I art. 45 n.º 4). `transito` is the day of the trânsito em julgado if there was a judicial appeal. -/
inductive Publicitada
  | sancaoPrincipal (definitiva : Date) (transito : Option Date)
  | sancaoAcessoria (fimDuracao : Date)
  | medidaCautelar (fimDuracao : Date) (levantadaOuRevogada : Option Date)

/-- Source: DL 69/2011 [anexo] art. 45 n.º 4 (vigor 1900-01-01). The publicity stays on the website until: two years after the
decision became definitive or final (principal sanction); the end of the duration (accessory sanction); the end of the duration or
the lifting or revocation, whichever comes first (precautionary measure). -/
def publicidadeMantida : Publicitada → Date → Bool
  | .sancaoPrincipal d t, dia => naoDepois dia (addMonths (t.getD d) 24)
  | .sancaoAcessoria fim, dia => naoDepois dia fim
  | .medidaCautelar fim l, dia => naoDepois dia fim && (match l with | none => true | some x => antes dia x)

/-- A principal sanction that became definitive on 2025-01-15 is still published on 2027-01-15 and not on 2027-01-16; with a
judicial appeal ending on 2025-09-01 the date moves to 2027-09-01. -/
theorem publicidade_principal_exemplo :
    publicidadeMantida (.sancaoPrincipal ⟨2025, 1, 15⟩ none) ⟨2027, 1, 15⟩ = true ∧
    publicidadeMantida (.sancaoPrincipal ⟨2025, 1, 15⟩ none) ⟨2027, 1, 16⟩ = false ∧
    publicidadeMantida (.sancaoPrincipal ⟨2025, 1, 15⟩ (some ⟨2025, 9, 1⟩)) ⟨2027, 1, 16⟩ = true ∧
    publicidadeMantida (.sancaoPrincipal ⟨2025, 1, 15⟩ (some ⟨2025, 9, 1⟩)) ⟨2027, 9, 2⟩ = false := by
  decide +kernel

/-- Source: DL 69/2011 [anexo] art. 46 (vigor 1900-01-01). The share of the State (60 %) of the coimas received, in units of
10^-5 cent. -/
def parteEstado (total : Cents) : Int := scaled total 60000

/-- Source: DL 69/2011 [anexo] art. 46 (vigor 1900-01-01). The share of the InCI (40 %) of the coimas received, in units of
10^-5 cent. -/
def parteInCI (total : Cents) : Int := scaled total 40000

/-- The two shares add up exactly to the coimas received (in the same unit), and neither is negative. -/
theorem partilha_coimas_exata (total : Cents) (h : 0 ≤ total) :
    parteEstado total + parteInCI total = scaled total 100000 ∧ 0 ≤ parteEstado total ∧ 0 ≤ parteInCI total := by
  simp only [parteEstado, parteInCI, scaled]
  exact ⟨by omega, Int.mul_nonneg h (by decide), Int.mul_nonneg h (by decide)⟩

/-! ## Annex II art. 5, 6: the licence -/

/-- Source: DL 69/2011 [anexo2] art. 5 n.º 3 (vigor 1900-01-01). A licence or identification card is valid for three years from its
issue. -/
def licencaValida (emissao dia : Date) : Bool := naoDepois emissao dia && naoDepois dia (addMonths emissao 36)

/-- Source: DL 69/2011 [anexo2] art. 5 n.º 3 (vigor 1900-01-01). A revalidation extends the validity by an identical period of three
years (counted here from the end of the previous period). -/
def fimRevalidacao (fimAnterior : Date) : Date := addMonths fimAnterior 36

/-- Source: DL 69/2011 [anexo2] art. 5 n.º 1 (vigor 1900-01-01). The activity of mediação imobiliária depends on a licence granted
by the InCI (a valid one, in the sense of n.º 3). -/
def mediacaoPermitida (temLicencaValida : Bool) : Bool := temLicencaValida

/-- Requirements of annex II art. 6 n.º 1. `capitalProprio` is determined as set by the POC (n.º 2), in cents. -/
structure RequisitosLicenca where
  firmaConforme : Bool
  objetoInclui : Bool
  situacaoRegularizada : Bool
  capacidadeProfissional : Bool
  seguroResponsabilidade : Bool
  capitalProprio : Cents

/-- Source: DL 69/2011 [anexo2] art. 6 n.º 1 (vigor 1900-01-01). The licence is granted and kept if all of alíneas a) to f) hold
(alínea g) is revoked): firm, object, regular tax and social security situation, professional capacity, civil liability insurance,
positive own capital. -/
def requisitosLicenca (r : RequisitosLicenca) : Bool :=
  r.firmaConforme && r.objetoInclui && r.situacaoRegularizada && r.capacidadeProfissional && r.seguroResponsabilidade &&
    decide (0 < r.capitalProprio)

/-- Legal impediments to idoneidade, annex II art. 6 n.º 3 (and for the registration, art. 25 n.º 1 d)). -/
structure ImpedimentosIdoneidade where
  proibicaoComercio : Bool
  inibicaoDeclaradaInsolvencia : Bool
  inibicaoLevantada : Bool
  reabilitacaoDecretada : Bool

/-- Source: DL 69/2011 [anexo2] art. 6 n.º 3 (vigor 1900-01-01). Not commercially suitable: legal prohibition to trade, or inhibition
declared in an insolvency process as long as it is not lifted and the rehabilitation decreed. -/
def naoIdoneaPorImpedimento (i : ImpedimentosIdoneidade) : Bool :=
  i.proibicaoComercio || (i.inibicaoDeclaradaInsolvencia && !(i.inibicaoLevantada && i.reabilitacaoDecretada))

/-- A group of equal punishments (a number of coimas for wilful infractions) and the day the last sanction was fully complied with. -/
structure Situacao where
  numero : Nat
  cumprimentoUltimaSancao : Option Date

/-- The crimes of annex II art. 6 n.º 4 l) to t) and art. 25 n.º 2 j) to s). -/
inductive Crime
  | propriedadeIndustrial | patrimonio | falsificacaoDocumento | branqueamento | corrupcao | tributarios
  | desobediencia | quebraMarcasOuSelos | arrancamentoEditais
  deriving DecidableEq, Repr

/-- The crimes whose text adds "quando praticado no âmbito do exercício das actividades de mediação imobiliária ou de angariação". -/
def Crime.exigeAmbito : Crime → Bool
  | .falsificacaoDocumento | .desobediencia | .quebraMarcasOuSelos | .arrancamentoEditais => true
  | _ => false

/-- A conviction. -/
structure Condenacao where
  crime : Crime
  transitadaEmJulgado : Bool
  prisaoEfetiva : Bool
  praticadoNoAmbitoDaAtividade : Bool

/-- A conviction that counts: final, to effective prison, and in the scope of the activity where the text requires it. -/
def Condenacao.releva (c : Condenacao) : Bool :=
  c.transitadaEmJulgado && c.prisaoEfetiva && (!c.crime.exigeAmbito || c.praticadoNoAmbitoDaAtividade)

/-- The record of a person (and of the companies of which it was administrator) for annex II art. 6 n.º 4 and art. 25 n.º 2.
The `Situacao`s count the punishments for wilful (dolosos) infractions. -/
structure Antecedentes where
  insolvenciaDeclarada : Bool
  planoInsolvenciaJudicial : Bool
  coimas32ce : Situacao
  coimas4n2_32abfg_33_34n3 : Situacao
  coimas24n1_30n4 : Situacao
  violacaoRepetida33_34 : Bool
  adminEmpresa2n6_14_20 : Situacao
  adminEmpresa44b : Situacao
  coima44a : Situacao
  violacaoRepetida16_17_18 : Bool
  interdicaoPropriaEmCurso : Bool
  interdicaoEmpresaDoAdminEmCurso : Bool
  coimasCPI : Situacao
  condenacoes : List Condenacao

/-- The punishments of an alínea no longer count after two years from the full compliance with the last sanction. -/
def Situacao.expirou (s : Situacao) (dia : Date) : Bool :=
  match s.cumprimentoUltimaSancao with
  | none => false
  | some c => antes (addMonths c 24) dia

/-- At least `k` punishments of the alínea that still count at `dia`. -/
def Situacao.conta (s : Situacao) (dia : Date) (k : Nat) : Bool := decide (k ≤ s.numero) && !s.expirou dia

/-- The indications of lack of idoneidade (common core of annex II art. 6 n.º 4 and 25 n.º 2); `comInsolvencia` is the art. 6 only
alínea a). -/
def indicios (a : Antecedentes) (dia : Date) (comInsolvencia : Bool) : Bool :=
  (comInsolvencia && a.insolvenciaDeclarada && !a.planoInsolvenciaJudicial) ||
  a.coimas32ce.conta dia 3 ||
  a.coimas4n2_32abfg_33_34n3.conta dia 2 ||
  (a.coimas24n1_30n4.conta dia 1 && a.violacaoRepetida33_34) ||
  a.adminEmpresa2n6_14_20.conta dia 3 ||
  a.adminEmpresa44b.conta dia 2 ||
  (a.coima44a.conta dia 1 && a.violacaoRepetida16_17_18) ||
  a.interdicaoPropriaEmCurso || a.interdicaoEmpresaDoAdminEmCurso ||
  a.coimasCPI.conta dia 1 ||
  a.condenacoes.any Condenacao.releva

/-- Source: DL 69/2011 [anexo2] art. 6 n.º 4 e 5 (vigor 1900-01-01). Lack of idoneidade of a mediation company (or of its
administrators) is indicated by insolvency (unless a plan was decreed), the repeated or wilful punishments listed in alíneas b) to g)
and j) (which stop counting two years after the last sanction was complied with), the interdiction while it lasts, and the final
convictions to effective prison of alíneas l) to t). -/
def indiciaFaltaIdoneidadeMediadora (a : Antecedentes) (dia : Date) : Bool := indicios a dia true

/-- Source: DL 69/2011 [anexo2] art. 6 n.º 3 e 6 (vigor 1900-01-01). Commercially suitable: no legal impediment, and either no
indication of n.º 4 or a justified decision of the InCI (input) that the conditions of idoneidade are met. -/
def idoneaComercialmente (i : ImpedimentosIdoneidade) (indicada inciConsideraIdoneaJustificadamente : Bool) : Bool :=
  !naoIdoneaPorImpedimento i && (!indicada || inciConsideraIdoneaJustificadamente)

/-- A licence can be granted under n.º 1 although the company is not suitable: n.º 1 does not mention idoneidade (alínea g revoked),
and then artigo 12.º f) cancels it. -/
theorem n1_nao_exige_idoneidade :
    ∃ (r : RequisitosLicenca) (i : ImpedimentosIdoneidade),
      requisitosLicenca r = true ∧ idoneaComercialmente i false false = false := by
  exact ⟨⟨true, true, true, true, true, 1⟩, ⟨true, false, false, false⟩, by decide, by decide⟩

/-- A criminal conviction of l) to t) of n.º 4 never expires under n.º 5: the two years apply only to the coima alíneas. -/
theorem condenacao_nao_expira (a : Antecedentes) (dia : Date) (c : Condenacao) (hc : c ∈ a.condenacoes)
    (h : c.releva = true) : indicios a dia true = true := by
  simp only [indicios]
  have : a.condenacoes.any Condenacao.releva = true := List.any_eq_true.mpr ⟨c, hc, h⟩
  simp [this]

/-- Source: DL 69/2011 [anexo2] art. 25 n.º 2 e 3 (vigor 1900-01-01). Lack of idoneidade of an angariador is indicated by the same
punishments, interdiction and convictions (here without the insolvency alínea). -/
def indiciaFaltaIdoneidadeAngariador (a : Antecedentes) (dia : Date) : Bool := indicios a dia false

/-- Source: DL 69/2011 [anexo2] art. 25 n.º 4 (vigor 1900-01-01). Same as in the artigo 6.º: the indications do not prevent the
InCI from deciding, with justification, that the conditions of idoneidade are met. -/
def angariadorIdoneo (i : ImpedimentosIdoneidade) (indicada inciConsideraIdoneaJustificadamente : Bool) : Bool :=
  idoneaComercialmente i indicada inciConsideraIdoneaJustificadamente

/-! ## Annex II art. 9, 28: the procedure for licensing and registration; art. 10, 29: revalidation -/

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 2 e 3; DL 69/2011 [anexo2] art. 28 n.º 2 e 3 (vigor 1900-01-01). A request needs
correction when it has omissions or deficiencies that can be corrected, or when there is no proof of payment of the coimas
applied by the InCI by definitive decision. -/
def pedidoPrecisaCorrecao (omissoesOuDeficiencias semComprovativoCoimas : Bool) : Bool :=
  omissoesOuDeficiencias || semComprovativoCoimas

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 2; DL 69/2011 [anexo2] art. 28 n.º 2
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. Last day to notify the
applicant to correct: 10 days from the submission. -/
def limiteNotificacaoCorrecao (C : Cal) (apresentacao : Date) : Date :=
  fimProcedimento C apresentacao 10

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 2; DL 69/2011 [anexo2] art. 28 n.º 2 (vigor 1900-01-01). The period fixed by the InCI for
the correction cannot be shorter than 15 days. -/
def prazoCorrecaoAdmissivel (dias : Nat) : Bool := decide (15 ≤ dias)

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 2; DL 69/2011 [anexo2] art. 28 n.º 2
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. End of the period to correct,
counted from the notification. -/
def fimPrazoCorrecao (C : Cal) (notificacao : Date) (dias : Nat) : Date :=
  fimProcedimento C notificacao dias

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 2; DL 69/2011 [anexo2] art. 28 n.º 2 (vigor 1900-01-01). The request is refused if the
applicant was notified and did not correct (or deliver) within the period. -/
def indeferidoPorFaltaDeCorrecao (notificado : Bool) (fim : Date) (entrega : Option Date) : Bool :=
  notificado && (match entrega with | none => true | some e => antes fim e)

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 4; DL 69/2011 [anexo2] art. 28 n.º 4 (vigor 1900-01-01). Start of the 20 days for the
decision: the receipt of the request; when there was a notification to correct, the delivery of the elements, or if not delivered in
time, the end of the period given. -/
def inicioPrazoDecisao (recepcao : Date) (fimPrazo : Option Date) (entrega : Option Date) : Date :=
  match fimPrazo with
  | none => recepcao
  | some f => match entrega with
    | some e => if naoDepois e f then e else f
    | none => f

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 4; DL 69/2011 [anexo2] art. 28 n.º 4
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. The InCI has 20 days for the
final decision. -/
def limiteDecisao (C : Cal) (inicio : Date) : Date := fimProcedimento C inicio 20

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 5; DL 69/2011 [anexo2] art. 28 n.º 5
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. The final decision is notified
within five days at most. -/
def limiteNotificacaoDecisao (C : Cal) (decisao : Date) : Date :=
  fimProcedimento C decisao 5

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 6; DL 69/2011 [anexo2] art. 28 n.º 6
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. When the 20 days pass without
a final decision, the request is tacitly approved. -/
def deferimentoTacito (C : Cal) (inicio : Date) (decisao : Option Date)
    (hoje : Date) : Bool :=
  antes (limiteDecisao C inicio) hoje &&
    (match decisao with | none => true | some d => antes (limiteDecisao C inicio) d)

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 7; DL 69/2011 [anexo2] art. 28 n.º 7
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. The guide for payment of the
fee is issued in the 10 days after the decision, or after the end of the 20 days if tacit. -/
def limiteGuiaPagamento (C : Cal) (decisaoOuFimDoPrazo : Date) : Date :=
  fimProcedimento C decisaoOuFimDoPrazo 10

/-- Example with the national holidays: a request received on 3 December 2026 is tacitly approved
only from 6 January 2027, because the weekends and the holidays of 8 and 25 December and 1 January
are skipped. -/
theorem deferimento_tacito_exemplo :
    limiteDecisao Law.Prazos.pt ⟨2026, 12, 3⟩ = ⟨2027, 1, 5⟩ := by
  decide +kernel

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 8 (vigor 1900-01-01). The approval of a licence takes effect only with the fee paid in
time, the coimas owed paid, and the civil liability policy presented. -/
def deferimentoLicencaEficaz (taxaPagaNoPrazo coimasPagas apolicePresentada : Bool) : Bool :=
  taxaPagaNoPrazo && coimasPagas && apolicePresentada

/-- Source: DL 69/2011 [anexo2] art. 28 n.º 8 (vigor 1900-01-01). The approval of a registration takes effect only with the fee paid
in time and the coimas owed paid. -/
def deferimentoInscricaoEficaz (taxaPagaNoPrazo coimasPagas : Bool) : Bool := taxaPagaNoPrazo && coimasPagas

/-- Source: DL 69/2011 [anexo2] art. 9 n.º 9; DL 69/2011 [anexo2] art. 10 n.º 4; DL 69/2011 [anexo2] art. 28 n.º 9;
DL 69/2011 [anexo2] art. 29 n.º 2 (vigor 1900-01-01). A new request made before a year has elapsed since the procedure was
extinguished for lack of payment of the fee pays an increased fee. -/
def agravamentoTaxa (extincao novoPedido : Date) : Bool :=
  naoDepois extincao novoPedido && naoDepois novoPedido (addMonths extincao 12)

/-- Facts of the automatic revalidation. -/
structure FactosRevalidacao where
  comunicouNaoRenovarOuCessar : Bool
  requisitosCumpridos : Bool
  taxaPaga : Bool
  coimasDefinitivasPagas : Bool
  outrasTaxasPagas : Bool

/-- Source: DL 69/2011 [anexo2] art. 10 n.º 1; DL 69/2011 [anexo2] art. 29 n.º 1 (vigor 1900-01-01). The licence (registration) is
revalidated by the InCI itself unless the holder said it does not wish to renew or will cease, if the requirements of artigo 6.º
(25.º) hold and the fee, the definitive coimas and other fees owed are paid. -/
def revalidadaOficiosamente (f : FactosRevalidacao) : Bool :=
  !f.comunicouNaoRenovarOuCessar && f.requisitosCumpridos && f.taxaPaga && f.coimasDefinitivasPagas && f.outrasTaxasPagas

/-- Source: DL 69/2011 [anexo2] art. 10 n.º 5; DL 69/2011 [anexo2] art. 29 n.º 3 (vigor 1900-01-01). The revalidation takes effect
only if the fee is paid in the period fixed. -/
def revalidacaoEficaz (revalidada taxaPagaNoPrazo : Bool) : Bool := revalidada && taxaPagaNoPrazo

/-- Source: DL 69/2011 [anexo2] art. 10 n.º 2 b) (vigor 1900-01-01), with DL 4/2015 [anexo] art. 87.
The interested parties are notified to present within 30 days the other elements that cannot be
obtained by the InCI itself. -/
def limiteElementosRevalidacao (C : Cal) (notificacao : Date) : Date :=
  fimProcedimento C notificacao 30

/-- Source: DL 69/2011 [anexo2] art. 10 n.º 3 (vigor 1900-01-01). A company with its seat in another EU Member State must, when the
InCI asks, present a copy of its balance sheet and income statement with translation. -/
def deveApresentarContasTraduzidas (sedeNoutroEstadoMembro inciSolicitou : Bool) : Bool :=
  sedeNoutroEstadoMembro && inciSolicitou

/-! ## Annex II art. 11, 12, 13: suspension, cancellation, effects -/

/-- Source: DL 69/2011 [anexo2] art. 11 n.º 2 (vigor 1900-01-01). The suspension lasts at most one year, and never past the end of the
validity of the licence. -/
def fimMaximoSuspensao (inicio validadeAte : Date) : Date :=
  if naoDepois (addMonths inicio 12) validadeAte then addMonths inicio 12 else validadeAte

/-- The limit of the suspension is never later than the end of the licence nor than the anniversary day of the start. -/
theorem fimMaximoSuspensao_limites (inicio validade : Date) :
    (fimMaximoSuspensao inicio validade).toDays ≤ validade.toDays ∧
    (fimMaximoSuspensao inicio validade).toDays ≤ (addMonths inicio 12).toDays := by
  unfold fimMaximoSuspensao naoDepois
  by_cases h : (addMonths inicio 12).toDays ≤ validade.toDays
  · simp [h]
  · simp [h]; omega

/-- Facts for the suspension and cancellation of a licence. -/
structure FactosLicenca where
  empresaRequerSuspensao : Bool
  deixouDeReunirRequisito : Bool
  empresaRequerCancelamento : Bool
  suspensaoNaoRegularizada : Bool
  sancaoInterdicao : Bool
  extincaoDaEmpresa : Bool
  cessouAtividade : Bool
  naoPagouCoimasDefinitivas : Bool
  deixouDeSerIdonea : Bool

/-- Source: DL 69/2011 [anexo2] art. 12 (vigor 1900-01-01). Cancelled: on request; if suspended and not regularised (art. 11 n.º 3
and 4); on the sanction of interdiction; on extinction of the company or cessation of the activity (unless the company asked for
suspension under art. 11 n.º 1 a)); if the coimas by definitive decision are not paid voluntarily; if no longer suitable. -/
def licencaCancelada (f : FactosLicenca) : Bool :=
  f.empresaRequerCancelamento || f.suspensaoNaoRegularizada || f.sancaoInterdicao || f.extincaoDaEmpresa ||
    (f.cessouAtividade && !f.empresaRequerSuspensao) || f.naoPagouCoimasDefinitivas || f.deixouDeSerIdonea

/-- Source: DL 69/2011 [anexo2] art. 11 n.º 1 (vigor 1900-01-01). Suspended: companies that ask for it, and companies that cease to
meet any requirement of artigo 6.º, without prejudice to the cancellation for lack of idoneidade (artigo 12.º f)). -/
def licencaSuspensa (f : FactosLicenca) : Bool :=
  (f.empresaRequerSuspensao || (f.deixouDeReunirRequisito && !f.deixouDeSerIdonea)) && !licencaCancelada f

/-- Why a licence is suspended (annex II art. 11 n.º 1). -/
inductive MotivoSuspensao
  | aRequerimento | faltaDeRequisito
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 11 n.º 3 e 4 (vigor 1900-01-01). The suspension is lifted after proof of the requirements of
entry into the activity; if it was requested, only at the request of the company. -/
def suspensaoLevantada (m : MotivoSuspensao) (empresaSolicitou comprovouRequisitos : Bool) : Bool :=
  match m with
  | .aRequerimento => empresaSolicitou && comprovouRequisitos
  | .faltaDeRequisito => comprovouRequisitos

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 1; DL 69/2011 [anexo2] art. 30 n.º 2
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. Last day to hand over the
licence and cards (the card, for a registration): eight days from the notification. -/
def limiteEntregaTitulos (C : Cal) (notificacao : Date) : Date :=
  fimProcedimento C notificacao 8

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 1; DL 69/2011 [anexo2] art. 30 n.º 2
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87. After the eight days without
delivery the documents are immediately seized. -/
def apreensaoImediata (C : Cal) (notificacao hoje : Date)
    (entregueEm : Option Date) : Bool :=
  let fim := limiteEntregaTitulos C notificacao
  antes fim hoje && (match entregueEm with | none => true | some e => antes fim e)

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 2; DL 69/2011 [anexo2] art. 30 n.º 3 (vigor 1900-01-01). On cancellation the company
(angariador) must also send the copy of the declaration of alteration or cessation delivered to the tax authority. -/
def deveRemeterDeclaracaoFiscal (cancelada : Bool) : Bool := cancelada

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 3; DL 69/2011 [anexo2] art. 30 n.º 4 (vigor 1900-01-01). From the receipt of the
notification of suspension or cancellation the activity is forbidden. -/
def exercicioVedado (recepcaoNotificacao dia : Date) : Bool := naoDepois recepcaoNotificacao dia

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). Suspension or cancellation of the licence requires closing the
establishments and temporary posts (otherwise compulsory closing). -/
def devemEncerrarEstabelecimentos (suspensaOuCancelada : Bool) : Bool := suspensaOuCancelada

/-- Source: DL 69/2011 [anexo2] art. 13 n.º 4 (vigor 1900-01-01). Suspension and cancellation make the mediation contracts lapse. -/
def contratosCaducam (suspensaOuCancelada : Bool) : Bool := suspensaOuCancelada

/-! ## Annex II art. 18, 19: remuneration and contract -/

/-- Facts for the remuneration of the mediation company. -/
structure Mediacao where
  negocioConcluidoEPerfeito : Bool
  exclusividadeComProprietario : Bool
  naoConcretizadoPorCausaDoCliente : Bool
  promessaCelebrada : Bool
  partesPrevemPagamentoAposPromessa : Bool

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 1 e 2 (vigor 1900-01-01). The remuneration is due on the conclusion and perfection of the
business; also if, under an exclusive contract with the owner, it fails for a cause attributable to the client; and after a promissory
contract when the parties so provide. -/
def remuneracaoDevida (m : Mediacao) : Bool :=
  m.negocioConcluidoEPerfeito || (m.exclusividadeComProprietario && m.naoConcretizadoPorCausaDoCliente) ||
    (m.promessaCelebrada && m.partesPrevemPagamentoAposPromessa)

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 7 (vigor 1900-01-01). A change of party by the exercise of a right of preference does not
remove the right to remuneration: the business counts as concluded when concluded with the preferential holder. -/
def negocioConcluidoParaRemuneracao (comInteressado comTitularDaPreferencia : Bool) : Bool :=
  comInteressado || comTitularDaPreferencia

/-- An advance on the remuneration (annex II art. 18 n.º 4 and 5), in cents. -/
structure Adiantamento where
  contratoComCompradorOuArrendatario : Bool
  previstoExpressamenteNoContrato : Bool
  imovelAngariadoSatisfazCliente : Bool
  totalAdiantado : Cents
  remuneracaoAcordada : Cents

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 4 e 5 (vigor 1900-01-01). An advance is allowed only under a contract with the buyer or
tenant that expressly provides it, after a property that suits the client has been found, and for at most 10 % of the agreed
remuneration in total. -/
def adiantamentoAdmissivel (a : Adiantamento) : Bool :=
  a.contratoComCompradorOuArrendatario && a.previstoExpressamenteNoContrato && a.imovelAngariadoSatisfazCliente &&
    decide (scaled a.totalAdiantado 100000 ≤ scaled a.remuneracaoAcordada 10000)

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 3 (vigor 1900-01-01). The company may receive money for remuneration only when the
remuneration is due, or as an admissible advance. -/
def recebimentoPermitido (m : Mediacao) (a : Option Adiantamento) : Bool :=
  remuneracaoDevida m || (match a with | none => false | some x => adiantamentoAdmissivel x)

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 4 (vigor 1900-01-01). The advances must be returned if the business is not concluded. -/
def adiantamentoADevolver (negocioConcretizado : Bool) : Bool := !negocioConcretizado

/-- Who owes the remuneration when the company has contracts with both parties on the same property. -/
inductive Responsavel
  | primeiroContratante | segundoContratante | repartida | indeterminado
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 18 n.º 6 (vigor 1900-01-01). With contracts with both parties on the same property, only who
contracted first owes the remuneration, unless all agree expressly to divide it. Contracts on the same day leave it undetermined. -/
def responsavelRemuneracao (dataPrimeiro dataSegundo : Date) (acordoExpressoDeTodas : Bool) : Responsavel :=
  if acordoExpressoDeTodas then .repartida
  else if antes dataPrimeiro dataSegundo then .primeiroContratante
  else if antes dataSegundo dataPrimeiro then .segundoContratante
  else .indeterminado

/-- Facts of a mediation contract. -/
structure ContratoMediacao where
  escrito : Bool
  identificaImovelEOnus : Bool
  identificaNegocio : Bool
  condicoesRemuneracaoComIVA : Bool
  identificaSeguro : Bool
  prazoMeses : Option Nat
  exclusividade : Bool
  exclusividadeExpressa : Bool
  usaClausulasGerais : Bool
  copiaEnviadaDGC : Bool

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 2 (vigor 1900-01-01). The contract must contain: the property with its encumbrances,
the business, the remuneration (with the rate of IVA) and the civil liability insurance. -/
def elementosCompletos (c : ContratoMediacao) : Bool :=
  c.identificaImovelEOnus && c.identificaNegocio && c.condicoesRemuneracaoComIVA && c.identificaSeguro

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 3 (vigor 1900-01-01). If the contract says nothing on its duration it is made for six
months. -/
def duracaoMeses (c : ContratoMediacao) : Nat := c.prazoMeses.getD 6

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 3 (vigor 1900-01-01). The last day of the contract counted from its start. -/
def fimContrato (inicio : Date) (c : ContratoMediacao) : Date := addMonths inicio (duracaoMeses c)

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 4 e 5 (vigor 1900-01-01). Exclusivity exists, and gives the company the sole right to
promote the business, only if it is expressly in the contract. -/
def exclusividadeEfetiva (c : ContratoMediacao) : Bool := c.exclusividade && c.exclusividadeExpressa

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 1, 2 e 7 e 8 (vigor 1900-01-01). The contract is null if not in writing, if it lacks
a mandatory element, or if the copy of the draft general clauses was not sent to the Direcção-Geral do Consumidor. -/
def contratoNulo (c : ContratoMediacao) : Bool :=
  !c.escrito || !elementosCompletos c || (c.usaClausulasGerais && !c.copiaEnviadaDGC)

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 8 (vigor 1900-01-01). The nullity cannot be invoked by the mediation company. -/
def nulidadeInvocavel (c : ContratoMediacao) (invocaEmpresaMediadora : Bool) : Bool :=
  contratoNulo c && !invocaEmpresaMediadora

/-- Source: DL 69/2011 [anexo2] art. 19 n.º 6 (vigor 1900-01-01). The services of artigo 2.º n.º 3 provided under a mediation contract
must be in it expressly, with the elements of n.º 2 c); the company then acts as mandatary without representation. -/
def servicosAdicionaisRegulares (prestaServicos constamExpressamente constamElementosRemuneracao : Bool) : Bool :=
  !prestaServicos || (constamExpressamente && constamElementosRemuneracao)

/-- A contract that is in writing and complete but whose general clauses were not sent to the Direcção-Geral do Consumidor is null. -/
theorem copia_dgc_em_falta_anula :
    ∃ c : ContratoMediacao, elementosCompletos c = true ∧ c.escrito = true ∧ contratoNulo c = true := by
  exact ⟨⟨true, true, true, true, true, none, false, false, true, false⟩, by decide, rfl, by decide⟩

/-! ## Annex II art. 21, 35: duties towards the InCI -/

/-- How a duty to communicate is timed. -/
inductive Prazo
  | dias (n : Nat) | previa | fixadoPeloInCI | semPrazo
  deriving DecidableEq, Repr

/-- The alíneas of annex II art. 21 n.º 1 (there is no alínea k). -/
inductive Dever21
  | a | b | c | d | e | f | g | h | i | j | l | m
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 21 n.º 1 (vigor 1900-01-01). Time of each duty: a) 15 days from the occurrence; b) prior
communication; c) 30 days from the occurrence; d) the period fixed by the InCI; the others have no period. -/
def Dever21.prazo : Dever21 → Prazo
  | .a => .dias 15
  | .b => .previa
  | .c => .dias 30
  | .d => .fixadoPeloInCI
  | _ => .semPrazo

/-- Source: DL 69/2011 [anexo2] art. 21 n.º 1 f) e g), n.º 2 (vigor 1900-01-01). The contracts filed under alíneas f) and g). -/
def Dever21.arquivaContratos : Dever21 → Bool
  | .f | .g => true
  | _ => false

/-- The alíneas of annex II art. 35 n.º 1. -/
inductive Dever35
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 35 n.º 1 (vigor 1900-01-01). Time of each duty of the angariadores: a) 15 days from the
occurrence; b) prior; c) 30 days; d) the period fixed by the InCI; the others have no period. -/
def Dever35.prazo : Dever35 → Prazo
  | .a => .dias 15
  | .b => .previa
  | .c => .dias 30
  | .d => .fixadoPeloInCI
  | _ => .semPrazo

/-- Source: DL 69/2011 [anexo2] art. 35 n.º 1 e) e n.º 2 (vigor 1900-01-01). The contract filed under alínea e). -/
def Dever35.arquivaContratos : Dever35 → Bool
  | .e => true
  | _ => false

/-- Source: DL 69/2011 [anexo2] art. 21 n.º 1 a), c); DL 69/2011 [anexo2] art. 35 n.º 1 a), c)
(vigor 1900-01-01), with DL 4/2015 [anexo] art. 87 or DL 47344/1966 [anexo]
arts. 279 and 296 (`regra`). Last day of a
communication with a period in days, counted from the occurrence; none for the other kinds. -/
def limiteComunicacao (C : Cal) (regra : Contagem) (p : Prazo) (ocorrencia : Date) : Option Date :=
  match p with
  | .dias n => some (fimPrazo C regra ocorrencia n)
  | _ => none

/-- Source: DL 69/2011 [anexo2] art. 21 n.º 2; DL 69/2011 [anexo2] art. 35 n.º 2 (vigor 1900-01-01). The contracts filed are kept
through the five calendar years after the year of their celebration. -/
def conservacaoExigivel (anoCelebracao anoAtual : Nat) : Bool :=
  decide (anoCelebracao ≤ anoAtual) && decide (anoAtual ≤ anoCelebracao + 5)

/-! ## Annex II art. 24, 25, 26: the angariadores -/

/-- Source: DL 69/2011 [anexo2] art. 24 n.º 1 e 2 (vigor 1900-01-01). A provider established in Portugal needs registration with the
InCI and a service contract with a licensed mediation company; one not established needs to comply with the artigo 4.º-A and have
the contract with a company licensed or legally operating in Portugal. -/
def angariacaoPermitida (estabelecidoEmPortugal inscritoNoInCI cumpreArt4A contratoComMediadoraHabilitada : Bool) : Bool :=
  contratoComMediadoraHabilitada && (if estabelecidoEmPortugal then inscritoNoInCI else cumpreArt4A)

/-- Source: DL 69/2011 [anexo2] art. 24 n.º 4 (vigor 1900-01-01). The registration and the identification card are valid for three
years; the revalidation is for identical periods. -/
def inscricaoValida (emissao dia : Date) : Bool := naoDepois emissao dia && naoDepois dia (addMonths emissao 36)

/-- Requirements of annex II art. 25 n.º 1. -/
structure RequisitosInscricao where
  empresarioEmNomeIndividual : Bool
  firmaConforme : Bool
  domicilioNoEEE : Bool
  situacaoRegularizada : Bool
  capacidadeProfissional : Bool
  idoneo : Bool

/-- Source: DL 69/2011 [anexo2] art. 25 n.º 1 (vigor 1900-01-01). The registration is made and kept if all hold: sole trader with the
required firm and an effective domicile in the EEA; regular tax and social security situation; professional capacity; idoneidade. -/
def requisitosInscricao (r : RequisitosInscricao) : Bool :=
  r.empresarioEmNomeIndividual && r.firmaConforme && r.domicilioNoEEE && r.situacaoRegularizada &&
    r.capacidadeProfissional && r.idoneo

/-- Facts of the professional capacity of an angariador. `escolaridadeMinimaObrigatoriaAnos` is the minimum compulsory schooling that
applies to the person, in years. -/
structure Capacidade where
  escolaridadeMinimaObrigatoriaAnos : Nat
  possuiEscolaridadeMinima : Bool
  formacaoInicialAdequada : Bool
  formacaoContinuaAdequada : Bool
  grauSuperiorEmAreaDominante : Bool
  anosExperienciaAdequada : Nat

/-- Source: DL 69/2011 [anexo2] art. 26 n.º 1 a 3 (vigor 1900-01-01). Professional capacity: the minimum compulsory schooling, adequate
initial training (dispensed with a bachelor, licenciado or master in the relevant area) and continuing training; and, when the
minimum compulsory schooling is less than nine years, three years of adequate professional experience. -/
def capacidadeProfissional (c : Capacidade) : Bool :=
  c.possuiEscolaridadeMinima && (c.grauSuperiorEmAreaDominante || c.formacaoInicialAdequada) && c.formacaoContinuaAdequada &&
    (decide (9 ≤ c.escolaridadeMinimaObrigatoriaAnos) || decide (3 ≤ c.anosExperienciaAdequada))

/-- Source: DL 69/2011 [anexo2] art. 29 n.º 1 (vigor 1900-01-01). See `revalidadaOficiosamente`; the requirements are those of
artigo 25.º. -/
def inscricaoRevalidada (f : FactosRevalidacao) : Bool := revalidadaOficiosamente f

/-- Facts for the cancellation of a registration. -/
structure FactosInscricao where
  requerCancelamento : Bool
  deixouDeReunirRequisito : Bool
  sancaoInterdicao : Bool
  cessouAtividade : Bool
  naoPagouCoimasDefinitivas : Bool

/-- Source: DL 69/2011 [anexo2] art. 30 n.º 1 (vigor 1900-01-01). The registration is cancelled: on request; if a requirement of
artigo 25.º is lost; on the sanction of interdiction; on cessation; if the coimas by definitive decision are not paid voluntarily. -/
def inscricaoCancelada (f : FactosInscricao) : Bool :=
  f.requerCancelamento || f.deixouDeReunirRequisito || f.sancaoInterdicao || f.cessouAtividade || f.naoPagouCoimasDefinitivas

/-! ## Annex II art. 44: the frames of the coimas -/

/-- A frame of coima, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The seven alíneas of annex II art. 44 n.º 1. -/
inductive ClasseCoima
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 44 n.º 1 (vigor 1900-01-01). The frames: a) 5 000 to 30 000 €; b) 2 500 to 25 000; c) 1 500 to
15 000; d) 1 000 to 10 000; e) 750 to 5 000; f) 500 to 2 500; g) 250 to 1 000. -/
def ClasseCoima.quadro : ClasseCoima → Coima
  | .a => ⟨500000, 3000000⟩
  | .b => ⟨250000, 2500000⟩
  | .c => ⟨150000, 1500000⟩
  | .d => ⟨100000, 1000000⟩
  | .e => ⟨75000, 500000⟩
  | .f => ⟨50000, 250000⟩
  | .g => ⟨25000, 100000⟩

/-- Source: DL 69/2011 [anexo2] art. 44 n.º 2 (vigor 1900-01-01). Attempt and negligence are punished, with the minimum and the maximum
of the coima halved. -/
def Coima.reduzida (c : Coima) : Coima := ⟨c.min / 2, c.max / 2⟩

/-- A provision violated: article (with `-A` if `sufixoA`), number and alínea; `none` when the whole of the level is meant. -/
structure Disp where
  artigo : Nat
  sufixoA : Bool
  numero : Option Nat
  alinea : Option Char
  deriving DecidableEq, Repr

/-- The whole of an article. -/
def dt (art : Nat) : Disp := ⟨art, false, none, none⟩
/-- A number of an article. -/
def dn (art n : Nat) : Disp := ⟨art, false, some n, none⟩
/-- An alínea of a number of an article. -/
def da (art n : Nat) (al : Char) : Disp := ⟨art, false, some n, some al⟩
/-- A number of artigo 4.º-A. -/
def d4A (n : Nat) : Disp := ⟨4, true, some n, none⟩

/-- The provisions of alínea a) of annex II art. 44 n.º 1. -/
def listaA : List Disp := [d4A 2, d4A 3, dn 5 1, dn 13 3, da 32 1 'd']
/-- The provisions of alínea b). -/
def listaB : List Disp := [dt 16, dn 17 2, dn 17 3, dn 17 4, dn 18 3, dn 18 4, dn 18 5]
/-- The provisions of alínea c). -/
def listaC : List Disp := [dn 2 6, dn 24 1, dn 30 4, da 32 1 'a']
/-- The provisions of alínea d). -/
def listaD : List Disp := [dn 14 1, dn 14 2, dn 14 3, dn 14 4, da 32 1 'b', da 32 1 'f', dt 33, dn 34 3]
/-- The provisions of alínea e). -/
def listaE : List Disp :=
  [dn 5 2, dt 8, da 21 1 'a', da 21 1 'd', da 21 1 'e', da 21 1 'f', da 21 1 'g', da 21 1 'h', da 21 1 'j',
   da 32 1 'c', da 32 1 'e', da 32 1 'g']
/-- The provisions of alínea f). -/
def listaF : List Disp :=
  [dn 13 1, dn 13 2, da 21 1 'b', da 21 1 'c', da 21 1 'i', da 21 1 'l', da 21 1 'm', dn 24 2, dt 27,
   da 35 1 'a', da 35 1 'd', da 35 1 'e', da 35 1 'f']
/-- The provisions of alínea g). -/
def listaG : List Disp := [dn 30 2, dn 30 3, da 35 1 'b', da 35 1 'c', da 35 1 'g']

/-- Source: DL 69/2011 [anexo2] art. 44 n.º 1 (vigor 1900-01-01). The class of coima of a violated provision, if the article punishes it. -/
def classeDe (d : Disp) : Option ClasseCoima :=
  if d ∈ listaA then some .a
  else if d ∈ listaB then some .b
  else if d ∈ listaC then some .c
  else if d ∈ listaD then some .d
  else if d ∈ listaE then some .e
  else if d ∈ listaF then some .f
  else if d ∈ listaG then some .g
  else none

/-- Source: DL 69/2011 [anexo2] art. 44 n.º 1 e 2 (vigor 1900-01-01). The frame applicable to a violation: that of its class, halved
for attempt or negligence. -/
def quadroAplicavel (d : Disp) (tentativaOuNegligencia : Bool) : Option Coima :=
  (classeDe d).map fun c => if tentativaOuNegligencia then c.quadro.reduzida else c.quadro

/-- No provision is in two of the seven lists. -/
theorem classes_sem_duplicados : (listaA ++ listaB ++ listaC ++ listaD ++ listaE ++ listaF ++ listaG).Nodup := by
  decide

/-- Every alínea of artigos 21.º n.º 1 (a to j, l, m), 35.º n.º 1 (a to g) and 32.º n.º 1 (a to g) has a class: the partition is
complete. -/
theorem partilha_21_35 :
    (['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'l', 'm'].all fun x => (classeDe (da 21 1 x)).isSome) = true ∧
    (['a', 'b', 'c', 'd', 'e', 'f', 'g'].all fun x => (classeDe (da 35 1 x)).isSome) = true ∧
    (['a', 'b', 'c', 'd', 'e', 'f', 'g'].all fun x => (classeDe (da 32 1 x)).isSome) = true := by
  decide

/-- Artigo 4.º n.º 2 (revoked) and artigo 20.º n.º 1 to 5 have no class in artigo 44.º n.º 1, though artigos 6.º n.º 4 and 25.º n.º 2
refer to coimas for violating them. -/
theorem art4n2_e_art20_sem_coima :
    classeDe (dn 4 2) = none ∧ (([1, 2, 3, 4, 5].map fun n => classeDe (dn 20 n)) = [none, none, none, none, none]) := by
  decide

/-- Every frame is a proper interval, and the maxima and minima strictly decrease from alínea a) to g). -/
theorem quadros_decrescentes :
    ([ClasseCoima.a, .b, .c, .d, .e, .f, .g].all fun c => decide (c.quadro.min < c.quadro.max)) = true ∧
    (List.zip [ClasseCoima.a, .b, .c, .d, .e, .f] [ClasseCoima.b, .c, .d, .e, .f, .g]).all
      (fun p => decide (p.2.quadro.min < p.1.quadro.min ∧ p.2.quadro.max < p.1.quadro.max)) = true := by
  decide

/-- Consecutive frames overlap: the class of an infraction is set by the provision violated, not by the amount. -/
theorem quadros_consecutivos_sobrepoem :
    (List.zip [ClasseCoima.a, .b, .c, .d, .e, .f] [ClasseCoima.b, .c, .d, .e, .f, .g]).all
      (fun p => decide (p.1.quadro.min ≤ p.2.quadro.max)) = true := by
  decide

/-! ## Annex II art. 40: warning -/

/-- The activity in which the infraction was committed. -/
inductive Atividade
  | mediacao | angariacao
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 40 n.º 1 (vigor 1900-01-01). The limit of the coima for which a warning is possible: 5 000 € in
mediação, 2 500 € in angariação. -/
def tetoAdvertencia : Atividade → Cents
  | .mediacao => 500000
  | .angariacao => 250000

/-- Source: DL 69/2011 [anexo2] art. 40 n.º 1 e 4 (vigor 1900-01-01). The InCI may warn the infractor if the maximum of the coima does
not exceed the limit of the activity, and the infractor was not warned for the same infraction in the previous two years
(`advertenciaAnterior` is the date of that warning). -/
def podeAdvertir (a : Atividade) (quadro : Coima) (advertenciaAnterior : Option Date) (hoje : Date) : Bool :=
  decide (quadro.max ≤ tetoAdvertencia a) &&
    (match advertenciaAnterior with | none => true | some w => antes (addMonths w 24) hoje)

/-- Facts of the notification of the warning. -/
structure NotificacaoAdvertencia where
  identificaInfracao : Bool
  indicaMedidas : Bool
  fixaPrazo : Bool
  avisaProcessoSeIncumprir : Bool

/-- Source: DL 69/2011 [anexo2] art. 40 n.º 2 (vigor 1900-01-01). The notification names the infraction, the measures needed, the
period, and warns that failing to comply leads to a contra-ordenação process. -/
def notificacaoAdvertenciaValida (n : NotificacaoAdvertencia) : Bool :=
  n.identificaInfracao && n.indicaMedidas && n.fixaPrazo && n.avisaProcessoSeIncumprir

/-- Source: DL 69/2011 [anexo2] art. 40 n.º 3 (vigor 1900-01-01). If the infractor does not prove the irregularity was cured within
the period, the contra-ordenação process is opened. -/
def deveInstaurarProcesso (fimPrazo : Date) (comprovouSanacaoEm : Option Date) : Bool :=
  match comprovouSanacaoEm with
  | none => true
  | some e => antes fimPrazo e

/-- Which classes of coima allow a warning, in each activity, with the frame of the class (wilful) and with the halved frame
(negligence or attempt), when there was no previous warning. Negligence opens the warning to class d) in mediação and to class e)
in angariação. -/
theorem advertencia_alcance :
    ((([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c =>
        podeAdvertir .mediacao c.quadro none ⟨2025, 1, 1⟩).length = 3) ∧
     (([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c =>
        podeAdvertir .mediacao c.quadro.reduzida none ⟨2025, 1, 1⟩).length = 4) ∧
     (([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c =>
        podeAdvertir .angariacao c.quadro none ⟨2025, 1, 1⟩).length = 2) ∧
     (([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c =>
        podeAdvertir .angariacao c.quadro.reduzida none ⟨2025, 1, 1⟩).length = 3)) := by
  decide +kernel

/-- Annex II art. 43 n.º 1 asks for a maximum of 15 000 € or more: three classes (a, b, c) reach it when the infraction is wilful and
consummated, only class a) when attempt or negligence halves the maximum. -/
theorem teto_15000 :
    (([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c => decide (1500000 ≤ c.quadro.max)).length = 3) ∧
    (([ClasseCoima.a, .b, .c, .d, .e, .f, .g].filter fun c => decide (1500000 ≤ c.quadro.reduzida.max)).length = 1) := by
  decide

/-- A warning is not available again within two years for the same infraction: warned on 2025-01-10, the new warning is possible
only after 2027-01-10. -/
theorem advertencia_dois_anos :
    podeAdvertir .mediacao ClasseCoima.g.quadro (some ⟨2025, 1, 10⟩) ⟨2027, 1, 10⟩ = false ∧
    podeAdvertir .mediacao ClasseCoima.g.quadro (some ⟨2025, 1, 10⟩) ⟨2027, 1, 11⟩ = true := by
  decide +kernel

end Law.Acts.DL_69_2011.P002
