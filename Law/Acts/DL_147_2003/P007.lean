import Law.Common

/-!
# DL 147/2003 — Regime de bens em circulação (goods-in-transit documents), batch 007

## Articles formalized
* [decreto] art. 3 — entry into force 60 days after publication (DR of 2003-07-11).
* [anexo] art. 3 — exclusions (n.º 1 a)–n), with the retail exception of b) for listed goods carried in goods
  vehicles; n.º 2 a)–d), with the 8-working-day notice for moves of installations; n.º 3–4 proof on doubt).
* [anexo] art. 4 — content of guias de remessa (n.º 2, conditional NIF of c)), loading / unloading and start
  date-time (n.º 4), typography mention for non-computer documents (n.º 3), substitution by purchase invoices
  (n.º 10), communication of global-document movements by the 5th working day (n.º 11).
* [anexo] art. 5 — number of copies (n.º 2, n.º 12), duty to communicate before transport (n.º 5–6) with the
  € 100 000 turnover exemption (n.º 10) and the invoice exemption (n.º 11), carrier dispensation (n.º 8).
* [anexo] art. 6 — documents deemed not shown (n.º 2–4), archive until end of the 4th following year (n.º 6),
  deemed shown when coded (n.º 7), 5-working-day / immediate presentation (n.º 8–9), inventory rescue (n.º 10).
* [anexo] art. 15 — provisional seizure and its conversion into definitive seizure (n.º 1, n.º 3).
* [anexo] art. 16 — copies of the seizure record (n.º 3, n.º 6) and 3-working-day notice to the sender (n.º 7).
* [anexo] art. 17 — 15-day window to prove origin / destination (n.º 1), expenses charged with the coima (n.º 3).

## Data from outside the batch (read from the DB in this session)
* [anexo] art. 2 n.º 2 (places outside which goods are "em circulação") — only cited, not encoded.

## Modelling choices
* Elapsed periods are `Nat` inputs counted in the unit the article uses (working days, days, years); the
  working-day calendar is not modelled.
* Facts of judgment ("manifestamente", "dúvidas sobre a legalidade", "indícios da prática de infração criminal")
  are `Bool` inputs.
* Money in cents: € 100 000 = `10000000`.
* [decreto] art. 3: "60 dias após a data da sua publicação" read as publication date + 60 calendar days.

## Findings
* `art15_literal_grace_period_dead`, `art15_readings_differ`: depends on the reading. [anexo] art.
  15 n.º 3 makes the seizure definitive «Se a prova exigida no n.º 1 não for feita de imediato ou
  não for efectuada dentro de cinco dias úteis». A provisional seizure only exists (n.º 1) when the
  proof was not made immediately.
  - with «ou» as an inclusive disjunction (`definitiveLiteral`) one failure is enough: every
    provisional seizure is definitive at once and the five working days never help;
  - the seizure is definitive only if the proof was made neither immediately nor within the five
    working days (`definitiveConjunctive`), the reading that gives the period an effect. No defect.

## Notes (not findings)
* [anexo] art. 6 n.º 10 says «Se for ultrapassado o prazo estabelecido no n.º 6»: n.º 6 is the archive period
  (end of the 4th year after issue), while the presentation deadline is in n.º 8 (5 working days). Read
  literally the rule is still coherent (after the archive duty ends, inventory registration replaces the
  document), so it is a note; both readings are encoded (`inventoryRescueLiteral` / `inventoryRescueN8`) and
  `art6_n10_readings_differ` shows where they part.
* [anexo] art. 6 n.º 3: the "not shown" sanction of n.º 2 hits only a sender who is also the carrier; a defaulting
  sender using an independent carrier keeps valid documents (`art6_independent_carrier_protected`). This is the
  design of n.º 3–4, not a gap.
* [anexo] art. 5 n.º 8 dispenses the carrier from paper only if the document was communicated under n.º 6 a);
  a sender exempt under n.º 10 that does not communicate cannot use it (`art5_exempt_needs_paper`).
* [anexo] art. 4 n.º 5 presumes the loading / unloading places "constantes do documento de transporte" when the
  document does not state them — circular wording; it mirrors art. 2 n.º 1 h)–i). Nothing to compute.
* [anexo] art. 16 n.º 2 (perishables: CPC / CPPT) and art. 17 n.º 11 (appeal court) are references /
  competence only and are not encoded.

## Left out
None. The references and rules of competence that are not encoded are in the notes.
-/

namespace Law.Acts.DL_147_2003.P007

open Law

/-! ## [decreto] art. 3 — entry into force -/

/-- Publication date of DL 147/2003 (DR n.º 158/2003, Série I-A de 2003-07-11). -/
def publication : Date := ⟨2003, 7, 11⟩

/-- Source: DL 147/2003 [decreto] art. 3 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_is_2003_09_09 : entryIntoForce = ⟨2003, 9, 9⟩ := by decide +kernel

/-! ## [anexo] art. 3 — exclusions -/

/-- Facts relevant to [anexo] art. 3 n.º 1–2 (each a qualification of the goods or the operation). -/
structure ExclusionFacts where
  personalUse : Bool              -- n.º 1 a) "manifestamente para uso pessoal ou doméstico"
  fromRetailerToFinalConsumer : Bool  -- n.º 1 b) bought beforehand by the final consumer
  listedRetailGoods : Bool        -- n.º 1 b) construction materials, furniture, electrical machines, receivers, recorders
  goodsVehicle : Bool             -- n.º 1 b) carried in a goods vehicle
  fixedAsset : Bool               -- n.º 1 c)
  ownFarmProduction : Bool        -- n.º 1 d) carried by the producer or on his behalf
  samplesOrAdvertising : Bool     -- n.º 1 e)
  cinemaMaterial : Bool           -- n.º 1 f) sent by distributors with labelled packaging
  registeredVehicle : Bool        -- n.º 1 g) definitive registration
  returnablePackaging : Bool      -- n.º 1 h)
  municipalWaste : Bool           -- n.º 1 i)
  hospitalWasteWithGuide : Bool   -- n.º 1 j)
  ipssDelivery : Bool             -- n.º 1 l)
  solidarityCampaign : Bool       -- n.º 1 m)
  publicUtilityCompany : Bool     -- n.º 1 n)
  iecSuspension : Bool            -- n.º 2 a)
  intraCommunity : Bool           -- n.º 2 b)
  customsDestination : Bool       -- n.º 2 c)
  moveOfInstallations : Bool      -- n.º 2 d)
  moveNoticeWorkingDays : Nat     -- n.º 2 d) working days of advance notice to the direções de finanças
  carrierHasNoticeCopy : Bool     -- n.º 2 d) copy carried

/-- Source: DL 147/2003 [anexo] art. 3 n.º 1 b) (vigor 2015-01-01). Retailer-to-consumer exclusion, lost for the
listed goods when carried in a goods vehicle. -/
def retailExcluded (f : ExclusionFacts) : Bool :=
  f.fromRetailerToFinalConsumer && !(f.listedRetailGoods && f.goodsVehicle)

/-- Source: DL 147/2003 [anexo] art. 3 n.º 2 d) (vigor 2015-01-01). Move of installations excluded if notified at
least 8 working days ahead and the carrier carries a copy. -/
def moveExcluded (f : ExclusionFacts) : Bool :=
  f.moveOfInstallations && decide (8 ≤ f.moveNoticeWorkingDays) && f.carrierHasNoticeCopy

/-- Source: DL 147/2003 [anexo] art. 3 n.º 1 (vigor 2015-01-01). Goods excluded under any alínea of n.º 1. -/
def excludedN1 (f : ExclusionFacts) : Bool :=
  f.personalUse || retailExcluded f || f.fixedAsset || f.ownFarmProduction || f.samplesOrAdvertising ||
  f.cinemaMaterial || f.registeredVehicle || f.returnablePackaging || f.municipalWaste ||
  f.hospitalWasteWithGuide || f.ipssDelivery || f.solidarityCampaign || f.publicUtilityCompany

/-- Source: DL 147/2003 [anexo] art. 3 n.º 2 (vigor 2015-01-01). Goods excluded under any alínea of n.º 2. -/
def excludedN2 (f : ExclusionFacts) : Bool :=
  f.iecSuspension || f.intraCommunity || f.customsDestination || moveExcluded f

/-- Excluded from the regime (no transport document required). -/
def excluded (f : ExclusionFacts) : Bool := excludedN1 f || excludedN2 f

/-- Source: DL 147/2003 [anexo] art. 3 n.º 3 (vigor 2015-01-01). For excluded goods, proof of origin and
destination may be demanded only when there are doubts about the legality of their circulation. -/
def proofMayBeDemanded (f : ExclusionFacts) (doubts : Bool) : Bool := excluded f && doubts

/-- Source: DL 147/2003 [anexo] art. 3 n.º 4 (vigor 2015-01-01). Any document proving nature, quantity,
origin and destination suffices as that proof. -/
def proofSuffices (natureQty origin destination : Bool) : Bool := natureQty && origin && destination

/-- The same listed retail goods are excluded in a car but not in a goods vehicle (n.º 1 b)). -/
theorem retail_exclusion_depends_on_vehicle (f : ExclusionFacts)
    (h1 : f.fromRetailerToFinalConsumer = true) (h2 : f.listedRetailGoods = true) :
    retailExcluded { f with goodsVehicle := false } = true ∧
    retailExcluded { f with goodsVehicle := true } = false := by
  simp [retailExcluded, h1, h2]

/-- Seven working days of notice never suffice for the move-of-installations exclusion. -/
theorem move_notice_short (f : ExclusionFacts) (h : f.moveNoticeWorkingDays < 8) :
    moveExcluded f = false := by
  have : ¬ (8 ≤ f.moveNoticeWorkingDays) := by omega
  simp [moveExcluded, this]

/-! ## [anexo] art. 4 — content of transport documents -/

/-- Elements present on a guia de remessa or equivalent document. -/
structure Guia where
  senderIdAndNif : Bool        -- n.º 2 a)
  recipientId : Bool           -- n.º 2 b)
  recipientNif : Bool          -- n.º 2 c)
  goodsAndQuantities : Bool    -- n.º 2 d)
  loadUnloadPlaces : Bool      -- n.º 4
  startDateTime : Bool         -- n.º 4
  computerProcessed : Bool     -- n.º 3
  typographyMention : Bool     -- n.º 3

/-- Source: DL 147/2003 [anexo] art. 4 n.º 2 (vigor 2025-03-29). Minimum elements; the recipient NIF only when the
recipient is a taxable person (al. c)). -/
def guiaMinimumOk (g : Guia) (recipientTaxable : Bool) : Bool :=
  g.senderIdAndNif && g.recipientId && (!recipientTaxable || g.recipientNif) && g.goodsAndQuantities

/-- Source: DL 147/2003 [anexo] art. 4 n.º 3 (vigor 2025-03-29). Documents not processed by computer must carry
the typography authorisation mention. -/
def typographyOk (g : Guia) : Bool := g.computerProcessed || g.typographyMention

/-- Source: DL 147/2003 [anexo] art. 4 n.º 4 (vigor 2025-03-29). Places of loading and unloading and start date
and hour of transport. -/
def placesAndTimeOk (g : Guia) : Bool := g.loadUnloadPlaces && g.startDateTime

/-- A guia complying with n.º 2–4 of art. 4. -/
def guiaOk (g : Guia) (recipientTaxable : Bool) : Bool :=
  guiaMinimumOk g recipientTaxable && typographyOk g && placesAndTimeOk g

/-- Source: DL 147/2003 [anexo] art. 4 n.º 10 (vigor 2025-03-29). Street / market sellers selling at retail and
service providers under CIVA art. 53 or 60 may replace the transport document by purchase invoices. -/
def purchaseInvoiceSubstitutes (ambulantOrMarketRetail serviceProvider art53or60 : Bool) : Bool :=
  (ambulantOrMarketRetail || serviceProvider) && art53or60

/-- Source: DL 147/2003 [anexo] art. 4 n.º 11 (vigor 2025-03-29). Documents of n.º 6 a)–b) and n.º 8 changes are
communicated by the 5th working day following the transport. -/
def globalMovementCommunicatedInTime (workingDaysAfterTransport : Nat) : Bool :=
  decide (workingDaysAfterTransport ≤ 5)

/-- A non-taxable recipient needs no NIF on the guia. -/
theorem nif_only_for_taxable (g : Guia) :
    guiaMinimumOk { g with recipientNif := false } false =
      (g.senderIdAndNif && g.recipientId && g.goodsAndQuantities) := by
  simp [guiaMinimumOk]

/-! ## [anexo] art. 5 — processing and communication -/

/-- Processing routes of n.º 1 (c) is revoked). -/
inductive Route | electronic | certifiedSoftware | portal | paper
  deriving DecidableEq, Repr

/-- Source: DL 147/2003 [anexo] art. 5 n.º 2 (vigor 2019-02-16). Documents from routes b), d), e) are processed in
three copies; electronic documents (a)) have no copy rule. -/
def copiesRequired : Route → Option Nat
  | .electronic => none
  | _ => some 3

/-- Source: DL 147/2003 [anexo] art. 5 n.º 12 (vigor 2019-02-16). Copy number `k` (from 1) of a b), d), e)
document must carry the "não válida" expression when it exceeds three. -/
def copyMustBeMarked (r : Route) (k : Nat) : Bool := r != .electronic && decide (3 < k)

/-- Source: DL 147/2003 [anexo] art. 5 n.º 10 (vigor 2019-02-16). Taxable persons with prior-period turnover
≤ € 100 000 are not obliged to communicate. -/
def turnoverThreshold : Cents := 10000000

/-- Source: DL 147/2003 [anexo] art. 5 n.º 5 (vigor 2019-02-16). Duty to communicate the document to the AT,
lifted by n.º 10 (turnover) and by n.º 11 (invoice issued through routes a)–d) serving as transport document). -/
def mustCommunicate (priorTurnover : Cents) (invoiceAsTransportDoc : Bool) (r : Route) : Bool :=
  !decide (priorTurnover ≤ turnoverThreshold) && !(invoiceAsTransportDoc && r != .paper)

/-- When the communication is due. -/
inductive Deadline
  | beforeTransport                -- n.º 5, by data transmission (n.º 6 a))
  | phoneThenPortal (wd : Nat)     -- n.º 6 b): phone now, portal insertion by the 5th working day
  deriving DecidableEq, Repr

/-- Source: DL 147/2003 [anexo] art. 5 n.º 6 (vigor 2019-02-16). Electronic, certified-software and portal
documents by data transmission before transport; paper documents (or system failure) by phone with insertion in
the Portal by the 5th working day. -/
def communicationDeadline (r : Route) (systemDown : Bool) : Deadline :=
  if r == .paper || systemDown then .phoneThenPortal 5 else .beforeTransport

/-- Source: DL 147/2003 [anexo] art. 5 n.º 8 (vigor 2019-02-16). Carrier dispensed from carrying the document when
it was communicated under n.º 6 a) and the carrier holds the unique code and (when mandatory) the QR code. -/
def carrierDispensed (communicatedByData hasCode qrMandatory hasQr : Bool) : Bool :=
  communicatedByData && hasCode && (!qrMandatory || hasQr)

/-- The € 100 000 exemption is a cliff: one cent more brings the full duty back (non-invoice document). -/
theorem turnover_cliff (r : Route) :
    mustCommunicate turnoverThreshold false r = false ∧
    mustCommunicate (turnoverThreshold + 1) false r = true := by
  simp [mustCommunicate, turnoverThreshold]

/-- A sender exempt under n.º 10 that does not communicate cannot benefit from n.º 8. -/
theorem art5_exempt_needs_paper (hasCode qrMandatory hasQr : Bool) :
    carrierDispensed false hasCode qrMandatory hasQr = false := rfl

/-- Paper documents are never on the before-transport track. -/
theorem paper_phone_track (down : Bool) :
    communicationDeadline .paper down = .phoneThenPortal 5 := by
  simp [communicationDeadline]

/-! ## [anexo] art. 6 — validity of transport documents -/

/-- Situation of the taxable person issuing / holding the document (n.º 2 a)–c)). -/
structure IssuerStatus where
  registered : Bool
  ceasedActivity : Bool
  consecutiveArt41Defaults : Nat   -- periods in a row in default of CIVA art. 41

/-- Source: DL 147/2003 [anexo] art. 6 n.º 2 (vigor 2022-12-22). Irregular situation: unregistered, ceased, or in
default of CIVA art. 41 for three consecutive periods. -/
def irregular (s : IssuerStatus) : Bool :=
  !s.registered || s.ceasedActivity || decide (3 ≤ s.consecutiveArt41Defaults)

/-- Source: DL 147/2003 [anexo] art. 6 n.º 3 (vigor 2022-12-22). Documents deemed not shown when the irregular
issuer is both sender and carrier (n.º 2–3) or the irregular holder is both carrier and recipient (n.º 4). -/
def deemedNotShown (issuer : IssuerStatus) (senderIsCarrier : Bool)
    (holder : IssuerStatus) (carrierIsRecipient : Bool) : Bool :=
  (irregular issuer && senderIsCarrier) || (irregular holder && carrierIsRecipient)

/-- Source: DL 147/2003 [anexo] art. 6 n.º 6 (vigor 2022-12-22). Archive kept until the end of the 4th year after
the year of issue: still due in calendar year `y` for a document issued in `issueYear`. -/
def mustArchive (issueYear y : Nat) : Bool := decide (y ≤ issueYear + 4)

/-- Source: DL 147/2003 [anexo] art. 6 n.º 7 (vigor 2022-12-22). Documents from routes a), b), d) communicated to
the AT are deemed shown when coded and the unique code and (if mandatory) QR code are presented. -/
def deemedShownByCode (r : Route) (coded hasCode qrMandatory hasQr : Bool) : Bool :=
  r != .paper && coded && hasCode && (!qrMandatory || hasQr)

/-- Source: DL 147/2003 [anexo] art. 6 n.º 8 (vigor 2022-12-22). Documents not available at the place where the
goods were found must be presented within 5 working days of notification; perishables at once (n.º 9). -/
def presentationInTime (perishable : Bool) (workingDaysAfterNotice : Nat) : Bool :=
  if perishable then workingDaysAfterNotice == 0 else decide (workingDaysAfterNotice ≤ 5)

/-- Source: DL 147/2003 [anexo] art. 6 n.º 10 (vigor 2022-12-22). Literal reading: once the n.º 6 archive period
is over, the document is deemed shown if the goods are in the last final inventory. -/
def inventoryRescueLiteral (issueYear y : Nat) (inInventory : Bool) : Bool :=
  !mustArchive issueYear y && inInventory

/-- Source: DL 147/2003 [anexo] art. 6 n.º 10 (vigor 2022-12-22). Alternative reading (reference meant as the
n.º 8 deadline): after the 5-working-day deadline, the inventory registration counts as presentation. -/
def inventoryRescueN8 (workingDaysAfterNotice : Nat) (inInventory : Bool) : Bool :=
  decide (5 < workingDaysAfterNotice) && inInventory

/-- An irregular sender using an independent carrier who is not the recipient keeps valid documents. -/
theorem art6_independent_carrier_protected (issuer holder : IssuerStatus) :
    deemedNotShown issuer false holder false = false := by
  simp [deemedNotShown]

/-- Two consecutive defaults are not enough; three are. -/
theorem art41_three_periods (s : IssuerStatus) (hr : s.registered = true) (hc : s.ceasedActivity = false) :
    irregular { s with consecutiveArt41Defaults := 2 } = false ∧
    irregular { s with consecutiveArt41Defaults := 3 } = true := by
  simp [irregular, hr, hc]

/-- The two readings of n.º 10 differ: a document asked for in year 1 of the archive period, presented late,
with the goods in inventory, is rescued only under the n.º 8 reading. -/
theorem art6_n10_readings_differ :
    inventoryRescueLiteral 2024 2025 true = false ∧ inventoryRescueN8 6 true = true := by decide

/-! ## [anexo] art. 15 — provisional seizure -/

/-- Source: DL 147/2003 [anexo] art. 15 n.º 1 (vigor 2014-01-01). Provisional seizure of goods and vehicle when
there are indications of a crime, proof was demanded and it was not made immediately. -/
def provisionalSeizure (crimeIndications proofDemanded proofImmediate : Bool) : Bool :=
  crimeIndications && proofDemanded && !proofImmediate

/-- Source: DL 147/2003 [anexo] art. 15 n.º 3 (vigor 2014-01-01). Literal reading: definitive if the proof "não
for feita de imediato ou não for efectuada dentro de cinco dias úteis" (inclusive "ou"). `proofDay` is the
working day on which proof was made, if ever. -/
def definitiveLiteral (proofImmediate : Bool) (proofDay : Option Nat) : Bool :=
  !proofImmediate || (match proofDay with | some d => decide (5 < d) | none => true)

/-- Source: DL 147/2003 [anexo] art. 15 n.º 3 (vigor 2014-01-01). Purposive reading: definitive only if the proof
was neither immediate nor made within 5 working days. -/
def definitiveConjunctive (proofImmediate : Bool) (proofDay : Option Nat) : Bool :=
  !proofImmediate && (match proofDay with | some d => decide (5 < d) | none => true)

/-- Finding that depends on the reading: with «ou» as an inclusive disjunction every provisional
seizure is definitive at once, whatever is proved on working days 1–5. No defect under
`definitiveConjunctive`. -/
theorem art15_literal_grace_period_dead (ci pd pi : Bool) (proofDay : Option Nat)
    (h : provisionalSeizure ci pd pi = true) : definitiveLiteral pi proofDay = true := by
  cases pi <;> simp_all [provisionalSeizure, definitiveLiteral]

/-- The two readings of art. 15 n.º 3 part when the proof is late but within the five working days:
definitive under the first, still provisional under the second. -/
theorem art15_readings_differ :
    definitiveLiteral false (some 3) = true ∧ definitiveConjunctive false (some 3) = false := by decide

/-! ## [anexo] art. 16 — seizure record -/

/-- Source: DL 147/2003 [anexo] art. 16 n.º 3 (vigor 2014-01-01). The seizure record is drawn up in duplicate, or
in triplicate when the depositary is not the driver or carrier (n.º 6). -/
def recordCopies (depositaryIsDriverOrCarrier : Bool) : Nat :=
  if depositaryIsDriverOrCarrier then 2 else 3

/-- Source: DL 147/2003 [anexo] art. 16 n.º 7 (vigor 2014-01-01). When the sender is not the carrier, the sender
must be notified within 3 working days. -/
def senderNotifiedInTime (senderIsCarrier : Bool) (workingDays : Nat) : Bool :=
  senderIsCarrier || decide (workingDays ≤ 3)

/-! ## [anexo] art. 17 — regularisation -/

/-- Source: DL 147/2003 [anexo] art. 17 n.º 1 (vigor 2014-01-01). The 15-day window to prove origin or destination
runs from the seizure, or from the art. 16 n.º 7 notification when the sender is not the carrier; `daysElapsed`
counts from that trigger. The coima remains due. -/
def proofWindowOpen (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)

/-- Source: DL 147/2003 [anexo] art. 17 n.º 3 (vigor 2014-01-01). Seizure expenses are charged to the infractor
and collected with the coima. -/
def amountCollected (coima expenses : Cents) : Cents := coima + expenses

end Law.Acts.DL_147_2003.P007
