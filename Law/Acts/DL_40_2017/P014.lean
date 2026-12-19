import Law.Common

/-!
# DL 40/2017 (aquaculture licensing): transitional rules, arts. 46 and 46-A

## Articles formalized
* 46 (norma transitória): temporal scope of the new TAA procedures (n.º 1), caducidade of the old installation
  authorisation and exploitation licence when the water/maritime-space title is extinguished (n.º 2), survival of
  those acts until their term while the title stays valid (n.º 3), the DGRM notification (30 days) and the holder's
  answer (10 days) for pending conversions into concessions (n.º 4).
* 46-A (verification procedure): the four cumulative conditions (n.º 1), the 240-day verification period (n.º 2),
  the 10-day request for inclusion (n.º 4), the 5-day decision and TAA issue (n.º 5), 10-year validity and the
  renewal window of up to 12 months before the term with a right of preference (n.º 6), caução (n.º 7), and
  relocation with suspended licence for holders stopped on public-health grounds (n.º 8).

## Modelling choices and readings
* Dates are abstract day numbers (`Nat`); the statute does not say whether the periods are counted in business days
  (CPA) or calendar days, so `deadline start k = start + k` is a plain offset and the counting rule is left out.
  The entry-into-force date of the decree-law is a parameter (not read from the DB here).
* 46 n.º 1: "após a data da sua entrada em vigor" is read strictly (a procedure started on that very day is not
  covered); `startsOnEntry_not_covered` makes that edge explicit.
* 46 n.º 4: the holder's 10 days are counted from the DGRM notification (the text does not name the trigger).
* 46-A n.º 1 rescues, under conditions, the very acts whose caducidade art. 46 n.º 2 declares. It is read as a
  special exception to n.º 2 (`keptValid`), not as a conflict.
* 46-A n.º 1 d) "decisão de interdição para a atividade aquícola" and n.º 8 "impedidos ... por motivos de saúde
  pública" are separate inputs. If the public-health stop is itself such an interdiction, n.º 8 holders always fail
  n.º 1 (`healthStop_fails_conditions`): n.º 8 is then their only route, not an overlap.
* 46-A n.º 6: "com uma antecedência de até 12 meses" is read as: the renewal procedure must start within the last
  12 months before the term (months counted from the TAA issue; 10 years = 120 months).
* Judgment facts (correct use of the area, good environmental state) are `Bool` inputs.

## Findings
None.

## Notes
* 46 n.º 1 has a DB/drafting slip ("cujo procedimento de inicie") with no effect.
* 46-A n.º 3 (publication of the list by edital, with a response period it leaves to the list) and n.º 7 (caução
  "conforme disposto no artigo 22.º") only point elsewhere; n.º 7 is kept as an obligation flag.
-/

namespace Law.Acts.DL_40_2017.P014

/-- A deadline of `k` days counted from day `start` (plain offset; counting rule not stated). -/
def deadline (start k : Nat) : Nat := start + k

/-! ## Article 46 -/

/-- Source: DL 40/2017 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The new TAA procedures apply only to
processes whose procedure starts after the decree-law's entry into force. -/
def newProcedureApplies (entryIntoForce procStart : Nat) : Bool := entryIntoForce < procStart

theorem startsOnEntry_not_covered (e : Nat) : newProcedureApplies e e = false := by
  simp [newProcedureApplies]

/-- Status of an installation authorisation / exploitation licence issued under the previous legislation. -/
inductive OldLicenceStatus where
  | lapsed       -- caducidade (art. 46 n.º 2)
  | validToTerm  -- valid until the end of its own term (art. 46 n.º 3)
  | expired      -- its own term has passed
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 46 n.º 2 e 3 (vigor 1900-01-01). Extinction of the water-resource or
maritime-space title makes the old authorisation and licence lapse; while the title stays valid, they remain
valid until their own term. -/
def oldLicenceStatus (titleExtinguished : Bool) (today licenceTerm : Nat) : OldLicenceStatus :=
  if titleExtinguished then .lapsed
  else if today ≤ licenceTerm then .validToTerm
  else .expired

/-- Source: DL 40/2017 [decreto] art. 46 n.º 4 (vigor 1900-01-01). The DGRM must notify, within 30 days of
entry into force, the holders of private-use licences of national maritime space who asked (DL 38/2015 art. 102
n.os 3 e 4) for conversion into a concession. -/
def dgrmNotificationDeadline (entryIntoForce : Nat) : Nat := deadline entryIntoForce 30

/-- Source: DL 40/2017 [decreto] art. 46 n.º 4 (vigor 1900-01-01). The notified holder has 10 days (from the
notification) to say whether it starts the TAA procedure or withdraws the conversion request. -/
def holderAnswerDeadline (notifiedOn : Nat) : Nat := deadline notifiedOn 10

/-- Source: DL 40/2017 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Whether a holder's answer is timely. -/
def answerTimely (notifiedOn answeredOn : Nat) : Bool := answeredOn ≤ holderAnswerDeadline notifiedOn

/-- If DGRM notifies on time, every answer is due at most 40 days after entry into force. -/
theorem answer_within_40 (e n : Nat) (h : n ≤ dgrmNotificationDeadline e) :
    holderAnswerDeadline n ≤ e + 40 := by
  simp only [holderAnswerDeadline, dgrmNotificationDeadline, deadline] at *; omega

/-! ## Article 46-A -/

/-- The facts n.º 1 asks about a holder whose title was extinguished. -/
structure HolderFacts where
  productionRecordLastTwoYears : Bool  -- a) registo de produção (art. 32.º) delivered in the last two years
  waterFeesPaid : Bool                 -- b) taxas de recursos hídricos (art. 24.º) paid
  areaUsedCorrectly : Bool             -- c) limits, management and good environmental state (judgment)
  areaInterdicted : Bool               -- d) area subject to an interdiction decision for aquaculture
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 1 (vigor 1900-01-01). The four cumulative conditions. -/
def meetsConditions (f : HolderFacts) : Bool :=
  f.productionRecordLastTwoYears && f.waterFeesPaid && f.areaUsedCorrectly && !f.areaInterdicted

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 1 (vigor 1900-01-01). Exception to art. 46 n.º 2: the
authorisation and licence of an establishment whose title was extinguished stay valid when the holder meets
the n.º 1 conditions. -/
def keptValid (titleExtinguished : Bool) (f : HolderFacts) : Bool :=
  titleExtinguished && meetsConditions f

/-- Failing any one condition defeats the exception. -/
theorem any_failure_defeats (f : HolderFacts)
    (h : f.productionRecordLastTwoYears = false ∨ f.waterFeesPaid = false ∨
         f.areaUsedCorrectly = false ∨ f.areaInterdicted = true) :
    meetsConditions f = false := by
  cases f; simp only [meetsConditions] at *; rcases h with h | h | h | h <;> simp [h]

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 2 (vigor 1900-01-01). The coordinating entity has 240 days to
verify the conditions and draw up the list of compliant holders. -/
def verificationDeadline (start : Nat) : Nat := deadline start 240

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 4 (vigor 1900-01-01). Holders of private water-use titles for
aquaculture in transitional waters covered by DL 46/2016 who are left off the list may ask for inclusion, with
grounds, within 10 days. -/
def mayRequestInclusion (coveredByDL46_2016 onList : Bool) (editalDay requestDay : Nat) : Bool :=
  coveredByDL46_2016 && !onList && requestDay ≤ deadline editalDay 10

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 5 (vigor 1900-01-01). Once the n.º 1 requirements are proven,
the decision is due within 5 days; a favourable decision issues the TAA. -/
def decisionDeadline (provenOn : Nat) : Nat := deadline provenOn 5

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 5 (vigor 1900-01-01). The TAA is issued iff the decision is
favourable, i.e. the n.º 1 conditions are met. -/
def taaIssued (f : HolderFacts) : Bool := meetsConditions f

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 6 (vigor 1900-01-01). The TAA so obtained is valid for 10 years
(120 months from issue). -/
def taaValidityMonths : Nat := 10 * 12

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 6 (vigor 1900-01-01). The holder must start the licensing
procedure (art. 13.º ff.) with an advance of up to 12 months before the term: month `m` (counted from issue) is
in the window iff `term - 12 ≤ m ≤ term`. -/
def inRenewalWindow (m : Nat) : Bool := taaValidityMonths - 12 ≤ m && m ≤ taaValidityMonths

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 6 (vigor 1900-01-01). Right of preference over another applicant
with an identical request, for a holder who started renewal within the window. -/
def hasPreference (renewalStartMonth : Nat) (competingIdenticalRequest : Bool) : Bool :=
  competingIdenticalRequest && inRenewalWindow renewalStartMonth

/-- The renewal window is exactly months 108 to 120 after issue: starting earlier than 9 years in is too early. -/
theorem renewal_window_bounds (m : Nat) : inRenewalWindow m = true ↔ 108 ≤ m ∧ m ≤ 120 := by
  simp [inRenewalWindow, taaValidityMonths]

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 7 (vigor 1900-01-01). Holders of TAA obtained through this
procedure must provide a caução (as in art. 22.º). -/
def mustProvideCaucao (obtainedUnder46A : Bool) : Bool := obtainedUnder46A

/-- Outcome for a holder of an establishment covered by art. 46-A. -/
inductive Outcome46A where
  | relocatedLicenceSuspended  -- n.º 8
  | keptValidTAA               -- n.º 1 and 5
  | lapsed                     -- art. 46 n.º 2 applies
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 46-A n.º 8 (vigor 1900-01-01). Holders stopped on public-health grounds who
met the n.º 1 conditions up to the interdiction date are relocated ("nos termos do artigo seguinte"), the licence stays suspended.
`factsAtInterdiction` are the n.º 1 facts as of that date, with d) read as of before the interdiction. -/
def outcome (healthStop : Bool) (factsAtInterdiction factsNow : HolderFacts) : Outcome46A :=
  if healthStop && meetsConditions factsAtInterdiction then .relocatedLicenceSuspended
  else if meetsConditions factsNow then .keptValidTAA
  else .lapsed

/-- If the public-health stop is itself an interdiction decision for aquaculture, the holder can never meet
n.º 1 now: n.º 8 is the only route to keep the licence (as suspended). -/
theorem healthStop_fails_conditions (f : HolderFacts) (h : f.areaInterdicted = true) :
    meetsConditions f = false :=
  any_failure_defeats f (Or.inr (Or.inr (Or.inr h)))

/-- A holder who complied before the interdiction but is now interdicted ends up relocated, not lapsed. -/
theorem compliant_health_stop_relocated (fBefore fNow : HolderFacts)
    (hb : meetsConditions fBefore = true) :
    outcome true fBefore fNow = .relocatedLicenceSuspended := by
  simp [outcome, hb]

end Law.Acts.DL_40_2017.P014
