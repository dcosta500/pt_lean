import Law.Common

/-!
# DL 108/2009 (RNAAT: empresas de animação turística e operadores marítimo-turísticos), batch 006

## Articles formalized
Decree (ctx `decreto`): 10 (communication of changes), 10-A (public information on the RNAAT), 12 (procedure),
13 (recognition of nature-tourism activities), 16 (fees), 27 (compulsory insurance), 32 (accessory sanctions),
34 (competence), 36 (precautionary measures), 41 (existing companies, transitional), 43 (entry into force).

## Triaged (see `results/triage/DL_108_2009_006.jsonl`)
Art. 35 (only points to the RJCE and to Lei 50/2006).

## Modelling choices and readings
* Dates use `Law.Date`; "prazo de N dias" is read as `start.addDays N` and a deed is in time when it is not after
  that date. The statute does not say how days are counted, so no CPA rule is imposed.
* Art. 10 n.º 1: the 30 days start at "a respetiva verificação" (an input date). n.º 2 sends changes to the elements of
  alínea g) of art. 9 n.º 2 to art. 27 n.º 6-8, so n.º 1 does not apply to them. n.º 4 (Turismo de Portugal informs the
  competent entities) has no deadline or condition and is not encoded.
* Art. 10-A: "cessação ... por um período superior a 90 dias" is strict (`> 90`). "Justificação atendível" and the
  "irregularidades graves" are `Bool` inputs. The list of irregularities is introduced by "nomeadamente", so any other
  verified irregularity is also an input.
* Art. 12 n.º 2: the five days are read as counted from the date of the communication (the text gives no trigger).
  Art. 12 n.º 3-4: the ten days start at the communication or, if there was a notification under n.º 2, at the
  fulfilment of what was requested.
* Art. 13 n.º 2-3: the 20 days start at the later of the communication and the payment of the fees (when fees are due and
  paid on that date or later); the interested party may start once those 20 days have elapsed without response
  (`base + 20 ≤ today`). The content of art. 20 (what ICNF decides) is an input (`approved`, `refused`).
* Art. 16: amounts in cents. n.º 5 (three-yearly update from 2016 by the CPI) is modelled with the accumulated index as a
  parameter in milli-percent, kept exact (units of 10⁻⁵ cent) because the statute gives no rounding. The reduced rate of
  n.º 1 requires BOTH exclusive urban walking tours/visits AND the insurance exemption of art. 28 n.º 1 b) (two `Bool`s).
  n.º 3 reduces "respetivamente" 135 → 90 and 90 → 20. n.º 9: "sem prejuízo do disposto no artigo 25.º" is an input.
* Art. 27: the requirement of each insurance (n.º 1) is lifted by an exemption of arts. 28/28-A (inputs) or by the
  deemed compliance of n.º 4 (EU/EEA establishment with equivalent cover). Insurance b) is required only for services
  travelling abroad. The capital minimums (n.º 2, 3, 9) are outside the text; only the annual update by inflation
  is encoded (exact, no rounding).
* Art. 32: "dois anos" is 24 months, inclusive. The two sanctions are optional ("podem") and need the gravity of the
  infraction and culpa to justify them (a `Bool`).
* Art. 34: n.º 2 gives environmental contraordenações wholly to ICNF (instruction AND decision), which is more specific
  than n.º 3 (ASAE applies the coimas except for art. 26); it is read as prevailing. n.º 5 (accessory sanctions follow
  "a entidade com competência ... nos termos do n.º 3") is read literally, i.e. via n.º 3 alone. `accessory_follows_n3_
  not_n2` shows where the two readings of n.º 5 differ.
* Art. 41 n.º 4: "seis meses contados da publicação" is counted from the publication date (2009-05-15), not from entry
  into force. Art. 43: "30 dias a contar da data da sua publicação" is read as publication date + 30 days.

## Findings
None.

## Left out
Art. 10 n.º 3-4, art. 12 n.º 3-4 addressees' internal handling, art. 13 n.º 1 and 6 (what a comunicação prévia com prazo is,
and that recognition may be requested later), art. 16 n.º 6 (certification of microenterprises is an input), n.º 7
beyond the split, art. 27 n.º 2-3 contents (portaria and RAMT annex III are not in this batch), art. 41 n.º 3 (no
charges: encoded only as a zero fee), art. 36 n.º 1's definition of "requisitos legais".
-/

namespace Law.Acts.DL_108_2009.P006

open Law

/-- Local month arithmetic (clamps the day to the target month). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 10 -/

/-- Source: DL 108/2009 [decreto] art. 10 n.º 1 (vigor 2013-08-03). Last day to communicate a change to the registration
(30 days after it is verified). -/
def changeCommunicationDeadline (verified : Date) : Date := verified.addDays 30

/-- Source: DL 108/2009 [decreto] art. 10 n.º 1 (vigor 2013-08-03). A change communicated through the RNAAT on `comm`
is in time when `comm` is within 30 days of `verified`; changes to the elements of art. 9 n.º 2 g) are excluded
(they follow art. 27 n.º 6 to 8, see art. 10 n.º 2). -/
def changeCommunicatedInTime (isElementG : Bool) (verified comm : Date) : Bool :=
  !isElementG && decide (comm ≤ changeCommunicationDeadline verified)

/-- Source: DL 108/2009 [decreto] art. 10 n.º 2 (vigor 2013-08-03). Update of elements of art. 9 n.º 2 g) follows
art. 27 n.º 6 to 8 instead of the 30 days of n.º 1. -/
def governedByArt27 (isElementG : Bool) : Bool := isElementG

/-! ## Art. 10-A -/

/-- Source: DL 108/2009 [decreto] art. 10-A n.º 1 (vigor 2013-08-03). Cessation of activity for more than 90 days
(strictly) without justification is published in the RNAAT. -/
def publishCessation (daysInactive : Nat) (justified : Bool) : Bool := decide (90 < daysInactive) && !justified

/-- Source: DL 108/2009 [decreto] art. 10-A n.º 1 (vigor 2013-08-03). An irregularity (no proof of insurance under
art. 27 n.º 6-8; grave management irregularities or grave default towards suppliers or consumers; any other verified
irregularity, the list being "nomeadamente") is published while it lasts. -/
def publishIrregularity (noInsuranceProof graveIrregularity otherIrregularity ongoing : Bool) : Bool :=
  (noInsuranceProof || graveIrregularity || otherIrregularity) && ongoing

/-- Source: DL 108/2009 [decreto] art. 10-A n.º 2 (vigor 2013-08-03). Dissolution of a registered company means immediate
cancellation of its RNAAT registration. -/
def cancelRegistration (dissolved : Bool) : Bool := dissolved

/-! ## Art. 12 -/

/-- Source: DL 108/2009 [decreto] art. 12 n.º 1 (vigor 2015-09-04). After a regular electronic mera comunicação prévia a
receipt is sent and the sender may start, provided the art. 16 fees are paid when due. -/
def mayStartAfterReceipt (receiptSent feesDue feesPaid : Bool) : Bool := receiptSent && (!feesDue || feesPaid)

/-- Source: DL 108/2009 [decreto] art. 12 n.º 2 (vigor 2015-09-04). Turismo de Portugal must notify (and suspend the
registration) when fees were due and not paid beforehand, or when an activity that is by nature without notable risk
is to be done in a notoriously dangerous way (art. 28 n.º 1 b)) without the art. 11 n.º 3 d) proof. -/
def mustNotifyAndSuspend (feesDue feesPaidBefore dangerousWithoutProof : Bool) : Bool :=
  (feesDue && !feesPaidBefore) || dangerousWithoutProof

/-- Source: DL 108/2009 [decreto] art. 12 n.º 2 (vigor 2015-09-04). Last day for the notification (5 days, read as
counted from the communication). -/
def notificationDeadline (comm : Date) : Date := comm.addDays 5

/-- Source: DL 108/2009 [decreto] art. 12 n.º 3 (vigor 2015-09-04). Last day for Turismo de Portugal to communicate the
registration to DGRM, DGAM and APA: 10 days from the communication or, if there was a notification, from the
fulfilment of what was requested. -/
def registrationForwardingDeadline (notified : Bool) (comm fulfilled : Date) : Date :=
  (if notified then fulfilled else comm).addDays 10

/-- Source: DL 108/2009 [decreto] art. 12 n.º 3 (vigor 2015-09-04). Whether the registration must be forwarded to the
maritime entities (DGRM, DGAM, APA): the activities include maritime-tourist activity. -/
def forwardToMaritimeEntities (includesMaritimeActivity : Bool) : Bool := includesMaritimeActivity

/-- Source: DL 108/2009 [decreto] art. 12 n.º 3 (vigor 2015-09-04). DGRM additionally, when the activities also include
tourist fishing. -/
def forwardToDGRMFishing (includesMaritimeActivity includesTouristFishing : Bool) : Bool :=
  includesMaritimeActivity && includesTouristFishing

/-- Source: DL 108/2009 [decreto] art. 12 n.º 4 (vigor 2015-09-04). ICNF is informed (same 10-day period as n.º 3) of the
registration of companies that obtained recognition as nature tourism under art. 20 n.º 1 and 6. -/
def forwardToICNF (obtainedNatureRecognition : Bool) : Bool := obtainedNatureRecognition

/-! ## Art. 13 -/

/-- Source: DL 108/2009 [decreto] art. 13 n.º 3 (vigor 2015-09-04). Start of the 20-day period: the payment date when fees
are due and paid on the date of the communication or later; otherwise the communication date. -/
def recognitionClockStart (feesDue : Bool) (comm pay : Date) : Date :=
  if feesDue && comm ≤ pay then pay else comm

/-- Source: DL 108/2009 [decreto] art. 13 n.º 2 (vigor 2015-09-04). The interested party may start the activity on the
deferment, or, without response, once 20 days have run from the clock start of n.º 3. -/
def mayStartNatureActivity (approved refused : Bool) (feesDue : Bool) (comm pay today : Date) : Bool :=
  !refused && (approved || decide ((recognitionClockStart feesDue comm pay).addDays 20 ≤ today))

/-- Source: DL 108/2009 [decreto] art. 13 n.º 5 (vigor 2015-09-04). If ICNF has not pronounced within the n.º 2 period,
recognition is presumed. -/
def recognitionPresumed (icnfPronounced : Bool) (feesDue : Bool) (comm pay today : Date) : Bool :=
  !icnfPronounced && decide ((recognitionClockStart feesDue comm pay).addDays 20 ≤ today)

/-- Source: DL 108/2009 [decreto] art. 13 n.º 4 (vigor 2015-09-04). Last day for Turismo de Portugal to send the file to
ICNF (5 days from receipt of the comunicação prévia com prazo). -/
def fileToICNFDeadline (received : Date) : Date := received.addDays 5

/-! ## Art. 16 -/

/-- Source: DL 108/2009 [decreto] art. 16 n.º 1 (vigor 2015-09-04). Registration fee in cents: 135,00 EUR, or 90,00 EUR
for companies doing exclusively urban walking tours and visits to museums, palaces and monuments that are also exempt from
the insurance (art. 28 n.º 1 b)); n.º 3 reduces both for microenterprises to 90,00 and 20,00 EUR. -/
def registrationFee (micro urbanWalkingOnly insuranceExempt : Bool) : Cents :=
  let reduced := urbanWalkingOnly && insuranceExempt
  if micro then (if reduced then 2000 else 9000) else (if reduced then 9000 else 13500)

/-- Source: DL 108/2009 [decreto] art. 16 n.º 5 (vigor 2015-09-04). Fee after the CPI updates, in units of 10⁻⁵ cent
(no rounding given by the statute); `index` is the accumulated variation in milli-percent. -/
def updatedFeeScaled (fee : Cents) (index : Rate) : Int := fee * (100000 + index)

/-- Source: DL 108/2009 [decreto] art. 16 n.º 5 (vigor 2015-09-04). The update takes place on 1 March every three years
from 2016 (2016, 2019, 2022, ...). -/
def isFeeUpdateDate (d : Date) : Bool :=
  decide (2016 ≤ d.y) && (d.y - 2016) % 3 == 0 && d.m == 3 && d.d == 1

/-- Source: DL 108/2009 [decreto] art. 16 n.º 7 (vigor 2015-09-04). Split of the fee revenue in percent:
ICNF 20, DGRM 20, DGAM 20, Turismo de Portugal 40. -/
def feeSplitPercent : Nat × Nat × Nat × Nat := (20, 20, 20, 40)

/-- Source: DL 108/2009 [decreto] art. 16 n.º 7 (vigor 2015-09-04). Amounts (cents, integer division) received by
ICNF, DGRM, DGAM and Turismo de Portugal from a fee. -/
def feeSplit (fee : Cents) : Cents × Cents × Cents × Cents :=
  (fee * 20 / 100, fee * 20 / 100, fee * 20 / 100, fee * 40 / 100)

/-- Source: DL 108/2009 [decreto] art. 16 n.º 8 (vigor 2015-09-04). Recognition as nature tourism, whenever requested,
carries no fee beyond that of n.º 1 or 3. -/
def natureRecognitionExtraFee : Cents := 0

/-- Source: DL 108/2009 [decreto] art. 16 n.º 9 (vigor 2015-09-04). Other charges for the activity: after registration
and payment the company is exempt from any other permission or fee, except that the fishing licence fees (when tourist
fishing is exercised), the water-resource title fees and deposits (when public water domain is reserved or the use alters
or endangers the resources) remain due, and art. 25 applies regardless. -/
def otherChargeDue (registered feesPaid art25Applies fishingModality waterTitleApplies : Bool) : Bool :=
  !(registered && feesPaid) || art25Applies || fishingModality || waterTitleApplies

/-! ## Art. 27 -/

inductive Insurance | accidents | assistance | civilLiability
  deriving DecidableEq, Repr

/-- Source: DL 108/2009 [decreto] art. 27 n.º 1 (vigor 2015-09-04). Insurance `i` is compulsory unless exempt under
arts. 28 or 28-A; the assistance insurance only for services travelling from Portugal abroad. -/
def insuranceRequired (exempt : Insurance → Bool) (travelsAbroad : Bool) : Insurance → Bool
  | .accidents => !exempt .accidents
  | .assistance => travelsAbroad && !exempt .assistance
  | .civilLiability => !exempt .civilLiability

/-- Source: DL 108/2009 [decreto] art. 27 n.º 3 (vigor 2015-09-04). Marine-tourist operators/companies: the civil
liability insurance must also meet RAMT annex III; this decides whether a civil liability policy is acceptable. -/
def civilLiabilityAcceptable (maritime hasPolicy meetsRAMTAnnexIII : Bool) : Bool :=
  hasPolicy && (!maritime || meetsRAMTAnnexIII)

/-- Source: DL 108/2009 [decreto] art. 27 n.º 4 (vigor 2015-09-04). A company established in another EU/EEA Member State
whose activity in Portugal is covered by equivalent insurance or guarantee is deemed to meet the insurance obligation. -/
def deemedCompliantEU (establishedElsewhere equivalentCover : Bool) : Bool := establishedElsewhere && equivalentCover

/-- Source: DL 108/2009 [decreto] art. 27 n.º 5 (vigor 2015-09-04). No company may start or carry on without proof to
Turismo de Portugal of the required insurance (or equivalent under n.º 4), save for exemptions. -/
def mayOperate (required : Insurance → Bool) (proved : Insurance → Bool) (deemedEU : Bool) : Bool :=
  deemedEU || ([Insurance.accidents, .assistance, .civilLiability].all fun i => !required i || proved i)

/-- Source: DL 108/2009 [decreto] art. 27 n.º 6 (vigor 2015-09-04). Last day to send proof of renewal: 30 days from the
policy's expiry or from the inadequacy of the cover. -/
def renewalProofDeadline (expiryOrInadequacy : Date) : Date := expiryOrInadequacy.addDays 30

/-- Source: DL 108/2009 [decreto] art. 27 n.º 7 (vigor 2015-09-04). A company established in another Member State providing
services here freely must prove the new instrument within the n.º 8 period when the old is no longer valid or adequate. -/
def mustProveNewInstrument (providesHere : Bool) (stillValidAndAdequate : Bool) : Bool :=
  providesHere && !stillValidAndAdequate

/-- Source: DL 108/2009 [decreto] art. 27 n.º 8 (vigor 2015-09-04). Last day: 30 days from the expiry or inadequacy if the
company is in Portugal at that date, otherwise 30 days from its re-entry. -/
def foreignProofDeadline (inPortugalNow : Bool) (expiryOrInadequacy reentry : Date) : Date :=
  (if inPortugalNow then expiryOrInadequacy else reentry).addDays 30

/-- Source: DL 108/2009 [decreto] art. 27 n.º 9 (vigor 2015-09-04). Minimum capital after the yearly update by the previous
year's INE inflation (milli-percent), exact in units of 10⁻⁵ cent. -/
def updatedMinimumCapitalScaled (capital : Cents) (inflation : Rate) : Int := capital * (100000 + inflation)

/-! ## Art. 32 -/

inductive AccessorySanction | seizure | suspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 108/2009 [decreto] art. 32 (vigor 1900-01-01). An accessory sanction may be applied only if the gravity of
the infraction and culpa justify it; suspension of activity and closure last at most two years (24 months). -/
def accessorySanctionValid (justified : Bool) : AccessorySanction → Bool
  | .seizure => justified
  | .suspension m => justified && decide (m ≤ 24)

/-! ## Art. 34 -/

inductive Authority | ASAE | IMTPresident | ICNF
  deriving DecidableEq, Repr

/-- Source: DL 108/2009 [decreto] art. 34 n.º 1 (vigor 2013-08-03). Instruction: ASAE, except for art. 26 (IMT president);
n.º 2 gives ICNF instruction and decision of the environmental contraordenações. -/
def instructionAuthority (environmental art26 : Bool) : Authority :=
  if environmental then .ICNF else if art26 then .IMTPresident else .ASAE

/-- Source: DL 108/2009 [decreto] art. 34 n.º 3 (vigor 2013-08-03). Application of coimas: ASAE, except for art. 26 (IMT
president); environmental contraordenações are decided by ICNF (n.º 2). -/
def coimaAuthority (environmental art26 : Bool) : Authority :=
  if environmental then .ICNF else if art26 then .IMTPresident else .ASAE

/-- Source: DL 108/2009 [decreto] art. 34 n.º 5 (vigor 2013-08-03). Accessory sanctions: the entity competent for coimas
"nos termos do n.º 3", read literally (ASAE, or IMT president for art. 26). -/
def accessorySanctionAuthority (art26 : Bool) : Authority := if art26 then .IMTPresident else .ASAE

/-- Source: DL 108/2009 [decreto] art. 34 n.º 6 (vigor 2013-08-03). Last day to communicate the application of a coima or
accessory sanction to Turismo de Portugal (3 days). -/
def sanctionCommunicationDeadline (applied : Date) : Date := applied.addDays 3

/-! ## Art. 36 -/

/-- Source: DL 108/2009 [decreto] art. 36 n.º 1 (vigor 2013-08-03). ASAE may order temporary suspension and closure when
requirements lapse, on insolvency without an approved plan, on failure to deliver insurance proof (art. 27 n.º 6-8), or on
repeated violations (alínea d), which needs the grounds and grave harm of n.º 2). -/
def precautionaryMeasureAllowed (requirementLapsed insolvencyNoPlan noInsuranceProof repeatedViolation
    groundedDecision graveHarm : Bool) : Bool :=
  requirementLapsed || insolvencyNoPlan || noInsuranceProof || (repeatedViolation && groundedDecision && graveHarm)

/-- Source: DL 108/2009 [decreto] art. 36 n.º 3 (vigor 2013-08-03). Last day to communicate a precautionary measure to
Turismo de Portugal (3 days). -/
def measureCommunicationDeadline (applied : Date) : Date := applied.addDays 3

/-! ## Art. 41 and 43 -/

/-- Publication date of the DL 108/2009 (DR 94/2009, I, 2009-05-15). -/
def publication : Date := ⟨2009, 5, 15⟩

/-- Source: DL 108/2009 [decreto] art. 43 (vigor 1900-01-01). Entry into force 30 days from the publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 108/2009 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Companies licensed at entry into force are deemed
registered if the legal guarantees remain valid; the licence number becomes the registration number. -/
def deemedRegistered (licensedAtEntry guaranteesValid : Bool) : Bool := licensedAtEntry && guaranteesValid

/-- Source: DL 108/2009 [decreto] art. 41 n.º 2 (vigor 1900-01-01). An environmental-animation licence valid at entry into
force dispenses the nature-tourism recognition for its protected area until the licence expires. -/
def recognitionWaivedByOldLicence (licenceExpiry today : Date) (sameProtectedArea : Bool) : Bool :=
  sameProtectedArea && decide (today ≤ licenceExpiry)

/-- Source: DL 108/2009 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Maritime-tourist operators licensed before must apply
for RNAAT registration within six months of publication, without extra charges. -/
def operatorRegistrationDeadline : Date := addMonths publication 6

/-- Source: DL 108/2009 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Whether a request filed on `d` is in time. -/
def operatorRegistrationInTime (d : Date) : Bool := decide (d ≤ operatorRegistrationDeadline)

/-- Source: DL 108/2009 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Transitional requests (recognition or inclusion of
maritime activities) by licensed companies carry no additional charge. -/
def transitionalRequestFee : Cents := 0

/-! ## Theorems -/

/-- Art. 10-A: exactly 90 days of inactivity is not published, 91 is. -/
theorem cessation_threshold_strict : publishCessation 90 false = false ∧ publishCessation 91 false = true := by decide

/-- Art. 10-A: a justified cessation is never published, whatever the length. -/
theorem justified_never_published (n : Nat) : publishCessation n true = false := by simp [publishCessation]

/-- Art. 10 n.º 1/2: the n.º 1 deadline never applies to elements of art. 9 n.º 2 g). -/
theorem element_g_not_under_n1 (v c : Date) : changeCommunicatedInTime true v c = false := by
  simp [changeCommunicatedInTime]

/-- Art. 12 n.º 1: unpaid fees that are due block the start of activity. -/
theorem unpaid_fees_block (r : Bool) : mayStartAfterReceipt r true false = false := by
  simp [mayStartAfterReceipt]

/-- Art. 13 n.º 3: the 20-day period never starts before the communication. -/
theorem clock_not_before_comm (f : Bool) (c p : Date) : c ≤ recognitionClockStart f c p := by
  unfold recognitionClockStart
  split
  · rename_i h; simp at h; exact h.2
  · exact Nat.le_refl _

/-- Art. 13 n.º 2: a refusal always prevents the start, even after 20 days. -/
theorem refusal_blocks (a f : Bool) (c p t : Date) : mayStartNatureActivity a true f c p t = false := by
  simp [mayStartNatureActivity]

/-- Art. 16: a microenterprise never pays more than another company in the same situation, and the reduced rate never
exceeds the standard one. -/
theorem fees_monotone : ∀ u i : Bool,
    registrationFee true u i ≤ registrationFee false u i ∧
    registrationFee false true true ≤ registrationFee false false false := by decide

/-- Art. 16 n.º 1: both conditions are needed for the reduced rate: urban walking alone, or the exemption alone, pay 135. -/
theorem reduced_needs_both : registrationFee false true false = 13500 ∧ registrationFee false false true = 13500 ∧
    registrationFee false true true = 9000 := by decide

/-- Art. 16 n.º 7: the four shares add up to 100 %. -/
theorem split_sums_to_100 : feeSplitPercent.1 + feeSplitPercent.2.1 + feeSplitPercent.2.2.1 + feeSplitPercent.2.2.2 = 100 :=
  by decide

/-- Art. 16 n.º 7: for each of the four fee amounts the integer split is exact (no cent lost). -/
theorem split_exact : ∀ b : Bool, ∀ u i : Bool,
    let s := feeSplit (registrationFee b u i); s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = registrationFee b u i := by decide

/-- Art. 16 n.º 5: the update date exists only from 2016 and every third year. -/
theorem update_only_triennial (d : Date) (h : isFeeUpdateDate d = true) : 2016 ≤ d.y ∧ (d.y - 2016) % 3 = 0 := by
  simp [isFeeUpdateDate] at h
  omega

/-- Art. 27 n.º 1: the assistance insurance is not required when the service does not go abroad. -/
theorem assistance_needs_abroad (e : Insurance → Bool) : insuranceRequired e false .assistance = false := by
  simp [insuranceRequired]

/-- Art. 27 n.º 5: a required insurance without proof stops the company from operating, unless art. 27 n.º 4 applies. -/
theorem missing_proof_blocks (req proved : Insurance → Bool) (i : Insurance) (hr : req i = true) (hp : proved i = false) :
    mayOperate req proved false = false := by
  cases i <;> simp [mayOperate, hr, hp]

/-- Art. 27 n.º 8: the new-instrument proof deadline for a company outside Portugal is later than the n.º 6 deadline
counted from the same expiry only when it re-enters later; the two coincide for a company still in Portugal. -/
theorem in_portugal_same_as_n6 (e r : Date) : foreignProofDeadline true e r = renewalProofDeadline e := rfl

/-- Art. 34 n.º 5 versus n.º 2/n.º 3: for an environmental contraordenação, ICNF decides the coima but the accessory sanction
is, read literally, left to ASAE; the two authorities differ. -/
theorem accessory_follows_n3_not_n2 :
    coimaAuthority true false = .ICNF ∧ accessorySanctionAuthority false = .ASAE := by decide

/-- Art. 36 n.º 1 d)/n.º 2: repeated violation alone never justifies a measure. -/
theorem repeated_violation_needs_grounds :
    precautionaryMeasureAllowed false false false true false true = false ∧
    precautionaryMeasureAllowed false false false true true false = false := by decide

/-- Art. 41 n.º 4 and art. 43: the six-month deadline (2009-11-15) falls after entry into force (2009-06-14). -/
theorem operator_deadline_after_entry :
    entryIntoForce = ⟨2009, 6, 14⟩ ∧ operatorRegistrationDeadline = ⟨2009, 11, 15⟩ ∧
    entryIntoForce < operatorRegistrationDeadline := by
  have h1 : entryIntoForce = ⟨2009, 6, 14⟩ := by decide +kernel
  have h2 : operatorRegistrationDeadline = ⟨2009, 11, 15⟩ := by decide +kernel
  refine ⟨h1, h2, ?_⟩
  rw [h1, h2]
  show (20090614 : Nat) < 20091115
  decide

end Law.Acts.DL_108_2009.P006
