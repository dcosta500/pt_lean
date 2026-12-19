import Law.Common

/-!
# Miscellaneous acts, batch 1895

Articles from Portaria 352/2024 (IFICI / tax-incentive registration, transitional regime), RAR 52/2019 (GEDAR
evaluation calendar), DLR 11/2010/M (fire safety in buildings, Madeira), DLR 25/2018/M (digital public services,
Madeira), DLR 2/2021/M (Prémio +Valor Madeira), DL 37/1975 (artificial insemination of livestock), DL 160/1980
(non-contributory social protection scheme), DL 496/1980 (Christmas and holiday subsidies in the civil service)
and DL 169/1986 (livestock dealers' registration).

## Articles formalized
* Portaria 352/2024 art. 12: the three 2025 deadlines for 2024 income (n.º 1) and the termination of pending
  RNH / IFICI registration procedures on approval of an art. 2 registration (n.º 2).
* RAR 52/2019 art. 6: the 2018 evaluation calendar and the 2020-01-30 dematerialisation deadline.
* DLR 11/2010/M art. 8: where and when the self-protection file is delivered (30 days before opening; one year
  after entry into force for existing buildings); art. 10: split of coima proceeds by risk category.
* DLR 25/2018/M art. 8 n.º 2: 60-day deadline to appoint a content manager.
* DLR 2/2021/M art. 7: jury of three, majority with the president's casting vote, odd size kept on change;
  art. 8: grounds for exclusion and the 60-day pickup period.
* DL 37/1975 art. 13: coima frames (escudos) and accessory seizure; art. 16: split of coima proceeds.
* DL 160/1980 arts. 1, 4, 5: personal scope and the general / special means tests; art. 15: 30-day deadline.
* DL 496/1980 arts. 2, 4, 5, 14, 16, 18, 19: Christmas subsidy amount, pro-rata in twelfths, the "more than
  15 days counts as a month" rule, holiday subsidy on cessation (2.5 days per month), 15 days' leave per 6 months.
* DL 169/1986 arts. 1, 2, 5, 6: 5-year registration validity, 90-day renewal rule, revocation, and the
  administrative deadlines of the licensing procedure.

## Modelling choices and readings
* Day counts are calendar days (`Date.addDays` / `Date.toDays`); counting rules of the CPA are left out.
* RAR 52/2019 art. 6 gives days and months without a year; the resolution was published on 2019-04-05 and
  concerns the 2018 evaluation, so the dates are read as 2019.
* DLR 11/2010/M and DLR 25/2018/M enter into force the day after publication (art. 16 and art. 33, read):
  2010-06-26 and 2018-12-29. DLR 25/2018/M art. 8 n.º 2 says "no prazo de 60 dias" without a trigger; read
  as from entry into force. "Um ano" in DLR 11/2010/M art. 8 n.º 1 b) is the same calendar day a year later.
* DL 160/1980 has no entry-into-force article in the DB: the date is a parameter for art. 15. IAS and the
  minimum wage (RMMG) are parameters. Art. 4 n.º 1 caps the household's total income (not per capita) at
  1.5 × IAS; art. 5 uses per-capita income. Judgment facts (risk situation, despacho for foreigners) are inputs.
* DL 37/1975 amounts are in escudos, as in the text; no euro conversion. For natural persons the article gives
  one ceiling for dolo and negligence (the DL 433/82 general regime, not read here, is not applied).
* DL 496/1980: "duodécimos" are computed with floor division in cents (the text gives no rounding). Art. 18 n.º 2
  applies to every month count of the act ("Para os mesmos efeitos"). The hourly rate (art. 2 n.º 4) and the
  daily remuneration (art. 16, art. 11 n.º 1 read for art. 14 n.º 2) are inputs: the act does not define them.
* DL 169/1986: "até 90 dias antes do termo" is read as request day + 90 ≤ expiry day. Validity "cinco anos"
  is the same calendar day five years later.

## Notes (not findings)
* DLR 11/2010/M art. 10: the shares sum to 100 % per risk category (`dlr11_shares_sum_100`).
* DLR 2/2021/M art. 7: with three members all voting, a tie cannot occur, so the casting vote matters only
  with abstentions or absences (`jury_no_tie_when_all_vote`).
* DL 169/1986: the nominal maximum of the administrative deadlines of arts. 5-6 is 69 days, within the 90-day
  renewal margin (`renewal_margin_covers_procedure`), not counting the time the applicant takes to cure defects.
* DL 160/1980 art. 4: for a one-person household the household cap is implied by the individual cap
  (`single_household_cap_redundant`).

## Findings
None.

## Left out
DLR 25/2018/M art. 8 n.os 1, 3 and DLR 2/2021/M art. 7 n.os 2-5, 7, 9, 10 and art. 8 n.os 3, 4 (competences and
procedure); DL 169/1986 art. 5 n.º 3 and art. 6 n.º 3 (content of the auto and document model).
-/

namespace Law.Acts.Varios.P1895

open Law

/-- Day-count difference helper: `a` is at least `k` days before `b`. -/
def atLeastDaysBefore (a b : Date) (k : Nat) : Bool := a.toDays + k ≤ b.toDays

/-! ## Portaria 352/2024 art. 12 -/

/-- Source: Portaria 352/2024 [decreto] art. 12 n.º 1 a) (vigor 1900-01-01). Deadline for registration (art. 2) and change notices (art. 5) for those becoming resident in 2024. -/
def p352_registrationDeadline2024 : Date := ⟨2025, 3, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 12 n.º 1 b) (vigor 1900-01-01). Deadline for the art. 6 n.º 1 communication by the art. 2 n.º 2 entities. -/
def p352_entityCommDeadline2024 : Date := ⟨2025, 4, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 12 n.º 1 c) (vigor 1900-01-01). Deadline for AT to make the registration status available. -/
def p352_atInfoDeadline2024 : Date := ⟨2025, 4, 30⟩

/-- Source: Portaria 352/2024 [decreto] art. 12 n.º 1 a) (vigor 1900-01-01). A 2024 registration / change filed on `d` by someone who became resident in `residenceYear` is timely under the transitional rule (none if the rule does not apply). -/
def p352_transitionalTimely (residenceYear : Nat) (d : Date) : Option Bool :=
  if residenceYear = 2024 then some (decide (d ≤ p352_registrationDeadline2024)) else none

/-- Pending registration procedures that n.º 2 may terminate. -/
inductive PendingProc
  | rnh_lei82_236_n3to5   -- RNH under art. 236 n.os 3-5 Lei 82/2023
  | rnh_other             -- RNH on another basis
  | ifici_ebf58A_n9       -- IFICI under art. 58-A n.º 9 EBF
  | ifici_other
  deriving DecidableEq, Repr

/-- Source: Portaria 352/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Approval of the art. 2 registration ends the pending procedure (only those filed on the stated bases). -/
def p352_procTerminated (art2Approved : Bool) : PendingProc → Bool
  | .rnh_lei82_236_n3to5 => art2Approved
  | .ifici_ebf58A_n9 => art2Approved
  | _ => false

theorem p352_deadlines_ordered :
    p352_registrationDeadline2024 < p352_entityCommDeadline2024 ∧
    p352_entityCommDeadline2024 < p352_atInfoDeadline2024 := by decide

/-! ## RAR 52/2019 art. 6 -/

/-- Source: RAR 52/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Calendar of the 2018 evaluation (read as 2019): CCA meeting, reports, second CCA meeting, homologation. -/
def rar52_calendar : List (String × Date) :=
  [("CCA art. 8 n.º 1", ⟨2019, 4, 15⟩), ("relatórios ao SG", ⟨2019, 5, 31⟩),
   ("CCA art. 12 n.º 2 b)-d)", ⟨2019, 6, 17⟩), ("homologação", ⟨2019, 6, 28⟩)]

/-- Source: RAR 52/2019 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Dematerialisation deadline. -/
def rar52_dematDeadline : Date := ⟨2020, 1, 30⟩

/-- Source: RAR 52/2019 [decreto] art. 6 (vigor 1900-01-01). Step `i` done on `d` is on time. -/
def rar52_onTime (i : Nat) (d : Date) : Bool :=
  match rar52_calendar[i]? with
  | some (_, dl) => decide (d ≤ dl)
  | none => false

theorem rar52_calendar_ordered :
    (rar52_calendar.map Prod.snd).Pairwise (· < ·) := by decide

/-! ## DLR 11/2010/M arts. 8, 10 -/

/-- Source: DLR 11/2010/M [corpo] art. 16 (vigor 2021-02-20). Entry into force: day after publication (2010-06-25). -/
def dlr11_entry : Date := (⟨2010, 6, 25⟩ : Date).addDays 1

/-- Risk categories of the fire-safety regime. -/
inductive RiskCat | c1 | c2 | c3 | c4
  deriving DecidableEq, Repr

/-- Recipient of the self-protection file. -/
inductive Recipient | municipality | srpc
  deriving DecidableEq, Repr

/-- Source: DLR 11/2010/M [corpo] art. 8 n.º 1 (vigor 2021-02-20). The file goes to the municipality for the 1st risk category, to SRPC, IP-RAM otherwise. -/
def dlr11_recipient : RiskCat → Recipient
  | .c1 => .municipality
  | _ => .srpc

/-- Source: DLR 11/2010/M [corpo] art. 8 n.º 1 b) (vigor 2021-02-20). Deadline for buildings existing at entry into force: one year after it. -/
def dlr11_existingDeadline : Date := ⟨dlr11_entry.y + 1, dlr11_entry.m, dlr11_entry.d⟩

/-- Building situation for art. 8 n.º 1. -/
inductive BuildingCase
  | newWorks (opening : Date)   -- a) new construction, alteration, extension, change of use
  | existing                    -- b) existing at entry into force
  deriving Repr

/-- Source: DLR 11/2010/M [corpo] art. 8 n.º 1 a) b) (vigor 2021-02-20). Delivery on `d` is timely. -/
def dlr11_deliveryTimely (c : BuildingCase) (d : Date) : Bool :=
  match c with
  | .newWorks opening => atLeastDaysBefore d opening 30
  | .existing => decide (d ≤ dlr11_existingDeadline)

/-- Source: DLR 11/2010/M [corpo] art. 10 (vigor 2021-02-20). Shares (percent) of coima proceeds: (inspecting entity, SRPC, municipality, Region). -/
def dlr11_shares : RiskCat → Nat × Nat × Nat × Nat
  | .c1 => (10, 0, 90, 0)
  | _ => (10, 30, 0, 60)

theorem dlr11_shares_sum_100 :
    ∀ c : RiskCat, let s := dlr11_shares c; s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = 100 := by
  intro c; cases c <;> decide

theorem dlr11_existing_deadline : dlr11_existingDeadline = ⟨2011, 6, 26⟩ := by decide +kernel

/-! ## DLR 25/2018/M art. 8 -/

/-- Source: DLR 25/2018/M [corpo] art. 33 (vigor 1900-01-01). Entry into force: day after publication (2018-12-28). -/
def dlr25_entry : Date := (⟨2018, 12, 28⟩ : Date).addDays 1

/-- Source: DLR 25/2018/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Services with a website or social-network page must appoint a content manager within 60 days (read: of entry into force). -/
def dlr25_managerDeadline : Date := dlr25_entry.addDays 60

/-- Source: DLR 25/2018/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Whether the duty applies and was met by an appointment on `d` (none = no appointment yet). -/
def dlr25_compliant (hasWebPresence : Bool) (appointed : Option Date) : Bool :=
  !hasWebPresence || match appointed with
    | some d => decide (d ≤ dlr25_managerDeadline)
    | none => false

theorem dlr25_deadline : dlr25_managerDeadline = ⟨2019, 2, 27⟩ := by decide +kernel

/-! ## DLR 2/2021/M arts. 7, 8 -/

/-- Source: DLR 2/2021/M [decreto] art. 7 n.º 1 (vigor 2022-05-14). Effective jury members: ALRAM (president), UMa, APRAM. -/
def jurySize : Nat := 3

/-- Source: DLR 2/2021/M [decreto] art. 7 n.º 6 (vigor 2022-05-14). Majority decision; on a tie the president's vote decides. -/
def juryDecision (yes no : Nat) (presidentYes : Bool) : Bool :=
  if yes > no then true else if no > yes then false else presidentYes

/-- Source: DLR 2/2021/M [decreto] art. 7 n.º 8 (vigor 2022-05-14). A changed composition is admissible only if objectively grounded and odd-sized. -/
def juryChangeAdmissible (grounded : Bool) (newSize : Nat) : Bool :=
  grounded && newSize % 2 == 1

theorem jury_no_tie_when_all_vote (yes no : Nat) (h : yes + no = jurySize) : yes ≠ no := by
  unfold jurySize at h; omega

/-- Source: DLR 2/2021/M [decreto] art. 8 n.º 1 (vigor 1900-01-01). Excluded if late (art. 5 n.º 1 a)) or not meeting art. 5 n.º 2 a) b), n.º 3 or art. 6. -/
def candidacyExcluded (late meetsArt5n2 meetsArt5n3 meetsArt6 : Bool) : Bool :=
  late || !meetsArt5n2 || !meetsArt5n3 || !meetsArt6

/-- Source: DLR 2/2021/M [decreto] art. 8 n.º 2 (vigor 1900-01-01). Excluded work can be collected in person within 60 days (from the date set in the aviso). -/
def collectionDeadline (start : Date) : Date := start.addDays 60

/-! ## DL 37/1975 arts. 13, 16 -/

/-- Source: DL 37/1975 [corpo] art. 13 n.º 1 (vigor 1992-04-02). Minimum coima, escudos. -/
def dl37_coimaMin : Int := 500

/-- Source: DL 37/1975 [corpo] art. 13 n.os 1, 5 (vigor 1992-04-02). Maximum coima in escudos: 500000$00 (natural persons); legal persons 6000000$00 (dolo) or 3000000$00 (negligence). -/
def dl37_coimaMax (legalPerson dolo : Bool) : Int :=
  if legalPerson then (if dolo then 6000000 else 3000000) else 500000

/-- Source: DL 37/1975 [corpo] art. 13 n.os 1, 4, 5, 6 (vigor 1992-04-02). Coima `x` is within the frame (attempt and negligence are punishable). -/
def dl37_inFrame (legalPerson dolo : Bool) (x : Int) : Bool :=
  dl37_coimaMin ≤ x && x ≤ dl37_coimaMax legalPerson dolo

/-- Use of the male breeder in the infraction. -/
inductive BreedingUse | artificialInsemination | naturalMating
  deriving DecidableEq, Repr

/-- Source: DL 37/1975 [corpo] art. 13 n.os 2, 3, 4 (vigor 1992-04-02). Seizure of breeders, semen and material may be ordered in AI; in natural mating the breeder only on recidivism. -/
def dl37_seizureAllowed (use : BreedingUse) (recidivist : Bool) : Bool :=
  match use with
  | .artificialInsemination => true
  | .naturalMating => recidivist

theorem dl37_frames_nonempty : ∀ lp d, dl37_coimaMin ≤ dl37_coimaMax lp d := by decide

/-- Source: DL 37/1975 [corpo] art. 16 (vigor 1992-04-02). Shares (percent) of coima proceeds: (DG Pecuária, inspecting entity, State). -/
def dl37_shares : Nat × Nat × Nat := (20, 20, 60)

theorem dl37_shares_sum_100 : dl37_shares.1 + dl37_shares.2.1 + dl37_shares.2.2 = 100 := by decide

/-! ## DL 160/1980 arts. 1, 4, 5, 15 -/

/-- Applicant for the non-contributory scheme. -/
structure Applicant where
  national : Bool
  resident : Bool
  coveredByOtherScheme : Bool
  contributiveRegistrationInterrupted : Bool
  residenceMonths : Nat      -- complete months of residence
  residenceExtraDays : Nat   -- days beyond those months
  admittedByDespacho : Bool  -- n.º 3 despacho for foreigners/stateless
  deriving Repr

/-- Source: DL 160/1980 [corpo] art. 1 n.os 1, 3 (vigor 1900-01-01). Personal scope: resident nationals not covered (or with interrupted registration); foreigners/stateless resident more than six months, as set by despacho. -/
def dl160_inScope (a : Applicant) : Bool :=
  let notCovered := !a.coveredByOtherScheme || a.contributiveRegistrationInterrupted
  let moreThanSix := a.residenceMonths > 6 || (a.residenceMonths == 6 && a.residenceExtraDays > 0)
  a.resident && notCovered && (a.national || (moreThanSix && a.admittedByDespacho))

/-- Source: DL 160/1980 [corpo] art. 4 n.º 1 (vigor 2026-08-14). General means test: own gross monthly income ≤ 40 % IAS and household income ≤ 1.5 × IAS (cents). -/
def dl160_generalTest (ias ownIncome householdIncome : Cents) : Bool :=
  ownIncome * 100 ≤ 40 * ias && householdIncome * 2 ≤ 3 * ias

/-- Source: DL 160/1980 [corpo] art. 5 (vigor 1900-01-01). Special means test, when the general one fails: per-capita household income ≤ 30 % RMMG and a serious social risk situation. -/
def dl160_specialTest (rmmg householdIncome : Cents) (members : Nat) (seriousRisk : Bool) : Bool :=
  members > 0 && householdIncome * 100 ≤ 30 * rmmg * members && seriousRisk

/-- Source: DL 160/1980 [corpo] art. 4 n.º 1 (vigor 2026-08-14). Entitlement under arts. 4 and 5 (art. 5 applies to those failing art. 4). -/
def dl160_meansTestMet (ias rmmg own household : Cents) (members : Nat) (seriousRisk : Bool) : Bool :=
  dl160_generalTest ias own household || dl160_specialTest rmmg household members seriousRisk

theorem single_household_cap_redundant (ias own : Cents) (hias : 0 ≤ ias)
    (h : own * 100 ≤ 40 * ias) : dl160_generalTest ias own own = true := by
  unfold dl160_generalTest; simp only [Cents] at *
  simp only [Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Source: DL 160/1980 [corpo] art. 15 (vigor 1900-01-01). Regulations due 30 days after entry into force (entry date a parameter: not in the DB). -/
def dl160_regulationDeadline (entry : Date) : Date := entry.addDays 30

/-! ## DL 496/1980 arts. 2, 4, 5, 14, 16, 18, 19 -/

/-- Source: DL 496/1980 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Effective service: any situation in which salary, wage or gratification is paid. -/
def dl496_effectiveService (paid : Bool) : Bool := paid

/-- Source: DL 496/1980 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Months counted: a remainder of more than 15 days counts as a month, except on dismissal or compulsory retirement. -/
def dl496_countedMonths (fullMonths remainderDays : Nat) (punitiveCessation : Bool) : Nat :=
  fullMonths + (if remainderDays > 15 && !punitiveCessation then 1 else 0)

theorem dl496_punitive_no_roundup (m r : Nat) : dl496_countedMonths m r true = m := by
  simp [dl496_countedMonths]

/-- Staff situation for the Christmas subsidy. -/
inductive XmasCase
  | fullTime (letra diuturnidades : Cents)          -- n.º 1, values on 1 November
  | gratification (g : Cents)                       -- n.º 2, art. 1 n.º 1 c) staff
  | partTimeDL167 (remuneration : Cents)            -- n.º 3
  | partTimeOther (avgMonthlyHours : Nat) (hourly : Cents)  -- n.º 4
  deriving Repr

/-- Source: DL 496/1980 [corpo] art. 2 (vigor 1900-01-01). Christmas subsidy (paid in November), full-year amount. -/
def dl496_xmasFull : XmasCase → Cents
  | .fullTime l d => l + d
  | .gratification g => g
  | .partTimeDL167 r => r
  | .partTimeOther h r => h * r

/-- Source: DL 496/1980 [corpo] art. 4 n.º 1 (vigor 1900-01-01). First year of service (or after a break with loss of tie, n.º 2): twelfths for the months completed by 31 December (art. 18 n.º 2 rounding). -/
def dl496_firstYearXmas (full : Cents) (fullMonths remainderDays : Nat) : Cents :=
  full * (min 12 (dl496_countedMonths fullMonths remainderDays false) : Nat) / 12

/-- Source: DL 496/1980 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Year of unpaid suspension: twelfths for the complete months served that year. -/
def dl496_suspensionXmas (full : Cents) (fullMonths remainderDays : Nat) : Cents :=
  full * (min 12 (dl496_countedMonths fullMonths remainderDays false) : Nat) / 12

/-- Source: DL 496/1980 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Base for the suspension-year subsidy: remuneration at suspension if not in service on 1 November, else the normal base. -/
def dl496_suspensionBase (inServiceNov1 : Bool) (atSuspension normal : Cents) : Cents :=
  if inServiceNov1 then normal else atSuspension

/-- Source: DL 496/1980 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Payment: with the last salary, or if impossible within 60 days. -/
def dl496_suspensionPaymentDeadline (lastSalaryPossible : Bool) (lastSalary suspension : Date) : Date :=
  if lastSalaryPossible then lastSalary else suspension.addDays 60

theorem dl496_firstYear_le_full (full : Cents) (h : 0 ≤ full) (m r : Nat) :
    dl496_firstYearXmas full m r ≤ full := by
  unfold dl496_firstYearXmas
  have hk : ((min 12 (dl496_countedMonths m r false) : Nat) : Int) ≤ 12 := by omega
  have : full * ((min 12 (dl496_countedMonths m r false) : Nat) : Int) ≤ full * 12 :=
    Int.mul_le_mul_of_nonneg_left hk h
  have h2 : full * ((min 12 (dl496_countedMonths m r false) : Nat) : Int) / 12 ≤ full * 12 / 12 :=
    Int.ediv_le_ediv (by decide) this
  simpa using h2

/-- Source: DL 496/1980 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Holiday subsidy on unpaid suspension, if holidays not taken: with the salary of the month before suspension, or within 60 days. -/
def dl496_holidaySuspensionDeadline (possible : Bool) (prevMonthSalary suspension : Date) : Date :=
  if possible then prevMonthSalary else suspension.addDays 60

/-- Source: DL 496/1980 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Year of return: art. 11 n.º 1 amount, the remuneration of the holiday days the worker is entitled to that year. -/
def dl496_holidayReturnYear (daily : Cents) (entitledDays : Nat) : Cents := daily * entitledDays

/-- Source: DL 496/1980 [corpo] art. 16 n.º 1 (vigor 1980-12-20). On definitive cessation: (a) the unpaid subsidy of the vested holidays plus (b) 2.5 days' pay per month served in the cessation year (art. 18 n.º 2 rounding, none on dismissal/compulsory retirement). -/
def dl496_cessationHoliday (vestedUnpaid : Cents) (daily : Cents) (fullMonths remainderDays : Nat)
    (punitive : Bool) : Cents :=
  vestedUnpaid + 5 * (dl496_countedMonths fullMonths remainderDays punitive : Int) * daily / 2

/-- Source: DL 496/1980 [corpo] art. 16 n.º 2 (vigor 1980-12-20). Non-tenured art. 1 n.º 1 b) staff outside DL 719/74 art. 6 n.os 3-4: holiday subsidy computed as in n.º 1 b). -/
def dl496_nonTenuredHoliday (daily : Cents) (fullMonths remainderDays : Nat) : Cents :=
  5 * (dl496_countedMonths fullMonths remainderDays false : Int) * daily / 2

theorem dl496_full_year_is_30_days (daily : Cents) :
    dl496_cessationHoliday 0 daily 12 0 false = 30 * daily := by
  unfold dl496_cessationHoliday dl496_countedMonths; simp only [Cents] at *
  simp; omega

/-- Source: DL 496/1980 [corpo] art. 19 (vigor 1900-01-01). Art. 1 n.º 1 b) staff without general-law leave that year: 15 days per 6 complete months. -/
def dl496_leaveDays (notEntitledUnderGeneralLaw : Bool) (completeMonths : Nat) : Nat :=
  if notEntitledUnderGeneralLaw then 15 * (completeMonths / 6) else 0

/-! ## DL 169/1986 arts. 1, 2, 5, 6 -/

/-- Source: DL 169/1986 [decreto] art. 1 n.os 1, 2 (vigor 1900-01-01). Registration required to buy table I animals for resale, whatever the destination. -/
def dl169_registrationRequired (tableISpecies acquiredForResale : Bool) : Bool :=
  tableISpecies && acquiredForResale

/-- Source: DL 169/1986 [decreto] art. 1 n.º 1 (vigor 1900-01-01). Validity: five years from the art. 5 n.º 2 inspection. -/
def dl169_expiry (inspection : Date) : Date := ⟨inspection.y + 5, inspection.m, inspection.d⟩

/-- Source: DL 169/1986 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Renewal requested at least 90 days before expiry. -/
def dl169_renewalTimely (inspection request : Date) : Bool :=
  atLeastDaysBefore request (dl169_expiry inspection) 90

/-- Source: DL 169/1986 [decreto] art. 2 n.os 1, 2, 4 (vigor 1900-01-01). Registration valid on `d`: before expiry (or renewed by a timely request), and facilities still meeting table II. -/
def dl169_valid (inspection d : Date) (renewalRequest : Option Date) (renewalGranted facilitiesOk : Bool) : Bool :=
  facilitiesOk &&
  (decide (d < dl169_expiry inspection) ||
    match renewalRequest with
    | some r => dl169_renewalTimely inspection r && renewalGranted
    | none => false)

/-- Source: DL 169/1986 [decreto] art. 5 n.os 1, 2, 4 (vigor 1900-01-01). Maximum days of the regional services: appraisal 15, inspection 30, opinion 8. -/
def dl169_art5Days : List Nat := [15, 30, 8]

/-- Source: DL 169/1986 [decreto] art. 6 n.os 1, 2 (vigor 1900-01-01). Maximum days: transmission to JNPP 8, decision 8. -/
def dl169_art6Days : List Nat := [8, 8]

theorem renewal_margin_covers_procedure :
    (dl169_art5Days ++ dl169_art6Days).sum = 69 ∧ (dl169_art5Days ++ dl169_art6Days).sum < 90 := by decide

end Law.Acts.Varios.P1895
