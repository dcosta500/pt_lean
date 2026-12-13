import Law.Common
import Law.Coimas.Ambiente

/-!
# Lei 50/2006 (contraordenações ambientais): scope, age, suspension, mitigation, accessory sanctions, procedure, costs

## Articles formalized
* 1: what is an environmental / land-use-planning contraordenação (`ambientalOffence`, `ordenamentoOffence`,
  `ambientalByProgramRegulation`).
* 13: non-imputability under 16 (`inimputavel`).
* 20-A: suspension of the coima or of the accessory sanction (`suspendCoima`, `suspendAccessory`,
  `suspensionTermOk`, `suspensionRevoked`).
* 23-A: special mitigation of the coima (`especialMitigation`, `goodConductCircumstance`, `mitigationsCounted`).
* 30: accessory sanctions (`Accessory`, `accessoryAllowed`, `accessoryMaxYears`, `accessoryDurationOk`,
  `benefitCommunicationRequired`).
* 32: interdiction of the activity (`interdictionAllowed`).
* 46: contents of the auto de notícia and 10 business days to forward it (`autoForwardedOnTime`, `autoCompliant`).
* 48: instruction period 180 days, extension up to 120 (`instructionLimit`, `instructionOnTime`).
* 52: sending the file to the Ministério Público (20 business days), revocation until sending, withdrawal of the
  accusation (`sendOnTime`, `canRevoke`, `withdrawalValid`).
* 55 n.º 4: appeal in 20 days (`appealOnTime`).
* 57: costs (`custasRecipient`, `taxaJusticiaDue`, `suspensionCoversCustas`, `decisionOnCustasComplete`).
* 59, 60, 61: challenge of costs (10 business days; appeal to the Relação only above the alçada), execution of
  costs (20 business days), prescription of the credit (5 years).
* 66: sending data (30 business days).

## Modelling choices and readings
* Deadlines "em dias úteis" are modelled by the number of business days elapsed (a `Nat`), not by a calendar:
  the article only fixes the length. Deadlines in plain days (art. 48, 55 n.º 4) likewise take elapsed days;
  the starting event and any rule moving the end are outside these articles (RGCO / CPP).
* Facts of judgment (art. 20-A n.º 1 b "indispensável", art. 23-A n.º 1 "de forma acentuada", art. 32 n.º 2
  "flagrante e grave abuso") are `Bool` inputs.
* Art. 20-A n.º 5 a): "uma nova contraordenação ... quando tenha sido condenado pela prática, respetivamente,
  de uma contraordenação ambiental ou do ordenamento do território" is read as: the new offence is of a kind
  for which the arguido is convicted (the same kind in the new conviction); `suspensionRevoked` takes the two
  kinds of new conviction as inputs.
* Art. 61: "prescreve no prazo de cinco anos" is read as: prescribed once five full years have elapsed.
* Art. 30 n.º 4 caps only alíneas b) to j); a), l), m) have no cap in this article.

## Findings
* `art32_reaches_leve_but_art30_does_not`: art. 32 n.º 1 lets the interdiction of the profession be applied to
  "qualquer contra-ordenação", while art. 30 n.º 1 b) allows the same interdiction only for contraordenações
  graves and muito graves. Depends on reading art. 32 as an independent source of the sanction rather than
  as a conditioned specialization of art. 30 n.º 1 b); if art. 32 is read as only adding the n.º 2 conditions,
  there is no conflict (and then art. 32 n.º 1 "qualquer" is superfluous). The art. 32 text in the DB carries
  vigor 1900-01-01 (original text).

## Left out
Art. 1 n.º 3 (definition by reference to the Lei de Bases do Ambiente), art. 70 (triaged) and the purely
communicative n.os 1 to 3 of art. 55, n.º 2 of art. 57 (reference to criminal-procedure costs), art. 60 n.º 2
(guias are títulos executivos), and the interest rate of art. 60 n.º 3 (set by tax law) are only partly or
not encoded; see the individual definitions.
-/

namespace Law.Acts.Lei_50_2006.P001

open Law.Coimas.Ambiente (Grav)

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

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 2 (vigor 2015-10-27). When the coima is not suspended under n.º 1,
the execution of the accessory sanction may be suspended (wholly or partly). -/
def suspendAccessory (coimaSuspended : Bool) : Bool := !coimaSuspended

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 4 (vigor 2015-10-27). The suspension lasts between one and three
years. -/
def suspensionTermOk (years : Nat) : Bool := decide (1 ≤ years ∧ years ≤ 3)

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 4 (vigor 2015-10-27). The term starts on the date the period for
judicial challenge of the condemnatory decision runs out (`challengeEnd`, a day number). -/
def suspensionStart (challengeEnd : Nat) : Nat := challengeEnd

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 5 (vigor 2015-10-27). The suspension is always revoked if, during the
period, the arguido commits a new offence of the kind he is convicted of (a: environmental when convicted of an
environmental one, land-use when convicted of a land-use one), or violates the imposed obligations (b). -/
def suspensionRevoked (newAmbientalConvicted newOrdenamentoConvicted violatedObligations : Bool) : Bool :=
  newAmbientalConvicted || newOrdenamentoConvicted || violatedObligations

/-- Source: Lei 50/2006 [corpo] art. 20.º-A n.º 6 (vigor 2015-10-27). Revocation determines the serving of the
sanction whose execution was suspended. -/
def mustServeSuspended (revoked : Bool) : Bool := revoked

theorem suspendAccessory_excludes_coima (a b : Bool) :
    suspendCoima a b = true → suspendAccessory (suspendCoima a b) = false := by
  intro h; simp [suspendAccessory, h]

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

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 4 (vigor 2015-10-27). A duration (in years, counted from the final
decision) respects the cap of the sanction. -/
def accessoryDurationOk (a : Accessory) (years : Nat) : Bool :=
  match accessoryMaxYears a with
  | none => true
  | some m => decide (years ≤ m)

/-- Source: Lei 50/2006 [corpo] art. 30 n.os 2 e 6 (vigor 2015-10-27). Which sanctions oblige an immediate
communication: c) and h) to the entity granting the benefit (n.º 2), m) to the licensing entity (n.º 6). -/
def benefitCommunicationRequired : Accessory → Bool
  | .lossOfBenefits | .lossOfTaxCreditBenefits | .animalSeizure => true
  | _ => false

/-- Source: Lei 50/2006 [corpo] art. 30 n.º 5 (vigor 2015-10-27). When execution of the measures in f), i) or j) is
obstructed, a request may be made to have electricity distributors cut the supply. -/
def mayRequestPowerCut (a : Accessory) (obstruction : Bool) : Bool :=
  obstruction && (a == .establishmentClosure || a == .equipmentSealing || a == .measuresImposition)

theorem accessory_none_for_leve : accessoryAllowed .leve = false := rfl

theorem accessory_cap_three (a : Accessory) (y : Nat) (h : accessoryDurationOk a y = true) :
    y ≤ 3 ∨ accessoryMaxYears a = none := by
  cases a <;> simp_all [accessoryDurationOk, accessoryMaxYears]

/-! ### Art. 32 -/

/-- Source: Lei 50/2006 [corpo] art. 32 n.os 1 e 2 (vigor 1900-01-01). Temporary interdiction (up to three years) of
the profession or activity may be applied to those liable for "qualquer" contraordenação, only if the offence was
committed in flagrant and grave abuse of the function or with manifest and grave breach of its duties. -/
def interdictionAllowed (years : Nat) (flagrantGraveAbuseOrBreach : Bool) : Bool :=
  decide (years ≤ 3) && flagrantGraveAbuseOrBreach

/-- Art. 32 n.º 1 read alone: the gravity of the offence does not matter. -/
def art32Reaches (_g : Grav) (years : Nat) (abuse : Bool) : Bool := interdictionAllowed years abuse

/-- Art. 30 n.º 1 b) read alone: the same interdiction requires a grave or very grave offence. -/
def art30Reaches (g : Grav) : Bool := accessoryAllowed g

theorem art32_reaches_leve_but_art30_does_not :
    art32Reaches .leve 1 true = true ∧ art30Reaches .leve = false := by decide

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

/-- Source: Lei 50/2006 [corpo] art. 48 n.os 2 e 3 (vigor 1900-01-01). Instruction is on time if the days elapsed
since distribution do not exceed the (possibly extended) limit; an invalid extension counts as none granted. -/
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

/-- Source: Lei 50/2006 [corpo] art. 52 n.º 5 (vigor 1900-01-01). The Ministério Público's withdrawal of the
accusation depends on the authority's agreement. -/
def withdrawalValid (authorityAgrees : Bool) : Bool := authorityAgrees

/-! ### Art. 55 -/

/-- Source: Lei 50/2006 [corpo] art. 55 n.º 4 (vigor 2015-10-27). Appeal against orders and judgments ending the
judicial proceedings must be lodged within 20 days (counted as the general regime of contraordenações provides). -/
def appealOnTime (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)

/-! ### Art. 57 -/

/-- Who receives the costs. -/
inductive Recipient | applyingAuthority | other deriving DecidableEq, Repr

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 1 (vigor 2015-10-27). The costs of the proceedings revert to the
administrative authority that applied the sanction. -/
def custasRecipient : Recipient := .applyingAuthority

/-- Source: Lei 50/2006 [corpo] art. 57 n.º 4 (vigor 2015-10-27). Proceedings before the administrative authorities
give rise to neither taxa de justiça nor procuradoria. -/
def taxaJusticiaDue (_beforeAdministrativeAuthority : Bool) : Bool := false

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

/-- Source: Lei 50/2006 [corpo] art. 60 n.º 2 (vigor 1900-01-01). The guias de custas issued by the authority are
executory titles. -/
def isExecutoryTitle (guiaIssuedByAuthority : Bool) : Bool := guiaIssuedByAuthority

/-- Source: Lei 50/2006 [corpo] art. 60 n.º 3 (vigor 1900-01-01). Default interest at the maximum rate set by tax law
accrues on the costs owed from the notification by the authority; `taxMaxRate` is that rate (parameter, milli-percent). -/
def custasInterest (owed : Cents) (taxMaxRate : Rate) (notified : Bool) : Int :=
  if notified then Law.scaled owed taxMaxRate else 0

/-- Source: Lei 50/2006 [corpo] art. 61 (vigor 1900-01-01). The credit for costs prescribes in five years. -/
def custasCreditPrescribed (yearsElapsed : Nat) : Bool := decide (5 ≤ yearsElapsed)

/-! ### Art. 66 -/

/-- Source: Lei 50/2006 [corpo] art. 66 (vigor 1900-01-01). Authorities must send the information to the
Inspeção-Geral (data of art. 63 n.º 3) on the proceedings they decided within 30 business days. -/
def dataSentOnTime (businessDaysElapsed : Nat) : Bool := decide (businessDaysElapsed ≤ 30)

end Law.Acts.Lei_50_2006.P001
