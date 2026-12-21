import Law.Common

/-!
# DL 138/1999 — public-service obligations and State aid for regular air services, batch 007

Decreto-Lei n.º 138/99 (DR I-A 1999-04-23): air services between the mainland and the Autonomous Regions,
within them, and to other peripheral regions; ticket-price subsidy, public-tender concessions, contra-ordenações.

## Articles formalized ([corpo])
11 (beneficiaries of the ticket-price subsidy), 12 (documents to show at ticket purchase),
15 (mandatory public tender, concession ≤ 3 years, excepted cases), 17 (tender: standing to bid,
bid period ≥ 1 month from JOCE publication, decision target 120 days), 18 (reimbursement procedure:
60-day listing, 2-year retention, 120-day certification, no reimbursement for undue tickets, deductions),
21 (duty survives the coima; negligence always punishable), 22 (coima proceeds 60 % State/Region, 40 % INAC),
24 (accessory sanctions ≤ 2 years, only for the very serious offences of art. 23 n.º 1; publicity).

## Modelling choices and readings
* Art. 11 n.º 1 a) "zonas e regiões mencionadas no artigo 1.º": read as the Autonomous Regions and the other
  peripheral / developing regions (art. 1 names the mainland only as a route end-point). Islands are numbered
  inside each Region so that b) iv) ("ilha distinta") can be decided.
* Art. 11 n.º 1 b) "até 26 anos": main reading age ≤ 26 (`studentAgeOk`); the strict reading (< 26) is
  `studentAgeOkStrict`, and `student_age_readings_differ` shows they part exactly at age 26.
* Art. 11 n.º 1 e) "com menos de seis meses de residência nas Regiões Autónomas": we require residence in an
  Autonomous Region. Art. 11 n.º 2 (students in another EU State) carries no age limit in the text; we apply none,
  and the permissive "podem" is a Bool input (`euStudentsAdmitted`).
* Art. 12: the base identification for students (n.º 4 "documentação exigida nos termos dos números anteriores")
  is taken by nationality from n.ºs 1-3, like for a) beneficiaries; c)/d)/e) use the n.º 1 identification (n.ºs 6-7).
  The n.º 8 form is always required. f) beneficiaries are covered by n.º 3 (holders of a residence permit).
* Months and years are calendar months/years (`addMonths`, `addYears`, day clamped to month end).
* Art. 17 n.º 6 "sempre que possível": a Bool input; the 120-day target binds only when it is possible.
* Art. 18: reimbursement net of deductions is kept as an `Int`; the text does not say what happens if
  deductions for past quarters exceed the current amount (`net_can_be_negative`).
* Art. 22: shares kept exact with `Law.scaled` (10⁻⁵ cent); rounding is not stated.
* Art. 24 refers to art. 23 n.º 1, defined locally (`OffenceClass`) with its own Source line.

## Findings
* `third_country_newcomer_eligible_national_not`: depends on the reading. Art. 11 n.º 1 lists the
  beneficiaries «independentemente da sua nacionalidade»: a) «Os residentes há pelo menos seis meses
  nas zonas e regiões mencionadas no artigo 1.º» and f) «Os cidadãos que sejam titulares de
  autorização de residência válida e domicílio fiscal permanente nas regiões abrangidas». Art. 12
  n.º 2 asks EU nationals for proof of the six months, and n.º 3 asks the nationals of other States
  only for the tax card and the permit.
  - each alínea is enough by itself: a newly arrived third-country resident qualifies under f), and
    an otherwise identical Portuguese or EU national does not;
  - the six months of a) are required of every resident, except those of c), d) and e), which
    waive them expressly («ainda que residam há menos de seis meses», «com menos de seis meses de
    residência»), or are implied in the «domicílio fiscal permanente» of f): the newcomer does not
    qualify either. No defect.

## Notes (not findings)
* Art. 11 n.º 1 b) ii) (Açores school, Madeira residence) and iii) (Madeira school, Açores residence) are
  already covered by iv) ("ilha distinta"): `iv_covers_cross_region` — redundancy only.
* Art. 12 n.º 1 asks for an ID showing residence in a covered region, which does not by itself prove six months.
* Art. 18: the 120 certification days run only from a "devidamente instruídas" listing, so the 60 + 120 days
  after the quarter end are not a hard ceiling.

## Left out
Art. 15 n.º 1 application of DL 55/95 to everything else, art. 17 n.º 2 (contents of the notice), n.º 5 (award
criteria fixed in the tender programme), art. 18 n.º 8 (portaria), art. 24 n.º 2 terms of DL 10/2004 art. 13.
-/

namespace Law.Acts.DL_138_1999.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the month end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 11 — beneficiaries -/

/-- Places relevant to art. 11 (islands numbered within each Region). -/
inductive Area where
  | continente
  | acores (island : Nat)
  | madeira (island : Nat)
  | peripheral        -- other peripheral or developing region of the national territory
  | otherEU           -- another EU Member State
  | elsewhere
  deriving DecidableEq, Repr

def Area.isAcores : Area → Bool | .acores _ => true | _ => false
def Area.isMadeira : Area → Bool | .madeira _ => true | _ => false
def Area.isRA (a : Area) : Bool := a.isAcores || a.isMadeira

/-- Source: DL 138/1999 [corpo] art. 1 (vigor 1900-01-01). Regions served by the regime: the Autonomous Regions and other peripheral / developing regions. -/
def Area.covered (a : Area) : Bool := a.isRA || a == .peripheral

inductive Nationality where
  | portuguese | eu | thirdCountry
  deriving DecidableEq, Repr

structure Passenger where
  nationality : Nationality
  age : Nat
  residence : Area            -- last habitual residence
  monthsResident : Nat        -- months of residence there
  student : Bool
  school : Option Area        -- where the student is enrolled
  regionalGov : Bool          -- c): member of a Regional Government, or requisitioned by it for service in the RA
  postedCivilServant : Bool   -- d): civil/military servant posted (comissão, requisição, destacamento) in a covered region
  postedRegionCovered : Bool  -- d): the posting is in a covered region
  workContractRA : Bool       -- e): contract with employer seated/established in an RA, workplace in an RA
  residencePermit : Bool      -- f): valid autorização de residência
  fiscalDomicileCovered : Bool -- f): permanent fiscal domicile in a covered region
  deriving Repr

/-- Source: DL 138/1999 [corpo] art. 11 n.º 1 b) (vigor 2011-05-07). "Estudantes, até 26 anos": main reading, age ≤ 26. -/
def studentAgeOk (age : Nat) : Bool := age ≤ 26

/-- Source: DL 138/1999 [corpo] art. 11 n.º 1 b) (vigor 2011-05-07). Alternative strict reading of "até 26 anos": age < 26. -/
def studentAgeOkStrict (age : Nat) : Bool := age < 26

/-- Source: DL 138/1999 [corpo] art. 11 n.º 1 b) i)-v) (vigor 2011-05-07). The five school/residence combinations. -/
def studentRoute (school res : Area) : Bool :=
  -- i) school on the mainland, residence in Açores or Madeira
  (school == .continente && res.isRA) ||
  -- ii) school in Açores, residence in Madeira or on the mainland
  (school.isAcores && (res.isMadeira || res == .continente)) ||
  -- iii) school in Madeira, residence in Açores or on the mainland
  (school.isMadeira && (res.isAcores || res == .continente)) ||
  -- iv) school in the Regions on an island other than that of residence
  (school.isRA && res.isRA && school != res) ||
  -- v) school on the mainland, residence in another peripheral / developing region
  (school == .continente && res == .peripheral)

/-- Source: DL 138/1999 [corpo] art. 11 n.º 1 a)-f) (vigor 2011-05-07). Eligibility under n.º 1, any nationality. -/
def eligibleN1 (p : Passenger) : Bool :=
  -- a) residents for at least six months
  (p.residence.covered && 6 ≤ p.monthsResident) ||
  -- b) students up to 26
  (p.student && studentAgeOk p.age &&
    (match p.school with | some s => studentRoute s p.residence | none => false)) ||
  -- c) Regional Government members and requisitioned citizens, even < 6 months
  p.regionalGov ||
  -- d) posted public servants in the covered regions, even < 6 months
  (p.postedCivilServant && p.postedRegionCovered) ||
  -- e) national workers with < 6 months in the RA under a local work contract
  (p.nationality == .portuguese && p.residence.isRA && p.monthsResident < 6 && p.workContractRA) ||
  -- f) holders of a valid residence permit with permanent fiscal domicile in the covered regions
  (p.residencePermit && p.fiscalDomicileCovered)

/-- Source: DL 138/1999 [corpo] art. 11 n.º 2 (vigor 2011-05-07). Displaced students in another EU State, when the subsidy is so extended ("podem"). -/
def eligibleN2 (euStudentsAdmitted : Bool) (p : Passenger) : Bool :=
  euStudentsAdmitted && p.student && p.residence.covered && p.school == some .otherEU

/-- Source: DL 138/1999 [corpo] art. 11 (vigor 2011-05-07). Overall eligibility. -/
def eligible (euStudentsAdmitted : Bool) (p : Passenger) : Bool :=
  eligibleN1 p || eligibleN2 euStudentsAdmitted p

theorem student_age_readings_differ (a : Nat) :
    studentAgeOk a ≠ studentAgeOkStrict a ↔ a = 26 := by
  unfold studentAgeOk studentAgeOkStrict
  by_cases h : a = 26
  · subst h; decide
  · have : (decide (a ≤ 26) = decide (a < 26)) := by
      by_cases h1 : a < 26
      · simp [h1, Nat.le_of_lt h1]
      · have : ¬ a ≤ 26 := by omega
        simp [h1, this]
    simp [this, h]

/-- Note: b) iv) already covers the cross-Region cases of ii) and iii). -/
theorem iv_covers_cross_region (s r : Area)
    (h : (s.isAcores && r.isMadeira) || (s.isMadeira && r.isAcores)) :
    (s.isRA && r.isRA && s != r) = true := by
  cases s <;> cases r <;> simp_all [Area.isAcores, Area.isMadeira, Area.isRA]

/-- A mainland resident studying on the mainland gets nothing under b). -/
theorem mainland_student_on_mainland : studentRoute .continente .continente = false := by decide

/-- Base passenger: newly arrived (0 months) in Madeira, fiscal domicile there, no special status. -/
def newcomer (n : Nationality) (permit : Bool) : Passenger :=
  { nationality := n, age := 40, residence := .madeira 1, monthsResident := 0, student := false,
    school := none, regionalGov := false, postedCivilServant := false, postedRegionCovered := false,
    workContractRA := false, residencePermit := permit, fiscalDomicileCovered := true }

/-- Finding that depends on the reading: if art. 11 n.º 1 f) is enough by itself, a third-country
newcomer with a residence permit qualifies at once; a Portuguese or EU national in the same position
(no permit exists for them) does not, lacking the six months of a). No defect if f) also supposes
the six months. -/
theorem third_country_newcomer_eligible_national_not (eu : Bool) :
    eligible eu (newcomer .thirdCountry true) = true ∧
    eligible eu (newcomer .portuguese false) = false ∧
    eligible eu (newcomer .eu false) = false := by
  cases eu <;> decide

/-! ## Art. 12 — documents -/

inductive Doc where
  | taxCard            -- cartão de contribuinte
  | idWithResidence    -- CC / BI / passport / cédula showing residence in a covered region
  | euIdOrPassport     -- ID issued by the EU country of origin, or passport
  | ptSixMonthsCert    -- Portuguese document attesting ≥ 6 months' residence
  | residencePermit
  | enrolmentCert      -- school certificate of enrolment for the year
  | parentalAuth       -- document by a parent/curator with residence and authorisation
  | credential         -- credential from the government body / Administration
  | employerDecl       -- employer declaration or pay slip
  | form               -- form of n.º 8
  deriving DecidableEq, Repr

inductive Basis where
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 138/1999 [corpo] art. 12 n.º 1-3 (vigor 2011-05-07). Base identification by nationality. -/
def baseId : Nationality → List Doc
  | .portuguese => [.taxCard, .idWithResidence]
  | .eu => [.euIdOrPassport, .ptSixMonthsCert]
  | .thirdCountry => [.taxCard, .residencePermit]

/-- Source: DL 138/1999 [corpo] art. 12 n.º 1-8 (vigor 2011-05-07). Documents required at purchase, by eligibility basis. -/
def requiredDocs (basis : Basis) (n : Nationality) (minor : Bool) : List Doc :=
  let core : List Doc := match basis with
    | .a => baseId n
    | .b => baseId n ++ [.enrolmentCert]                    -- n.º 4
    | .c | .d => [.taxCard, .idWithResidence, .credential]  -- n.º 6
    | .e => [.taxCard, .idWithResidence, .employerDecl]     -- n.º 7
    | .f => baseId .thirdCountry                            -- n.º 3
  core ++ (if minor then [.parentalAuth] else []) ++ [.form]   -- n.º 5, n.º 8

/-- Source: DL 138/1999 [corpo] art. 12 (vigor 2011-05-07). The documents shown satisfy art. 12. -/
def docsComplete (basis : Basis) (n : Nationality) (minor : Bool) (shown : Doc → Bool) : Bool :=
  (requiredDocs basis n minor).all shown

theorem form_always_required (bs : Basis) (n : Nationality) (m : Bool) :
    Doc.form ∈ requiredDocs bs n m := by
  cases bs <;> cases n <;> cases m <;> decide

theorem minor_needs_parental (bs : Basis) (n : Nationality) :
    Doc.parentalAuth ∈ requiredDocs bs n true := by
  cases bs <;> cases n <;> decide

/-! ## Art. 15 — concession by public tender -/

/-- Source: DL 138/1999 [corpo] art. 15 n.º 1-3 (vigor 1900-01-01). A concession is lawful only after a public tender, for at most three years, and not in a case excepted by Reg. (CEE) 2408/92. -/
def concessionLawful (tenderHeld : Bool) (start finish : Date) (exceptedByReg2408 : Bool) : Bool :=
  tenderHeld && finish ≤ addYears start 3 && !exceptedByReg2408

theorem concession_four_years_unlawful :
    concessionLawful true ⟨2025, 1, 1⟩ ⟨2029, 1, 1⟩ false = false := by decide

/-! ## Art. 17 — tender procedure -/

/-- Source: DL 138/1999 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Standing to bid: valid operating licence (Reg. 2407/92) and a suitable air operator certificate. -/
def mayBid (validLicence aoc : Bool) : Bool := validLicence && aoc

/-- Source: DL 138/1999 [corpo] art. 17 n.º 4 (vigor 1900-01-01). The bid period may not end earlier than one month after publication of the notice in the OJEC. -/
def bidPeriodOk (publication bidDeadline : Date) : Bool := addMonths publication 1 ≤ bidDeadline

/-- Source: DL 138/1999 [corpo] art. 17 n.º 6 (vigor 1900-01-01). Final decision within 120 days of publication of the notice, whenever possible. -/
def decisionTimely (possible : Bool) (publication decision : Date) : Bool :=
  !possible || decision.toDays ≤ publication.toDays + 120

/-! ## Art. 18 — reimbursement -/

/-- Source: DL 138/1999 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Last day to send the IGF the quarterly listing: 60 days after the quarter ends. -/
def listingDeadline (quarterEnd : Date) : Date := quarterEnd.addDays 60

/-- Source: DL 138/1999 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Originals kept for two years from completion of the transport. -/
def retainUntil (transportDone : Date) : Date := addYears transportDone 2

/-- Source: DL 138/1999 [corpo] art. 18 n.º 6 (vigor 1900-01-01). IGF certifies within 120 days of a duly instructed listing. -/
def certificationDeadline (listingSubmitted : Date) : Date := listingSubmitted.addDays 120

structure Ticket where
  subsidy : Cents
  beneficiaryEligible : Bool
  docsComplete : Bool   -- documentation complete and correct (art. 18 n.º 4)
  deriving Repr

/-- Source: DL 138/1999 [corpo] art. 18 n.º 4 (vigor 1900-01-01). No reimbursement for tickets sold unduly or on incomplete / incorrect documentation. -/
def reimbursable (t : Ticket) : Cents :=
  if t.beneficiaryEligible && t.docsComplete then t.subsidy else 0

/-- Source: DL 138/1999 [corpo] art. 18 n.º 4 e 7 (vigor 1900-01-01). Amount certified: reimbursable subsidies minus undue discounts detected, even from earlier quarters. -/
def certifiedAmount (tickets : List Ticket) (undueDetected : Cents) : Int :=
  (tickets.map reimbursable).foldl (· + ·) 0 - undueDetected

theorem undue_ticket_zero (t : Ticket) (h : t.beneficiaryEligible = false ∨ t.docsComplete = false) :
    reimbursable t = 0 := by
  unfold reimbursable; rcases h with h | h <;> simp [h]

/-- Deductions for earlier quarters can exceed the current quarter's amount; the text gives no carry-over rule. -/
theorem net_can_be_negative :
    certifiedAmount [⟨1000, true, true⟩] 5000 < 0 := by decide

/-! ## Art. 21 — duty survives; negligence -/

/-- Source: DL 138/1999 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The omitted duty must still be performed if still possible, whether or not the coima was paid. -/
def dutyStillOwed (_coimaPaid : Bool) (stillPossible : Bool) : Bool := stillPossible

/-- Source: DL 138/1999 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Negligence is always punishable: liability arises from intent or negligence. -/
def punishable (intent negligence : Bool) : Bool := intent || negligence

theorem paying_does_not_discharge (possible : Bool) :
    dutyStillOwed true possible = dutyStillOwed false possible := rfl

/-! ## Art. 22 — destination of coima proceeds -/

/-- Recipient of the 60 % share. -/
inductive PublicRecipient where
  | state | region
  deriving DecidableEq, Repr

/-- Source: DL 138/1999 [corpo] art. 22 (vigor 1900-01-01). The 60 % share goes to the Region when the services were provided inside it, else to the State. -/
def mainRecipient (servicesInsideRegion : Bool) : PublicRecipient :=
  if servicesInsideRegion then .region else .state

/-- Source: DL 138/1999 [corpo] art. 22 (vigor 1900-01-01). 60 % share (exact, 10⁻⁵ cent). -/
def mainShare (coima : Cents) : Int := scaled coima 60000

/-- Source: DL 138/1999 [corpo] art. 22 (vigor 1900-01-01). 40 % share for INAC (exact, 10⁻⁵ cent). -/
def inacShare (coima : Cents) : Int := scaled coima 40000

theorem shares_exhaust (c : Cents) : mainShare c + inacShare c = c * 100000 := by
  unfold mainShare inacShare scaled; omega

/-! ## Art. 24 — accessory sanctions -/

/-- Source: DL 138/1999 [corpo] art. 23 n.º 1-2 (vigor 2004-08-24). Offences of the decree-law: very serious (n.º 1 a)-e)) or serious (n.º 2, art. 28 n.º 4 information duty). -/
inductive OffenceClass where
  | muitoGrave | grave
  deriving DecidableEq, Repr

inductive Accessory where
  | licenceSuspension (months : Nat)   -- a) suspension of the air transport licence
  | subsidyDeprivation (months : Nat)  -- b) loss of ticket subsidy / financial compensation
  deriving DecidableEq, Repr

/-- Source: DL 138/1999 [corpo] art. 24 n.º 1 (vigor 2004-08-24). An accessory sanction may accompany the coima only for art. 23 n.º 1 offences and for at most two years. -/
def accessoryAllowed (c : OffenceClass) : Accessory → Bool
  | .licenceSuspension m => c == .muitoGrave && m ≤ 24
  | .subsidyDeprivation m => c == .muitoGrave && m ≤ 24

/-- Source: DL 138/1999 [corpo] art. 24 n.º 2 (vigor 2004-08-24). Publicity of the punishment is a discretionary option (terms of DL 10/2004 art. 13), for any contra-ordenação of the decree-law. -/
def publicityAllowed (_c : OffenceClass) (decided : Bool) : Bool := decided

theorem grave_no_accessory (s : Accessory) : accessoryAllowed .grave s = false := by
  cases s <;> rfl

theorem accessory_bounded (c : OffenceClass) (m : Nat)
    (h : accessoryAllowed c (.licenceSuspension m) = true ∨ accessoryAllowed c (.subsidyDeprivation m) = true) :
    m ≤ 24 := by
  simp only [accessoryAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

end Law.Acts.DL_138_1999.P007
