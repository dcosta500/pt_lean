import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1948: condominium (DL 268/1994), Madeira trusts (DL 149/1994), miners' pensions (DL 195/1995),
# VAT margin scheme (DL 199/1996), forest guards (DL 111/1998), local-government careers (DL 412-A/1998),
# maritime salvage (DL 203/1998), passport database (DL 86/2000)

## Validity
Lei 12-A/2008 art. 116 ar) revoked DL 412-A/1998, from 2009-01-01 (art. 118 n.º 7 and Lei 59/2008
art. 23). The DB still prints arts. 7, 9, 11 and 14 as in force. DL 121/2008 art. 9 abolished the
careers and categories of its maps I to VI, among them those of tesoureiro, cozinheiro and chefe
de repartição of DL 412-A/1998. Lei 12-A/2008 art. 106 n.º 1 keeps the careers and categories
whose staff could not move to the new ones «nos termos em que actualmente se encontram previstas»,
and n.º 7 keeps for their competitions the rules in force on 2008-12-31. DL 121/2008 art. 8 lists
them in its map VII, which the DB does not print, so it is not known here whether the category of
art. 11 (encarregado de brigada) is one of them. Apart from that, for DL 412-A/1998 this module
formalizes the text before the revocation.

## Articles formalized
* DL 268/1994 art. 4 (reserve fund: ≥ 10 % contribution, 12-month replenishment, art. 6 on default), art. 6
  (ata as executive title, covered items, 90-day duty to sue), art. 12 (90-day transitional deadline).
* DL 149/1994 art. 2 (trusts lasting more than one year: registrable facts, two-month deadline), art. 7
  (provisional registration "por dúvidas", six-month validity), art. 9 (publication, five-day sending of the extract).
* DL 195/1995 art. 4 (pension age reduced one year per two years of qualifying work, 50-year floor, up to five
  further years with an employer protocol), art. 5 (2,2 % accrual per two years, 80 % cap).
* DL 199/1996 anexo art. 3 (margin-scheme eligibility, import option and its two-calendar-year lock, January
  renunciation), art. 4 (taxable margin, per-item computation, 50 % fallback for works of art).
* DL 111/1998 art. 3 (recruitment), art. 5 (internship: one year, ≤ 15 % surplus, age < 28), art. 9 (37 hours,
  notice of changes), art. 14 (transition, escalão changes).
* DL 412-A/1998 art. 7 (treasurers; creation of the specialist category), art. 9 (cooks), art. 11 (cleaning
  supervisors), art. 14 n.º 3-4 (chefes de repartição).
* DL 203/1998 art. 8 (master and crew share between 1/3 and 1/2), art. 9 (special compensation 130 %, up to 200 %),
  art. 10 (State pays after 60 days; two-year subrogation), art. 13 (2 years / +1 year / +6 months), art. 18
  (entry into force 30 days after publication).
* DL 86/2000 art. 7 (access logs kept at least five years).

## Modelling choices and readings
* Month and year periods: `addMonths` moves to the same day k months later, clamped to the last day of the target
  month (a modelling choice; no rule of computation of periods was read in this batch). Day periods are calendar days.
* DL 268/1994 art. 6 n.º 5 and DL 203/1998 art. 13: the end of the period to sue passes from a
  Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other
  reading: the application may be filed during the judicial holidays, so they are not equated to
  Sundays.
* DL 203/1998 art. 13 n.ºs 2 and 3: the year of the master is «subsequente ao termo do prazo» of the
  salvor. The transfer moves the term itself, so the year starts at the end already passed, and so
  do the six months of the crew. The other reading counts them from the nominal ends.
* Money is `Cents`; percentages are exact via `scaled` (units of 10⁻⁵ cent); the statutes state no rounding.
* "classificação ... não inferior a Bom" / "classificados de Bom" are both read as rating ≥ Bom.
* "por cada dois anos de serviço" counts completed two-year periods (`serviceMonths / 24`).
* DL 195/1995 art. 4: the general-regime normal pension age is a parameter (in months). The reduced age never goes
  below the floor (50 years, or 50 − k with k ≤ 5 when there are exceptional circumstances AND a homologated
  protocol, n.º 4), nor above the normal age.
* DL 195/1995 art. 5: the general-regime global formation rate is a parameter (milli-percent); the accrual is added
  to it and the product with the reference remuneration is capped at 80 % of it.
* DL 199/1996 art. 3 n.º 4: "dois anos civis completos" counts calendar years entirely inside the option; the
  exercise year counts only if the option was exercised on 1 January.
* DL 111/1998 art. 5 n.º 4: "idade inferior a 28 anos, completados no ano do concurso" is read as
  `competitionYear − birthYear < 28`.
* DL 111/1998 art. 14: two readings of the remainder credited by n.º 3 for staff moved by n.º 2 (see Notes).
* DL 412-A/1998 art. 9 n.º 5: read as "at most one principal post, and only when four cook posts are planned"; the
  ratio reading (one per four) is also given.
* DL 149/1994 art. 2: a trust with no fixed end is treated as lasting more than one year.

## Findings
* `duty_readings_differ_below_ias`, `readingB_small_debt_unwaivable` (depend on the reading): by DL
  268/1994 art. 6 n.º 5 the action «deve ser instaurada no prazo de 90 dias», «salvo deliberação em
  contrário da assembleia de condóminos e desde que o valor em dívida seja igual ou superior ao
  valor do indexante dos apoios sociais do respetivo ano civil». If «e desde que» is a condition of
  the exception (reading B), the assembly can waive only debts of at least the IAS, every smaller
  debt must be sued within 90 days with no waiver, and small debts are treated more strictly than
  large ones. If it is a condition of the duty (reading A), the 90-day duty exists only for debts of
  at least the IAS, the assembly can waive it, and the defect disappears. The two readings give
  opposite results for every debt below the IAS. No paragraph says which. The text is that of Lei
  8/2022.

## Notes (not findings)
* DL 111/1998 art. 14 n.º 2-4: for staff with ≥ 6 years in the last escalão who move at once (n.º 2), n.º 3 read
  literally credits everything above 3 years, which already completes a 3-year module, i.e. a second immediate
  change (`transition_readings_differ`); the offset reading credits only time beyond the 6 years used. Spent 1998
  transitional rule.
* DL 111/1998 art. 5: admission may exceed vacancies by 15 %, but the article says nothing about trainees approved
  outside the vacancies (`approved_outside_vacancies_reachable`); with fewer than 7 vacancies the 15 % allows no
  surplus at all (`no_surplus_below_seven`).
* DL 195/1995 art. 5 n.º 3 extends only n.º 1 to survivors' pensions; whether the n.º 2 cap also applies is left open.
  If the general-regime rate alone already exceeds 80 %, the cap yields less than that rate would
  (`cap_below_base_rate`); whether that case arises depends on the general regime, not read here.
* DL 203/1998 art. 8 n.º 4 (tugs: master and crew excluded) is a special exception to the n.º 2 floor of one third.
* DL 203/1998 art. 18: publication 1998-07-10 + 30 days = 1998-08-09 (`entry_into_force`); the DB shows vigor
  1998-07-31 for art. 9, a DB artefact.
* DL 268/1994 art. 12 and DL 412-A/1998 art. 14 n.º 3 are spent transitional rules, formalized as stated; the
  entry-into-force date of DL 268/1994 is a parameter. DL 412-A/1998 art. 14 n.º 4 a) asks 3 years of tesoureiros
  especialistas but 5 of tesoureiros principais (the lower category), a plausible choice.

## Left out
DL 268/1994 art. 4 n.º 4 and DL 86/2000 art. 7 n.º 1 (organisational duties, `Bool` inputs at most), DL 412-A/1998
art. 14 n.º 1-2 (references to DL 404-A/98), DL 111/1998 art. 9 n.º 1 for years after 1998 (DL 159/96, parameter),
the content of the art. 3 n.º 3 training course, the criteria of DL 203/1998 art. 6.
-/

namespace Law.Acts.Varios.P1948

open Law
open Law.Prazos (passaFimEmJuizo)

/-- Same day `k` months later, clamped to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## DL 268/1994 — condominium -/

/-- Source: DL 268/1994 [corpo] art. 4 n.º 2 (vigor 2022-04-10). A condómino's contribution to the reserve fund is at least 10 % of his share of the other expenses. -/
def reserveContributionOk (contribution otherExpensesShare : Cents) : Bool :=
  decide (scaled otherExpensesShare 10000 ≤ contribution * 100000)

/-- Source: DL 268/1994 [corpo] art. 4 n.º 3 (vigor 2022-04-10). Deadline to pay the extraordinary quota replenishing a fund diverted by the assembly to another purpose: 12 months from the deliberation. -/
def replenishmentDeadline (deliberation : Date) : Date := addMonths deliberation 12

/-- Source: DL 268/1994 [corpo] art. 4 n.º 3 (vigor 2022-04-10). Art. 6 (collection) applies when the fund was diverted and the replenishment was not paid by the deadline (`paidOn = none`: unpaid). -/
def reserveDefaultTriggersArt6 (divertedByAssembly : Bool) (deliberation : Date) (paidOn : Option Date)
    (today : Date) : Bool :=
  divertedByAssembly &&
    match paidOn with
    | none => decide (replenishmentDeadline deliberation < today)
    | some p => decide (replenishmentDeadline deliberation < p)

/-- Source: DL 268/1994 [corpo] art. 6 n.º 1 (vigor 2022-04-10). The ata is an executive title against an owner who did not pay his share by the due date, if it mentions the annual amount per condómino and the due date (n.º 2). -/
def ataIsExecutiveTitle (mentionsAnnualAmount mentionsDueDate ownerDefaulted : Bool) : Bool :=
  mentionsAnnualAmount && mentionsDueDate && ownerDefaulted

/-- Source: DL 268/1994 [corpo] art. 6 n.º 3 (vigor 2022-04-10). Amount covered by the title: the debt, default interest at the legal rate, and pecuniary sanctions if approved in assembly or provided in the regulation. -/
def coveredByTitle (debt legalInterest sanctions : Cents) (sanctionsApproved inRegulation : Bool) : Cents :=
  debt + legalInterest + (if sanctionsApproved || inRegulation then sanctions else 0)

/-- The action must be brought within 90 days from the first default.
Source: DL 268/1994 [corpo] art. 6 n.º 5 (vigor 2022-04-10). -/
def actionDeadline (firstDefault : Date) : Date := passaFimEmJuizo (firstDefault.addDays 90)

/-- The ninety days end on 10 August 2025, in the judicial holidays. -/
example : actionDeadline ⟨2025, 5, 12⟩ = ⟨2025, 9, 1⟩ := by decide +kernel

/-- Source: DL 268/1994 [corpo] art. 6 n.º 5 (vigor 2022-04-10). Reading A: the 90-day duty exists when the debt is ≥ IAS, unless the assembly decided otherwise. -/
def dutyToSueA (debt ias : Cents) (assemblyWaived : Bool) : Bool :=
  !assemblyWaived && decide (ias ≤ debt)

/-- Source: DL 268/1994 [corpo] art. 6 n.º 5 (vigor 2022-04-10). Reading B: the duty always exists, and the assembly may waive it only when the debt is ≥ IAS. -/
def dutyToSueB (debt ias : Cents) (assemblyWaived : Bool) : Bool :=
  !(assemblyWaived && decide (ias ≤ debt))

/-- Finding (depends on the reading): below the IAS there is no 90-day duty to sue in reading A and
there is always one in reading B. The duty to sue of n.º 4 has no threshold in either. -/
theorem duty_readings_differ_below_ias (debt ias : Int) (h : debt < ias) (w : Bool) :
    dutyToSueA debt ias w = false ∧ dutyToSueB debt ias w = true := by
  have : ¬ ias ≤ debt := by omega
  simp [dutyToSueA, dutyToSueB, this]

/-- Finding (depends on the reading): in reading B the assembly can waive the action for a large
debt and not for a small one. There is no defect in reading A. -/
theorem readingB_small_debt_unwaivable (ias small large : Int) (hs : small < ias) (hl : ias ≤ large) :
    dutyToSueB small ias true = true ∧ dutyToSueB large ias true = false := by
  have : ¬ ias ≤ small := by omega
  simp [dutyToSueB, this, hl]

theorem readings_agree_at_or_above_ias (debt ias : Int) (h : ias ≤ debt) (w : Bool) :
    dutyToSueA debt ias w = dutyToSueB debt ias w := by
  cases w <;> simp [dutyToSueA, dutyToSueB, h]

/-- Source: DL 268/1994 [corpo] art. 12 (vigor 1900-01-01). Buildings already under horizontal property at entry into force must comply with art. 3 within 90 days. -/
def transitionalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DL 268/1994 [corpo] art. 12 (vigor 1900-01-01). In breach when the building was already under horizontal property and art. 3 is not complied with by the deadline. -/
def transitionalBreach (entryIntoForce phSince today : Date) (compliedWithArt3 : Bool) : Bool :=
  decide (phSince ≤ entryIntoForce) && !compliedWithArt3 && decide (transitionalDeadline entryIntoForce < today)

/-! ## DL 149/1994 — trusts (Madeira) -/

inductive TrustFact | constitution | modification | extinction
  deriving DecidableEq, Repr

/-- Source: DL 149/1994 [corpo] art. 2 n.º 1 (vigor 2017-11-19). The constitution, modification and extinction of a trust are registrable when its duration exceeds one year (`none`: no fixed end). -/
def trustRegistrable (_f : TrustFact) (start : Date) (endDate : Option Date) : Bool :=
  match endDate with
  | none => true
  | some e => decide (addYears start 1 < e)

/-- Source: DL 149/1994 [corpo] art. 2 n.º 2 (vigor 2017-11-19). Registration must be requested within two months from titling. -/
def trustRegistrationDeadline (titled : Date) : Date := addMonths titled 2

/-- Source: DL 149/1994 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Provisional registration "por dúvidas": an omitted general or special mention, or a breach of law that is not a ground for refusal. -/
def provisionalByDoubts (omittedMention legalBreach breachIsRefusalGround : Bool) : Bool :=
  omittedMention || (legalBreach && !breachIsRefusalGround)

/-- Source: DL 149/1994 [corpo] art. 7 n.º 2 (vigor 1900-01-01). A provisional registration is valid for six months. -/
def provisionalExpiry (registered : Date) : Date := addMonths registered 6

/-- Source: DL 149/1994 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The registry sends the extract of the art. 2 registration to the Jornal Oficial (4.ª série, n.º 1) within five days. -/
def extractDeadline (registered : Date) : Date := registered.addDays 5

/-! ## DL 195/1995 — miners and quarry workers -/

/-- Source: DL 195/1995 [corpo] art. 4 n.º 2 (vigor 2019-01-01). Age floor in years: 50, lowered by up to five years only with exceptional circumstances and a homologated protocol under which the employer bears the costs (n.º 3-4). -/
def ageFloorYears (exceptional protocol : Bool) (requestedReduction : Nat) : Nat :=
  if exceptional && protocol then 50 - min requestedReduction 5 else 50

/-- Source: DL 195/1995 [corpo] art. 4 n.º 1 (vigor 2019-01-01). Pension age in months: normal age less one year per completed two years of qualifying work, never below the floor (n.º 2) nor above the normal age. -/
def pensionAgeMonths (normalAgeMonths serviceMonths : Nat) (exceptional protocol : Bool) (reduction : Nat) : Nat :=
  max (normalAgeMonths - 12 * (serviceMonths / 24)) (min (12 * ageFloorYears exceptional protocol reduction) normalAgeMonths)

theorem pension_age_never_below_45 (n s r : Nat) (e p : Bool) :
    min 540 n ≤ pensionAgeMonths n s e p r := by
  unfold pensionAgeMonths ageFloorYears
  split <;> omega

theorem pension_age_floor_50_without_protocol (n s r : Nat) (e : Bool) :
    min 600 n ≤ pensionAgeMonths n s e false r := by
  simp [pensionAgeMonths, ageFloorYears]; omega

theorem pension_age_antitone (n s s' r : Nat) (e p : Bool) (h : s ≤ s') :
    pensionAgeMonths n s' e p r ≤ pensionAgeMonths n s e p r := by
  have : s / 24 ≤ s' / 24 := Nat.div_le_div_right h
  unfold pensionAgeMonths; omega

/-- Source: DL 195/1995 [corpo] art. 5 n.º 1 (vigor 2019-01-01). Global formation rate: the general-regime rate plus 2,2 % per completed two years of qualifying work. -/
def formationRate (baseRate : Rate) (serviceMonths : Nat) : Rate :=
  baseRate + 2200 * ((serviceMonths / 24 : Nat) : Int)

/-- Source: DL 195/1995 [corpo] art. 5 n.º 2 (vigor 2019-01-01). Pension (units of 10⁻⁵ cent) capped at 80 % of the reference remuneration. -/
def minersPension (refRem : Cents) (baseRate : Rate) (serviceMonths : Nat) : Int :=
  min (scaled refRem (formationRate baseRate serviceMonths)) (scaled refRem 80000)

theorem cap_below_base_rate (refRem baseRate : Int) (s : Nat) (hr : 0 < refRem) (hb : 80000 < baseRate) :
    minersPension refRem baseRate s < scaled refRem baseRate := by
  unfold minersPension scaled
  have : refRem * 80000 < refRem * baseRate := Int.mul_lt_mul_of_pos_left hb hr
  omega

/-! ## DL 199/1996 — VAT margin scheme -/

inductive Acquisition
  | fromNonTaxablePerson
  | exemptUnderArt9_33
  | exemptInvestmentGoodArt53
  | fromDealerUnderScheme
  | other
  deriving DecidableEq, Repr

/-- Source: DL 199/1996 [anexo] art. 3 n.º 1 (vigor 2025-03-29). A dealer's supply of second-hand goods, works of art, collectors' items or antiques acquired in the Community under a)-d) falls under the margin scheme. -/
def marginSchemeApplies (isDealer coveredGoods acquiredInCommunity : Bool) (a : Acquisition) : Bool :=
  isDealer && coveredGoods && acquiredInCommunity && a != .other

/-- Source: DL 199/1996 [anexo] art. 3 n.º 2 (vigor 2025-03-29). Collectors' items or antiques imported by the dealer himself fall under the scheme only if he opted for it. -/
def importedUnderScheme (isDealer collectionOrAntique optionActive : Bool) : Bool :=
  isDealer && collectionOrAntique && optionActive

/-- Source: DL 199/1996 [anexo] art. 3 n.º 4 (vigor 2025-03-29). First complete calendar year of the option (immediate effect, n.º 3). -/
def firstFullYear (exercise : Date) : Nat :=
  if exercise.m = 1 ∧ exercise.d = 1 then exercise.y else exercise.y + 1

/-- Source: DL 199/1996 [anexo] art. 3 n.º 6 (vigor 2025-03-29). Renunciation may be filed only in January of a year after the one completing the two-year lock. -/
def renunciationAdmissible (exercise filing : Date) : Bool :=
  decide (filing.m = 1) && decide (firstFullYear exercise + 1 < filing.y)

/-- Source: DL 199/1996 [anexo] art. 3 n.º 6 (vigor 2025-03-29). The renunciation takes effect on 1 January of the year of filing. -/
def renunciationEffective (filing : Date) : Date := ⟨filing.y, 1, 1⟩

theorem option_lock_at_least_two_years (e f : Date) (h : renunciationAdmissible e f = true) :
    e.y + 2 ≤ (renunciationEffective f).y := by
  simp [renunciationAdmissible, firstFullYear, renunciationEffective] at *
  split at h <;> omega

theorem option_lock_three_years_unless_jan1 (e f : Date) (hj : ¬ (e.m = 1 ∧ e.d = 1))
    (h : renunciationAdmissible e f = true) : e.y + 3 ≤ (renunciationEffective f).y := by
  simp only [renunciationAdmissible, firstFullYear, if_neg hj, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [renunciationEffective]; omega

/-- Source: DL 199/1996 [anexo] art. 4 n.º 1 (vigor 2025-03-29). Taxable value of one item (units of 10⁻⁵ cent): consideration less purchase price incl. VAT; a negative margin does not reduce other supplies (n.º 3). With unknown purchase price of a work of art: 50 % of the consideration (n.º 4). -/
def taxableMargin (consideration : Cents) (purchase : Option Cents) (workOfArt : Bool) : Int :=
  match purchase with
  | some p => max 0 (consideration - p) * 100000
  | none => if workOfArt then scaled consideration 50000 else consideration * 100000

/-- Source: DL 199/1996 [anexo] art. 4 n.º 2 (vigor 2025-03-29). Purchase price of an item imported by the dealer: taxable value on importation plus import VAT. -/
def importedPurchasePrice (importTaxableValue importVat : Cents) : Cents := importTaxableValue + importVat

theorem margins_do_not_offset (c1 p1 c2 p2 : Int) :
    ((c1 + c2) - (p1 + p2)) * 100000 ≤ taxableMargin c1 (some p1) false + taxableMargin c2 (some p2) false := by
  simp only [taxableMargin]; omega

/-! ## DL 111/1998 — forest guards -/

/-- Service rating (classificação de serviço). -/
inductive Rating | naoSatisfatorio | regular | bom | muitoBom
  deriving DecidableEq, Repr

def Rating.rank : Rating → Nat
  | .naoSatisfatorio => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3

def Rating.atLeastBom (r : Rating) : Bool := decide (2 ≤ r.rank)

inductive ForestCat | guarda | mestre | mestrePrincipal | other
  deriving DecidableEq, Repr

/-- Source: DL 111/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Admission to the competition for mestre florestal principal (n.º 1) or mestre florestal (n.º 2): from the category below, ≥ 3 years in it, rating ≥ Bom. -/
def eligiblePromotion (target origin : ForestCat) (yearsInCat : Nat) (r : Rating) : Bool :=
  let below : ForestCat := match target with
    | .mestrePrincipal => .mestre
    | .mestre => .guarda
    | _ => .other
  target != .guarda && target != .other && origin == below && decide (3 ≤ yearsInCat) && r.atLeastBom

/-- Source: DL 111/1998 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Guarda florestal: approval in the internship and 11.º ano; preference for a level-3 forestry course. -/
def eligibleGuard (approvedInternship : Bool) (schoolYear : Nat) : Bool :=
  approvedInternship && decide (11 ≤ schoolYear)

/-- Source: DL 111/1998 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Admitted trainees do not exceed the vacancies by more than 15 %. -/
def admissionsOk (admitted vacancies : Nat) : Bool := decide (100 * admitted ≤ 115 * vacancies)

/-- Source: DL 111/1998 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Maximum number of trainees. -/
def maxTrainees (vacancies : Nat) : Nat := vacancies + 15 * vacancies / 100

theorem maxTrainees_correct (a v : Nat) : admissionsOk a v = true ↔ a ≤ maxTrainees v := by
  simp [admissionsOk, maxTrainees]; omega

theorem no_surplus_below_seven (v : Nat) (h : v < 7) : maxTrainees v = v := by
  simp [maxTrainees]; omega

/-- Source: DL 111/1998 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Admission to the internship: 11.º ano, general and specific requirements, under 28 in the year of the competition. -/
def internshipAdmissible (schoolYear birthYear competitionYear : Nat) (requirements : Bool) : Bool :=
  decide (11 ≤ schoolYear) && requirements && decide (competitionYear - birthYear < 28)

/-- Source: DL 111/1998 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The internship lasts one year. -/
def internshipEnd (start : Date) : Date := addYears start 1

inductive InternshipOutcome | appointedDefinitively | returnsToOrigin | contractRescindedNoCompensation
  | approvedOutsideVacancies
  deriving DecidableEq, Repr

/-- Source: DL 111/1998 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Outcome: approved within vacancies → definitive appointment, internship time counting (n.º 7); failed → back to origin if a public servant, else contract rescinded without compensation. -/
def internshipOutcome (approved withinVacancies publicServant : Bool) : InternshipOutcome :=
  if approved then (if withinVacancies then .appointedDefinitively else .approvedOutsideVacancies)
  else if publicServant then .returnsToOrigin else .contractRescindedNoCompensation

theorem approved_outside_vacancies_reachable :
    admissionsOk 23 20 = true ∧ internshipOutcome true false false = .approvedOutsideVacancies := by decide

/-- Source: DL 111/1998 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Weekly hours: 37 in 1998; later years follow DL 159/96 (parameter). -/
def weeklyHours (year : Nat) (laterYearsHours : Nat → Nat) : Nat :=
  if year = 1998 then 37 else laterYearsHours year

/-- Source: DL 111/1998 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Rest days coincide with Saturday and Sunday at least once a month. -/
def monthlyWeekendRestOk (weekendsOff : Nat) : Bool := decide (1 ≤ weekendsOff)

/-- Source: DL 111/1998 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Changes to the service programme are notified one week ahead, or 48 hours in exceptional cases. -/
def scheduleChangeNoticeOk (exceptional : Bool) (noticeHours : Nat) : Bool :=
  decide ((if exceptional then 48 else 168) ≤ noticeHours)

/-- Source: DL 111/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Mestres and guardas with ≥ 6 years in the last escalão move at once to the next escalão. -/
def immediateStep (c : ForestCat) (monthsInLast : Nat) : Bool :=
  (c == .mestre || c == .guarda) && decide (72 ≤ monthsInLast)

/-- Source: DL 111/1998 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Literal reading: with more than 3 years in the last escalão, the time above 3 years counts for progression. -/
def creditLiteral (_c : ForestCat) (m : Nat) : Nat := if 36 < m then m - 36 else 0

/-- Source: DL 111/1998 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Offset reading: the 6 years used by an immediate step (n.º 2) are not credited again. -/
def creditOffset (c : ForestCat) (m : Nat) : Nat :=
  if immediateStep c m then m - 72 else if 36 < m then m - 36 else 0

/-- Source: DL 111/1998 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Months from transition to the next escalão change: the 3-year module less the credited time. -/
def monthsToNextStep (credit : Nat) : Nat := 36 - min credit 36

theorem transition_readings_differ (m : Nat) (h1 : 72 ≤ m) (h2 : m < 108) :
    monthsToNextStep (creditLiteral .guarda m) = 0 ∧
      monthsToNextStep (creditOffset .guarda m) = 108 - m := by
  have h3 : 36 < m := by omega
  simp [monthsToNextStep, creditLiteral, creditOffset, immediateStep, h1, h3]; omega

/-! ## DL 412-A/1998 — local government careers -/

inductive LocalPost
  | tesoureiroEspecialista | tesoureiroPrincipal | tesoureiro | chefeSeccao
  | assistEspecialista | assistPrincipal | assistente
  | cozinheiro | cantoneiroLimpeza | limpaColectores
  | chefeServicoCemiterio | chefeServicoTeatro | assessorAutarquico | other
  deriving DecidableEq, Repr

/-- Source: DL 412-A/1998 [decreto] art. 7 n.º 2 a) (vigor 1900-01-01). Tesoureiro especialista: tesoureiros principais with ≥ 3 years rated ≥ Bom, or chefes de secção. -/
def eligibleTesEspecialista (p : LocalPost) (years : Nat) (r : Rating) : Bool :=
  (p == .tesoureiroPrincipal && decide (3 ≤ years) && r.atLeastBom) || p == .chefeSeccao

/-- Source: DL 412-A/1998 [decreto] art. 7 n.º 2 b) (vigor 1900-01-01). Tesoureiro principal: tesoureiros with ≥ 3 years rated ≥ Bom, assistentes administrativos especialistas, assistentes principais with ≥ 3 years rated ≥ Bom. -/
def eligibleTesPrincipal (p : LocalPost) (years : Nat) (r : Rating) : Bool :=
  ((p == .tesoureiro || p == .assistPrincipal) && decide (3 ≤ years) && r.atLeastBom) || p == .assistEspecialista

/-- Source: DL 412-A/1998 [decreto] art. 7 n.º 2 c) (vigor 1900-01-01). Tesoureiro: assistentes principais, or assistentes with ≥ 3 years. -/
def eligibleTesoureiro (p : LocalPost) (years : Nat) : Bool :=
  p == .assistPrincipal || (p == .assistente && decide (3 ≤ years))

/-- Source: DL 412-A/1998 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The specialist category may be created in municipalities whose average revenue of the last five years is ≥ 12 500 × the index-100 value, and in group I municipalised services. -/
def canCreateTesEspecialista (revenues : List Cents) (index100 : Cents) (smGroupI : Bool) : Bool :=
  smGroupI || (revenues.length == 5 && decide (5 * 12500 * index100 ≤ revenues.foldl (· + ·) 0))

theorem assistPrincipal_skips_tesoureiro :
    eligibleTesPrincipal .assistPrincipal 3 .bom = true ∧ eligibleTesoureiro .assistPrincipal 0 = true := by decide

/-- Source: DL 412-A/1998 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Cozinheiro principal from cozinheiros with ≥ 3 years rated ≥ Bom; cozinheiro from holders of compulsory schooling (n.º 3). -/
def eligibleCook (principal : Bool) (p : LocalPost) (years : Nat) (r : Rating) (compulsorySchooling : Bool) : Bool :=
  if principal then p == .cozinheiro && decide (3 ≤ years) && r.atLeastBom else compulsorySchooling

/-- Source: DL 412-A/1998 [decreto] art. 9 n.º 5 (vigor 1900-01-01). One principal post may be created only when four cook posts are planned. -/
def maxPrincipalCooks (cookPosts : Nat) : Nat := if 4 ≤ cookPosts then 1 else 0

/-- Source: DL 412-A/1998 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Alternative ratio reading: one principal post per four cook posts. -/
def maxPrincipalCooksRatio (cookPosts : Nat) : Nat := cookPosts / 4

theorem cook_readings (n : Nat) : maxPrincipalCooks n ≤ maxPrincipalCooksRatio n ∧
    (n < 8 → maxPrincipalCooks n = maxPrincipalCooksRatio n) := by
  unfold maxPrincipalCooks maxPrincipalCooksRatio; split <;> omega

/-- Source: DL 412-A/1998 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Encarregado de brigada (limpeza / limpa-colectores) from cantoneiros de limpeza / limpa-colectores with six years rated ≥ Bom. -/
def eligibleEncarregado (limpaColectoresBrigade : Bool) (p : LocalPost) (years : Nat) (r : Rating) : Bool :=
  p == (if limpaColectoresBrigade then .limpaColectores else .cantoneiroLimpeza) && decide (6 ≤ years) && r.atLeastBom

/-- Source: DL 412-A/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The categories may be created only to supervise at least 10 workers of the sector. -/
def canCreateEncarregado (workersSupervised : Nat) : Bool := decide (10 ≤ workersSupervised)

/-- Source: DL 412-A/1998 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Chefes de repartição reclassified under art. 18 n.º 1 b) of DL 404-A/98 may apply to chefe de divisão competitions for three years from reclassification. -/
def mayApplyChefeDivisao (reclassifiedUnderB : Bool) (reclassified today : Date) : Bool :=
  reclassifiedUnderB && decide (reclassified ≤ today) && decide (today ≤ addYears reclassified 3)

/-- Source: DL 412-A/1998 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Additional transitional recruitment for chefe de repartição: tesoureiros especialistas (3 years) and principais (5 years), chefes de serviço de cemitério or teatro (3 years), all rated Muito bom; assessores autárquicos. -/
def eligibleChefeReparticaoTransitional (p : LocalPost) (years : Nat) (r : Rating) : Bool :=
  let mb := r == .muitoBom
  match p with
  | .tesoureiroEspecialista => decide (3 ≤ years) && mb
  | .tesoureiroPrincipal => decide (5 ≤ years) && mb
  | .chefeServicoCemiterio | .chefeServicoTeatro => decide (3 ≤ years) && mb
  | .assessorAutarquico => true
  | _ => false

/-! ## DL 203/1998 — maritime salvage -/

/-- Source: DL 203/1998 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The master-and-crew share lies between one third and one half of the net salvage reward; under n.º 4 (tug or dedicated salvage vessel) they are excluded. -/
def crewShareOk (netReward share : Cents) (salvageVessel : Bool) : Bool :=
  if salvageVessel then share == 0 else decide (netReward ≤ 3 * share) && decide (2 * share ≤ netReward)

/-- Source: DL 203/1998 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Between master and crew the share is split in proportion to base salary: `member / pot = salary / totalSalaries`. -/
def memberSplitOk (pot salary totalSalaries member : Cents) : Bool :=
  member * totalSalaries == pot * salary

theorem salvage_vessel_overrides_floor (net : Int) (h : 0 < net) :
    crewShareOk net 0 true = true ∧ crewShareOk net 0 false = false := by
  have : ¬ net ≤ 0 := by omega
  simp [crewShareOk, Cents, this]

/-- Source: DL 203/1998 [corpo] art. 9 n.º 1 (vigor 1998-07-31). Special compensation is due when the vessel or cargo threatened the environment and no salvage reward was earned; expenses are personnel and material incl. depreciation (n.º 2). -/
def specialCompensationDue (environmentalThreat earnedReward : Bool) : Bool :=
  environmentalThreat && !earnedReward

/-- Source: DL 203/1998 [corpo] art. 9 n.º 1 (vigor 1998-07-31). Award allowed: expenses + 30 %; with particular difficulty the court may raise it up to twice the expenses (n.º 3). -/
def specialCompensationOk (expenses award : Cents) (particularDifficulty : Bool) : Bool :=
  if particularDifficulty then decide (13 * expenses ≤ 10 * award) && decide (award ≤ 2 * expenses)
  else 10 * award == 13 * expenses

theorem special_compensation_never_below_130 (e a : Int) (d : Bool) (h : specialCompensationOk e a d = true) :
    13 * e ≤ 10 * a := by
  cases d <;> simp [specialCompensationOk] at h <;> unfold Cents at h <;> omega

/-- Source: DL 203/1998 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The salvor may claim from the State once 60 days from the (judicial or extrajudicial) interpellation have passed without payment. -/
def mayClaimFromState (interpellation today : Date) (paid : Bool) : Bool :=
  !paid && decide (interpellation.addDays 60 < today)

/-- Source: DL 203/1998 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The subrogated State may act against the debtor within two years of the subrogation. -/
def stateRecourseInTime (subrogation today : Date) : Bool := decide (today ≤ addYears subrogation 2)

/-- Who sues under art. 13. -/
inductive SalvageClaimant | salvor | masterForCrew | crewJointly
  deriving DecidableEq, Repr

/-- Last day for each claimant: salvor 2 years from end or interruption of operations; master (for
himself and the crew) the following year (n.º 2-3); crew jointly the next six months (n.º 3).
Source: DL 203/1998 [corpo] art. 13 n.ºs 1 to 3 (vigor 1900-01-01). -/
def claimLastDay (operationsEnded : Date) (c : SalvageClaimant) : Date :=
  let salvor := passaFimEmJuizo (addYears operationsEnded 2)
  let master := passaFimEmJuizo (addYears salvor 1)
  match c with
  | .salvor => salvor
  | .masterForCrew => master
  | .crewJointly => passaFimEmJuizo (addMonths master 6)

/-- The two years end on 1 August 2025, in the judicial holidays. The year of the master starts on
1 September, when the court opens. -/
example : [.salvor, .masterForCrew, .crewJointly].map (claimLastDay ⟨2023, 8, 1⟩) =
    [⟨2025, 9, 1⟩, ⟨2026, 9, 1⟩, ⟨2027, 3, 1⟩] := by decide +kernel

/-- Source: DL 203/1998 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The master or crew may sue only after the earlier claimant's period ran out without a claim, and within their own period. -/
def claimInTime (operationsEnded today : Date) (salvorClaimed masterClaimed : Bool) : SalvageClaimant → Bool
  | .salvor => decide (today ≤ claimLastDay operationsEnded .salvor)
  | .masterForCrew => !salvorClaimed && decide (claimLastDay operationsEnded .salvor < today)
      && decide (today ≤ claimLastDay operationsEnded .masterForCrew)
  | .crewJointly => !salvorClaimed && !masterClaimed && decide (claimLastDay operationsEnded .masterForCrew < today)
      && decide (today ≤ claimLastDay operationsEnded .crewJointly)

/-- Source: DL 203/1998 [corpo] art. 18 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 30

theorem entry_into_force : entryIntoForce ⟨1998, 7, 10⟩ = ⟨1998, 8, 9⟩ := by decide

/-! ## DL 86/2000 — passport database -/

/-- Source: DL 86/2000 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Direct searches (or attempts) are logged and the log kept for at least five years. -/
def searchLogRetentionOk (search deletion : Option Date) : Bool :=
  match search, deletion with
  | some _, none => true
  | some s, some d => decide (addYears s 5 ≤ d)
  | none, _ => true

end Law.Acts.Varios.P1948
