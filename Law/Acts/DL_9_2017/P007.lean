import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Decreto-Lei n.º 9/2017 (explosives for civil use) — batch 007

Articles formalized (context `decreto`): 6, 7, 8, 29, 30, 37, 39, 49, 55, 56, 59. Nothing triaged.

## Modelling choices and readings
* Periods in years and months ("durante 10 anos, a contar da data de colocação", "três meses a contar de receção") end
  on the corresponding day, per CC art. 279 c), reused from `Law.Civil.GeralObrigacoes.addYears` / `addMonths`.
  "Duas semanas seguintes à notificação" (art. 37 n.º 8) is 14 calendar days. Art. 39 n.º 3 "cinco dias" is read as
  five calendar days; the article does not say whether the days are working days (reading).
* Art. 37 n.º 8: the body may act as notified body only once the two-week window has elapsed with no objection, i.e.
  from the day after `notification + 14` (reading of "nas duas semanas seguintes").
* Art. 55 n.º 2: "setenta e duas horas" is counted on an hour clock (`Nat` hours since an arbitrary origin).
* Judgments ("motivos para crer", "apresentar algum risco", "quando adequado", "não for possível") are `Bool` inputs.
* Art. 56: money in cents. N.º 3 halves both limits (all limits are even numbers of cents, so halving is exact).
  N.º 4: the attempt frame is the consummated-offence frame; the "especial atenuação" is left to the general regime
  (not read here) and is only flagged. N.º 2 (art. 35 infractions follow DL 23/2011 art. 6) is a pure reference.
* Art. 59: shares in milli-percent; amounts via `Law.scaled`, exact and unrounded.

## Findings
None.

## Notes
* Art. 56 n.º 1 d) lists arts. 18, 19 and 21 to 28 (art. 20 is not listed); recorded as written.
* Art. 8 n.º 4 b) does not require the importer's postal address to be in Portuguese, unlike art. 6 n.º 7 c) for the
  manufacturer; this is a difference in content, not a conflict.

## Left out
Art. 6 n.º 5 (consideration of design and standard changes), art. 37 n.º 1 to 4, 7, 9 and art. 49 n.º 5, 7
(organisational/informational duties with no decidable condition beyond what is encoded).
-/

namespace Law.Acts.DL_9_2017.P007

open Law
open Law.Civil.GeralObrigacoes (addYears addMonths)

/-! ## Art. 6 — Manufacturers -/

/-- Where an identification/traceability indication is placed. -/
inductive Placement | onProduct | onPackaging | accompanyingDoc
  deriving DecidableEq, Repr

/-- Source: DL 9/2017 [decreto] art. 6 n.º 7 (vigor 1900-01-01). For explosives outside the unique-identification
system the indications go on the explosive itself, or on the packaging or an accompanying document only when that is
impossible due to small size, shape or design. -/
def placementOk (productMarkingPossible : Bool) (p : Placement) : Bool :=
  match p with
  | .onProduct => true
  | _ => !productMarkingPossible

/-- Indications required by art. 6 n.º 7 a)–c). -/
structure ManufacturerIndications where
  typeBatchOrSerial : Bool
  nameOrTradeMark : Bool
  postalAddressPortugueseSingleContact : Bool

/-- Source: DL 9/2017 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Explosives placed on the market by the manufacturer
carry a unique identification (arts. 18 to 31) — or, under n.º 7, when outside that system (e.g. art. 18 n.º 2
exclusions), the n.º 7 a)–c) indications at a permitted placement. -/
def identificationOk (inUniqueIdSystem hasUniqueId : Bool) (ind : ManufacturerIndications)
    (productMarkingPossible : Bool) (p : Placement) : Bool :=
  if inUniqueIdSystem then hasUniqueId
  else ind.typeBatchOrSerial && ind.nameOrTradeMark && ind.postalAddressPortugueseSingleContact &&
    placementOk productMarkingPossible p

/-- Source: DL 9/2017 [decreto] art. 6 n.º 4 (vigor 1900-01-01). End of the 10-year period, counted from placing on
the market, during which the manufacturer keeps technical documentation, EU declaration and (where required) the EU
type-examination certificate. -/
def manufacturerRetentionEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- Source: DL 9/2017 [decreto] art. 6 n.º 4 (vigor 1900-01-01). On date `d` the manufacturer must still hold the
documentation set (certificate copy only when required). -/
def manufacturerMustHold (placedOnMarket d : Date) : Bool :=
  decide (placedOnMarket ≤ d) && decide (d ≤ manufacturerRetentionEnd placedOnMarket)

/-- Facts about a manufacturer and one explosive. -/
structure ManufacturerFacts where
  meetsAnnexII : Bool              -- n.º 1
  conformityProcedureDone : Bool   -- n.º 2 (one of the art. 33 procedures)
  technicalDocAnnexIII : Bool      -- n.º 2
  conformityShown : Bool           -- n.º 3 trigger
  euDeclarationDrawn : Bool        -- n.º 3 (art. 34)
  ceMarkAffixed : Bool             -- n.º 3 (arts. 35, 36)
  identificationOk : Bool          -- n.º 6 / 7 (see `identificationOk`)
  instructionsInPortuguese : Bool  -- n.º 8
  believesNonConforming : Bool     -- n.º 9 trigger
  correctiveMeasuresTaken : Bool   -- n.º 9
  presentsRisk : Bool              -- n.º 10 trigger
  authoritiesInformedImmediately : Bool -- n.º 10
  dnpspReasonedRequest : Bool      -- n.º 11 trigger
  infoSuppliedAndCooperated : Bool -- n.º 11 a), b)

/-- Source: DL 9/2017 [decreto] art. 6 n.º 1 a 3, 6 a 11 (vigor 1900-01-01). Conjunction of the manufacturer's
duties, each conditioned on its trigger: declaration and CE marking once conformity is shown; corrective measures if
believed non-conforming; immediate information if, in addition, there is a risk; information and cooperation on a
reasoned DNPSP request. -/
def manufacturerCompliant (f : ManufacturerFacts) : Bool :=
  f.meetsAnnexII && f.conformityProcedureDone && f.technicalDocAnnexIII &&
  (!f.conformityShown || (f.euDeclarationDrawn && f.ceMarkAffixed)) &&
  f.identificationOk && f.instructionsInPortuguese &&
  (!f.believesNonConforming || f.correctiveMeasuresTaken) &&
  (!(f.believesNonConforming && f.presentsRisk) || f.authoritiesInformedImmediately) &&
  (!f.dnpspReasonedRequest || f.infoSuppliedAndCooperated)

/-! ## Art. 7 — Authorised representatives -/

/-- Manufacturer duties that may appear in a mandate. -/
inductive MfrDuty
  | designConformity      -- art. 6 n.º 1
  | conformityAssessment  -- art. 6 n.º 2
  | declarationAndCE      -- art. 6 n.º 3
  | documentRetention     -- art. 6 n.º 4
  | dnpspCooperation      -- art. 6 n.º 11
  | other
  deriving DecidableEq, Repr

/-- Source: DL 9/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The duties of art. 6 n.º 1 to 3 cannot be mandated. -/
def mandatable : MfrDuty → Bool
  | .designConformity | .conformityAssessment | .declarationAndCE => false
  | _ => true

/-- Source: DL 9/2017 [decreto] art. 7 n.º 1, 2 (vigor 1900-01-01). A mandate is valid when written, contains no
non-mandatable duty and covers at least the 10-year document retention (n.º 2 a)) and DNPSP cooperation (n.º 2 b)). -/
def mandateValid (written : Bool) (duties : List MfrDuty) : Bool :=
  written && duties.all mandatable && duties.contains .documentRetention && duties.contains .dnpspCooperation

/-- Source: DL 9/2017 [decreto] art. 7 n.º 2 a) (vigor 1900-01-01). Representative's retention period: 10 years
from placing on the market. -/
def representativeRetentionEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- The minimum content required by n.º 2 is never blocked by n.º 1: a mandate with exactly those duties is valid. -/
theorem minimum_mandate_valid : mandateValid true [.documentRetention, .dnpspCooperation] = true := by decide

/-- A mandate including any of the art. 6 n.º 1–3 duties is invalid, whatever else it contains. -/
theorem mandate_with_core_duty_invalid (w : Bool) (ds : List MfrDuty) (d : MfrDuty)
    (hd : d ∈ ds) (hc : mandatable d = false) : mandateValid w ds = false := by
  unfold mandateValid
  have : ds.all mandatable = false := by
    rw [List.all_eq_false]; exact ⟨d, hd, by simp [hc]⟩
  simp [this]

/-- The retention period is the same for manufacturer (art. 6 n.º 4) and representative (art. 7 n.º 2 a)). -/
theorem retention_aligned (t : Date) : representativeRetentionEnd t = manufacturerRetentionEnd t := rfl

/-! ## Art. 8 — Importers -/

/-- Facts checked by an importer before placing on the market. -/
structure ImporterPrechecks where
  assessmentProcedureDone : Bool -- a) art. 33
  technicalDocDrawn : Bool       -- b)
  ceMarkAndDocs : Bool           -- c)
  mfrIdentificationOk : Bool     -- d) art. 6 n.º 6 or 7
  believesNonConforming : Bool   -- n.º 2

/-- Source: DL 9/2017 [decreto] art. 8 n.º 1, 2 (vigor 1900-01-01). The importer may place the explosive on the
market only after checking a)–d) and while it does not consider it non-conforming with annex II. -/
def importerMayPlace (c : ImporterPrechecks) : Bool :=
  c.assessmentProcedureDone && c.technicalDocDrawn && c.ceMarkAndDocs && c.mfrIdentificationOk &&
  !c.believesNonConforming

/-- Source: DL 9/2017 [decreto] art. 8 n.º 3 (vigor 1900-01-01). If a non-conforming explosive (n.º 2) also presents
a risk, the importer informs both the surveillance authorities and the manufacturer. -/
def importerMustInformOnRisk (believesNonConforming presentsRisk : Bool) : Bool :=
  believesNonConforming && presentsRisk

/-- Source: DL 9/2017 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Importer's name/trade mark and postal address go on
the explosive, or on packaging/accompanying document only if that is not possible. -/
def importerIndicationOk (nameOrMark postalAddress productMarkingPossible : Bool) (p : Placement) : Bool :=
  nameOrMark && postalAddress && placementOk productMarkingPossible p

/-- Source: DL 9/2017 [decreto] art. 8 n.º 9 (vigor 1900-01-01). End of the importer's 10-year period to keep the EU
declaration and ensure access to the technical documentation, from placing on the market. -/
def importerRetentionEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- Source: DL 9/2017 [decreto] art. 8 n.º 5 a 8, 10 (vigor 1900-01-01). Importer's post-placement duties, each
conditioned on its trigger: Portuguese instructions; storage/transport conditions while under its responsibility;
corrective measures if believed non-conforming; immediate information if it presents a risk; information and
cooperation on a reasoned DNPSP request. -/
def importerPostDutiesOk (instructionsPt underResponsibility storageOk believesNonConforming corrective
    presentsRisk informedImmediately dnpspRequest cooperated : Bool) : Bool :=
  instructionsPt && (!underResponsibility || storageOk) && (!believesNonConforming || corrective) &&
  (!presentsRisk || informedImmediately) && (!dnpspRequest || cooperated)

/-- An importer that has doubts about conformity can never lawfully place the explosive, whatever the checks show. -/
theorem importer_doubt_blocks (c : ImporterPrechecks) (h : c.believesNonConforming = true) :
    importerMayPlace c = false := by
  simp [importerMayPlace, h]

/-! ## Arts. 29, 30 — Data collection and retention -/

/-- Source: DL 9/2017 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Personal data on holders the operators must collect:
name, address, contact number and tax/legal-person number. -/
def holderDataComplete (name address contact nif : Bool) : Bool := name && address && contact && nif

/-- Source: DL 9/2017 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Data are kept 10 years after delivery or, when known,
after the use or disposal of the explosive — also after the operator has ceased activity. -/
def dataRetentionEnd (delivered : Date) (usedOrDisposed : Option Date) : Date :=
  match usedOrDisposed with
  | some u => addYears u 10
  | none => addYears delivered 10

/-- Source: DL 9/2017 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Whether data must still be held on date `d`;
cessation of activity is deliberately not an argument. -/
def mustKeepData (delivered : Date) (usedOrDisposed : Option Date) (d : Date) : Bool :=
  decide (d ≤ dataRetentionEnd delivered usedOrDisposed)

/-- Source: DL 9/2017 [decreto] art. 30 n.º 1, 2 (vigor 1900-01-01). For explosives excluded from unique
identification, an operator must, on request of the surveillance authority within 10 years after the supply, be able
to name its supplier and its customer. -/
def mustIdentifyCounterparties (excludedFromUniqueId : Bool) (supplied request : Date) : Bool :=
  excludedFromUniqueId && decide (supplied ≤ request) && decide (request ≤ addYears supplied 10)

/-! ## Art. 37 — Notification of conformity assessment bodies -/

/-- Source: DL 9/2017 [decreto] art. 37 n.º 5, 8 (vigor 1900-01-01). A body may act as notified body on day `d` only
if IPQ could notify it (art. 41 requirements met), it was notified, and the Commission and Member States raised no
objection in the two weeks after notification (so not before the window has run out). -/
def mayActAsNotifiedBody (meetsArt41 : Bool) (notified : Date) (objectionRaised : Bool) (d : Date) : Bool :=
  meetsArt41 && !objectionRaised && decide (Date.addDays notified 14 < d)

/-- During the two-week objection window the body may never act. -/
theorem no_activity_in_window (m o : Bool) (n d : Date) (h : d ≤ Date.addDays n 14) :
    mayActAsNotifiedBody m n o d = false := by
  unfold mayActAsNotifiedBody
  have : ¬ (Date.addDays n 14 < d) := by
    intro hlt; exact absurd (Nat.lt_of_lt_of_le hlt h) (Nat.lt_irrefl _)
  simp [this]

/-! ## Art. 39 — Notification application -/

/-- Source: DL 9/2017 [decreto] art. 39 n.º 1, 2 (vigor 1900-01-01). Applications go through the Balcão do
Empreendedor form; another legal channel is admissible only when the electronic platforms are unavailable. -/
def applicationChannelOk (viaBalcao platformsUnavailable : Bool) : Bool := viaBalcao || platformsUnavailable

/-- Source: DL 9/2017 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Last day for IPQ to ask IPAC for the accreditation
certificate: five days after submission of the form. -/
def ipqRequestDeadline (submitted : Date) : Date := Date.addDays submitted 5

/-! ## Art. 49 — Union procedure for risky explosives -/

/-- Source: DL 9/2017 [decreto] art. 49 n.º 1 (vigor 1900-01-01). After the art. 48 n.º 1 assessment, DNPSP informs
the Commission and Member States when the non-conformity is not limited to the national territory. -/
def mustNotifyUnion (assessed nonConformityBeyondNational : Bool) : Bool := assessed && nonConformityBeyondNational

/-- Source: DL 9/2017 [decreto] art. 49 n.º 3 (vigor 1900-01-01). DNPSP informs of restrictive measures when the
operator has not taken adequate corrective measures by the deadline fixed under art. 48 n.º 3 b). -/
def mustNotifyRestrictiveMeasures (deadline : Date) (correctedOn : Option Date) (today : Date) : Bool :=
  decide (deadline < today) &&
    match correctedOn with
    | some c => decide (deadline < c)
    | none => true

/-- Contents required by art. 49 n.º 4 a)–e). -/
structure UnionNoticeContents where
  identification : Bool
  origin : Bool
  natureOfNonConformityAndRisk : Bool
  natureAndDurationOfMeasures : Bool
  operatorArguments : Bool

/-- Source: DL 9/2017 [decreto] art. 49 n.º 4 (vigor 1900-01-01). The notice carries at least the five listed items. -/
def unionNoticeComplete (c : UnionNoticeContents) : Bool :=
  c.identification && c.origin && c.natureOfNonConformityAndRisk && c.natureAndDurationOfMeasures &&
  c.operatorArguments

/-- Source: DL 9/2017 [decreto] art. 49 n.º 6 (vigor 1900-01-01). A provisional measure is deemed justified once three
months from receipt of the n.º 3/4 information have passed with no objection. -/
def deemedJustified (received : Date) (objectionRaised : Bool) (today : Date) : Bool :=
  !objectionRaised && decide (addMonths received 3 < today)

/-- Source: DL 9/2017 [decreto] art. 49 n.º 8 (vigor 1900-01-01). Restrictive measures apply immediately: their
effective date is the date they are taken, independently of the n.º 6 objection period. -/
def restrictiveMeasureEffective (taken : Date) : Date := taken

/-! ## Art. 55 — Seizures -/

/-- Source: DL 9/2017 [decreto] art. 55 n.º 1 (vigor 1900-01-01). Surveillance authorities seize an explosive when
there are sufficient indications of illicit acquisition, use or trafficking. -/
def mustSeize (sufficientIndications : Bool) : Bool := sufficientIndications

/-- Source: DL 9/2017 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Judicial validation within at most 72 hours of the
seizure (hours on a common clock). -/
def validationInTime (seizedHour validatedHour : Nat) : Bool := validatedHour ≤ seizedHour + 72

/-! ## Art. 56 — Administrative offences -/

/-- Offender type. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Infringed group in art. 56 n.º 1 a)–j). -/
inductive Infringement
  | operatorDuties5to10 | transfer11to13or15 | transit14 | uniqueId18_19_21to28 | data29to31
  | euDeclaration34 | ceMarking36 | subsidiaries43 | notifiedBodyDuties44 | notifiedBodyInfo45
  deriving DecidableEq, Repr

/-- Source: DL 9/2017 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents for the intentional
offence: 1 850,00–3 740,00 € (natural person), 5 550,00–44 890,00 € (legal person); same frame for every a)–j). -/
def baseFrame (_i : Infringement) : Offender → Cents × Cents
  | .natural => (185000, 374000)
  | .legal => (555000, 4489000)

/-- Source: DL 9/2017 [decreto] art. 56 n.º 3 (vigor 1900-01-01). Negligence: both limits halved. -/
def frame (i : Infringement) (o : Offender) (negligent : Bool) : Cents × Cents :=
  let f := baseFrame i o
  if negligent then (f.1 / 2, f.2 / 2) else f

/-- Source: DL 9/2017 [decreto] art. 56 n.º 4 (vigor 1900-01-01). Attempt is punishable with the consummated-offence
frame, flagged for special attenuation (the attenuation rule itself is not in this article). -/
def attemptFrame (i : Infringement) (o : Offender) (negligent : Bool) : (Cents × Cents) × Bool :=
  (frame i o negligent, true)

/-- Source: DL 9/2017 [decreto] art. 56 n.º 1, 3 (vigor 1900-01-01). A coima amount is within the applicable frame. -/
def coimaInFrame (i : Infringement) (o : Offender) (negligent : Bool) (x : Cents) : Bool :=
  decide ((frame i o negligent).1 ≤ x) && decide (x ≤ (frame i o negligent).2)

/-- Every frame is non-empty (halving keeps min ≤ max). -/
theorem frame_nonempty (i : Infringement) (o : Offender) (n : Bool) : (frame i o n).1 ≤ (frame i o n).2 := by
  cases o <;> cases n <;> simp [frame, baseFrame]

/-- Intentional frames do not overlap: the legal-person minimum exceeds the natural-person maximum. -/
theorem intentional_frames_disjoint (i : Infringement) :
    (frame i .natural false).2 < (frame i .legal false).1 := by simp [frame, baseFrame]

/-- But a negligent legal person's frame overlaps an intentional natural person's frame
(2 775,00 € minimum vs 3 740,00 € maximum). -/
theorem negligent_legal_overlaps_intentional_natural (i : Infringement) :
    (frame i .legal true).1 < (frame i .natural false).2 := by simp [frame, baseFrame]

/-! ## Art. 59 — Distribution of coima proceeds -/

/-- Recipients of the proceeds. -/
inductive Recipient | reportingEntity | investigatingEntity | ipq | state
  deriving DecidableEq, Repr

/-- Source: DL 9/2017 [decreto] art. 59 (vigor 2017-01-11). Share in milli-percent: 15 % entity that drew up the
report, 20 % entity that investigated, 5 % IPQ, 60 % State. -/
def share : Recipient → Rate
  | .reportingEntity => 15000
  | .investigatingEntity => 20000
  | .ipq => 5000
  | .state => 60000

/-- Source: DL 9/2017 [decreto] art. 59 (vigor 2017-01-11). Amount to each recipient, exact (10⁻⁵ cent). -/
def amountTo (proceeds : Cents) (r : Recipient) : Int := scaled proceeds (share r)

/-- The four shares exhaust the proceeds exactly. -/
theorem shares_sum (p : Cents) :
    amountTo p .reportingEntity + amountTo p .investigatingEntity + amountTo p .ipq + amountTo p .state
      = scaled p 100000 := by
  simp only [amountTo, scaled, share]; unfold Cents at *; omega

end Law.Acts.DL_9_2017.P007
