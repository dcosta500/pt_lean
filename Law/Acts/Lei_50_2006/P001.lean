import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 50/2006 (contraordenações ambientais): scope, age, suspension, mitigation, accessory sanctions, procedure, costs

## Articles formalized
* 1: what is an environmental / land-use-planning contraordenação (`ambientalOffence`, `ordenamentoOffence`,
  `ambientalByProgramRegulation`).
* 13: non-imputability under 16 (`inimputavel`).
* 20-A: suspension of the coima or of the accessory sanction (`suspendCoima`, `suspendAccessory`,
  `suspensionTermOk`, `suspensionRevoked`).
* 23-A: special mitigation of the coima (`especialMitigation`, `goodConductCircumstance`, `mitigationsCounted`).
* 30: accessory sanctions (`Accessory`, `accessoryAllowed`, `accessoryMaxYears`,
  `accessoryDurationOk`, `immediateCommunicationRequired`).
* 32: interdiction of the activity (`interdictionAllowed`).
* 46: contents of the auto de notícia and 10 business days to forward it (`autoForwardedOnTime`, `autoCompliant`).
* 48: instruction period 180 days, extension up to 120 (`instructionLimit`, `instructionOnTime`).
* 52: sending the file to the Ministério Público (20 business days), revocation until sending
  (`sendOnTime`, `canRevoke`).
* 55 n.º 4: appeal in 20 days (`appealOnTime`).
* 57: costs (`custasRecipient`, `taxaJusticaNaFaseAdministrativa`, `suspensionCoversCustas`,
  `decisionOnCustasComplete`).
* 59, 60, 61: challenge of costs (10 business days; appeal to the Relação only above the alçada), execution of
  costs (20 business days), prescription of the credit (5 years).
* 66: sending data (30 business days).

## Modelling choices and readings
* Deadlines "em dias úteis" are modelled by the number of business days elapsed (a `Nat`), not by a
  calendar: the article only fixes the length.
* Art. 48: the 180 and the 120 days are calendar days elapsed since the distribution. The act says
  «dias úteis» where it means them (arts. 46, 49, 52, 59, 60 and 66).
* Art. 55 n.º 4: the 20 days are «contados nos termos do disposto no regime geral das
  contraordenações». That regime sends to the criminal procedure (DL 433/1982 art. 41 n.º 1) and
  this to the civil procedure (CPP art. 104 n.º 1): `cpcEnd`, suspended in the judicial holidays
  unless the case is urgent. The other reading extends to the appeal the rule that the regime sets
  for the challenge of the administrative decision, a period that «suspende-se aos sábados, domingos
  e feriados» (DL 433/1982 art. 60 n.º 1). The article does not say when the 20 days start: they
  start as in art. 74 n.º 1 of that regime.
* Durations and periods in years run from date to date (`addMonths`, Código Civil art. 279 c)). The
  end of a duration (arts. 20-A n.º 4, 30 n.º 4 and 32 n.º 1) is not moved from a Sunday or a
  holiday. The end of the prescription (art. 61) is: the article calls it a «crédito», which the
  creditor enforces (Código Civil arts. 279 e) and 296). The other reading: the taxa de justiça is a
  tax, and the end does not pass.
* Art. 20-A n.º 4: «a partir da data em que se esgotar o prazo da impugnação judicial» leaves that
  day out (Código Civil art. 279 b)): the suspension starts on the day after (`duranteSuspensao`).
* Facts of judgment (art. 20-A n.º 1 b "indispensável", art. 23-A n.º 1 "de forma acentuada", art. 32 n.º 2
  "flagrante e grave abuso") are `Bool` inputs.
* Art. 20-A n.º 5 a): «quando tenha sido condenado pela prática, respetivamente, de uma
  contraordenação ambiental ou do ordenamento do território» is read of the conviction that was
  suspended: the new offence has to be of the same kind (`suspensionRevoked`). The other reading
  takes it of the conviction for the new offence, and then any new offence of the two kinds counts.
  Whether the new offence was committed is for the caller to establish.
* Art. 61 does not say from when the five years run. `inicio` is the day from which they count, an
  input: the day on which the costs could first be demanded, by the general rule of Código Civil
  art. 306 n.º 1, or, in another reading, the day on which the decision became final.
* Art. 32 n.º 1 does not say from when the three years run. The start is an input; art. 30 n.º 4
  counts them from the final decision.
* Art. 60 n.º 3: interest by days, from the day after the notification, with an annual rate (DL
  73/1999 [corpo] art. 3 n.º 1, vigor 2012-02-14). The year of 365 days is an assumption of this
  module: neither act gives the number of days. The rate is one input: if it
  changes in the period, the function is used once per rate. The limit of five years of DL 73/1999
  art. 4 n.º 1 is not applied.
* Art. 30 n.º 4 caps only alíneas b) to j); a), l), m) have no cap in this article.

## Findings
* `art32_reaches_leve_but_art30_does_not`: art. 32 n.º 1 lets the interdiction be applied to those
  liable for «qualquer contra-ordenação», in any activity «a que a contra-ordenação respeita», while
  art. 30 n.º 1 b) allows it only for the graves and the muito graves; the conflict is in the
  activities that depend on a «título público ou de autorização ou homologação de autoridade
  pública», the only ones of that alínea. It depends on reading art. 32 as a sanction of its own:
  as a mere condition of art. 30 n.º 1 b), its n.º 2 would add nothing to art. 31 n.º 2 (vigor
  2009-09-05), which has the same words, and n.º 1 would add only the limit to the activity «a que a
  contra-ordenação respeita». Against that reading weighs art. 29, which provides for
  accessory sanctions «relativamente às infracções graves e muito graves [...] nos termos previstos
  nos artigos seguintes», art. 32 among them (both with vigor 1900-01-01, the original text).

## Left out
* Art. 1 n.º 3 (definition by reference to the Lei de Bases do Ambiente) and art. 70 (triaged).
* Art. 20-A n.º 3 (obligations that may condition the suspension) and n.º 6 (the revocation leads to
  the serving of the suspended sanction).
* Art. 23-A n.º 2 a) (acts that show repentance, a circumstance to be judged).
* Art. 30 n.º 3 (the offender may be condemned to return the benefit).
* Art. 52 n.ºs 2 and 4 (allegations and further evidence) and n.º 5 (the withdrawal of the
  accusation depends on the agreement of the authority).
* Art. 55 n.ºs 1 to 3 (communications of the court) and art. 57 n.º 2 (costs by the rules of the
  criminal procedure).
* Art. 60 n.º 2 (the guias are títulos executivos) and the rate of its n.º 3 (set by tax law).
-/

namespace Law.Acts.Lei_50_2006.P001

open Law.Coimas.Ambiente (Grav)
open Law.Prazos (Cal addMonths cpcEnd pt passaFim)

/-! ### Art. 1 -/

/-- Source: Lei 50/2006 [corpo] art. 1 n.º 2 (vigor 2015-10-27). An environmental contraordenação is an unlawful and
blameworthy act fulfilling a legal type that violates environmental provisions granting rights or imposing duties,
for which a coima is prescribed. -/
def ambientalOffence (unlawful blameworthy violatesEnvProvision coimaPrescribed : Bool) : Bool :=
  unlawful && blameworthy && violatesEnvProvision && coimaPrescribed

/-- Source: Lei 50/2006 [corpo] art. 1 n.º 4 (vigor 2015-10-27). Violating municipal or intermunicipal plans or
preventive measures (title V of part I) is a land-use-planning contraordenação. -/
def ordenamentoOffence (violatesPlan violatesPreventiveMeasure : Bool) : Bool :=
  violatesPlan || violatesPreventiveMeasure

/-- Source: Lei 50/2006 [corpo] art. 1 n.º 5 (vigor 2015-10-27). Without prejudice to n.º 4, violating the management
regulations of the special programmes is an environmental contraordenação, as provided by the special regimes. -/
def ambientalByProgramRegulation (violatesProgramManagementRegulation providedInSpecialRegime : Bool) : Bool :=
  violatesProgramManagementRegulation && providedInSpecialRegime

/-! ### Art. 13 -/

/-- Source: Lei 50/2006 [corpo] art. 13 (vigor 1900-01-01). Minors under 16 years are not imputable. -/
def inimputavel (ageYears : Nat) : Bool := decide (ageYears < 16)

theorem inimputavel_monotone {a b : Nat} (h : a ≤ b) : inimputavel b = true → inimputavel a = true := by
  simp [inimputavel]; omega

/-! ### Art. 20-A -/

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 1 (vigor 2015-10-27). The authority may suspend the coima (wholly or
partly) only when both cumulative conditions hold: an accessory sanction imposing preventive/restoring measures is
applied (a), and its fulfilment is indispensable to eliminate risks (b). -/
def suspendCoima (accessoryWithMeasuresApplied accessoryIndispensable : Bool) : Bool :=
  accessoryWithMeasuresApplied && accessoryIndispensable

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 2 (vigor 2015-10-27). When the coima is not
suspended under n.º 1, the execution of the accessory sanction that was applied may be suspended
(wholly or partly). -/
def suspendAccessory (accessoryApplied coimaSuspended : Bool) : Bool :=
  accessoryApplied && !coimaSuspended

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 4 (vigor 2015-10-27). The suspension lasts between
one and three years. `inicio` is the date on which the period for the judicial challenge of the
decision ran out, and `fim` the last day of the suspension. -/
def suspensionTermOk (inicio fim : Date) : Bool :=
  decide (addMonths inicio 12 ≤ fim) && decide (fim ≤ addMonths inicio 36)

/-- Eighteen months are admitted; eleven are not, nor three years and a day. -/
example :
    suspensionTermOk ⟨2026, 1, 15⟩ ⟨2027, 7, 15⟩ = true ∧
    suspensionTermOk ⟨2026, 1, 15⟩ ⟨2026, 12, 15⟩ = false ∧
    suspensionTermOk ⟨2026, 1, 15⟩ ⟨2029, 1, 15⟩ = true ∧
    suspensionTermOk ⟨2026, 1, 15⟩ ⟨2029, 1, 16⟩ = false := by decide

/-- The two kinds of contraordenação of art. 20-A n.º 5 a). -/
inductive Especie
  | ambiental
  | ordenamento
  deriving DecidableEq, Repr

/-- A contraordenação committed after the suspended decision. -/
structure NovaContraordenacao where
  especie : Especie
  praticadaEm : Date
  deriving DecidableEq, Repr

/-- `d` falls in the period of suspension, from the day after `inicio` to `fim`. -/
def duranteSuspensao (inicio fim d : Date) : Bool := decide (inicio < d) && decide (d ≤ fim)

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 5 (vigor 2015-10-27). The suspension is always
revoked if, during its period, the arguido commits a new offence of the kind of the suspended
conviction (`suspensa`), or violates the obligations imposed (`violacao`, the date). -/
def suspensionRevoked (suspensa : Especie) (inicio fim : Date) (nova : Option NovaContraordenacao)
    (violacao : Option Date) : Bool :=
  nova.any (fun n => n.especie == suspensa && duranteSuspensao inicio fim n.praticadaEm) ||
    violacao.any (duranteSuspensao inicio fim)

/-- Environmental conviction suspended for 2026 and 2027: a breach of a municipal plan does not
revoke the suspension, a new environmental offence does, and one of the day on which the period for
the challenge ran out does not. -/
example :
    let revogada := fun nova => suspensionRevoked .ambiental ⟨2026, 1, 1⟩ ⟨2028, 1, 1⟩ nova none
    revogada (some ⟨.ordenamento, ⟨2026, 6, 1⟩⟩) = false ∧
    revogada (some ⟨.ambiental, ⟨2026, 6, 1⟩⟩) = true ∧
    revogada (some ⟨.ambiental, ⟨2026, 1, 1⟩⟩) = false := by decide

theorem suspendAccessory_excludes_coima (a b applied : Bool) :
    suspendCoima a b = true → suspendAccessory applied (suspendCoima a b) = false := by
  intro h
  simp [suspendAccessory, h]

theorem suspendCoima_needs_both (a b : Bool) : suspendCoima a b = true ↔ a = true ∧ b = true := by
  simp [suspendCoima]

/-! ### Art. 23-A -/

/-- Source: Lei 50/2006 [corpo] art. 23.º-A n.º 2 b) (vigor 2015-10-27). Two years have elapsed since the offence
and the agent kept good conduct. -/
def goodConductCircumstance (yearsSinceOffence : Nat) (goodConduct : Bool) : Bool :=
  decide (2 ≤ yearsSinceOffence) && goodConduct

/-- Source: Lei 50/2006 [corpo] art. 23.º-A n.º 1 (vigor 2015-10-27). Besides the cases expressly provided, the
authority specially mitigates the coima when circumstances (before, after or contemporaneous) markedly diminish the
unlawfulness, the culpability or the need of the coima (judgment input `markedlyDiminishes`). -/
def especialMitigation (circumstanceExists markedlyDiminishes : Bool) : Bool :=
  circumstanceExists && markedlyDiminishes

/-- Source: Lei 50/2006 [corpo] art. 23.º-A n.º 3 (vigor 2015-10-27). A circumstance that gives rise at once to a
mitigation provided elsewhere in the law and to this one is counted only once: number of mitigations applied. -/
def mitigationsCounted (otherLawMitigation art23AMitigation sameCircumstance : Bool) : Nat :=
  if otherLawMitigation && art23AMitigation && sameCircumstance then 1
  else (if otherLawMitigation then 1 else 0) + (if art23AMitigation then 1 else 0)

theorem mitigationsCounted_le_two (a b c : Bool) : mitigationsCounted a b c ≤ 2 := by
  cases a <;> cases b <;> cases c <;> decide

theorem mitigationsCounted_same_once (a b : Bool) (h : a = true) (hb : b = true) :
    mitigationsCounted a b true = 1 := by
  subst h; subst hb; decide

/-! ### Art. 30 -/

/-- The accessory sanctions of art. 30 n.º 1 (letters a to j, l, m; there is no letter k). -/
inductive Accessory
  | seizureForfeiture   -- a) apreensão e perda a favor do Estado
  | professionBan       -- b) interdição de profissões ou actividades
  | lossOfBenefits      -- c) privação de benefícios ou subsídios
  | fairsBan            -- d) privação do direito de participar em conferências, feiras ou mercados
  | tendersBan          -- e) privação do direito de participar em concursos públicos
  | establishmentClosure -- f) encerramento de estabelecimento
  | licenceCessation    -- g) cessação ou suspensão de licenças
  | lossOfTaxCreditBenefits -- h) perda de benefícios fiscais, de crédito e linhas de financiamento
  | equipmentSealing    -- i) selagem de equipamentos
  | measuresImposition  -- j) imposição de medidas de prevenção e reposição
  | publicity           -- l) publicidade da condenação
  | animalSeizure       -- m) apreensão de animais
  deriving DecidableEq, Repr

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 1 (vigor 2015-10-27). Accessory sanctions may be applied only for
contraordenações graves and muito graves. -/
def accessoryAllowed (g : Grav) : Bool := g != .leve

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 4 (vigor 2015-10-27). Sanctions in alíneas b) to j) last at most three
years from the final condemnatory decision; a), l) and m) have no cap here. -/
def accessoryMaxYears : Accessory → Option Nat
  | .seizureForfeiture | .publicity | .animalSeizure => none
  | _ => some 3

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 4 (vigor 2015-10-27). A sanction whose last day is `fim`
respects its cap, counted from the date of the final decision. -/
def accessoryDurationOk (a : Accessory) (decisaoDefinitiva fim : Date) : Bool :=
  match accessoryMaxYears a with
  | none => true
  | some m => decide (fim ≤ addMonths decisaoDefinitiva (12 * m))

/-- Three years and a month are too long. -/
example :
    accessoryDurationOk .professionBan ⟨2026, 3, 2⟩ ⟨2029, 3, 2⟩ = true ∧
    accessoryDurationOk .professionBan ⟨2026, 3, 2⟩ ⟨2029, 4, 2⟩ = false := by decide

/-- Source: Lei 50/2006 [corpo] art. 30 n.os 2 e 6 (vigor 2015-10-27). Which sanctions oblige an
immediate communication: c) and h) to the entity that grants the benefit (n.º 2), m) to the
licensing entity (n.º 6). -/
def immediateCommunicationRequired : Accessory → Bool
  | .lossOfBenefits | .lossOfTaxCreditBenefits | .animalSeizure => true
  | _ => false

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 5 (vigor 2015-10-27). When execution of the measures in f), i) or j) is
obstructed, a request may be made to have electricity distributors cut the supply. -/
def mayRequestPowerCut (a : Accessory) (obstruction : Bool) : Bool :=
  obstruction && (a == .establishmentClosure || a == .equipmentSealing || a == .measuresImposition)

theorem accessory_none_for_leve : accessoryAllowed .leve = false := rfl

theorem accessory_cap_three (a : Accessory) (d fim : Date)
    (h : accessoryDurationOk a d fim = true) :
    fim ≤ addMonths d 36 ∨ accessoryMaxYears a = none := by
  cases a <;> simp_all [accessoryDurationOk, accessoryMaxYears]

/-! ### Art. 32 -/

/-- Source: Lei 50/2006 [corpo] art. 32 n.os 1 e 2 (vigor 1900-01-01). Temporary interdiction, up to
three years, of the profession or activity, only if the offence was committed in flagrant and grave
abuse of the function or with manifest and grave breach of its duties. `fim` is its last day. -/
def interdictionAllowed (inicio fim : Date) (flagrantGraveAbuseOrBreach : Bool) : Bool :=
  decide (fim ≤ addMonths inicio 36) && flagrantGraveAbuseOrBreach

/-- Art. 32 n.º 1 read alone: the gravity of the offence does not matter. -/
def art32Reaches (_g : Grav) (inicio fim : Date) (abuse : Bool) : Bool :=
  interdictionAllowed inicio fim abuse

/-- **Finding.** An interdiction of a year for a contraordenação leve: art. 32, read alone, admits
it, and art. 30 n.º 1 does not. -/
theorem art32_reaches_leve_but_art30_does_not :
    art32Reaches .leve ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ true = true ∧ accessoryAllowed .leve = false := by
  decide

/-! ### Art. 46 -/

/-- Source: Lei 50/2006 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Entities without competence to conduct the
proceedings must forward the auto or participação within 10 business days to the competent authority. -/
def autoForwardedOnTime (businessDaysElapsed : Nat) : Bool := decide (businessDaysElapsed ≤ 10)

/-- Elements of the auto de notícia (art. 46 n.º 1 a to f). -/
structure AutoContents where
  facts : Bool            -- a) factos que constituem a infracção
  timePlace : Bool        -- b) dia, hora, local e circunstâncias
  offenderId : Bool       -- c) or d) identification of the offender (individual or company, depending on `corporate`)
  witnesses : Bool        -- e) identificação e residência das testemunhas
  signedBy : Bool         -- f) nome, categoria e assinatura do autuante
  deriving DecidableEq, Repr

/-- Source: Lei 50/2006 [corpo] art. 46 n.º 1 (vigor 1900-01-01). The auto "deve, sempre que possível, mencionar"
each element: compliant when every element is present or its mention was impossible (`impossible` flags). -/
def autoCompliant (c impossible : AutoContents) : Bool :=
  (c.facts || impossible.facts) && (c.timePlace || impossible.timePlace) &&
  (c.offenderId || impossible.offenderId) && (c.witnesses || impossible.witnesses) &&
  (c.signedBy || impossible.signedBy)

/-! ### Art. 48 -/

/-- Source: Lei 50/2006 [corpo] art. 48 n.os 2 e 3 (vigor 1900-01-01). Instruction period: 180 days from
distribution to the instructor; if it cannot be concluded, the authority, on the instructor's reasoned proposal, may
extend it by up to 120 days (`ext`, `none` when not extended). -/
def instructionLimit (ext : Option Nat) (reasonedProposal : Bool) : Option Nat :=
  match ext with
  | none => some 180
  | some e => if reasonedProposal && e ≤ 120 then some (180 + e) else none

/-- Source: Lei 50/2006 [corpo] art. 48 n.os 2 e 3 (vigor 1900-01-01). Instruction is on time if the
calendar days elapsed since distribution do not exceed the (possibly extended) limit; an invalid
extension counts as none granted. -/
def instructionOnTime (daysElapsed : Nat) (ext : Option Nat) (reasonedProposal : Bool) : Bool :=
  match instructionLimit ext reasonedProposal with
  | some l => decide (daysElapsed ≤ l)
  | none => decide (daysElapsed ≤ 180)

/-- Source: Lei 50/2006 [corpo] art. 48 n.º 1 (vigor 1900-01-01). The person who drew up the auto or made the
participação cannot perform instructing functions in the same proceedings. -/
def instructorAllowed (isAutuanteOrParticipante : Bool) : Bool := !isAutuanteOrParticipante

theorem instruction_at_most_300 (e : Option Nat) (p : Bool) (l : Nat)
    (h : instructionLimit e p = some l) : l ≤ 300 := by
  unfold instructionLimit at h
  cases e with
  | none => simp at h; omega
  | some x => simp only at h; split at h <;> simp_all <;> omega

theorem instruction_no_ext_without_proposal (e : Nat) : instructionLimit (some e) false = none := by
  simp [instructionLimit]

/-! ### Art. 52 -/

/-- Source: Lei 50/2006 [corpo] art. 52 n.º 1 (vigor 1900-01-01). On receiving the judicial challenge, the authority
sends the file to the Ministério Público within 20 business days; the sending counts as accusation. -/
def sendOnTime (businessDaysElapsed : Nat) : Bool := decide (businessDaysElapsed ≤ 20)

/-- Source: Lei 50/2006 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Until the file is sent, the authority may revoke
(wholly or partly) the decision applying the coima or accessory sanction. -/
def canRevoke (alreadySent : Bool) : Bool := !alreadySent

/-! ### Art. 55 -/

/-- Source: Lei 50/2006 [corpo] art. 55 n.º 4 (vigor 2015-10-27); DL 433/1982 [corpo] art. 41 n.º 1
(vigor 1995-10-01); DL 78/1987 [corpo] art. 104 n.º 1 (vigor 2007-09-15); Lei 41/2013 [anexo] art.
138 n.ºs 1 and 2 (vigor 1900-01-01). Appeal within 20 days against the order or judgment that ends
the judicial proceedings.

`inicio` is the date of the decision, or of its notification if it was given without the arguido
being present (DL 433/1982 art. 74 n.º 1). `urgente`: the period also runs in the judicial
holidays. -/
def appealOnTime (C : Cal) (urgente : Bool) (inicio interposicao : Date) : Bool :=
  decide (interposicao.toDays ≤ cpcEnd C urgente inicio.toDays 20)

/-- A judgment notified on 2026-07-10: the period stops from 16 July to 31 August and ends on 15
September. -/
example :
    appealOnTime pt false ⟨2026, 7, 10⟩ ⟨2026, 9, 15⟩ = true ∧
    appealOnTime pt false ⟨2026, 7, 10⟩ ⟨2026, 9, 16⟩ = false := by decide +kernel

/-! ### Art. 57 -/

/-- Who receives the costs. -/
inductive Recipient | applyingAuthority | other deriving DecidableEq, Repr

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 1 (vigor 2015-10-27). The costs of the proceedings revert to the
administrative authority that applied the sanction. -/
def custasRecipient : Recipient := .applyingAuthority

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 4 (vigor 2015-10-27). Whether taxa de justiça or
procuradoria is due in the proceedings before the administrative authorities: it is not. The article
does not speak of the proceedings in court. -/
def taxaJusticaNaFaseAdministrativa : Bool := false

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 5 (vigor 2015-10-27). The suspension of the sanction of art. 20.º-A does
not cover costs. -/
def suspensionCoversCustas (_suspended : Bool) : Bool := false

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 3 (vigor 2015-10-27). Decisions of the authorities must fix the amount of
costs and determine who bears them, including on warning or termination with voluntary payment of the coima. -/
def decisionOnCustasComplete (amountFixed payerDetermined : Bool) : Bool := amountFixed && payerDetermined

/-! ### Arts. 59 to 61 -/

/-- Source: Lei 50/2006 [corpo] art. 59 n.º 1 (vigor 1900-01-01). Judicial challenge of the costs decision is filed
within 10 business days of knowledge of the decision. -/
def custasChallengeOnTime (businessDaysSinceKnowledge : Nat) : Bool := decide (businessDaysSinceKnowledge ≤ 10)

/-- Source: Lei 50/2006 [corpo] art. 59 n.º 2 (vigor 1900-01-01). Appeal from the first-instance court to the Relação
only when the amount exceeds that court's alçada (a parameter, not set by this law). -/
def custasAppealToRelacao (amount alcada : Cents) : Bool := decide (alcada < amount)

/-- Source: Lei 50/2006 [corpo] art. 60 n.º 1 (vigor 1900-01-01). After the payment period for costs has passed
without payment, the authority sends the file to the Ministério Público within the following 20 business days to
start the enforcement action. -/
def custasFileSentOnTime (paymentPeriodExpired : Bool) (businessDaysAfter : Nat) : Bool :=
  paymentPeriodExpired && decide (businessDaysAfter ≤ 20)

/-- Source: Lei 50/2006 [corpo] art. 60 n.º 3 (vigor 1900-01-01). Default interest on the costs
owed, «à taxa máxima estabelecida na lei fiscal a contar da data da notificação», in cents rounded
down.

`taxaAnual` is that rate, in milli-percent a year. -/
def custasInterest (owed : Cents) (taxaAnual : Rate) (notificacao calculo : Date) : Cents :=
  Law.scaled owed taxaAnual * (calculo.toDays - notificacao.toDays : Nat) / (100000 * 365)

/-- 1 000 € at 5 % a year: nothing on the day of the notification, 13 cents the day after, 50 €
after a year of 365 days and 150 € after three. -/
example :
    custasInterest 100000 5000 ⟨2025, 3, 3⟩ ⟨2025, 3, 3⟩ = 0 ∧
    custasInterest 100000 5000 ⟨2025, 3, 3⟩ ⟨2025, 3, 4⟩ = 13 ∧
    custasInterest 100000 5000 ⟨2025, 3, 3⟩ ⟨2026, 3, 3⟩ = 5000 ∧
    custasInterest 100000 5000 ⟨2025, 3, 3⟩ ⟨2028, 3, 2⟩ = 15000 := by decide

/-- Source: Lei 50/2006 [corpo] art. 61 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c) (vigor
1900-01-01). The credit for costs prescribes five years after `inicio` (see the header): it is
prescribed from the day after the last one, passed from a Sunday or holiday. -/
def custasCreditPrescribed (inicio hoje : Date) : Bool :=
  decide (passaFim (addMonths inicio 60) < hoje)

example :
    custasCreditPrescribed ⟨2026, 3, 3⟩ ⟨2031, 3, 3⟩ = false ∧
    custasCreditPrescribed ⟨2026, 3, 3⟩ ⟨2031, 3, 4⟩ = true := by decide +kernel

/-- The five years end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example :
    custasCreditPrescribed ⟨2021, 3, 8⟩ ⟨2026, 3, 9⟩ = false ∧
    custasCreditPrescribed ⟨2021, 3, 8⟩ ⟨2026, 3, 10⟩ = true := by decide +kernel

/-! ### Art. 66 -/

/-- Source: Lei 50/2006 [corpo] art. 66 (vigor 1900-01-01). Authorities must send the information to the
Inspeção-Geral (data of art. 63 n.º 3) on the proceedings they decided within 30 business days. -/
def dataSentOnTime (businessDaysElapsed : Nat) : Bool := decide (businessDaysElapsed ≤ 30)

end Law.Acts.Lei_50_2006.P001
