import Law.Common

/-!
# DL 12/2021 (trust services, execution of the eIDAS Regulation), batch 007

## Articles formalized (all in the corpo)
Art. 13 (duties of the qualified provider, a) to f)), 16 (periodic audits, n.ºs 1, 3, 4), 18 (capital / assets),
19 (good repute: persons covered, indicators, significant holdings), 21 (30-day communication of changes),
22 (cessation: 90-day notice, transfer or custody), 28 (accreditation by GNS, two-year validity), 31 (coima frames,
negligence, accessory sanction), 32 (60/40 split of coimas), 37 (entry into force).

## Modelling choices and readings
* Money in cents (`Law.Cents`), shares in milli-percent (`Law.Rate`, 10 % = 10 000).
* Judgment facts ("fiabilidade necessária", "medidas adequadas", "rigorosamente", "reconhecida idoneidade",
  "alterações significativas", "gravidade da infração e culpa") are `Bool` inputs.
* Periods in "dias" (art. 21, 22) are calendar days via `Law.Date.toDays`; "no prazo de 30 dias a contar da
  ocorrência" is read as: on time iff the communication is at most 30 days after the trigger. Art. 22 n.º 1
  "antecedência mínima de 90 dias" is read as: at least 90 calendar days between the notice and the cessation date.
* Art. 16 n.º 3 "três dias úteis": business days are weekdays (Mon–Fri) that are not holidays; the holiday calendar
  is a parameter. The deadline is the third business day after the day of receipt.
* Years (art. 13 f), art. 28 n.º 3, art. 31 n.º 4) are added as calendar years on the same day and month; 29 February
  goes to 28 February in a non-leap target year (a reading; the act does not say).
* Art. 16 n.º 1: audits are annual, numbered from the initial audit (year 0). The initial audit is read as a full
  audit (the act does not say what kind it is). "Completas, pelo menos a cada 24 meses" with annual audits is read as:
  no two consecutive years both have only a follow-up audit; and b) as: every year without a full audit has a
  follow-up audit (the plan below is a list of kinds, one per year after year 0, so b) is built in).
* Art. 19 n.º 2: the listed facts only "indicia" lack of repute ("entre outras circunstâncias atendíveis"); the
  final verdict is a `Bool` input. In b) the saving clause "salvo quando se encontrar abrangida por um plano de
  insolvência" is read as qualifying only the insolvency / liquidation / pending-process limb, not the separate limb
  "julgada responsável pela insolvência de empresa por ela dominada". In c) "se entretanto não tiver ocorrido a sua
  reabilitação" applies to natural persons only, as the text places it.
* Art. 19 n.º 1: for a sociedade anónima only shareholders with significant holdings (n.º 3: "igualem ou excedam
  10 %") are covered; in other companies every sócio is. Office holders and representatives are covered only "com
  acesso aos atos e instrumentos de certificação" (the text attaches that qualifier to the list of collaborators;
  it is read as applying to the members of the organs too — a reading, see `IdoneityRole`).
* Art. 21 n.º 1 d): a capital/asset change must be communicated only when it is a reduction of at least half:
  `2 * (before - after) ≥ before`. Increases and smaller reductions need no communication.
* Art. 31 n.º 3: negligence halves both limits; halves of whole-euro limits are exact in cents.
* Art. 32 n.º 2: the 60 % share for the State is rounded down to the cent; the supervisor gets the rest
  (the act does not say how to round).
* Art. 37: publication 2021-02-09 (DR n.º 27/2021, header of the act in the DB). "30 dias após sua publicação" is
  read as publication date + 30 calendar days (2021-03-11); "dia seguinte ao da publicação" is 2021-02-10.

## Notes (not findings)
* Art. 31 n.º 1 and n.º 2: the natural-person frames touch at € 2 500 (maximum of grave = minimum of muito grave).
  Under n.º 3 a negligent muito grave offence by a legal person (€ 10 000 – € 22 445) overlaps the intentional grave
  frame (€ 5 000 – € 20 000) — ordinary in coima regimes (`negligent_very_serious_overlaps_serious`).
* Art. 18 applies to "prestadores de serviços de confiança privados" (qualified or not), while arts. 13, 16, 21, 22
  speak of qualified providers; the scope is encoded as written.
* Art. 16 n.º 1 begins "Sem prejuízo do disposto no n.º 2 do artigo 20.º do Regulamento" (eIDAS, outside the DB act):
  ad hoc audits by the supervisor are not modelled.

## Findings
None.

## Left out
Art. 16 n.º 2 (audit body accredited under art. 20 of the Regulation: a reference) and n.º 4 beyond a `Bool` duty;
art. 21 n.º 2 and art. 22 n.º 5 (supervisor publishes forms: organisational); art. 28 n.º 1 (GNS is the authority:
organisational, kept only as a docstring); art. 32 n.º 1 (competence).
-/

namespace Law.Acts.DL_12_2021.P007

open Law

/-! ## Date helpers -/

/-- Same day and month `k` years later; 29 February becomes 28 February in a non-leap year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  if t.m = 2 ∧ t.d = 29 ∧ !(Date.isLeap y) then ⟨y, 2, 28⟩ else ⟨y, t.m, t.d⟩

/-- Calendar days from `a` to `b` (0 if `b` is not after `a`). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-- A business day: Monday to Friday and not a holiday (holiday calendar is a parameter). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool :=
  t.weekday < 5 && !holiday t

/-- First business day strictly after `t`, searching at most `fuel` days ahead. -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let n := t.addDays 1
    if isBusinessDay holiday n then n else nextBusinessDay holiday n fuel

/-- The `n`-th business day after `t` (the day `t` itself is not counted). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n) 60

/-! ## Art. 13 — duties of the qualified trust service provider -/

/-- Retention period after the end of the certificate's validity, in years. -/
def retentionYears : Nat := 7

/-- Source: DL 12/2021 [corpo] art. 13 f) (vigor 1900-01-01). Last day documents and records on the service must
be kept: seven years after the end of validity of the certificate concerned. -/
def retentionUntil (certificateValidityEnd : Date) : Date :=
  addYears certificateValidityEnd retentionYears

/-- Facts relevant to art. 13. Judgment items are inputs. -/
structure Art13Facts where
  reliabilityShownPerArts15And16 : Bool   -- a)
  adequateAntiForgeryMeasures : Bool      -- b) first limb
  providerGeneratesSigningData : Bool     -- b) second limb trigger
  signingDataConfidentialityKept : Bool   -- b) second limb
  qcSigningKeyExclusive : Bool            -- c) key for qualified certificates used only for them
  identityAndPowersVerified : Bool        -- d)
  issuesPseudonymCertificates : Bool      -- e) trigger
  trueIdentityEvidenceKept : Bool         -- e)
  certificateValidityEnd : Date           -- f)
  recordsKeptUntil : Date                 -- f) last day the records are (to be) kept

/-- Source: DL 12/2021 [corpo] art. 13 (vigor 1900-01-01). Whether a qualified provider meets duties a) to f);
b) second limb only binds when it generates the signature-creation data, e) only for pseudonym certificates,
f) requires keeping records at least until `retentionUntil`. -/
def art13Compliant (f : Art13Facts) : Bool :=
  f.reliabilityShownPerArts15And16
  && f.adequateAntiForgeryMeasures
  && (!f.providerGeneratesSigningData || f.signingDataConfidentialityKept)
  && f.qcSigningKeyExclusive
  && f.identityAndPowersVerified
  && (!f.issuesPseudonymCertificates || f.trueIdentityEvidenceKept)
  && decide (retentionUntil f.certificateValidityEnd ≤ f.recordsKeptUntil)

/-! ## Art. 16 — periodic audits -/

inductive AuditKind | full | followUp
  deriving DecidableEq, Repr

/-- Source: DL 12/2021 [corpo] art. 16 n.º 1 a) b) (vigor 1900-01-01). An audit plan for years 1, 2, … after the
initial audit (year 0, read as full) is valid iff a full audit occurs at least every 24 months, i.e. no two
consecutive years have only a follow-up audit; years without a full audit have a follow-up (built into the list). -/
def validAuditPlan (plan : List AuditKind) : Bool :=
  !(plan.zip plan.tail).any fun (a, b) => a == .followUp && b == .followUp

/-- Months between consecutive full audits, starting from the initial audit (year 0). -/
def fullAuditGaps (plan : List AuditKind) : List Nat :=
  let fullYears := 0 :: ((List.range plan.length).filter fun i => plan[i]? = some .full).map (· + 1)
  (fullYears.zip fullYears.tail).map fun (a, b) => 12 * (b - a)

/-- Source: DL 12/2021 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Last day to submit the conformity assessment
report to the supervisor: three business days after its receipt. -/
def reportDeadline (holiday : Date → Bool) (received : Date) : Date :=
  addBusinessDays holiday received 3

/-- Source: DL 12/2021 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Report submitted on time. -/
def reportOnTime (holiday : Date → Bool) (received submitted : Date) : Bool :=
  decide (submitted ≤ reportDeadline holiday received)

/-- Source: DL 12/2021 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Duty during audits: show compliance with the
Regulation and arts. 13 and 15, cooperate, and report any change that may cause non-compliance. -/
def art16n4Compliant (showsCompliance cooperates reportsRiskyChanges : Bool) : Bool :=
  showsCompliance && cooperates && reportsRiskyChanges

/-! ## Art. 18 — capital and asset requirements -/

/-- Source: DL 12/2021 [corpo] art. 18 n.ºs 1 e 2 (vigor 1900-01-01). Minimum share capital (legal person) or
unencumbered assets (natural person): € 200 000. -/
def minCapital : Cents := 20000000

inductive ProviderForm
  | legalPerson (shareCapital : Cents) (fullyPaidUp : Bool)
  | naturalPerson (unencumberedAssets : Cents)

/-- Source: DL 12/2021 [corpo] art. 18 (vigor 1900-01-01). A private trust service provider meets the capital
requirement: legal person with share capital ≥ € 200 000 fully paid up (n.º 1); natural person with assets free
of any charge worth ≥ € 200 000 (n.º 2). -/
def meetsCapitalRequirement : ProviderForm → Bool
  | .legalPerson c paid => decide (minCapital ≤ c) && paid
  | .naturalPerson a => decide (minCapital ≤ a)

/-! ## Art. 19 — good repute -/

/-- Source: DL 12/2021 [corpo] art. 19 n.º 3 (vigor 2021-12-24). Significant holding: at least 10 % of the
capital of the sociedade anónima. -/
def significantHoldingThreshold : Rate := 10000

/-- Source: DL 12/2021 [corpo] art. 19 n.º 3 (vigor 2021-12-24). -/
def isSignificantHolding (share : Rate) : Bool := decide (significantHoldingThreshold ≤ share)

inductive IdoneityRole
  | naturalPersonProvider
  | organMember (accessToCertification : Bool)
  | representative (accessToCertification : Bool)
  | partner (companyIsSA : Bool) (share : Rate)

/-- Source: DL 12/2021 [corpo] art. 19 n.ºs 1 e 3 (vigor 2021-12-24). Whether a person must be of recognised good
repute: the natural-person provider; members of organs and representatives with access to certification acts;
partners, but in a sociedade anónima only shareholders with a significant holding (≥ 10 %). -/
def mustBeReputable : IdoneityRole → Bool
  | .naturalPersonProvider => true
  | .organMember acc => acc
  | .representative acc => acc
  | .partner isSA share => !isSA || isSignificantHolding share

/-- Facts for the indicators of art. 19 n.º 2. -/
structure IdoneityFacts where
  convictedOfListedCrime : Bool            -- a)
  insolvencyOrLiquidationOrPending : Bool  -- b) first limb
  coveredByInsolvencyPlan : Bool           -- b) saving clause
  heldLiableForControlledInsolvency : Bool -- b) second limb
  isNaturalPerson : Bool
  seriousProfessionalSanction : Bool       -- c) natural person
  rehabilitated : Bool                     -- c) natural person
  officersSanctionedAndInOffice : Bool     -- c) legal person
  socialSecurityIrregular : Bool           -- d)
  taxIrregular : Bool                      -- e)
  art11InformationDutyBreached : Bool      -- f)

/-- Source: DL 12/2021 [corpo] art. 19 n.º 2 (vigor 2021-12-24). Whether any listed indicator of lack of good
repute is present (an indicator, not a conclusion: "entre outras circunstâncias atendíveis"). -/
def lackOfReputeIndicated (f : IdoneityFacts) : Bool :=
  f.convictedOfListedCrime
  || (f.insolvencyOrLiquidationOrPending && !f.coveredByInsolvencyPlan)
  || f.heldLiableForControlledInsolvency
  || (if f.isNaturalPerson then f.seriousProfessionalSanction && !f.rehabilitated
      else f.officersSanctionedAndInOffice)
  || f.socialSecurityIrregular
  || f.taxIrregular
  || f.art11InformationDutyBreached

/-- Source: DL 12/2021 [corpo] art. 19 n.º 1 (vigor 2021-12-24). The requirement is met for one person when either
the person is not covered, or the competent assessment (a judgment input, informed by the n.º 2 indicators)
finds recognised good repute. -/
def idoneityRequirementMet (role : IdoneityRole) (assessedReputable : Bool) : Bool :=
  !mustBeReputable role || assessedReputable

/-! ## Art. 21 — communication of changes -/

inductive ChangeKind
  | name | objects | seatOrTaxDomicile
  | capitalOrAssets (before after : Cents)
  | governanceStructure | powersLimitation | splitMergerDissolution
  | pkiChange (significant : Bool)
  | trustStaffStructure

/-- Source: DL 12/2021 [corpo] art. 21 n.º 1 d) (vigor 1900-01-01). A capital/asset change is reportable only when it
is a reduction equal to or greater than half. -/
def halfOrMoreReduction (before after : Cents) : Bool := decide (before ≤ 2 * (before - after))

/-- Source: DL 12/2021 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Whether a change of a qualified provider must be
communicated to the supervisor (a) to i); h) only significant PKI changes; d) only reductions of at least half). -/
def mustCommunicate : ChangeKind → Bool
  | .capitalOrAssets b a => halfOrMoreReduction b a
  | .pkiChange sig => sig
  | _ => true

/-- Source: DL 12/2021 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Communication period: 30 days. -/
def communicationDays : Nat := 30

/-- Source: DL 12/2021 [corpo] art. 21 n.º 1 (vigor 1900-01-01). On time: within 30 days of the occurrence or, where
the change is subject to registration, of the registration. -/
def communicationOnTime (occurrence : Date) (registration : Option Date) (sent : Date) : Bool :=
  let trigger := registration.getD occurrence
  decide (trigger ≤ sent) && decide (daysBetween trigger sent ≤ communicationDays)

/-! ## Art. 22 — cessation of activity -/

/-- Source: DL 12/2021 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Minimum notice of a voluntary cessation: 90 days. -/
def cessationNoticeDays : Nat := 90

/-- Source: DL 12/2021 [corpo] art. 22 n.º 1 (vigor 1900-01-01). A voluntary cessation notice is valid iff it is given
to the supervisor and to all clients at least 90 days before cessation and names the receiving qualified provider
(unless transfer is impossible, n.º 2). -/
def voluntaryNoticeValid (noticeToSupervisor noticeToClients : Date) (cessation : Date)
    (namesTransferee transferImpossible : Bool) : Bool :=
  decide (noticeToSupervisor.toDays + cessationNoticeDays ≤ cessation.toDays)
  && decide (noticeToClients.toDays + cessationNoticeDays ≤ cessation.toDays)
  && (namesTransferee || transferImpossible)

inductive Custodian | transfereeProvider | supervisor
  deriving DecidableEq, Repr

/-- Source: DL 12/2021 [corpo] art. 22 n.ºs 1, 2 e 4 (vigor 1900-01-01). Who receives the PKI and documentation on
cessation (voluntary or not): another qualified provider if transfer is possible, else the supervisor. -/
def custodianOnCessation (transferPossible : Bool) : Custodian :=
  if transferPossible then .transfereeProvider else .supervisor

/-- Source: DL 12/2021 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Insolvency, recovery proceedings or involuntary
cessation trigger an immediate duty to inform the supervisor. -/
def mustInformImmediately (insolvency recovery involuntaryCessation : Bool) : Bool :=
  insolvency || recovery || involuntaryCessation

/-! ## Art. 28 — accreditation authority (GNS) -/

/-- Source: DL 12/2021 [corpo] art. 28 n.º 2 (vigor 1900-01-01). A State certification entity needs GNS
accreditation only if it does not have qualified trust service provider status under the Regulation. -/
def needsGnsAccreditation (isStateCertifier hasQualifiedStatus : Bool) : Bool :=
  isStateCertifier && !hasQualifiedStatus

/-- Source: DL 12/2021 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Accreditation (and each renewal, on a new request)
is valid for two years from its start. -/
def accreditationExpiry (start : Date) : Date := addYears start 2

/-- Source: DL 12/2021 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Accreditation in force on day `t` (expiry day
excluded: a reading). -/
def accreditationInForce (start t : Date) : Bool :=
  decide (start ≤ t) && decide (t < accreditationExpiry start)

/-! ## Art. 31 — coimas -/

inductive Gravity | veryserious | serious
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 12/2021 [corpo] art. 31 n.ºs 1 e 2 (vigor 1900-01-01). Coima frame for intentional offences:
muito grave € 2 500–3 740 (singular) / € 20 000–44 890 (coletiva); grave € 500–2 500 / € 5 000–20 000. -/
def baseFrame : Gravity → (legalPerson : Bool) → Frame
  | .veryserious, false => ⟨250000, 374000⟩
  | .veryserious, true => ⟨2000000, 4489000⟩
  | .serious, false => ⟨50000, 250000⟩
  | .serious, true => ⟨500000, 2000000⟩

/-- Source: DL 12/2021 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Negligence is punishable with both limits halved. -/
def coimaFrame (g : Gravity) (legalPerson negligent : Bool) : Frame :=
  let f := baseFrame g legalPerson
  if negligent then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: DL 12/2021 [corpo] art. 31 n.ºs 1 a 3 (vigor 1900-01-01). A coima amount is lawful iff within the frame. -/
def coimaLawful (g : Gravity) (legalPerson negligent : Bool) (amount : Cents) : Bool :=
  let f := coimaFrame g legalPerson negligent
  decide (f.min ≤ amount) && decide (amount ≤ f.max)

/-- Source: DL 12/2021 [corpo] art. 31 n.º 4 (vigor 1900-01-01). Maximum ban on providing trust services, in years. -/
def maxBanYears : Nat := 2

/-- Source: DL 12/2021 [corpo] art. 31 n.º 4 (vigor 1900-01-01). An accessory ban from `start` to `endDate` may be
imposed only for very serious offences, when justified by gravity and guilt (judgment input), up to two years. -/
def accessoryBanAllowed (g : Gravity) (justifiedByGravityAndGuilt : Bool) (start endDate : Date) : Bool :=
  g == .veryserious && justifiedByGravityAndGuilt && decide (start ≤ endDate)
  && decide (endDate ≤ addYears start maxBanYears)

/-! ## Art. 32 — destination of coimas -/

/-- Source: DL 12/2021 [corpo] art. 32 n.º 2 a) (vigor 1900-01-01). State share: 60 % (rounded down to the cent). -/
def stateShare (coima : Cents) : Cents := coima * 60 / 100

/-- Source: DL 12/2021 [corpo] art. 32 n.º 2 b) (vigor 1900-01-01). Supervisor share: 40 % (the remainder). -/
def supervisorShare (coima : Cents) : Cents := coima - stateShare coima

/-! ## Art. 37 — entry into force -/

/-- Publication date of DL 12/2021 (DR n.º 27/2021, Série I, 2021-02-09, as in the DB header). -/
def publication : Date := ⟨2021, 2, 9⟩

/-- Source: DL 12/2021 [corpo] art. 37 (vigor 1900-01-01). Entry into force: 30 days after publication, except
art. 20 and art. 35 n.º 2, which enter into force the day after publication. -/
def entryIntoForce (isArt20OrArt35n2 : Bool) : Date :=
  if isArt20OrArt35n2 then publication.addDays 1 else publication.addDays 30

/-! ## Theorems -/

/-- Retention: records must be kept exactly seven years past certificate expiry in the common case. -/
example : retentionUntil ⟨2025, 6, 30⟩ = ⟨2032, 6, 30⟩ := by decide +kernel

/-- Art. 16 n.º 1: the alternating plan (follow-up, full, follow-up, full, …) is valid; two follow-ups in a row are
not. The longest gap between full audits in a valid plan is 24 months on these examples. -/
theorem alternating_plan_valid :
    validAuditPlan [.followUp, .full, .followUp, .full] = true ∧
    validAuditPlan [.full, .followUp, .followUp, .full] = false ∧
    fullAuditGaps [.followUp, .full, .followUp, .full] = [24, 24] := by decide +kernel

/-- Art. 16 n.º 3: a report received on a Thursday (2026-12-10) with no holidays is due the following Tuesday. -/
theorem report_deadline_spans_weekend :
    reportDeadline (fun _ => false) ⟨2026, 12, 10⟩ = ⟨2026, 12, 15⟩ := by decide +kernel

/-- Art. 18: a legal person with € 200 000 not fully paid up fails, while a natural person with the same assets
passes; one cent below fails. -/
theorem capital_cliffs :
    meetsCapitalRequirement (.legalPerson 20000000 false) = false ∧
    meetsCapitalRequirement (.naturalPerson 20000000) = true ∧
    meetsCapitalRequirement (.naturalPerson 19999999) = false := by decide

/-- Art. 19 n.º 1 and 3: in a sociedade anónima a 9.999 % shareholder is outside the repute requirement, a 10 %
one inside; in other companies every partner is inside. -/
theorem sa_threshold :
    mustBeReputable (.partner true 9999) = false ∧
    mustBeReputable (.partner true 10000) = true ∧
    mustBeReputable (.partner false 1) = true := by decide

/-- Art. 21 n.º 1 d): every capital increase is outside the duty to communicate. -/
theorem capital_increase_not_reportable (b a : Cents) (h : b ≤ a) (hb : 0 < b) :
    mustCommunicate (.capitalOrAssets b a) = false := by
  simp only [mustCommunicate, halfOrMoreReduction, decide_eq_false_iff_not]
  unfold Cents at *
  omega

/-- Art. 21 n.º 1 d): a reduction from € 1 000 000 to € 500 000 is reportable; to € 500 000,01 it is not. -/
theorem half_reduction_cliff :
    mustCommunicate (.capitalOrAssets 100000000 50000000) = true ∧
    mustCommunicate (.capitalOrAssets 100000000 50000001) = false := by decide

/-- Art. 31: for every gravity and person, negligence never raises either limit, and every frame is non-empty. -/
theorem negligence_lowers_and_frames_nonempty (g : Gravity) (lp : Bool) :
    (coimaFrame g lp true).max ≤ (coimaFrame g lp false).max ∧
    (coimaFrame g lp true).min ≤ (coimaFrame g lp false).min ∧
    (coimaFrame g lp true).min ≤ (coimaFrame g lp true).max := by
  cases g <;> cases lp <;> decide

/-- Art. 31: a negligent very serious offence by a legal person and an intentional serious one share amounts
(e.g. € 15 000), so the amount alone does not reveal the class. -/
theorem negligent_very_serious_overlaps_serious :
    coimaLawful .veryserious true true 1500000 = true ∧
    coimaLawful .serious true false 1500000 = true := by decide

/-- Art. 31 n.º 4: the accessory ban is never available for serious (grave) offences. -/
theorem no_ban_for_serious (j : Bool) (s e : Date) : accessoryBanAllowed .serious j s e = false := by
  simp [accessoryBanAllowed]

/-- Art. 32 n.º 2: the two shares always add up to the whole coima. -/
theorem shares_sum (c : Cents) : stateShare c + supervisorShare c = c := by
  unfold supervisorShare; generalize stateShare c = s; unfold Cents at *; omega

/-- Art. 37: the general regime applies from 2021-03-11, the exceptions from 2021-02-10. -/
theorem entry_dates :
    entryIntoForce false = ⟨2021, 3, 11⟩ ∧ entryIntoForce true = ⟨2021, 2, 10⟩ := by decide +kernel

end Law.Acts.DL_12_2021.P007
