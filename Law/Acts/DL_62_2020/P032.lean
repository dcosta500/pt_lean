import Law.Common
import Law.Prazos.Counting

/-!
# DL 62/2020 (national gas system): definitions, concessions and licences, storage, registration
# and duties of gas suppliers, last-resort suppliers

## Articles formalized
* 3: pressure classes BP / MP / AP (b, d, ee), long-term supply contract (p), the 70 % emissions
  threshold of low-carbon gases (aa, ooo).
* 18: concession term at most 30 years from the contract. 41: local distribution licence at most 20 years.
* 19 n.º 3: three months after entry into force for the inventory format.
* 27: cumulative conditions for a negotiated-access storage concession (n.º 3), security reserves in
  negotiated storage (n.ºs 4–5), publication of commercial conditions by 1 January (n.º 6).
* 34: existing agreements with third countries (n.º 1), notification at least five months before
  negotiations (n.º 3), notification of the result before signature (n.º 4).
* 44: transfer of assets on extinction of a local licence and the compensation (n.ºs 1–2); cases in which
  the consumption pole may be integrated into a regional concession (n.º 3).
* 51: five-year impediment (n.ºs 2–3), grounds for refusal (n.ºs 4, 11), tacit approval after 30 days
  with suspension while elements are awaited (n.ºs 7, 9).
* 53: caducity (n.º 3), revocation grounds incl. one year of inactivity (n.º 4), renunciation with four
  months' notice (n.º 5), personal registration (n.º 6).
* 54: permitted interruptions of supply (n.º 2 a)), biennial update (c)), five-year record keeping (m)).
* 55: price publication duties limited to BP clients (n.ºs 1, 2, 4), five-year records (n.º 6),
  recommended BP price as a sum (n.º 8).
* 61, 65: which clients the retail last-resort supplier must serve, and the price it applies.
* 62: transfer of last-resort licences, nullity (n.º 3), caducity and revocation grounds.

## Modelling choices and readings
* Pressures are natural numbers in millibar. Art. 3 ee) "entre 4 bar e 20 bar" is read inclusively: it is
  the only reading that leaves no pressure unclassified (`exclusive_reading_gap`).
* Periods in months/years end on the corresponding day (CC art. 279 c), `Law.Prazos.addMonths`).
  The 30 days of art. 51 n.º 9 are an administrative-procedure period counted in business days
  (CPA art. 87, `Law.Prazos.cpaEnd`); the suspension of n.º 7 runs from the request to the delivery of
  the elements, the business days elapsed before the request are kept (`tacitDay`).
* Art. 41 does not say from when the 20 years run; here from the issue of the licence.
* Art. 44 n.º 2: an investment made in the three years before extinction without the authorisation of
  the director-general is read as not compensable.
* Art. 51 n.º 2: the impediment needs the role to have been held at some time in the five years before
  the request; the date of the revocation is not constrained by the text. Only revocation under
  art. 53 n.º 4 counts, not revocation on renunciation (n.º 5) nor caducity (`renunciation_no_impediment`).
* "Nomeadamente" lists (arts. 53 n.º 4, 62 n.º 6) get an extra `otherBreach` input. Judgement ("sem
  motivo justificado", "reiteradamente", "não prejudicar o funcionamento eficiente") is a `Bool` input.
* Art. 65: the social tariff to a vulnerable client takes precedence over the n.º 4 prices.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* `vulnerable_large_client_outside_61`: while transitional tariffs are in force, art. 61 n.º 3 makes
  the retail last-resort supplier responsible only for clients ≤ 10 000 m³, whereas art. 65 n.º 3 g)
  has it apply the social tariff to vulnerable clients "de forma contínua"; a vulnerable client above
  10 000 m³ falls under the second but not the first. Read as applying to its own clients, no conflict.
* Art. 51 n.º 9 tacit approval runs regardless of the impediment that n.º 11 obliges DGEG to apply;
  a registration obtained on false declarations can be revoked under art. 53 n.º 4.
* Art. 62 n.º 3 sanctions with nullity only violations of n.º 2 (restructurings not registered),
  not a transfer without the authorisation of n.º 1; read literally the rule is coherent.
* Art. 53 n.º 4 d) inactivity is confirmed by the RNTG operator, art. 62 n.º 6 d) by the global technical
  system manager; art. 53 n.º 4 adds false data, which art. 62 n.º 6 lacks. Art. 44 n.º 3 points to
  art. 43 n.º 2 a) (expiry) and n.º 7 (revocation), the only cases not already integration.
* Art. 54 n.º 2 m) and art. 55 n.º 6 both require five years of records (`records_same_period`).

## Left out
* Art. 5 (triaged). Pure definitions of art. 3 with nothing to decide; art. 19 n.ºs 1–2, 4–5; art. 27
  n.ºs 1–2; art. 51 n.ºs 1, 5–6, 8, 10, 12 (contents of the file, fee); art. 54 n.º 1 and the duties of
  n.º 2 without a decidable condition; art. 55 n.ºs 3, 5, 7, 9–11; art. 61 n.ºs 1–2, 5–8; art. 65
  n.ºs 1–2, 5–6 (period set by the Regulamento de Relações Comerciais).
-/

namespace Law.Acts.DL_62_2020.P032
open Law Law.Date Law.Prazos

/-- Years as twelve months each (CC art. 279 c) style). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The corresponding day `k` years earlier (last day of the month if missing). -/
def subYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, min t.d (daysInMonth (t.y - k) t.m)⟩

/-! ## Art. 3 — definitions -/

/-! All pressures `p` below are in millibar (1 bar = 1000 mbar). -/

inductive PressureClass | BP | MP | AP
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 3 b) (vigor 2025-05-22). High pressure: above 20 bar. -/
def isAP (p : Nat) : Bool := decide (p > 20000)
/-- Source: DL 62/2020 [decreto] art. 3 d) (vigor 2025-05-22). Low pressure: below 4 bar. -/
def isBP (p : Nat) : Bool := decide (p < 4000)
/-- Source: DL 62/2020 [decreto] art. 3 ee) (vigor 2025-05-22). Medium pressure: between 4 and 20 bar
(inclusive reading). -/
def isMP (p : Nat) : Bool := decide (4000 ≤ p ∧ p ≤ 20000)

def pressureClass (p : Nat) : PressureClass :=
  if p < 4000 then .BP else if p ≤ 20000 then .MP else .AP

/-- Every pressure is in exactly one class, and `pressureClass` names it. -/
theorem pressure_classes_partition (p : Nat) :
    (isBP p = true ∨ isMP p = true ∨ isAP p = true) ∧
    ¬(isBP p = true ∧ isMP p = true) ∧ ¬(isMP p = true ∧ isAP p = true) ∧
    ¬(isBP p = true ∧ isAP p = true) ∧
    (pressureClass p = .BP ↔ isBP p = true) ∧ (pressureClass p = .MP ↔ isMP p = true) ∧
    (pressureClass p = .AP ↔ isAP p = true) := by
  simp only [isBP, isMP, isAP, pressureClass, decide_eq_true_eq]
  by_cases h1 : p < 4000
  · simp [h1]; (repeat' apply And.intro) <;> (try intro) <;> omega
  · by_cases h2 : p ≤ 20000
    · simp [h1, h2]; (repeat' apply And.intro) <;> (try intro) <;> omega
    · simp [h1, h2]; (repeat' apply And.intro) <;> (try intro) <;> omega

/-- Reading "entre 4 bar e 20 bar" exclusively would leave exactly 4 bar and 20 bar in no class. -/
theorem exclusive_reading_gap :
    ∀ p ∈ [4000, 20000], ¬(p < 4000) ∧ ¬(4000 < p ∧ p < 20000) ∧ ¬(p > 20000) := by decide

/-- Source: DL 62/2020 [decreto] art. 3 p) (vigor 2025-05-22). Long-term supply contract: duration
above 10 years. -/
def longTermContract (start finish : Date) : Bool := decide (addYears start 10 < finish)

/-- Source: DL 62/2020 [decreto] art. 3 aa) (vigor 2025-05-22). Low-carbon gases and low-carbon hydrogen
(ooo) must reduce emissions by at least 70 % against the fossil comparator (`Rate`, milli-percent). -/
def lowCarbonThresholdMet (reduction : Rate) : Bool := decide (reduction ≥ 70000)

/-! ## Arts. 18, 19, 41 — terms -/

/-- Source: DL 62/2020 [decreto] art. 18 (vigor 1900-01-01). The concession term may not exceed
30 years from the date the concession contract is concluded. -/
def concessionTermValid (contract termEnd : Date) : Bool := decide (termEnd ≤ addYears contract 30)

/-- Source: DL 62/2020 [decreto] art. 41 (vigor 1900-01-01). A local distribution licence lasts at most
20 years (counted here from its issue). -/
def localLicenceTermValid (issue termEnd : Date) : Bool := decide (termEnd ≤ addYears issue 20)

/-- Source: DL 62/2020 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The DGEG director-general approves
the inventory software and reporting model within three months of the decree's entry into force
(`entry` is a parameter). -/
def inventoryFormatOnTime (entry approval : Date) : Bool := decide (approval ≤ addMonths entry 3)

/-! ## Art. 27 — negotiated-access underground storage -/

structure NegotiatedStorageCase where
  /-- a): covers auxiliary services / temporary storage linked to LNG regasification -/
  coversLNGAuxiliary : Bool
  /-- b): harms the efficient operation of the regulated system (judgement) -/
  harmsRegulatedSystem : Bool
  /-- c): technically and economically justified by market studies -/
  justifiedByStudies : Bool
  /-- d): legally separated from the other gas activities, including regulated storage -/
  legallySeparated : Bool

/-- Source: DL 62/2020 [decreto] art. 27 n.º 3 (vigor 1900-01-01). A negotiated-access storage
concession may be granted only if a)–d) hold cumulatively. -/
def mayGrantNegotiatedConcession (c : NegotiatedStorageCase) : Bool :=
  !c.coversLNGAuxiliary && !c.harmsRegulatedSystem && c.justifiedByStudies && c.legallySeparated

/-- Source: DL 62/2020 [decreto] art. 27 n.ºs 4–5 (vigor 1900-01-01). Negotiated capacity may hold
security reserves only with the minister's authorisation and once regulated capacity is exhausted; the
price is then the regulated remuneration of the net asset (`regulatedPrice`, a parameter). -/
def reservePriceNegotiated (ministerAuthorised regulatedExhausted : Bool) (regulatedPrice : Cents) :
    Option Cents :=
  if ministerAuthorised && regulatedExhausted then some regulatedPrice else none

/-- Source: DL 62/2020 [decreto] art. 27 n.º 6 (vigor 1900-01-01). The operator publishes the main
commercial conditions by 1 January of each year. -/
def conditionsPublishedOnTime (year : Nat) (published : Date) : Bool := decide (published ≤ ⟨year, 1, 1⟩)

/-! ## Art. 34 — agreements with third countries -/

/-- Source: DL 62/2020 [decreto] art. 34 n.º 1 (vigor 1900-01-01). An existing agreement with a third
country may stay in force until a subsequent EU agreement with that country enters into force. -/
def existingAgreementMayContinue (euAgreementInForce : Bool) : Bool := !euAgreementInForce

/-- Source: DL 62/2020 [decreto] art. 34 n.ºs 3–4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The Commission is notified at least five months before the
planned start of negotiations, and of the result before signature (same day accepted). -/
def thirdCountryProcedureOk (notified negotiationsStart resultNotified signature : Date) : Bool :=
  decide (notified ≤ mesesAntes negotiationsStart 5) && decide (resultNotified ≤ signature)

/-! ## Art. 44 — transfer of assets of local distribution licences -/

/-- Source: DL 62/2020 [decreto] art. 43 n.ºs 2, 7 (vigor 1900-01-01). Ways a local licence ends:
expiry of its term (n.º 2 a)), integration in a regional concession (n.º 2 b)), revocation (n.º 7). -/
inductive LocalLicenceEnd | termExpiry | integration | revocation
  deriving DecidableEq, Repr

structure Investment where
  date : Date
  unamortised : Cents
  authorisedByDG : Bool

/-- Investment made in the three years before the extinction date. -/
def inLastThreeYears (extinction : Date) (i : Investment) : Bool :=
  decide (subYears extinction 3 ≤ i.date) && decide (i.date < extinction)

/-- Source: DL 62/2020 [decreto] art. 44 n.ºs 1–2 (vigor 1900-01-01). The assets pass to the State; the
licensee is compensated for unamortised investments, those of the last three years only if authorised
by the director-general of Energy and Geology. -/
def compensation (extinction : Date) (is : List Investment) : Cents :=
  (is.filter fun i => !inLastThreeYears extinction i || i.authorisedByDG).foldr
    (fun i acc => i.unamortised + acc) 0

/-- Source: DL 62/2020 [decreto] art. 44 n.º 3 (vigor 1900-01-01). The minister may integrate the
consumption pole into the pre-existing regional concession only on expiry or revocation. -/
def mayIntegrateIntoRegional (e : LocalLicenceEnd) : Bool := e != .integration

theorem compensation_all_authorised (ext : Date) (is : List Investment)
    (h : ∀ i ∈ is, i.authorisedByDG = true) :
    compensation ext is = is.foldr (fun i acc => i.unamortised + acc) 0 := by
  unfold compensation
  rw [List.filter_eq_self.mpr (by intro i hi; simp [h i hi])]

/-! ## Art. 51 — registration of suppliers -/

/-- How a supplier's registration ended (art. 53 n.ºs 3–5). -/
inductive RegistrationEnd | caducity | revokedGrounds | revokedRenunciation
  deriving DecidableEq, Repr

/-- A past role (shareholder, board member or manager) in another supplier. -/
structure Involvement where
  roleFrom : Date
  roleTo : Date
  ended : Option RegistrationEnd

/-- Source: DL 62/2020 [decreto] art. 51 n.º 2 (vigor 2025-05-22). Impeded: in the five years before
the request, held a role in a supplier whose registration was revoked under art. 53 n.º 4. -/
def directlyImpeded (request : Date) (inv : List Involvement) : Bool :=
  inv.any fun i => i.ended == some .revokedGrounds &&
    decide (subYears request 5 ≤ i.roleTo) && decide (i.roleFrom ≤ request)

structure Applicant where
  own : List Involvement
  /-- the involvements of each of the applicant's shareholders, board members or managers -/
  officers : List (List Involvement)

/-- Source: DL 62/2020 [decreto] art. 51 n.º 3 (vigor 2025-05-22). Also impeded: an applicant one of
whose shareholders, board members or managers is impeded under n.º 2. -/
def impeded (request : Date) (a : Applicant) : Bool :=
  directlyImpeded request a.own || a.officers.any (directlyImpeded request)

/-- Source: DL 62/2020 [decreto] art. 51 n.ºs 4, 11 (vigor 2025-05-22). DGEG must refuse on impediment,
lack of habilitation (annex V) or lack of the means; granting also needs demonstrated capacity. -/
def mustRefuse (imp habilitated hasMeans : Bool) : Bool := imp || !habilitated || !hasMeans
def mayGrant (imp habilitated hasMeans capacityShown : Bool) : Bool :=
  !mustRefuse imp habilitated hasMeans && capacityShown

theorem renunciation_no_impediment (req : Date) (a b : Date) :
    directlyImpeded req [⟨a, b, some .revokedRenunciation⟩] = false ∧
    directlyImpeded req [⟨a, b, some .caducity⟩] = false := by
  simp [directlyImpeded]

/-- Business days in `(s, t]`. -/
def countBiz (C : Cal) (s t : Nat) : Nat :=
  ((List.range (t - s)).filter fun i => C.biz (s + 1 + i)).length

/-- Source: DL 62/2020 [decreto] art. 51 n.ºs 7, 9 (vigor 2025-05-22). Day after which the request is
tacitly approved: 30 days from submission, suspended from the request for elements (`req`) to their
delivery (`deliv`). Days are `Date.toDays` numbers. -/
def tacitDay (C : Cal) (sub : Nat) (susp : Option (Nat × Nat)) : Nat :=
  match susp with
  | none => cpaEnd C false sub 30
  | some (req, deliv) =>
    let k := countBiz C sub req
    if k < 30 then cpaEnd C false deliv (30 - k) else cpaEnd C false sub 30

/-- Source: DL 62/2020 [decreto] art. 51 n.º 9 (vigor 2025-05-22). Tacitly approved if no decision was
given by the last day of the period. -/
def tacitlyApproved (C : Cal) (sub : Nat) (susp : Option (Nat × Nat)) (decision : Option Nat)
    (today : Nat) : Bool :=
  decide (tacitDay C sub susp < today) &&
    (match decision with | none => true | some d => decide (tacitDay C sub susp < d))

/-- A later delivery of the requested elements never brings the tacit approval forward. -/
theorem tacit_later_delivery (C : Cal) (sub req d d' : Nat) (h : d ≤ d') :
    tacitDay C sub (some (req, d)) ≤ tacitDay C sub (some (req, d')) := by
  simp only [tacitDay]
  split
  · exact roll_mono _ (addC_mono_s _ h _)
  · exact Nat.le_refl _

/-! ## Art. 53 and art. 62 — extinction of registrations and last-resort licences -/

inductive CaducityCause | death | dissolution | insolvency | cessation | termExpiry
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 53 n.ºs 1, 3 (vigor 1900-01-01). Registrations have no term; they
lapse on death, dissolution, insolvency or cessation of activity. -/
def registrationLapses (c : CaducityCause) : Bool := c != .termExpiry

/-- Source: DL 62/2020 [decreto] art. 62 n.º 5 (vigor 1900-01-01). A last-resort licence lapses on
expiry of its term, dissolution, insolvency or cessation of activity. -/
def lastResortLicenceLapses (c : CaducityCause) : Bool := c != .death

structure DutyBreaches where
  ignoredOrdersWithoutJustification : Bool
  repeatedLegalBreaches : Bool
  repeatedInfoFailures : Bool
  otherBreach : Bool

/-- One year of inactivity: no start within a year of the title, or an interruption of a year. -/
def inactiveOneYear (title : Date) (start : Option Date) (interruptions : List (Date × Date))
    (today : Date) : Bool :=
  match start with
  | none => decide (addYears title 1 < today)
  | some s => decide (addYears title 1 < s) || interruptions.any fun (a, b) => decide (addYears a 1 ≤ b)

/-- Source: DL 62/2020 [decreto] art. 53 n.º 4 (vigor 1900-01-01). DGEG may revoke a supplier's
registration for false data or breach of duties, incl. a year of inactivity confirmed by the RNTG
operator. -/
def registrationRevocable (falseData : Bool) (b : DutyBreaches) (inactive confirmedByRNTG : Bool) : Bool :=
  falseData || b.ignoredOrdersWithoutJustification || b.repeatedLegalBreaches ||
    b.repeatedInfoFailures || b.otherBreach || (inactive && confirmedByRNTG)

/-- Source: DL 62/2020 [decreto] art. 62 n.º 6 (vigor 1900-01-01). A last-resort licence may be revoked
for breach of duties, incl. a year of inactivity confirmed by the global technical manager of the SNG. -/
def lastResortRevocable (b : DutyBreaches) (inactive confirmedByManager : Bool) : Bool :=
  b.ignoredOrdersWithoutJustification || b.repeatedLegalBreaches || b.repeatedInfoFailures ||
    b.otherBreach || (inactive && confirmedByManager)

/-- Source: DL 62/2020 [decreto] art. 53 n.º 5 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. A renunciation must be filed at least four months before the date
of effects; DGEG then revokes on that date. -/
def renunciationTimely (filed effect : Date) : Bool := decide (filed ≤ mesesAntes effect 4)

/-- Notice on 31 October for 28 February: the last day was 28 October. -/
example : renunciationTimely ⟨2025, 10, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 62/2020 [decreto] art. 53 n.º 6 (vigor 1900-01-01). The registration is personal and
non-transferable, except for corporate restructurings, which are recorded. -/
def registrationMayPass (isRestructuring recorded : Bool) : Bool := isRestructuring && recorded

/-- Source: DL 62/2020 [decreto] art. 62 n.ºs 1–3 (vigor 1900-01-01). A retail last-resort licence may be
transferred with the director-general's authorisation if the prerequisites remain; restructurings not
recorded by order are null. -/
def lastResortTransferValid (authorised prerequisitesKept : Bool) : Bool := authorised && prerequisitesKept
def restructuringActValid (recorded : Bool) : Bool := recorded

/-! ## Arts. 54, 55 — duties of suppliers -/

inductive InterruptionReason
  | fortuitous | forceMajeure | publicInterest | service | safety | clientFault | thirdPartyFault | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 54 n.º 2 a), c), m) (vigor 1900-01-01). Supply only interrupted for
the listed reasons; information updated every two years; records kept at least five years. -/
def interruptionPermitted (r : InterruptionReason) : Bool := r != .other
def nextUpdateDue (last : Date) : Date := addYears last 2
def operationRecordsKept (operation destroyed : Date) : Bool := decide (addYears operation 5 ≤ destroyed)

/-- Source: DL 62/2020 [decreto] art. 55 n.º 6 (vigor 1900-01-01). Records of relevant gas transactions
kept at least five years. -/
def transactionRecordsKept (transaction destroyed : Date) : Bool :=
  decide (addYears transaction 5 ≤ destroyed)

theorem records_same_period : transactionRecordsKept = operationRecordsKept := rfl

/-- Source: DL 62/2020 [decreto] art. 55 n.ºs 1, 2 a), 4 (vigor 1900-01-01). The reference-price
table, its publication and ERSE's publication concern clients supplied at low pressure; the prices
actually charged (n.º 2 b)) are sent for all clients. -/
def referencePriceDutyApplies (supplyPressureMbar : Nat) : Bool := isBP supplyPressureMbar

/-- Source: DL 62/2020 [decreto] art. 55 n.º 8 (vigor 1900-01-01). ERSE's recommended BP price: access
tariffs plus the reference cost of supply plus the average reference cost of gas acquisition. -/
def recommendedPrice (accessTariffs supplyCost acquisitionCost : Cents) : Cents :=
  accessTariffs + supplyCost + acquisitionCost

/-! ## Arts. 61, 65 — retail last-resort supplier -/

structure Client where
  final : Bool
  annualM3 : Nat
  vulnerable : Bool
  /-- its market supplier was prevented from operating -/
  supplierImpeded : Bool
  /-- no market offer at its location -/
  noMarketOffer : Bool

/-- Source: DL 62/2020 [decreto] art. 61 n.ºs 3–4 (vigor 1900-01-01). Clients the retail last-resort
supplier must serve: final clients ≤ 10 000 m³/year while transitional tariffs last, then vulnerable
clients; plus clients of an impeded supplier and places with no market offer. -/
def lastResortServes (transitional : Bool) (c : Client) : Bool :=
  (c.final && (if transitional then decide (c.annualM3 ≤ 10000) else c.vulnerable)) ||
    c.supplierImpeded || c.noMarketOffer

inductive Price | socialTariff | transitionalTariff | regulatedOrTransitional | socialBaseEquivalent | none
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 65 n.ºs 3 g), 4 (vigor 1900-01-01). Price applied: social tariff
to vulnerable clients; transitional tariff to final clients ≤ 10 000 m³; for no-offer places and clients
of an impeded supplier, regulated/transitional tariffs, then the sum of the relevant parcels of the base
of the social tariff. -/
def lastResortPrice (transitional : Bool) (c : Client) : Price :=
  if c.vulnerable then .socialTariff
  else if transitional && c.final && decide (c.annualM3 ≤ 10000) then .transitionalTariff
  else if c.supplierImpeded || c.noMarketOffer then
    (if transitional then .regulatedOrTransitional else .socialBaseEquivalent)
  else .none

/-- After transitional tariffs end, an ordinary small client with market offer and an active supplier
leaves the last-resort supplier. -/
theorem small_client_leaves_after_transition (m : Nat) :
    lastResortServes false ⟨true, m, false, false, false⟩ = false ∧
    lastResortPrice false ⟨true, m, false, false, false⟩ = .none := by
  simp [lastResortServes, lastResortPrice]

/-- Note: during transitional tariffs a vulnerable final client above 10 000 m³ (with market offer and an
active supplier) is outside art. 61 n.º 3, yet art. 65 n.º 3 g) gives it the social tariff. -/
theorem vulnerable_large_client_outside_61 (m : Nat) (h : m > 10000) :
    lastResortServes true ⟨true, m, true, false, false⟩ = false ∧
    lastResortPrice true ⟨true, m, true, false, false⟩ = .socialTariff := by
  simp [lastResortServes, lastResortPrice]; omega

/-- Every client the last-resort supplier serves gets a price under art. 65. -/
theorem served_has_price (t : Bool) (c : Client) (h : lastResortServes t c = true) :
    lastResortPrice t c ≠ .none := by
  cases t <;> cases hv : c.vulnerable <;> cases hf : c.final <;> cases hi : c.supplierImpeded <;>
    cases hn : c.noMarketOffer <;>
    simp_all [lastResortServes, lastResortPrice] <;> split <;> simp_all

end Law.Acts.DL_62_2020.P032
