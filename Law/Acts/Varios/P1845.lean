import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1845: small acts (medical teaching posts, retired doctors, administrative deadlines, private-copy
# levy, 2023 collector coins, Azores public employment, gas networks)

## Articles formalized
* DL 312/1984 art. 9 (≥ 36 h weekly; allowances 100 % / 30 % / 35 %; n.º 3 percentages of another act as a parameter),
  10 (accumulation with consent; 40 % of the assistant's salary for 9 h = 6 h classes + 3 h students), 11 (rank of the
  invited post by medical rank; annual contracts, ≤ 4 renewals, then 5-year reconductions; 30 % supplement).
* DL 89/2010 art. 7 (10-day communication to the CGA; failure makes the director jointly liable), 9 (n.º 1 scope;
  n.º 3 reappraisal within 90 days of entry into force), 10 (regime in force until 2025-12-31, except art. 8).
* DL 73/2014 art. 5 (90 days) and 6 (1 year) compliance deadlines from entry into force.
* DL 114-B/2024 art. 15 (list notified and published within 20 days of the start of the merger).
* Lei 62/1998 art. 3 (3 % of the pre-VAT price), 4 (exemptions, prior declaration, 15-day silence substitute,
  n.º 4 and 5), 6 n.º 6 (running costs ≤ 20 % of revenue), 8 (commission ½ / ¼ / ¼, yearly meeting, majority of
  present with casting vote), 9 (coimas 500–5 000 € and 250–1 500 €, proceeds 60/40), 10 (entry into force
  30 days after publication: 1998-10-01).
* Portaria 117/2023 art. 2 (face values and finishes), 3 (technical specifications), 4 (issue limits).
* DLR 26/2008/A art. 6 (mandatory selection methods, weights n.º 15–17, prior authorisations as Bool inputs),
  8 (integration: > 2 years with ≤ 5 % interruptions; ≥ 4 years with ≤ 30 days interruptions), 11 (service 2004–2008;
  frozen period 2005-08-30 to 2007-12-31 credited half at entry into force and half on 2009-09-01).
* DL 232/1990 art. 3-A (urgent repairs need no prior licence, communication within 3 working days), 7 (final
  drawings within 90 days; semester plans by 15 January / 15 July).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); products `cents × rate` are kept exact (units 10⁻⁵ cent); none
  of the articles says how to round.
* Day-count deadlines are calendar days from the trigger day excluded (`Date.addDays`), except DL 232/1990 art. 3-A
  n.º 5 ("três dias úteis"), which uses `Law.Prazos.addC` with a working-day predicate supplied by the caller.
* Dates of entry into force that the batch articles do not state (DL 89/2010, DL 73/2014, DLR 26/2008/A) are
  parameters. Lei 62/1998 publication date 1998-09-01 is taken from the DR header shown with art. 10.
* "1 ano" (DL 73/2014 art. 6) is the same calendar label one year later (29 February not treated).
* DL 312/1984 art. 11 n.º 2: "prorrogáveis ... por um máximo de quatro vezes" read as at most 4 renewals of one year,
  so at most 5 years before the 5-year reconductions start.
* Lei 62/1998 art. 8 n.º 4: "maioria dos membros presentes" = more than half of those present; the president's casting
  vote decides an exact tie.
* DLR 26/2008/A art. 6 n.º 17: with one test applied, 60 % + 30 % leaves 10 % for the specific test of n.º 12; with
  both, 30 + 30 + 30 leaves 10 %. Weights in percent.
* DLR 26/2008/A art. 8 n.º 2: the 5 % tolerance is checked as `100 × interruptions ≤ 5 × total period`.
* Judgment inputs (consent of the hospital, "recusa fundamentada", "devidamente fundamentada", exemption purposes)
  are Bool parameters.

## Notes (not findings)
* DL 89/2010 art. 10 (vigor 2025-03-11): the regime, apart from art. 8, ended on 2025-12-31; at the DB snapshot
  (2026-12-09) it no longer applies (`regime89_expired_at_snapshot`). Arts. 7 and 9 are formalized as rules of a
  spent regime.
* DL 73/2014 art. 5 and 6 are transitional deadlines from 2014, long spent.
* Portaria 117/2023 art. 3 n.º 5 a) says «As moedas de prata com acabamento normal são cunhadas em liga de
  cuproníquel»: "de prata" is a drafting slip (the normal finish is cupro-nickel everywhere else); encoded as
  cupro-nickel.
* Portaria 117/2023 art. 2 n.º 1 h), art. 3 n.º 6 and art. 4 h) are revoked; the coin h) is absent from the tables.
* DB artefact: the numbered paragraphs of DL 89/2010 art. 7 and 9 and DLR 26/2008/A art. 8 run together without line
  breaks; the text is otherwise complete.
* DL 312/1984 art. 9 n.º 3 relies on percentages of quadro I of DL 310/82, which is not in the batch: a parameter.

## Findings
None.

## Left out
Purely organisational parts: DL 312/1984 art. 9 n.º 1 and 4; DL 73/2014 art. 6 n.º 3; DL 114-B/2024 art. 15 n.º 1
(who approves); Lei 62/1998 art. 3 n.º 1 and 3, art. 6 n.º 1–5 and 7–12, art. 9 n.º 3–4; DLR 26/2008/A art. 6 n.º 2,
7–10, 13, 14, 18, 19, art. 8 n.º 7–9, art. 11 n.º 4–6, 8; DL 232/1990 art. 3-A n.º 1–3, 6–7, art. 7 n.º 2, 4. The
technical table annexed to Lei 62/1998 (art. 3 n.º 4) is not in the batch.
-/

namespace Law.Acts.Varios.P1845

open Law

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- A coima frame in euro. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-! ## DL 312/1984 -/

/-- Source: DL 312/1984 [corpo] art. 9 n.º 2 (vigor 1985-07-29). The teaching / assistant functions are exercised
within the hospital service time, with a minimum of 36 hours per week. -/
def weeklyHoursOk312 (hours : Nat) : Bool := 36 ≤ hours

/-- Allowances of art. 9 n.º 2, exact in units of 10⁻⁵ cent: a) 100 % of the teaching salary and its accessories (paid
by the school), b) 30 % of the full-time medical salary (paid by the hospital), c) during the internato complementar,
the assistant and trainee assistant receive 35 % of the "tempo completo prolongado" salary instead of b). -/
structure Allowances312 where
  school : Int
  hospital : Int
  deriving Repr

/-- Source: DL 312/1984 [corpo] art. 9 n.º 2 a) b) c) (vigor 1985-07-29). `inInternato` selects c) for assistants
in the internato complementar; the hospital part is 30 % of the full-time medical salary otherwise. -/
def allowances312 (teachingSalaryAndExtras medicalFullTime medicalProlonged : Cents) (inInternato : Bool) :
    Allowances312 :=
  { school := scaled teachingSalaryAndExtras 100000
    hospital := if inInternato then scaled medicalProlonged 35000 else scaled medicalFullTime 30000 }

/-- Source: DL 312/1984 [corpo] art. 9 n.º 3 (vigor 1985-07-29). Teachers in posts of assistente hospitalar, chefe
de serviço or consultor also receive the full allowances of quadro I of DL 310/82 (percentage `quadroRate`, a
parameter) whenever they hold management posts or work "tempo completo prolongado". -/
def extra312 (holdsSeniorPost managementOrProlonged : Bool) (base : Cents) (quadroRate : Rate) : Int :=
  if holdsSeniorPost && managementOrProlonged then scaled base quadroRate else 0

/-- Source: DL 312/1984 [corpo] art. 10 n.º 1 (vigor 1985-07-29). Interns of the internato complementar and assistants
of the medical careers may accumulate with an invited part-time assistant post only with the hospital's consent. -/
def mayAccumulate312 (internOrAssistant hospitalConsents : Bool) : Bool := internOrAssistant && hospitalConsents

/-- Source: DL 312/1984 [corpo] art. 10 n.º 2 (vigor 1985-07-29). 40 % of the university assistant's salary. -/
def partTimePay312 (assistantSalary : Cents) : Int := scaled assistantSalary 40000

/-- Source: DL 312/1984 [corpo] art. 10 n.º 2 (vigor 1985-07-29). 9 weekly hours: 6 of classes and 3 of student
attendance. -/
def partTimeHoursOk312 (classes attendance : Nat) : Bool := classes = 6 && attendance = 3

theorem partTimeHours_total (c a : Nat) (h : partTimeHoursOk312 c a = true) : c + a = 9 := by
  unfold partTimeHoursOk312 at h; simp at h; omega

/-- Medical ranks named in DL 312/1984 art. 11 n.º 1. -/
inductive MedRank
  | assistenteRegente   -- assistente hospitalar / saúde pública / clínica geral teaching a discipline
  | chefeOuConsultor    -- chefe de serviço hospitalar / saúde pública, consultor de clínica geral
  | diretorServico
  deriving DecidableEq, Repr

inductive InvitedRank | auxiliar | associado | catedratico
  deriving DecidableEq, Repr

/-- Source: DL 312/1984 [corpo] art. 11 n.º 1 a) b) c) (vigor 1985-07-29). Invited professorial rank by medical rank. -/
def invitedRank : MedRank → InvitedRank
  | .assistenteRegente => .auxiliar
  | .chefeOuConsultor => .associado
  | .diretorServico => .catedratico

/-- Source: DL 312/1984 [corpo] art. 11 n.º 2 (vigor 1985-07-29). Annual contracts, renewable for equal periods at
most four times, then reconductions of 5 years. Total years after `renewals` annual renewals and `recond`
reconductions; `none` if a fifth renewal is attempted, or a reconduction is made before the four annual renewals
(reading "subsequentemente" as after the annual phase). -/
def contractYears312 (renewals recond : Nat) : Option Nat :=
  if renewals ≤ 4 then
    if recond = 0 then some (1 + renewals)
    else if renewals = 4 then some (5 + 5 * recond) else none
  else none

/-- The annual phase lasts at most 5 years. -/
theorem annualPhase_le5 (r : Nat) (y : Nat) (h : contractYears312 r 0 = some y) : y ≤ 5 := by
  unfold contractYears312 at h; split at h <;> simp at h; omega

/-- Source: DL 312/1984 [corpo] art. 11 n.º 3 (vigor 1985-07-29). Supplement of 30 % of the salary of the invited
category, paid by the faculty, on top of the hospital pay, even under exclusive dedication. -/
def supplement312 (categorySalary : Cents) (_exclusive : Bool) : Int := scaled categorySalary 30000

/-! ## DL 89/2010 -/

/-- Source: DL 89/2010 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Start and end of a contract with a retired doctor are
communicated to the CGA within at most 10 days of each event (day numbers). -/
def communicationTimely89 (eventDay commDay : Nat) : Bool := eventDay ≤ commDay && commDay ≤ eventDay + 10

/-- Source: DL 89/2010 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Failure to communicate on time makes the head of the
SNS service personally and jointly liable, with the retired doctor, for repaying the CGA what it paid unduly. -/
def directorJointlyLiable89 (eventDay : Nat) (commDay : Option Nat) (undulyPaid : Cents) : Bool :=
  0 < undulyPaid &&
  match commDay with
  | none => true
  | some c => !communicationTimely89 eventDay c

theorem timely_not_liable (e c : Nat) (u : Cents) (h : communicationTimely89 e c = true) :
    directorJointlyLiable89 e (some c) u = false := by
  simp [directorJointlyLiable89, h]

/-- Source: DL 89/2010 [corpo] art. 9 n.º 1 e 3 (vigor 1900-01-01). The decree applies to every existing situation
whatever its start date; situations not covered by n.º 2 (e.g. SNS contracts with companies) must be reappraised
within 90 days of the entry into force (a parameter). -/
def reappraisalDeadline89 (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 90

/-- Source: DL 89/2010 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Timeliness of the reappraisal. -/
def reappraisalTimely89 (entryIntoForce done : Date) : Bool := decide (done ≤ reappraisalDeadline89 entryIntoForce)

/-- Source: DL 89/2010 [corpo] art. 10 (vigor 2025-03-11). End of the regime. -/
def regimeEnd89 : Date := ⟨2025, 12, 31⟩

/-- Source: DL 89/2010 [corpo] art. 10 (vigor 2025-03-11). The regime applies until 31 December 2025, except art. 8,
which has no end date. -/
def appliesOn89 (article : Nat) (d : Date) : Bool := article == 8 || decide (d ≤ regimeEnd89)

theorem regime89_expired_at_snapshot (a : Nat) (h : a ≠ 8) : appliesOn89 a snapshot = false := by
  simp [appliesOn89, h]; decide

/-! ## DL 73/2014 -/

/-- Source: DL 73/2014 [decreto] art. 5 (vigor 1900-01-01). State services must register their websites (art. 47
n.º 4 of DL 135/99 as amended) within 90 days after the entry into force (a parameter). -/
def websiteDeadline73 (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 90

/-- Source: DL 73/2014 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). Full compliance with art. 28-A of DL 135/99, and
use of the iAP as preferred channel, within 1 year of the entry into force. -/
def officialDocsDeadline73 (entryIntoForce : Date) : Date := plusYears entryIntoForce 1

/-! ## DL 114-B/2024 -/

/-- Source: DL 114-B/2024 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The nominative list is notified to each worker
and published on the SG website within 20 days of the start of the merger process. -/
def listTimely114B (mergerStart notified published : Date) : Bool :=
  decide (notified ≤ Date.addDays mergerStart 20) && decide (published ≤ Date.addDays mergerStart 20)

/-! ## Lei 62/1998 -/

/-- Source: Lei 62/1998 [decreto] art. 3 n.º 2 (vigor 2015-07-05). For habitual commercial copying serving the public,
the retail price includes a fair compensation of 3 % of the price before VAT (exact, 10⁻⁵ cent). -/
def copyCompensation62 (habitualCommercial : Bool) (priceBeforeVat : Cents) : Int :=
  if habitualCommercial then scaled priceBeforeVat 3000 else 0

/-- Exemption grounds of Lei 62/1998 art. 4 n.º 1 a) to e). -/
inductive Ground62 | audiovisualOwn | disability | heritage | professionalAuthor | publicMissions
  deriving DecidableEq, Repr

/-- Purchase facts relevant to art. 4. -/
structure Purchase62 where
  ground : Option Ground62
  /-- n.º 2 a): a declaration was requested from the managing entity before the purchase -/
  requestedBefore : Bool
  requestDay : Nat
  purchaseDay : Nat
  /-- declaration issued, and its exhibition at the purchase (n.º 2 b) -/
  declarationShown : Bool
  /-- proof of submission of the request shown instead (n.º 3) -/
  receiptShown : Bool
  reasonedRefusal : Bool
  /-- n.º 4: legal person using media of 2.3 p)/q) of the annex in document systems without protected works,
  not made available to individuals -/
  n4 : Bool
  /-- n.º 5 -/
  forExport : Bool
  deriving Repr

/-- Source: Lei 62/1998 [decreto] art. 4 n.º 1 a 5 (vigor 2015-07-05). Exempt iff exported (n.º 5), or within n.º 4,
or a ground of n.º 1 is present and the procedure of n.º 2 is met: request before purchase and declaration shown, or
(n.º 3) no reasoned refusal, more than 15 days elapsed since the request, and the receipt is shown. -/
def exempt62 (p : Purchase62) : Bool :=
  p.forExport || p.n4 ||
  (p.ground.isSome && p.requestedBefore && decide (p.requestDay ≤ p.purchaseDay) &&
    (p.declarationShown ||
     (!p.reasonedRefusal && decide (p.requestDay + 15 < p.purchaseDay) && p.receiptShown)))

/-- The 15-day substitute is never available before the 16th day after the request. -/
theorem receipt_needs_15_days (p : Purchase62) (h1 : p.forExport = false) (h2 : p.n4 = false)
    (h3 : p.declarationShown = false) (h : exempt62 p = true) : p.requestDay + 15 < p.purchaseDay := by
  simp [exempt62, h1, h2, h3] at h; omega

/-- Source: Lei 62/1998 [decreto] art. 6 n.º 6 (vigor 2015-07-05). Running costs of the managing entity must not exceed
20 % of total revenue from the compensations. -/
def costsOk62 (costs revenue : Cents) : Bool := decide (100 * costs ≤ 20 * revenue)

/-- Source: Lei 62/1998 [decreto] art. 8 n.º 1 (vigor 2015-07-05). Besides the State president: half designated by
right holders, a quarter by manufacturers/importers, a quarter by consumers. Valid iff the shares match. -/
def compositionOk62 (holders makers consumers : Nat) : Bool :=
  let n := holders + makers + consumers
  2 * holders == n && 4 * makers == n && 4 * consumers == n

/-- The designated members must number a multiple of 4. -/
theorem composition_mult4 (h m c : Nat) (hc : compositionOk62 h m c = true) : (h + m + c) % 4 = 0 := by
  simp [compositionOk62] at hc; omega

/-- Source: Lei 62/1998 [decreto] art. 8 n.º 3 (vigor 2015-07-05). Meets at least once a year, convened by the president
or at the written request of a majority of the members. -/
def meetingConvened62 (byPresident : Bool) (requesters members : Nat) : Bool :=
  byPresident || decide (2 * requesters > members)

/-- Source: Lei 62/1998 [decreto] art. 8 n.º 3 (vigor 2015-07-05). The yearly-meeting duty is met in a year with at
least one meeting. -/
def yearlyDutyMet62 (meetingsInYear : Nat) : Bool := 1 ≤ meetingsInYear

/-- Source: Lei 62/1998 [decreto] art. 8 n.º 4 (vigor 2015-07-05). Majority of members present; casting vote of the
president on a tie. -/
def approved62 (present votesFor : Nat) (presidentFor : Bool) : Bool :=
  decide (2 * votesFor > present) || (decide (2 * votesFor = present) && presidentFor)

/-- On a tie the outcome is exactly the president's vote. -/
theorem tie_president (n : Nat) (b : Bool) : approved62 (2 * n) n b = b := by
  cases b <;> simp [approved62]

inductive Inf62 | saleWithoutCompensation | noCommunication
  deriving DecidableEq, Repr

/-- Source: Lei 62/1998 [decreto] art. 9 n.º 1 e 2 (vigor 2015-07-05). Coima frames in euro: sale in breach of art. 3
n.º 2 and 4, 500 € to 5 000 €; failure to send the communication of art. 5 n.º 5, 250 € to 1 500 €. -/
def frame62 : Inf62 → Frame
  | .saleWithoutCompensation => ⟨500, 5000⟩
  | .noCommunication => ⟨250, 1500⟩

/-- The milder infraction has a strictly lower frame at both ends, and the frames overlap. -/
theorem frames62_ordered :
    (frame62 .noCommunication).lo < (frame62 .saleWithoutCompensation).lo ∧
    (frame62 .noCommunication).hi < (frame62 .saleWithoutCompensation).hi ∧
    (frame62 .saleWithoutCompensation).lo ≤ (frame62 .noCommunication).hi := by decide

/-- Source: Lei 62/1998 [decreto] art. 9 n.º 5 (vigor 2015-07-05). Proceeds: 60 % State, 40 % IGAC (in percent). -/
def proceeds62 (stateShare : Bool) : Nat := if stateShare then 60 else 40

theorem proceeds62_total : proceeds62 true + proceeds62 false = 100 := rfl

/-- Source: Lei 62/1998 [decreto] art. 10 (vigor 2015-07-05). Published in DR n.º 201/1998 of 1998-09-01; enters into
force 30 days after publication. -/
def entry62 : Date := Date.addDays ⟨1998, 9, 1⟩ 30

theorem entry62_eq : entry62 = ⟨1998, 10, 1⟩ := by decide

/-! ## Portaria 117/2023 -/

/-- The collector coins of Portaria 117/2023 (h) revoked). -/
inductive Coin | moeda | literacia | miragaia | mobiliario | hortela | unicornio | joseAfonso | bordalo | mundoDigital
  deriving DecidableEq, Repr

inductive Finish | normal | proofSilver | proofGold
  deriving DecidableEq, Repr

/-- Source: Portaria 117/2023 [corpo] art. 2 n.º 2 a 5 (vigor 2023-12-27). Face value in cents. -/
def faceValue : Coin → Nat
  | .moeda => 250
  | .literacia => 750
  | .miragaia | .mobiliario | .hortela | .unicornio | .joseAfonso => 500
  | .bordalo | .mundoDigital => 1000

/-- Source: Portaria 117/2023 [corpo] art. 2 n.º 6 e 7 (vigor 2023-12-27). Coins b) to g) are minted in normal and
proof finish; a), i), j) only in proof. -/
def hasNormalFinish : Coin → Bool
  | .moeda | .bordalo | .mundoDigital => false
  | _ => true

inductive Metal | gold999 | silver925 | cuNi25
  deriving DecidableEq, Repr

inductive Edge | serrilhado | liso
  deriving DecidableEq, Repr

/-- Technical specification: mass in mg, mass tolerance and fineness tolerance in milli-percent, diameter in mm. -/
structure Spec where
  metal : Metal
  fineTol : Nat
  massMg : Nat
  massTol : Nat
  diamMm : Nat
  edge : Edge
  deriving DecidableEq, Repr

/-- Source: Portaria 117/2023 [corpo] art. 3 n.º 1 a 8 (vigor 2023-12-27). Specifications by coin and finish:
gold ≥ 99,9 %; silver 92,5 % ± 1 %; cupro-nickel 25 % Ni ± 1,5 %. `none` = not minted in that finish. -/
def spec : Coin → Finish → Option Spec
  | .moeda, .proofGold => some ⟨.gold999, 0, 15550, 2000, 28, .serrilhado⟩
  | .literacia, .normal => some ⟨.cuNi25, 1500, 18500, 3000, 33, .serrilhado⟩
  | .literacia, .proofSilver => some ⟨.silver925, 1000, 13500, 1500, 33, .serrilhado⟩
  | .miragaia, .normal | .hortela, .normal => some ⟨.cuNi25, 1500, 14000, 3000, 30, .serrilhado⟩
  | .miragaia, .proofSilver | .hortela, .proofSilver => some ⟨.silver925, 1000, 14000, 1500, 30, .serrilhado⟩
  | .mobiliario, .normal => some ⟨.cuNi25, 1500, 14000, 3000, 30, .liso⟩
  | .mobiliario, .proofSilver => some ⟨.silver925, 1000, 14000, 1500, 30, .serrilhado⟩
  | .mobiliario, .proofGold => some ⟨.gold999, 0, 15550, 2000, 30, .serrilhado⟩
  | .unicornio, .normal | .joseAfonso, .normal => some ⟨.cuNi25, 1500, 14000, 3000, 30, .serrilhado⟩
  | .unicornio, .proofSilver | .joseAfonso, .proofSilver => some ⟨.silver925, 1000, 14000, 1500, 30, .serrilhado⟩
  | .unicornio, .proofGold | .joseAfonso, .proofGold => some ⟨.gold999, 0, 15550, 2000, 30, .serrilhado⟩
  | .bordalo, .proofSilver => some ⟨.silver925, 1000, 19300, 5000, 40, .serrilhado⟩
  | .mundoDigital, .proofSilver => some ⟨.silver925, 1000, 27000, 1500, 40, .serrilhado⟩
  | _, _ => none

/-- A struck coin conforms if its mass is within the tolerance of the specification. -/
def massConforms (s : Spec) (massMg : Nat) : Bool :=
  100000 * massMg ≤ s.massMg * (100000 + s.massTol) && s.massMg * (100000 - s.massTol) ≤ 100000 * massMg

def allCoins : List Coin :=
  [.moeda, .literacia, .miragaia, .mobiliario, .hortela, .unicornio, .joseAfonso, .bordalo, .mundoDigital]

def allFinishes : List Finish := [.normal, .proofSilver, .proofGold]

/-- Art. 3 is consistent with art. 2: a normal-finish specification exists exactly for the coins of art. 2 n.º 6,
every coin has a proof specification, and the diameter depends only on the face value (2,50 € → 28 mm,
7,50 € → 33 mm, 5 € → 30 mm, 10 € → 40 mm). -/
theorem specs_consistent :
    allCoins.all (fun c => (spec c .normal).isSome == hasNormalFinish c) = true ∧
    allCoins.all (fun c => (spec c .proofSilver).isSome || (spec c .proofGold).isSome) = true ∧
    allCoins.all (fun c => allFinishes.all (fun f => match spec c f with
      | some s => s.diamMm == (match faceValue c with | 250 => 28 | 750 => 33 | 500 => 30 | _ => 40)
      | none => true)) = true := by decide

/-- Issue limit and authorised proof mintage per metal (art. 4). -/
structure Limit where
  limitEur : Nat
  proofSilver : Nat
  proofGold : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 117/2023 [corpo] art. 4 a) a j) (vigor 2023-12-27). Issue limits in euro and maximum proof
mintages authorised to the INCM. -/
def limit : Coin → Limit
  | .moeda => ⟨6250, 0, 2500⟩
  | .literacia => ⟨243750, 2500, 0⟩
  | .miragaia => ⟨165000, 3000, 0⟩
  | .mobiliario => ⟨175000, 3000, 2000⟩
  | .hortela => ⟨165000, 3000, 0⟩
  | .unicornio => ⟨175000, 3000, 2000⟩
  | .joseAfonso => ⟨175000, 3000, 2000⟩
  | .bordalo => ⟨40000, 4000, 0⟩
  | .mundoDigital => ⟨40000, 4000, 0⟩

/-- Total face value of the authorised proof coins, in cents. -/
def proofFace (c : Coin) : Nat := ((limit c).proofSilver + (limit c).proofGold) * faceValue c

/-- Source: Portaria 117/2023 [corpo] art. 4 (vigor 2023-12-27). A mintage (counts per finish) is within the issue
limit and the proof authorisations. -/
def mintageOk (c : Coin) (normal silver gold : Nat) : Bool :=
  silver ≤ (limit c).proofSilver && gold ≤ (limit c).proofGold &&
  (hasNormalFinish c || normal == 0) &&
  (normal + silver + gold) * faceValue c ≤ 100 * (limit c).limitEur

/-- Art. 4 is internally consistent: the authorised proof coins always fit in the limit, and a proof mintage is only
authorised in a metal for which art. 3 gives a specification. For the proof-only coins a), i), j) the limit equals
exactly the face value of the authorised proof coins. -/
theorem limits_consistent :
    allCoins.all (fun c => proofFace c ≤ 100 * (limit c).limitEur) = true ∧
    allCoins.all (fun c => (decide ((limit c).proofSilver = 0) || (spec c .proofSilver).isSome) &&
                           (decide ((limit c).proofGold = 0) || (spec c .proofGold).isSome)) = true ∧
    allCoins.all (fun c => hasNormalFinish c || proofFace c == 100 * (limit c).limitEur) = true := by decide

/-- The full authorised proof mintage is always lawful. -/
theorem full_proof_ok : allCoins.all (fun c => mintageOk c 0 (limit c).proofSilver (limit c).proofGold) = true := by
  decide

/-! ## DLR 26/2008/A -/

/-- Selection methods of art. 6 n.º 11–17. -/
structure Methods where
  knowledge : Bool
  competence : Bool
  curricular : Bool
  /-- n.º 12: a specific test, provided by law and duly reasoned -/
  specific : Bool
  specificLawfulAndReasoned : Bool
  /-- n.º 12: a professional selection interview (excluded unless mandatory under national law) -/
  interview : Bool
  interviewMandatoryNational : Bool
  deriving Repr

/-- Source: DLR 26/2008/A [corpo] art. 6 n.º 11 e 12 (vigor 1900-01-01). Mandatory methods: knowledge and/or
competence test plus curricular assessment; an extra specific test only if provided by law and reasoned; no selection
interview unless national law makes it mandatory. -/
def methodsOk (m : Methods) : Bool :=
  (m.knowledge || m.competence) && m.curricular &&
  (!m.specific || m.specificLawfulAndReasoned) &&
  (!m.interview || m.interviewMandatoryNational)

/-- Weights in percent of the final score. -/
structure Weights where
  knowledge : Nat
  competence : Nat
  curricular : Nat
  specific : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 26/2008/A [corpo] art. 6 n.º 15 a 17 (vigor 1900-01-01). Without a specific test: one test ≥ 50 %
and curricular ≥ 30 % (n.º 15), or both tests and curricular ≥ 30 % each (n.º 16). With a specific test (n.º 17):
both tests 30 % each, or the single test 60 %, and curricular 30 %. Weights sum to 100. -/
def weightsOk (m : Methods) (w : Weights) : Bool :=
  w.knowledge + w.competence + w.curricular + w.specific == 100 &&
  (m.knowledge || w.knowledge == 0) && (m.competence || w.competence == 0) &&
  (m.specific || w.specific == 0) &&
  if m.specific then
    w.curricular == 30 &&
    (if m.knowledge && m.competence then w.knowledge == 30 && w.competence == 30
     else w.knowledge + w.competence == 60)
  else if m.knowledge && m.competence then
    30 ≤ w.knowledge && 30 ≤ w.competence && 30 ≤ w.curricular
  else 50 ≤ w.knowledge + w.competence && 30 ≤ w.curricular

/-- Under n.º 17 the specific test always weighs exactly 10 %. -/
theorem specific_weight_10 (m : Methods) (w : Weights) (hs : m.specific = true) (h : weightsOk m w = true) :
    w.specific = 10 := by
  simp only [weightsOk, hs] at h
  cases hk : m.knowledge <;> cases hc : m.competence <;> simp_all <;> omega

/-- The n.º 17 weights also respect the n.º 15 / 16 minima (one test 60 ≥ 50; both 30 ≥ 30). -/
theorem n17_meets_minima (m : Methods) (w : Weights) (hs : m.specific = true) (h : weightsOk m w = true) :
    30 ≤ w.curricular ∧ ((m.knowledge && m.competence) = false → 50 ≤ w.knowledge + w.competence) := by
  simp only [weightsOk, hs] at h
  cases hk : m.knowledge <;> cases hc : m.competence <;> simp_all <;> omega

/-- Source: DLR 26/2008/A [corpo] art. 6 n.º 1, 3, 5 e 6 (vigor 1900-01-01). A recruitment step is lawful given the
required prior authorisations: recruitment needs the finance / public administration members' authorisation;
admitting candidates without the required qualification needs the public administration member's authorisation; a
pay position above the start of the career needs their favourable opinion. The CEAGP alternative (n.º 5) replaces
the competition. -/
def recruitmentAuthorised (financeAuth unqualifiedAdmitted paAuthUnqualified aboveStart opinionAbove : Bool) : Bool :=
  financeAuth && (!unqualifiedAdmitted || paAuthUnqualified) && (!aboveStart || opinionAbove)

/-- A worker's record for the integration of art. 8. Days. -/
structure Service8 where
  /-- n.º 1: administrative provision or fixed-term contract, permanent needs, full time -/
  contractCAPorTerm : Bool
  /-- n.º 3: also service provision -/
  serviceProvision : Bool
  periodDays : Nat
  /-- interruptions not equated by law to effective service -/
  interruptionDays : Nat
  /-- of which, interruptions in the last two years before entry into force -/
  interruptionsLast2y : Nat
  teacherNonHigher : Bool
  deriving Repr

/-- Source: DLR 26/2008/A [corpo] art. 8 n.º 1 a 4 e 9 (vigor 1900-01-01). Eligibility for integration: more than two
years (730 days) uninterrupted under CAP / fixed-term contract, interruptions in the last two years up to 5 % of the
period being irrelevant (n.º 2); or at least four years (1 460 days), also as service provision, interruptions totalling
up to 30 days being irrelevant (n.º 3, 4). Teachers of non-higher education are excluded (n.º 9). -/
def eligible8 (s : Service8) : Bool :=
  !s.teacherNonHigher &&
  ((s.contractCAPorTerm && decide (s.periodDays > 730) && s.interruptionDays == s.interruptionsLast2y &&
      decide (100 * s.interruptionsLast2y ≤ 5 * s.periodDays)) ||
   ((s.contractCAPorTerm || s.serviceProvision) && decide (s.periodDays ≥ 1460) && decide (s.interruptionDays ≤ 30)))

/-- A worker with exactly two years never qualifies under n.º 1 ("há mais de dois anos"), and one with only service
provision needs four years. -/
theorem two_years_not_enough (s : Service8) (h : s.periodDays = 730) : eligible8 s = false := by
  simp [eligible8, h]

/-- Source: DLR 26/2008/A [corpo] art. 11 n.º 1 (vigor 2009-10-15). Service in 2004–2008 inclusive counts for the
repositioning. -/
def relevantYear11 (y : Nat) : Bool := 2004 ≤ y && y ≤ 2008

/-- Source: DLR 26/2008/A [corpo] art. 11 n.º 2 e 3 (vigor 2009-10-15). Counting starts at the last change of pay
position in the period (if any), else 1 January 2004; the evaluation of the year of change does not count. -/
def countFrom11 (lastChange : Option Date) : Date :=
  match lastChange with
  | some d => if relevantYear11 d.y then d else ⟨2004, 1, 1⟩
  | none => ⟨2004, 1, 1⟩

def evaluationCounts11 (lastChange : Option Date) (evalYear : Nat) : Bool :=
  relevantYear11 evalYear &&
  match lastChange with
  | some d => evalYear != d.y
  | none => true

/-- Source: DLR 26/2008/A [corpo] art. 11 n.º 7 (vigor 2009-10-15). The freezing period 30 August 2005 to
31 December 2007, in days (inclusive). -/
def frozenDays11 : Nat := Date.toDays ⟨2007, 12, 31⟩ - Date.toDays ⟨2005, 8, 30⟩ + 1

theorem frozenDays11_eq : frozenDays11 = 854 := by decide

/-- Source: DLR 26/2008/A [corpo] art. 11 n.º 7 a) b) (vigor 2009-10-15). Days of the freezing period credited for
progression by date `d`: 50 % from the entry into force of the decree (a parameter) and 50 % from 1 September 2009. -/
def frozenCredited11 (entryIntoForce d : Date) : Nat :=
  (if entryIntoForce ≤ d then frozenDays11 / 2 else 0) + (if (⟨2009, 9, 1⟩ : Date) ≤ d then frozenDays11 / 2 else 0)

/-- The two halves are exact (854 is even) and the whole period is credited from 1 September 2009 when the decree was
in force by then. -/
theorem frozen_fully_credited (e d : Date) (he : e ≤ d) (hd : (⟨2009, 9, 1⟩ : Date) ≤ d) :
    frozenCredited11 e d = frozenDays11 := by
  simp [frozenCredited11, he, hd, frozenDays11_eq]

/-! ## DL 232/1990 -/

/-- Source: DL 232/1990 [corpo] art. 3-A n.º 4 e 5 (vigor 2000-02-08). Urgent repairs (e.g. ruptures) need no prior
works licence; the gas company must report them to the competent authority within three working days (`workday`
supplied by the caller, day numbers) to regularise the licence. Non-urgent works need a prior licence. -/
def repairLawful232 (workday : Nat → Bool) (urgent hasPriorLicence : Bool) (repairDay : Nat) (reportDay : Option Nat) :
    Bool :=
  if urgent then
    match reportDay with
    | some r => decide (repairDay ≤ r) && decide (r ≤ Law.Prazos.addC workday repairDay 3)
    | none => false
  else hasPriorLicence

/-- Source: DL 232/1990 [corpo] art. 7 n.º 1 e 3 (vigor 2000-02-08). Final drawings delivered to the ministry within
90 days of the date on which the supervising entity declared the project's execution concluded. -/
def finalDrawingsTimely232 (concluded delivered : Date) : Bool :=
  decide (concluded ≤ delivered) && decide (delivered ≤ Date.addDays concluded 90)

/-- Source: DL 232/1990 [corpo] art. 7 n.º 5 (vigor 2000-02-08). Final plans of distribution networks not subject to
prior licensing: works of the 1st semester by 15 July, of the 2nd semester by 15 January of the following year. -/
def planDeadline232 (worksDate : Date) : Date :=
  if worksDate.m ≤ 6 then ⟨worksDate.y, 7, 15⟩ else ⟨worksDate.y + 1, 1, 15⟩

/-- The plan deadline is never before the works date. -/
theorem planDeadline_after (d : Date) (hm : d.m ≤ 12) (hd : d.d ≤ 31) : d ≤ planDeadline232 d := by
  unfold planDeadline232
  split
  · show d.key ≤ Date.key ⟨d.y, 7, 15⟩
    unfold Date.key; simp only; omega
  · show d.key ≤ Date.key ⟨d.y + 1, 1, 15⟩
    unfold Date.key; simp only; omega

end Law.Acts.Varios.P1845
