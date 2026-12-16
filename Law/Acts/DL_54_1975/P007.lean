import Law.Common

/-!
# DL 54/1975 (vehicle registration, registo automóvel): competence of the oficial de registos, facts subject to
# registration, certificate of registration, apprehension proceedings, expiry of registrations, data retention,
# preparo, entry into force, reimbursement rate

## Articles formalized
[decreto] 2-B (acts the oficial de registos may qualify and sign, with the document conditions of f) and g)),
5 (facts subject to registration, the mandatory subset of n.º 2, inheritance exemption of n.º 3),
10 (registrations shown on the certificado de matrícula, 180-day rule for dealer acquisitions, n.º 4 notice),
18 (15-day deadline after apprehension for the sale / resolution action; delivery of the certificate),
19 (when the apprehension lapses: missed deadline, 30 days of negligent stall, dismissal, payment; lifting with or
without hearing the applicant), 26-A (expiry: 10 years hipoteca/penhora, 20 years usufruto, leasing/ALD one year
after the contract term unless an action is registered, leasing also on option exercise or early fulfilment),
27-G (five years in the database after cancellation, ten years in the historic file after elimination),
28 (preparo: rejection when presential, otherwise 5-day notice then refusal; courts exempt from prior payment),
30 (entry into force 30 days after publication), [anexo] 6 (3 % reimbursement rate deducted monthly).

## Modelling choices and readings
* Day periods (art. 18 n.º 1, art. 28 n.º 4, art. 30) are counted with `Date.addDays` from the trigger date; the
  statute's (civil-procedure / registry) counting rules are not modelled. Year periods (art. 26-A, art. 27-G) use
  `addYears`, which clamps 29 February to 28 February (modelling choice).
* Art. 10 n.º 3: the dealer's property is mentioned on the certificate once 180 days have passed since its acquisition
  without resale; day 180 itself is read as still inside the period (mention from day 181).
* Art. 19 n.º 1 a) "dentro do prazo legal" is read as the 15-day period of art. 18 n.º 1 (both in the apprehension
  chapter; art. 15 and 16 read this session give the apprehension request). "mais de trinta dias" = strictly more
  than 30 days, and only when the stall is due to the applicant's negligence (`Bool` input).
* Art. 19 n.º 2: in cases b) and c) the apprehension is lifted without hearing the applicant; in case a) only if the
  applicant, once heard, does not show the defendant's claim is inexact (`Bool` input).
* Art. 26-A n.º 3: the exception (a registered action on the underlying contract) blocks only the n.º 3 lapse; the
  n.º 4 causes (registration of transfer to the lessee by option, early fulfilment) apply to leasing regardless.
* Art. 28 n.º 4/5: whether the request was made in person, whether the shortfall was paid within five days of the
  notice, and whether the requester is a court (n.º 6) are inputs.
* Art. 30: publication date 1975-02-12 (from the DB header of the act) → entry into force 1975-03-14.
* [anexo] art. 6: the 3 % rate is applied, exactly, to the month's total collections (`Rate` in milli-percent).

## Notes (not findings)
* Art. 2-B c) lets the oficial register "aluguer por prazo superior a um ano" without the condition of art. 5 n.º 1 e)
  (expectation of transfer of ownership), and art. 26-A n.º 3 speaks of "aluguer de longa duração". Different words
  for overlapping categories; no rule changes.
* Art. 2-B is "sem prejuízo do disposto nos artigos 21.º e 22.º do Decreto-Lei n.º 115/2018"; those articles were not
  read and are not modelled (a `Bool` input stands for any limit they impose).
* Art. 5 n.º 1 q) ("quaisquer outros factos jurídicos sujeitos por lei a registo") makes the list open; modelled as an
  `other` constructor.
* Art. 10 n.º 2 (portaria must provide a longer promotion period) and n.º 4's period ("dentro do prazo que lhe for
  designado") have no figure in the text.

## Findings
None.

## Left out
Art. 18 n.º 2 (procedural annexation of the apprehension file), art. 19 n.º 3 (communication to the registry),
art. 28 n.os 1 to 3 (who pays: kept only as the preparo check), [anexo] art. 6 n.º 2 (costs included in the rate).
-/

namespace Law.Acts.DL_54_1975.P007

open Law

/-- Add `k` calendar years; 29 February goes to 28 February in a non-leap target year (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## Art. 30 — entry into force -/

/-- Publication date of DL 54/75 (Diário do Governo n.º 36/1975, Série I de 1975-02-12). -/
def publication : Date := ⟨1975, 2, 12⟩

/-- Source: DL 54/1975 [decreto] art. 30 (vigor 1900-01-01). "entra em vigor trinta dias após a data da sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem art30_vigor : entryIntoForce = ⟨1975, 3, 14⟩ := by decide +kernel

/-! ## Art. 2-B — acts the oficial de registos may qualify and sign -/

/-- The acts listed in art. 2-B a) to l), plus anything else. -/
inductive OfficialAct
  | initialOwnership            -- a)
  | verbalSaleOwnership         -- b)
  | leasingOrRentalOverOneYear  -- c)
  | nameChange                  -- d)
  | extinctionOfOwnFacts        -- e)
  | factNeedingNoNewDocuments   -- f)
  | specialMentionRights        -- g)
  | certificates                -- h)
  | nonRegistralVehicleActs     -- i)
  | extractConfirmation         -- j)
  | rejectionOfPresentation     -- k)
  | feeAccountConfirmation      -- l)
  | other
  deriving DecidableEq, Repr

/-- Facts of the case that the conditional items of art. 2-B depend on. -/
structure ActFacts where
  /-- e) / k): the oficial is competent (own or delegated competence) for the underlying registration. -/
  competentForUnderlying : Bool
  /-- f): the fact needs no supporting documents. -/
  needsNoDocuments : Bool
  /-- f): its supporting documents were already qualified by the conservador. -/
  documentsQualifiedByConservador : Bool
  /-- g): the right needs no supporting documents. -/
  rightNeedsNoDocuments : Bool
  /-- Limits under DL 115/2018 arts. 21 and 22 (not read; "sem prejuízo"). -/
  barredByDL115 : Bool

/-- Source: DL 54/1975 [decreto] art. 2-B (vigor 2019-08-21). Whether the oficial de registos (at a registry with
vehicle competence) may qualify and sign the act, including the document conditions of f) and g). -/
def officialMay (atVehicleRegistry : Bool) (a : OfficialAct) (f : ActFacts) : Bool :=
  atVehicleRegistry && !f.barredByDL115 &&
  match a with
  | .extinctionOfOwnFacts => f.competentForUnderlying
  | .rejectionOfPresentation => f.competentForUnderlying
  | .factNeedingNoNewDocuments => f.needsNoDocuments || f.documentsQualifiedByConservador
  | .specialMentionRights => f.rightNeedsNoDocuments
  | .other => false
  | _ => true

/-- A fact needing documents not yet qualified by the conservador is outside the oficial's competence under f). -/
theorem art2B_f_needs_prior_qualification (f : ActFacts) (h1 : f.needsNoDocuments = false)
    (h2 : f.documentsQualifiedByConservador = false) :
    officialMay true .factNeedingNoNewDocuments f = false := by
  simp [officialMay, h1, h2]

/-! ## Art. 5 — facts subject to registration -/

/-- Facts of art. 5 n.º 1; l) is split into its parts because n.º 2 makes only some of them mandatory. -/
inductive Fact
  | ownershipOrUsufruct          -- a)
  | retentionOfTitle             -- b)
  | mortgage                     -- c)
  | leasing                      -- d)
  | rentalOverOneYearWithExpectation -- e)
  | rentalWithoutDriver          -- f)
  | transferOfRegisteredCredits  -- g)
  | attachment                   -- h)
  | taxEncumbrances              -- i)
  | nonOwnerUser                 -- j)
  | insolvency                   -- k)
  | extinctionOrModification     -- l) first part
  | nameChange                   -- l) "alteração da composição do nome ou denominação"
  | residenceChange              -- l) "mudança de residência habitual ou sede"
  | certificateSeizure           -- m)
  | criminalSeizure              -- n)
  | administrativeSeizure        -- o)
  | forfeitureToState            -- p)
  | other                        -- q)
  deriving DecidableEq, Repr

/-- Source: DL 54/1975 [decreto] art. 5 n.º 1 (vigor 2019-08-21). Every listed fact (q: any other fact subject to
registration by law) is subject to registration. -/
def subjectToRegistration (_ : Fact) : Bool := true

/-- Source: DL 54/1975 [decreto] art. 5 n.º 2 (vigor 2019-08-21). Registration is mandatory for a), b), d), e), f), i)
and for the change of name / denomination and of residence or seat of owners, usufructuaries and lessees. -/
def mandatory : Fact → Bool
  | .ownershipOrUsufruct | .retentionOfTitle | .leasing | .rentalOverOneYearWithExpectation
  | .rentalWithoutDriver | .taxEncumbrances | .nameChange | .residenceChange => true
  | _ => false

/-- Source: DL 54/1975 [decreto] art. 5 n.º 3 (vigor 2019-08-21). Whether registration is required: mandatory, except
ownership acquired by inheritance when the vehicle is to be sold by the heir(s). -/
def registrationRequired (fact : Fact) (byInheritance destinedForSaleByHeirs : Bool) : Bool :=
  mandatory fact && !(fact == .ownershipOrUsufruct && byInheritance && destinedForSaleByHeirs)

theorem art5_mandatory_subset (x : Fact) : mandatory x = true → subjectToRegistration x = true := by
  intro _; rfl

/-- Mortgage, attachment and insolvency registrations are optional (subject to, but not mandatory). -/
theorem art5_mortgage_optional :
    mandatory .mortgage = false ∧ mandatory .attachment = false ∧ mandatory .insolvency = false := by decide

/-- The inheritance exemption only lifts the ownership duty; a name change by the heir is still mandatory. -/
theorem art5_exemption_only_ownership (x : Fact) (h : x ≠ .ownershipOrUsufruct) (a b : Bool) :
    registrationRequired x a b = mandatory x := by
  cases x <;> simp_all [registrationRequired]

/-! ## Art. 10 — registrations shown on the certificado de matrícula -/

/-- Kind of registration in force, for art. 10 n.º 1. -/
inductive CertReg
  | seizure            -- a) apprehension measures
  | dealerOwnership    -- b) ownership acquired by a resale dealer, registered on resale
  | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 54/1975 [decreto] art. 10 n.º 1, n.º 3 (vigor 1900-01-01). Whether a registration in force appears on
the certificate: seizures never; a dealer's ownership only if not resold within 180 days of acquisition (shown from
day 181); everything else always. -/
def onCertificate (r : CertReg) (daysSinceAcquisition : Nat) (resold : Bool) : Bool :=
  match r with
  | .seizure => false
  | .dealerOwnership => !resold && daysSinceAcquisition > 180
  | .ordinary => true

theorem art10_dealer_hidden_within_180 (d : Nat) (h : d ≤ 180) (r : Bool) :
    onCertificate .dealerOwnership d r = false := by
  simp [onCertificate]; omega

/-- Source: DL 54/1975 [decreto] art. 10 n.º 4 (vigor 1900-01-01). The holder notified by the conservador (who knows
the annotations are incomplete or outdated) incurs desobediência if he does not present the certificate within the
period designated. -/
def art10_disobedience (conservadorKnowsOutdated notified presentedInTime : Bool) : Bool :=
  conservadorKnowsOutdated && notified && !presentedInTime

/-! ## Art. 18 — after the apprehension -/

/-- Source: DL 54/1975 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Latest date for the creditor to promote the sale
(or the title-retention holder to bring the resolution action): fifteen days from the apprehension. -/
def art18_deadline (apprehension : Date) : Date := apprehension.addDays 15

/-- Source: DL 54/1975 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Whether the step was taken in time. -/
def art18_timely (apprehension filed : Date) : Bool := decide (filed ≤ art18_deadline apprehension)

/-- Source: DL 54/1975 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The court hands the seized certificate over once
the vehicle is sold or the resolution decision is final (res judicata). -/
def art18_handOverCertificate (sold resolutionFinal : Bool) : Bool := sold || resolutionFinal

/-! ## Art. 19 — lapse and lifting of the apprehension -/

/-- Facts relevant to art. 19 n.º 1. -/
structure LapseFacts where
  apprehension : Date
  /-- Date the action was brought, if at all. -/
  filed : Option Date
  /-- Days the case has been stalled. -/
  stalledDays : Nat
  /-- The stall is due to the applicant's negligence. -/
  stallByNegligence : Bool
  /-- b): action dismissed or defendant absolved of the instance, final. -/
  dismissedFinal : Bool
  /-- c): defendant proves payment / performance. -/
  defendantPaid : Bool

/-- The ground of lapse (art. 19 n.º 1 a), b), c)). -/
inductive LapseGround | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 54/1975 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The ground on which the apprehension lapses, if any
(a: action not brought within the art. 18 period, or stalled more than 30 days by negligence; b: dismissal;
c: payment). -/
def lapseGround (f : LapseFacts) (today : Date) : Option LapseGround :=
  let notFiledInTime :=
    match f.filed with
    | none => decide (art18_deadline f.apprehension < today)
    | some d => !art18_timely f.apprehension d
  if f.defendantPaid then some .c
  else if f.dismissedFinal then some .b
  else if notFiledInTime || (f.stallByNegligence && decide (f.stalledDays > 30)) then some .a
  else none

/-- Source: DL 54/1975 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Whether the apprehension is lifted: in b) and c)
without hearing the applicant; in a) only if the applicant, once heard, does not show the claim is inexact. -/
def lifted (g : Option LapseGround) (applicantShowsInexact : Bool) : Bool :=
  match g with
  | some .b | some .c => true
  | some .a => !applicantShowsInexact
  | none => false

/-- A non-negligent stall never makes the apprehension lapse under a), however long. -/
theorem art19_nonnegligent_stall (f : LapseFacts) (d t : Date) (hf : f.filed = some d)
    (ht : art18_timely f.apprehension d = true) (hn : f.stallByNegligence = false)
    (hp : f.defendantPaid = false) (hb : f.dismissedFinal = false) :
    lapseGround f t = none := by
  simp [lapseGround, hf, ht, hn, hp, hb]

/-- Exactly 30 days of negligent stall is not enough; 31 is. -/
theorem art19_stall_cliff (ap d t : Date) (h : art18_timely ap d = true) :
    lapseGround ⟨ap, some d, 30, true, false, false⟩ t = none ∧
    lapseGround ⟨ap, some d, 31, true, false, false⟩ t = some .a := by
  simp [lapseGround, h]

/-! ## Art. 26-A — expiry (caducidade) of registrations -/

/-- Registration kinds with a lapse rule in art. 26-A. -/
inductive Expiring
  | mortgage | attachment | usufruct | leasing | longTermRental
  deriving DecidableEq, Repr

/-- Facts for art. 26-A. -/
structure ExpiryFacts where
  registration : Date
  /-- Term of the contract (n.º 3). -/
  contractEnd : Date
  /-- An action on the underlying contract is registered on the vehicle (n.º 3 exception). -/
  actionRegistered : Bool
  renewed : Bool
  /-- n.º 4: transfer to the lessee by option registered, or contract fulfilled early. -/
  optionTransferOrEarlyFulfilment : Bool

/-- Source: DL 54/1975 [decreto] art. 26-A n.º 1, n.º 2, n.º 3 (vigor 2019-08-21). Date at which the registration
lapses by time, if any: 10 years (hipoteca, penhora) or 20 years (usufruto) after registration unless renewed; one year
after the contract term (leasing, ALD) unless an action on the contract is registered. -/
def lapseDate (k : Expiring) (f : ExpiryFacts) : Option Date :=
  match k with
  | .mortgage | .attachment => if f.renewed then none else some (addYears f.registration 10)
  | .usufruct => if f.renewed then none else some (addYears f.registration 20)
  | .leasing | .longTermRental => if f.actionRegistered then none else some (addYears f.contractEnd 1)

/-- Source: DL 54/1975 [decreto] art. 26-A n.º 4 (vigor 2019-08-21). Whether the registration has lapsed on `today`
(time limits of n.os 1 to 3, plus the leasing-only causes of n.º 4). -/
def lapsed (k : Expiring) (f : ExpiryFacts) (today : Date) : Bool :=
  (k == .leasing && f.optionTransferOrEarlyFulfilment) ||
  match lapseDate k f with
  | some d => decide (d ≤ today)
  | none => false

/-- The n.º 4 causes do not apply to ALD: early fulfilment of a long-term rental does not by itself lapse it. -/
theorem art26A_n4_only_leasing (f : ExpiryFacts) (t : Date) (h : f.actionRegistered = true) :
    lapsed .longTermRental f t = false ∧
    (f.optionTransferOrEarlyFulfilment = true → lapsed .leasing f t = true) := by
  simp [lapsed, lapseDate, h]

/-- A registered action keeps a leasing registration alive past the one-year limit, but not against n.º 4. -/
theorem art26A_action_blocks_only_n3 (f : ExpiryFacts) (t : Date) (h : f.actionRegistered = true)
    (h4 : f.optionTransferOrEarlyFulfilment = false) : lapsed .leasing f t = false := by
  simp [lapsed, lapseDate, h, h4]

/-! ## Art. 27-G — retention of personal data -/

/-- Source: DL 54/1975 [decreto] art. 27-G n.º 1 (vigor 1900-01-01). Last date personal data may stay in the database:
five years from the cancellation of the registration. -/
def databaseUntil (cancellation : Date) : Date := addYears cancellation 5

/-- Source: DL 54/1975 [decreto] art. 27-G n.º 2 (vigor 1900-01-01). Last date in the historic file: ten years from
the elimination of the registration from the database. -/
def historicUntil (elimination : Date) : Date := addYears elimination 10

/-- Source: DL 54/1975 [decreto] art. 27-G n.º 1, n.º 2 (vigor 1900-01-01). Whether keeping the data on `today` is
allowed, given where it is held. -/
def retentionAllowed (cancellation : Date) (elimination : Option Date) (today : Date) : Bool :=
  match elimination with
  | none => decide (today ≤ databaseUntil cancellation)
  | some e => decide (e ≤ databaseUntil cancellation) && decide (today ≤ historicUntil e)

/-- Data cancelled on 2020-03-01 and eliminated at the five-year limit may be kept until 2035-03-01 (15 years). -/
theorem art27G_max_span :
    retentionAllowed ⟨2020, 3, 1⟩ (some ⟨2025, 3, 1⟩) ⟨2035, 3, 1⟩ = true ∧
    retentionAllowed ⟨2020, 3, 1⟩ (some ⟨2025, 3, 1⟩) ⟨2035, 3, 2⟩ = false := by decide

/-! ## Art. 28 — preparo -/

/-- Outcome of a presentation under art. 28. -/
inductive PreparoOutcome | proceeds | rejected | refused
  deriving DecidableEq, Repr

/-- Source: DL 54/1975 [decreto] art. 28 n.º 4, n.º 5, n.º 6 (vigor 2019-08-21). Outcome given whether the preparo
paid covers the amount due: courts are exempt from prior payment (n.º 6); a shortfall on an in-person request is
rejected; otherwise the presenter is notified and the act refused unless the shortfall is paid within five days
(also when the preparo later proves insufficient, n.º 5). -/
def preparoOutcome (isCourt inPerson : Bool) (paid due : Cents) (shortfallPaidWithin5Days : Bool) : PreparoOutcome :=
  if isCourt || paid ≥ due then .proceeds
  else if inPerson then .rejected
  else if shortfallPaidWithin5Days then .proceeds
  else .refused

/-- Source: DL 54/1975 [decreto] art. 28 n.º 4 (vigor 2019-08-21). Last day to pay the shortfall after notice. -/
def shortfallDeadline (notice : Date) : Date := notice.addDays 5

/-- An in-person presentation with a shortfall never gets the five-day cure. -/
theorem art28_inperson_no_cure (paid due : Cents) (h : paid < due) (b : Bool) :
    preparoOutcome false true paid due b = .rejected := by
  have : ¬ paid ≥ due := Int.not_le.mpr h
  simp [preparoOutcome, this]

/-! ## [anexo] Art. 6 — reimbursement rate -/

/-- Source: DL 54/1975 [anexo] art. 6 n.º 1 (vigor 1978-09-24). Reimbursement rate: 3 %. -/
def reimbursementRate : Rate := 3000

/-- Source: DL 54/1975 [anexo] art. 6 n.º 1 (vigor 1978-09-24). Amount deducted at the end of the month from the
month's total collections, exact, in units of 10⁻⁵ cent. -/
def monthlyDeduction (collected : Cents) : Int := scaled collected reimbursementRate

theorem anexo6_monotone (a b : Cents) (h : a ≤ b) : monthlyDeduction a ≤ monthlyDeduction b := by
  unfold monthlyDeduction scaled reimbursementRate; simp only [Cents] at *; omega

end Law.Acts.DL_54_1975.P007
