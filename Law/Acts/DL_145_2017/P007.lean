import Law.Common

/-!
# Decreto-Lei n.º 145/2017 (gases fluorados com efeito de estufa), batch 007

## Articles formalized
* [decreto] 5: who must report (operators of leak-check equipment; natural-person owners only when a third party
  took over the duty, n.º 3), the 31 March deadline for data of the previous calendar year (n.º 1) and the 30 June
  deadline for the purchase/sale reporters of n.º 4 a)-g).
* [decreto] 6, 7, 8, 21: the "pelo menos cinco anos" retention duties (records of buyers/sellers, installer data on
  sales of non-hermetic equipment, leak check after installation, intervention sheets) in one uniform shape; art. 7
  n.º 1 also the sale condition (proof of installation by a certified company).
* [decreto] 9: n.º 5 end of a designation by despacho (five years, or at most one year after an accredited body
  appears, whichever comes first); n.º 7/8 monthly update (last day of each month); n.º 9 31 March report.
* [decreto] 10 and 11: the cumulative recognition conditions (10 n.º 1 a)-c); 11 n.º 1), five-year designation and
  renewal for equal periods (n.os 4, 9), the 31 March activity report (n.º 7).
* [decreto] 15, 16, 17: seven-year validity of technician certificates / training attestations / company
  certificates, renewal request three months before expiry, the art. 15 n.º 2 curriculum condition (three years of
  relevant continued activity in the last seven), caducity on expiry without renewal.
* [decreto] 19: end-of-life recovery by a certified technician with the n.º 4 monobloc exception, and the 90-day
  ceiling on temporary storage of recovered gas (n.º 3).
* [decreto] 23: classification of the offences into leve / grave / muito grave, the split between n.º 1 b)
  (certificate expired less than a year, renewal not refused) and n.º 2 o) (any other activity without a valid
  certificate), and the n.º 6 publicity condition (n.os 2-3 only, concrete coima above half the abstract maximum).
* [decreto] 24: coima frames 1 250-3 740 € (natural person) / 2 500-44 890 € (legal person), halved for negligence,
  and the 60/30/10 split of the proceeds; ASAE instructs and decides (n.º 3).
* [decreto] 26: who instructs and decides (the art. 22 entity, or IGAMAOT when the autuante entity lacks competence).
* [decreto] 34: the 90-day deadline for the fee portaria (from approval) and the 18-month deadlines from publication
  (2017-11-30, from the DB header) for the two APA assessments; the latter falls on 2019-05-30, so they are spent.

## Modelling choices and readings
* Dates are `Law.Date`; "cinco anos", "sete anos", "um ano", "três meses" are calendar periods (`addYears`,
  `subMonths`, day clamped to the month length). "pelo menos cinco anos" = the record is kept at least until the
  event date + 5 years.
* 15 n.º 2, 16 n.º 4, 17 n.º 4 "três meses antes da data do termo" is read as "no later than" three months before
  expiry; the exact-day reading is also given (`renewalOnExactDay`) and `renewal_readings_differ` shows the gap.
* 15 n.º 2: "três anos de atividade ... nos últimos sete anos" is counted in months (≥ 36 of the last 84);
  relevance and continuity ("relevante e continuada") are a `Bool` judgment input.
* 23 n.º 1 b) "caducado há menos de um ano": activity date strictly before expiry + 1 year.
* 23 n.º 6: the abstract maximum comes from Lei 50/2006 and is a parameter here (not read in this session).
* 24 n.º 2: negligence halves both limits; all four limits are even numbers of cents, so halving is exact.
* Judgment facts ("motivo", proof of certified installation, competence of the autuante entity) are `Bool` inputs.

## Findings
* `art23_k_unreachable`: art. 23 n.º 2 k) has the wrong reference. It punishes the training given
  «sem observância do disposto no n.º 10 do artigo 9.º», but art. 9 n.º 10 («A APA, I. P., mantém
  atualizadas e divulga […] as listas dos organismos de certificação») binds only the APA and says
  nothing about training. Only the reference is wrong: it is not claimed that the offence can never
  be committed, which would follow only from the literal reading. The act does not say which
  provision is meant, and no later act that corrects the reference was found in the database.

## Notes (not findings)
* 23 n.º 1 b) and n.º 2 o) partition activity without a valid certificate exactly: `noValidCert_partition`;
  the leve band ends with a cliff at expiry + 1 year (`expired_cliff_example`).
* Art. 7 n.º 1 retention and art. 8 retention are not separately listed in art. 23 (n.º 2 b) covers art. 8 as a
  whole; n.º 2 g) only the sale without proof); left as is.
* 10 n.º 5 / 11 n.º 5 give no period for a despacho designation; n.º 9 renews it "por iguais períodos".

## Left out
* 9 n.os 1-4, 6, 10; 10 n.os 2-3, 6, 8; 11 n.os 2-3, 6, 8; 15 n.º 3; 16-17 n.os 1-2; 19 n.os 2, 5: competence and
  content lists with no decidable condition beyond what is encoded.
-/

namespace Law.Acts.DL_145_2017.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.m - 1 + k
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day to the target month's length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 5 — data communication -/

/-- Source: DL 145/2017 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Deadline (31 March of year `y+1`) for the
operator's report of data of calendar year `y`. -/
def operatorReportDeadline (dataYear : Nat) : Date := ⟨dataYear + 1, 3, 31⟩

/-- Facts about an owner of equipment for art. 5 n.os 1-3. -/
structure Owner where
  /-- equipment must be leak-checked under art. 4 n.os 1-2 of the Regulamento -/
  subjectToLeakChecks : Bool
  naturalPerson : Bool
  /-- another person with real power over the technical functioning took over the duty (n.º 2, final part) -/
  delegatedToThirdParty : Bool

/-- Source: DL 145/2017 [decreto] art. 5 n.os 1 2 3 (vigor 1900-01-01). The art. 5 n.º 1 reporting duty is
exigible: leak-check equipment, and for natural-person owners only if the n.º 2 delegation was used. -/
def operatorDutyExigible (o : Owner) : Bool :=
  o.subjectToLeakChecks && (!o.naturalPerson || o.delegatedToThirdParty)

/-- Source: DL 145/2017 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Who discharges the duty: the delegate when the
faculty was used, otherwise the owner (the "operador"). -/
def reporterIsDelegate (o : Owner) : Bool := o.delegatedToThirdParty

/-- A natural-person owner who did not delegate never has to report. -/
theorem naturalPerson_without_delegation_exempt (o : Owner)
    (h1 : o.naturalPerson = true) (h2 : o.delegatedToThirdParty = false) :
    operatorDutyExigible o = false := by
  simp [operatorDutyExigible, h1, h2]

/-- Categories of art. 5 n.º 4. -/
inductive TradeEntity
  | importerOrDistributor         -- a)
  | avacrOrFireServiceProvider    -- b)
  | equipmentProducer             -- c)
  | vehicleACWorkshop             -- d) M1/N1
  | switchgearIntervener          -- e)
  | nonServiceProvider            -- f) incl. central/local administration, laboratories
  | other                         -- g)
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Subject to the purchase/sale reporting duty:
categories a)-f) as such; g) only if it bought or sold fluorinated gases. -/
def tradeReportingDuty (e : TradeEntity) (boughtOrSold : Bool) : Bool :=
  match e with
  | .other => boughtOrSold
  | _ => true

/-- Source: DL 145/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Deadline: 30 June of each year. -/
def tradeReportDeadline (year : Nat) : Date := ⟨year, 6, 30⟩

/-- In any year the purchase/sale report is due three months after the operator report on the previous year. -/
theorem operator_before_trade (y : Nat) :
    operatorReportDeadline y < tradeReportDeadline (y + 1) := by
  show Date.key _ < Date.key _
  simp only [operatorReportDeadline, tradeReportDeadline, Date.key]
  omega

/-! ## Arts. 6, 7, 8, 21 — five-year retention -/

/-- Retention duties of at least five years. -/
inductive RetentionDuty
  | tradeRecords        -- art. 6 n.os 1-2
  | installerData       -- art. 7 n.º 1
  | leakCheckRecord     -- art. 8
  | interventionSheet   -- art. 21 n.os 1-2
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Records "durante um período de pelo menos cinco
anos". Source: DL 145/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Installer data "durante cinco anos".
Source: DL 145/2017 [decreto] art. 8 (vigor 1900-01-01). Leak-check record "durante pelo menos cinco anos".
Source: DL 145/2017 [decreto] art. 21 n.os 1 2 (vigor 1900-01-01). Intervention sheet "pelo menos, cinco anos". -/
def retentionYears : RetentionDuty → Nat
  | _ => 5

/-- Compliant iff the record is kept at least until `event + 5 years`. -/
def retentionCompliant (d : RetentionDuty) (event keptUntil : Date) : Bool :=
  decide (addYears event (retentionYears d) ≤ keptUntil)

/-- Source: DL 145/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A company may sell non-hermetic equipment
containing F-gases to an end user only with proof of installation by a company certified under art. 10 of the
Regulamento; other sales are not restricted by this article. -/
def nonHermeticSaleAllowed (toEndUser proofCertifiedInstaller : Bool) : Bool :=
  !toEndUser || proofCertifiedInstaller

/-- Source: DL 145/2017 [decreto] art. 8 (vigor 1900-01-01). After installation or retrofit, the operator must check
for leaks (and keep the record, `retentionCompliant .leakCheckRecord`). -/
def leakCheckRequired (installedOrRetrofitted : Bool) : Bool := installedOrRetrofitted

/-! ## Art. 9 — certification bodies HVAC-R and fire protection -/

/-- Source: DL 145/2017 [decreto] art. 9 n.º 5 (vigor 1900-01-01). End of a designation by despacho: five years
from designation, or at most one year after an accredited body for the same scope appears, whichever is first. -/
def despachoDesignationEnd (designated : Date) (accreditedBodyAppeared : Option Date) : Date :=
  let five := addYears designated 5
  match accreditedBodyAppeared with
  | none => five
  | some a => if addYears a 1 < five then addYears a 1 else five

theorem despachoDesignation_le_five (d : Date) (a : Option Date) :
    despachoDesignationEnd d a ≤ addYears d 5 := by
  unfold despachoDesignationEnd
  cases a with
  | none => exact Nat.le_refl _
  | some a =>
    simp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-- Source: DL 145/2017 [decreto] art. 9 n.os 7 8 (vigor 1900-01-01). Published lists of certified technicians and
companies must be updated by the last day of each month. -/
def monthlyUpdateDeadline (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 145/2017 [decreto] art. 9 n.º 9 (vigor 1900-01-01). Report of exam data of year `y` to APA by 31 March
of `y+1`. Source: DL 145/2017 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Activity report by 31 March.
Source: DL 145/2017 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Activity report by 31 March. -/
def bodyAnnualReportDeadline (dataYear : Nat) : Date := ⟨dataYear + 1, 3, 31⟩

/-! ## Arts. 10 and 11 — recognition of bodies (switchgear, solvents) -/

/-- Source: DL 145/2017 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Cumulative conditions for a switchgear
certification body: a) sector link (manufacture/use, standardisation or training experience), b) arts. 4-5 of Reg.
2015/2066, c) recognition by APA. -/
def switchgearBodyQualifies (sectorLink meetsReg2015_2066 recognisedByAPA : Bool) : Bool :=
  sectorLink && meetsReg2015_2066 && recognisedByAPA

/-- Source: DL 145/2017 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Solvent certification body: arts. 4-5 of Reg.
306/2008 and recognition by APA. -/
def solventBodyQualifies (meetsReg306_2008 recognisedByAPA : Bool) : Bool :=
  meetsReg306_2008 && recognisedByAPA

/-- Source: DL 145/2017 [decreto] art. 10 n.os 4 9 (vigor 1900-01-01). APA designation for five years, renewable for
equal periods on the basis of the annual reports; end after `renewals` renewals.
Source: DL 145/2017 [decreto] art. 11 n.os 4 9 (vigor 1900-01-01). Same five-year designation and renewal. -/
def apaDesignationEnd (designated : Date) (renewals : Nat) : Date :=
  addYears designated (5 * (renewals + 1))

/-! ## Arts. 15, 16, 17 — validity and renewal of certificates -/

/-- Source: DL 145/2017 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Technician certificate / training attestation
valid seven years. Source: DL 145/2017 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Company certificate (HVAC-R)
seven years. Source: DL 145/2017 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Company certificate (fire) seven years. -/
def certificateExpiry (issued : Date) : Date := addYears issued 7

/-- Source: DL 145/2017 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Latest date for the renewal request ("três meses
antes"), read as "no later than". Source: DL 145/2017 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Same.
Source: DL 145/2017 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Same. -/
def renewalLatest (expiry : Date) : Date := subMonths expiry 3

def renewalTimely (expiry filed : Date) : Bool := decide (filed ≤ renewalLatest expiry)

/-- Exact-day reading of "três meses antes". -/
def renewalOnExactDay (expiry filed : Date) : Bool := decide (filed = renewalLatest expiry)

theorem renewal_readings_differ :
    renewalTimely ⟨2025, 12, 1⟩ ⟨2025, 6, 1⟩ = true ∧ renewalOnExactDay ⟨2025, 12, 1⟩ ⟨2025, 6, 1⟩ = false := by
  decide

/-- Source: DL 145/2017 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Curriculum condition for renewal of a technician
certificate / attestation: at least three years (36 months) of relevant continued activity in the last seven years
(84 months). -/
def technicianRenewalCurriculumOk (monthsActivityLast84 : Nat) (relevantAndContinued : Bool) : Bool :=
  relevantAndContinued && decide (36 ≤ monthsActivityLast84) && decide (monthsActivityLast84 ≤ 84)

/-- Source: DL 145/2017 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Company renewal requires proof of continued
exercise of the activity. Source: DL 145/2017 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Same. -/
def companyRenewalOk (expiry filed : Date) (proofContinuedActivity : Bool) : Bool :=
  renewalTimely expiry filed && proofContinuedActivity

/-- Source: DL 145/2017 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Caducity: the validity period ended and there
was no renewal. Source: DL 145/2017 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Same.
Source: DL 145/2017 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Same. -/
def certificateLapsed (expiry today : Date) (renewed : Bool) : Bool :=
  decide (expiry < today) && !renewed

/-! ## Art. 19 — end-of-life recovery -/

/-- Source: DL 145/2017 [decreto] art. 19 n.os 1 4 (vigor 1900-01-01). End-of-life equipment/container: the operator
must use a certified technician, except monobloc systems (NP EN 378) covered by the WEEE regime of n.º 2 b). -/
def endOfLifeCertifiedTechnicianRequired (endOfLife monoblocUnderWEEE : Bool) : Bool :=
  endOfLife && !monoblocUnderWEEE

/-- Source: DL 145/2017 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Temporary storage of recovered gas as waste may
not exceed 90 days. -/
def storageCompliant (stored removed : Date) : Bool :=
  decide (removed.toDays ≤ stored.toDays + 90)

/-! ## Art. 23 — environmental offences -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Offences of art. 23 (by paragraph and letter). -/
inductive EnvOffence
  | n1a | n1b
  | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h | n2i | n2j | n2k | n2l | n2m | n2n | n2o | n2p | n2q
  | n3a | n3b
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 23 n.os 1 2 3 (vigor 1900-01-01). Gravity of each environmental offence. -/
def gravity : EnvOffence → Gravity
  | .n1a | .n1b => .leve
  | .n3a | .n3b => .muitoGrave
  | _ => .grave

/-- Source: DL 145/2017 [decreto] art. 23 n.º 1 b) (vigor 1900-01-01). Activity without a valid certificate: leve if
the certificate expired less than one year before and its renewal was not refused; otherwise n.º 2 o) (grave).
`expired = none` means there never was a certificate. -/
def noValidCertOffence (expired : Option Date) (activity : Date) (renewalRefused : Bool) : EnvOffence :=
  match expired with
  | some e => if activity < addYears e 1 ∧ renewalRefused = false then .n1b else .n2o
  | none => .n2o

/-- 23 n.º 1 b) and n.º 2 o) partition activity without a valid certificate; no case falls in neither. -/
theorem noValidCert_partition (e : Option Date) (a : Date) (r : Bool) :
    noValidCertOffence e a r = .n1b ∨ noValidCertOffence e a r = .n2o := by
  unfold noValidCertOffence
  cases e with
  | none => exact Or.inr rfl
  | some e =>
    simp only
    split
    · exact Or.inl rfl
    · exact Or.inr rfl

/-- The leve band ends with a cliff exactly one year after expiry. -/
theorem expired_cliff_example :
    gravity (noValidCertOffence (some ⟨2024, 3, 10⟩) ⟨2025, 3, 9⟩ false) = .leve ∧
    gravity (noValidCertOffence (some ⟨2024, 3, 10⟩) ⟨2025, 3, 10⟩ false) = .grave := by
  decide

/-- A refused renewal always means grave, whatever the time since expiry. -/
theorem refused_renewal_grave (e : Option Date) (a : Date) :
    gravity (noValidCertOffence e a true) = .grave := by
  unfold noValidCertOffence
  cases e with
  | none => rfl
  | some e => simp [gravity]

/-- Who an art. 9 n.º 10 duty is addressed to. -/
inductive Actor | apa | trainingBody | certificationBody
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 9 n.º 10 (vigor 1900-01-01). The only duty in n.º 10: APA keeps and publishes
the lists of certification bodies and certificates. -/
def art9n10Addressee (x : Actor) : Bool := x == .apa

/-- Source: DL 145/2017 [decreto] art. 23 n.º 2 k) (vigor 1900-01-01). Training in support of certification under
Reg. 2015/2067 "sem observância do disposto no n.º 10 do artigo 9.º": the actor provides that training and breaches
a duty that n.º 10 addresses to it. -/
def art23kCommitted (x : Actor) (providesTraining breachesOwnN10Duty : Bool) : Bool :=
  x == .trainingBody && providesTraining && art9n10Addressee x && breachesOwnN10Duty

/-- Finding: the reference of 23 n.º 2 k) is wrong, since art. 9 n.º 10 imposes no duty on a
training body. The theorem proves that, with the printed reference, no actor meets the alínea; it is
not claimed that the offence can never be committed. -/
theorem art23_k_unreachable (x : Actor) (p b : Bool) : art23kCommitted x p b = false := by
  cases x <;> simp [art23kCommitted, art9n10Addressee]

/-- Source: DL 145/2017 [decreto] art. 23 n.º 6 (vigor 1900-01-01). Publicity of the conviction: only offences of
n.os 2-3 (grave, muito grave), and only when the concrete coima exceeds half the abstract maximum (parameter,
Lei 50/2006). Strict "ultrapasse": `2 * coima > max`. -/
def publicityAllowed (o : EnvOffence) (coima abstractMax : Cents) : Bool :=
  gravity o != .leve && decide (abstractMax < 2 * coima)

theorem leve_never_published (o : EnvOffence) (c m : Cents) (h : gravity o = .leve) :
    publicityAllowed o c m = false := by
  simp [publicityAllowed, h]

/-- Source: DL 145/2017 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Attempt and negligence are punishable. -/
def envPunishable (completed attempted negligent : Bool) : Bool := completed || attempted || negligent

/-! ## Art. 24 — economic offences (RGCO) -/

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 24 n.os 1 2 (vigor 1900-01-01). Coima frame: 1 250-3 740 € natural person,
2 500-44 890 € legal person; negligence halves both limits. -/
def econFrame (legalPerson negligent : Bool) : Frame :=
  let f : Frame := if legalPerson then ⟨250000, 4489000⟩ else ⟨125000, 374000⟩
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

theorem econFrame_wellformed (l n : Bool) : (econFrame l n).lo ≤ (econFrame l n).hi := by
  cases l <;> cases n <;> decide

/-- Halving is exact (no rounding needed). -/
theorem econFrame_halving_exact (l : Bool) :
    2 * (econFrame l true).lo = (econFrame l false).lo ∧ 2 * (econFrame l true).hi = (econFrame l false).hi := by
  cases l <;> decide

/-- The frames overlap: a negligent legal person can get more than an intentional natural person's maximum, and the
legal-person minimum lies below the natural-person maximum. -/
theorem econFrame_overlaps :
    (econFrame false false).hi < (econFrame true true).hi ∧
    (econFrame true false).lo < (econFrame false false).hi := by
  decide

/-- Source: DL 145/2017 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Split of the proceeds: 60 % State, 30 % ASAE,
10 % autuante entity (milli-percent). -/
def econSplit : Rate × Rate × Rate := (60000, 30000, 10000)

theorem econSplit_total : econSplit.1 + econSplit.2.1 + econSplit.2.2 = 100000 := by decide

/-! ## Art. 26 (and 24 n.º 3) — who instructs and decides -/

inductive Authority | igamaot | asae | at | other
  deriving DecidableEq, Repr

/-- Source: DL 145/2017 [decreto] art. 26 n.os 1 2 (vigor 1900-01-01). The art. 22 entity (IGAMAOT, ASAE, AT) that
issued the auto instructs and decides if competent; otherwise IGAMAOT.
Source: DL 145/2017 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Art. 24 offences: always ASAE. -/
def decidingAuthority (art24Offence : Bool) (autuante : Authority) (autuanteCompetent : Bool) : Authority :=
  if art24Offence then .asae
  else if autuanteCompetent && autuante != .other then autuante else .igamaot

/-! ## Art. 34 — transitional deadlines -/

/-- Source: DL 145/2017 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The fee portaria is due within 90 days of the
approval of the decree-law (approval date is an input). -/
def feePortariaDeadline (approval : Date) : Date := Date.addDays approval 90

/-- Publication date of DL 145/2017 (DR n.º 231/2017, Série I, of 2017-11-30, from the DB header). -/
def publication : Date := ⟨2017, 11, 30⟩

/-- Source: DL 145/2017 [decreto] art. 34 n.os 2 3 (vigor 1900-01-01). APA's impact assessment of a fee and of
extended producer responsibility: within 18 months after publication. -/
def apaAssessmentDeadline : Date := addMonths publication 18

/-- The 18-month deadline fell on 2019-05-30: the n.os 2-3 obligations are spent at the DB snapshot. -/
theorem apaAssessment_spent : apaAssessmentDeadline = ⟨2019, 5, 30⟩ ∧ apaAssessmentDeadline < snapshot := by
  decide

end Law.Acts.DL_145_2017.P007
