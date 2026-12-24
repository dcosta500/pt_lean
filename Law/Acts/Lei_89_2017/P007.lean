import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 89/2017 (Regime Jurídico do Registo Central do Beneficiário Efetivo, RCBE) — batch 007

## Articles formalized
* context `decreto`: arts. 5, 6 n.º 1, 23, 25;
* context `anexo` (Regime Jurídico do RCBE): arts. 4, 12, 13, 14, 15, 19, 20, 21, 24-A, 26, 34.
Nothing triaged.

## Modelling choices and readings
* Relative periods ("no prazo de N dias a contar de X") are modelled on day numbers
  (`Date.toDays`): the trigger day `t` is not counted, the days are calendar days, and the last day,
  `lastDay t N`, is `t + N` passed from a Sunday or holiday to the next working day (Código Civil,
  art. 279 e)). The statute sets no counting rule. Other readings: working days; or the rule of the
  registries (Código do Registo Predial, art. 155 n.º 3), by which the end passes from a Saturday
  too. The 15 days of decreto art. 5 n.º 2 are kept as 15; other reading (Código Civil, art. 279
  d)): two weeks. A failure exists only after the last day.
* Decreto arts. 23 and 25: the publication date 2017-08-21 is the one printed in the DB header of
  the act ("Série I de 2017-08-21"). "90 dias, a contar do dia seguinte ao da publicação" is read
  as: the day after publication is day 1, so the last day is publication + 90; "90 dias após a
  data da sua publicação" as publication + 90. Both give 2017-11-19, a Sunday: the entry into
  force stays on it, and the regulation, an act, may still be published on the 20th
  (`regulation_deadline_after_entry_into_force`). The alternative reading that counts the day
  after as day 0 gives the same day (`regulation_readings_agree`).
  Art. 25's "sem prejuízo do disposto no artigo 22.º" is not modelled (art. 22 defers the first declaration to a
  portaria date, not in the DB text of this batch).
* Decreto art. 5: whether the failure is "injustificado" is a `Bool` input; "pode" in n.º 3 and "permite" in n.º 4 are
  permissions, so the functions say whether the company *may* notify / amortize, never that it must. The amortization
  itself follows CSC arts. 232 and 347, not encoded here.
* Decreto art. 6 n.º 1: coima frame 1 000 € to 50 000 € (cents). N.º 2 only points to the regimes of Lei 83/2017 and
  of the RGCO, whose rules are not restated.
* Anexo art. 4 h): the condominium exclusion: global patrimonial value ≤ 2 000 000 €, or, if above, no holder (single,
  co-holders, or beneficial owners under Lei 83/2017) with a permilagem above 50 %. The largest such share is an input
  in milli-percent (`Rate`); who counts as a beneficial owner under Lei 83/2017 is left to the caller.
* Anexo art. 13 n.º 3: "antes do estabelecimento da relação de negócio" — the declaration day must be strictly before
  the business day, unless prior compliance is proven to the obliged entity. N.º 1 likewise ("antes da prestação").
* Anexo art. 15: the annual confirmation is due by 31 December of each year; n.º 2 (confirmation with the IES) is an
  optional route and not modelled separately. N.º 3: dispensed iff there was an earlier update in the same civil year
  and no fact requiring an alteration occurred afterwards. The date passes from a Sunday or holiday
  to the next working day (Código Civil, art. 279 e), `passaFim`).
* Anexo arts. 19–21, 24-A, 34: retention periods ("cinco anos", "18 meses", "10 anos") as year/month counts from the
  stated trigger; the access rules as Boolean predicates over the listed data items.

## Notes (not findings)
* `annual_confirmation_squeezes_art14`: a fact occurring in December after an earlier update in the same year removes
  the art. 15 n.º 3 dispensation, so the confirmation of "exatidão ... e atualidade" due by 31 December cannot be truthful
  without the update, while art. 14 n.º 1 allows up to 30 days (into January). The texts can be read together (the
  confirmation may be given with the update), so this is recorded as an interaction, not an error.
* `late_notice_can_overrun_rcbe_deadline`: under decreto art. 5 n.º 3 the company may notify only
  after the 15 days of n.º 2, and the partner then has 10 days; a notice sent after day 20 can
  give the partner a deadline beyond the 30 days that anexo art. 14 n.º 1 gives the entity to
  update the RCBE. The company's RCBE duty is its own, so this is a practical tension.
* Decreto art. 5 n.º 4 attaches amortization only to the "sócio": persons in art. 4 n.º 1 b) and c) who are not partners
  face no consequence under this article (design choice, noted).

## Findings
None.

## Left out
Anexo art. 14 n.º 2 (protocol for automatic updates), arts. 19 n.º 3 and 5, 20 n.ºs 2–4, 21 n.ºs 2–4, 26 n.ºs 3–4,
art. 13 n.º 5 and decreto art. 6 n.º 2: procedural or pure references to portarias / other acts, with no decidable
condition.
-/

namespace Law.Acts.Lei_89_2017.P007

open Law
open Law.Prazos (passaFim calendario ccOpen roll roll_ge roll_mono)

/-! ## Calendar helpers -/

/-- Last day of a period of `n` days whose trigger is day `t` (trigger day not counted), passed from
a Sunday or holiday to the next working day. -/
def lastDay (t n : Nat) : Nat := roll (ccOpen calendario) (t + n)

/-- An act on day `a` is on time for a period of `n` days from day `t`. -/
def onTime (t n a : Nat) : Bool := decide (a ≤ lastDay t n)

/-- Same month and day `n` years later (last day of the month if that day does not exist). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Decreto art. 5 — Obrigação de informação -/

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 2 (vigor 2020-09-01). A person listed in art. 4 n.º 1 must update the
information given to the company within 15 days of the alteration. -/
def partnerUpdatePeriod : Nat := 15

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 2 (vigor 2020-09-01). The update on day `upd` of an alteration on day
`alt` is on time. -/
def partnerUpdateOnTime (alt upd : Nat) : Bool := onTime alt partnerUpdatePeriod upd

/-- Fifteen days from 31 October 2026 end on Sunday, 15 November: Monday the 16th is in time. -/
example : ([⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩] : List Date).map (fun d =>
    partnerUpdateOnTime (⟨2026, 10, 31⟩ : Date).toDays d.toDays) = [true, false] := by
  decide +kernel

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 3 (vigor 2020-09-01). Period given by the company's notification. -/
def notifiedUpdatePeriod : Nat := 10

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 3 (vigor 2020-09-01). The company may notify on day `notice` when it knows
of the alteration and the 15-day period of n.º 2 has elapsed (the person not having updated). -/
def mayNotify (companyKnows updatedInTime : Bool) (alt notice : Nat) : Bool :=
  companyKnows && !updatedInTime && decide (lastDay alt partnerUpdatePeriod < notice)

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 3 (vigor 2020-09-01). Deadline for the notified person: 10 days from the
notification. -/
def notifiedDeadline (notice : Nat) : Nat := lastDay notice notifiedUpdatePeriod

/-- Source: Lei 89/2017 [decreto] art. 5 n.º 4 (vigor 2020-09-01). Amortization of the shares is permitted (under CSC
arts. 232 and 347) when the person is a partner ("sócio"), a valid notification under n.º 3 was made, the person did
not comply within the notified period, and the failure is unjustified. -/
def amortizationPermitted (isPartner validNotice compliedInTime justified : Bool) : Bool :=
  isPartner && validNotice && !compliedInTime && !justified

/-- A valid notification can never come before day 16 after the alteration, so the notified deadline is at least
day 26. -/
theorem notified_deadline_ge (k a : Bool) (alt notice : Nat) (h : mayNotify k a alt notice = true) :
    alt + 26 ≤ notifiedDeadline notice := by
  simp only [mayNotify, Bool.and_eq_true, decide_eq_true_eq] at h
  have h15 : alt + 15 ≤ lastDay alt partnerUpdatePeriod := roll_ge _ _
  have h10 : notice + 10 ≤ notifiedDeadline notice := roll_ge _ _
  omega

/-- Non-partners in art. 4 n.º 1 b)/c) never face amortization under n.º 4. -/
theorem no_amortization_non_partner (v c j : Bool) : amortizationPermitted false v c j = false := by
  simp [amortizationPermitted]

/-! ## Decreto art. 6 — coima -/

/-- Source: Lei 89/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Coima frame for the company's failure to keep an
updated register of the beneficial-owner identification data: 1 000 € to 50 000 € (cents). -/
def coimaMin : Cents := 100000
/-- Source: Lei 89/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Upper bound of the coima. -/
def coimaMax : Cents := 5000000

/-- Source: Lei 89/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A concrete coima lies within the frame. -/
def coimaWithinFrame (c : Cents) : Bool := decide (coimaMin ≤ c ∧ c ≤ coimaMax)

/-! ## Decreto arts. 23 and 25 — regulation deadline and entry into force -/

/-- Publication date of Lei 89/2017 (DB header: Diário da República n.º 160/2017, Série I de 2017-08-21). -/
def publication : Date := ⟨2017, 8, 21⟩

/-- Source: Lei 89/2017 [decreto] art. 23 (vigor 1900-01-01). The regulation of the RCBE regime is published within 90
days counted from the day after publication (day after = day 1). -/
def regulationDeadline : Date := passaFim (Date.addDays (Date.addDays publication 1) 89)

/-- Source: Lei 89/2017 [decreto] art. 23 (vigor 1900-01-01). Alternative reading: the day after publication is day 0. -/
def regulationDeadlineAlt : Date := passaFim (Date.addDays (Date.addDays publication 1) 90)

/-- Source: Lei 89/2017 [decreto] art. 25 (vigor 1900-01-01). The law enters into force 90 days after publication
(without prejudice to art. 22). -/
def entryIntoForce : Date := Date.addDays publication 90

/-- The 90th day, 19 November 2017, is a Sunday. -/
theorem regulation_deadline_after_entry_into_force :
    entryIntoForce = ⟨2017, 11, 19⟩ ∧ regulationDeadline = ⟨2017, 11, 20⟩ := by decide +kernel

theorem regulation_readings_agree : regulationDeadlineAlt = regulationDeadline := by decide +kernel

/-! ## Anexo art. 4 — exclusions -/

/-- Kinds of entity listed in anexo art. 4 a)–j) (plus `other`). -/
inductive EntityKind
  | diplomaticOrIntlBody      -- a)
  | publicAdministration      -- b)
  | independentAdminEntity    -- c)
  | bancoPortugalOrERC        -- d)
  | professionalOrder         -- e)
  | listedCompany             -- f) (with EU-consistent disclosure requirements)
  | consortiumOrACE           -- g)
  | condominium               -- h)
  | insolventEstate           -- i)
  | inheritance               -- j) jacente or indivisa
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 4 h) (vigor 2025-11-01). Value ceiling for the condominium exclusion: 2 000 000 €. -/
def condoValueCeiling : Cents := 200000000

/-- Source: Lei 89/2017 [anexo] art. 4 h) (vigor 2025-11-01). Permilagem threshold: 50 % (milli-percent). -/
def condoShareThreshold : Rate := 50000

/-- Source: Lei 89/2017 [anexo] art. 4 h) (vigor 2025-11-01). A condominium is excluded if its global patrimonial value
does not exceed 2 000 000 €, or, exceeding it, no single holder / co-holders / beneficial owner(s) hold a permilagem
above 50 %. -/
def condoExcluded (value : Cents) (largestShare : Rate) : Bool :=
  decide (value ≤ condoValueCeiling) || decide (largestShare ≤ condoShareThreshold)

/-- Source: Lei 89/2017 [anexo] art. 4 (vigor 2025-11-01). Exclusion from the RCBE regime. For listed companies (f)
the disclosure-requirement condition is an input; for condominiums (h) the value/share test applies. -/
def excluded (k : EntityKind) (listedWithAdequateDisclosure : Bool) (condoValue : Cents) (condoLargestShare : Rate) :
    Bool :=
  match k with
  | .listedCompany => listedWithAdequateDisclosure
  | .condominium => condoExcluded condoValue condoLargestShare
  | .other => false
  | _ => true

/-- A condominium is subject to the RCBE exactly when both thresholds are exceeded. -/
theorem condo_subject_iff (v : Cents) (s : Rate) :
    condoExcluded v s = false ↔ (200000000 < v ∧ 50000 < s) := by
  simp [condoExcluded, condoValueCeiling, condoShareThreshold]

/-! ## Anexo art. 12 — initial declaration -/

/-- Source: Lei 89/2017 [anexo] art. 12 n.º 1 (vigor 2020-09-01). Initial declaration within 30 days of the
registration of incorporation (entities subject to commercial registration) or of the first inscription in the FCPC
(others). -/
def initialDeclarationPeriod : Nat := 30

/-- Source: Lei 89/2017 [anexo] art. 12 n.º 1 (vigor 2020-09-01). Trigger day depends on commercial-registration
subjection; the declaration on day `decl` is on time. -/
def initialDeclarationOnTime (subjectToCommercialRegistry : Bool) (incorporationRegistered firstFcpcInscription decl : Nat) :
    Bool :=
  let trigger := if subjectToCommercialRegistry then incorporationRegistered else firstFcpcInscription
  decide (trigger ≤ decl) && onTime trigger initialDeclarationPeriod decl

/-- Thirty days from 16 October 2026 end on Sunday, 15 November. -/
example : ([⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩] : List Date).map (fun d =>
    initialDeclarationOnTime true (⟨2026, 10, 16⟩ : Date).toDays 0 d.toDays) = [true, false] := by
  decide +kernel

/-- Source: Lei 89/2017 [anexo] art. 12 n.º 2 (vigor 2020-09-01). An originally excluded entity that becomes subject
declares as soon as possible and never later than 30 days from the fact that makes it subject. -/
def becameSubjectDeclarationOnTime (fact decl : Nat) : Bool := onTime fact 30 decl

/-! ## Anexo art. 13 — trusts and similar arrangements -/

/-- Which alínea of art. 3 n.º 2 makes the trust-like arrangement subject. -/
inductive TrustTrigger
  | trusteeIsObligedEntity   -- art. 3 n.º 2 a)
  | nifAssigned              -- b)
  | businessRelation         -- c)
  | trusteeBusinessRelation  -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 13 n.ºs 1–3 (vigor 2020-09-01). Initial declaration on day `decl` is on time:
a) before the trustee services start (`event` = first service day); b) within 30 days of the NIF assignment (`event` =
NIF day); c)/d) before the business relation or occasional transaction (`event`), unless prior compliance is proven to
the obliged entity. -/
def trustDeclarationOnTime (k : TrustTrigger) (priorComplianceProven : Bool) (event decl : Nat) : Bool :=
  match k with
  | .trusteeIsObligedEntity => decide (decl < event)
  | .nifAssigned => decide (event ≤ decl) && onTime event 30 decl
  | .businessRelation | .trusteeBusinessRelation => priorComplianceProven || decide (decl < event)

/-- Source: Lei 89/2017 [anexo] art. 13 n.º 4 (vigor 2020-09-01). The obliged entity makes the business relation /
occasional transaction depend on the initial declaration; it must make the art. 26 communication when no proof of
compliance is presented within 10 days (counted from `request`). -/
def obligedEntityMustCommunicate (proofDay : Option Nat) (request today : Nat) : Bool :=
  match proofDay with
  | some p => decide (lastDay request 10 < p) && decide (lastDay request 10 < today)
  | none => decide (lastDay request 10 < today)

/-- Ten days from 5 November 2026 end on Sunday the 15th: on the 16th nothing is yet missing. -/
example : ([⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩] : List Date).map (fun d =>
    obligedEntityMustCommunicate none (⟨2026, 11, 5⟩ : Date).toDays d.toDays) = [false, true] := by
  decide +kernel

/-- Source: Lei 89/2017 [anexo] art. 13 n.º 4 (vigor 2020-09-01). The obliged entity may proceed only once the
initial declaration has been made. -/
def mayEstablishRelation (initialDeclarationMade : Bool) : Bool := initialDeclarationMade

/-! ## Anexo art. 14 — updates -/

/-- Source: Lei 89/2017 [anexo] art. 14 n.º 1 (vigor 2020-09-01). Update period: 30 days from the fact. -/
def updatePeriod : Nat := 30

/-- Source: Lei 89/2017 [anexo] art. 14 n.ºs 1 and 4 (vigor 2020-09-01). The update on day `upd` of a fact on day
`fact` is on time; foreign entities performing occasional acts in Portugal are outside n.º 1 and must declare at each
act instead (`declaredAtAct`). -/
def updateOnTime (foreignOccasional declaredAtAct : Bool) (fact upd : Nat) : Bool :=
  if foreignOccasional then declaredAtAct else onTime fact updatePeriod upd

/-- Source: Lei 89/2017 [anexo] art. 14 n.º 3 (vigor 2020-09-01). Voluntary extinction or dissolution only after the
RCBE information has been updated or confirmed as current. -/
def mayDissolveVoluntarily (updated confirmedCurrent : Bool) : Bool := updated || confirmedCurrent

/-- A company notice sent up to day `alt + 20` gives the partner a deadline within the entity's
30-day RCBE update period. -/
theorem notice_by_day_20_within_rcbe_deadline (alt k : Nat) (h : k ≤ 20) :
    notifiedDeadline (alt + k) ≤ lastDay alt updatePeriod := by
  refine roll_mono _ ?_
  simp only [notifiedUpdatePeriod, updatePeriod]
  omega

/-- Practical tension with decreto art. 5: a notice sent on day 21 can overrun it. For a fact of 1
October 2026 the RCBE period ends on 31 October and the partner's on 2 November. -/
theorem late_notice_can_overrun_rcbe_deadline :
    lastDay (⟨2026, 10, 1⟩ : Date).toDays updatePeriod <
      notifiedDeadline ((⟨2026, 10, 1⟩ : Date).toDays + 21) := by
  decide +kernel

/-! ## Anexo art. 15 — annual confirmation -/

/-- Source: Lei 89/2017 [anexo] art. 15 n.º 1 (vigor 2020-09-01). Annual confirmation due by 31 December. -/
def annualDeadline (year : Nat) : Date := passaFim ⟨year, 12, 31⟩

/-- Source: Lei 89/2017 [anexo] art. 15 n.º 3 (vigor 2020-09-01). The annual confirmation is dispensed when the entity
updated earlier in the same civil year and no alteration-triggering fact has occurred since. -/
def annualDispensed (updatedEarlierThisYear factSinceUpdate : Bool) : Bool :=
  updatedEarlierThisYear && !factSinceUpdate

/-- Source: Lei 89/2017 [anexo] art. 15 n.ºs 1 and 3 (vigor 2020-09-01). Compliance for `year`: dispensed, or a
confirmation made from the start of that year to its last day, which may pass into January. In this
reading one confirmation on 2 January 2024 counts for 2023 and for 2024. -/
def annualComplies (year : Nat) (updatedEarlierThisYear factSinceUpdate : Bool) (confirmation : Option Date) : Bool :=
  annualDispensed updatedEarlierThisYear factSinceUpdate ||
    match confirmation with
    | some c => decide (⟨year, 1, 1⟩ ≤ c) && decide (c ≤ annualDeadline year)
    | none => false

/-- 31 December 2023 is a Sunday. -/
example : [⟨2024, 1, 2⟩, ⟨2024, 1, 3⟩].map (annualComplies 2023 false false <| some ·) =
    [true, false] := by
  decide +kernel

/-- A December fact (here from 2 December 2025 on) after an earlier update removes the dispensation, while the art. 14
deadline for that fact falls in January of the next year, after the 31 December confirmation deadline. -/
theorem annual_confirmation_squeezes_art14 :
    annualDispensed true true = false ∧
    ∀ d : Fin 30, annualDeadline 2025 < Date.addDays ⟨2025, 12, d.val + 2⟩ updatePeriod := by
  refine ⟨rfl, ?_⟩
  decide +kernel

/-! ## Anexo art. 19 — public information -/

/-- Data items about a beneficial owner. -/
inductive OwnerItem
  | name | birthDay | birthMonth | birthYear | nationality | countryOfResidence | economicInterest
  | address | idDocument | taxNumber
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 19 n.º 1 b) (vigor 2025-11-01). Items of a beneficial owner made available on the
website: name, month and year of birth, nationality, country of residence and economic interest. -/
def ownerItemPublic : OwnerItem → Bool
  | .name | .birthMonth | .birthYear | .nationality | .countryOfResidence | .economicInterest => true
  | _ => false

/-- Source: Lei 89/2017 [anexo] art. 19 n.º 1 (vigor 2025-11-01). Access through the website only for whoever
demonstrates a legitimate interest, and only to the listed items. -/
def publicAccess (legitimateInterest : Bool) (i : OwnerItem) : Bool := legitimateInterest && ownerItemPublic i

/-- Source: Lei 89/2017 [anexo] art. 19 n.º 4 (vigor 2025-11-01). Access logs (including the legitimate interest
invoked) are kept for five years. -/
def publicAccessLogRetentionYears : Nat := 5

/-- The exact birth day of a beneficial owner is never available to the public. -/
theorem birth_day_never_public (b : Bool) : publicAccess b .birthDay = false := by
  simp [publicAccess, ownerItemPublic]

/-! ## Anexo art. 20 — obliged entities -/

/-- Data items about the declarant. -/
inductive DeclarantItem | name | capacity | other
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 20 n.º 1 (vigor 2025-11-01). Obliged entities access the information of arts. 8
to 10, but of the declarant only the name and the capacity in which they act. -/
def obligedDeclarantAccess : DeclarantItem → Bool
  | .name | .capacity => true
  | .other => false

/-- Source: Lei 89/2017 [anexo] art. 20 n.º 5 (vigor 2025-11-01). An obliged entity whose activity is limited in a
way that makes it lose that status loses access, except access through the code supplied by the subject entity. -/
def obligedEntityHasAccess (lostStatusByLimitation viaAccessCode : Bool) : Bool :=
  viaAccessCode || !lostStatusByLimitation

/-- Source: Lei 89/2017 [anexo] art. 20 n.º 6 (vigor 2025-11-01). Access logs kept for five years. -/
def obligedAccessLogRetentionYears : Nat := 5

/-- Source: Lei 89/2017 [anexo] art. 20 n.º 7 (vigor 2025-11-01). Reports of random legality checks are kept for 18
months and must then be erased: on month `m` after the report, keep iff `m ≤ 18`, erase iff `m > 18`. -/
def checkReportMustBeErased (monthsSinceReport : Nat) : Bool := decide (18 < monthsSinceReport)

/-! ## Anexo art. 21 — competent authorities -/

/-- Who accesses the RCBE. -/
inductive Accessor | publicWithInterest | obligedEntity | competentAuthority
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 21 n.º 1 (vigor 2025-11-01). Judicial, police and sectoral authorities under Lei
83/2017 and the AT access all RCBE information, including the art. 20 n.º 6 audit data, within their AML/CFT
attributions. -/
def authorityFullAccess (withinAmlAttributions : Bool) : Bool := withinAmlAttributions

/-- Source: Lei 89/2017 [anexo] arts. 19 n.º 1 b), 20 n.º 1, 21 n.º 1 (vigor 2025-11-01). Whether an accessor sees the
declarant's data item (`false` for the public: art. 19 lists no declarant data). -/
def seesDeclarantItem (a : Accessor) (inScope : Bool) (i : DeclarantItem) : Bool :=
  match a with
  | .publicWithInterest => false
  | .obligedEntity => obligedDeclarantAccess i
  | .competentAuthority => authorityFullAccess inScope

/-- Source: Lei 89/2017 [anexo] art. 21 n.º 5 (vigor 2025-11-01). Authority access logs kept for five years. -/
def authorityAccessLogRetentionYears : Nat := 5

/-- Access to declarant data is nested: public ⊆ obliged entities ⊆ authorities (acting within scope). -/
theorem declarant_access_nested (i : DeclarantItem) :
    (seesDeclarantItem .publicWithInterest true i = true → seesDeclarantItem .obligedEntity true i = true) ∧
    (seesDeclarantItem .obligedEntity true i = true → seesDeclarantItem .competentAuthority true i = true) := by
  cases i <;> decide

/-! ## Anexo art. 24-A — EU interconnection -/

/-- Source: Lei 89/2017 [anexo] art. 24-A n.º 2 (vigor 2020-09-01). Information stays available through the European
Central Platform for 10 years after the entity's removal from the RCBE, for any cause. -/
def euAvailableUntil (removal : Date) : Date := addYears removal 10

/-- Source: Lei 89/2017 [anexo] art. 24-A n.ºs 1–2 (vigor 2020-09-01). Available on date `t` iff the entity is still
in the RCBE or `t` is not after 10 years from its removal. -/
def euAvailable (removal : Option Date) (t : Date) : Bool :=
  match removal with
  | none => true
  | some r => decide (t ≤ euAvailableUntil r)

/-! ## Anexo art. 26 — communication of discrepancies -/

/-- Who communicates a discrepancy. -/
inductive Reporter
  | subjectEntity        -- a)
  | listedOwner          -- b)
  | authority            -- c) criminal investigation, supervision, UIF, AT
  | obligedEntity        -- d)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 89/2017 [anexo] art. 26 n.º 1 (vigor 2020-09-01). Persons with the duty to communicate an omission,
inaccuracy, discrepancy or out-of-date item: a) the entity itself, only when the declaration was made by someone without
standing or powers of representation; b) persons listed as beneficial owners; c) the listed authorities; d) obliged
entities, when detected in their preventive duties. -/
def mustCommunicate (r : Reporter) (declarantLackedPowers detectedInPreventiveDuties : Bool) : Bool :=
  match r with
  | .subjectEntity => declarantLackedPowers
  | .listedOwner | .authority => true
  | .obligedEntity => detectedInPreventiveDuties
  | .other => false

/-- Source: Lei 89/2017 [anexo] art. 26 n.º 2 (vigor 2020-09-01). When the communication is not by the subject entity,
the RCBE manager notifies it, and it has 10 days from the notification to rectify or justify. -/
def notificationRequired (r : Reporter) : Bool := r != .subjectEntity

/-- Source: Lei 89/2017 [anexo] art. 26 n.º 2 (vigor 2020-09-01). Rectification or justification on day `resp` of a
notification on day `notif` is on time. -/
def rectificationOnTime (notif resp : Nat) : Bool := onTime notif 10 resp

/-! ## Anexo art. 34 — data retention -/

/-- Source: Lei 89/2017 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Personal data may be kept until 10 years after the
cancellation of the registration, or longer while investigation or judicial proceedings are pending. -/
def mayKeepAfterCancellation (cancellation t : Date) (proceedingsPending : Bool) : Bool :=
  proceedingsPending || decide (t ≤ addYears cancellation 10)

/-- Source: Lei 89/2017 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Loss of beneficial-owner status sends the data to the
historical archive, kept until 10 years after the updating declaration (without prejudice to n.º 1). -/
def mayKeepArchived (updateDeclaration t : Date) (proceedingsPending : Bool) : Bool :=
  proceedingsPending || decide (t ≤ addYears updateDeclaration 10)

/-- Removal from the RCBE and cancellation on the same date: the EU platform availability (art. 24-A) and the national
retention limit (art. 34 n.º 1) end on the same day. -/
theorem eu_and_retention_align (d : Date) (t : Date) :
    euAvailable (some d) t = mayKeepAfterCancellation d t false := by
  simp [euAvailable, mayKeepAfterCancellation, euAvailableUntil]

end Law.Acts.Lei_89_2017.P007
