import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# Regime da Gestão de Ativos (`DL 27/2023 [anexo]`), batch 002

## Formalized
* **150, 151, 152** marketing of UCITS across the border and how it ends. **154, 155, 157, 161, 162, 163**
  marketing of AIFs: who may market what to whom, the CMVM's deadlines, changes, withdrawal.
* **175** internal whistleblowing. **182** exceeding the UCITS limits. **194, 202** feeder UCITS.
* **209, 212, 213, 214** bonds, meetings and capital of (closed) AIFs. **221, 223, 224** real-estate AIFs.
  **227** venture capital. **235, 236** mergers: definitions, cash cap, procedure.

## Modelling choices and readings
* Days are `Date.toDays` numbers (`Nat`); periods in months and years use dates and Código Civil 279.º c)
  (`addMonths`). `Cal` is the holiday calendar; "dias úteis" are counted with `addC C.biz`, first day excluded.
* The act uses both "dias" and "dias úteis". Deadlines of the CMVM in plain "dias" take a `Regime`: Código Civil
  279.º (continuous days) or CPA 87.º (suspended on weekends and holidays). The text does not say which applies.
  `cc_never_after_cpa`: the first never ends later.
* "Um mês de antecedência" is counted back from the change (`mesesAntes`): the last day is the
  corresponding one, or the end of that month.
* Facts left to judgment ("adequado", "habitual", "deixar de cumprir", "risco de não cumprir") are `Bool` inputs.
* A field described as "se aplicável" is satisfied when it does not apply.
* "Maioria dos votos emitidos": abstentions are not counted (CSC 386.º n.º 1, through 212.º n.º 1).
  212.º n.º 3 gives no figure, only "maioria superior" in the fund rules: it is read as the plain
  majority of 213.º n.º 2 and 214.º n.º 3, not the two thirds of CSC 386.º n.º 3 with 383.º n.º 2
  (company contract).
* `euLiteral` / `euBroad`: 9.º p) defines a Union fund as one authorised "noutro Estado-Membro",
  which leaves out Portuguese funds (and 9.º q) would then call them "OIA de país terceiro"); 48.º
  n.º 2 a) and b) use "OIA da União Europeia" for a group that includes funds constituted in
  Portugal. On the literal definition 163.º does not reach a Portuguese AIF marketed abroad under
  162.º (`withdrawal_scope_readings`). Not reported as a finding, since the broader use inside the
  act is a way out.
* 163.º n.º 6: whether the ban on similar strategies is confined to the State left is kept as two readings
  (`cooling_off_readings`).
* 236.º n.º 4 says "autorizados", but private AIFs are set up by mere communication (22.º n.º 3 b)). The input is
  "authorised or otherwise lawfully constituted under the Portuguese regime", since 236.º n.º 1 a) presupposes mergers
  of private AIFs.

## Findings
* `cash_caps_conflict_iff`: 235.º a) i)-ii) caps the cash at 10 % of the net asset value of
  "dessas unidades de participação"; 244.º n.º 1 c) at 10 % of "as suas unidades de participação
  no OICVM incorporado". Reading: "dessas" is the nearest antecedent, the units of the absorbing
  fund received (if it meant the units given up, there would be no conflict). Then, in a merger
  that keeps the value, cash above 1/11 and up to 1/10 of the old value meets 244.º and breaches
  235.º; staying under 235.º always satisfies 244.º too, so in mergers of types i) and ii) that
  band of 244.º n.º 1 c) cannot be used. Type iii) has no cash limit in 235.º a): there it can.
* `private_professional_overlap`: a private contractual AIF aimed only at professionals meets both
  236.º n.º 1 a) (prior communication) and b) (communication up to 15 days afterwards). Neither
  limb has a "sem prejuízo" or "salvo", and c) is the residual of both. Reading: the limbs apply
  independently, as nothing ranks them; a ranking between a) and b) would remove the overlap.
* `mixed_feeder_no_route`: a Union feeder AIF whose master fails exactly one of the two tests
  (Union fund / Union manager) is refused by 154.º n.º 3 c); 157.º n.º 1 asks that both fail ("não
  ... nem"), and so does 160.º n.º 1 ("não seja da União Europeia nem gerido por ..."). Reading:
  in 157.º "constituído" means "da União Europeia", as in 160.º; if it means constituted by a
  Union manager, only a master outside the Union managed by a Union manager is left without a
  route. Another reading removes the finding: 157.º and 160.º as the complement of 154.º n.º 3 c),
  so that the non-harmonised regime covers everything the passport refuses. Read so, the mixed
  case has a route.
* `remission_213_idle`: 213.º n.º 5 sends the payment of contributions to 212.º n.ºs 5 and 6,
  which are about the consent of a category of units and say nothing on contributions. Reading:
  the remission is taken as written. It may be a slip for 211.º (the article on payment of
  entradas and mora, but with four n.ºs, none a 5 or 6), or mean category rights touched by the
  increase. The remission of 213.º n.º 3 ("n.º 1 do artigo anterior") fits 212.º n.º 1
  (company-law rules on meetings), so nothing shows a shifted numbering.

## Not findings
* 157.º n.º 1 lets national managers market a Union feeder whose master is wholly outside the
  Union, but the communication of n.º 4 covers only third-country AIFs (`procedure157`); 160.º n.º
  1 gives such a feeder a separate route, with the CMVM's authorisation.
* 161.º n.º 10 does not name third-country managers authorised in Portugal
  (`mustProvideFreeDocs161`): they may market only to professional investors (48.º n.º 1 b)),
  and 161.º is for the others.
* `domestic_iii_unclassified`, `same_ucits_iii_unclassified`: a merger of type iii) between
  Portuguese UCITS is neither "fusão nacional" (235.º b)) nor "fusão transfronteiriça", so 236.º
  n.º 2 and 240.º n.º 1 do not name it. But 236.º n.º 1 c) subjects every UCITS merger to the
  CMVM's authorisation ("nos restantes casos", `ucits_needs_authorisation`), so the competence is
  not missing.

## Left out
The content of the annexes cited (only completeness is used), 130.º-160.º n.ºs not in the batch, and the Union acts
referred to for the form of the notification letter and certificate.
-/

namespace Law.Acts.DL_27_2023.P002

open Law Law.Prazos
open Law.Civil.GeralObrigacoes (addYears)

/-! ## Shared vocabulary -/

/-- How a period in plain "dias" is counted: Código Civil 279.º or CPA 87.º. -/
inductive Regime | cc | cpa
  deriving DecidableEq, Repr

/-- Last day of a period of `n` "dias" triggered on day `s`. -/
def endDays (r : Regime) (C : Cal) (s n : Nat) : Nat :=
  match r with
  | .cc => ccEnd C s n
  | .cpa => cpaEnd C false s n

/-- Last day of a period of `n` "dias úteis" triggered on day `s` (`s` excluded). -/
def endBusiness (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-- Business days from day `a` to day `b`, both included. -/
def businessDaysWithin (C : Cal) (a b : Nat) : Nat :=
  ((List.range (b + 1 - a)).filter (fun i => C.biz (a + i))).length

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. "Com, pelo menos, um
mês de antecedência": the month is counted back from the change. -/
def oneMonthAhead (communicated change : Date) : Bool :=
  decide (communicated ≤ mesesAntes change 1)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : oneMonthAhead ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Language of a document. `other approved`: another language, approved or not by the authority the article names. -/
inductive Lang | portuguese | english | other (approved : Bool)
  deriving DecidableEq, Repr

/-- "Em português, inglês ou noutro idioma aprovado pela CMVM". -/
def langOkPT : Lang → Bool
  | .portuguese => true
  | .english => true
  | .other approved => approved

inductive Recipient | cmvm | esma | hostAuthority | fundHomeAuthority | manager
  deriving DecidableEq, Repr

/-- A change to the elements notified, foreseen (with the day it is to take effect) or unforeseen. -/
inductive Change | planned (effective : Date) | unforeseen
  deriving DecidableEq, Repr

/-- Written communication of a substantial change: one month ahead if foreseen, at once if not. -/
def changeNoticeOk (communicated : Date) (written atOnce : Bool) : Change → Bool
  | .planned eff => written && oneMonthAhead communicated eff
  | .unforeseen => written && atOnce

/-- Public offer to buy back or redeem the units held by the investors of the State being left. `opened` and `closed`
are its first and last day. -/
structure BuybackOffer where
  opened : Nat
  closed : Nat
  freeOfCharges : Bool
  sentIndividuallyToAllKnownInvestors : Bool

/-- Offer open for at least 30 business days, without charges or deductions, sent individually (directly or through a
financial intermediary) to every investor whose identity is known. -/
def BuybackOffer.ok (C : Cal) (o : BuybackOffer) : Bool :=
  decide (30 ≤ businessDaysWithin C o.opened o.closed) && o.freeOfCharges && o.sentIndividuallyToAllKnownInvestors

/-- What the manager does to stop marketing. -/
structure Withdrawal where
  offer : Option BuybackOffer
  /-- intention disclosed through a medium open to the public, usual for such funds, suited to the typical investor,
  electronic means included -/
  intentionDisclosed : Bool
  /-- contracts with intermediaries or representatives changed or revoked, with effect from the withdrawal of the
  notification, so as to prevent new offers or placements -/
  contractsEnded : Bool

/-- The three conditions together. `offerNeeded = false` only under the exception of 163.º n.º 1 a). -/
def Withdrawal.ok (C : Cal) (offerNeeded : Bool) (w : Withdrawal) : Bool :=
  (!offerNeeded || (match w.offer with | some o => o.ok C | none => false)) && w.intentionDisclosed && w.contractsEnded

/-- From the withdrawal date on, new offers and placements of the withdrawn units stop. -/
def newOffersBarred (withdrawn day : Nat) : Bool := decide (withdrawn ≤ day)

/-! ## Art. 150 — end of the marketing in Portugal of Union UCITS -/

/-- Source: DL 27/2023 [anexo] art. 150 n.º 1 (vigor 1900-01-01). Conditions to stop marketing a Union UCITS, or a
category of its units, in Portugal. The offer has no exception here. -/
def mayCease150 (C : Cal) (w : Withdrawal) : Bool := w.ok C true

/-- Source: DL 27/2023 [anexo] art. 150 n.º 2 (vigor 1900-01-01). The offer and the disclosure are in Portuguese, English
or another language approved by the CMVM, and describe clearly what happens to investors who do not accept the offer. -/
def infoOk150 (l : Lang) (describesConsequencesOfNotAccepting : Bool) : Bool :=
  langOkPT l && describesConsequencesOfNotAccepting

/-- Source: DL 27/2023 [anexo] art. 150 n.º 3 (vigor 1900-01-01). From the date of withdrawal of the notification, no new
offer or placement, direct or indirect, of the withdrawn units in Portugal. -/
def newOffersBarred150 (withdrawn day : Nat) : Bool := newOffersBarred withdrawn day

/-- Source: DL 27/2023 [anexo] art. 150 n.ºs 4 and 6 (vigor 1900-01-01). What the authority of the UCITS's home State
passes on to the CMVM: the manager's notification with the information of n.º 1, and changes to the documents of
149.º n.º 1 b) (instruments of incorporation, annual and half-yearly reports). -/
def homeAuthorityMustForward150 (isWithdrawalNotification isChangeTo149n1b : Bool) : Bool :=
  isWithdrawalNotification || isChangeTo149n1b

/-- Source: DL 27/2023 [anexo] art. 150 n.º 5 (vigor 1900-01-01). After the withdrawal the manager still gives the
investors who stay, and the home authority, the information and documents required for marketing in Portugal, by
electronic or other distance means, in an accepted language. With no investor left, only the authority is served. -/
def continuingInfoOk150 (investorsRemain givenToInvestors givenToHomeAuthority distanceMeans : Bool) (l : Lang) : Bool :=
  (!investorsRemain || givenToInvestors) && givenToHomeAuthority && distanceMeans && langOkPT l

/-- Source: DL 27/2023 [anexo] art. 150 n.ºs 7 and 8 (vigor 1900-01-01). The CMVM keeps its functions under 257.º and
258.º, but from the date of the transmission of n.º 6 it cannot ask the manager to show compliance with the national
marketing requirements. `transmission` is that date, if it has happened. -/
def cmvmMayDemandMarketingProof150 (transmission : Option Nat) (day : Nat) : Bool :=
  match transmission with
  | none => true
  | some t => decide (day < t)

/-! ## Art. 151 — marketing of Portuguese UCITS in another Member State -/

/-- Contents of the notification of 151.º n.º 1. -/
structure Notification151 where
  marketingConditions : Bool
  categoriesInfoIfApplicable : Bool
  marketingByManagerIfApplicable : Bool
  feeInvoicingInfo : Bool
  marketingMeansInfo : Bool
  currentConstitutiveDocs : Bool
  lastAnnualAndLaterHalfYearlyReports : Bool
  electronicAccessInfo : Bool

/-- Source: DL 27/2023 [anexo] art. 151 n.º 1 (vigor 1900-01-01). The file sent to the CMVM before marketing is complete:
letter (a), documents annexed to it (b), information on electronic access (c). -/
def complete151 (n : Notification151) : Bool :=
  n.marketingConditions && n.categoriesInfoIfApplicable && n.marketingByManagerIfApplicable && n.feeInvoicingInfo &&
  n.marketingMeansInfo && n.currentConstitutiveDocs && n.lastAnnualAndLaterHalfYearlyReports && n.electronicAccessInfo

/-- Source: DL 27/2023 [anexo] art. 151 n.º 2 (vigor 1900-01-01). Last day for the CMVM to pass the file on, with the
certificate, to the host authority: 10 days from receipt of the items of n.º 1 a) and b), once it has checked that the
file is complete. `none`: an incomplete file is not passed on. -/
def forwardBy151 (r : Regime) (C : Cal) (n : Notification151) (receivedAB : Nat) : Option Nat :=
  if complete151 n then some (endDays r C receivedAB 10) else none

/-- Source: DL 27/2023 [anexo] art. 151 n.º 3 (vigor 1900-01-01). Letter and certificate in a language customary in
international finance. -/
def languageOk151 (letterInFinanceLanguage certificateInFinanceLanguage : Bool) : Bool :=
  letterInFinanceLanguage && certificateInFinanceLanguage

/-- Source: DL 27/2023 [anexo] art. 151 n.º 4 (vigor 1900-01-01). Marketing may start on the day the CMVM notifies the
manager that it has passed the file on; not before, and not merely because the 10 days are over. -/
def mayMarket151 (notifiedOfForwarding : Option Nat) (day : Nat) : Bool :=
  match notifiedOfForwarding with
  | none => false
  | some t => decide (t ≤ day)

/-- What a change touches: the letter (n.º 1 a)) or the annexed documents (n.º 1 b)). -/
inductive Changed151 | letter | documents
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 151 n.º 5 (vigor 1900-01-01). Whether a change was duly communicated. Letter: to the
CMVM and the host authority, in writing, one month ahead. Documents: to the host authority, saying how to reach them
electronically; no period is set. -/
def changeOk151 (w : Changed151) (to : List Recipient) (written electronicAccessIndicated : Bool)
    (communicated change : Date) : Bool :=
  match w with
  | .letter => to.contains .cmvm && to.contains .hostAuthority && written && oneMonthAhead communicated change
  | .documents => to.contains .hostAuthority && electronicAccessIndicated

/-- Source: DL 27/2023 [anexo] art. 151 n.º 6 (vigor 1900-01-01). When a change to the letter makes the UCITS stop
complying with the regime, the CMVM opposes it and notifies the manager within 15 business days of receipt (and informs
the host authority). `none`: no opposition is due. -/
def opposeBy151 (C : Cal) (w : Changed151) (stopsComplying : Bool) (received : Nat) : Option Nat :=
  if w = .letter ∧ stopsComplying = true then some (endBusiness C received 15) else none

/-- Source: DL 27/2023 [anexo] art. 151 n.º 7 (vigor 1900-01-01). The CMVM takes the necessary measures, which may go as
far as banning the marketing, and tells the host authority at once, when the manager makes the change after the
opposition. -/
def measuresDue151 (opposed changeMadeAfterOpposition : Bool) : Bool := opposed && changeMadeAfterOpposition

/-! ## Art. 152 — end of the marketing of Portuguese UCITS in another Member State -/

/-- Source: DL 27/2023 [anexo] art. 152 n.º 1 (vigor 1900-01-01). Same three conditions as 150.º, for the investors of
the host State. -/
def mayCease152 (C : Cal) (w : Withdrawal) : Bool := w.ok C true

/-- Source: DL 27/2023 [anexo] art. 152 n.ºs 2 and 8 (vigor 1900-01-01). Languages: an official language of the host State
or one approved by its authorities. English is not accepted as such, unlike in 150.º. -/
def languageOk152 (officialInHostState approvedByHostAuthority : Bool) : Bool :=
  officialInHostState || approvedByHostAuthority

/-- Source: DL 27/2023 [anexo] art. 152 n.º 2 (vigor 1900-01-01). Offer and disclosure: accepted language and a clear
description of the consequences of not accepting. -/
def infoOk152 (officialInHostState approvedByHostAuthority describesConsequencesOfNotAccepting : Bool) : Bool :=
  languageOk152 officialInHostState approvedByHostAuthority && describesConsequencesOfNotAccepting

/-- Source: DL 27/2023 [anexo] art. 152 n.º 3 (vigor 1900-01-01). No new offer or placement in that State from the date of
withdrawal of the notification. -/
def newOffersBarred152 (withdrawn day : Nat) : Bool := newOffersBarred withdrawn day

/-- Source: DL 27/2023 [anexo] art. 152 n.ºs 4 to 6 (vigor 1900-01-01). The manager notifies the CMVM; if the notification
is complete the CMVM passes it on to the host authority and to ESMA within 15 business days of receiving the complete
notification, and then tells the manager at once. Result: recipients and last day. -/
def forward152 (C : Cal) (completeReceived : Option Nat) : Option (List Recipient × Nat) :=
  completeReceived.map fun d => ([.hostAuthority, .esma], endBusiness C d 15)

/-- Source: DL 27/2023 [anexo] art. 152 n.º 7 (vigor 1900-01-01). The CMVM passes on to the host authority the changes to
the documents of 151.º n.º 1 b). -/
def forwardChanges152 : Changed151 → List Recipient
  | .documents => [.hostAuthority]
  | .letter => []

/-- Source: DL 27/2023 [anexo] art. 152 n.º 8 (vigor 1900-01-01). Continuing information to the CMVM and to the investors
who stay, by electronic or other distance means, in an accepted language. -/
def continuingInfoOk152 (investorsRemain givenToInvestors givenToCMVM distanceMeans officialInHostState
    approvedByHostAuthority : Bool) : Bool :=
  (!investorsRemain || givenToInvestors) && givenToCMVM && distanceMeans &&
  languageOk152 officialInHostState approvedByHostAuthority

/-! ## Managers and funds in the AIF articles -/

inductive Manager
  | national                 -- sociedade gestora nacional
  | union                    -- sociedade gestora da União Europeia (other Member State)
  | thirdAuthorisedPT        -- third country, authorised in Portugal
  | thirdAuthorisedOtherMS   -- third country, authorised in another Member State
  | thirdOther               -- third country, not authorised in the Union
  deriving DecidableEq, Repr

/-- Where the fund is established. -/
inductive Origin | portugal | otherMemberState | thirdCountry
  deriving DecidableEq, Repr

/-- For a feeder AIF, whether its master is a Union AIF and whether a Union manager manages it. -/
structure Master where
  unionFund : Bool
  unionManager : Bool
  deriving DecidableEq, Repr

structure AIF where
  origin : Origin
  /-- `none` when the AIF is not a feeder -/
  master : Option Master
  deriving DecidableEq, Repr

/-- "Da União Europeia" as 9.º p) defines it: authorised, registered or seated "noutro Estado-Membro". -/
def euLiteral : Origin → Bool
  | .otherMemberState => true
  | _ => false

/-- The wider sense of 48.º n.º 2 a), which includes funds constituted in Portugal. -/
def euBroad : Origin → Bool
  | .thirdCountry => false
  | _ => true

/-- "O OIA principal não seja um OIA da União Europeia gerido por uma sociedade gestora da União Europeia, no caso de OIA
da União Europeia de alimentação": the master fails at least one of the two tests. -/
def masterRefusal (f : AIF) : Bool :=
  euLiteral f.origin && (match f.master with | some m => !(m.unionFund && m.unionManager) | none => false)

/-! ## Art. 154 — Union AIFs marketed in Portugal by managers authorised in Portugal -/

/-- Source: DL 27/2023 [anexo] art. 154 n.º 1 (vigor 1900-01-01). Scope: Union AIFs, marketed in Portugal only to
professional investors, managed by a national manager or a third-country one authorised in Portugal. -/
def inScope154 (m : Manager) (f : AIF) (onlyProfessionals : Bool) : Bool :=
  onlyProfessionals && (m == .national || m == .thirdAuthorisedPT) && euLiteral f.origin

/-- Elements of 154.º n.º 1. -/
structure Elements154 where
  programmeIdentifyingAIFs : Bool        -- a)
  constitutiveDocs : Bool                -- b)
  depositaries : Bool                    -- c)
  descriptionAndInvestorInfo : Bool      -- d)
  mandatoryInvestorInfo : Bool           -- e)
  masterLocation : Bool                  -- f)
  retailSafeguards : Bool                -- g)

/-- Elements a) to f), the ones 155.º n.º 1 a) borrows. f) is due only for a feeder. -/
def elementsAtoF (feeder : Bool) (e : Elements154) : Bool :=
  e.programmeIdentifyingAIFs && e.constitutiveDocs && e.depositaries && e.descriptionAndInvestorInfo &&
  e.mandatoryInvestorInfo && (!feeder || e.masterLocation)

/-- Source: DL 27/2023 [anexo] art. 154 n.º 1 a) to g) (vigor 1900-01-01). File complete: a) to f) and the mechanisms that
keep the AIF away from non-professional investors (g). -/
def complete154 (feeder : Bool) (e : Elements154) : Bool := elementsAtoF feeder e && e.retailSafeguards

/-- Source: DL 27/2023 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Last day for the CMVM to notify its decision: 20 days from
receipt of the elements. No silence effect is given. -/
def decideBy154 (r : Regime) (C : Cal) (received : Nat) : Nat := endDays r C received 20

/-- Source: DL 27/2023 [anexo] art. 154 n.º 3 (vigor 1900-01-01). Grounds that oblige the CMVM to refuse: a) the management
of the AIF, or b) the manager, does not comply or stops complying; c) a Union feeder whose master is not a Union AIF
managed by a Union manager. -/
def refuse154 (managementComplies managerComplies : Bool) (f : AIF) : Bool :=
  !managementComplies || !managerComplies || masterRefusal f

/-- Source: DL 27/2023 [anexo] art. 154 n.º 4 (vigor 1900-01-01). Marketing may start only after a favourable notification by
the CMVM. -/
def mayMarket154 (favourableNotification : Option Nat) (day : Nat) : Bool :=
  match favourableNotification with
  | none => false
  | some t => decide (t ≤ day)

/-- Source: DL 27/2023 [anexo] art. 154 n.º 5 (vigor 1900-01-01). Who is told of the decision: the authority of the AIF's home
State, and also ESMA when the manager is from a third country. -/
def toldOfDecision154 (m : Manager) : List Recipient :=
  if m = .thirdAuthorisedPT then [.fundHomeAuthority, .esma] else [.fundHomeAuthority]

/-- Source: DL 27/2023 [anexo] art. 154 n.º 6 (vigor 1900-01-01). Substantial changes are communicated to the CMVM in writing:
at least one month ahead when foreseen, at once when not. -/
def changeNotice154 (communicated : Date) (written atOnce : Bool) (c : Change) : Bool :=
  changeNoticeOk communicated written atOnce c

/-- What the CMVM does about a change. -/
inductive Reaction | none | oppose | measures
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 154 n.ºs 7 and 8 (vigor 1900-01-01). A foreseen change that makes the management or the
manager stop complying is opposed at once; if made all the same, or if an unforeseen change has that effect, the CMVM
takes adequate measures, up to banning the marketing. -/
def reaction154 (stopsComplying : Bool) (c : Change) (madeDespiteOpposition : Bool) : Reaction :=
  if stopsComplying then
    match c with
    | .planned _ => if madeDespiteOpposition then .measures else .oppose
    | .unforeseen => .measures
  else .none

/-- Source: DL 27/2023 [anexo] art. 154 n.º 9 (vigor 1900-01-01). ESMA is informed at once of the changes the CMVM does not
oppose. -/
def toldOfChange154 (opposed : Bool) : List Recipient := if opposed then [] else [.esma]

/-! ## Art. 155 — Union AIFs marketed in Portugal by managers authorised elsewhere -/

/-- Source: DL 27/2023 [anexo] art. 155 n.º 1 (vigor 1900-01-01). Scope: Union AIFs, only professional investors, Union
manager or third-country manager authorised in another Member State. -/
def inScope155 (m : Manager) (f : AIF) (onlyProfessionals : Bool) : Bool :=
  onlyProfessionals && (m == .union || m == .thirdAuthorisedOtherMS) && euLiteral f.origin

/-- Elements of 155.º n.º 1. -/
structure Elements155 where
  from154 : Elements154              -- a) the items a) to f) of 154.º n.º 1
  targetStates : Bool                -- b)
  marketingAndRetailSafeguards : Bool -- c)
  feeInvoicingInfo : Bool            -- d)
  marketingMeansInfo : Bool          -- e)
  managerCertificate : Bool          -- f)

/-- Items a) to e), the ones 162.º n.º 1 borrows. -/
def elements155AtoE (feeder : Bool) (e : Elements155) : Bool :=
  elementsAtoF feeder e.from154 && e.targetStates && e.marketingAndRetailSafeguards && e.feeInvoicingInfo &&
  e.marketingMeansInfo

/-- Source: DL 27/2023 [anexo] art. 155 n.ºs 1 and 2 (vigor 1900-01-01). File sent to the CMVM by the authority of the
manager's home or reference State: items a) to e), a certificate that the manager may manage AIFs with that strategy
(f), in a language customary in international finance. It may be sent electronically. -/
def complete155 (feeder financeLanguage : Bool) (e : Elements155) : Bool :=
  elements155AtoE feeder e && e.managerCertificate && financeLanguage

/-- Source: DL 27/2023 [anexo] art. 155 n.º 3 (vigor 1900-01-01). Marketing may start on the day the home or reference
authority notifies the manager that it has sent the elements to the CMVM. The CMVM takes no decision. -/
def mayMarket155 (managerNotifiedByHomeAuthority : Option Nat) (day : Nat) : Bool :=
  match managerNotifiedByHomeAuthority with
  | none => false
  | some t => decide (t ≤ day)

/-- Source: DL 27/2023 [anexo] art. 155 n.º 4 (vigor 1900-01-01). Which of the elements are governed by this regime and
supervised by the CMVM: only the marketing and retail-protection mechanisms of n.º 1 c). -/
def supervisedByCMVM155 (item : Char) : Bool := item == 'c'

/-- Source: DL 27/2023 [anexo] art. 155 n.ºs 5 and 6 (vigor 1900-01-01). What the authority of the manager's home State tells
the CMVM: its opposition to a change that makes the management or the manager stop complying with its law; and, at once,
the measures taken if the change is made all the same or an unforeseen change has that effect. -/
def homeAuthorityTells155 (stopsComplyingWithHomeLaw : Bool) (c : Change) (madeDespiteOpposition : Bool) : Reaction :=
  reaction154 stopsComplyingWithHomeLaw c madeDespiteOpposition

/-- Source: DL 27/2023 [anexo] art. 155 n.ºs 7 and 8 (vigor 1900-01-01). Last day to inform the CMVM of changes not opposed:
one month for the home State authority (from `start`; the article does not say from when), and no period at all
(`none`) for the reference State authority of a third-country manager. -/
def informUnopposedBy155 (isReferenceState : Bool) (start : Date) : Option Date :=
  if isReferenceState then none else some (Civil.GeralObrigacoes.addMonths start 1)

/-! ## Art. 157 — third-country AIFs (and certain feeders) marketed by managers authorised in Portugal -/

/-- Source: DL 27/2023 [anexo] art. 157 n.ºs 1 and 2 (vigor 1900-01-01). Which AIFs, managed by itself, each manager may
market in Portugal to professional investors. National managers: third-country AIFs, and Union feeders whose master is
neither constituted nor managed by a Union manager ("não ... nem": both tests fail). Third-country managers authorised
in Portugal: third-country AIFs only. -/
def mayMarket157 (m : Manager) (f : AIF) (managedByItself onlyProfessionals meetsApplicableRequirements : Bool) : Bool :=
  managedByItself && onlyProfessionals &&
  (match m with
   | .national => meetsApplicableRequirements && (f.origin == .thirdCountry ||
       (euLiteral f.origin && (match f.master with | some x => !x.unionFund && !x.unionManager | none => false)))
   | .thirdAuthorisedPT => f.origin == .thirdCountry
   | _ => false)

/-- Facts about the third country where the AIF is established. -/
structure ThirdCountry where
  cooperationWithCMVM : Bool
  onFATFList : Bool
  taxAgreementWithPortugal : Bool
  taxAgreementWithEveryOtherTargetState : Bool

/-- Source: DL 27/2023 [anexo] art. 157 n.º 3 (vigor 1900-01-01). Conditions on the third country: a) adequate cooperation
with its supervisor; b) not on the FATF list; c) a tax agreement in line with 26.º of the OECD Model, effective for the
exchange of information, with Portugal and with every other Member State where the AIF is to be marketed. -/
def countryOk157 (t : ThirdCountry) : Bool :=
  t.cooperationWithCMVM && !t.onFATFList && t.taxAgreementWithPortugal && t.taxAgreementWithEveryOtherTargetState

/-- Source: DL 27/2023 [anexo] art. 157 n.ºs 4 and 5 (vigor 1900-01-01). The communication to the CMVM, with the elements of
154.º n.º 1, is prescribed for third-country AIFs; the feeders of n.º 1 are not mentioned. -/
def procedure157 (f : AIF) : Bool := f.origin == .thirdCountry

/-- Source: DL 27/2023 [anexo] art. 157 n.º 6 (vigor 1900-01-01). The CMVM's decision follows 154.º n.º 2 (20 days), n.º 3 a)
and b) and n.º 4. The master ground of n.º 3 c) is not carried over. Result: last day, and whether it must refuse. -/
def decision157 (r : Regime) (C : Cal) (received : Nat) (managementComplies managerComplies : Bool) : Nat × Bool :=
  (decideBy154 r C received, !managementComplies || !managerComplies)

/-- Source: DL 27/2023 [anexo] art. 157 n.ºs 7 to 9 (vigor 1900-01-01). ESMA is told when marketing may start. Changes:
written, one month before they take effect if foreseen, at once if not; then 154.º n.ºs 7 to 9. -/
def changes157 (communicated : Date) (written atOnce stopsComplying madeDespiteOpposition : Bool) (c : Change) :
    Bool × Reaction :=
  (changeNoticeOk communicated written atOnce c, reaction154 stopsComplying c madeDespiteOpposition)

/-! ## Art. 161 — AIFs for non-professional investors -/

/-- Source: DL 27/2023 [anexo] art. 161 n.º 1 (vigor 1900-01-01). Marketing an AIF in Portugal to non-professional investors
needs the CMVM's authorisation, wherever the AIF is established. -/
def needsAuthorisation161 (toNonProfessionals : Bool) (_ : Origin) : Bool := toNonProfessionals

/-- Elements of the application of 161.º n.º 2. -/
structure Elements161 where
  certifiedRegularConstitution : Bool    -- a) i)
  certifiedSupervision : Bool            -- a) ii)
  constitutiveDocs : Bool                -- b)
  marketingPlanAndDraftContract : Bool   -- c)
  lastAnnualReport : Bool                -- d)
  halfYearlyReportIfRequired : Bool      -- d)
  lawAndManagerIdentified : Bool         -- e)
  feeInvoicingInfo : Bool                -- f)
  marketingMeansInfo : Bool              -- g)

/-- Source: DL 27/2023 [anexo] art. 161 n.ºs 2, 4 and 6 (vigor 1900-01-01). Application complete: the elements of n.º 2, any
further documents the CMVM asked for given the nature of the AIF (n.º 4), all in Portuguese or a language customary in
international finance (n.º 6). -/
def complete161 (e : Elements161) (furtherDocsAsked furtherDocsGiven ptOrFinanceLanguage : Bool) : Bool :=
  e.certifiedRegularConstitution && e.certifiedSupervision && e.constitutiveDocs && e.marketingPlanAndDraftContract &&
  e.lastAnnualReport && e.halfYearlyReportIfRequired && e.lawAndManagerIdentified && e.feeInvoicingInfo &&
  e.marketingMeansInfo && (!furtherDocsAsked || furtherDocsGiven) && ptOrFinanceLanguage

/-- Cooperation with, and risk listing of, a third country (161.º n.º 5 a) and b)). -/
structure Country161 where
  cooperationWithCMVM : Bool
  onHighRiskList : Bool

def Country161.ok (c : Country161) : Bool := c.cooperationWithCMVM && !c.onHighRiskList

/-- Source: DL 27/2023 [anexo] art. 161 n.ºs 3 and 5 (vigor 1900-01-01). When the CMVM may authorise: protection of investors
similar to that of Portuguese AIFs and reciprocity; for a third-country AIF, also cooperation with and no high-risk
listing of its State, and the same for the depositary's State when that is another third country
(`depositaryCountry = some _`). -/
def mayAuthorise161 (similarProtection reciprocity : Bool) (o : Origin) (fundCountry : Country161)
    (depositaryCountry : Option Country161) : Bool :=
  similarProtection && reciprocity &&
  (o != .thirdCountry || (fundCountry.ok && (match depositaryCountry with | some c => c.ok | none => true)))

/-- Source: DL 27/2023 [anexo] art. 161 n.º 7 (vigor 1900-01-01). Last day for the CMVM to notify its decision: 30 days from
receipt of the application, or of the additional information it asked for. -/
def decideBy161 (r : Regime) (C : Cal) (application : Nat) (additionalInfo : Option Nat) : Nat :=
  endDays r C (additionalInfo.getD application) 30

/-- Source: DL 27/2023 [anexo] art. 161 n.º 8 (vigor 1900-01-01). With no notification within the period, the application is
deemed granted from the day after. `notified`: day on which a decision was notified, if any. -/
def tacitlyGranted161 (r : Regime) (C : Cal) (application : Nat) (additionalInfo notified : Option Nat) (day : Nat) : Bool :=
  let last := decideBy161 r C application additionalInfo
  decide (last < day) && (match notified with | some n => decide (last < n) | none => true)

/-- Source: DL 27/2023 [anexo] art. 161 n.º 9 (vigor 1900-01-01). Changes to the elements of n.º 2 are communicated to the CMVM
as soon as they take effect, with the updated version. No notice in advance, unlike 154.º n.º 6. -/
def changeOk161 (communicatedAsSoonAsEffective updatedVersionAttached : Bool) : Bool :=
  communicatedAsSoonAsEffective && updatedVersionAttached

/-- Source: DL 27/2023 [anexo] art. 161 n.º 10 (vigor 1900-01-01). Managers that owe non-professional investors the documents
free of charge: national, Union, and third-country managers authorised in *another* Member State. -/
def mustProvideFreeDocs161 : Manager → Bool
  | .national | .union | .thirdAuthorisedOtherMS => true
  | .thirdAuthorisedPT | .thirdOther => false

/-- Source: DL 27/2023 [anexo] art. 161 n.º 10 a) and b) (vigor 1900-01-01). Which documents: those mandatory in the home
country, plus the constitutive documents and reports of n.º 2 b) and d) when the home country does not make them
available. -/
def docOwed161 (mandatoryAtHome isN2bOrN2d availableAtHome : Bool) : Bool :=
  mandatoryAtHome || (isN2bOrN2d && !availableAtHome)

/-- Source: DL 27/2023 [anexo] art. 161 n.º 11 (vigor 1900-01-01). How: on the websites of the manager and of the distributor,
and on paper-like durable medium in writing if asked; before the investment, or for a change whenever it takes effect;
in Portuguese or a language customary in international finance. -/
def docDelivery161 (onManagerSite onDistributorSite writtenAsked writtenGiven isChange beforeInvestment
    whenEffective ptOrFinanceLanguage : Bool) : Bool :=
  onManagerSite && onDistributorSite && (!writtenAsked || writtenGiven) &&
  (if isChange then whenEffective else beforeInvestment) && ptOrFinanceLanguage

/-! ## Art. 162 — AIFs marketed in another Member State -/

/-- Source: DL 27/2023 [anexo] art. 162 n.º 1 (vigor 1900-01-01). Scope: any AIF (Portuguese, of another Member State or of a
third country), only professional investors, managed by a national manager or a third-country one authorised in
Portugal. -/
def inScope162 (m : Manager) (_ : AIF) (onlyProfessionals : Bool) : Bool :=
  onlyProfessionals && (m == .national || m == .thirdAuthorisedPT)

/-- Source: DL 27/2023 [anexo] art. 162 n.ºs 1 and 7 (vigor 1900-01-01). File sent to the CMVM: items a) to e) of 155.º n.º 1, in
a language customary in international finance. The certificate (f) is added by the CMVM (n.º 2). -/
def complete162 (feeder financeLanguage : Bool) (e : Elements155) : Bool := elements155AtoE feeder e && financeLanguage

/-- Source: DL 27/2023 [anexo] art. 162 n.º 3 (vigor 1900-01-01). Grounds for refusing to pass the file on: the management or the
manager does not comply, or there is a *risk* that it will not; or a Union feeder whose master is not a Union AIF managed
by a Union manager. -/
def refuse162 (managementComplies riskManagement managerComplies riskManager : Bool) (f : AIF) : Bool :=
  !managementComplies || riskManagement || !managerComplies || riskManager || masterRefusal f

/-- Source: DL 27/2023 [anexo] art. 162 n.º 2 (vigor 1900-01-01). Last day for the CMVM to pass the complete file, with a
certificate that the manager may manage AIFs with that strategy, to the host authority: 20 business days from receipt.
`none` when it must refuse. -/
def forwardBy162 (C : Cal) (received : Nat) (refused : Bool) : Option Nat :=
  if refused then none else some (endBusiness C received 20)

/-- Source: DL 27/2023 [anexo] art. 162 n.ºs 4 and 5 (vigor 1900-01-01). The CMVM notifies the manager at once of the
transmission; marketing may start from that notification. -/
def mayMarket162 (notifiedOfForwarding : Option Nat) (day : Nat) : Bool :=
  match notifiedOfForwarding with
  | none => false
  | some t => decide (t ≤ day)

/-- Source: DL 27/2023 [anexo] art. 162 n.º 6 (vigor 1900-01-01). Who the CMVM tells of the start: a) the AIF's home authority for
a Union AIF of a national manager; b) ESMA for a third-country AIF; c) both for a Union AIF of a third-country manager
authorised in Portugal. For a Portuguese AIF nobody is named. -/
def toldOfStart162 (m : Manager) (o : Origin) : List Recipient :=
  match o, m with
  | .otherMemberState, .national => [.fundHomeAuthority]
  | .otherMemberState, .thirdAuthorisedPT => [.fundHomeAuthority, .esma]
  | .thirdCountry, .national => [.esma]
  | .thirdCountry, .thirdAuthorisedPT => [.esma]
  | _, _ => []

/-- Source: DL 27/2023 [anexo] art. 162 n.º 8 (vigor 1900-01-01). Substantial changes: in writing to the CMVM, one month ahead if
foreseen, at once if not. -/
def changeNotice162 (communicated : Date) (written atOnce : Bool) (c : Change) : Bool :=
  changeNoticeOk communicated written atOnce c

/-- Source: DL 27/2023 [anexo] art. 162 n.ºs 9 and 10 (vigor 1900-01-01). Foreseen change that breaks compliance: the CMVM opposes it
within 15 business days of receipt and tells the host authority. Made all the same, or unforeseen with that effect:
adequate measures, up to a ban, told at once to the host authority. The day is the last one for the opposition. -/
def reaction162 (C : Cal) (received : Nat) (stopsComplying : Bool) (c : Change) (madeDespiteOpposition : Bool) :
    Reaction × Option Nat :=
  match reaction154 stopsComplying c madeDespiteOpposition with
  | .oppose => (.oppose, some (endBusiness C received 15))
  | x => (x, none)

/-- Source: DL 27/2023 [anexo] art. 162 n.º 11 (vigor 1900-01-01). Changes not opposed: to the host authority within one month (from
`start`, which the article does not fix); to ESMA at once when they concern ending the marketing of some AIFs or marketing
additional ones. Result: last day for the host authority, and whether ESMA is told. -/
def forwardUnopposed162 (start : Date) (endsOrAddsAIFs : Bool) : Date × Bool :=
  (Civil.GeralObrigacoes.addMonths start 1, endsOrAddsAIFs)

/-! ## Art. 163 — end of the marketing of Union AIFs in another Member State -/

/-- Source: DL 27/2023 [anexo] art. 163 n.º 1 (vigor 1900-01-01). Who and what: national managers and "OIA da União Europeia".
`eu` is the reading of that term (`euLiteral` or `euBroad`). -/
def inScope163 (eu : Origin → Bool) (m : Manager) (f : AIF) : Bool := m == .national && eu f.origin

/-- Source: DL 27/2023 [anexo] art. 163 n.º 1 a) to c) (vigor 1900-01-01). Conditions to stop. The buy-back offer is not needed
for closed AIFs or European long-term investment funds. -/
def mayCease163 (C : Cal) (closedAIF eltif : Bool) (w : Withdrawal) : Bool := w.ok C (!(closedAIF || eltif))

/-- Source: DL 27/2023 [anexo] art. 163 n.ºs 2 to 4 (vigor 1900-01-01). The manager notifies the CMVM; a complete notification goes
to the host authority and ESMA within 15 business days of its receipt, and the manager is told at once. -/
def forward163 (C : Cal) (completeReceived : Option Nat) : Option (List Recipient × Nat) :=
  completeReceived.map fun d => ([.hostAuthority, .esma], endBusiness C d 15)

/-- Source: DL 27/2023 [anexo] art. 163 n.º 5 (vigor 1900-01-01). No new offer or placement of the withdrawn units from the date of
withdrawal of the notification. -/
def newOffersBarred163 (withdrawn day : Nat) : Bool := newOffersBarred withdrawn day

/-- What the manager does during the 36 months. -/
inductive Activity
  | premarketWithdrawnUnits (inThatState : Bool)
  | developSimilarStrategy (inThatState : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 163 n.º 6 (vigor 1900-01-01). For 36 months from the withdrawal the manager may not
pre-market the withdrawn units in that State, nor develop similar investment strategies or mechanisms.
`confined = true` reads the second ban as limited to that State too; `false` takes the words as they stand. -/
def barred163 (confined : Bool) (withdrawn day : Date) (a : Activity) : Bool :=
  decide (withdrawn ≤ day) && decide (day ≤ Civil.GeralObrigacoes.addMonths withdrawn 36) &&
  (match a with
   | .premarketWithdrawnUnits here => here
   | .developSimilarStrategy here => here || !confined)

/-- Source: DL 27/2023 [anexo] art. 163 n.º 7 (vigor 1900-01-01). Accounts and investor information go on being given to the CMVM
and to the investors who stay, by electronic or other distance means. No language is prescribed, unlike 152.º n.º 8. -/
def continuingInfoOk163 (investorsRemain givenToInvestors givenToCMVM distanceMeans : Bool) : Bool :=
  (!investorsRemain || givenToInvestors) && givenToCMVM && distanceMeans

/-- Source: DL 27/2023 [anexo] art. 163 n.º 8 (vigor 1900-01-01). The CMVM passes on to the host authority every change to the items
b) to f) of 154.º n.º 1; changes to a) and g) are not covered. -/
def forwardedChange163 (item : Char) : Bool := ['b', 'c', 'd', 'e', 'f'].contains item

/-! ## Art. 175 — internal reporting of infringements -/

/-- State of the infringement reported. -/
inductive InfringementStage | consummated | ongoing | foreseeableWithProbability | merelyPossible
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 175 n.ºs 1 and 2 (vigor 1900-01-01). Reports covered: by staff or collaborators of the manager,
named or anonymous, on infringements of this regime already committed, under way, or that can be foreseen with
probability. -/
def covered175 (byStaffOrCollaborator aboutThisRegime : Bool) (_anonymous : Bool) : InfringementStage → Bool
  | .merelyPossible => false
  | _ => byStaffOrCollaborator && aboutThisRegime

/-- Source: DL 27/2023 [anexo] art. 175 n.ºs 1 and 3 (vigor 1900-01-01). Requirements of the channel: specific, independent and
autonomous means; organised handling and storage; confidentiality; anonymity when that regime was adopted; protection of
the personal data of both sides. -/
def channelOk175 (specificIndependentAutonomous organisedStorage confidential anonymityAdopted anonymityKept
    personalDataProtected : Bool) : Bool :=
  specificIndependentAutonomous && organisedStorage && confidential && (!anonymityAdopted || anonymityKept) &&
  personalDataProtected

/-- Source: DL 27/2023 [anexo] art. 175 n.º 4 (vigor 1900-01-01). Minimum content of the reasoned analysis, a) to e). Under e) either
the measures taken or the reasons for taking none. -/
def analysisOk175 (factsReported internalInquiries factsEstablishedAndEvidence legalQualificationAndConsequences
    measuresTaken reasonsForNone : Bool) : Bool :=
  factsReported && internalInquiries && factsEstablishedAndEvidence && legalQualificationAndConsequences &&
  (measuresTaken || reasonsForNone)

/-- Source: DL 27/2023 [anexo] art. 175 n.º 5 (vigor 1900-01-01). Last day to tell the author the result: 15 days after the analysis
is concluded, only if the author asked. A period between private parties, so counted as in Código Civil 279.º. -/
def replyBy175 (C : Cal) (authorAsked : Bool) (analysisConcluded : Nat) : Option Nat :=
  if authorAsked then some (endDays .cc C analysisConcluded 15) else none

/-- Source: DL 27/2023 [anexo] art. 175 n.º 6 (vigor 1900-01-01). Last day of the duty to keep the report, the inquiries and the
analyses: five years from receipt, or from the last analysis when there was one. -/
def keepUntil175 (received : Date) (lastAnalysis : Option Date) : Date := addYears (lastAnalysis.getD received) 5

/-- Source: DL 27/2023 [anexo] art. 175 n.º 7 (vigor 1900-01-01). Whether the report by itself can ground disciplinary, civil or
criminal proceedings against its author: only if false *and* made in bad faith. -/
def mayProceedAgainstAuthor175 (reportIsFalse badFaith : Bool) : Bool := reportIsFalse && badFaith

/-! ## Art. 182 — exceeding the UCITS limits -/

/-- Why a limit is exceeded. -/
inductive ExcessCause
  | subscriptionOrConversionRights   -- attached to securities or money-market instruments held
  | beyondManagersAction
  | managersChoice
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 182 n.º 1 (vigor 1900-01-01). Causes that excuse exceeding the limits of 176.º n.º 4, of sections
1 and 2 of annex VI, of the regulations and of the constitutive documents. Section 3 of annex VI is not listed. -/
def excused182 : ExcessCause → Bool
  | .managersChoice => false
  | _ => true

/-- Source: DL 27/2023 [anexo] art. 182 n.ºs 1 to 3 (vigor 1900-01-01). Whether an excess may stand on `day`. Either the UCITS is in its
first six months of activity (whatever the cause), or the cause is excused and at most six months have passed since the
excess arose; within them regularising, in the participants' interest, is the priority of investment decisions. -/
def excessTolerated182 (activityStart excessArose day : Date) (c : ExcessCause) : Bool :=
  decide (day ≤ Civil.GeralObrigacoes.addMonths activityStart 6) ||
  (excused182 c && decide (day ≤ Civil.GeralObrigacoes.addMonths excessArose 6))

/-! ## Arts. 194 and 202 — feeder UCITS -/

/-- Source: DL 27/2023 [anexo] art. 194 n.ºs 1 and 4 (vigor 1900-01-01). The investment of a feeder in its master needs the CMVM's
authorisation, which is granted when the feeder, its depositary and its auditor, and the master, all meet the
requirements of the chapter. -/
def authorise194 (feederOk feederDepositaryOk feederAuditorOk masterOk : Bool) : Bool :=
  feederOk && feederDepositaryOk && feederAuditorOk && masterOk

/-- Source: DL 27/2023 [anexo] art. 194 n.º 2 (vigor 1900-01-01). Application fully instructed: the elements of section 1 of annex VII,
in Portuguese, a language customary in international finance, or another one authorised by the CMVM. -/
def instructed194 (annexVIIsection1Complete portuguese financeLanguage otherAuthorised : Bool) : Bool :=
  annexVIIsection1Complete && (portuguese || financeLanguage || otherAuthorised)

/-- Source: DL 27/2023 [anexo] art. 194 n.º 3 (vigor 1900-01-01). Last day for the CMVM to notify the decision: 15 days from receipt of
the fully instructed application. The article attaches no effect to silence. -/
def decideBy194 (r : Regime) (C : Cal) (fullyInstructedReceived : Nat) : Nat := endDays r C fullyInstructedReceived 15

/-- Source: DL 27/2023 [anexo] art. 202 (vigor 1900-01-01). In every advertisement the manager of a feeder UCITS identifies the master in
which it permanently invests 85 % or more of its net asset value. Share in milli-percent. Result: the advertisement
complies. -/
def advertOk202 (permanentShareInMaster : Nat) (identifiesMaster : Bool) : Bool :=
  !decide (85000 ≤ permanentShareInMaster) || identifiesMaster

/-! ## Votes -/

/-- Votes cast at a meeting; abstentions are kept apart because they are not counted. -/
structure Votes where
  inFavour : Nat
  against : Nat
  abstentions : Nat := 0
  deriving DecidableEq, Repr

/-- Majority of the votes cast. -/
def majority (v : Votes) : Bool := decide (v.against < v.inFavour)

/-- At least two thirds of the votes cast; with no vote cast nothing is approved. -/
def twoThirds (v : Votes) : Bool := decide (0 < v.inFavour) && decide (2 * (v.inFavour + v.against) ≤ 3 * v.inFavour)

/-- "Salvo se outra maioria for imposta pelo regulamento de gestão": the fund rules may set another majority. -/
def majorityOr (fundRules : Option (Votes → Bool)) (v : Votes) : Bool := (fundRules.getD majority) v

/-! ## Art. 209 — bonds issued by AIFs -/

/-- Source: DL 27/2023 [anexo] art. 209 n.ºs 2 and 3 (vigor 1900-01-01). When an AIF may issue bonds: from its constitution on, within the
debt limits of this regime. No participants' resolution is needed, and the ratio of CSC 349.º does not apply. -/
def mayIssueBonds209 (constituted day : Nat) (withinDebtLimits : Bool) (_meetsCSC349 _participantsApproved : Bool) : Bool :=
  decide (constituted ≤ day) && withinDebtLimits

/-- Source: DL 27/2023 [anexo] art. 209 n.º 4 (vigor 1900-01-01). After an issue: told to the CMVM at once and published in its
information system; issues by collective investment *companies* also go to the commercial register where CSC 351.º so
requires. -/
def issuePublicityOk209 (toldCMVMAtOnce publishedInSystem isCompany registrationDueUnderCSC351 registered : Bool) : Bool :=
  toldCMVMAtOnce && publishedInSystem && (!(isCompany && registrationDueUnderCSC351) || registered)

/-- Why someone acquires the bonds. -/
inductive BondPurpose | redemption | conversion | universalAcquisition | other
  deriving DecidableEq, Repr

inductive BondBuyer
  | issuingAIF (why : BondPurpose)
  | otherCompartmentOfSameAIF
  | managerOfTheAIF                 -- directly or indirectly
  | thirdParty
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 209 n.ºs 5 to 7 (vigor 1900-01-01). Who may subscribe or acquire the bonds. The AIF its own ones only to
redeem or convert them, or when acquiring an estate as a whole; another compartment of the same AIF and the manager of
the AIF, never. -/
def mayAcquireBonds209 : BondBuyer → Bool
  | .issuingAIF .other => false
  | .issuingAIF _ => true
  | .otherCompartmentOfSameAIF => false
  | .managerOfTheAIF => false
  | .thirdParty => true

inductive Convener | commonRepresentative | chairOfParticipantsMeeting
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 209 n.º 8 (vigor 1900-01-01). Who calls the bondholders' meeting: the chair of the participants' meeting
while the common representative is not in office or when he refuses; otherwise the representative. -/
def convener209 (representativeInOffice representativeRefuses : Bool) : Convener :=
  if !representativeInOffice || representativeRefuses then .chairOfParticipantsMeeting else .commonRepresentative

inductive Attendee
  | managementOfManager | managementOfDepositary | auditor | representativeOfOtherIssue | otherPerson
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 209 n.º 9 (vigor 1900-01-01). Who, besides the bondholders, may attend their meetings. -/
def mayAttend209 : Attendee → Bool
  | .otherPerson => false
  | _ => true

/-- Interests of the common representative of the bondholders, direct or indirect. Capital of the manager in basis points. -/
structure RepresentativeInterests where
  unitsHeld : Nat
  unitsIssued : Nat
  managerCapitalBp : Nat
  controlOrGroupWithManager : Bool
  /-- a circumstance of CSC 357.º n.º 4 that applies -/
  csc357n4 : Bool

/-- Source: DL 27/2023 [anexo] art. 209 n.º 10 (vigor 1900-01-01). Circumstances against the representative's independence, besides those of
CSC 357.º n.º 4: a) any unit of a closed issuer; b) 2 % or more of the units of an open one; c) 2 % or more of the
manager's capital, or control or group relation with it. -/
def independenceAffected209 (closedAIF : Bool) (i : RepresentativeInterests) : Bool :=
  i.csc357n4 ||
  (if closedAIF then decide (0 < i.unitsHeld) else decide (0 < i.unitsHeld) && decide (2 * i.unitsIssued ≤ 100 * i.unitsHeld)) ||
  decide (200 ≤ i.managerCapitalBp) || i.controlOrGroupWithManager

/-- Source: DL 27/2023 [anexo] art. 209 n.ºs 11 and 12 (vigor 1900-01-01). What the AIF bears: the representative's pay, set by the criteria that
the fund rules must contain when they allow bonds, plus the cost of notices and of the bondholders' meetings. -/
def bondholderCosts209 (representativePay notices meetings : Cents) : Cents := representativePay + notices + meetings

/-- Unlike an open AIF, a closed one has no threshold: for the same holding under 2 %, with no other circumstance, the
representative loses independence only if the issuer is closed. -/
theorem representative_closed_vs_open (i : RepresentativeInterests) (h0 : 0 < i.unitsHeld)
    (h1 : 100 * i.unitsHeld < 2 * i.unitsIssued) (h2 : i.managerCapitalBp < 200)
    (h3 : i.controlOrGroupWithManager = false) (h4 : i.csc357n4 = false) :
    independenceAffected209 true i = true ∧ independenceAffected209 false i = false := by
  have a : ¬ 2 * i.unitsIssued ≤ 100 * i.unitsHeld := by omega
  have b : ¬ 200 ≤ i.managerCapitalBp := by omega
  simp [independenceAffected209, h0, h3, h4, a, b]

/-! ## Art. 212 — meeting of the participants of a closed AIF -/

inductive Proposer | manager | participants
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 212 n.º 2 (vigor 1900-01-01). Who may propose a change to the fund rules: the manager always, the
participants only if the rules allow it. -/
def mayPropose212 (rulesAllowParticipants : Bool) : Proposer → Bool
  | .manager => true
  | .participants => rulesAllowParticipants

/-- Source: DL 27/2023 [anexo] art. 212 n.ºs 1, 3 and 4 (vigor 1900-01-01). Whether a change to the fund rules is valid. No resolution is needed
if it follows from a mandatory legal provision, or if the rules leave the matter to the manager. Otherwise the meeting
must approve it, by the majority of votes cast that the law sets for shareholders' meetings (n.º 1), or by the larger
one in the rules (`higher`). -/
def changeApproved212 (fromMandatoryLaw leftToManagerByRules : Bool) (higher : Option (Votes → Bool)) (v : Votes) : Bool :=
  fromMandatoryLaw || leftToManagerByRules || (majority v && (higher.getD fun _ => true) v)

/-- Source: DL 27/2023 [anexo] art. 212 n.ºs 5 and 6 (vigor 1900-01-01). Changing the rights of a category of units needs the consent of its
holders, given by a special meeting of that category with at least two thirds of the votes cast. -/
def categoryConsentOk212 (changesCategoryRights : Bool) (specialMeeting : Votes) : Bool :=
  !changesCategoryRights || twoThirds specialMeeting

/-! ## Art. 213 — capital increase of a closed AIF -/

/-- Source: DL 27/2023 [anexo] art. 213 n.ºs 1 and 2 (vigor 1900-01-01). The increase by new contributions, on the terms of the fund rules,
needs a resolution on the manager's proposal, by the majority of the votes cast or the one set by the rules. -/
def increaseApproved213 (asFundRulesProvide proposedByManager : Bool) (fundRules : Option (Votes → Bool)) (v : Votes) : Bool :=
  asFundRulesProvide && proposedByManager && majorityOr fundRules v

/-- Source: DL 27/2023 [anexo] art. 213 n.º 3 (vigor 1900-01-01). Participants are told of the period and conditions to exercise their
preference at least 15 days before. `exerciseStarts`: first day to exercise it. The way of giving notice is that of
company law (212.º n.º 1). -/
def preferenceNoticeOk213 (notice exerciseStarts : Nat) (periodAndConditionsStated : Bool) : Bool :=
  decide (notice + 15 ≤ exerciseStarts) && periodAndConditionsStated

/-- Source: DL 27/2023 [anexo] art. 213 n.º 4 (vigor 1900-01-01). Suppressing or limiting the preference: manager's proposal and two thirds
of the votes cast, where those who benefit cannot vote. `others` and `beneficiaries` are the votes of each group. -/
def preferenceSuppressed213 (proposedByManager : Bool) (others _beneficiaries : Votes) : Bool :=
  proposedByManager && twoThirds others

/-- Source: DL 27/2023 [anexo] art. 213 n.º 5 (vigor 1900-01-01). Rules applied to paying in the contributions of an increase, read
literally: 14.º n.º 3 b) (paid in full, or in part as the fund rules say) and 212.º n.ºs 5 and 6, "artigo anterior". -/
def contributionsOk213 (paidInFull partialAsRulesProvide changesCategoryRights : Bool) (specialMeeting : Votes) : Bool :=
  (paidInFull || partialAsRulesProvide) && categoryConsentOk212 changesCategoryRights specialMeeting

/-- FINDING. 213.º n.º 5: "À realização das entradas ... aplica-se o disposto ... nos n.os 5 e 6 do artigo anterior". Those
paragraphs concern the consent of a category of units. Whenever the increase leaves category rights alone, the
reference adds nothing to 14.º n.º 3 b), whatever the votes. -/
theorem remission_213_idle (full part : Bool) (v : Votes) :
    contributionsOk213 full part false v = (full || part) := by
  simp [contributionsOk213, categoryConsentOk212]

/-- Two thirds always include the ordinary majority, so a resolution that suppresses the preference would also carry the
increase among the same voters. -/
theorem twoThirds_majority (v : Votes) (h : twoThirds v = true) : majority v = true := by
  simp [twoThirds, majority] at *; omega

/-- If the beneficiaries hold every vote, the preference cannot be suppressed at all: nobody is left to vote. -/
theorem suppression_needs_outsiders (p : Bool) (b : Votes) (n : Nat) :
    preferenceSuppressed213 p ⟨0, 0, n⟩ b = false := by
  simp [preferenceSuppressed213, twoThirds]

/-! ## Art. 214 — capital reduction of a closed AIF -/

inductive ReductionMethod | regrouping | extinctionOfUnits
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 214 n.ºs 1 to 3 (vigor 1900-01-01). Whether a reduction is valid. Its purpose is to free excess capital;
it is done by regrouping or extinguishing units (either `ReductionMethod`). If its conditions neither follow directly
from the law nor are laid down in the fund rules, the meeting approves it on the manager's proposal, by the majority of
votes cast or the one set by the rules. -/
def reductionOk214 (freesExcessCapital : Bool) (_ : ReductionMethod) (conditionsFromLaw conditionsInRules proposedByManager : Bool)
    (fundRules : Option (Votes → Bool)) (v : Votes) : Bool :=
  freesExcessCapital && (conditionsFromLaw || conditionsInRules || (proposedByManager && majorityOr fundRules v))

/-! ## Arts. 221, 223 and 224 — real-estate AIFs -/

/-- A property company in which a real-estate AIF may invest. Money in cents. -/
structure PropertyCompany where
  onlyActivitiesOpenToTheAIF : Bool          -- a)
  assets : Nat                                -- b)
  eligibleProperty : Nat                      -- b)
  holdsOtherCompanies : Bool                  -- c)
  seatAndAdministrationInEligibleState : Bool -- d)
  accountsReviewedAndReportedAsAIF : Bool     -- e)
  contractuallyBoundToInform : Bool           -- f)
  sameValuationConflictAndInfoRules : Bool    -- g)
  isSIGI : Bool                               -- n.º 3

/-- Source: DL 27/2023 [anexo] art. 221 n.ºs 1 and 3 (vigor 1900-01-01). Companies a real-estate AIF may hold: the cumulative conditions a) to
g), where at least two thirds of the assets are property the AIF could hold itself, and d) (seat and central
administration in an EU or OECD State where the fund may invest) binds only open AIFs. A SIGI is eligible as such. -/
def eligibleCompany221 (openAIF : Bool) (c : PropertyCompany) : Bool :=
  c.isSIGI ||
  (c.onlyActivitiesOpenToTheAIF && decide (2 * c.assets ≤ 3 * c.eligibleProperty) && !c.holdsOtherCompanies &&
   (!openAIF || c.seatAndAdministrationInEligibleState) && c.accountsReviewedAndReportedAsAIF &&
   c.contractuallyBoundToInform && c.sameValuationConflictAndInfoRules)

/-- Source: DL 27/2023 [anexo] art. 221 n.º 2 (vigor 1900-01-01). An open AIF may buy into a company whose shares are not admitted to a regulated
market or multilateral trading facility only if it acquires all the shares and the company is subject to external
supervision equivalent to the fund's. Closed AIFs and traded companies are free of this. -/
def acquisitionOk221 (openAIF tradedShares : Bool) (sharesAcquired sharesTotal : Nat) (equivalentExternalAudit : Bool) : Bool :=
  !openAIF || tradedShares || (decide (sharesAcquired = sharesTotal) && equivalentExternalAudit)

/-- Source: DL 27/2023 [anexo] art. 221 n.º 4 (vigor 1900-01-01). With one or more such holdings, the notes to the accounts disclose all the
information on the companies that lets participants analyse the investment. -/
def notesOk221 (holdings : Nat) (fullInformationInNotes : Bool) : Bool := holdings == 0 || fullInformationInNotes

/-- Source: DL 27/2023 [anexo] art. 223 n.ºs 1 and 2 (vigor 1900-01-01). Derivatives a real-estate AIF may hold: for hedging, with underlying and
maturity matching its assets and liabilities; or another type the CMVM authorised on a reasoned request. -/
def derivativeAllowed223 (forHedging underlyingAndMaturityMatch otherTypeAuthorisedByCMVM : Bool) : Bool :=
  (forHedging && underlyingAndMaturityMatch) || otherTypeAuthorisedByCMVM

/-- Source: DL 27/2023 [anexo] art. 223 n.ºs 3 and 4 (vigor 1900-01-01). Limits: total exposure to the underlyings not above the net asset value;
for derivatives traded over the counter, exposure to each counterparty not above one third of the AIF's assets
("património"). -/
def exposureOk223 (nav patrimony underlyingExposure : Nat) (otcByCounterparty : List Nat) : Bool :=
  decide (underlyingExposure ≤ nav) && otcByCounterparty.all (fun e => decide (3 * e ≤ patrimony))

theorem sum_le_third (p : Nat) (l : List Nat) (h : ∀ e ∈ l, 3 * e ≤ p) : 3 * l.sum ≤ p * l.length := by
  induction l with
  | nil => simp
  | cons x t ih =>
    have h1 := h x (by simp)
    have h2 := ih (fun e he => h e (by simp [he]))
    simp only [List.sum_cons, List.length_cons, Nat.mul_add, Nat.mul_one] at *
    omega

/-- With assets equal to the net asset value, an AIF whose over-the-counter exposure reaches the ceiling of n.º 3 needs at
least three counterparties. -/
theorem three_counterparties (nav : Nat) (hn : 0 < nav) (l : List Nat) (hs : l.sum = nav)
    (h : exposureOk223 nav nav nav l = true) : 3 ≤ l.length := by
  have hl : ∀ e ∈ l, 3 * e ≤ nav := by simpa [exposureOk223] using h
  have := sum_le_third nav l hl
  rw [hs, Nat.mul_comm 3 nav] at this
  exact Nat.le_of_mul_le_mul_left this hn

inductive LiquidAsset
  | depositAvailableAtAnyTime
  | certificateOfDeposit
  | moneyMarketFundUnits                         -- money market or short-term money market funds
  | memberStateInstrument (residualMonths : Nat) -- issued or guaranteed by a Member State
  | otherAsset
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 224 n.ºs 1 and 2 (vigor 1900-01-01). What counts as liquidity, which a real-estate AIF may also hold. The
residual maturity under 12 months is read as qualifying only the instruments issued or guaranteed by a Member State.
`residualMonths` is the residual maturity rounded up to whole months less the last day, i.e. `11` covers everything
strictly under 12 months. -/
def isLiquidity224 : LiquidAsset → Bool
  | .memberStateInstrument m => decide (m < 12)
  | .otherAsset => false
  | _ => true

/-! ## Art. 227 — venture capital -/

/-- Source: DL 27/2023 [anexo] art. 227 n.º 1 (vigor 1900-01-01). Venture-capital investment: acquiring equity or debt instruments in companies
with high development potential, as a way to benefit from their appreciation. -/
def isVentureCapital227 (equityInstrument debtInstrument highPotential toBenefitFromAppreciation : Bool) : Bool :=
  (equityInstrument || debtInstrument) && highPotential && toBenefitFromAppreciation

/-- Source: DL 27/2023 [anexo] art. 227 n.º 2 (vigor 1900-01-01). The constitutive documents must state the holding period expressly when it is 12
years or more. The article sets no maximum. -/
def holdingPeriodOk227 (holdingMonths : Nat) (statedInDocuments : Bool) : Bool :=
  !decide (12 * 12 ≤ holdingMonths) || statedInDocuments

/-! ## Arts. 235 and 236 — mergers -/

/-- Home State of a fund; `0` is Portugal. -/
abbrev State := Nat
def PT : State := 0

/-- The three kinds of 235.º a). -/
inductive MergerKind
  | absorption          -- i) into an existing fund
  | newFund             -- ii) two or more into a fund they form
  | netAssetTransfer    -- iii) UCITS that go on existing until their liabilities are discharged
  deriving DecidableEq, Repr

/-- A merger. `merged`: home States of the absorbed funds; `absorbing`: that of the fund that receives; `absorbingIsNew`
when it is created for the purpose. -/
structure Merger where
  kind : MergerKind
  merged : List State
  absorbing : State
  absorbingIsNew : Bool
  allUCITS : Bool

/-- Source: DL 27/2023 [anexo] art. 235 a) (vigor 1900-01-01). Whether an operation has the shape of one of the three kinds. i) one or more
funds dissolved without liquidation, all assets and liabilities to an existing fund; ii) two or more, to a new fund they
form; iii) one or more UCITS that subsist until their liabilities are paid, net assets only, to another compartment of
the same UCITS, a fund set up for it, or another existing UCITS. -/
def isMerger235 (m : Merger) (dissolvedWithoutLiquidation allAssetsAndLiabilities : Bool)
    (subsistUntilLiabilitiesPaid netAssetsOnly : Bool) : Bool :=
  match m.kind with
  | .absorption => decide (1 ≤ m.merged.length) && !m.absorbingIsNew && dissolvedWithoutLiquidation && allAssetsAndLiabilities
  | .newFund => decide (2 ≤ m.merged.length) && m.absorbingIsNew && dissolvedWithoutLiquidation && allAssetsAndLiabilities
  | .netAssetTransfer => decide (1 ≤ m.merged.length) && m.allUCITS && subsistUntilLiabilitiesPaid && netAssetsOnly

/-- Source: DL 27/2023 [anexo] art. 235 a) i) and ii) (vigor 1900-01-01). Cash paid to a participant on top of the new units: only if the
merger plan provides for it, and at most 10 % of the net asset value "dessas unidades de participação", the units of the
absorbing fund attributed to him. -/
def cashOk235 (inMergerPlan : Bool) (unitsReceivedValue cash : Nat) : Bool :=
  cash == 0 || (inMergerPlan && decide (10 * cash ≤ unitsReceivedValue))

/-- The parallel cap of 244.º n.º 1 c): 10 % of the net asset value "das suas unidades de participação no OICVM incorporado",
the units he held before. -/
def cashOk244 (inMergerPlan : Bool) (unitsHeldValue cash : Nat) : Bool :=
  cash == 0 || (inMergerPlan && decide (10 * cash ≤ unitsHeldValue))

/-- FINDING. If the merger keeps the participant's value (units received + cash = units held), a cash payment provided for in
the plan passes 244.º n.º 1 c) and fails 235.º a) exactly when it lies above 1/11 and up to 1/10 of the old value. -/
theorem cash_caps_conflict_iff (held received cash : Nat) (hv : received + cash = held) :
    (cashOk244 true held cash = true ∧ cashOk235 true received cash = false) ↔ 10 * cash ≤ held ∧ held < 11 * cash := by
  by_cases h : cash = 0
  · subst h; simp [cashOk235, cashOk244]
  · simp [cashOk235, cashOk244, h]; omega

/-- For instance, 105 in cash and 995 in units for a holding of 1 100. -/
example : cashOk244 true 1100 105 = true ∧ cashOk235 true 995 105 = false := by decide

/-- Source: DL 27/2023 [anexo] art. 235 b) (vigor 1900-01-01). "Fusão nacional": kinds i) and ii) only, between funds constituted in
Portugal. -/
def isNational235 (m : Merger) : Bool :=
  m.kind != .netAssetTransfer && m.merged.all (· == PT) && m.absorbing == PT

/-- The funds that take part: the absorbed ones and, when it already exists, the absorbing one. -/
def Merger.parties (m : Merger) : List State := if m.absorbingIsNew then m.merged else m.absorbing :: m.merged

/-- Source: DL 27/2023 [anexo] art. 235 c) (vigor 1900-01-01). "Fusão transfronteiriça de OICVM": i) at least two of the UCITS are authorised in
different Member States; or ii) at least two UCITS of one State merge into a new UCITS of another. -/
def isCrossBorder235 (m : Merger) : Bool :=
  m.allUCITS &&
  (m.parties.any (fun a => m.parties.any (fun b => a != b)) ||
   (m.absorbingIsNew && m.merged.any (fun a => a != m.absorbing && decide (2 ≤ m.merged.countP (· == a)))))

/-- Source: DL 27/2023 [anexo] art. 236 n.º 2 (vigor 1900-01-01). Mergers the CMVM is the competent authority to authorise: national ones, and
cross-border ones where an absorbed UCITS is authorised in Portugal. -/
def cmvmCompetent236 (m : Merger) : Bool := isNational235 m || (isCrossBorder235 m && m.merged.contains PT)

/-- Nothing but Portuguese funds: no two parties come from different States. -/
theorem all_pt_not_crossborder (m : Merger) (h1 : ∀ s ∈ m.merged, s = PT) (h2 : m.absorbing = PT) :
    isCrossBorder235 m = false := by
  have hp : ∀ s ∈ m.parties, s = PT := by
    intro s hs; unfold Merger.parties at hs
    split at hs
    · exact h1 s hs
    · rcases List.mem_cons.mp hs with h | h
      · rw [h, h2]
      · exact h1 s h
  have a : m.parties.any (fun a => m.parties.any (fun b => a != b)) = false := by
    rw [List.any_eq_false]; intro x hx
    rw [List.any_eq_true]; rintro ⟨y, hy, hxy⟩
    simp [hp x hx, hp y hy] at hxy
  have b : m.merged.any (fun a => a != m.absorbing && decide (2 ≤ m.merged.countP (· == a))) = false := by
    rw [List.any_eq_false]; intro x hx
    simp [h1 x hx, h2]
  simp [isCrossBorder235, a, b]

/-- A merger of kind iii) in which every fund is Portuguese is neither national nor cross-border, so
236.º n.º 2 does not name it. Not a finding: 236.º n.º 1 c) (`ucits_needs_authorisation`) still
requires the CMVM's authorisation. -/
theorem domestic_iii_unclassified (m : Merger) (hk : m.kind = .netAssetTransfer) (h1 : ∀ s ∈ m.merged, s = PT)
    (h2 : m.absorbing = PT) :
    isNational235 m = false ∧ isCrossBorder235 m = false ∧ cmvmCompetent236 m = false := by
  have hc := all_pt_not_crossborder m h1 h2
  simp [cmvmCompetent236, isNational235, hk, hc]

/-- The same for the first case that iii) itself names, a transfer to "outro compartimento patrimonial autónomo do mesmo
OICVM": it has a single home State, so it can never be cross-border, whatever that State is. -/
theorem same_ucits_iii_unclassified (home : State) :
    let m : Merger := ⟨.netAssetTransfer, [home], home, false, true⟩
    isNational235 m = false ∧ isCrossBorder235 m = false := by
  simp [isNational235, isCrossBorder235, Merger.parties]

/-- A fund that takes part in a merger, division or conversion. -/
structure Participant where
  isUCITS : Bool
  privateSubscription : Bool
  /-- contractual form, or company managed by a third party ("societária heterogerido") -/
  contractualOrExternallyManaged : Bool
  onlyProfessionals : Bool
  deriving DecidableEq, Repr

/-- 236.º n.º 1 a): only private AIFs in contractual or externally managed corporate form. -/
def caseA236 (l : List Participant) : Bool :=
  l.all (fun p => !p.isUCITS && p.privateSubscription && p.contractualOrExternallyManaged)

/-- 236.º n.º 1 b): only AIFs aimed exclusively at professional investors. -/
def caseB236 (l : List Participant) : Bool := l.all (fun p => !p.isUCITS && p.onlyProfessionals)

inductive Step236
  | priorCommunication
  | laterCommunication (days : Nat)   -- from the day the operation takes effect
  | priorAuthorisation
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 236 n.º 1 (vigor 1900-01-01). What a merger, division or conversion is subject to. a) prior communication;
b) communication within 15 days of taking effect; c) prior authorisation "nos restantes casos". All the limbs that apply
are listed, as the article sets no order between a) and b). -/
def steps236 (l : List Participant) : List Step236 :=
  let ab := (if caseA236 l then [Step236.priorCommunication] else []) ++
            (if caseB236 l then [Step236.laterCommunication 15] else [])
  if ab.isEmpty then [.priorAuthorisation] else ab

/-- FINDING. When every fund is private, contractual (or externally managed) and aimed only at professionals, both a) and b)
apply: one wants the CMVM told before, the other lets it be told up to 15 days after. -/
theorem private_professional_overlap (l : List Participant)
    (h : ∀ p ∈ l, p = ⟨false, true, true, true⟩) :
    steps236 l = [.priorCommunication, .laterCommunication 15] := by
  have a : caseA236 l = true := by
    simp only [caseA236, List.all_eq_true]; intro p hp; simp [h p hp]
  have b : caseB236 l = true := by
    simp only [caseB236, List.all_eq_true]; intro p hp; simp [h p hp]
  simp [steps236, a, b]

/-- A UCITS among the participants always means prior authorisation, so the kind iii) mergers above do need one. -/
theorem ucits_needs_authorisation (l : List Participant) (p : Participant) (hp : p ∈ l) (hu : p.isUCITS = true) :
    steps236 l = [.priorAuthorisation] := by
  have a : caseA236 l = false := by
    rw [caseA236, List.all_eq_false]; exact ⟨p, hp, by simp [hu]⟩
  have b : caseB236 l = false := by
    rw [caseB236, List.all_eq_false]; exact ⟨p, hp, by simp [hu]⟩
  simp [steps236, a, b]

/-- Source: DL 27/2023 [anexo] art. 236 n.ºs 3 to 5 (vigor 1900-01-01). Operations allowed in principle. A UCITS cannot become an AIF, in whole or in
part, by merger, division or conversion (n.º 3); an AIF constituted in Portugal cannot merge with a fund not authorised
in Portugal (n.º 4); having the same manager or different ones is indifferent (n.º 5). -/
def operationAllowed236 (ucitsTakesPart turnsIntoAIF isMergerOp portugueseAIFTakesPart allAuthorisedInPortugal
    _sameManager : Bool) : Bool :=
  !(ucitsTakesPart && turnsIntoAIF) && !(isMergerOp && portugueseAIFTakesPart && !allAuthorisedInPortugal)

/-! ## Properties across the marketing articles -/

/-- FINDING. A feeder AIF of another Member State whose master fails exactly one of the two tests (a Union AIF under a
non-Union manager, or the reverse). Under a national manager and for professional investors it falls within 154.º, where
the CMVM must refuse it, and it is not among the feeders of 157.º n.º 1. -/
theorem mixed_feeder_no_route (x : Master) (hx : x.unionFund ≠ x.unionManager) (a b r : Bool) :
    let f : AIF := ⟨.otherMemberState, some x⟩
    inScope154 .national f true = true ∧ refuse154 a b f = true ∧ mayMarket157 .national f true true r = false := by
  obtain ⟨u, v⟩ := x
  cases u <;> cases v <;> simp at hx <;>
    simp [inScope154, refuse154, masterRefusal, mayMarket157, euLiteral]

/-- A feeder whose master fails both tests is refused by 154.º n.º 3 c) but allowed by 157.º n.º 1; the communication of 157.º
n.ºs 4 and 5 does not mention it. -/
theorem outside_feeder_157 (a b : Bool) :
    let f : AIF := ⟨.otherMemberState, some ⟨false, false⟩⟩
    refuse154 a b f = true ∧ mayMarket157 .national f true true true = true ∧ procedure157 f = false := by
  simp [refuse154, masterRefusal, mayMarket157, euLiteral, procedure157]

/-- A national manager may market a Portuguese AIF in another Member State (162.º), but the withdrawal rules of 163.º reach it
only if "OIA da União Europeia" is taken in the wider sense. -/
theorem withdrawal_scope_readings (x : Option Master) :
    let f : AIF := ⟨.portugal, x⟩
    inScope162 .national f true = true ∧ inScope163 euLiteral .national f = false ∧
    inScope163 euBroad .national f = true := by
  simp [inScope162, inScope163, euLiteral, euBroad]

/-- The two readings of 163.º n.º 6 differ only for similar strategies outside the State left, and there the literal one bars
them during the whole period. -/
theorem cooling_off_readings (w d : Date) (a : Activity) :
    barred163 true w d a ≠ barred163 false w d a ↔
      a = .developSimilarStrategy false ∧ w ≤ d ∧ d ≤ Civil.GeralObrigacoes.addMonths w 36 := by
  cases a <;> rename_i here <;> cases here <;> simp [barred163]

/-- For any period and calendar, continuous counting never ends after counting under the CPA. So a tacit authorisation
(161.º n.º 8) comes no later on the Código Civil reading. `hA`: an open day always exists within the search window. -/
theorem cc_never_after_cpa (C : Cal) (hA : Adequate C.opn) (s n : Nat) : endDays .cc C s n ≤ endDays .cpa C s n := by
  have hge := cpa_ge_cont C s n
  have he : ccEff n ≤ n := by unfold ccEff; split <;> (try split) <;> omega
  have hopen : C.opn (cpaEnd C false s n) = true := by
    obtain ⟨z, h1, h2, h3⟩ := hA (addC C.biz s n)
    rcases firstFrom_hit C.opn W (addC C.biz s n) with h | h
    · simpa [cpaEnd, roll] using h
    · have hz := firstFrom_le_of C.opn W _ z (Nat.le_of_lt h1) h3
      have : z = addC C.biz s n + W := by omega
      simp only [cpaEnd, roll, Bool.false_eq_true, ↓reduceIte, h]
      rw [← this]; exact h3
  have hcc : ccOpen C (cpaEnd C false s n) = true := by
    have hb := opn_sub_biz C _ hopen
    simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hb
    have : wd (cpaEnd C false s n) ≠ 6 := by omega
    simp [ccOpen, isSun, this, hb.2]
  exact firstFrom_le_of (ccOpen C) W _ _
    (by have : endDays .cpa C s n = cpaEnd C false s n := rfl
        omega) hcc

/-- 151.º n.ºs 5 and 6, 162.º n.ºs 8 and 9: a letter or file change announced exactly one month ahead on any day of 2027. The
15 business days the CMVM has to oppose it end before the change, with the national holidays.

The change is put on the day `addMonths` gives, never later than the first one `oneMonthAhead`
accepts. They differ at the end of a month: announced on 31 January 2027, the theorem uses 28
February, and `oneMonthAhead` accepts only from 1 March. -/
theorem opposition_fits_in_notice_2027 :
    starts2027.all (fun s => decide (endBusiness pt s 15 <
      (Civil.GeralObrigacoes.addMonths (Date.ofDays s) 1).toDays)) = true := by
  decide +kernel

end Law.Acts.DL_27_2023.P002
