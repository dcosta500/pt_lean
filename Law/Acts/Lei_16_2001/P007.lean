import Law.Common
import Law.Idades.Ages

/-!
# Lei 16/2001 (Lei da Liberdade Religiosa), batch 007

## Articles formalized
* art. 11 n.º 2: minors choose their religion themselves from 16 (n.º 1, the parents' right, is open-textured and
  kept only as context).
* art. 19: civil effects of the religious marriage: who may officiate (n.º 1), what the certificate needs (n.º 3),
  presence requirements (n.º 4), the 3-day / 2-day / next-day chain of deadlines (n.º 5, 6).
* art. 24: when religious classes run (minimum number of students, a parameter; who expresses the wish, n.º 3), the
  teacher rules (no cumulative teaching save recognised difficulty; idoneity is absolute, n.º 4).
* art. 29: use of a building for religious ends is no ground for objection or sanction (owner / condominium majority,
  no adequate alternative).
* art. 32: tax exemptions (n.º 1, 2), donations counted at 130 % (n.º 3), the 1 % IRS quota to a radicated church
  that applied (n.º 4) and the equivalent alternative consignment (n.º 6), mutually exclusive.
* art. 37 n.º 2 with the transitional art. 67: when the "radicada no País" certificate may be requested (30 years of
  organised presence, 26/27/28/29 in 2001-2004, or founded abroad more than 60 years ago).
* art. 38: 60 days to supply missing elements; invitations within 90 days of the application.
* art. 40: compulsory registration one year after the application without a registered-letter refusal, suspended
  for the art. 38 period.
* art. 47: grounds for refusing to negotiate an agreement (b: under five years since a prior refusal).

Triaged: art. 25, 57 (organisational), 63, 69 (spent transitional rules).

## Modelling choices and readings
* Ages use `Law.Idades.Ages.Age` and its three readings of "maior de N anos" (R1 completed, R2 after the birthday,
  R3 more than N completed years).
* Day periods are counted as whole days after the triggering event; the statute does not say whether they are
  working days, and we do not decide it.
* Art. 19 n.º 1 "deverá ter a nacionalidade portuguesa ou, sendo estrangeiro, não nacional de Estado membro da União
  Europeia, ter autorização de residência": reading A (adopted) requires the permit only from non-EU foreigners,
  so EU nationals may officiate without one; reading B (literal list: Portuguese, or non-EU foreigner with permit)
  leaves EU nationals out. `minister19_readings_differ` shows they differ exactly for EU nationals. Reading B is
  implausible (it would exclude the EU citizens the clause visibly singles out) so this is a note, not a finding.
* Art. 29 "maioria dos condóminos" is read by heads (strict majority of the condóminos); the statute does not
  say whether permilagem counts. n.º 2 (recourse to the courts) leaves the rule unchanged.
* Art. 32 n.º 3: the deduction itself follows EBF art. 63 n.º 1 b) and c), not read here; it is a parameter
  (`ebfDeduction`) applied to the donation counted at 130 %. Amounts stay exact in 10⁻⁵ cent.
* Art. 38 n.º 3 speaks only of the "requerimento de inscrição", while n.º 1 also covers the certificate
  (applied to it by art. 37 n.º 3). We apply the 90 days to both kinds of application; noted, not a finding.
* Art. 40: "um ano" is a parameter `yearDays` (365 or 366 days, depending on the year after the application).

## Findings
* `age16_gap_R3`, `age16_gap_R2`, `age16_consistent_R1`: depends on the reading. Art. 11 n.º 2 lets
  minors make their own religious choices «a partir dos 16 anos de idade»; art. 24 n.º 3 lets
  students ask for religious classes by themselves «sendo maiores de 16 anos».
  - «maiores de 16 anos» starts after the 16th birthday (R2) or at 17 (R3): a 16-year-old has the
    right of art. 11 but cannot enrol alone, for that one day under R2 and for a year under R3;
  - «maiores de 16 anos» means 16 completed years (R1): the two articles coincide. No defect.
    Código Civil art. 1886.º favours this reading: it gives the parents the decision on the
    religious education of «filhos menores de dezasseis anos».

## Left out
Art. 11 n.º 1 (respect for the child's integrity: judgment), art. 19 n.º 2 (procedure of the declaration), art. 24
n.º 1, 5 (who applies, who trains teachers), art. 32 n.º 5, 7-9 (delivery of the amounts, budget line, publication
and notice duties with no decidable condition beyond what is modelled).
-/

namespace Law.Acts.Lei_16_2001.P007

open Law.Idades.Ages

/-! ## Art. 11 n.º 2 and art. 24 n.º 3: the age of religious self-determination -/

/-- Source: Lei 16/2001 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Minors from 16 make their own choices on
conscience, religion and worship. -/
def choosesOwnReligion (a : Age) : Prop := completed 16 a

/-- Source: Lei 16/2001 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The wish to attend religious classes is expressed
by the guardian, or by the student himself if "maior de 16 anos" (reading of "maior de" as a parameter). -/
def validWish (older : Nat → Age → Prop) (a : Age) (byGuardian byStudent : Bool) : Prop :=
  byGuardian = true ∨ (byStudent = true ∧ older 16 a)

/-- The reading without the defect: under R1 the student who may choose his religion (art. 11) may
also enrol himself (art. 24). -/
theorem age16_consistent_R1 (a : Age) :
    choosesOwnReligion a ↔ validWish completed a false true := by
  simp [choosesOwnReligion, validWish]

/-- Finding that depends on the reading: under R3, every 16-year-old has the art. 11 right but
cannot enrol himself. No defect under R1 (`age16_consistent_R1`). -/
theorem age16_gap_R3 (d : Nat) :
    choosesOwnReligion ⟨16, d⟩ ∧ ¬ validWish olderR3 ⟨16, d⟩ false true := by
  simp [choosesOwnReligion, validWish, completed, olderR3]

/-- Finding that depends on the reading: under R2 the gap is the 16th birthday itself. No defect
under R1 (`age16_consistent_R1`). -/
theorem age16_gap_R2 :
    choosesOwnReligion ⟨16, 0⟩ ∧ ¬ validWish olderR2 ⟨16, 0⟩ false true := by
  simp [choosesOwnReligion, validWish, completed, olderR2]

/-! ## Art. 24 n.º 3, 4: religious classes in public schools -/

/-- Source: Lei 16/2001 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Classes of a confession or programme run only
with a minimum number of students (fixed elsewhere: a parameter) who validly expressed the wish. -/
def classesRun (minimum validWishes : Nat) : Bool := minimum ≤ validWishes

/-- Source: Lei 16/2001 [corpo] art. 24 n.º 4 (vigor 1900-01-01). The religion teacher may also teach the same
students other subjects only in recognised cases of manifest difficulty, and may never teach without being
considered "idóneo" by the confession's representatives. -/
def teacherAllowed (idoneo teachesSameStudentsOther manifestDifficultyRecognised : Bool) : Bool :=
  idoneo && (!teachesSameStudentsOther || manifestDifficultyRecognised)

/-- "Em nenhum caso": no exception lifts the idoneity requirement. -/
theorem teacher_needs_idoneity (b c : Bool) : teacherAllowed false b c = false := rfl

/-! ## Art. 19: religious marriage with civil effects -/

/-- Officiating minister's nationality status. -/
inductive MinisterStatus | portuguese | euNational | otherForeigner
  deriving DecidableEq, Repr

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Reading A: the minister of a church radicated
in the country must be Portuguese or, if a non-EU foreigner, hold a temporary or permanent residence permit. -/
def ministerOkA (radicated : Bool) (s : MinisterStatus) (residencePermit : Bool) : Bool :=
  radicated && match s with
    | .portuguese => true
    | .euNational => true
    | .otherForeigner => residencePermit

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Reading B (literal list): Portuguese, or a
non-EU foreigner with a residence permit. -/
def ministerOkB (radicated : Bool) (s : MinisterStatus) (residencePermit : Bool) : Bool :=
  radicated && match s with
    | .portuguese => true
    | .euNational => false
    | .otherForeigner => residencePermit

theorem minister19_readings_differ (r : Bool) (s : MinisterStatus) (p : Bool) :
    ministerOkA r s p ≠ ministerOkB r s p ↔ (r = true ∧ s = .euNational) := by
  cases r <;> cases s <;> cases p <;> decide

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The certificate is issued only after the
conservador ensures the spouses know CC arts. 1577, 1600, 1671 and 1672, and it must mention this and the
minister's name and credentials. -/
def certificateOk (authorised spousesInformed mentionsInformation mentionsMinister : Bool) : Bool :=
  authorised && spousesInformed && mentionsInformation && mentionsMinister

/-- How each spouse is present at the celebration. -/
inductive Presence | inPerson | byProxy | absent
  deriving DecidableEq, Repr

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Required presence: both spouses, or one and the
proxy of the other; the duly credentialed minister; two witnesses. -/
def celebrationOk (p1 p2 : Presence) (ministerCredentialed : Bool) (witnesses : Nat) : Bool :=
  let spouses := match p1, p2 with
    | .inPerson, .inPerson => true
    | .inPerson, .byProxy => true
    | .byProxy, .inPerson => true
    | _, _ => false
  spouses && ministerCredentialed && witnesses == 2

/-- Both spouses cannot be represented by proxy. -/
theorem not_both_by_proxy (m : Bool) (w : Nat) : celebrationOk .byProxy .byProxy m w = false := rfl

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 5 (vigor 1900-01-01). The minister sends the duplicate of the record
to the registry within three days of the celebration (days counted from the celebration). -/
def duplicateSentInTime (celebration sent : Nat) : Bool := celebration ≤ sent && sent ≤ celebration + 3

/-- Source: Lei 16/2001 [corpo] art. 19 n.º 6 (vigor 1900-01-01). The conservador transcribes within two days
(of receipt) and communicates it to the minister by the end of the day after the transcription. -/
def transcriptionInTime (received transcribed communicated : Nat) : Bool :=
  received ≤ transcribed && transcribed ≤ received + 2 &&
  transcribed ≤ communicated && communicated ≤ transcribed + 1

/-- If every step meets its deadline and the duplicate arrives the day it is sent, the minister learns of the
transcription at most six days after the celebration. -/
theorem chain_at_most_six (c s t k : Nat)
    (h1 : duplicateSentInTime c s = true) (h2 : transcriptionInTime s t k = true) : k ≤ c + 6 := by
  simp [duplicateSentInTime, transcriptionInTime] at h1 h2
  omega

/-! ## Art. 29: buildings used for religious ends -/

/-- Source: Lei 16/2001 [corpo] art. 29 n.º 1 (vigor 1900-01-01). With the owner's agreement (or, in horizontal
property, of the majority of the condóminos, by heads), religious use of a building meant for other ends is no
ground for objection or sanction by administrative or local authorities while there is no adequate alternative. -/
def religiousUseShielded (horizontal ownerAgrees : Bool) (agreeing total : Nat)
    (adequateAlternative : Bool) : Bool :=
  let agreed := if horizontal then decide (total < 2 * agreeing) else ownerAgrees
  agreed && !adequateAlternative

/-- The shield lapses as soon as an adequate alternative exists. -/
theorem shield_lapses (h o : Bool) (a t : Nat) : religiousUseShielded h o a t true = false := by
  cases h <;> cases o <;> simp [religiousUseShielded]

/-- A tie among the condóminos is not a majority. -/
theorem tie_not_majority (o : Bool) (n : Nat) : religiousUseShielded true o n (2 * n) false = false := by
  simp [religiousUseShielded]

/-! ## Art. 32: tax benefits -/

/-- Kinds of property listed in art. 32 n.º 1. -/
inductive Property
  | placeOfWorship          -- a)
  | supportFacility         -- b) direct and exclusive support of religious activities
  | seminary                -- c)
  | annexUsedByIPSS         -- d) annexes of a)-c) used by an IPSS
  | garden (forProfit : Bool) -- e) gardens and yards of a)-d)
  | other

/-- Source: Lei 16/2001 [corpo] art. 32 n.º 1 (vigor 2024-11-15). Registered religious legal persons are exempt
from any general, regional or local tax on the properties a) to d), and on gardens and yards e) not used for profit. -/
def propertyExempt (registered : Bool) : Property → Bool
  | .placeOfWorship | .supportFacility | .seminary | .annexUsedByIPSS => registered
  | .garden forProfit => registered && !forProfit
  | .other => false

/-- Source: Lei 16/2001 [corpo] art. 32 n.º 2 (vigor 2024-11-15). Exemption from sisa and gift/inheritance tax (or
their substitutes) on acquisitions for religious ends and on instituting foundations once registered. -/
def transferExempt (registered acquisitionForReligiousEnds foundationRegistered : Bool) : Bool :=
  registered && (acquisitionForReligiousEnds || foundationRegistered)

/-- Source: Lei 16/2001 [corpo] art. 32 n.º 3 (vigor 2024-11-15). Donations by individuals to registered religious
legal persons count at 130 % (in 10⁻⁵ cent); the deduction from the IRS collection then follows the cited EBF rule (alíneas b) and c)
of its artigo 63.º n.º 1), a parameter `ebfDeduction` here. -/
def donationCounted (donation : Cents) : Int := scaled donation 130000

def donationDeduction (ebfDeduction : Int → Int) (registered : Bool) (donation : Cents) : Int :=
  if registered then ebfDeduction (donationCounted donation) else 0

/-- The taxpayer's choice in the IRS return (n.º 4 and 6). -/
inductive Consignment | none | church | charity

/-- Source: Lei 16/2001 [corpo] art. 32 n.º 4 (vigor 2024-11-15). 1 % of the IRS assessed may go to a church or
community radicated in the country that applied for the benefit. Source: Lei 16/2001 [corpo] art. 32 n.º 6 (vigor
2024-11-15). A taxpayer not using n.º 4 may make an equivalent consignment to a public-utility charity or IPSS.
Result in 10⁻⁵ cent. -/
def consigned (irsAssessed : Cents) (churchRadicated churchApplied : Bool) : Consignment → Int
  | .none => 0
  | .church => if churchRadicated && churchApplied then scaled irsAssessed 1000 else 0
  | .charity => scaled irsAssessed 1000

/-- Whatever the choice, the consignment never exceeds 1 % of the IRS assessed: n.º 4 and n.º 6 cannot be added. -/
theorem consigned_le_one_percent (x : Cents) (hx : 0 ≤ x) (r a : Bool) (c : Consignment) :
    consigned x r a c ≤ scaled x 1000 := by
  unfold Cents at *
  cases c <;> simp only [consigned, scaled]
  · omega
  · split <;> omega
  · omega

/-! ## Art. 37, 67: certificate of radication -/

/-- Source: Lei 16/2001 [corpo] art. 37 n.º 2 (vigor 1900-01-01). 30 years of organised social presence in the
country. Source: Lei 16/2001 [corpo] art. 67 (vigor 1900-01-01). Transitionally 26 years in 2001, 27 in 2002, 28 in
2003 and 29 in 2004. -/
def requiredPresence (year : Nat) : Nat :=
  if year = 2001 then 26 else if year = 2002 then 27 else if year = 2003 then 28
  else if year = 2004 then 29 else 30

/-- Source: Lei 16/2001 [corpo] art. 37 n.º 1, 2 (vigor 1900-01-01). A registered church may request the
certificate once it has the required presence, or if founded abroad more than 60 years ago; the minister then
decides on the number of believers and history after hearing the Commission (judgment: `ministerAttests`). -/
def mayRequestCertificate (registered : Bool) (year presenceYears : Nat) (foundedAbroad : Bool)
    (yearsSinceFoundation : Nat) : Bool :=
  registered && (decide (requiredPresence year ≤ presenceYears) ||
    (foundedAbroad && decide (60 < yearsSinceFoundation)))

def radicated (mayRequest ministerAttests : Bool) : Bool := mayRequest && ministerAttests

/-- The transitional schedule rises one year per year from 2001 and joins the permanent 30 years in 2005
without a jump. -/
theorem schedule_smooth :
    ∀ y, 2001 ≤ y → y ≤ 2004 → requiredPresence (y + 1) = requiredPresence y + 1 := by
  intro y h1 h2
  have : y = 2001 ∨ y = 2002 ∨ y = 2003 ∨ y = 2004 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> decide

theorem schedule_le_30 (y : Nat) : requiredPresence y ≤ 30 := by
  unfold requiredPresence; split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-! ## Art. 38, 40: instruction and compulsory registration -/

/-- Source: Lei 16/2001 [corpo] art. 38 n.º 1, 3 (vigor 1900-01-01). An invitation to supply missing elements (or
to a hearing) must be made within 90 days of the application; missing elements are supplied within 60 days of the
invitation. Days counted from the application. -/
def invitationInTime (invitationDay : Nat) : Bool := invitationDay ≤ 90

def supplyInTime (invitationDay supplyDay : Nat) : Bool :=
  invitationDay ≤ supplyDay && supplyDay ≤ invitationDay + 60

/-- Source: Lei 16/2001 [corpo] art. 40 n.º 1, 2 (vigor 1900-01-01). Registration becomes compulsory one year
(`yearDays`) after the application unless a refusal was notified by registered letter; for churches, communities
and their representative organisations the year is suspended for the art. 38 period (`suspensionDays`). -/
def registrationCompulsory (yearDays day : Nat) (isChurch : Bool) (suspensionDays : Nat)
    (refusalNotifiedByRegisteredLetter : Bool) : Bool :=
  !refusalNotifiedByRegisteredLetter &&
    decide (yearDays + (if isChurch then suspensionDays else 0) ≤ day)

/-- When the suspension is only the 60-day supply period (no hearing), a church's registration is compulsory
at the latest 60 days after the plain one-year term. -/
theorem compulsory_by_year_plus_60 (yd day s : Nat) (hs : s ≤ 60) (h : yd + 60 ≤ day) :
    registrationCompulsory yd day true s false = true := by
  simp [registrationCompulsory]; omega

/-! ## Art. 47: refusing to negotiate an agreement -/

/-- Source: Lei 16/2001 [corpo] art. 47 (vigor 1900-01-01). Grounds for refusing to negotiate: a) conformity with
Portuguese law not ensured; b) less than five years since a prior proposal was refused; c) no new law needed;
d) the essential content does not deserve approval. `yearsSincePriorRefusal = none` means no prior refusal. -/
def mayRefuseNegotiation (conformityNotEnsured : Bool) (yearsSincePriorRefusal : Option Nat)
    (noNewLawNeeded contentNotApproved : Bool) : Bool :=
  conformityNotEnsured ||
  (match yearsSincePriorRefusal with | some n => decide (n < 5) | none => false) ||
  noNewLawNeeded || contentNotApproved

end Law.Acts.Lei_16_2001.P007
