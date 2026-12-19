import Law.Common

/-!
# Varios batch 1859: notarial electronic archive (Portaria 121/2021), free creche (Portaria 305/2022),
# Caldas da Rainha volunteer-firefighter benefits (Regulamento 1403/2024), Solenerge photovoltaic incentive
# (DLR 12/2022/A) and travellers' baggage customs rules (DL 176/1985)

## Articles formalized
* Portaria 121/2021 [corpo] arts. 3 (archive on the day of elaboration; 72 h after an impediment), 9 (chain of
  qualified signatures/seals of at most 10 years, each renewed before the previous expires), 14 (permanent
  certificate available for at least one year), 20 (access log kept two years; every access logged), 23 (entry into
  force six months after publication, effects on 2022-06-01, n.º 2 conditioning window of at most six months).
* Portaria 305/2022 [corpo] arts. 4 (what the gratuity covers and excludes; deposit at most 25 €), 5 (eligibility:
  born on or after 2021-09-01, no free vacancy, request; bordering parishes; continuity; transfers; 30-day bar and
  archiving), 7 (code issuance, payment from the following month retroactive to the request, 3-month protocol window,
  admission/exit communication, transfer admission requires prior exit communication).
* Regulamento 1403/2024 [anexo] arts. 4 (cumulative requisites), 6 (benefits: exemptions, IMI refund capped at
  100 €/year, 50 % and 15 % reductions), 7 (dossier for a)–c), 30 September enrolment proof, IMI request by the
  first working day of December, competence), 8 (10 + 10 working-day correction/hearing route), 10 (card valid to
  31 December, 10 working-day return, renewal 30 days before expiry), 11-A (transitional deadlines and 2023-07-06 to
  2024-12-31 reimbursement window), 13 (entry into force 30 days after publication).
* DLR 12/2022/A [corpo] arts. 4 (100 % of eligible expenses up to 1500 €/kW, 60 % of contracted power for legal
  persons, two CPEs per NIF per year, state-aid ceiling, 60 M€ budget), 7 (acquisition after the regulation;
  applications until 2025-08-31 or budget exhaustion), 8 (receipts within 30 days of payment), 10 (prior licensing,
  self-consumption, six-year maintenance).
* DL 176/1985 [decreto] arts. 33, 37, 38, 45, 56 (all carry the DB label ".º"; cited as `art. .º (Artigo N.º)`):
  personal-use goods and their quantity limits, household-removal exemption with the 120-day consular certificate,
  returners within one year, the 90-day window around arrival, and the 30-day clearance limit.

Nothing triaged (the triage file is empty).

## Modelling choices and readings
* Dates use `Law.Date`; "N anos/meses após" adds to the year/month field without clamping 29 February / month ends
  (`addYears`, `addMonths`). "Decorridos N dias após X" is met on X + N days. Working-day counts (Regulamento
  1403/2024) are inputs, as is the calendar of working days.
* Portaria 121/2021 art. 3 n.º 2: «devendo o arquivo eletrónico ser efetuado nas 72 horas seguintes ou logo que
  cesse o impedimento». Reading A: within 72 h after the impediment ends. Reading B: within 72 h of the elaboration,
  or, if the impediment lasts longer, as soon as it ends. B is never later than A and they coincide only when the
  impediment ends at the elaboration itself (`archive_readings_order`, `archive_readings_equal_iff`). The module
  keeps both; recorded as an ambiguity note, not a finding. Times are whole hours.
* Portaria 121/2021 art. 9: "antes de expirar" is strict (renewal at a date before the expiry date).
* Portaria 305/2022 art. 4: the item list is the article's; anything else is a free `other` item judged by the
  `optional` flag. The deposit is refundable on signature (n.º 3) and capped at 2500 cents (n.º 4).
* Portaria 305/2022 art. 5 n.º 1 a): "falta de oferta" and territorial scope are set by despacho (n.º 3): input.
  N.º 5 "salvo motivo atendível": the two listed reasons plus an open `otherGoodReason` flag.
* Portaria 305/2022 art. 7: months are indexed `y * 12 + (m - 1)`; payment starts in the month after deferral and
  covers attendance from the request month (n.os 6–7). The 3-month window of n.º 8 has no stated start: input.
* Regulamento 1403/2024 art. 4 d) "mais de um ano": strictly after the first anniversary of service start.
  Art. 6: reductions are exact (`scaled`, 10⁻⁵ cent). Art. 7 n.º 2: the eight documents are required for each of
  benefits a)–c), as written.
* DLR 12/2022/A art. 4: power in watts, so 1500 €/kW = 150 cents/W exactly; eligible expenses exclude transport.
  The state-aid ceiling of n.º 4 d) is a parameter. Art. 10 a) "previamente" read as on or before the submission day.
* DL 176/1985 art. 33: "número razoável" of films/tapes/discs and "elevado valor" are judgment inputs.

## Findings
None.

## Notes (not findings)
* Regulamento 1403/2024 is an amending regulation that republishes the original in its annex (DB [decreto] arts. 1–5;
  its own art. 5 enters into force the day after publication). Annex art. 13 «30 dias após a publicação» therefore
  speaks of the original regulation, whose publication date is not in this act: it is a parameter. Read against the
  2024-12-04 publication of the amendment, it would give 2025-01-03 (`annex_entry_if_2024_publication`), after the
  whole art. 11-A window — so that reading is not adopted.
* Regulamento 1403/2024 art. 7 n.º 5 «com exceção do disposto na alínea anterior» points to n.º 4 (a número, not an
  alínea); read as n.º 4 (IMI refund decided by the Câmara). Drafting slip.
* Portaria 305/2022 art. 7 n.º 2 refers to "condições previstas no artigo 3.º", which are the creche's own adhesion
  requirements (read in the DB); the child's eligibility is art. 5. Encoded as both being checked.
* DL 176/1985 arts. 37–38: a public official abroad on service for one year or less, who has a furnished dwelling in
  Portugal, is covered by neither the art. 37 n.º 2 b) i) exception (more than one year) nor art. 38 (no furnished
  dwelling) (`official_short_mission_gap`). This follows the stated design, so it is a note.

## Left out
* Content of the electronic platform, despachos, models of forms and cards, and duties without a decidable condition.
-/

namespace Law.Acts.Varios.P1859

open Law

theorem dle (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem dlt (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Add whole years without clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Add whole months without clamping the day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.m - 1 + k
  ⟨t.y + i / 12, i % 12 + 1, t.d⟩

/-! ## Portaria 121/2021 -/

/-- Source: Portaria 121/2021 [corpo] art. 3 n.º 1 (vigor 2023-06-28). Without impediment, a notarial document
subject to electronic archive is archived on the day it is drawn up. -/
def archiveOnTimeNormal (elaboration archived : Date) : Bool := archived == elaboration

/-- An impediment under art. 3 n.º 2: hours are absolute whole hours. -/
structure Impediment where
  elaborationHour : Nat
  ceaseHour : Nat
  /-- technical failure of the platform or other force majeure -/
  technicalOrForceMajeure : Bool
  /-- declared on the platform "logo que cessar o impedimento", with reason, type, date/hour, author -/
  declaredOnCessation : Bool

/-- Source: Portaria 121/2021 [corpo] art. 3 n.º 2 (vigor 2023-06-28). Reading A: archive within 72 h after the
impediment ceases. -/
def archiveDeadlineA (i : Impediment) : Nat := i.ceaseHour + 72

/-- Source: Portaria 121/2021 [corpo] art. 3 n.º 2 (vigor 2023-06-28). Reading B: within 72 h of elaboration or,
if the impediment lasts longer, as soon as it ceases. -/
def archiveDeadlineB (i : Impediment) : Nat := max (i.elaborationHour + 72) i.ceaseHour

/-- Source: Portaria 121/2021 [corpo] art. 3 n.º 2 (vigor 2023-06-28). Late archiving is excused only by a qualifying
impediment, declared on cessation, and archiving by the deadline (reading chosen by the caller). -/
def impededArchiveOk (deadline : Impediment → Nat) (i : Impediment) (archivedHour : Nat) : Bool :=
  i.technicalOrForceMajeure && i.declaredOnCessation && decide (archivedHour ≤ deadline i)

theorem archive_readings_order (i : Impediment) (h : i.elaborationHour ≤ i.ceaseHour) :
    archiveDeadlineB i ≤ archiveDeadlineA i := by
  unfold archiveDeadlineA archiveDeadlineB; omega

theorem archive_readings_equal_iff (i : Impediment) :
    archiveDeadlineB i = archiveDeadlineA i ↔ i.ceaseHour = i.elaborationHour := by
  unfold archiveDeadlineA archiveDeadlineB; omega

/-- A qualified electronic signature plus qualified time seal. -/
structure Seal where
  applied : Date
  expires : Date

/-- Source: Portaria 121/2021 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Each signature/seal is valid at most 10 years. -/
def sealOk (s : Seal) : Bool := decide (s.applied ≤ s.expires) && decide (s.expires ≤ addYears s.applied 10)

/-- Source: Portaria 121/2021 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Seals are applied successively, each before
the previous one expires (n.º 2: earlier data is kept, so the chain is the whole list). -/
def chainOk : List Seal → Bool
  | [] => false
  | [s] => sealOk s
  | s :: t :: rest => sealOk s && decide (t.applied < s.expires) && chainOk (t :: rest)

/-- Expiry of the last seal in the chain. -/
def lastExpiry : List Seal → Date
  | [] => ⟨0, 0, 0⟩
  | [s] => s.expires
  | _ :: t :: rest => lastExpiry (t :: rest)

/-- A valid chain leaves no day uncovered between the first application and the last expiry, so the archived
document keeps the probative value of the original throughout. -/
theorem chain_no_gap : ∀ (s : Seal) (rest : List Seal) (d : Date), chainOk (s :: rest) = true →
    s.applied ≤ d → d < lastExpiry (s :: rest) → ∃ x ∈ s :: rest, x.applied ≤ d ∧ d < x.expires := by
  intro s rest
  induction rest generalizing s with
  | nil => intro d _ h1 h2; exact ⟨s, by simp, h1, h2⟩
  | cons t rest ih =>
    intro d hc h1 h2
    simp only [chainOk, Bool.and_eq_true, decide_eq_true_eq] at hc
    obtain ⟨⟨_, hlt⟩, hc⟩ := hc
    by_cases hd : d < s.expires
    · exact ⟨s, by simp, h1, hd⟩
    · have h1' : t.applied ≤ d := by
        rw [dlt] at hd hlt; rw [dle]; omega
      obtain ⟨x, hx, hx1, hx2⟩ := ih t d hc h1' h2
      exact ⟨x, List.mem_cons_of_mem _ hx, hx1, hx2⟩

/-- Source: Portaria 121/2021 [corpo] art. 14 (vigor 1900-01-01). The permanent notarial certificate is available for
a period (set by Ordem dos Notários regulation) of not less than one year. -/
def certificatePeriodOk (start stop : Date) : Bool := decide (addYears start 1 ≤ stop)

/-- One access-log entry (art. 20 n.º 2). -/
structure AccessLog where
  accessDate : Date
  userId : Nat
  info : String

/-- Source: Portaria 121/2021 [corpo] art. 20 n.os 1-2 (vigor 1900-01-01). Every access is logged, whatever its
purpose: the log is complete iff each access has an entry. -/
def logComplete (accesses : List (Date × Nat)) (log : List AccessLog) : Bool :=
  accesses.all fun a => log.any fun e => e.accessDate == a.1 && e.userId == a.2

/-- Source: Portaria 121/2021 [corpo] art. 20 n.º 3 (vigor 1900-01-01). The log is kept for two years. -/
def logMustBeKept (e : AccessLog) (today : Date) : Bool := decide (today < addYears e.accessDate 2)

/-- Source: Portaria 121/2021 [corpo] art. 23 n.º 1 (vigor 2022-03-24). Entry into force six months after the
2021-06-09 publication. -/
def p121Publication : Date := ⟨2021, 6, 9⟩

/-- Source: Portaria 121/2021 [corpo] art. 23 n.º 1 (vigor 2022-03-24). Entry into force, six months after publication. -/
def p121EntryIntoForce : Date := addMonths p121Publication 6

/-- Source: Portaria 121/2021 [corpo] art. 23 n.º 1 (vigor 2022-03-24). Effects from 2022-06-01. -/
def p121Effects : Date := ⟨2022, 6, 1⟩

/-- Source: Portaria 121/2021 [corpo] art. 23 n.º 2 (vigor 2022-03-24). Archive on request may be conditioned by
despacho for at most six months after the effects date. -/
def onRequestMayBeConditioned (d : Date) : Bool := decide (p121Effects ≤ d) && decide (d < addMonths p121Effects 6)

/-- The Portaria is in force 174 days before it produces effects. -/
theorem p121_force_before_effects :
    p121EntryIntoForce = ⟨2021, 12, 9⟩ ∧ p121Effects.toDays - p121EntryIntoForce.toDays = 174 := by decide

/-! ## Portaria 305/2022 -/

/-- Cost items of a creche place (art. 4). -/
inductive CrecheCost
  | coreActivity      -- arts. 5 and 6 of Portaria 262/2011
  | meals | specialDietPrescribed
  | enrolmentAndInsurance
  | extendedHoursAndWeeklyExtension
  | extraProgrammeOptional
  | nappies | uniforms
  | transport
  | reservationDeposit
  | other (optional : Bool)
  deriving DecidableEq, Repr

/-- Source: Portaria 305/2022 [corpo] art. 4 n.os 1-3 (vigor 1900-01-01). Items covered by the gratuity; the rest
are borne by the parents. -/
def coveredByGratuity : CrecheCost → Bool
  | .coreActivity | .meals | .specialDietPrescribed | .enrolmentAndInsurance | .extendedHoursAndWeeklyExtension => true
  | .extraProgrammeOptional | .nappies | .uniforms | .transport | .reservationDeposit => false
  | .other optional => !optional

/-- Source: Portaria 305/2022 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Reservation deposit at most 25 €
(refunded on signature of the contract, n.º 3). -/
def depositOk (deposit : Cents) : Bool := decide (0 ≤ deposit) && decide (deposit ≤ 2500)

/-- Source: Portaria 305/2022 [corpo] art. 5 n.º 1 (vigor 2024-06-07). Birth cut-off date. -/
def birthCutoff : Date := ⟨2021, 9, 1⟩

/-- Facts of a request under art. 5. -/
structure CrecheRequest where
  birth : Date
  /-- free vacancy in the cooperation network in the parishes of n.º 1 a) (per despacho, n.º 3) -/
  freeVacancyAvailable : Bool
  requestedAtISS : Bool
  /-- already in a cooperation-network creche under the gratuity, moving to an aderente creche -/
  transferFromCooperation : Bool
  residenceOrWorkChanged : Bool
  siblingAtTarget : Bool
  otherGoodReason : Bool

/-- Source: Portaria 305/2022 [corpo] art. 5 n.º 5 (vigor 2024-06-07). Transfer from a cooperation creche is
barred unless a good, proven reason exists. -/
def transferBarred (r : CrecheRequest) : Bool :=
  r.transferFromCooperation && !(r.residenceOrWorkChanged || r.siblingAtTarget || r.otherGoodReason)

/-- Source: Portaria 305/2022 [corpo] art. 5 n.os 1 e 5 (vigor 2024-06-07). Eligibility for the pecuniary support. -/
def crecheEligible (r : CrecheRequest) : Bool :=
  decide (birthCutoff ≤ r.birth) && !r.freeVacancyAvailable && r.requestedAtISS && !transferBarred r

/-- Source: Portaria 305/2022 [corpo] art. 5 n.º 2 (vigor 2024-06-07). A creche in a parish bordering the parish of
residence (resp. work) may admit only if that parish has no free vacancy at the request date. -/
def borderingAdmissible (baseParishHasFreeVacancy : Bool) : Bool := !baseParishHasFreeVacancy

/-- Source: Portaria 305/2022 [corpo] art. 5 n.º 4 (vigor 2024-06-07). Continuity in later years, same establishment,
if the parents expressly want it. -/
def continuityGranted (sameEstablishment parentsWant : Bool) : Bool := sameEstablishment && parentsWant

/-- Outcome of a new request for another aderente creche. -/
inductive NewRequestOutcome | archived | assessed
  deriving DecidableEq, Repr

/-- Source: Portaria 305/2022 [corpo] art. 5 n.os 6-7 (vigor 2024-06-07). A new request for another aderente creche
is possible only once 30 days have passed since the previous deferral; otherwise it is archived. -/
def newRequestOutcome (previousDeferral request : Date) : NewRequestOutcome :=
  if previousDeferral.addDays 30 ≤ request then .assessed else .archived

/-- Month index `y * 12 + (m - 1)`. -/
def monthIdx (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- Source: Portaria 305/2022 [corpo] art. 7 n.os 1-2 (vigor 2023-12-12). The validation code is sent to the creche
after checking the lack of vacancy and the art. 3 conditions. -/
def codeIssued (noVacancyVerified crecheConditionsArt3 : Bool) : Bool := noVacancyVerified && crecheConditionsArt3

/-- Source: Portaria 305/2022 [corpo] art. 7 n.os 6-7 (vigor 2023-12-12). After deferral, ISS pays from the following
month, for the previous month's attendance, retroactive to the request: (first payment month, first month covered). -/
def paymentSchedule (request deferral : Date) : Nat × Nat := (monthIdx deferral + 1, monthIdx request)

/-- Source: Portaria 305/2022 [corpo] art. 7 n.º 8 (vigor 2023-12-12). Public-network creches have three months to
sign the collaboration protocol. -/
def protocolOnTime (start signed : Date) : Bool := decide (signed ≤ addMonths start 3)

/-- Source: Portaria 305/2022 [corpo] art. 7 n.º 9 (vigor 2023-12-12). Admission or exit must be communicated at the
latest in the next attendance communication after the event. -/
def movementCommOnTime (event comm nextAttendanceComm : Date) : Bool :=
  decide (event ≤ comm) && decide (comm ≤ nextAttendanceComm)

/-- Source: Portaria 305/2022 [corpo] art. 7 n.º 10 (vigor 2023-12-12). On a change of aderente creche, the new
admission can be communicated only after the previous creche communicated the exit. -/
def admissionCommPossible (changeOfCreche exitCommunicated : Bool) : Bool := !changeOfCreche || exitCommunicated

/-- The first payment covers every month from the request month to the deferral month. -/
theorem first_payment_backlog (request deferral : Date) (h : monthIdx request ≤ monthIdx deferral) :
    (paymentSchedule request deferral).1 - (paymentSchedule request deferral).2 =
      monthIdx deferral - monthIdx request + 1 := by
  unfold paymentSchedule; simp only; omega

/-! ## Regulamento 1403/2024 (Caldas da Rainha volunteer firefighters) -/

/-- Facts on a firefighter (art. 4). -/
structure Firefighter where
  age : Nat
  /-- 3.ª classe or above in the active, command or honour cadre, or trainee in probation -/
  categoryOk : Bool
  /-- active, or inactive by service accident or service-related illness -/
  situationOk : Bool
  serviceStart : Date
  homologatedCadre : Bool
  suspendedDisciplinary : Bool

/-- Source: Regulamento 1403/2024 [anexo] art. 4 (vigor 1900-01-01). Cumulative requisites at date `today`. -/
def firefighterEligible (f : Firefighter) (today : Date) : Bool :=
  decide (18 ≤ f.age) && f.categoryOk && f.situationOk && decide (addYears f.serviceStart 1 < today) &&
    f.homologatedCadre && !f.suspendedDisciplinary

/-- Source: Regulamento 1403/2024 [anexo] art. 6 n.º 1 b) (vigor 1900-01-01). IMI refund: amount paid, capped at
100 € a year, for the applicant's own permanent home held by him or a household member. -/
def imiRefund (eligibleAndDutiful ownPermanentHome heldByHousehold : Bool) (imiPaid : Cents) : Cents :=
  if eligibleAndDutiful && ownPermanentHome && heldByHousehold then max 0 (min imiPaid 10000) else 0

/-- Source: Regulamento 1403/2024 [anexo] art. 6 n.º 1 c)-e) e i) (vigor 1900-01-01). 50 % reduction: amount payable
in 10⁻⁵ cent. -/
def halfPrice (price : Cents) : Int := scaled price 50000

/-- Source: Regulamento 1403/2024 [anexo] art. 6 n.º 1 j) (vigor 1900-01-01). Thermal services 15 % off (10⁻⁵ cent);
the medical consultation fee is waived. -/
def thermalPrice (price : Cents) : Int := scaled price 85000

/-- Source: Regulamento 1403/2024 [anexo] art. 6 n.º 1 a), h) e j) (vigor 1900-01-01). Fixed water, sewage and waste
tariffs, school meals and the thermal consultation fee are waived: amount payable 0. -/
def waivedCharge (eligibleAndDutiful : Bool) (charge : Cents) : Cents := if eligibleAndDutiful then 0 else charge

theorem imi_refund_bounds (e o h : Bool) (paid : Cents) :
    0 ≤ imiRefund e o h paid ∧ imiRefund e o h paid ≤ 10000 ∧ imiRefund e o h paid ≤ max 0 paid := by
  unfold imiRefund; unfold Cents at *; split <;> omega

/-- Benefits of art. 6 n.º 1. -/
inductive Benefit | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- Source: Regulamento 1403/2024 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Benefits a)–c) need an express request
with the eight listed documents (a)–h)); the others are granted on showing the card (n.º 1). -/
def requestComplete (bn : Benefit) (docsPresent : Fin 8 → Bool) : Bool :=
  match bn with
  | .a | .b | .c => (List.finRange 8).all docsPresent
  | _ => true

/-- Source: Regulamento 1403/2024 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Enrolment proof for g) and h) by
30 September of each year. -/
def enrolmentProofOnTime (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ ⟨year, 9, 30⟩)

/-- First working day of December of year `y`, given the working-day calendar. -/
def firstWorkingDayDec (isWD : Date → Bool) (y : Nat) : Date :=
  match (List.range 31).find? (fun i => isWD ⟨y, 12, i + 1⟩) with
  | some i => ⟨y, 12, i + 1⟩
  | none => ⟨y, 12, 31⟩

/-- Source: Regulamento 1403/2024 [anexo] art. 7 n.º 4 (vigor 1900-01-01). The IMI refund request is made yearly by
the first working day of December, with the collection note and proof of payment. -/
def imiRequestOnTime (isWD : Date → Bool) (y : Nat) (submitted : Date) (withNoteAndProof : Bool) : Bool :=
  withNoteAndProof && decide (submitted ≤ firstWorkingDayDec isWD y)

/-- Deciding organ. -/
inductive Organ | president | camara
  deriving DecidableEq, Repr

/-- Source: Regulamento 1403/2024 [anexo] art. 7 n.os 4-5 (vigor 1900-01-01). The IMI refund is decided by the Câmara
Municipal; every other benefit by its President ("alínea anterior" read as n.º 4). -/
def competentOrgan : Benefit → Organ
  | .b => .camara
  | _ => .president

/-- Outcome of the appraisal route of art. 8. -/
inductive Appraisal | decision | definitiveRefusal | reconsideredDecision
  deriving DecidableEq, Repr

/-- Source: Regulamento 1403/2024 [anexo] art. 8 n.os 1-5 (vigor 1900-01-01). An irregular request may be corrected
within 10 working days; failing that, a draft refusal is notified and the applicant has 10 working days to reply,
otherwise the refusal becomes definitive. Arguments: working days taken to correct / to reply, if at all. -/
def appraisal (regular : Bool) (correctedAfter repliedAfter : Option Nat) : Appraisal :=
  if regular then .decision
  else match correctedAfter with
    | some k => if k ≤ 10 then .decision else hearing
    | none => hearing
where
  hearing : Appraisal :=
    match repliedAfter with
    | some k => if k ≤ 10 then .reconsideredDecision else .definitiveRefusal
    | none => .definitiveRefusal

/-- Late correction counts as no correction: the draft refusal then follows. -/
theorem late_correction_is_ignored (k : Nat) (hk : 10 < k) (r : Option Nat) :
    appraisal false (some k) r = appraisal false none r := by
  simp [appraisal, Nat.not_le.mpr hk]

/-- Source: Regulamento 1403/2024 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The card is valid until 31 December of
each year (the year of issue or renewal). -/
def cardValid (validYear : Nat) (today : Date) : Bool := today.y == validYear

/-- Source: Regulamento 1403/2024 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The card goes back to the fire brigade
within 10 working days of the holder losing the conditions. -/
def cardReturnOnTime (workingDaysAfterLoss : Nat) : Bool := workingDaysAfterLoss ≤ 10

/-- Source: Regulamento 1403/2024 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Renewal: the commander's declaration is
delivered at least 30 days before the card expires on 31 December. -/
def renewalOnTime (validYear : Nat) (delivered : Date) : Bool :=
  decide (delivered.addDays 30 ≤ ⟨validYear, 12, 31⟩)

example : renewalOnTime 2025 ⟨2025, 12, 1⟩ = true ∧ renewalOnTime 2025 ⟨2025, 12, 2⟩ = false := by decide

/-- Source: Regulamento 1403/2024 [anexo] art. 11-A n.º 1 (vigor 1900-01-01). For 2023 and 2024 the deadlines may be
adapted by despacho of the President. -/
def deadlinesAdaptable (year : Nat) : Bool := year == 2023 || year == 2024

/-- Source: Regulamento 1403/2024 [anexo] art. 11-A n.º 2 (vigor 1900-01-01). Amounts spent from 2023-07-06 to
2024-12-31 are reimbursed (by Câmara deliberation) to firefighters who requested benefits b) or h). -/
def transitionalReimbursable (bn : Benefit) (requested : Bool) (spent : Date) : Bool :=
  (bn == .b || bn == .h) && requested && decide (⟨2023, 7, 6⟩ ≤ spent) && decide (spent ≤ ⟨2024, 12, 31⟩)

/-- Source: Regulamento 1403/2024 [anexo] art. 13 (vigor 1900-01-01). Entry into force 30 days after publication of
the (original) regulation, whose date is a parameter. -/
def regEntryIntoForce (publication : Date) : Date := publication.addDays 30

/-- If art. 13 were counted from the 2024-12-04 publication of the amending act, the whole art. 11-A window would
precede entry into force. -/
theorem annex_entry_if_2024_publication :
    regEntryIntoForce ⟨2024, 12, 4⟩ = ⟨2025, 1, 3⟩ ∧
    ∀ s : Date, transitionalReimbursable .b true s = true → s < regEntryIntoForce ⟨2024, 12, 4⟩ := by
  refine ⟨by decide, ?_⟩
  intro s h
  simp only [transitionalReimbursable, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  have e : regEntryIntoForce ⟨2024, 12, 4⟩ = ⟨2025, 1, 3⟩ := by decide
  rw [e, dlt]; rw [dle] at h2; simp only [Date.key] at h2 ⊢; omega

/-! ## DLR 12/2022/A (Solenerge) -/

/-- Source: DLR 12/2022/A [corpo] art. 4 n.º 2 (vigor 2025-07-08). Ceiling of 1500 € per kW installed = 150 cents
per watt. -/
def capPerWatt : Cents := 150

/-- Applicant kinds of n.º 4. -/
inductive Applicant | natural | legal
  deriving DecidableEq, Repr

/-- A Solenerge application. -/
structure SolarApp where
  kind : Applicant
  /-- acquisition and installation cost of new systems bought in the EU (n.º 3) -/
  acquisitionAndInstallation : Cents
  transportCost : Cents
  installedW : Nat
  contractedW : Nat
  /-- CPEs already supported for this NIF this year (natural persons) -/
  cpesThisYear : Nat
  /-- state-aid ceiling for companies, per CPE (n.º 4 d)) -/
  stateAidCeiling : Cents

/-- Source: DLR 12/2022/A [corpo] art. 4 n.º 4 b) e c) (vigor 2025-07-08). Legal persons install at most 60 % of the
contracted power; natural persons are supported for at most two CPEs per NIF per year. -/
def solarAdmissible (a : SolarApp) : Bool :=
  match a.kind with
  | .legal => decide (100 * a.installedW ≤ 60 * a.contractedW)
  | .natural => decide (a.cpesThisYear < 2)

/-- Source: DLR 12/2022/A [corpo] art. 4 n.os 2, 3 e 4 d) (vigor 2025-07-08). Non-refundable subsidy: 100 % of
eligible expenses (transport excluded), at most 1500 €/kW, and for companies at most the state-aid ceiling. -/
def solarIncentive (a : SolarApp) : Cents :=
  if solarAdmissible a then
    let base := min (max 0 a.acquisitionAndInstallation) (capPerWatt * a.installedW)
    match a.kind with
    | .legal => min base (max 0 a.stateAidCeiling)
    | .natural => base
  else 0

/-- Source: DLR 12/2022/A [corpo] art. 4 n.º 5 (vigor 2025-07-08). Global budget of 60 000 000 €. -/
def solenergeBudget : Cents := 6000000000

/-- Transport cost never changes the incentive. -/
theorem incentive_ignores_transport (a : SolarApp) (t : Cents) :
    solarIncentive { a with transportCost := t } = solarIncentive a := rfl

/-- For a legal person the incentive never exceeds 90 cents per contracted watt (60 % × 1500 €/kW). -/
theorem legal_incentive_le_contracted (a : SolarApp) (h : a.kind = .legal) :
    solarIncentive a ≤ 90 * (a.contractedW : Int) := by
  unfold solarIncentive solarAdmissible capPerWatt
  rw [h]
  simp only
  split
  · rename_i hc
    simp only [decide_eq_true_eq] at hc
    unfold Cents at *
    omega
  · unfold Cents at *
    omega

/-- Source: DLR 12/2022/A [corpo] art. 7 n.os 1-2 (vigor 1900-01-01). Systems acquired after the regulation entered into
force; applications until 2025-08-31 or until the budget is exhausted. -/
def solarApplicationAdmissible (regulationInForce acquired submitted : Date) (budgetExhausted : Bool) : Bool :=
  decide (regulationInForce < acquired) && decide (submitted ≤ ⟨2025, 8, 31⟩) && !budgetExhausted

/-- Source: DLR 12/2022/A [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Receipts sent within 30 days of receiving the
incentive. -/
def receiptsOnTime (paid sent : Date) : Bool := decide (sent ≤ paid.addDays 30)

/-- Source: DLR 12/2022/A [corpo] art. 10 a) e c) (vigor 1900-01-01). Licensing before submission; equipment kept
working for six years from publication of the grant (faults not attributable to the beneficiary excused if reported). -/
def beneficiaryCompliant (licensed submitted grantPublished : Date) (workingUntil : Date)
    (faultNotImputableReported allEnergySelfConsumed : Bool) : Bool :=
  decide (licensed ≤ submitted) && allEnergySelfConsumed &&
    (decide (addYears grantPublished 6 ≤ workingUntil) || faultNotImputableReported)

/-! ## DL 176/1985 (travellers' baggage) -/

/-- Sports and portable equipment of art. 33 n.º 2. -/
structure TravellerKit where
  huntingGuns : Nat
  cartridges : Nat
  skiPairs : Nat
  tennisRackets : Nat
  bicycles : Nat
  canoeLengthsMm : List Nat
  cameras : Nat
  /-- films, tapes, discs in "número razoável" -/
  reasonableMedia : Bool
  /-- no reason to doubt the goods are in use -/
  inUse : Bool

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 33.º) n.º 2 (vigor 1900-01-01). Quantity limits: two hunting guns,
100 cartridges per gun, one pair of skis, two rackets, one non-motor bicycle, one canoe/kayak under 5,5 m, one camera. -/
def kitWithinLimits (k : TravellerKit) : Bool :=
  decide (k.huntingGuns ≤ 2) && decide (k.cartridges ≤ 100 * k.huntingGuns) && decide (k.skiPairs ≤ 1) &&
    decide (k.tennisRackets ≤ 2) && decide (k.bicycles ≤ 1) && decide (k.canoeLengthsMm.length ≤ 1) &&
    k.canoeLengthsMm.all (· < 5500) && decide (k.cameras ≤ 1) && k.reasonableMedia && k.inUse

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 33.º) n.º 3 (vigor 1900-01-01). Temporary import of personal
goods: n.º 1 goods if not of high value, n.º 2 goods within the limits, unless a guarantee is expressly required. -/
def temporaryImportAllowed (n1Goods highValue n2Goods : Bool) (k : TravellerKit) (guaranteeRequiredByLaw : Bool) : Bool :=
  !guaranteeRequiredByLaw && (!n1Goods || !highValue) && (!n2Goods || kitWithinLimits k)

theorem cartridges_at_most_200 (k : TravellerKit) (h : kitWithinLimits k = true) : k.cartridges ≤ 200 := by
  simp only [kitWithinLimits, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- A traveller settling in Portugal with household goods (art. 37). -/
structure Settler where
  furnishedDwellingInPT : Bool
  publicOfficialOnMission : Bool
  missionDays : Nat
  /-- consular (or Macau) certificate that the goods furnished the home abroad for more than one year -/
  goodsOverOneYear : Bool
  certificateIssued : Date
  presented : Date
  /-- quantity and quality proportionate to the holder's functions (n.º 4) -/
  proportionate : Bool

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 37.º) n.os 1-4 (vigor 1900-01-01). Household goods of a settler are
exempt if he has no furnished dwelling in Portugal (or is a public official back from more than one year of service
abroad), with a consular certificate (goods over one year in the home) valid 120 days, in proportionate quantity. -/
def householdExempt (s : Settler) : Bool :=
  (!s.furnishedDwellingInPT || (s.publicOfficialOnMission && decide (365 < s.missionDays))) &&
    s.goodsOverOneYear && decide (s.presented ≤ s.certificateIssued.addDays 120) && s.proportionate

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 38.º) (vigor 1900-01-01). A traveller back within one year gets the
same exemption if he has no furnished dwelling and the goods were his before leaving. -/
def returnerExempt (left returned : Date) (furnishedDwellingInPT ownedBeforeLeaving : Bool) : Bool :=
  decide (returned < addYears left 1) && !furnishedDwellingInPT && ownedBeforeLeaving

/-- A public official back from a mission of at most one year, who has a furnished dwelling, is exempt under
neither art. 37 nor art. 38. -/
theorem official_short_mission_gap (s : Settler) (left returned : Date) (owned : Bool)
    (hf : s.furnishedDwellingInPT = true) (hm : s.missionDays ≤ 365) :
    householdExempt s = false ∧ returnerExempt left returned s.furnishedDwellingInPT owned = false := by
  constructor
  · simp [householdExempt, hf, Nat.not_lt.mpr hm]
  · simp [returnerExempt, hf]

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 45.º) (vigor 1900-01-01). Baggage must enter within 90 days before
or after the traveller's arrival, unless the customs director extends the period in an exceptional case. -/
def baggageWindowOk (arrival baggageEntry : Date) (extendedByDirector : Bool) : Bool :=
  extendedByDirector ||
    (decide (arrival.toDays ≤ baggageEntry.toDays + 90) && decide (baggageEntry.toDays ≤ arrival.toDays + 90))

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 56.º) (vigor 1900-01-01). Baggage not cleared within 30 days of its
entry into the customs office is sealed, listed and sent to the deposit. -/
def sentToDeposit (entry today : Date) (cleared : Bool) : Bool :=
  !cleared && decide (entry.addDays 30 < today)

end Law.Acts.Varios.P1859
