import Law.Common
import Law.Prazos.Counting

/-!
# Varios — batch 1828

Articles formalized:
* DL 175/2012 [corpo] art. 16 (IHRU participation titles: who may subscribe and hold them, effect of a
  transfer from the averbamento, public majority, transfer of the surplus to the reserve fund).
* DL 54/2016 [decreto] arts. 5, 6, 7, 9, 10, 11, 11-A (Iberian wolf: exceptional permits and the
  competent authority; licence contents, validity, decision and report deadlines; action-plan deadline;
  3-day inspection; compensation for damage to animals with the security-requirement reduction, the
  injury rules, missing animals and animals under one month; exclusions and suspension; payment
  deadline).
* DL 90/2023 [decreto] art. 13 (one-year deadline to register baldios and public-domain property).
* DL 68/2024 [decreto] arts. 8, 14, 15, 24 (CEJURE: two-year renewable comissão de serviço; 12-month
  paid internships at TRU level 16; external legal services: prohibition, 5-day CEJURE reply, silence,
  nullity; 60-day deadline for the portarias).
* DRR 13/2022/A [decreto] arts. 12, 24, 30 (Azores Government: 8-day notice of EU directives;
  quorum, voting members and casting vote of the Conselho do Governo; 5-day signature deadline and the
  routing of each kind of act).
* Lei 35/1998 [corpo] arts. 7, 8, 14, 17, 18, 21, 22 (ONGA: national / regional / local scope by
  activity and number of members; justified absences of representatives up to 10 days a year; support:
  sanctions for irregular use, 1 % IRS consignment and its transfer deadline; registration threshold of
  100 members; 30-day update of the register; transition of old registrations; 90-day regulation
  deadline).

Triaged: DL 68/2024 art. 6 (organisational: list of the director's competences).

## Modelling choices and readings
* Periods: "dias úteis" and plain "dias" of an administrative procedure (ICNF inspection, licence
  decision, ICNF opinion, CEJURE reply, IFAP payment) are counted under CPA art. 87 with
  `Law.Prazos.cpaEnd` on day numbers (`Date.toDays`), for any calendar `C`. Other periods in days
  (reports, register updates, signature, regulation deadlines, "dias seguidos") are calendar days
  (`Date.addDays`); months / years use `Law.Prazos.addMonths`.
* Money in cents; compensation amounts of DL 54/2016 art. 10 are computed exactly in units of
  10⁻⁵ cent (`cents × milli-percent`, as `Law.scaled`), so all the 50 % reductions are exact.
* DL 54/2016 art. 10: the despacho value of n.º 2 is a parameter (`base`, for the animal's age class;
  for an animal under one month, the value of the class starting at one month, halved by n.º 14).
  N.º 5 "reduzido em 50 % do valor referido no n.º 2" has two readings: proportional (the
  indemnity is halved, `compensation`) and literal (half of the n.º 2 value is subtracted, floored at
  0, `compensationLiteral`). They agree whenever the indemnity is exactly the n.º 2 value and differ for
  treatment expenses (n.º 8 b)); see `n5_readings_differ_treatment`. N.º 13 halves the n.º 12 indemnity,
  which already includes n.º 5, so the two reductions multiply. N.º 7 (guard dogs) is read as paying the
  despacho value without the n.º 5 reduction (n.º 7 does not say "sem prejuízo do n.º 5").
  The dog proportion "1 cão por cada 50 / 10 cabeças normais" is read with rounding up
  (`dogsRequired`); the rounding-down reading (`dogsRequiredFloor`) would require no dog below 50 / 10 CN
  (`floor_reading_no_dog`). CN are in hundredths (the CN table of the annex is not in the batch).
* DL 54/2016 art. 5 n.º 1: the list is "designadamente", so a permit outside the listed situations
  is a judgment input (`otherFoundedCase`). The general conditions (no satisfactory alternative, no
  harm to the favourable conservation status) are read as also governing n.º 2.
* DL 54/2016 art. 11 n.º 2: "transitado em julgado nos cinco / três anos anteriores ao pedido" is
  read as final date ≤ request ≤ final date + 5 / 3 years.
* DL 68/2024 art. 15: a CEJURE reply after the 5-day period counts as no reply (n.º 3 b) ii)); the
  service's own lack of resources (n.º 2) is still required when CEJURE is silent.
* Lei 35/1998 art. 7 n.º 3: an ONGA with national activity but fewer than 2 000 members fits none of
  the three definitions literally; `scopeOf` takes a flag `nationalIsSupramunicipal` to read national
  activity as also supramunicipal (`national_small_unclassified`). N.º 4 is read literally: the members
  of a grouping are its member associations, counting only those meeting art. 2 n.º 1.
* Lei 35/1998 art. 22: the publication date 1998-07-18 is the one in the DB header of the act.

## Theorems
* `transfer_can_break_majority` (DL 175/2012 art. 16: n.º 2 alone does not keep n.º 3);
  `reserve_split`.
* `kill_only_n2`, `wild_capture_unlisted` (DL 54/2016 art. 5).
* `dogs_le_cap`, `ovine_cap_reached`, `floor_reading_no_dog`, `insecure_halves`,
  `missing_insecure_quarter`, `compensation_le`, `n5_readings_differ_treatment`,
  `n5_readings_agree_death`, `n2Value_nonneg` (DL 54/2016 art. 10).
* `grave_window_inside` (DL 54/2016 art. 11 n.º 2: the 3-year window is inside the 5-year one).
* `silence_permits` (DL 68/2024 art. 15).
* `casting_idle` (DRR 13/2022/A art. 24: with full attendance and an odd number of voters the casting
  vote never acts).
* `scope_implies_registrable`, `national_small_unclassified` (Lei 35/1998 arts. 7, 17).
* `consignment_exact`, `regulation_deadline_spent` (Lei 35/1998 arts. 14, 22).

## Findings
None.

## Notes (not findings)
* DL 54/2016 art. 10 n.º 5: under the literal reading, an injured animal of an unprotected herd whose
  treatment costs at most half of the despacho value gets nothing (`n5_readings_differ_treatment`);
  the proportional reading avoids it. The despacho may set separate values for injuries, which would
  decide the point; it is not in the DB batch.
* DL 54/2016 art. 10 n.º 5 a) does not say how to count dogs for a mixed herd (cattle and sheep).
* DL 54/2016 art. 6 n.º 1 g): a licence may have no validity period ("se o houver"); then the
  n.º 3 report is never triggered.
* DL 90/2023 art. 13 lacks "no" before "prazo de um ano" (drafting slip, meaning clear).
* DL 54/2016 art. 7, DL 90/2023 art. 13, DL 68/2024 art. 24, Lei 35/1998 arts. 21 and 22 are
  deadlines counted from entry into force / publication; the entry-into-force dates are parameters
  except for Lei 35/1998 art. 22, whose deadline expired on 1998-10-16.
* Lei 35/1998 still names the IPAMB throughout; only art. 14 n.º 8 (2024 text) names the APA, for the
  register of consignment beneficiaries.

## Left out
Report and licence contents (DL 54/2016 arts. 6 n.º 1, 9 n.º 3), the referral of art. 10 n.º 10 to
DL 28/84, the despacho values, the TRU table, the portaria criteria of DL 68/2024 art. 15 n.º 2, the
semiannual publication of Lei 35/1998 art. 14 n.º 4.
-/

namespace Law.Acts.Varios.P1828
open Law Law.Prazos

/-! ## DL 175/2012 art. 16 — IHRU participation titles -/

inductive Holder
  | state | otherPublic | publicFinancial
  | authorised   -- entity authorised by despacho (finanças + tutela)
  | other
  deriving DecidableEq, Repr

def Holder.isPublic : Holder → Bool
  | .state | .otherPublic | .publicFinancial => true
  | _ => false

/-- Source: DL 175/2012 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Titles are nominative and only the
State, other public entities (incl. public financial institutions) or entities authorised by despacho
may subscribe them. -/
def maySubscribe (h : Holder) : Bool := h.isPublic || h == .authorised

/-- Source: DL 175/2012 [corpo] art. 16 n.º 2 (vigor 1900-01-01). A transfer is admissible only
between the entities of n.º 1, and produces effects against IHRU and third parties only from the date
of the averbamento. -/
def transferAdmissible (src dst : Holder) : Bool := maySubscribe src && maySubscribe dst

def transferEffective (averbamento : Option Date) (d : Date) : Bool :=
  match averbamento with
  | some a => decide (a ≤ d)
  | none => false

/-- Source: DL 175/2012 [corpo] art. 16 n.º 3 (vigor 1900-01-01). At every moment the majority of the
titles must be held by public entities. -/
def publicMajority (publicHeld total : Nat) : Bool := decide (total < 2 * publicHeld)

/-- Source: DL 175/2012 [corpo] art. 16 n.ºs 5, 6 (vigor 1900-01-01). The yearly net result in excess
of the remuneration of the titles goes to the reserve fund (n.º 5); other uses of the fund need a
despacho on proposal of the participants' meeting (n.º 6). -/
def reserveTransfer (net remuneration : Cents) : Cents := max 0 (net - remuneration)

def otherReserveUseAllowed (despacho proposalOfMeeting : Bool) : Bool := despacho && proposalOfMeeting

/-- N.º 2 alone does not preserve n.º 3: an admissible transfer from a public holder to an authorised
entity can break the public majority (6 of 11 public → 5 of 11). -/
theorem transfer_can_break_majority :
    transferAdmissible .state .authorised = true ∧ publicMajority 6 11 = true ∧
      publicMajority 5 11 = false := by decide

theorem reserve_split (net rem : Cents) (h : rem ≤ net) : rem + reserveTransfer net rem = net := by
  unfold reserveTransfer Cents at *; omega

/-! ## DL 54/2016 art. 5 — exceptional permits -/

/-- The prohibited acts of art. 3 a)–f) (kill, capture, disturb, damage breeding sites, detain /
transport / expose, commercialise). -/
inductive Act3 | a | b | c | d | e | f
  deriving DecidableEq, Repr

structure PermitCase where
  act : Act3
  captiveOriginLive : Bool        -- n.º 1 a)
  approvedConservationProject : Bool
  priorityPublicInterest : Bool   -- n.º 1 b)
  legallyAcquired : Bool          -- n.º 1 c)
  exposureOfDead : Bool           -- excepted from n.º 1 c)
  publicSafetyHealth : Bool       -- n.º 2
  deriving Repr

/-- Source: DL 54/2016 [decreto] art. 5 n.ºs 1 a)–c), 2 (vigor 2025-04-15). The listed situations
in which an act prohibited by art. 3 may be permitted. -/
def listedSituation (p : PermitCase) : Bool :=
  (p.act ∈ [Act3.b, .c, .e, .f] && p.captiveOriginLive && p.approvedConservationProject) ||
  (p.act ∈ [Act3.c, .d] && p.priorityPublicInterest) ||
  (p.act ∈ [Act3.e, .f] && p.legallyAcquired && !p.exposureOfDead) ||
  (p.act == .a && p.publicSafetyHealth)

/-- Source: DL 54/2016 [decreto] art. 5 n.ºs 1, 2 (vigor 2025-04-15). Permit: founded case, no
satisfactory alternative, no harm to the favourable conservation status, and a listed situation or
another case of the same kind ("designadamente"). -/
def permitAllowed (p : PermitCase) (founded noAlternative noConservationHarm otherFoundedCase : Bool) :
    Bool :=
  founded && noAlternative && noConservationHarm && (listedSituation p || otherFoundedCase)

/-- Source: DL 54/2016 [decreto] art. 5 n.º 4 (vigor 2025-04-15). Non-selective capture means
(art. 4 b)) may be authorised only if the capture was authorised under n.º 1 a). -/
def captureMeansAllowed (captureAuthorisedUnderN1a : Bool) : Bool := captureAuthorisedUnderN1a

inductive Licensor | ICNF | DGSorDGAV
  deriving DecidableEq, Repr

/-- Source: DL 54/2016 [decreto] art. 5 n.º 6 (vigor 2025-04-15). ICNF licenses, except the n.º 2
acts (killing for public safety / health / animal health), licensed by DGS or DGAV after a
non-binding ICNF opinion due within 20 dias úteis of the request (`s` = day of the request). -/
def licensor (underN2 : Bool) : Licensor := if underN2 then .DGSorDGAV else .ICNF

def icnfOpinionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 20

/-- Killing (art. 3 a)) is never in the n.º 1 list: only n.º 2 can permit it. -/
theorem kill_only_n2 (p : PermitCase) (h : p.act = .a) :
    listedSituation p = p.publicSafetyHealth := by
  cases p; subst h; simp [listedSituation]

/-- Capture of a wild (non-captive-origin) specimen is in no listed situation. -/
theorem wild_capture_unlisted (p : PermitCase) (h : p.act = .b) (hw : p.captiveOriginLive = false) :
    listedSituation p = false := by
  cases p; subst h; subst hw; simp [listedSituation]

/-! ## DL 54/2016 art. 6 — licences -/

/-- Source: DL 54/2016 [decreto] art. 6 n.º 1 g) (vigor 1900-01-01). The validity, if any, cannot
exceed one year from issue. -/
def validityOk (issue : Date) (expiry : Option Date) : Bool :=
  match expiry with
  | some e => decide (e ≤ addMonths issue 12)
  | none => true

/-- Source: DL 54/2016 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The request is decided within at
most 30 dias úteis (`s` = day of the complete request). -/
def licenceDecisionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 30

/-- Source: DL 54/2016 [decreto] art. 6 n.ºs 3, 5, 6 (vigor 1900-01-01). The holder sends a report
within 30 days of the end of validity (n.º 3); further licences to the same applicant depend on the
reports being submitted and positively evaluated (n.º 5); none of this applies to DGS / DGAV acts
(n.º 6). -/
def reportDeadline (validityEnd : Date) : Date := validityEnd.addDays 30

def mayIssueFurther (lic : Licensor) (reportsSubmitted reportsPositive : Bool) : Bool :=
  lic == .DGSorDGAV || (reportsSubmitted && reportsPositive)

/-! ## DL 54/2016 art. 7 — action plan -/

/-- Source: DL 54/2016 [decreto] art. 7 n.º 1 (vigor 1900-01-01). ICNF prepares the action-plan
proposal within at most one year of the entry into force (parameter). -/
def actionPlanDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 12

/-! ## DL 54/2016 art. 9 — inspection -/

/-- Source: DL 54/2016 [decreto] art. 9 n.ºs 1, 2, 4 (vigor 2026-08-05). ICNF inspects within three
days of receiving the participation (`s`); the producer must cooperate; ICNF then decides whether the
damage is compensable. -/
def inspectionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 3

/-! ## DL 54/2016 art. 10 — compensation -/

inductive Species | bovine | equine | asinine | ovine | caprine
  deriving DecidableEq, Repr

/-- CN per required dog: 50 for cattle / equines / asinines, 10 for sheep / goats. -/
def cnPerDog : Species → Nat
  | .bovine | .equine | .asinine => 50
  | .ovine | .caprine => 10

/-- Source: DL 54/2016 [decreto] art. 10 n.º 5 a) i), ii) (vigor 2026-08-05). Number of guard dogs
required, CN in hundredths, rounding up, at most 5. -/
def dogsRequired (s : Species) (cn100 : Nat) : Nat :=
  min 5 ((cn100 + cnPerDog s * 100 - 1) / (cnPerDog s * 100))

/-- The rounding-down reading of the same proportion (for comparison). -/
def dogsRequiredFloor (s : Species) (cn100 : Nat) : Nat := min 5 (cn100 / (cnPerDog s * 100))

/-- Source: DL 54/2016 [decreto] art. 10 n.º 5 a), b) (vigor 2026-08-05). Requirement a): shepherd
and enough guard dogs owned by the producer with registration duties met; b): confinement in adequate
structures. The animals are "secure" if they meet at least one. -/
def secure (s : Species) (cn100 dogs : Nat) (shepherd dogsOwnedRegistered confined : Bool) : Bool :=
  (shepherd && dogsOwnedRegistered && decide (dogsRequired s cn100 ≤ dogs)) || confined

inductive Outcome
  | dead                                      -- killed (or carcass found)
  | slaughter                                 -- n.º 8 a)
  | treated (expenses : Cents) (diedWithin30 : Bool)  -- n.º 8 b), c)
  deriving Repr

inductive Disappearance | none | appearedWithin7 | notAppearedWithin7
  deriving DecidableEq, Repr

structure Claim where
  base : Cents          -- n.º 2 despacho value for the animal's class (≥ 0)
  underOneMonth : Bool  -- n.º 14
  guardDog : Bool       -- n.º 7
  secure : Bool         -- n.º 5
  outcome : Outcome
  disp : Disappearance
  deriving Repr

/-- Source: DL 54/2016 [decreto] art. 10 n.ºs 2, 14 (vigor 2026-08-05). The n.º 2 value, in 10⁻⁵ cent;
under one month, 50 % of the value of the class starting at one month. -/
def n2Value (c : Claim) : Int := c.base * (if c.underOneMonth then 50000 else 100000)

/-- Source: DL 54/2016 [decreto] art. 10 n.ºs 2, 8 a)–c), 12, 14 (vigor 2026-08-05). Gross amount:
death or slaughter = n.º 2 value; treatment = expenses up to the n.º 2 value, plus the n.º 2 value if
the animal dies within 30 days. -/
def gross (c : Claim) : Int :=
  match c.outcome with
  | .dead | .slaughter => n2Value c
  | .treated e died => min (e * 100000) (n2Value c) + (if died then n2Value c else 0)

/-- Source: DL 54/2016 [decreto] art. 10 n.ºs 3, 5, 7, 12, 13 (vigor 2026-08-05). Compensation in
10⁻⁵ cent, proportional reading of n.º 5: nothing unless the report allows concluding the wolf may
have caused the damage (n.º 3); halved if no security requirement is met (n.º 5, not for guard dogs,
n.º 7); halved again if the missing animal did not appear within seven consecutive days (n.º 13). -/
def compensation (c : Claim) (wolfPossible : Bool) : Int :=
  if !wolfPossible then 0 else
  let a := gross c
  let a := if c.secure || c.guardDog then a else a / 2
  if c.disp == .notAppearedWithin7 then a / 2 else a

/-- Literal reading of n.º 5: subtract 50 % of the n.º 2 value, floored at 0. -/
def compensationLiteral (c : Claim) (wolfPossible : Bool) : Int :=
  if !wolfPossible then 0 else
  let a := gross c
  let a := if c.secure || c.guardDog then a else max 0 (a - n2Value c / 2)
  if c.disp == .notAppearedWithin7 then a / 2 else a

/-- Source: DL 54/2016 [decreto] art. 10 n.º 11 (vigor 2026-08-05). The reappearance of a missing
animal or its carcass must be reported within seven consecutive days of the participation. -/
def reappearanceDeadline (participation : Date) : Date := participation.addDays 7

theorem dogs_le_cap (s : Species) (cn : Nat) : dogsRequired s cn ≤ 5 := by
  unfold dogsRequired; omega

/-- For sheep, the five-dog cap binds from just above 40 CN; the rounding-down reading needs no dog
for fewer than 10 CN. -/
theorem ovine_cap_reached : dogsRequired .ovine 4001 = 5 ∧ dogsRequired .ovine 4000 = 4 := by decide

theorem floor_reading_no_dog : dogsRequiredFloor .ovine 999 = 0 ∧ dogsRequired .ovine 999 = 1 := by
  decide

/-- Without a security requirement (and not a guard dog), a non-missing animal gets half the gross
amount (proportional reading). -/
theorem insecure_halves (c : Claim) (h1 : c.secure = false) (h2 : c.guardDog = false)
    (hd : c.disp ≠ .notAppearedWithin7) : compensation c true = gross c / 2 := by
  unfold compensation
  cases h : c.disp <;> simp_all

/-- A missing animal of an unprotected herd that never reappears gets a quarter of the value. -/
theorem missing_insecure_quarter (b : Int) :
    compensation ⟨b, false, false, false, .dead, .notAppearedWithin7⟩ true = b * 25000 := by
  simp [compensation, gross, n2Value]; omega

theorem n2Value_nonneg (c : Claim) (hb : (0 : Int) ≤ c.base) : 0 ≤ n2Value c ∧ n2Value c % 2 = 0 := by
  unfold n2Value; split <;> omega

/-- The compensation never exceeds twice the n.º 2 value (treatment plus death, n.º 8 c)). -/
theorem compensation_le (c : Claim) (w : Bool) (hb : (0 : Int) ≤ c.base)
    (he : ∀ (e : Int) d, c.outcome = .treated e d → 0 ≤ e) :
    compensation c w ≤ 2 * n2Value c := by
  have hn := (n2Value_nonneg c hb).1
  have hg : 0 ≤ gross c ∧ gross c ≤ 2 * n2Value c := by
    unfold gross
    cases ho : c.outcome with
    | dead => simp; omega
    | slaughter => simp; omega
    | treated e d =>
      have : (0 : Int) ≤ e := he e d ho
      simp only
      split <;> omega
  unfold compensation
  cases w <;> simp <;> (repeat' split) <;> omega

/-- The two readings of n.º 5 differ for treatment expenses: for expenses up to half the value, the
literal reading pays nothing, the proportional one half the expenses. -/
theorem n5_readings_differ_treatment (b e : Int) (he : 0 < e) (h : 2 * e ≤ b) :
    compensationLiteral ⟨b, false, false, false, .treated e false, .none⟩ true = 0 ∧
      compensation ⟨b, false, false, false, .treated e false, .none⟩ true = e * 50000 := by
  simp [compensationLiteral, compensation, gross, n2Value]
  omega

/-- For a dead (or slaughtered) animal the two readings agree. -/
theorem n5_readings_agree_death (c : Claim) (w : Bool) (ho : c.outcome = .dead ∨ c.outcome = .slaughter)
    (hb : (0 : Int) ≤ c.base) : compensation c w = compensationLiteral c w := by
  have ⟨hn, hev⟩ := n2Value_nonneg c hb
  have hg : gross c = n2Value c := by
    unfold gross; rcases ho with ho | ho <;> simp [ho]
  unfold compensation compensationLiteral
  rw [hg]
  cases w <;> simp <;> (repeat' split) <;> omega

/-! ## DL 54/2016 art. 11 — exclusion and suspension -/

inductive Conviction | crime | veryGrave | grave
  deriving DecidableEq, Repr

def lookbackMonths : Conviction → Nat
  | .crime | .veryGrave => 60
  | .grave => 36

/-- Source: DL 54/2016 [decreto] art. 11 n.º 2 a), b) (vigor 2026-08-05). A conviction for a crime
or very serious offence of the decree final in the five years, or for a serious offence final in the
three years, before the request excludes compensation. -/
def convictionBars (k : Conviction) (final request : Date) : Bool :=
  decide (final ≤ request) && decide (request ≤ addMonths final (lookbackMonths k))

/-- Source: DL 54/2016 [decreto] art. 11 n.ºs 1 b)–d), 2 (vigor 2026-08-05). No compensation when the
remains were removed before the inspection without ICNF authorisation, registration duties are not met,
the claimant did not cooperate in the inspection, or a barring conviction exists. -/
def excluded (removedBeforeInspection icnfAuthorised registrationOk cooperated : Bool)
    (convictions : List (Conviction × Date)) (request : Date) : Bool :=
  (removedBeforeInspection && !icnfAuthorised) || !registrationOk || !cooperated ||
    convictions.any (fun p => convictionBars p.1 p.2 request)

/-- Source: DL 54/2016 [decreto] art. 11 n.º 3 (vigor 2026-08-05). The procedure is suspended while
the claimant is a defendant in criminal or offence proceedings for those offences, until final
decision. -/
def suspended (defendantPending : Bool) : Bool := defendantPending

theorem key_addMonths_36_60 (t : Date) (hd : t.d ≤ 31) :
    (addMonths t 36).key + 1 ≤ (addMonths t 60).key := by
  unfold addMonths Date.key
  simp only
  have e1 : (t.m - 1 + 60) / 12 = (t.m - 1 + 36) / 12 + 2 := by omega
  have e2 : (t.m - 1 + 60) % 12 = (t.m - 1 + 36) % 12 := by omega
  rw [e1, e2]
  have := Nat.min_le_left t.d (Date.daysInMonth (t.y + (t.m - 1 + 36) / 12) ((t.m - 1 + 36) % 12 + 1))
  omega

/-- The three-year window is inside the five-year window. -/
theorem grave_window_inside (final request : Date) (hd : final.d ≤ 31)
    (h : convictionBars .grave final request = true) : convictionBars .veryGrave final request = true := by
  simp only [convictionBars, lookbackMonths, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨h.1, ?_⟩
  have h2 : request.key ≤ (addMonths final 36).key := h.2
  have := key_addMonths_36_60 final hd
  show request.key ≤ (addMonths final 60).key
  omega

/-! ## DL 54/2016 art. 11-A — payment -/

/-- Source: DL 54/2016 [decreto] art. 11-A n.ºs 1, 2 (vigor 2025-04-15). After ICNF recognises the
right (day `r`), IFAP pays within 30 days, subject to budget availability: payment on day `p` is late
only if budget was available and `p` is after the deadline. -/
def paymentDeadline (C : Cal) (r : Nat) : Nat := cpaEnd C false r 30

def paymentLate (C : Cal) (budgetAvailable : Bool) (r p : Nat) : Bool :=
  budgetAvailable && decide (paymentDeadline C r < p)

/-! ## DL 90/2023 art. 13 -/

/-- Source: DL 90/2023 [decreto] art. 13 (vigor 1900-01-01). The entities of CRP art. 8-B n.º 3 d),
e) register the baldios and public-domain property existing at the entry into force within one year
of it. -/
def baldiosRegistrationDeadline (entryIntoForce : Date) (existedAtEntry : Bool) : Option Date :=
  if existedAtEntry then some (addMonths entryIntoForce 12) else none

/-! ## DL 68/2024 — CEJURE -/

/-- Source: DL 68/2024 [decreto] art. 8 n.ºs 3, 9 (vigor 2026-07-29). Coordinators, consultants and
associates serve in comissão de serviço of two years, renewable for equal periods; end of the term
after `renewals` renewals. A designee qualified as a lawyer must keep the qualification throughout. -/
def commissionEnd (start : Date) (renewals : Nat) : Date := addMonths start (24 * (renewals + 1))

def lawyerDesignationKept (designatedAsLawyer registrationInForceThroughout : Bool) : Bool :=
  !designatedAsLawyer || registrationInForceThroughout

/-- Source: DL 68/2024 [decreto] art. 14 n.ºs 1, 2 (vigor 1900-01-01). Paid internships last 12
months; the stipend is level 16 of the single pay table (table as parameter). -/
def internshipEnd (start : Date) : Date := addMonths start 12

def internStipend (tru : Nat → Cents) : Cents := tru 16

/-- Source: DL 68/2024 [decreto] art. 15 n.ºs 2, 3 b) (vigor 1900-01-01). The CEJURE reply is due
within five days of receiving the request (`s`). -/
def cejureReplyDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 5

/-- Source: DL 68/2024 [decreto] art. 15 n.ºs 2, 3, 4 (vigor 1900-01-01). A service may contract
external legal services only if it lacks adequate resources and CEJURE either replied within the
period that it lacks them or did not reply in time. `reply = some (day, cejureHasResources)`. -/
def mayContractExternally (C : Cal) (s : Nat) (serviceHasResources : Bool)
    (reply : Option (Nat × Bool)) : Bool :=
  !serviceHasResources &&
    match reply with
    | some (d, has) => if d ≤ cejureReplyDeadline C s then !has else true
    | none => true

/-- Source: DL 68/2024 [decreto] art. 15 n.ºs 3 b) i), 4 (vigor 1900-01-01). A contract concluded
when not allowed is null; when CEJURE reported no resources the team must include a CEJURE worker. -/
def contractNull (allowed : Bool) : Bool := !allowed

def teamNeedsCejureWorker (C : Cal) (s : Nat) (reply : Option (Nat × Bool)) : Bool :=
  match reply with
  | some (d, has) => decide (d ≤ cejureReplyDeadline C s) && !has
  | none => false

/-- A late reply does not block: even if CEJURE has the resources, silence within the five days lets
the service contract (if it has none itself). -/
theorem silence_permits (C : Cal) (s d : Nat) (h : cejureReplyDeadline C s < d) :
    mayContractExternally C s false (some (d, true)) = true := by
  simp [mayContractExternally]; omega

/-- Source: DL 68/2024 [decreto] art. 24 (vigor 1900-01-01). The portarias it lists are due within
60 days of the entry into force (parameter). -/
def portariasDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-! ## DRR 13/2022/A — Azores Government procedure -/

/-- Source: DRR 13/2022/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). Within eight days of the
publication of a directive in the OJEU, the member for European affairs informs the departments and
CCEJ-GR of the transposition period. -/
def directiveNoticeDeadline (ojPublication : Date) : Date := ojPublication.addDays 8

structure Council where
  vicePresidents : Nat
  secretaries : Nat
  subsecretaries : Nat   -- no vote (n.º 4)
  deriving Repr

/-- Source: DRR 13/2022/A [decreto] art. 24 n.ºs 1, 3, 4 (vigor 1900-01-01). Voting members: the
President, Vice-Presidents and Regional Secretaries (not the Subsecretaries); quorum: a majority of
them present. -/
def voters (c : Council) : Nat := 1 + c.vicePresidents + c.secretaries

def quorum (c : Council) (votersPresent : Nat) : Bool := decide (voters c < 2 * votersPresent)

/-- Source: DRR 13/2022/A [decreto] art. 24 n.ºs 2, 3 (vigor 1900-01-01). Decisions by consensus
unless the President submits them to a vote; in a vote, majority with the President's casting vote. -/
def carried (putToVote consensus : Bool) (favor against : Nat) (presidentFavor : Bool) : Bool :=
  if putToVote then decide (against < favor) || (favor == against && presidentFavor) else consensus

/-- With every voting member voting and an odd number of them, there is never a tie, so the casting
vote never matters. -/
theorem casting_idle (c : Council) (v p : Bool) (f a : Nat) (hall : f + a = voters c)
    (hodd : voters c % 2 = 1) : carried true v f a p = decide (a < f) := by
  have : f ≠ a := by omega
  simp [carried, this]

/-- Source: DRR 13/2022/A [decreto] art. 30 n.º 1 (vigor 1900-01-01). Signature by the President
(or delegate) within five days of approval in Council. -/
def signatureDeadline (approval : Date) : Date := approval.addDays 5

inductive RegionalAct
  | dlrProposal | antepropostaLei | referendumProposal   -- n.º 2 a)
  | drr                                                  -- n.º 2 b)
  | councilResolution                                    -- n.º 2 c)
  | programme | omp | annualPlan | budget | assemblyResolutionProposal | accounts
  | confidenceMotion                                     -- n.º 3
  deriving DecidableEq, Repr

inductive Destination | assembly | representativeOfRepublic | officialJournal
  deriving DecidableEq, Repr

/-- Source: DRR 13/2022/A [decreto] art. 30 n.ºs 2, 3 (vigor 1900-01-01). Where each act goes after
signature: DRRs to the Representative of the Republic, Council resolutions to publication in the
Jornal Oficial, everything else to the Legislative Assembly. -/
def destination : RegionalAct → Destination
  | .drr => .representativeOfRepublic
  | .councilResolution => .officialJournal
  | _ => .assembly

/-! ## Lei 35/1998 — ONGA -/

inductive Reach | national | supramunicipal | municipal
  deriving DecidableEq, Repr

inductive Scope | national | regional | local
  deriving DecidableEq, Repr

/-- Source: Lei 35/1998 [corpo] art. 7 n.ºs 3, 6 (vigor 1900-01-01). Scope from regular and permanent
activity and members: national ≥ 2 000 (national interest or whole territory), regional ≥ 400
(supramunicipal), local ≥ 100 (municipal or inframunicipal); assigned by IPAMB at registration.
`nationalIsSupramunicipal` reads national activity as also supramunicipal. -/
def scopeOf (nationalIsSupramunicipal : Bool) (regular : Bool) (r : Reach) (members : Nat) :
    Option Scope :=
  if !regular then none else
  match r with
  | .national =>
    if 2000 ≤ members then some .national
    else if nationalIsSupramunicipal && 400 ≤ members then some .regional else none
  | .supramunicipal => if 400 ≤ members then some .regional else none
  | .municipal => if 100 ≤ members then some .local else none

/-- Source: Lei 35/1998 [corpo] art. 7 n.ºs 4, 5 (vigor 1900-01-01). For a grouping, only member
associations meeting art. 2 n.º 1 count; its representation excludes that of the grouped
associations. -/
def groupMembers (qualifying : List Bool) : Nat := qualifying.countP id

def memberMayRepresent (groupingRepresents : Bool) : Bool := !groupingRepresents

/-- Source: Lei 35/1998 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Absences for meetings of the
representation bodies are justified, without loss of pay, up to 10 working days a year in total. -/
def justifiedAbsenceDays (daysThisYear : Nat) : Nat := min daysThisYear 10

/-- Source: Lei 35/1998 [corpo] art. 14 n.º 3 b) (vigor 2024-11-15). Irregular use of financial support
bars applying for IPAMB support for three years (from the decision, a parameter); also suspension,
repayment (a) and civil / criminal liability (c). -/
def supportBarred (decision now : Date) : Bool := decide (decision ≤ now) && decide (now < addMonths decision 36)

/-- Source: Lei 35/1998 [corpo] art. 14 n.ºs 5, 7, 14 (vigor 2024-11-15). The taxpayer may assign 1 %
of the IRS assessed on the annual return (exact, in 10⁻⁵ cent) to an eligible public-utility entity
that requested the benefit (n.º 5), or else to a public-utility environmental legal person (n.º 7);
not cumulative with the Lei 16/2001 consignment. -/
def consignment (irsAssessed : Cents) (eligible otherConsignmentChosen : Bool) : Int :=
  if eligible && !otherConsignmentChosen then scaled irsAssessed 1000 else 0

/-- Source: Lei 35/1998 [corpo] art. 14 n.º 13 (vigor 2024-11-15). For returns filed on time, the
amounts are transferred by 31 March of the year after the filing. -/
def consignmentTransferDeadline (filingYear : Nat) : Date := ⟨filingYear + 1, 3, 31⟩

theorem consignment_exact (x : Cents) : consignment x true false * 100 = x * 100000 := by
  simp [consignment, scaled]; omega

/-- Source: Lei 35/1998 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Only associations with at least
100 members are admitted to the register. -/
def registrable (members : Nat) : Bool := decide (100 ≤ members)

/-- Every ONGA with a scope under art. 7 meets the registration threshold of art. 17. -/
theorem scope_implies_registrable (f g : Bool) (r : Reach) (m : Nat) (s : Scope)
    (h : scopeOf f g r m = some s) : registrable m = true := by
  unfold scopeOf at h; unfold registrable
  cases g <;> simp at h
  cases r <;> simp at h <;> (try split at h) <;> (try split at h) <;> simp_all <;> omega

/-- Literally, a national-activity ONGA with 400–1 999 members has no scope. -/
theorem national_small_unclassified :
    scopeOf false true .national 1999 = none ∧ scopeOf true true .national 1999 = some .regional := by
  decide

/-- Source: Lei 35/1998 [corpo] art. 18 n.ºs 1, 2 (vigor 1900-01-01). Changes to the registration
elements are sent within 30 days of the change; yearly, the reports and the number of members at
31 December. -/
def registerUpdateDeadline (change : Date) : Date := change.addDays 30

def membersCountDate (year : Nat) : Date := ⟨year, 12, 31⟩

inductive TransitionIssue | none | scopeChanged | requirementsUnmet
  deriving DecidableEq, Repr

inductive RegisterState | asBefore | asCommunicated | modifiedPerNotice | excluded
  deriving DecidableEq, Repr

/-- Source: Lei 35/1998 [corpo] art. 21 n.ºs 1–4 (vigor 1900-01-01). IPAMB notifies within 30 days
of entry into force; where scope changes or requirements are unmet, the association has 180 days to
communicate changes; failing that, the register is modified as notified or the association excluded. -/
def transitionNoticeDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

def transitionResponseDeadline (notified : Date) : Date := notified.addDays 180

def transitionOutcome (i : TransitionIssue) (communicatedInTime : Bool) : RegisterState :=
  match i with
  | .none => .asBefore
  | _ => if communicatedInTime then .asCommunicated
         else if i == .scopeChanged then .modifiedPerNotice else .excluded

/-- Source: Lei 35/1998 [corpo] art. 22 (vigor 1900-01-01). Regulation due within 90 days of the
publication (1998-07-18, DB header). -/
def regulationDeadline : Date := (⟨1998, 7, 18⟩ : Date).addDays 90

theorem regulation_deadline_spent : regulationDeadline = ⟨1998, 10, 16⟩ ∧ regulationDeadline < snapshot := by
  decide

end Law.Acts.Varios.P1828
