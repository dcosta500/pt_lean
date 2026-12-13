import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 41/2024, anexo (imposto complementar, Pillar Two) — batch 005

## Formalized
Art. 44 (initial phase of international activity: reduction to zero of the IIR and UTPR tax, the five-year windows, the
initial-phase test), art. 45 (who must file which declaration, the exemption for central filing and its revival, the
designated local entity, liquidation and insolvency, the qualified agreement), art. 46 (the filing deadlines), art. 47
(liquidation: who, in EUR at the December average rate, when the AT steps in, eight years of caducity, compensatory
interest), art. 48 (payment, deadlines, subsidiary liability, recourse, default interest), art. 50 (reclamação and
impugnação), art. 51 (coimas and the waiver of n.º 3).

## Modelling choices
* Money is in cents (`Cents`). Dates are `Law.Date`; "N meses" are counted with `Law.Prazos.addMonths` (same day of the
  month, or the last day of a shorter month). The statute says that the deadlines of art. 46 end whether or not the last
  day is a working day, so there is no roll to the next working day.
* The IIR / UTPR top-up amounts, the exercise (fiscal year) dates, the entities and their jurisdictions are inputs. Whether
  the tax is that of art. 5 n.º 1 a) ii) or c) ii) is a `Bool` input (`taxIsParentIIR`), as is whether the group was
  "logo abrangido" when the regime took effect (`coveredAtEntry`).
* The five-year window (art. 44) is closed on both sides: a fiscal year counts if it ends on or after the start of the
  window and on or before the same date five years later. This reading is forced by n.º 4 a): the period "inicia-se em
  31 de dezembro de 2023", so a calendar year 2028 (ending 31 December 2028) must still be inside it.
* The "jurisdição de referência" is passed as an input and checked against the first exercise (`isReferenceJurisdiction`).
  When two jurisdictions tie for the largest assets the text does not say which is the reference; the check accepts either.
* Exchange rate (art. 47 n.º 2): the statute says "média das taxas de câmbio" of December of the previous calendar year; the
  rates are given in millionths of EUR per unit of foreign currency, the average is exact (sum / count) and the final
  division rounds down, since the text gives no rule of rounding.
* Art. 51 n.º 1: "acrescida de 5 % por cada dia de atraso" does not say 5 % of what. The main definition takes 5 % of the
  coima applied (a base inside the frame); the other reading (5 % of the minimum, `coimaLateAlt`) is also defined and
  `late_readings_differ` shows exactly when they differ. Amounts of this coima are in hundredths of a cent.
* Art. 51 n.º 3: "ou" is read as separating two alternatives: (good faith, plausible interpretation and adequate measures)
  or (no reduction of the complementary tax).

## Findings
None. The ambiguity of the 5 % base in art. 51 n.º 1 is reported as a reading, not as a defect.

## Left out
Art. 45 n.ºs 4 to 7, 10 and 11 (form of the declarations, the content of the
information return, the duty to obtain information from the parent, confidentiality) have no decidable condition; art. 46
n.º 4 (reference to CPPT art. 59 n.º 3) and art. 47 n.º 3 a) as to the amount that the AT liquidates under a) (the text does not say whether the whole tax or the
difference). The rates of the LGT (interest, arts. 35, 43, 44) and the CPPT rules referred to are not in this batch.
-/

namespace Law.Acts.Lei_41_2024.P005

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Int := 100 * x

/-! ## Article 44 -/

/-- A constituent entity of the group: the jurisdiction where it is located (a code) and the net book value of its
tangible assets. -/
structure Entity where
  jur : Nat
  nbv : Cents
  deriving Repr

/-- Sum of the net book value of the tangible assets of all constituent entities located in jurisdiction `j`
("a soma do valor contabilístico líquido de todos os ativos tangíveis de todas as entidades constituintes desse mesmo grupo
localizadas nessa jurisdição"). -/
def jurisdictionAssets (es : List Entity) (j : Nat) : Cents :=
  ((es.filter (fun e => e.jur == j)).map (·.nbv)).foldl (· + ·) 0

/-- Number of distinct jurisdictions in which constituent entities are located. -/
def jurisdictionCount (es : List Entity) : Nat := (es.map (·.jur)).eraseDups.length

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 3 b) (vigor 1900-01-01). Net book value of the tangible assets of all
constituent entities except those located in the reference jurisdiction. -/
def assetsOutside (es : List Entity) (ref : Nat) : Cents :=
  ((es.filter (fun e => e.jur != ref)).map (·.nbv)).foldl (· + ·) 0

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 3 b) (vigor 1900-01-01). `ref` is the "jurisdição de referência": a
jurisdiction of the first exercise in which the group is in scope, with the largest total of tangible assets. -/
def isReferenceJurisdiction (first : List Entity) (ref : Nat) : Bool :=
  first.any (·.jur == ref) &&
    first.all (fun e => decide (jurisdictionAssets first e.jur ≤ jurisdictionAssets first ref))

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 3 b) (vigor 1900-01-01). The cap: 50 000 000 EUR ("não for superior a"). -/
def initialPhaseAssetCap : Cents := eur 50000000

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 3 (vigor 1900-01-01). The group is in the initial phase of its international
activity in an exercise if its constituent entities (`cur`, those of that exercise) are located in no more than six
jurisdictions and the tangible assets outside the reference jurisdiction (fixed by the `first` exercise) do not exceed
50 000 000 EUR. -/
def initialPhase (first cur : List Entity) (ref : Nat) : Bool :=
  isReferenceJurisdiction first ref && decide (jurisdictionCount cur ≤ 6) &&
    decide (assetsOutside cur ref ≤ initialPhaseAssetCap)

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 1 a) (vigor 1900-01-01). A fiscal year ending on `e` is inside the five years
that start on `start`: it ends on or after `start` and on or before `start` plus five years. -/
def withinFiveYears (start e : Date) : Bool := decide (start ≤ e) && decide (e ≤ addMonths start 60)

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 4 a) (vigor 1900-01-01). Start of the five years of n.º 1 a) for a group of
multinationals: the start of the first exercise in scope (`scopeStart`), or 31 December 2023 for groups "logo abrangidos"
when the regime took effect. -/
def iirPeriodStart (scopeStart : Date) (coveredAtEntry : Bool) : Date :=
  if coveredAtEntry then ⟨2023, 12, 31⟩ else scopeStart

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 4 b) (vigor 1900-01-01). Start of the five years of n.º 2 (UTPR): 31 December
2024 for groups covered at entry; by n.º 7 also for groups that come into scope after the regime took effect but before arts.
8 to 10 did (`lateEntrantBeforeArts8to10`); otherwise the start of the first exercise in scope. -/
def utprPeriodStart (scopeStart : Date) (coveredAtEntry lateEntrantBeforeArts8to10 : Bool) : Date :=
  if coveredAtEntry || lateEntrantBeforeArts8to10 then ⟨2024, 12, 31⟩ else scopeStart

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 5 (vigor 1900-01-01). Start of the five years of n.º 1 b) for a large national
group: 31 December 2023 if covered at entry, else the start of the first exercise in scope. -/
def domesticPeriodStart (scopeStart : Date) (coveredAtEntry : Bool) : Date :=
  if coveredAtEntry then ⟨2023, 12, 31⟩ else scopeStart

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 1 a) (vigor 1900-01-01). The IIR tax of a multinational group's ultimate or
intermediate parent (`taxIsParentIIR`: art. 5 n.º 1 a) ii) or c) ii)) is reduced to zero for an exercise that ends inside the
five years and in which the group is in the initial phase. -/
def iirReliefMne (taxIsParentIIR : Bool) (start e : Date) (inInitialPhase : Bool) : Bool :=
  taxIsParentIIR && withinFiveYears start e && inInitialPhase

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 1 b) (vigor 1900-01-01). The same tax of a large national group is reduced to
zero for every exercise that ends inside its five years (no initial-phase test). -/
def iirReliefDomestic (taxIsParentIIR : Bool) (start e : Date) : Bool :=
  taxIsParentIIR && withinFiveYears start e

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 2 (vigor 1900-01-01). The whole UTPR tax of the group is reduced to zero, when
the ultimate parent is not located in Portugal, for an exercise that ends inside the UTPR five years and in which the group is
in the initial phase. -/
def utprRelief (upeInPortugal : Bool) (start e : Date) (inInitialPhase : Bool) : Bool :=
  !upeInPortugal && withinFiveYears start e && inInitialPhase

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 1 (vigor 1900-01-01). The tax that remains: zero if the relief applies,
otherwise the amount. -/
def afterRelief (relief : Bool) (amount : Cents) : Cents := if relief then 0 else amount

/-- Source: Lei 41/2024 [anexo] art. 44 n.º 6 (vigor 1900-01-01). What the constituent entity in Portugal (or on its behalf
the designated local entity) declares: for a multinational group the start of the initial phase (the start of its five
years, n.º 4 a)); for a large national group the start of the first exercise in scope (not the 31 December 2023 of n.º 5). -/
def declaredStart (isLargeNationalGroup : Bool) (scopeStart : Date) (coveredAtEntry : Bool) : Date :=
  if isLargeNationalGroup then scopeStart else iirPeriodStart scopeStart coveredAtEntry

/-- The IIR window and the UTPR window of a group covered at entry are one year apart: an exercise ending on
2029-06-30 is inside only the UTPR window, one ending on 2024-06-30 only inside the IIR window, one ending on 2026-06-30
inside both, and one ending on 2030-01-01 inside neither. -/
theorem windows_shifted_for_groups_covered_at_entry :
    let s := ⟨2024, 1, 1⟩
    let i := iirPeriodStart s true
    let u := utprPeriodStart s true false
    (withinFiveYears i ⟨2029, 6, 30⟩ = false ∧ withinFiveYears u ⟨2029, 6, 30⟩ = true) ∧
    (withinFiveYears i ⟨2024, 6, 30⟩ = true ∧ withinFiveYears u ⟨2024, 6, 30⟩ = false) ∧
    (withinFiveYears i ⟨2026, 6, 30⟩ = true ∧ withinFiveYears u ⟨2026, 6, 30⟩ = true) ∧
    (withinFiveYears i ⟨2030, 1, 1⟩ = false ∧ withinFiveYears u ⟨2030, 1, 1⟩ = false) := by
  decide

/-- n.º 4 a): a calendar year 2028 (ending 31 December 2028) is the last one inside the IIR window of a group covered at
entry, and 2029 is outside it. -/
theorem iir_window_last_calendar_year :
    withinFiveYears (iirPeriodStart ⟨2024, 1, 1⟩ true) ⟨2028, 12, 31⟩ = true ∧
    withinFiveYears (iirPeriodStart ⟨2024, 1, 1⟩ true) ⟨2029, 12, 31⟩ = false := by
  decide

/-- The window is an interval: if an exercise ending on `e'` is inside it, so is every end between `start` and `e'`. -/
theorem withinFiveYears_down (start e e' : Date) (h1 : start ≤ e) (h2 : e ≤ e')
    (h : withinFiveYears start e' = true) : withinFiveYears start e = true := by
  simp only [withinFiveYears, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  refine ⟨h1, ?_⟩
  have h3 := h.2
  show _ ≤ _
  show Date.key _ ≤ Date.key _
  have h2' : e.key ≤ e'.key := h2
  have h3' : e'.key ≤ (addMonths start 60).key := h3
  omega

/-- The 50 000 000 EUR line is a cliff of one cent: outside the reference jurisdiction, exactly 50 000 000 EUR keeps the
group in the initial phase, one cent more takes it out; so does a seventh jurisdiction. -/
theorem initial_phase_cliffs :
    let first := [Entity.mk 1 (eur 100000000), Entity.mk 2 (eur 10000000)]
    initialPhase first [Entity.mk 1 (eur 100000000), Entity.mk 2 (eur 50000000)] 1 = true ∧
    initialPhase first [Entity.mk 1 (eur 100000000), Entity.mk 2 (eur 50000000 + 1), Entity.mk 3 1] 1 = false ∧
    initialPhase first [Entity.mk 1 0, Entity.mk 2 1, Entity.mk 3 1, Entity.mk 4 1, Entity.mk 5 1, Entity.mk 6 1] 1 = true ∧
    initialPhase first [Entity.mk 1 0, Entity.mk 2 1, Entity.mk 3 1, Entity.mk 4 1, Entity.mk 5 1, Entity.mk 6 1,
      Entity.mk 7 0] 1 = false := by
  decide

/-- Several entities in one jurisdiction count once towards the six jurisdictions. -/
theorem same_jurisdiction_counts_once :
    jurisdictionCount [Entity.mk 1 5, Entity.mk 1 7, Entity.mk 2 0] = 2 := by decide

/-- A reference jurisdiction must hold the largest assets of the first exercise. -/
theorem reference_must_be_largest :
    isReferenceJurisdiction [Entity.mk 1 10, Entity.mk 2 20] 2 = true ∧
    isReferenceJurisdiction [Entity.mk 1 10, Entity.mk 2 20] 1 = false ∧
    isReferenceJurisdiction [Entity.mk 1 10, Entity.mk 2 20] 3 = false := by decide

/-- A tie for the largest assets leaves two possible reference jurisdictions (the text is silent). -/
theorem reference_tie_ambiguous :
    isReferenceJurisdiction [Entity.mk 1 10, Entity.mk 2 10] 1 = true ∧
    isReferenceJurisdiction [Entity.mk 1 10, Entity.mk 2 10] 2 = true := by decide

/-- The UTPR relief never applies when the ultimate parent is in Portugal. -/
theorem utprRelief_false_if_upe_in_portugal (start e : Date) (b : Bool) :
    utprRelief true start e b = false := by simp [utprRelief]

/-- The large national group is relieved in every exercise inside the window, whatever its assets, while a
multinational also needs the initial-phase test: the relief of a multinational implies that of a national group with the
same dates. -/
theorem mne_relief_implies_domestic_relief (p : Bool) (start e : Date) (b : Bool) :
    iirReliefMne p start e b = true → iirReliefDomestic p start e = true := by
  cases p <;> cases b <;> simp [iirReliefMne, iirReliefDomestic]

/-! ## Article 45 -/

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 1 (vigor 2026-06-08). The three declarations of a constituent entity located in
Portugal: a) the declaration on the start of the initial phase and on the declaring entity, b) the information return,
c) the declaration of settlement. -/
inductive Decl where
  | start        -- art. 45 n.º 1 a)
  | infoReturn   -- art. 45 n.º 1 b)
  | settlement   -- art. 45 n.º 1 c)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 13 b) (vigor 2026-06-08). A "acordo qualificado entre autoridades competentes":
a bilateral or multilateral agreement (at least two competent authorities) that provides for the automatic exchange of annual
information returns on the complementary tax. -/
def isQualifiedAgreement (parties : Nat) (automaticExchangeOfReturns : Bool) : Bool :=
  decide (2 ≤ parties) && automaticExchangeOfReturns

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 13 a) (vigor 2026-06-08). A "entidade local designada": a constituent entity
located in Portugal, part of a multinational or large national group, designated by the other constituent entities in Portugal
(or there subject to the ICNQ-PT) to file the information return or the settlement declaration on their behalf. -/
def isDesignatedLocalEntity (locatedInPortugal partOfGroup designatedByTheOthers : Bool) : Bool :=
  locatedInPortugal && partOfGroup && designatedByTheOthers

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 2 (vigor 2026-06-08). The information return is not due in Portugal when the
a) declaration says that the group's return is filed centrally by the ultimate parent or the designated filing entity and
that entity is located in an EU Member State applying a qualified IIR, UTPR or domestic complementary tax for the exercise,
or in a jurisdiction with which a qualified agreement is in force for that exercise. -/
def centralFilingExempts (declaredCentral filerInEuStateWithQualifiedRules filerInAgreementJurisdiction : Bool) : Bool :=
  declaredCentral && (filerInEuStateWithQualifiedRules || filerInAgreementJurisdiction)

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 3 (vigor 2026-06-08). The elements of a centrally filed return are "missing" if,
three months after the date on which the notification of the missing exchange (art. 6.º-F n.º 5 of DL 61/2013) was received,
the AT still has not received them (`receivedOn = none` or received after that date). -/
def elementsMissing (notificationReceived : Date) (receivedOn : Option Date) : Bool :=
  match receivedOn with
  | none => true
  | some d => decide (addMonths notificationReceived 3 < d)

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 1 b), n.º 2 and n.º 3 (vigor 2026-06-08). A constituent entity in Portugal in scope
must file the information return unless central filing exempts it, and the exemption is lost (the entity is notified and
must file) when the elements of the centrally filed return are missing. -/
def mustFileInfoReturn (inScope exempt missingElements : Bool) : Bool :=
  inScope && (!exempt || missingElements)

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 3 (vigor 2026-06-08). The entity notified to file in that case: the designated
local entity if there is one, otherwise any of the constituent entities located in Portugal; it must file within three months
after the notification. -/
inductive Notified where
  | designatedLocalEntity
  | anyConstituentEntityInPortugal
  deriving DecidableEq, Repr

def notifiedEntity (hasDesignatedLocalEntity : Bool) : Notified :=
  if hasDesignatedLocalEntity then .designatedLocalEntity else .anyConstituentEntityInPortugal

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 3 (vigor 2026-06-08). Deadline of the notified entity: three months after the
notification. -/
def revivedReturnDeadline (notified : Date) : Date := addMonths notified 3

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 1 c) (vigor 2026-06-08). The settlement declaration is due only when the
entity determines a complementary tax that must be paid in Portugal for the exercise. -/
def mustFileSettlement (inScope taxPayableInPortugal : Bool) : Bool := inScope && taxPayableInPortugal

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 1 b) (vigor 2026-06-08). Those who may file the information return on behalf of the
constituent entity: the designated local entity, the ultimate parent located in Portugal, or the designated filing entity
located in Portugal. -/
inductive Filer where
  | entityItself
  | designatedLocalEntity
  | ultimateParent
  | designatedFilingEntity
  deriving DecidableEq, Repr

def mayFileInfoReturn (f : Filer) (locatedInPortugal : Bool) : Bool :=
  match f with
  | .entityItself => true
  | .designatedLocalEntity => true
  | .ultimateParent => locatedInPortugal
  | .designatedFilingEntity => locatedInPortugal

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 8 (vigor 2026-06-08). Who answers for the settlement declaration of `entity`: if
a designated local entity was indicated (`designated = some d`) and `entity` is one of the designating entities, it is `d`;
otherwise the entity itself. Entities are identified by a number. -/
def settlementDeclarant (designated : Option Nat) (designating : List Nat) (entity : Nat) : Nat :=
  match designated with
  | some d => if designating.contains entity then d else entity
  | none => entity

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 9 (vigor 2026-06-08). Who answers for a declaration obligation that arises after
the dissolution of an entity in liquidation: the liquidator, or the insolvency administrator if it is in insolvency. -/
inductive AfterDissolution where
  | entityItself
  | liquidatario
  | administradorDaInsolvencia
  deriving DecidableEq, Repr

def responsibleAfterDissolution (dissolved arisesAfterDissolution inInsolvency : Bool) : AfterDissolution :=
  if dissolved && arisesAfterDissolution then
    (if inInsolvency then .administradorDaInsolvencia else .liquidatario)
  else .entityItself

/-- Source: Lei 41/2024 [anexo] art. 45 n.º 12 (vigor 2026-06-08). When the ultimate parent is located in a Member State that
exercised the option of art. 50 n.º 1 of the Directive, the designated filing entity is itself subject to the duty of
n.º 1 b) provided a qualified agreement concluded by the Portuguese authority is in force for the exercise. -/
def designatedFilingEntityMustFile (stateExercisedOption qualifiedAgreementInForce : Bool) : Bool :=
  stateExercisedOption && qualifiedAgreementInForce

/-- A centrally filed return never exempts when the elements are missing (the exemption of n.º 2 is not final). -/
theorem exemption_lost_when_missing (inScope exempt : Bool) :
    mustFileInfoReturn inScope exempt true = inScope := by
  cases inScope <;> simp [mustFileInfoReturn]

/-- An entity outside the scope never has to file the information return. -/
theorem no_return_outside_scope (exempt missing : Bool) : mustFileInfoReturn false exempt missing = false := by
  simp [mustFileInfoReturn]

/-- If the exchange elements arrive exactly three months after the notification they are not missing, one day later they
are (so the revival of n.º 3 has a one-day edge). -/
theorem missing_edge :
    elementsMissing ⟨2027, 1, 10⟩ (some ⟨2027, 4, 10⟩) = false ∧
    elementsMissing ⟨2027, 1, 10⟩ (some ⟨2027, 4, 11⟩) = true := by decide

/-- A designated local entity answers only for its designating entities; others keep their own declaration. -/
theorem settlement_declarant_cases :
    settlementDeclarant (some 9) [1, 2] 1 = 9 ∧ settlementDeclarant (some 9) [1, 2] 3 = 3 ∧
    settlementDeclarant none [1, 2] 1 = 1 := by decide

/-! ## Article 46 -/

/-- Last day of the `n`-th month after the month of `e`. -/
def lastDayOfMonthAfter (e : Date) (n : Nat) : Date :=
  let m0 := e.m - 1 + n
  let y := e.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, daysInMonth y m⟩

/-- Source: Lei 41/2024 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Deadline of the information return and of the settlement
declaration: 15 months after the end of the exercise, whether or not the day is a working day. -/
def dueReturnOrSettlement (fyEnd : Date) : Date := addMonths fyEnd 15

/-- Source: Lei 41/2024 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Deadline of the a) declaration: the last day of the ninth
month after the end of the exercise in which the group came into scope or the declared elements changed. -/
def dueStartDeclaration (fyEnd : Date) : Date := lastDayOfMonthAfter fyEnd 9

/-- Source: Lei 41/2024 [anexo] art. 46 n.º 3 a) (vigor 1900-01-01). For the first exercise in scope the n.º 1 declarations are due
18 months after the end of that exercise. -/
def dueReturnOrSettlementFirst (fyEnd : Date) : Date := addMonths fyEnd 18

/-- Source: Lei 41/2024 [anexo] art. 46 n.º 3 b) (vigor 1900-01-01). For the first exercise in scope the a) declaration is due
12 months after the end of that exercise. -/
def dueStartDeclarationFirst (fyEnd : Date) : Date := addMonths fyEnd 12

/-- Source: Lei 41/2024 [anexo] art. 46 n.ºs 1 a 3 (vigor 1900-01-01). The deadline of each declaration for an exercise ending
on `fyEnd`; `firstFY` says it is the first exercise in which the group is in scope. -/
def dueDate (d : Decl) (fyEnd : Date) (firstFY : Bool) : Date :=
  match d, firstFY with
  | .start, false => dueStartDeclaration fyEnd
  | .start, true => dueStartDeclarationFirst fyEnd
  | _, false => dueReturnOrSettlement fyEnd
  | _, true => dueReturnOrSettlementFirst fyEnd

/-- Source: Lei 41/2024 [anexo] art. 46 n.ºs 1 a 3 (vigor 1900-01-01). The declaration is on time if filed on or before its
deadline. -/
def onTime (d : Decl) (fyEnd : Date) (firstFY : Bool) (filed : Date) : Bool :=
  decide (filed ≤ dueDate d fyEnd firstFY)

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem daysInMonth_ge (y m : Nat) : 28 ≤ daysInMonth y m := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- The last day of the ninth month is never earlier than "9 months after" counted by `addMonths`: for a year end that is not
the last day of a month (a 52-week year, say 2024-12-29) the deadline of n.º 2 is later than a nine-month count. -/
theorem lastDay_ge_addMonths (e : Date) : (addMonths e 9).key ≤ (lastDayOfMonthAfter e 9).key := by
  unfold addMonths lastDayOfMonthAfter Date.key
  simp only []
  have := Nat.min_le_right e.d (daysInMonth (e.y + (e.m - 1 + 9) / 12) ((e.m - 1 + 9) % 12 + 1))
  omega

theorem lastDay_vs_addMonths_example :
    lastDayOfMonthAfter ⟨2024, 12, 29⟩ 9 = ⟨2025, 9, 30⟩ ∧ addMonths ⟨2024, 12, 29⟩ 9 = ⟨2025, 9, 29⟩ := by decide

/-- For the first exercise the a) declaration is due later under n.º 3 b) (12 months) than under n.º 2 (last day of the
ninth month): the extension never shortens the period, for any valid end date. -/
theorem first_fy_start_declaration_never_earlier (e : Date) (hd : 1 ≤ e.d) :
    (dueStartDeclaration e).key < (dueStartDeclarationFirst e).key := by
  unfold dueStartDeclaration dueStartDeclarationFirst lastDayOfMonthAfter addMonths Date.key
  simp only []
  have h1 := daysInMonth_le (e.y + (e.m - 1 + 9) / 12) ((e.m - 1 + 9) % 12 + 1)
  have h2 := daysInMonth_ge (e.y + (e.m - 1 + 12) / 12) ((e.m - 1 + 12) % 12 + 1)
  have h3 := Nat.le_min.mpr (⟨hd, by omega⟩ : 1 ≤ e.d ∧ 1 ≤ daysInMonth (e.y + (e.m - 1 + 12) / 12) ((e.m - 1 + 12) % 12 + 1))
  omega

/-- The first-exercise deadlines are always three months later than the ordinary ones of n.º 1 (18 against 15 months). -/
theorem first_fy_return_three_months_later :
    dueReturnOrSettlement ⟨2024, 12, 31⟩ = ⟨2026, 3, 31⟩ ∧ dueReturnOrSettlementFirst ⟨2024, 12, 31⟩ = ⟨2026, 6, 30⟩ := by
  decide

/-- The deadlines are not moved when they fall on a non-working day: 2026-03-31 is a Tuesday, but a deadline ending on a
Saturday stays on that Saturday (here 2026-02-28, from an exercise ended on 2024-11-28). -/
theorem no_roll_to_working_day : weekday (dueReturnOrSettlement ⟨2024, 11, 28⟩) = 5 := by decide

/-! ## Article 47 -/

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 1 (vigor 1900-01-01). The complementary tax of a constituent entity is liquidated
by the entity obliged to file the settlement declaration for it, which is the declarant of art. 45 n.º 8. -/
def liquidatingEntity (designated : Option Nat) (designating : List Nat) (entity : Nat) : Nat :=
  settlementDeclarant designated designating entity

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 2 (vigor 1900-01-01). The average of the daily reference rates (ECB or Banco de
Portugal; millionths of EUR per unit of foreign currency) observed in December of the calendar year before the one in which
the exercise starts: `none` if there is no such rate. -/
def decemberRates (rates : List (Date × Int)) (fyStart : Date) : List Int :=
  (rates.filter (fun r => r.1.y + 1 == fyStart.y && r.1.m == 12)).map (·.2)

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 2 (vigor 1900-01-01). The tax in EUR cents, converted from the presentation
currency with that average rate (the amount is in cents of the foreign currency; rounding down). If the consolidated accounts
are already in EUR no conversion happens. -/
def liquidationInEur (presentationIsEur : Bool) (amount : Int) (rates : List (Date × Int)) (fyStart : Date) : Option Int :=
  if presentationIsEur then some amount else
    let rs := decemberRates rates fyStart
    if rs.length = 0 then none else some (amount * rs.foldl (· + ·) 0 / (rs.length * 1000000))

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 3 (vigor 1900-01-01). The director-general of the AT liquidates when a) after the
entity's liquidation errors, omissions or inaccuracies are found and more tax is due than was liquidated, or b) the settlement
declaration was not filed, the tax was determined from the information return or other information, and the entity, notified
to cure the default within 30 days (`cured`: it filed within 30 days of the notification), did not cure it. -/
def atMayLiquidate (liquidatedByEntity : Option Int) (due : Int) (declarationFiled taxDeterminedFromOtherInfo notified cured : Bool) : Bool :=
  (match liquidatedByEntity with
    | some l => decide (l < due)
    | none => false) ||
  (!declarationFiled && taxDeterminedFromOtherInfo && notified && !cured)

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 3 b) (vigor 1900-01-01). The notice of the AT gives 30 days: the last day for
curing the default is the 30th day after the notification (calendar days, the notification day excluded). -/
def cureDeadline (notified : Date) : Date := addDays notified 30

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 3 b) (vigor 1900-01-01). When the AT liquidates for failure to file, it liquidates
the whole complementary tax due for the exercise. -/
def liquidatedForNonFiling (due : Int) : Int := due

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 4 (vigor 1900-01-01). The caducity period of the right to liquidate is eight years,
counted (art. 45 LGT, outside this batch) from `start`. The right can be exercised until that date. -/
def caducityEnd (start : Date) : Date := addMonths start 96

def canStillLiquidate (start on : Date) : Bool := decide (on ≤ caducityEnd start)

/-- Source: Lei 41/2024 [anexo] art. 47 n.º 5 (vigor 1900-01-01). When the obliged entity delays the liquidation of part or all
of the tax, compensatory interest (rate and terms of art. 35 LGT) is added to the amount delayed: the base is the part not
liquidated, never negative. -/
def compensatoryInterestBase (due liquidated : Int) : Int := if liquidated < due then due - liquidated else 0

theorem compensatoryInterestBase_nonneg (due liquidated : Int) : 0 ≤ compensatoryInterestBase due liquidated := by
  unfold compensatoryInterestBase; split <;> omega

theorem compensatoryInterestBase_zero_iff (due liquidated : Int) :
    compensatoryInterestBase due liquidated = 0 ↔ due ≤ liquidated := by
  unfold compensatoryInterestBase; split <;> omega

/-- Only the December of the previous calendar year counts: for an exercise that starts in 2027 the rates of November 2026 and
December 2025 are ignored. -/
theorem only_prior_december_counts :
    decemberRates [(⟨2026, 11, 30⟩, 2000000), (⟨2026, 12, 1⟩, 1000000), (⟨2026, 12, 2⟩, 1200000), (⟨2025, 12, 31⟩, 5)]
      ⟨2027, 1, 1⟩ = [1000000, 1200000] := by decide

theorem eur_needs_no_rate (a : Int) (r : List (Date × Int)) (d : Date) : liquidationInEur true a r d = some a := by
  simp [liquidationInEur]

/-- A foreign-currency group with no December rate has no liquidation in EUR (the statute gives no fallback). -/
theorem no_rate_no_conversion :
    liquidationInEur false 1000 [(⟨2026, 11, 30⟩, 1000000)] ⟨2027, 1, 1⟩ = none := by decide

theorem average_conversion_example :
    liquidationInEur false 1000 [(⟨2026, 12, 1⟩, 1000000), (⟨2026, 12, 2⟩, 1200000)] ⟨2027, 1, 1⟩ = some 1100 := by decide

/-! ## Article 48 -/

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 1 (vigor 1900-01-01). The complementary tax liquidated in the settlement
declaration is paid by the entity obliged to file it, by the last day of the deadline of that declaration (art. 46 n.º 1, or
n.º 3 a) for the first exercise). -/
def paymentDeadlineSelfAssessed (fyEnd : Date) (firstFY : Bool) : Date := dueDate .settlement fyEnd firstFY

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 3 (vigor 1900-01-01). For a liquidation by the AT, payment is due within 30 days
counted from the notification (CPPT arts. 38 or 38-A fix the notification date, given here). -/
def paymentDeadlineAssessedByAT (notified : Date) : Date := addDays notified 30

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 2 (vigor 1900-01-01). When the payer is a designated local entity, it pays the
whole; the right of recourse against the others is for the part paid that exceeds the share of the tax that concerns the payer. -/
def recourse (paid ownShare : Int) : Int := if ownShare < paid then paid - ownShare else 0

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 4 (vigor 1900-01-01). If the whole tax is not paid by the end of the deadline,
default interest (rate of art. 44 LGT) starts running immediately on the amount in debt: it runs on any day after the
deadline, and the AT collects through enforcement proceedings. -/
def defaultInterestRuns (deadline : Date) (paidInFull : Bool) (day : Date) : Bool :=
  !paidInFull && decide (deadline < day)

def enforcementByAT (deadline : Date) (paidInFull : Bool) (today : Date) : Bool :=
  !paidInFull && decide (deadline < today)

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 5 (vigor 1900-01-01). Every constituent entity of a multinational or large national
group is subsidiarily liable for the whole complementary tax due in Portugal by any entity of the same group (entities are in
groups identified by a number). -/
def subsidiarilyLiable (groupOfPayer groupOfDebtor : Nat) (payerIsConstituent debtorIsConstituent : Bool) : Bool :=
  payerIsConstituent && debtorIsConstituent && groupOfPayer == groupOfDebtor

/-- Source: Lei 41/2024 [anexo] art. 48 n.º 2 (vigor 1900-01-01). The subsidiary liability of the other entities of the group
when the payer is the designated local entity. -/
def subsidiarilyLiableUnderDesignation (designatedPays : Bool) (sameGroup : Bool) : Bool := designatedPays && sameGroup

/-- The n.º 2 liability is contained in that of n.º 5 (the other entities of the group are constituents of that group); n.º 2
adds only the recourse. -/
theorem n2_liability_within_n5 (g : Nat) (a : Bool) :
    subsidiarilyLiableUnderDesignation a true = true → subsidiarilyLiable g g true true = true := by
  simp [subsidiarilyLiable]

theorem recourse_bounds (paid own : Int) (h0 : 0 ≤ own) (h1 : 0 ≤ paid) : 0 ≤ recourse paid own ∧ recourse paid own ≤ paid := by
  unfold recourse; split <;> omega

theorem recourse_zero_if_own_share_covers (paid own : Int) (h : paid ≤ own) : recourse paid own = 0 := by
  unfold recourse; split <;> omega

theorem selfAssessed_deadline_matches_filing (e : Date) (f : Bool) :
    paymentDeadlineSelfAssessed e f = dueDate .settlement e f := rfl

/-- Paying on the last day is in time; the next day interest runs. -/
theorem default_interest_edge :
    defaultInterestRuns ⟨2026, 3, 31⟩ false ⟨2026, 3, 31⟩ = false ∧
    defaultInterestRuns ⟨2026, 3, 31⟩ false ⟨2026, 4, 1⟩ = true := by decide

/-! ## Article 50 -/

/-- Source: Lei 41/2024 [anexo] art. 50 n.º 1 (vigor 1900-01-01). The graceful claim (reclamação graciosa) must be presented
within four years after the facts of art. 102 n.º 1 CPPT (`facts`, outside this batch). Taxpayers, their representatives and
those jointly or subsidiarily liable may claim or challenge. -/
def reclamacaoDeadline (facts : Date) : Date := addMonths facts 48

def mayClaimOrChallenge (taxpayer representative liable : Bool) : Bool := taxpayer || representative || liable

/-- Source: Lei 41/2024 [anexo] art. 50 n.º 2 (vigor 1900-01-01). If the error is in the self-assessed liquidation (art. 47 n.º 1),
the judicial challenge must be preceded by a graceful claim presented within the period of n.º 1. -/
def impugnacaoAdmissible (errorInSelfAssessment : Bool) (facts : Date) (reclamacaoFiledOn : Option Date) : Bool :=
  !errorInSelfAssessment ||
    (match reclamacaoFiledOn with
      | some d => decide (d ≤ reclamacaoDeadline facts)
      | none => false)

/-- Source: Lei 41/2024 [anexo] art. 50 n.º 3 (vigor 1900-01-01). Indemnity interest (art. 43 LGT) is due when the tax was paid
and the error in the liquidation, found in gracious or judicial proceedings, is attributable to the services. -/
def indemnityInterestDue (taxPaid errorAttributableToServices : Bool) : Bool := taxPaid && errorAttributableToServices

/-- A self-assessment error can be challenged judicially only after a timely graceful claim. -/
theorem self_assessment_needs_reclamacao (facts : Date) :
    impugnacaoAdmissible true facts none = false := by
  simp [impugnacaoAdmissible]

theorem other_errors_need_no_reclamacao (facts : Date) (r : Option Date) :
    impugnacaoAdmissible false facts r = true := by
  simp [impugnacaoAdmissible]

/-! ## Article 51 -/

/-- A coima frame, in cents. -/
structure Frame where
  lo : Int
  hi : Int

def Frame.admissible (f : Frame) (x : Cents) : Bool := decide (f.lo ≤ x) && decide (x ≤ f.hi)

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Frame for failing to file or filing late any of the
declarations of art. 45 n.º 1 a), b) or c): 5000 EUR to 100 000 EUR. -/
def lateFilingFrame : Frame := ⟨eur 5000, eur 100000⟩

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The offence: a declaration that was due (so not one dispensed
by art. 45 n.º 2) was not filed by its deadline; `compliedOn` is the day it was finally filed (or the day of reference if it
still is not). -/
def lateFilingOffence (due : Bool) (deadline compliedOn : Date) : Bool := due && decide (deadline < compliedOn)

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Number of days of delay. -/
def delayDays (deadline compliedOn : Date) : Nat := compliedOn.toDays - deadline.toDays

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The coima for late filing, 5 % of the coima applied per day
of delay on top of it; in hundredths of a cent (`base * (100 + 5 * days)`). The text does not cap the total. -/
def coimaLate (base : Int) (days : Nat) : Int := base * (100 + 5 * days)

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The other reading: 5 % per day of the minimum of the frame. -/
def coimaLateAlt (base : Int) (days : Nat) : Int := base * 100 + lateFilingFrame.lo * 5 * days

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 2 (vigor 1900-01-01). Frame for omissions or inaccuracies in a declaration, when
they are neither a tax crime nor the offence of art. 119 RGIT: 500 EUR to 23 500 EUR. -/
def inaccuracyFrame : Frame := ⟨eur 500, eur 23500⟩

def inaccuracyOffence (omissionOrInaccuracy taxCrime rgit119 : Bool) : Bool := omissionOrInaccuracy && !taxCrime && !rgit119

/-- Source: Lei 41/2024 [anexo] art. 51 n.º 3 (vigor 1900-01-01). The coima of n.ºs 1 and 2 is waived if the obligation concerns an
exercise that starts on or before 31 December 2026 and ends before 1 July 2028 and either the entity acted in good faith on a
plausible interpretation having taken the adequate measures, or the infraction did not reduce the complementary tax due in
that or later exercises. -/
def coimaWaived (fyStart fyEnd : Date) (goodFaithPlausibleAndAdequate noReduction : Bool) : Bool :=
  decide (fyStart ≤ ⟨2026, 12, 31⟩) && decide (fyEnd < ⟨2028, 7, 1⟩) && (goodFaithPlausibleAndAdequate || noReduction)

/-- The two readings of the 5 % surcharge agree for the minimum coima and differ for any other base, for any delay. -/
theorem late_readings_differ (base : Int) (days : Nat) (h0 : 0 < days) :
    coimaLate base days = coimaLateAlt base days ↔ base = 500000 := by
  unfold coimaLate coimaLateAlt lateFilingFrame eur
  have e1 : base * (100 + 5 * (days : Int)) = base * 100 + base * (5 * (days : Int)) := Int.mul_add _ _ _
  have e2 : (base - 500000) * (5 * (days : Int)) = base * (5 * (days : Int)) - 500000 * (5 * (days : Int)) :=
    Int.sub_mul _ _ _
  have hd : (0 : Int) < days := by exact_mod_cast h0
  constructor
  · intro h
    have h3 : (base - 500000) * (5 * (days : Int)) = 0 := by simp only [] at h; omega
    rcases Int.mul_eq_zero.mp h3 with h | h <;> omega
  · intro h; subst h; simp only []; omega

/-- For the maximum coima, one day of delay already takes the total above the 100 000 EUR maximum of the frame: the
surcharge is not limited by the frame. -/
theorem late_total_exceeds_frame (days : Nat) (h : 0 < days) :
    (eur 100000 : Int) * 100 < coimaLate (eur 100000) days := by
  unfold coimaLate eur
  have hd : (0 : Int) < days := by exact_mod_cast h
  have e1 : (100 * 100000 : Int) * (100 + 5 * (days : Int)) = 100 * 100000 * 100 + 100 * 100000 * (5 * (days : Int)) :=
    Int.mul_add _ _ _
  omega

/-- The total grows without bound with the days of delay (the text sets no cap). -/
theorem late_total_unbounded (base : Int) (h : 0 < base) (bound : Int) : ∃ d : Nat, bound < coimaLate base d := by
  refine ⟨bound.toNat, ?_⟩
  unfold coimaLate
  have h1 : bound ≤ (bound.toNat : Int) := Int.self_le_toNat bound
  have e1 : base * (100 + 5 * ((bound.toNat : Nat) : Int)) ≥ 1 * (100 + 5 * ((bound.toNat : Nat) : Int)) :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  omega

/-- For a calendar exercise `y` (1 January to 31 December) the waiver window of n.º 3 holds exactly for `y ≤ 2026`: the
condition of the end date (before 1 July 2028) is implied by the one on the start for exercises of twelve months. -/
theorem waiver_window_calendar_years (y : Nat) :
    (decide (Date.mk y 1 1 ≤ ⟨2026, 12, 31⟩) && decide (Date.mk y 12 31 < ⟨2028, 7, 1⟩)) = decide (y ≤ 2026) := by
  apply Bool.eq_iff_iff.mpr
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  show (Date.key _ ≤ Date.key _ ∧ Date.key _ < Date.key _) ↔ _
  simp only [Date.key]
  omega

/-- The waiver applies to a late filing in the first exercise 2026 if there was good faith, and not to a 2027 exercise. -/
theorem waiver_examples :
    coimaWaived ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ true false = true ∧
    coimaWaived ⟨2027, 1, 1⟩ ⟨2027, 12, 31⟩ true false = false ∧
    coimaWaived ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ false false = false := by decide

end Law.Acts.Lei_41_2024.P005
