import Law.Common

/-!
# Varios batch 1842: DL 66/2018 (recognition of foreign higher-education degrees), Portaria 1416-A/2006 (online
# commercial registration, annual-accounts certificates and BDCA access fees), Portaria 1268/2008 (livro de obra),
# Portaria 331-A/2009 (enforcement agents: direct consultation, records, electronic citation), DLR 25/2003/A
# (Jornal Oficial dos Açores: rectifications, mandatory publications) and DL 31/85 (vehicles seized or abandoned
# in favour of the State)

## Articles formalized
* DL 66/2018 [corpo] art. 15 (automatic recognition: certificate within 30 days of the complete application; up to
  30 days to cure defects), art. 17 (level recognition: jury vs precedent route; 30 days to cure), art. 18 (jury of
  president + two vogais; 90 days), art. 19 (binding precedent: four cumulative identity elements; no jury; 30 days;
  refusal closes the case without barring specific recognition), art. 20 (specific recognition; n.º 4 master's
  degree for 300-360 credits / 10-12 semesters; 90 days; 30 days to cure), art. 22 (majority of members, nominal
  vote, no abstentions).
* Portaria 1416-A/2006 [corpo] art. 11 (10 days from payment confirmation, only once all documents are in),
  art. 12 (n.º 4 d) three months' free access code; n.º 5 firm of a permanent representation must contain
  "representação permanente" or "sucursal"; n.º 3 deposit mention by the applicant), art. 13-B (payment within five
  working days of the reference; one reference for several IES of the same year and modality), art. 13-G and
  art. 18 (subscriptions of one to four years), art. 13-I (fees 5/7/9/10 EUR, +15 EUR at the conservatória, 55 EUR
  on paper), art. 13-J (BDCA access tiers, 1.25 EUR per excess access, 500 000 EUR full file, free access by
  despacho).
* Portaria 1268/2008 [decreto] art. 2 (format and minimum sheets of the livro de obra), art. 15 (owner keeps the book
  during the works and 10 years after completion; proof and full second copy on loss).
* Portaria 331-A/2009 [corpo] art. 2 (direct consultation; fallback answer within 10 days), art. 6 (consultation
  records destroyed after 10 years, or on archiving if the case is pending longer), art. 10 (citation date: first
  consultation, presumed on the 5th day if none in the first four).
* DLR 25/2003/A [corpo] art. 5 (admissible rectifications, 60 days, nullity, retroactive effect), art. 22
  (publications promoted within 24 hours of the conclusion of the procedure).
* DL 31/85 [corpo] art. 2 (communication to the DGPE after 90 days of seizure; judge's order in instrução
  preparatória), art. 5 (5 days to forward an abandonment declaration), art. 6 (customs abandonment: 60 / 10 days
  from notification unless re-export is requested; communication within 10 days), art. 7 (DGPE inspection report
  within 30 days).

## Modelling choices and readings
* Deadlines in days are modelled on day numbers (`Nat`), the trigger day not counted: an act is on time when
  `act ≤ trigger + N`. Years are added to dates with the day clamped (29 February -> 28 February).
* "Prazo máximo até 30 dias para suprir" is an upper bound on the period the service grants (`cureGranted ≤ 30`).
* DL 66/2018 art. 19 n.º 1 d) «duração idêntica ou o mesmo número de créditos»: either suffices.
* DL 66/2018 art. 22 «maioria dos membros que o constituem»: strict majority of all members (`2 * yes > members`);
  with no abstentions every member votes yes or no.
* DL 66/2018 art. 20 n.º 4: both ranges inclusive; a) and b) are separate routes; b) needs the 30-credit
  dissertation / project / internship (a Bool input). The judgment of correspondence is an input.
* Portaria 1416-A/2006 art. 11: if documents are missing, the 10-day period does not run (`none`).
* Portaria 1416-A/2006 art. 13-B: working days skip Saturday, Sunday and a holiday predicate given as parameter.
* Portaria 1416-A/2006 art. 13-J: the annual subscription is "em função dos acessos previstos"; the cost of a usage
  is the tier price plus 1.25 EUR per access above the tier (n.º 2.7). Cost is in cents.
* Portaria 331-A/2009 art. 10: offsets are days after the certified availability; "primeiros quatro dias" = offsets
  0..4, and n.º 3 «anterior ao 5.º dia» is the same set (`n3_n4_same_window`).
* DL 31/85 art. 6 n.º 1 b) (cases of art. 167 of the Código da Estrada, not read) is a Bool input.

## Findings
* DLR 25/2003/A art. 5 n.º 5: «A não observância do prazo previsto no número anterior determina a
  nulidade do acto de rectificação.» The "número anterior" is n.º 4 (duplicate or wrong-series
  publication), which sets no deadline. Only the reference is wrong: the one deadline to rectify is
  the 60 days of n.º 2, so a rectification published after them is null (`nullIntended`). The letter
  alone would give no nullity (`literal_late_rectification_not_null`, `readings_differ_on_late`),
  which is not the sense of the rule. The mixed spelling (n.ºs 1-4 «retificação», n.ºs 5-6
  «rectificação») suggests n.ºs 3-4 were inserted by an amendment without updating the reference.
* Portaria 1416-A/2006 art. 13-J n.º 2 (depends on the reading): by n.º 2.7 each access above the
  subscription costs 1.25 EUR, «exceto se a entidade optar por alterar a subscrição». If that lets
  the entity keep a tier below its planned accesses and pay the excess, the 200 000-access tier
  (240 000 EUR) always costs more than the 100 000-access tier plus the excess, by at least 5 000
  EUR whatever the usage (`tier100k_beats_tier200k`): the top tier is never the cheapest option and
  under-declaring the «acessos previstos» is rewarded. If the subscription has to match the planned
  accesses, or if the relative price of the tiers is a choice of the portaria, the defect
  disappears. `bdcaCost` encodes the first reading; no definition encodes the others.

## Notes (not findings)
* Portaria 1416-A/2006 art. 13-J: the unit price rises with the tier (0.70, 0.80, 0.90, 1.00, 1.10,
  1.20 EUR per access, `unit_price_increases`); only at the top can this make a tier dominated (see
  the finding).
* Portaria 1416-A/2006 art. 13-I: the per-year price falls with duration (`fee_per_year_decreasing`); a paper
  certificate (55 EUR) costs more than any electronic subscription even at the conservatória (at most 25 EUR).
* DL 66/2018: the precedent route (30 days) is three times faster than the jury routes (90 days).
* DL 66/2018 art. 22 also covers the art. 21 jury (not in this batch); its size is not modelled. Art. 18 juries have
  three members, so a no-abstention vote always decides (`jury18_always_decides`).

## Left out
Competence and procedure without a decidable condition (who decides, publication of despachos, minutes,
teleconference, appeal under the CPA), the content of the registration acts in Portaria 1416-A/2006 art. 12 n.º 1,
the security requirements of Portaria 331-A/2009 art. 2 n.º 2, margin sizes "cerca de 3 cm e 1 cm" (Bool input).
No article was triaged.
-/

namespace Law.Acts.Varios.P1842

open Law

/-- Add `k` years to a date, clamping 29 February to 28 February in a non-leap target year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, Nat.min t.d (Date.daysInMonth y t.m)⟩

/-- Later of two dates (by `Date.key`). -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ## DL 66/2018 — recognition of foreign degrees -/

/-- Source: DL 66/2018 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Certificate of automatic recognition issued at most
30 days after receipt of the duly instructed application. -/
def automaticCertificateDeadline (receivedComplete : Nat) : Nat := receivedComplete + 30

/-- Source: DL 66/2018 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Period granted to cure a defective application:
at most 30 days. -/
def cureGrantedLawful (granted : Nat) : Bool := granted ≤ 30

/-- Source: DL 66/2018 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Issuance on time; the period runs only from a duly
instructed application (`none` = still defective, no period running). -/
def automaticIssuedOnTime (receivedComplete : Option Nat) (issued : Nat) : Bool :=
  match receivedComplete with
  | some r => issued ≤ automaticCertificateDeadline r
  | none => true

inductive LevelRoute | jury | precedent
  deriving DecidableEq, Repr

/-- Source: DL 66/2018 [corpo] art. 17 n.º 3 (vigor 1900-01-01). A level-recognition request goes to the jury when no
precedent decision on an identical degree exists in the same institution, otherwise it follows art. 19. -/
def levelRoute (precedentInSameInstitution : Bool) : LevelRoute :=
  if precedentInSameInstitution then .precedent else .jury

/-- Source: DL 66/2018 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Cure period for a defective level-recognition
request: at most 30 days. -/
def levelCureGrantedLawful (granted : Nat) : Bool := granted ≤ 30

/-- A recognition jury: whether the head of the institution (or his nominee) presides, and the vogais. -/
structure Jury where
  presidedByHeadOrNominee : Bool
  vogais : Nat
  vogaisQualified : Bool   -- doctorate / area requirement of n.º 1 b) or n.º 2 b), judged externally

/-- Source: DL 66/2018 [corpo] art. 18 n.ºs 1-2 (vigor 1900-01-01). Lawful jury composition (same for every degree):
president plus two qualified vogais. -/
def juryLawful (j : Jury) : Bool := j.presidedByHeadOrNominee && j.vogais == 2 && j.vogaisQualified

/-- Number of members of a jury (president + vogais). -/
def Jury.members (j : Jury) : Nat := j.vogais + 1

/-- Source: DL 66/2018 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Jury deliberation at most 90 days after the duly
instructed request. -/
def juryDeadline (receivedComplete : Nat) : Nat := receivedComplete + 90

/-- Elements compared between a new request and an earlier decision (art. 19 n.º 1). -/
structure PrecedentMatch where
  sameDomesticInstitution : Bool
  sameForeignInstitutionAndCountry : Bool
  sameCycleName : Bool
  sameDegreeName : Bool
  sameDuration : Bool
  sameCredits : Bool

/-- Source: DL 66/2018 [corpo] art. 19 n.º 1 (vigor 1900-01-01). An earlier level decision binds the institution when
a) to d) hold cumulatively (d: identical duration or the same credits), in the same institution. -/
def precedentBinds (p : PrecedentMatch) : Bool :=
  p.sameDomesticInstitution && p.sameForeignInstitutionAndCountry && p.sameCycleName && p.sameDegreeName &&
    (p.sameDuration || p.sameCredits)

/-- Source: DL 66/2018 [corpo] art. 19 n.ºs 2-3 (vigor 1900-01-01). With a binding precedent no jury is formed and
the outcome follows the earlier jury deliberation. -/
def precedentDecision (p : PrecedentMatch) (earlierGranted : Bool) : Option Bool :=
  if precedentBinds p then some earlierGranted else none

/-- Source: DL 66/2018 [corpo] art. 19 n.º 6 (vigor 1900-01-01). Refusal / grant on precedent within 30 days of the
duly instructed request. -/
def precedentDeadline (receivedComplete : Nat) : Nat := receivedComplete + 30

/-- Source: DL 66/2018 [corpo] art. 19 n.ºs 4-5 (vigor 1900-01-01). Effects: a grant issues the registration
certificate; a refusal closes the case but a specific-recognition request stays open (same or another institution). -/
structure PrecedentEffect where
  certificateIssued : Bool
  caseClosed : Bool
  specificRequestAllowed : Bool

/-- Source: DL 66/2018 [corpo] art. 19 n.ºs 4-5 (vigor 1900-01-01). Effect of the precedent decision. -/
def precedentEffect (granted : Bool) : PrecedentEffect :=
  if granted then ⟨true, false, true⟩ else ⟨false, true, true⟩

/-- Source: DL 66/2018 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Credit and semester window: 300-360 credits and
10-12 curricular semesters. -/
def inLongCycleWindow (credits semesters : Nat) : Bool :=
  300 ≤ credits && credits ≤ 360 && 10 ≤ semesters && semesters ≤ 12

/-- Source: DL 66/2018 [corpo] art. 20 n.º 4 a)-b) (vigor 1900-01-01). Master's degree recognised: a) when the degree
corresponds in duration and content to an integrated master's cycle, or b) in content to a licenciatura cycle
plus an approved original 30-credit dissertation, project or reported internship. -/
def specificMasterRecognised (credits semesters : Nat) (matchesIntegratedMaster matchesLicenciatura
    thesis30Approved : Bool) : Bool :=
  inLongCycleWindow credits semesters && (matchesIntegratedMaster || (matchesLicenciatura && thesis30Approved))

/-- Source: DL 66/2018 [corpo] art. 20 n.ºs 5-6 (vigor 1900-01-01). Decision on specific recognition within 90 days
of the complete request; cure period at most 30 days. -/
def specificDeadline (receivedComplete : Nat) : Nat := receivedComplete + 90

/-- Source: DL 66/2018 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Cure period for a defective specific-recognition
request: at most 30 days. -/
def specificCureGrantedLawful (granted : Nat) : Bool := granted ≤ 30

/-- Source: DL 66/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Jury deliberation: majority of the members, nominal
vote, no abstentions (every member votes; `yes` of `members` vote in favour). `none` = unlawful vote count. -/
def juryApproves (members yes : Nat) : Option Bool :=
  if yes ≤ members then some (decide (2 * yes > members)) else none

/-- Refusal also needs a majority of the members against. -/
def juryRefuses (members yes : Nat) : Bool := yes ≤ members && 2 * (members - yes) > members

theorem jury18_always_decides (j : Jury) (h : juryLawful j = true) (yes : Nat) (hy : yes ≤ j.members) :
    juryApproves j.members yes = some true ∨ juryRefuses j.members yes = true := by
  simp [juryLawful] at h
  simp [Jury.members, juryApproves, juryRefuses] at *
  omega

theorem even_jury_can_tie : juryApproves 4 2 = some false ∧ juryRefuses 4 2 = false := by decide

theorem precedent_faster_than_jury (r : Nat) : precedentDeadline r + 60 = juryDeadline r := by
  simp [precedentDeadline, juryDeadline]

theorem precedent_route_needs_d (p : PrecedentMatch) (h : p.sameDuration = false ∧ p.sameCredits = false) :
    precedentBinds p = false := by
  simp [precedentBinds, h]

theorem refusal_never_bars_specific (g : Bool) : (precedentEffect g).specificRequestAllowed = true := by
  cases g <;> rfl

theorem licenciatura_route_needs_thesis (c s : Nat) :
    specificMasterRecognised c s false true false = false := by
  simp [specificMasterRecognised]

theorem outside_window_no_master (c s : Nat) (a b t : Bool) (h : c < 300 ∨ c > 360) :
    specificMasterRecognised c s a b t = false := by
  simp [specificMasterRecognised, inLongCycleWindow]
  intro h1 h2; omega

/-! ## Portaria 1416-A/2006 — registration, accounts certificates, BDCA -/

/-- Source: Portaria 1416-A/2006 [corpo] art. 11 (vigor 2024-05-25). Appreciation within 10 days of the payment
confirmation, the period running only once all necessary documents are delivered. -/
def appreciationDeadline (paymentConfirmed : Nat) (allDocuments : Bool) : Option Nat :=
  if allDocuments then some (paymentConfirmed + 10) else none

/-- Source: Portaria 1416-A/2006 [corpo] art. 12 n.º 5 (vigor 2024-05-25). Firm of a permanent representation must
include «representação permanente» or «sucursal». -/
def permanentRepresentationFirmValid (hasRepresentacaoPermanente hasSucursal : Bool) : Bool :=
  hasRepresentacaoPermanente || hasSucursal

/-- Source: Portaria 1416-A/2006 [corpo] art. 12 n.º 4 d) (vigor 2024-05-25). Free access code to the permanent
certificate of the representation, for three months (months). -/
def freeCertificateAccessMonths : Nat := 3

/-- Source: Portaria 1416-A/2006 [corpo] art. 12 n.º 3 (vigor 2024-05-25). Who may make the registration mention:
the applicant may do so only for registration by deposit (the service always may). -/
def applicantMayMakeMention (byDeposit : Bool) : Bool := byDeposit

/-- Working day: not Saturday/Sunday and not a holiday (holiday calendar is a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- The `k`-th working day after `t` (the day of `t` not counted), searched within `fuel` calendar days. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → (fuel : Nat := 400) → Date
  | 0, _ => t
  | _, 0 => t
  | k + 1, f + 1 =>
    let n := t.addDays 1
    if isWorkingDay holiday n then addWorkingDays holiday n k f else addWorkingDays holiday n (k + 1) f

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-B n.º 2 (vigor 1900-01-01). The accounts-registration fee must be
paid within five working days of the generation of the payment reference. -/
def iesPaymentDeadline (holiday : Date → Bool) (referenceGenerated : Date) : Date :=
  addWorkingDays holiday referenceGenerated 5

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-B n.º 3 (vigor 1900-01-01). Several IES of the same entity, year and
accounts modality generate a single payment reference. -/
def paymentReferences (iesSameYearModality : Nat) : Nat := if iesSameYearModality = 0 then 0 else 1

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-G n.º 3 (vigor 1900-01-01). Annual-accounts certificate
subscriptions last one, two, three or four years. -/
def validAccountsSubscriptionYears (y : Nat) : Bool := 1 ≤ y && y ≤ 4

/-- Source: Portaria 1416-A/2006 [corpo] art. 18 (vigor 1900-01-01). Permanent-certificate subscriptions last one,
two, three or four years. -/
def validPermanentCertificateYears (y : Nat) : Bool := 1 ≤ y && y ≤ 4

/-- How an annual-accounts certificate is requested (art. 13-G n.ºs 1 and 4). -/
inductive AccountsChannel | online | conservatoriaCode | paper
  deriving DecidableEq, Repr

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-I n.ºs 1-3 (vigor 1900-01-01). Fee in cents: 5/7/9/10 EUR for one
to four years, +15 EUR at the conservatória, 55 EUR for paper. `none` = invalid duration. -/
def accountsCertificateFee (ch : AccountsChannel) (years : Nat) : Option Cents :=
  let base : Option Cents :=
    match years with
    | 1 => some 500 | 2 => some 700 | 3 => some 900 | 4 => some 1000 | _ => none
  match ch with
  | .online => base
  | .conservatoriaCode => base.map (· + 1500)
  | .paper => some 5500

theorem fee_per_year_decreasing :
    (accountsCertificateFee .online 1).get! * 2 > (accountsCertificateFee .online 2).get! ∧
    (accountsCertificateFee .online 2).get! * 3 > (accountsCertificateFee .online 3).get! * 2 ∧
    (accountsCertificateFee .online 3).get! * 4 > (accountsCertificateFee .online 4).get! * 3 := by decide

theorem paper_dearer_than_any_subscription (ch : AccountsChannel) (y : Nat) (f : Cents)
    (hc : ch ≠ .paper) (h : accountsCertificateFee ch y = some f) : f < 5500 := by
  cases ch with
  | paper => exact absurd rfl hc
  | online =>
    match y with
    | 1 | 2 | 3 | 4 => simp [accountsCertificateFee] at h; unfold Cents at *; omega
    | 0 | _ + 5 => simp [accountsCertificateFee] at h
  | conservatoriaCode =>
    match y with
    | 1 | 2 | 3 | 4 => simp [accountsCertificateFee] at h; unfold Cents at *; omega
    | 0 | _ + 5 => simp [accountsCertificateFee] at h

/-- BDCA access subscription tiers (art. 13-J n.º 2.1-2.6): (accesses, price in cents). -/
def bdcaTiers : List (Nat × Nat) :=
  [(5000, 350000), (10000, 800000), (25000, 2250000), (50000, 5000000), (100000, 11000000), (200000, 24000000)]

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-J n.º 2 (vigor 1900-01-01). Annual cost in cents of a usage of
`used` accesses under a subscription of `tierAccesses` priced `tierPrice` cents: the tier price plus 125 cents
(1.25 EUR) per access above the tier (n.º 2.7). -/
def bdcaCost (tierAccesses tierPrice used : Nat) : Nat := tierPrice + 125 * (used - tierAccesses)

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-J n.º 3 (vigor 1900-01-01). Full file of all entities: 500 000 EUR
(cents) per year of accounts. -/
def bdcaFullFilePerYear : Nat := 50000000

/-- Source: Portaria 1416-A/2006 [corpo] art. 13-J n.º 4 (vigor 1900-01-01). Access cost when free access to a
public-law entity was authorised by despacho (cost is zero), otherwise the given cost. -/
def bdcaCostWithDespacho (publicEntityFreeByDespacho : Bool) (cost : Nat) : Nat :=
  if publicEntityFreeByDespacho then 0 else cost

/-- Finding (depends on the reading): if n.º 2.7 lets an entity keep the 100 000-access tier and pay
the excess, that tier is at least 5 000 EUR cheaper than the 200 000-access one, whatever the usage.
If the subscription has to match the planned accesses, or the prices are a choice, there is no
defect. -/
theorem tier100k_beats_tier200k (used : Nat) :
    bdcaCost 100000 11000000 used + 500000 ≤ bdcaCost 200000 24000000 used := by
  simp [bdcaCost]; omega

theorem unit_price_increases :
    bdcaTiers.map (fun p => p.2 / p.1) = [70, 80, 90, 100, 110, 120] := by decide

theorem lower_tiers_not_dominated :
    bdcaCost 5000 350000 10000 > 800000 ∧ bdcaCost 10000 800000 25000 > 2250000 ∧
    bdcaCost 25000 2250000 50000 > 5000000 ∧ bdcaCost 50000 5000000 100000 > 11000000 := by decide

/-! ## Portaria 1268/2008 — livro de obra -/

/-- Physical characteristics of a livro de obra. -/
structure WorkBook where
  isA4 : Bool
  boundOrLooseLeaf : Bool
  registrationSheets : Nat
  registrationNumberedSequentially : Bool
  chapterSheets : List Nat          -- sheets per chapter of the characteristics part (art. 1 c))
  chaptersNumberedSequentially : Bool
  chaptersSeparated : Bool
  marginsLeftRight : Bool           -- «cerca de 3 cm e 1 cm», front and back

/-- Source: Portaria 1268/2008 [decreto] art. 2 (vigor 2026-08-14). Requirements a), b), c), d), f): A4, bound or loose
leaves, at least 10 numbered sheets for facts, at least 5 numbered and separated sheets per chapter, margins. -/
def workBookCompliant (b : WorkBook) : Bool :=
  b.isA4 && b.boundOrLooseLeaf && 10 ≤ b.registrationSheets && b.registrationNumberedSequentially &&
    b.chapterSheets.all (5 ≤ ·) && b.chaptersNumberedSequentially && b.chaptersSeparated && b.marginsLeftRight

/-- Source: Portaria 1268/2008 [decreto] art. 2 c)-d) (vigor 2026-08-14). Minimum total sheets for `chapters`
chapters. -/
def workBookMinSheets (chapters : Nat) : Nat := 10 + 5 * chapters

theorem compliant_has_min_sheets (b : WorkBook) (h : workBookCompliant b = true) :
    workBookMinSheets 0 ≤ b.registrationSheets := by
  simp [workBookCompliant, workBookMinSheets] at *; omega

/-- Source: Portaria 1268/2008 [decreto] art. 15 a) (vigor 2026-08-14). The owner must keep the book during the works
and until 10 years after completion. -/
def workBookKeepUntil (completion : Date) : Date := addYears completion 10

/-- Source: Portaria 1268/2008 [decreto] art. 15 (vigor 2026-08-14). Owner's duty at `today`: keep the book while the
works run or within 10 years of completion; on destruction/loss, prove the cause and make a full second copy. -/
def ownerDutiesMet (completion : Option Date) (today : Date) (kept lostAndProven secondCopyMade : Bool) : Bool :=
  let mustKeep := match completion with
    | none => true
    | some c => today ≤ workBookKeepUntil c
  !mustKeep || kept || (lostAndProven && secondCopyMade)

/-! ## Portaria 331-A/2009 — enforcement agents -/

/-- Source: Portaria 331-A/2009 [corpo] art. 2 n.ºs 3-4 (vigor 1900-01-01). When the system is unavailable, the
database holder answers the agent's request within 10 days. -/
def fallbackAnswerDeadline (requested : Nat) : Nat := requested + 10

/-- Source: Portaria 331-A/2009 [corpo] art. 6 n.º 4 (vigor 2013-12-04). Consultation records are destroyed 10 years
after collection, or on archiving of the case if it stays pending longer than that. -/
def recordDestructionDate (collected : Date) (archived : Option Date) : Date :=
  let tenYears := addYears collected 10
  match archived with
  | some a => maxDate tenYears a
  | none => tenYears

/-- Source: Portaria 331-A/2009 [corpo] art. 10 n.ºs 1 and 4 (vigor 2013-12-04). Citation date, as days after the
certified availability: the first consultation if within the first four days, otherwise presumed on the 5th day. -/
def citationOffset (firstConsult : Option Nat) : Nat :=
  match firstConsult with
  | some c => if c ≤ 4 then c else 5
  | none => 5

/-- Source: Portaria 331-A/2009 [corpo] art. 10 n.º 3 (vigor 2013-12-04). The public-entity systems certify the first
consultation if it is earlier than the 5th day. -/
def consultCertified (c : Nat) : Bool := c < 5

theorem citation_at_most_five (o : Option Nat) : citationOffset o ≤ 5 := by
  unfold citationOffset; split
  · split <;> omega
  · omega

theorem n3_n4_same_window (c : Nat) : consultCertified c = decide (c ≤ 4) := by
  simp [consultCertified]; omega

theorem late_consult_presumed_earlier (c : Nat) (h : c > 5) : citationOffset (some c) < c := by
  simp only [citationOffset]; split <;> omega

/-! ## DLR 25/2003/A — Jornal Oficial -/

inductive RectificationGround | grammatical | orthographic | calculation | analogous | editingDivergence | other
  deriving DecidableEq, Repr

/-- Source: DLR 25/2003/A [corpo] art. 5 n.º 1 (vigor 2024-12-31). Admissible grounds of rectification. -/
def groundAdmissible : RectificationGround → Bool
  | .other => false
  | _ => true

/-- Source: DLR 25/2003/A [corpo] art. 5 n.º 2 (vigor 2024-12-31). Rectification published within 60 days of the
original publication. -/
def rectificationInTime (originalPublished rectPublished : Nat) : Bool := rectPublished ≤ originalPublished + 60

/-- Source: DLR 25/2003/A [corpo] art. 5 n.º 5 (vigor 2024-12-31). Nullity by the letter alone: the
"número anterior" (n.º 4) sets no deadline. This is the effect of the wrong reference, not the sense
of the rule, which is `nullIntended`. -/
def nullLiteral (_originalPublished _rectPublished : Nat) : Bool := false

/-- Source: DLR 25/2003/A [corpo] art. 5 n.ºs 2 and 5 (vigor 2024-12-31). Nullity read as referring to the 60-day
deadline of n.º 2. -/
def nullIntended (originalPublished rectPublished : Nat) : Bool := !rectificationInTime originalPublished rectPublished

/-- Source: DLR 25/2003/A [corpo] art. 5 n.º 6 (vigor 2024-12-31). A valid rectification takes effect from the entry
into force of the rectified text. -/
def rectificationEffectiveFrom (rectifiedInForce _rectPublished : Date) : Date := rectifiedInForce

/-- By the letter of the wrong reference alone, a late rectification would not be null. -/
theorem literal_late_rectification_not_null (o r : Nat) (_h : r > o + 60) : nullLiteral o r = false := rfl

/-- Finding: the reference of n.º 5 to the «número anterior» is wrong. Read as n.º 2, the only
deadline to rectify, the late rectification is null. -/
theorem readings_differ_on_late (o r : Nat) (h : r > o + 60) : nullIntended o r ≠ nullLiteral o r := by
  simp [nullIntended, nullLiteral, rectificationInTime]; omega

/-- Source: DLR 25/2003/A [corpo] art. 22 n.º 2 (vigor 2007-08-01). Conservatórias promote the mandatory company
publications within 24 hours of concluding the procedure (hour counts). -/
def publicationDeadlineHours (concludedHour : Nat) : Nat := concludedHour + 24

/-! ## DL 31/85 — vehicles seized or abandoned in favour of the State -/

/-- Source: DL 31/1985 [corpo] art. 2 n.ºs 1-2 (vigor 1900-01-01). The vehicle is communicated to the DGPE once 90
days have run since seizure (if it may be declared lost); in instrução preparatória only after the judge's order. -/
def mayCommunicateSeized (seized today : Nat) (mayBeForfeited inInstrucaoPreparatoria judgeOrder : Bool) : Bool :=
  mayBeForfeited && today ≥ seized + 90 && (!inInstrucaoPreparatoria || judgeOrder)

/-- Source: DL 31/1985 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The receiving entity forwards an abandonment
declaration to the DGPE within 5 days. -/
def abandonmentForwardDeadline (received : Nat) : Nat := received + 5

/-- Source: DL 31/1985 [corpo] art. 6 n.º 1 (vigor 1997-01-24). Abandoned in favour of the State: a) customs vehicle
when, counted from notification, import formalities are not started within 60 days or duties not paid/guaranteed
within 10 days, unless re-export was requested within the same period; b) the Código da Estrada cases (input). -/
def customsAbandoned (notified : Nat) (formalitiesStarted dutiesPaid reexportRequested : Option Nat)
    (codigoEstradaCase : Bool) : Bool :=
  let within (o : Option Nat) (n : Nat) := match o with | some d => d ≤ notified + n | none => false
  let failForm := !within formalitiesStarted 60
  let failDuty := !within dutiesPaid 10
  let caseA := (failForm && !within reexportRequested 60) || (failDuty && !within reexportRequested 10)
  caseA || codigoEstradaCase

/-- Source: DL 31/1985 [corpo] art. 6 n.º 2 (vigor 1997-01-24). Communication to the DGPE at most 10 days after the
formalities of abandonment or loss are complete. -/
def abandonmentCommunicationDeadline (formalitiesDone : Nat) : Nat := formalitiesDone + 10

/-- Source: DL 31/1985 [corpo] art. 7 n.º 1 (vigor 1900-01-01). DGPE inspects and reports within 30 days of the
communication whether the vehicle can join the State fleet. -/
def inspectionReportDeadline (communicated : Nat) : Nat := communicated + 30

theorem duties_paid_late_abandons (n : Nat) :
    customsAbandoned n (some n) (some (n + 11)) none false = true := by
  simp [customsAbandoned]

theorem reexport_in_time_saves (n : Nat) :
    customsAbandoned n none none (some (n + 5)) false = false := by
  simp [customsAbandoned]

theorem no_communication_before_90 (s t : Nat) (a b c : Bool) (h : t < s + 90) :
    mayCommunicateSeized s t a b c = false := by
  simp [mayCommunicateSeized]; intro _ h2; omega

end Law.Acts.Varios.P1842
