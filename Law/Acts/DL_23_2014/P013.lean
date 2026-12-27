import Law.Common
import Law.Prazos.Counting

/-!
# DL 23/2014 (regime of artistic shows and recintos), batch 013

## Articles formalized (all in `[corpo]`)
* 3 (promoter registration: duty, non-profit occasional exemption ≤ 3 shows/year, 5 business-day update,
  lapse after two consecutive years of inactivity),
* 5 (prior communication of shows: duty, cinema exemption, submission up to the start, 8-day fee reduction,
  e-mail fallback when the portal is down),
* 8-A, 8-B (free companion ticket for persons with disability; proof by AMIM ≥ 60 %; 31 January report),
* 9 (ticket refunds: causes, force-majeure exception, 30 days from IGAC notification),
* 13 (works on recintos exempt from RJUE control: 20 business-day IGAC opinion with tacit approval,
  suspension for clarifications, inspection commission, 10 business-day re-inspection, embargo lapse),
* 17 (initial inspections and tacit conversion of the provisional DIR), 18 (annotations, 5 business days,
  revocation after more than one year of inactivity), 20 (five-yearly periodic inspection, 60-day notice,
  30-day fee payment on pain of revocation),
* 24 (classification decision in 15 business days, appeal in 10), 25 (age tiers), 26 (under-3s only at
  «Para todos os públicos» with capacity reduced by 20 %), 27 (default classifications; highest tier for
  cross-over shows), 31 (theatre / opera: default 16+ for improvised or foreign-language shows),
* 29, 29-A (videogram and online classification: completion deadlines, instruction date, covers,
  prior authorisation), 30 (Portuguese titles: exceptions, one-year reservation),
* 34 (at least two reserved inspection seats, release one hour before), 35 (fee exemptions for promoter
  registration, 60-day publication), 36 (the two coima frames and the provisions in each),
  37 (accessory sanctions ≤ 2 years), 38 (split of coima proceeds 10 / 30 / 60),
* 40 (portaria due 90 days after entry into force), 41 (transitional rules for old licences).

## Modelling choices and readings
* Art. 18 n.º 3: «inatividade do recinto por período superior a um ano» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the year ends.
* Business-day deadlines are counted on an abstract business-day index (`Nat`); calendar-day deadlines on a
  calendar-day index. A tacit effect "após" the deadline arises on the first day strictly after it.
* Judgments ("força maior", "motivo", "parecer em contrário", "proposta fundamentada") are `Bool` inputs.
* Art. 25 «Para maiores de N anos» is read inclusively (age ≥ N), the usual reading of the scale; under a
  strict reading a child of exactly N would be excluded. The two readings differ only at age = N
  (`tier_readings_differ_only_at_boundary`).
* Art. 26: the 20 % reduction is kept exact by cross-multiplying (`5·spectators ≤ 4·capacity`), counting all
  spectators (n.º 2).
* Art. 36: provisions are coded as (article, letter suffix, number), number 0 = the whole article
  (art. 9 is listed whole). The two lists are disjoint (`coima_lists_disjoint`).
* Art. 40 / 41 n.º 2: publication 2014-02-14 (DB header); entry into force read from art. 47 ("no prazo de
  60 dias após a respetiva publicação"), modelled as publication + 60 calendar days = 2014-04-15. Both
  transitional deadlines expired long before the snapshot (`portaria_deadline_spent`).

## Notes (not findings)
* Art. 8-A n.º 4 refers to "os espaços culturais referidos no n.º 1", but n.º 1 names no spaces; the venues
  are those of art. 8 n.º 9 (to which n.º 1 points). Drafting slip, no change in rule.
* Art. 8-B b): for foreign citizens, the alternative "documento médico que ateste o grau de incapacidade"
  states no threshold. Read literally, any degree suffices, unlike the 60 % for residents
  (`foreign_literal_reading_no_threshold`); read with a) it requires the same 60 %. Both readings are kept;
  treated as an ambiguity, not claimed as a finding.
* Art. 9 n.º 5 only sets a refund deadline counted from an IGAC decision (n.º 4, on complaint). For refunds
  that need no IGAC decision, the article sets no deadline. Noted only.
* Art. 9 n.º 2: force majeure excuses only interruption after the start, never non-performance or
  programme change (`force_majeure_never_excuses_cancellation`). Policy choice.
* Art. 29 n.º 4 says 5 / 10 "dias úteis"; art. 29-A n.º 4 says 5 / 10 "dias" for the same step. Kept as written.
* Art. 35 n.º 4 e) exempts "espetáculos" from the promoter-registration fee, which is due per promoter;
  modelled as an exemption when the promoter's shows are wholly charitable.
* Art. 17: n.º 3 covers only the case where a vistoria took place or was requested; what happens to the
  provisional DIR when IGAC orders no vistoria is not in this article (art. 16, outside the batch).

## Findings
None.

## Left out
* Art. 3 n.º 7 and art. 5 n.os 7-13 (circus authorisation, fire picket, bullfights, open-data, interoperability,
  authentication): organisational, no decidable condition beyond what is encoded.
* Art. 13 n.º 3, art. 29 n.º 1 / 29-A n.º 2 / 31 n.º 3 (lists of documents) are encoded only as completeness
  flags. Art. 34 n.os 1-4, 7 and art. 35 n.os 1-3, 6 (competence, revenue, payment channel): organisational.
-/

namespace Law.Acts.DL_23_2014.P013

open Law

/-! ## Art. 3: promoter registration -/

/-- A promoter of artistic shows, as far as art. 3 cares. -/
structure Promoter where
  establishedInPT : Bool
  nonProfit : Bool
  showsPerYear : Nat
  deriving Repr

/-- Source: DL 23/2014 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Non-profit bodies promoting at most three shows a year ("ocasional") are not subject to registration. -/
def registrationExempt (p : Promoter) : Bool := p.nonProfit && decide (p.showsPerYear ≤ 3)

/-- Source: DL 23/2014 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Promoters established in Portugal must file a prior communication with IGAC for registration (unless exempt under n.º 6). -/
def mustRegister (p : Promoter) : Bool := p.establishedInPT && !registrationExempt p

/-- Source: DL 23/2014 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Updates to the registration elements are due within 5 business days of the change (business-day index). -/
def promoterUpdateOnTime (changeBD commBD : Nat) : Bool := decide (commBD ≤ changeBD + 5)

/-- Source: DL 23/2014 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Registration has no term and lapses when IGAC verifies two consecutive years (24 months) of inactivity. -/
def registrationLapses (igacVerifies : Bool) (consecutiveInactiveMonths : Nat) : Bool :=
  igacVerifies && decide (24 ≤ consecutiveInactiveMonths)

/-- The fourth show in a year ends the non-profit exemption. -/
theorem fourth_show_needs_registration (p : Promoter) (h1 : p.establishedInPT = true)
    (h2 : 4 ≤ p.showsPerYear) : mustRegister p = true := by
  simp [mustRegister, registrationExempt, h1]; omega

/-! ## Art. 5: prior communication of each show -/

/-- Source: DL 23/2014 [corpo] art. 5 n.º 1 (vigor 2019-07-10). Every artistic show needs a prior communication to the municipality by its promoter, established in Portugal or not, except under n.º 3. -/
def showCommunicationRequired (cinemaByLicensedDistributor : Bool) : Bool := !cinemaByLicensedDistributor

/-- Source: DL 23/2014 [corpo] art. 5 n.º 3 (vigor 2019-07-10). Exemption: public exhibition of cinematographic works by entities holding a prior IGAC distribution authorisation or licence. -/
def cinemaExempt (isFilmExhibition hasIgacDistributionLicence : Bool) : Bool :=
  isFilmExhibition && hasIgacDistributionLicence

/-- Source: DL 23/2014 [corpo] art. 5 n.º 4 (vigor 2019-07-10). The communication is submitted up to the start of the show (any time index); via ePortugal, or by e-mail to IGAC when the portal is unavailable (n.º 14). -/
def showCommunicationValid (submitT startT : Nat) (viaPortal portalDown viaEmail : Bool) : Bool :=
  decide (submitT ≤ startT) && (viaPortal || (portalDown && viaEmail))

/-- Source: DL 23/2014 [corpo] art. 5 n.º 6 (vigor 2019-07-10). Communications made at least eight days ahead get a fee reduction (calendar-day index). -/
def feeReductionEligible (submitDay showDay : Nat) : Bool := decide (submitDay + 8 ≤ showDay)

/-- A communication that earns the reduction is necessarily on time. -/
theorem reduction_implies_on_time (s d : Nat) (h : feeReductionEligible s d = true) : s ≤ d := by
  simp [feeReductionEligible] at h; omega

/-- Art. 5 n.º 1 binds non-established promoters too, while art. 3 registration does not: a foreign
promoter must communicate each show but need not register. -/
theorem foreign_promoter_communicates_but_not_registers (p : Promoter) (h : p.establishedInPT = false) :
    mustRegister p = false ∧ showCommunicationRequired false = true := by
  simp [mustRegister, h, showCommunicationRequired]

/-! ## Arts. 8-A and 8-B: free companion ticket -/

/-- Residence of the person with disability (art. 8-B). -/
inductive Residence | residentPT | foreign
  deriving DecidableEq, Repr

/-- Evidence presented under art. 8-B. -/
structure DisabilityProof where
  residence : Residence
  amimDegree : Nat              -- AMIM incapacity degree, percent
  equivalentDocDegree : Nat     -- degree shown on an equivalent foreign document (0 if none)
  medicalDocDegree : Option Nat -- degree attested by a medical document, if any
  deriving Repr

/-- Source: DL 23/2014 [corpo] art. 8-B (vigor 2026-03-10). Residents: AMIM with degree ≥ 60 %; foreigners: an equivalent document or a medical document attesting the degree. Literal reading: no threshold on the medical document. -/
def disabilityProvenLiteral (d : DisabilityProof) : Bool :=
  match d.residence with
  | .residentPT => decide (60 ≤ d.amimDegree)
  | .foreign => decide (60 ≤ d.equivalentDocDegree) || d.medicalDocDegree.isSome

/-- Source: DL 23/2014 [corpo] art. 8-B (vigor 2026-03-10). Reading in which the foreign medical document must attest the same ≥ 60 % degree as a). -/
def disabilityProvenStrict (d : DisabilityProof) : Bool :=
  match d.residence with
  | .residentPT => decide (60 ≤ d.amimDegree)
  | .foreign => decide (60 ≤ d.equivalentDocDegree) ||
      (match d.medicalDocDegree with | some g => decide (60 ≤ g) | none => false)

/-- Under the literal reading a foreigner with a medical document attesting 10 % qualifies, whereas a
resident with an AMIM of 59 % does not; under the strict reading neither does. -/
theorem foreign_literal_reading_no_threshold :
    disabilityProvenLiteral ⟨.foreign, 0, 0, some 10⟩ = true ∧
    disabilityProvenStrict ⟨.foreign, 0, 0, some 10⟩ = false ∧
    disabilityProvenLiteral ⟨.residentPT, 59, 0, none⟩ = false := by decide

/-- The strict reading is narrower than the literal one. -/
theorem strict_implies_literal (d : DisabilityProof) (h : disabilityProvenStrict d = true) :
    disabilityProvenLiteral d = true := by
  cases d with
  | mk r a e m =>
    cases r <;> cases m <;> simp_all [disabilityProvenStrict, disabilityProvenLiteral]

/-- Venue and ticket facts for the companion right. -/
structure CompanionCase where
  continental : Bool
  fixedArtisticVenue : Bool
  publicManaged : Bool          -- AP, public business sector or their foundations (art. 8 n.º 9)
  disabilityProven : Bool       -- per art. 8-B, under the chosen reading
  issuedWithPwdTicket : Bool    -- same session, date and time (art. 8 n.º 10)
  deriving Repr

/-- Source: DL 23/2014 [corpo] art. 8 n.º 10 (vigor 2026-03-10). The companion ticket is valid only when issued together with the ticket of the person with disability for the same session. -/
def companionTicketValid (c : CompanionCase) : Bool := c.issuedWithPwdTicket

/-- Source: DL 23/2014 [corpo] art. 8-A n.º 1 (vigor 2026-03-10). One companion has the right to one free ticket, within the venues of art. 8 n.º 9 (continental, fixed, publicly managed) and with disability proven per art. 8-B. -/
def companionFreeTickets (c : CompanionCase) : Nat :=
  if c.continental && c.fixedArtisticVenue && c.publicManaged && c.disabilityProven && companionTicketValid c
  then 1 else 0

/-- Source: DL 23/2014 [corpo] art. 8-A n.º 4 (vigor 2026-03-10). Venue managers send IGAC and INR the previous year's ticket data by 31 January of each year. -/
def companionReportDue (reportYear : Nat) : Date := ⟨reportYear, 1, 31⟩

/-- Data for year `y` are due on 31 January of `y + 1`, i.e. after the year closes. -/
theorem companion_report_after_year (y : Nat) :
    (⟨y, 12, 31⟩ : Date) < companionReportDue (y + 1) := by
  show y * 10000 + 12 * 100 + 31 < (y + 1) * 10000 + 1 * 100 + 31
  omega

/-! ## Art. 9: refunds -/

/-- Causes giving rise to a refund (art. 9 n.º 1). -/
inductive RefundCause | notHeldAsScheduled | programmeOrMainArtistChanged | interrupted
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Force majeure: unforeseeable events whose effects are independent of the promoter's will. -/
def forceMajeure (unforeseeable independentOfPromoter : Bool) : Bool := unforeseeable && independentOfPromoter

/-- Source: DL 23/2014 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The promoter must refund the ticket price; n.º 2: not for an interruption due to force majeure occurring after the start. -/
def mustRefund (c : RefundCause) (fm afterStart : Bool) : Bool :=
  match c with
  | .interrupted => !(fm && afterStart)
  | _ => true

/-- Source: DL 23/2014 [corpo] art. 9 n.º 5 (vigor 1900-01-01). A refund is due within 30 days of notification of IGAC's decision (calendar-day index). -/
def refundDeadline (notificationDay : Nat) : Nat := notificationDay + 30

/-- Force majeure never excuses cancellation or a change of programme. -/
theorem force_majeure_never_excuses_cancellation (fm a : Bool) :
    mustRefund .notHeldAsScheduled fm a = true ∧ mustRefund .programmeOrMainArtistChanged fm a = true := by
  simp [mustRefund]

/-- The only case without refund is an interruption by force majeure after the start. -/
theorem no_refund_iff (c : RefundCause) (fm a : Bool) :
    mustRefund c fm a = false ↔ (c = .interrupted ∧ fm = true ∧ a = true) := by
  cases c <;> cases fm <;> cases a <;> simp [mustRefund]

/-! ## Art. 13: works exempt from RJUE prior control -/

/-- Opinion outcome. -/
inductive Opinion | favourable | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). IGAC opinion due 20 business days after the request, extended by any suspension for clarifications (n.º 4); afterwards silence counts as a favourable opinion. -/
def opinionDue (requestBD suspendedBD : Nat) : Nat := requestBD + 20 + suspendedBD

/-- Source: DL 23/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Opinion in force at business day `today`: the express one, or a tacit favourable one once the deadline has passed. -/
def opinionAt (express : Option Opinion) (requestBD suspendedBD today : Nat) : Option Opinion :=
  match express with
  | some o => some o
  | none => if opinionDue requestBD suspendedBD < today then some .favourable else none

/-- Source: DL 23/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Public-administration works on recintos may start only after a (possibly tacit) favourable opinion. -/
def worksMayStart (express : Option Opinion) (requestBD suspendedBD today : Nat) : Bool :=
  opinionAt express requestBD suspendedBD today == some .favourable

/-- Source: DL 23/2014 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Clarifications are due within 10 business days of the notification. -/
def clarificationOnTime (notifBD replyBD : Nat) : Bool := decide (replyBD ≤ notifBD + 10)

/-- Source: DL 23/2014 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Inspection commission: at least two members, at least one trained in civil engineering or architecture (also art. 17 n.º 1). -/
def commissionOk (members engOrArch : Nat) : Bool := decide (2 ≤ members) && decide (1 ≤ engOrArch) && decide (engOrArch ≤ members)

/-- Source: DL 23/2014 [corpo] art. 13 n.º 6 (vigor 1900-01-01). A conformity inspection to lift a ban or embargo takes place within 10 business days of the (paid) request. -/
def reinspectionDue (requestBD : Nat) : Nat := requestBD + 10

/-- Source: DL 23/2014 [corpo] art. 13 n.º 7 (vigor 1900-01-01). The embargo lapses without an express decision within 10 business days of the inspection or of the new project. -/
def embargoLapsed (triggerBD : Nat) (expressDecision : Bool) (today : Nat) : Bool :=
  !expressDecision && decide (triggerBD + 10 < today)

/-- Silence never blocks works for ever: on the day after the (suspended) deadline they may start. -/
theorem tacit_opinion_lets_works_start (r s : Nat) :
    worksMayStart none r s (r + 20 + s + 1) = true := by
  simp [worksMayStart, opinionAt, opinionDue]

/-- An express unfavourable opinion is never overridden by the tacit rule. -/
theorem unfavourable_blocks (r s t : Nat) : worksMayStart (some .unfavourable) r s t = false := by
  simp [worksMayStart, opinionAt]

/-! ## Art. 17: initial inspections -/

/-- Source: DL 23/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). IGAC may order an inspection within 20 business days of receiving a regular communication. -/
def initialInspectionTimely (receiptBD orderBD : Nat) : Bool := decide (orderBD ≤ receiptBD + 20)

/-- Source: DL 23/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). A second inspection takes place within 20 business days of the (paid) request. -/
def secondInspectionDue (requestBD : Nat) : Nat := requestBD + 20

/-- Source: DL 23/2014 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Without express decision within 20 business days after the first or second inspection (or the request for a new one) the provisional DIR becomes definitive. -/
def dirDefinitiveTacit (anchorBD : Nat) (expressDecision : Bool) (today : Nat) : Bool :=
  !expressDecision && decide (anchorBD + 20 < today)

/-! ## Art. 18: annotations to the DIR -/

/-- Elements whose change must be annotated (art. 18 n.º 1). -/
inductive DirElement | recinto | owner | operator
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The operator communicates the change within 5 business days. -/
def annotationOnTime (changeBD commBD : Nat) : Bool := decide (commBD ≤ changeBD + 5)

/-- Source: DL 23/2014 [corpo] art. 18 n.º 3 (vigor 1900-01-01). IGAC revokes the DIR when the
recinto is inactive for more than one year.

`today` is the day the inactivity ended, or the current day while it lasts. -/
def dirRevokedForInactivity (inactiveSince today : Date) : Bool :=
  decide (Law.Prazos.addMonths inactiveSince 12 < today)

/-- Inactive since 10 January 2025: the DIR is revoked from 11 January 2026 on. -/
example : [10, 11].map (fun d => dirRevokedForInactivity ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩) =
    [false, true] := by
  decide

/-- An inactivity as long as the two years that lapse a promoter's registration (art. 3 n.º 5)
would already revoke a DIR. -/
theorem dir_revoked_before_registration_lapses (since today : Date)
    (h : Law.Prazos.addMonths since 24 ≤ today) :
    dirRevokedForInactivity since today = true := by
  have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := fun y m => by
    unfold Date.daysInMonth
    split
    case h_1 => split <;> omega
    all_goals omega
  have h12 : (Law.Prazos.addMonths since 12).key < (Law.Prazos.addMonths since 24).key := by
    simp only [Law.Prazos.addMonths, Date.key]
    have := hd (since.y + (since.m - 1 + 12) / 12) ((since.m - 1 + 12) % 12 + 1)
    omega
  exact decide_eq_true (Nat.lt_of_lt_of_le h12 h)

/-! ## Art. 20: periodic inspection -/

/-- Source: DL 23/2014 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The `k`-th periodic inspection (k = 0 first) falls 5·(k+1) years after opening to the public (n.º 3). -/
def periodicInspectionYear (openingYear k : Nat) : Nat := openingYear + 5 * (k + 1)

/-- Source: DL 23/2014 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Notice of the inspection 60 days ahead; fee to be paid within 30 days of the notice, failing which the DIR is revoked. -/
def inspectionDay (noticeDay : Nat) : Nat := noticeDay + 60

/-- Source: DL 23/2014 [corpo] art. 20 n.º 4 (vigor 1900-01-01). DIR revoked when the fee is not paid within 30 days of the notice. -/
def dirRevokedForFee (noticeDay : Nat) (paidDay : Option Nat) : Bool :=
  match paidDay with
  | some p => decide (noticeDay + 30 < p)
  | none => true

/-- The payment deadline closes 30 days before the inspection. -/
theorem fee_deadline_before_inspection (n : Nat) : n + 30 + 30 = inspectionDay n := by
  show n + 30 + 30 = n + 60; omega

/-- Inspections are exactly five years apart. -/
theorem inspections_five_years_apart (y k : Nat) :
    periodicInspectionYear y (k + 1) = periodicInspectionYear y k + 5 := by
  simp [periodicInspectionYear]; omega

/-! ## Art. 24: classification procedure -/

/-- Source: DL 23/2014 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Classification decided within 15 business days of the regular request. -/
def classificationDue (requestBD : Nat) : Nat := requestBD + 15

/-- Source: DL 23/2014 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Appeal to the culture minister within 10 business days of notification. -/
def classificationAppealTimely (notifBD appealBD : Nat) : Bool := decide (appealBD ≤ notifBD + 10)

/-- Source: DL 23/2014 [corpo] art. 24 n.º 3 (vigor 1900-01-01). On silence (deadline passed, no decision), the applicant may sue for the act owed. -/
def mayActForActOwed (requestBD : Nat) (decided : Bool) (today : Nat) : Bool :=
  !decided && decide (classificationDue requestBD < today)

/-! ## Arts. 25-27 and 31: age classification -/

/-- Age tiers (art. 25 n.os 1 and 3). -/
inductive Tier | all | m3 | m6 | m12 | m14 | m16 | m18 | m18porn
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Minimum age of each tier; «pornográfico» (n.º 3) is a sub-class of 18+. -/
def Tier.minAge : Tier → Nat
  | .all => 0 | .m3 => 3 | .m6 => 6 | .m12 => 12 | .m14 => 14 | .m16 => 16 | .m18 => 18 | .m18porn => 18

/-- Rank of a tier for ordering (pornographic above plain 18+). -/
def Tier.rank : Tier → Nat
  | .all => 0 | .m3 => 1 | .m6 => 2 | .m12 => 3 | .m14 => 4 | .m16 => 5 | .m18 => 6 | .m18porn => 7

/-- Inclusive reading: «Para maiores de N anos» admits age ≥ N. -/
def admitsInclusive (t : Tier) (age : Nat) : Bool := decide (t.minAge ≤ age)

/-- Strict reading: admits age > N (except «todos os públicos»). -/
def admitsStrict (t : Tier) (age : Nat) : Bool := t == .all || decide (t.minAge < age)

theorem minAge_monotone (a b : Tier) (h : a.rank ≤ b.rank) : a.minAge ≤ b.minAge := by
  cases a <;> cases b <;> simp [Tier.rank, Tier.minAge] at h ⊢

/-- The two readings of «maiores de N» differ only for a child aged exactly N. -/
theorem tier_readings_differ_only_at_boundary (t : Tier) (age : Nat)
    (h : admitsInclusive t age ≠ admitsStrict t age) : age = t.minAge ∧ t ≠ .all := by
  by_cases ht : t = .all
  · subst ht; simp [admitsInclusive, admitsStrict, Tier.minAge] at h
  · refine ⟨?_, ht⟩
    have hs : admitsStrict t age = decide (t.minAge < age) := by
      cases t <;> simp_all [admitsStrict]
    rw [hs] at h; unfold admitsInclusive at h
    apply Classical.byContradiction; intro hne
    apply h
    by_cases h1 : t.minAge < age
    · simp [h1, Nat.le_of_lt h1]
    · have : ¬ t.minAge ≤ age := by omega
      simp [h1, this]

/-- Source: DL 23/2014 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Under-3s may attend only «Para todos os públicos» shows and only with capacity reduced by 20 %, counting all spectators of any age (n.º 2). -/
def under3Allowed (t : Tier) (capacity spectators : Nat) : Bool :=
  t == .all && decide (5 * spectators ≤ 4 * capacity)

/-- With a 500-seat recinto at most 400 spectators may attend when under-3s are present. -/
theorem under3_example : under3Allowed .all 500 400 = true ∧ under3Allowed .all 500 401 = false := by decide

/-- Kinds of show with a default classification (art. 27 n.º 1). -/
inductive ShowKind | circus | musicDanceSport | bullfight | discotheque | other
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Default tiers, unless the commission decides otherwise (`override`); n.º 4 alterations are also captured by `override`. -/
def defaultTier (k : ShowKind) (override : Option Tier) : Option Tier :=
  match override with
  | some t => some t
  | none =>
    match k with
    | .circus => some .m3
    | .musicDanceSport => some .m6
    | .bullfight => some .m12
    | .discotheque => some .m16
    | .other => none

/-- Higher of two tiers. -/
def Tier.max (a b : Tier) : Tier := if a.rank ≤ b.rank then b else a

/-- Source: DL 23/2014 [corpo] art. 27 n.º 2 (vigor 1900-01-01). A cross-over show (or simultaneous shows without separable audiences, n.º 3) takes the highest tier among its parts. -/
def crossoverTier : List Tier → Tier
  | [] => .all
  | t :: ts => Tier.max t (crossoverTier ts)

theorem crossover_ge_each (ts : List Tier) (t : Tier) (h : t ∈ ts) :
    t.rank ≤ (crossoverTier ts).rank := by
  induction ts with
  | nil => cases h
  | cons a as ih =>
    simp only [crossoverTier, Tier.max]
    cases h with
    | head => split <;> omega
    | tail _ hm => have := ih hm; split <;> omega

/-- Source: DL 23/2014 [corpo] art. 31 n.º 4 (vigor 1900-01-01). Theatre without prior written text or improvisation: 16+ unless the commission decides otherwise on the promoter's reasoned proposal; n.º 5: same for foreign-language theatre or opera unless the promoter's reasoned proposal is accepted. -/
def theatreDefaultTier (noTextOrImprov foreignLanguage : Bool) (accepted : Option Tier) : Option Tier :=
  match accepted with
  | some t => some t
  | none => if noTextOrImprov || foreignLanguage then some .m16 else none

/-! ## Arts. 29, 29-A and 30: videograms, online works, titles -/

/-- Source: DL 23/2014 [corpo] art. 29 n.º 4 (vigor 1900-01-01). IGAC invites completion within 5 business days of receipt; the applicant has at most 10 business days to complete. -/
def videogramInviteTimely (receiptBD inviteBD : Nat) : Bool := decide (inviteBD ≤ receiptBD + 5)

/-- Source: DL 23/2014 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Completion by the applicant within 10 business days of the invitation. -/
def videogramCompletionTimely (inviteBD supplyBD : Nat) : Bool := decide (supplyBD ≤ inviteBD + 10)

/-- Source: DL 23/2014 [corpo] art. 29 n.º 5 (vigor 1900-01-01). The file counts as instructed only on receipt of the last missing element. -/
def instructedOn (receipt : Nat) (missingReceipts : List Nat) : Nat := missingReceipts.foldl Nat.max receipt

/-- Source: DL 23/2014 [corpo] art. 29 n.º 8 (vigor 1900-01-01). Cover contents: always tier and title (n.º 7); a pornographic videogram's cover carries only tier, title and distributor. -/
def coverOk (t : Tier) (hasTier hasTitle hasOtherThanDistributor : Bool) : Bool :=
  hasTier && hasTitle && (t != .m18porn || !hasOtherThanDistributor)

/-- Source: DL 23/2014 [corpo] art. 29 n.º 12 (vigor 1900-01-01). A videogram may be made available or shown only if IGAC authorised its distribution (n.º 9); otherwise physical copies are seized (n.º 13). -/
def videogramMayCirculate (igacAuthorised : Bool) : Bool := igacAuthorised

/-- Source: DL 23/2014 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Previously classified content keeps its classification (also art. 29-A n.º 5). -/
def classificationOf (previous : Option Tier) (fresh : Tier) : Tier := previous.getD fresh

/-- Source: DL 23/2014 [corpo] art. 29-A n.º 4 (vigor 1900-01-01). For online works IGAC notifies within 5 days of receipt and grants at most 10 days to complete. -/
def onlineCompletionTimely (receipt notif supply : Nat) : Bool :=
  decide (notif ≤ receipt + 5) && decide (supply ≤ notif + 10)

/-- Source: DL 23/2014 [corpo] art. 29-A n.º 1 (vigor 1900-01-01). Making works available through a digital offer requires an age classification. -/
def onlineOfferOk (classified : Bool) : Bool := classified

/-- The instruction date is never before the initial receipt. -/
theorem instructed_ge_receipt (r : Nat) (ms : List Nat) : r ≤ instructedOn r ms := by
  induction ms generalizing r with
  | nil => simp [instructedOn]
  | cons m ms ih =>
    simp only [instructedOn, List.foldl] at *
    have := ih (Nat.max r m)
    have : r ≤ Nat.max r m := Nat.le_max_left r m
    omega

/-- Exceptions to the Portuguese-title rule (art. 30 n.º 3). -/
inductive TitleException | literal | translatedBookKeepsTitle | namesPlacesIdioms | sameOriginalTitle
  | untranslatable | authorRefuses | authorisedReuse
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 30 n.º 2 (vigor 1900-01-01). The title must be in Portuguese and not equal to an existing one, unless a demonstrated n.º 3 exception applies; n.º 6: imported videograms are outside the article. -/
def titleOk (importedVideogram portugueseTitle titleIsNew : Bool) (exc : Option TitleException) : Bool :=
  importedVideogram || exc.isSome || (portugueseTitle && titleIsNew)

/-- Source: DL 23/2014 [corpo] art. 30 n.º 4 (vigor 1900-01-01). A Portuguese title reservation lasts at most one year before distribution in Portugal. -/
def reservationValid (reserved distribution : Date) : Bool :=
  decide (reserved ≤ distribution) && decide (distribution ≤ ⟨reserved.y + 1, reserved.m, reserved.d⟩)

/-! ## Art. 34: reserved inspection seats -/

/-- Source: DL 23/2014 [corpo] art. 34 n.º 5 (vigor 2019-07-10). At least two seats are reserved for inspecting entities. -/
def reservedSeatsOk (reserved : Nat) : Bool := decide (2 ≤ reserved)

/-- Source: DL 23/2014 [corpo] art. 34 n.º 6 (vigor 2019-07-10). Reserved seats not requested by one hour before the start may be sold (minutes before start). -/
def mayReleaseReserved (requestedByCutoff : Bool) (minutesBeforeStart : Nat) : Bool :=
  !requestedByCutoff && decide (minutesBeforeStart ≤ 60)

/-! ## Art. 35: fees -/

/-- Payers exempt from the IGAC promoter-registration fee (art. 35 n.º 4). -/
inductive PayerKind | centralState | localAuthority | publicUtilityArtistic | ipss | charitableShows | other
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 35 n.º 4 (vigor 2019-07-10). Exemptions from the registration fee: central State, local authorities and local companies, public-utility bodies with artistic aims, IPSS, wholly charitable shows. -/
def registrationFeeExempt : PayerKind → Bool
  | .other => false
  | _ => true

/-- Source: DL 23/2014 [corpo] art. 35 n.º 5 (vigor 2019-07-10). Municipal fees are published on ePortugal within 60 days of the municipality's communication. -/
def feePublicationTimely (commDay pubDay : Nat) : Bool := decide (pubDay ≤ commDay + 60)

/-! ## Art. 36: coimas -/

/-- Kind of offender. -/
inductive Offender | singular | colectiva
  deriving DecidableEq, Repr

/-- The two coima frames (n.º 1 and n.º 2). -/
inductive Band | n1 | n2
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 36 n.º 1 (vigor 2026-03-10). Coima frames in cents: n.º 1 250-2 500 € / 500-15 000 €; n.º 2 600-3 000 € / 1 200-30 000 €. -/
def coimaFrame : Band → Offender → Cents × Cents
  | .n1, .singular => (25000, 250000)
  | .n1, .colectiva => (50000, 1500000)
  | .n2, .singular => (60000, 300000)
  | .n2, .colectiva => (120000, 3000000)

/-- A provision of DL 23/2014: article, letter suffix (0 none, 1 = A), number (0 = whole article). -/
structure Prov where
  art : Nat
  suf : Nat
  n : Nat
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 36 n.º 1 (vigor 2026-03-10). Provisions whose breach falls in the n.º 1 frame. -/
def band1Provs : List Prov :=
  [⟨3,0,4⟩, ⟨4,0,2⟩, ⟨6,0,1⟩, ⟨6,0,4⟩, ⟨7,0,1⟩, ⟨7,0,3⟩, ⟨8,0,1⟩, ⟨8,0,3⟩, ⟨8,0,5⟩, ⟨9,0,0⟩,
   ⟨10,0,3⟩, ⟨10,0,5⟩, ⟨16,0,7⟩, ⟨18,0,2⟩, ⟨22,0,5⟩, ⟨27,0,2⟩, ⟨28,0,2⟩, ⟨28,0,6⟩, ⟨29,0,11⟩,
   ⟨31,0,6⟩, ⟨34,0,4⟩]

/-- Source: DL 23/2014 [corpo] art. 36 n.º 2 (vigor 2026-03-10). Provisions whose breach falls in the n.º 2 frame. -/
def band2Provs : List Prov :=
  [⟨3,0,1⟩, ⟨4,0,1⟩, ⟨5,0,1⟩, ⟨8,0,2⟩, ⟨8,0,6⟩, ⟨8,0,8⟩, ⟨8,0,9⟩, ⟨8,1,1⟩, ⟨12,0,1⟩, ⟨13,0,1⟩,
   ⟨13,0,2⟩, ⟨14,0,1⟩, ⟨14,0,2⟩, ⟨16,0,1⟩, ⟨16,0,6⟩, ⟨21,0,3⟩, ⟨21,1,3⟩, ⟨22,0,2⟩, ⟨26,0,1⟩,
   ⟨29,0,3⟩, ⟨29,0,7⟩, ⟨29,0,8⟩, ⟨29,0,9⟩, ⟨29,0,12⟩, ⟨29,0,13⟩, ⟨29,0,14⟩, ⟨29,1,1⟩, ⟨30,0,5⟩]

/-- Source: DL 23/2014 [corpo] art. 36 n.º 1 (vigor 2026-03-10). Band of a breached provision (a whole-article entry covers all its numbers); `none` = not a coima offence under art. 36. -/
def bandOf (p : Prov) : Option Band :=
  if band2Provs.contains p then some .n2
  else if band1Provs.contains p || band1Provs.contains ⟨p.art, p.suf, 0⟩ then some .n1
  else none

/-- Source: DL 23/2014 [corpo] art. 36 n.º 1 (vigor 2026-03-10). A coima is lawful when within the frame for the band and offender. -/
def coimaLawful (b : Band) (o : Offender) (amount : Cents) : Bool :=
  decide ((coimaFrame b o).1 ≤ amount) && decide (amount ≤ (coimaFrame b o).2)

/-- No provision is listed in both frames (and art. 9, listed whole in n.º 1, has no number in n.º 2). -/
theorem coima_lists_disjoint :
    (band1Provs.all fun p => !band2Provs.contains p) = true ∧
    (band2Provs.all fun p => !(p.art == 9)) = true := by decide

/-- Every frame is well-formed and n.º 2 is stricter at both ends than n.º 1. -/
theorem frames_ordered (o : Offender) :
    (coimaFrame .n1 o).1 < (coimaFrame .n2 o).1 ∧ (coimaFrame .n1 o).2 < (coimaFrame .n2 o).2 ∧
    (coimaFrame .n1 o).1 < (coimaFrame .n1 o).2 ∧ (coimaFrame .n2 o).1 < (coimaFrame .n2 o).2 := by
  cases o <;> decide

/-- Mapping of the batch's own duties: registration and show communication (arts. 3 n.º 1, 5 n.º 1), the companion
ticket (8-A n.º 1) and under-3 access (26 n.º 1) are n.º 2 offences; the refund duty (art. 9) and promoter update
(3 n.º 4) are n.º 1 offences; the art. 5 n.º 4 timing and art. 29 n.º 4 steps carry no coima. -/
theorem batch_duties_bands :
    bandOf ⟨3,0,1⟩ = some .n2 ∧ bandOf ⟨5,0,1⟩ = some .n2 ∧ bandOf ⟨8,1,1⟩ = some .n2 ∧
    bandOf ⟨26,0,1⟩ = some .n2 ∧ bandOf ⟨9,0,5⟩ = some .n1 ∧ bandOf ⟨3,0,4⟩ = some .n1 ∧
    bandOf ⟨5,0,4⟩ = none ∧ bandOf ⟨29,0,4⟩ = none := by decide

/-! ## Arts. 37 and 38 -/

/-- Accessory sanctions (art. 37 n.º 1). -/
inductive Accessory | banPromoter | closeEstablishment | suspendRecintoLicence
  deriving DecidableEq, Repr

/-- Source: DL 23/2014 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Accessory sanctions last at most two years (24 months) and are applied together with a coima (n.º 1). -/
def accessoryLawful (withCoima : Bool) (months : Nat) : Bool := withCoima && decide (months ≤ 24)

/-- Source: DL 23/2014 [corpo] art. 38 (vigor 1900-01-01). Coima proceeds: 10 % to the entity issuing the report, 30 % to IGAC, 60 % to the State (milli-percent). -/
def proceedsShares : Rate × Rate × Rate := (10000, 30000, 60000)

/-- The three shares add up to the whole coima, exactly. -/
theorem proceeds_exhaust (c : Cents) :
    scaled c proceedsShares.1 + scaled c proceedsShares.2.1 + scaled c proceedsShares.2.2 = scaled c 100000 := by
  simp only [scaled, proceedsShares]; unfold Cents at *; omega

/-! ## Arts. 40, 41: transitional deadlines -/

/-- Source: DL 23/2014 [corpo] art. 47 (vigor 1900-01-01). Entry into force 60 days after publication (DR of 2014-02-14). -/
def entryIntoForce : Date := Date.addDays ⟨2014, 2, 14⟩ 60

/-- Source: DL 23/2014 [corpo] art. 40 (vigor 1900-01-01). The fee portaria of art. 35 n.º 1 was due within 90 days of entry into force. -/
def portariaDeadline : Date := Date.addDays entryIntoForce 90

/-- Source: DL 23/2014 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Operators of recintos with old licences send IGAC a copy of the insurance within 30 days of entry into force. -/
def insuranceCopyDeadline : Date := Date.addDays entryIntoForce 30

/-- Both transitional deadlines are long spent at the DB snapshot. -/
theorem portaria_deadline_spent :
    entryIntoForce = ⟨2014, 4, 15⟩ ∧ portariaDeadline = ⟨2014, 7, 14⟩ ∧
    insuranceCopyDeadline = ⟨2014, 5, 15⟩ ∧ portariaDeadline < snapshot := by decide +kernel

/-- Source: DL 23/2014 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Licences issued under DL 315/95 stay valid until the art. 20 periodic inspection is carried out. -/
def oldLicenceValid (periodicInspectionDone : Bool) : Bool := !periodicInspectionDone

/-- Source: DL 23/2014 [corpo] art. 41 n.º 3 (vigor 1900-01-01). Fees already paid for old-regime inspections not yet carried out replace the periodic inspection fee. -/
def periodicInspectionFeeDue (fee : Cents) (unperformedOldInspectionPaid : Bool) : Cents :=
  if unperformedOldInspectionPaid then 0 else fee

end Law.Acts.DL_23_2014.P013
