import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Lei n.º 5/2002 (measures against organised and economic-financial crime) — batch 007

Articles formalized (context `corpo`): 3, 4, 6-A, 6-B, 7, 8, 9, 12, 13, 14, 16. Nothing triaged.

## Modelling choices and readings
* Day periods (art. 3 n.º 2, art. 8 n.º 2, art. 9 n.º 4, art. 12 n.º 3, art. 16) are calendar days counted on
  `Date.toDays`; the act does not say whether they are working days or how the starting day counts (reading:
  the period ends on `trigger + k`). Hour periods (art. 4 n.º 1, 5) run on a `Nat` hour clock.
* Year windows (art. 6-A n.º 7, 8, art. 7 n.º 2 b) c), art. 9 n.º 3 b)) use `addYears` (CC art. 279 c), reused).
  "Nos cinco anos anteriores ou posteriores à prática do crime" (art. 6-A n.º 7) is read as the closed window
  `[crime − 5 years, crime + 5 years]`, written as `entry + 5y ≥ crime ∧ entry ≤ crime + 5y`.
* Judgments ("relevantes", "fundadas suspeitas", "grande interesse para a descoberta da verdade", "resultem
  comprovadamente de atividade criminosa", "justa causa", membership in the art. 1 catalogue) are `Bool` inputs.
* Penalty frames: prison in months (four years = 48 months); art. 13 multa only has the lower bound 60 days stated
  here (the general maximum of the Código Penal was not read and is not encoded).
* Money in cents. Art. 14 n.º 2 doubles both limits, n.º 3 halves the maximum; all limits are even, so exact.
  Art. 6-B threshold: CP art. 202 b) "valor consideravelmente elevado" = more than 200 UC at the time of the
  facts (defined locally with its own Source line); UC is a parameter.
* Art. 12: the declared value is reduced against arresto and caução; the amount still owed after caução is
  `max 0 (value − caução)`; voluntary payment within 10 days of trânsito extinguishes the arresto, otherwise the
  arrested assets are forfeited, and if they fall short and other assets exist the MP brings execution.

## Findings
None.

## Notes
* Art. 6-A n.º 1 b) is a special case of a): b) adds the organisation requirement to the very same conditions
  (`orgCase_implies_general`), so b) never widens the perda alargada and n.º 9's reference to "a insubsistência
  dos requisitos previstos na alínea b)" has no effect on whether n.º 1 applies. Redundancy, not a finding.
* Art. 14: doubling (n.º 2) and halving the maximum (n.º 3) commute (`coima_order_irrelevant`); a negligent
  reiterated infraction keeps the base maximum of 750 000 € but has the doubled minimum of 1 500 €.
* Art. 6-B n.º 2 applies n.os 3 to 6 and 8 of art. 6-A but not n.º 7 (five-year window); recorded as written.
* Art. 6-B, unlike art. 6-A and 7, does not require a conviction, only instituted proceedings.

## Left out
Art. 3 n.º 1, 4, 5, 6 and art. 4 n.º 3 (who requests, return/destruction of documents, BdP dissemination,
central contact entity, content of the despacho) and art. 14 n.º 4 (competence): organisational, nothing decidable
beyond what is encoded.
-/

namespace Law.Acts.Lei_5_2002.P007

open Law
open Law.Civil.GeralObrigacoes (addYears)

/-! ## Art. 3 — Requests to credit, financial, payment and e-money institutions -/

/-- Kind of element requested. -/
inductive ElementKind | computerised | supportingDocOrNonComputerised
  deriving DecidableEq, Repr

/-- Source: Lei 5/2002 [corpo] art. 3 n.º 2 (vigor 2012-11-08). Days to supply: 5 for computerised information;
30 for supporting documents and non-computerised information, halved to 15 when there are detained or imprisoned
arguidos. -/
def supplyDays (k : ElementKind) (detainedArguidos : Bool) : Nat :=
  match k with
  | .computerised => 5
  | .supportingDocOrNonComputerised => if detainedArguidos then 30 / 2 else 30

/-- Source: Lei 5/2002 [corpo] art. 3 n.º 2 (vigor 2012-11-08). Last day to supply the requested elements. -/
def supplyDeadline (request : Date) (k : ElementKind) (detainedArguidos : Bool) : Date :=
  request.addDays (supplyDays k detainedArguidos)

/-- Source: Lei 5/2002 [corpo] art. 3 n.º 3 (vigor 2012-11-08). Seizure of the documents by the judicial
authority directing the case is triggered by non-compliance within the period or founded suspicion of concealment;
in the inquérito phase it needs the juiz de instrução's authorisation. -/
def seizureAllowed (request : Date) (k : ElementKind) (detainedArguidos : Bool)
    (complianceDate : Option Date) (foundedSuspicionConcealment : Bool)
    (inInquerito : Bool) (jicAuthorised : Bool) : Bool :=
  let late := match complianceDate with
    | none => true
    | some c => decide (supplyDeadline request k detainedArguidos < c)
  (late || foundedSuspicionConcealment) && (!inInquerito || jicAuthorised)

/-- The computerised deadline is always the shortest: even halved, the paper deadline is three times longer. -/
theorem computerised_shortest (d : Bool) (k : ElementKind) :
    supplyDays .computerised d ≤ supplyDays k d := by
  cases k <;> cases d <;> decide

/-- Without a JIC authorisation nothing can be seized in the inquérito phase, whatever the delay. -/
theorem no_seizure_in_inquerito_without_jic (r : Date) (k : ElementKind) (d : Bool) (c : Option Date) (s : Bool) :
    seizureAllowed r k d c s true false = false := by
  simp [seizureAllowed]

/-! ## Art. 4 — Control of bank and payment accounts -/

/-- Source: Lei 5/2002 [corpo] art. 4 n.º 2 (vigor 2012-11-08). Account control requires a judge's despacho,
granted when it is of great interest for the discovery of the truth. -/
def controlLawful (judgeDespacho greatInterestForTruth : Bool) : Bool :=
  judgeDespacho && greatInterestForTruth

/-- Source: Lei 5/2002 [corpo] art. 4 n.º 1 (vigor 2012-11-08). Under account control, a movement at hour `m`
must be communicated by the institution within the following twenty-four hours. -/
def movementReportedInTime (movementHour reportHour : Nat) : Bool :=
  movementHour ≤ reportHour && reportHour ≤ movementHour + 24

/-- Source: Lei 5/2002 [corpo] art. 4 n.º 4 (vigor 2012-11-08). The despacho may also suspend specified movements
only when necessary to prevent a money-laundering crime. -/
def suspensionMayBeOrdered (inDespacho necessaryToPreventLaundering : Bool) : Bool :=
  inDespacho && necessaryToPreventLaundering

/-- Source: Lei 5/2002 [corpo] art. 4 n.º 5 (vigor 2012-11-08). The suspension ordered at hour `s` lapses unless
confirmed by a judicial authority within forty-eight hours; returns whether it is still in force at hour `now`. -/
def suspensionInForce (s now : Nat) (confirmationHour : Option Nat) : Bool :=
  match confirmationHour with
  | some c => decide (s ≤ c ∧ c ≤ s + 48) || now ≤ s + 48
  | none => now ≤ s + 48

/-- An unconfirmed suspension never survives past 48 hours. -/
theorem unconfirmed_lapses (s now : Nat) (h : s + 48 < now) : suspensionInForce s now none = false := by
  simp [suspensionInForce]; omega

/-! ## Art. 6-A — Perda alargada -/

/-- Inputs about the crime for which there is a conviction. -/
structure ExtendedCrime where
  inArt1n5Catalogue : Bool
  maxPrisonMonths : Nat
  canGenerateEconomicBenefit : Bool
  withinCriminalOrganisation : Bool

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 1 a) (vigor 1900-01-01). Crime punishable with prison of four years
or more and capable of generating, directly or indirectly, an economic benefit. -/
def generalCase (c : ExtendedCrime) : Bool :=
  c.inArt1n5Catalogue && decide (48 ≤ c.maxPrisonMonths) && c.canGenerateEconomicBenefit

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 1 b) (vigor 1900-01-01). Same, committed within a criminal
organisation. -/
def orgCase (c : ExtendedCrime) : Bool :=
  c.inArt1n5Catalogue && c.withinCriminalOrganisation && decide (48 ≤ c.maxPrisonMonths) &&
    c.canGenerateEconomicBenefit

/-- Facts about an association. -/
structure Association where
  members : Nat
  structured : Bool
  durable : Bool
  concerted : Bool
  aimsCrimesPrisonMonthsAtLeast : Nat
  aimsMaterialBenefit : Bool

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 2 (vigor 1900-01-01). Criminal organisation: structured association
of more than two persons, durable, acting in concert, aiming at crimes punishable with four years or more of
prison, to obtain material benefits. -/
def isCriminalOrganisation (a : Association) : Bool :=
  a.structured && decide (2 < a.members) && a.durable && a.concerted &&
    decide (48 ≤ a.aimsCrimesPrisonMonthsAtLeast) && a.aimsMaterialBenefit

/-- An income item of the arguido. -/
structure Income where
  amount : Cents
  fromActivityTypifiedAsCrime : Bool
  declaredForTax : Bool

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 5 (vigor 1900-01-01). Lawful income for the disproportion test of
n.º 4 a): all income from activities not typified as crime, even if not declared for tax purposes. -/
def lawfulIncome : List Income → Cents
  | [] => 0
  | i :: is => (if i.fromActivityTypifiedAsCrime then 0 else i.amount) + lawfulIncome is

/-- Tax declaration status never changes the lawful income (n.º 5). -/
theorem lawfulIncome_ignores_declaration (is : List Income) :
    lawfulIncome is = lawfulIncome (is.map fun i => { i with declaredForTax := true }) := by
  induction is with
  | nil => rfl
  | cons i is ih => simp [lawfulIncome, ih]

/-- An asset held by the agent. -/
structure HeldAsset where
  entered : Date
  provenFromCriminalActivity : Bool   -- n.º 3, 4, 6: judgment on admissible facts only

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 7 (vigor 1900-01-01). The asset entered the agent's disposal within
the five years before or after the crime. -/
def inFiveYearWindow (crime entered : Date) : Bool :=
  decide (crime ≤ addYears entered 5) && decide (entered ≤ addYears crime 5)

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 8 (vigor 1900-01-01). Excluded when the agent has held the asset for
20 years or more at the date of acquiring the procedural position of pessoa afetada. -/
def heldTwentyYears (entered becameAffected : Date) : Bool :=
  decide (addYears entered 20 ≤ becameAffected)

/-- Source: Lei 5/2002 [corpo] art. 6-A n.º 1 (vigor 1900-01-01). On request of the MP and conviction, an asset
is forfeited when the crime meets a) or b), it is proven to derive from criminal activity, it falls within the
n.º 7 window and is not excluded by n.º 8. -/
def extendedForfeiture (mpRequest convicted : Bool) (c : ExtendedCrime) (crimeDate becameAffected : Date)
    (a : HeldAsset) : Bool :=
  mpRequest && convicted && (generalCase c || orgCase c) && a.provenFromCriminalActivity &&
    inFiveYearWindow crimeDate a.entered && !heldTwentyYears a.entered becameAffected

/-- N.º 1 b) is contained in a): it never adds a case. -/
theorem orgCase_implies_general (c : ExtendedCrime) : orgCase c = true → generalCase c = true := by
  simp [orgCase, generalCase]; intros; simp_all

/-- Hence the forfeiture condition is the same with or without alínea b). -/
theorem orgCase_redundant (c : ExtendedCrime) : (generalCase c || orgCase c) = generalCase c := by
  cases h : orgCase c
  · simp
  · simp [orgCase_implies_general c h]

/-- A two-person association is never a criminal organisation under n.º 2. -/
theorem two_members_not_org (a : Association) (h : a.members ≤ 2) : isCriminalOrganisation a = false := by
  simp [isCriminalOrganisation]; intros; omega

/-! ## Art. 6-B — Forfeiture of seized assets -/

/-- Source: DL 48/1995 [corpo] art. 202 b) (vigor 1900-01-01). "Valor consideravelmente elevado": more than 200
unidades de conta at the time of the facts. -/
def consideravelmenteElevado (ucAtFact value : Cents) : Bool := decide (200 * ucAtFact < value)

/-- Source: Lei 5/2002 [corpo] art. 6-B n.º 1 (vigor 1900-01-01). With proceedings instituted for an art. 1
n.º 5 crime punishable with four years or more, and when forfeiture under CP arts. 110 / 112-B or Lei 5/2002
arts. 6-A / 7 cannot take place, seized assets of considerably high value proven to derive from criminal activity
are forfeited. N.º 2 imports art. 6-A n.os 3 to 6 (proof, given as the Bool) and n.º 8 (20-year exclusion). -/
def seizedForfeiture (proceedingsInstituted inArt1n5Catalogue : Bool) (maxPrisonMonths : Nat)
    (otherForfeiturePossible : Bool) (seized : Bool) (ucAtFact value : Cents)
    (provenFromCriminalActivity : Bool) (entered becameAffected : Date) : Bool :=
  proceedingsInstituted && inArt1n5Catalogue && decide (48 ≤ maxPrisonMonths) && !otherForfeiturePossible &&
    seized && consideravelmenteElevado ucAtFact value && provenFromCriminalActivity &&
    !heldTwentyYears entered becameAffected

/-- Art. 6-B is subsidiary: it never applies when another forfeiture can take place. -/
theorem seized_subsidiary (p c : Bool) (m : Nat) (s : Bool) (uc v : Cents) (pr : Bool) (e b : Date) :
    seizedForfeiture p c m true s uc v pr e b = false := by
  simp [seizedForfeiture]

/-- An asset worth exactly 200 UC is not of considerably high value. -/
theorem exactly_200uc_excluded (uc : Cents) : consideravelmenteElevado uc (200 * uc) = false := by
  simp [consideravelmenteElevado]

/-! ## Art. 7 — Incongruent value -/

/-- Source: Lei 5/2002 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Presumed criminal advantage: the difference
between the arguido's patrimony and the patrimony congruent with lawful income (zero if negative). -/
def incongruentValue (patrimony congruent : Cents) : Cents :=
  max 0 (patrimony - congruent)

/-- How an asset relates to the arguido. -/
inductive AssetLink
  | heldOrControlled (from_ : Date)        -- a): owned, or dominated and enjoyed, at or after arguido status
  | transferredFreeOrNominal (on : Date)   -- b): to third parties for free or nominal consideration
  | received (on : Date)                   -- c): received, even if its destination is unknown
  deriving Repr

/-- Source: Lei 5/2002 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Whether an asset is part of the arguido's
patrimony: a) held at the date of constitution as arguido or later; b) gratuitously or nominally transferred, or
c) received, in the five years before constitution as arguido. -/
def inPatrimony (arguidoDate : Date) : AssetLink → Bool
  | .heldOrControlled _ => true
  | .transferredFreeOrNominal t => decide (arguidoDate ≤ addYears t 5) && decide (t ≤ arguidoDate)
  | .received t => decide (arguidoDate ≤ addYears t 5) && decide (t ≤ arguidoDate)

/-- Source: Lei 5/2002 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Interest, profits and other benefits from assets
in the conditions of CP art. 111 are always criminal advantages (no rebuttal). -/
def alwaysAdvantage (fromArt111Asset : Bool) : Bool := fromArt111Asset

theorem incongruent_nonneg (p c : Cents) : 0 ≤ incongruentValue p c := by
  unfold incongruentValue Cents at *; omega

theorem incongruent_monotone (p p' c : Cents) (h : p ≤ p') :
    incongruentValue p c ≤ incongruentValue p' c := by
  unfold incongruentValue Cents at *; omega

/-! ## Art. 8 — Liquidation by the MP -/

/-- Source: Lei 5/2002 [corpo] art. 8 n.os 1 to 3 (vigor 1900-01-01). The liquidation (or its alteration on
supervening knowledge of inexactness) is in time if made in the accusation or, failing that, up to the 30th day
before the date set for the first trial hearing. -/
def liquidationInTime (inAccusation : Bool) (filed firstHearing : Date) : Bool :=
  inAccusation || decide (filed.toDays + 30 ≤ firstHearing.toDays)

/-- Source: Lei 5/2002 [corpo] art. 8 n.º 3 (vigor 1900-01-01). An alteration needs supervening knowledge of
inexactness and must respect the n.º 2 deadline. -/
def alterationAllowed (supervening : Bool) (filed firstHearing : Date) : Bool :=
  supervening && decide (filed.toDays + 30 ≤ firstHearing.toDays)

/-! ## Art. 9 — Proof -/

/-- Source: Lei 5/2002 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The art. 7 presumption is rebutted if the assets
come from lawful income, were held by the arguido for at least five years at constitution as arguido, or were
acquired with income earned in that period. -/
def presumptionRebutted (fromLawfulIncome : Bool) (heldSince arguidoDate : Date)
    (acquiredWithIncomeOfThatPeriod : Bool) : Bool :=
  fromLawfulIncome || decide (addYears heldSince 5 ≤ arguidoDate) || acquiredWithIncomeOfThatPeriod

/-- Source: Lei 5/2002 [corpo] art. 9 n.os 4 and 5 (vigor 1900-01-01). Last day for the defence (with which the
proof is offered): with the contestação if the liquidation was in the accusation (`none` here: the CPP period is not
encoded); otherwise 20 days from notification of the liquidation. -/
def defenceDeadline (liquidationInAccusation : Bool) (notified : Date) : Option Date :=
  if liquidationInAccusation then none else some (notified.addDays 20)

/-! ## Art. 12 — Declaration of forfeiture -/

/-- Source: Lei 5/2002 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Arresto and caução are reduced to the declared
value when they exceed it. -/
def reduced (securedValue declared : Cents) : Cents := min securedValue declared

/-- Source: Lei 5/2002 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Amount the arguido may still pay voluntarily: the
declared value, or what remains after an insufficient caução. -/
def remainingDue (declared caucao : Cents) : Cents := max 0 (declared - caucao)

/-- Outcome of art. 12 n.os 3 to 5. -/
inductive Outcome
  | coveredByCaucao
  | arrestoExtinguishedByPayment
  | arrestedAssetsForfeited (executionForRest : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 5/2002 [corpo] art. 12 n.os 3 to 5 (vigor 1900-01-01). If the caução does not cover the value, a
full voluntary payment within 10 days of trânsito em julgado extinguishes the arresto; otherwise the arrested assets
are forfeited, and if they are absent or insufficient and other assets exist the MP brings execution. -/
def outcome (declared caucao arrested paid : Cents) (finalJudgment paymentDate : Date)
    (otherAssetsAvailable : Bool) : Outcome :=
  if remainingDue declared caucao = 0 then .coveredByCaucao
  else if remainingDue declared caucao ≤ paid ∧ paymentDate.toDays ≤ finalJudgment.toDays + 10 then
    .arrestoExtinguishedByPayment
  else .arrestedAssetsForfeited (decide (reduced arrested declared < remainingDue declared caucao) &&
    otherAssetsAvailable)

/-- The reduced security never exceeds the declared value. -/
theorem reduced_le_declared (s d : Cents) : reduced s d ≤ d := by
  unfold reduced Cents at *; omega

/-! ## Art. 13 — False information -/

/-- A criminal sanction. -/
inductive Sanction | prisonMonths (n : Nat) | fineDays (n : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 5/2002 [corpo] art. 13 n.os 1 and 2 (vigor 2012-11-08). Frame for false or distorted information
(n.º 1, by officers, employees, service providers of the institutions or tax officials) and for unjustified refusal
or obstruction of seizure (n.º 2, anyone): prison from 6 months to 3 years or a fine of at least 60 days. -/
def art13Offence (falseInfoByCoveredPerson refusalWithoutJustCause : Bool) : Bool :=
  falseInfoByCoveredPerson || refusalWithoutJustCause

/-- Source: Lei 5/2002 [corpo] art. 13 n.º 1 (vigor 2012-11-08). Whether a sanction is within the frame. -/
def art13InFrame : Sanction → Bool
  | .prisonMonths n => 6 ≤ n && n ≤ 36
  | .fineDays n => 60 ≤ n

/-! ## Art. 14 — Contraordenações -/

/-- Source: Lei 5/2002 [corpo] art. 14 n.º 1 (vigor 2022-01-30). Base coima frame, in cents: 750 € to
750 000 €. -/
def baseFrame : Cents × Cents := (75000, 75000000)

/-- Source: Lei 5/2002 [corpo] art. 14 n.os 1 to 3 (vigor 2022-01-30). Coima frame for breach of chapter II duties
by the institutions: limits doubled if reiterated; maximum halved if negligent. -/
def coimaFrame (reiterated negligent : Bool) : Cents × Cents :=
  let (lo, hi) := baseFrame
  let (lo, hi) := if reiterated then (2 * lo, 2 * hi) else (lo, hi)
  (lo, if negligent then hi / 2 else hi)

/-- Alternative order (halve first, then double): same frame. -/
def coimaFrameHalveFirst (reiterated negligent : Bool) : Cents × Cents :=
  let (lo, hi) := baseFrame
  let hi := if negligent then hi / 2 else hi
  if reiterated then (2 * lo, 2 * hi) else (lo, hi)

theorem coima_order_irrelevant (r n : Bool) : coimaFrame r n = coimaFrameHalveFirst r n := by
  cases r <;> cases n <;> decide

/-- The frame is never empty, and the reiterated negligent case keeps the base maximum. -/
theorem coima_frame_nonempty (r n : Bool) : (coimaFrame r n).1 ≤ (coimaFrame r n).2 := by
  cases r <;> cases n <;> decide

theorem reiterated_negligent_frame : coimaFrame true true = (150000, 75000000) := by decide

/-! ## Art. 16 — Entry into force -/

/-- Source: Lei 5/2002 [corpo] art. 16 (vigor 1900-01-01). In force 30 days after publication (DR of
2002-01-11, as shown by the DB header). -/
def entryIntoForce (publication : Date) : Date := publication.addDays 30

theorem entry_2002 : entryIntoForce ⟨2002, 1, 11⟩ = ⟨2002, 2, 10⟩ := by decide

end Law.Acts.Lei_5_2002.P007
