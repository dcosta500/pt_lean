import Law.Common

/-!
# Varios batch 1902: DL 394-A/1984 (IVA pre-registration), DL 244/1992 (chambers of commerce), DL 361/1998
# (unified pension), DL 295/2001 (State guarantee for investment insurance), DL 304/2001 (fuel economy guide),
# DL 136/2003 (food supplements), DL 178/2004 (commerce fund), DL 96-A/2006 (bathing-area coimas)

## Articles formalized
* DL 394-A/1984 art. 2 (registration calendar, triggers, transfer to February 1985, renunciation, start of activity,
  formal validity of the declaration), art. 5 (turnover = max of 1983/1984; 15-day declaration, optional when 1984 <
  1983; effects of a rejected optional request), art. 6 (15-day communication of changes and of cessation).
* DL 244/1992 art. 12 (who may use «Câmara de Comércio», 180-day adaptation period, bilateral-trade exception).
* DL 361/1998 art. 5 (60 months, choice of awarding regime), art. 6 (declaration, 30 days to supply it, no unified
  pension without it, cessation of CGA functions), art. 8 (pre-1971 continuity presumption, military service),
  art. 17 (36 months for survivors), art. 24 (180-day request window), art. 28 (90-day protocol deadline).
* DL 295/2001 art. 6 (eligible insurers, authorisation chain, 1-year cap on promises, annual budget ceiling),
  art. 9 n.º 3 (entry into force).
* DL 304/2001 art. 4 (guide by 31 December of the preceding year), art. 7 (report by 2003-12-31), art. 13 (first
  guide by 2001-12-31).
* DL 136/2003 art. 9-A (electronic notification, 15 days to complete, 60-day tacit approval with suspensions,
  10 working days for changes), art. 12 (accessory sanctions, 2-year cap), art. 16 (entry into force).
* DL 178/2004 art. 4 (fund revenues; the 8000 m² threshold).
* DL 96-A/2006 arts. 3, 4, 5 (coima frames), art. 7 (doubling for legal persons, art. 3 only), art. 10 (suspension
  of payment, 1 to 3 years, lifted by a new conviction).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; the last day is `X.addDays N`.
  "Entra em vigor N dias após a publicação" / "passados N dias": entry on `publication.addDays N` (the reading
  "the day after the N days" would give one day later; nothing in the batch depends on the difference).
* Dates the batch leaves open (entry into force of the IVA Code, of DL 244/1992, of DL 361/1998; the legal deadline
  of the annual income declaration; the art. 1 dispensa conditions of DL 394-A/1984) are parameters / `Bool` inputs.
  Publication dates of DL 295/2001 (2001-11-21) and DL 136/2003 (2003-06-28) are those in the DB headers.
* DL 394-A/1984 art. 2 n.º 3: "transferido para o mês de Fevereiro de 1985" is a window 1985-02-01..1985-02-28 that
  replaces the 15-day deadline of n.º 2 b) and d).
* DL 361/1998 art. 5/17: "prazo de garantia e demais condições" (computed with totalisation) is a `Bool` per regime;
  the 60/36 months of actual payment are per regime, not totalised.
* DL 361/1998 art. 6 n.º 3-4: the unified pension applies only with an express "yes", given in the application or
  supplied within 30 days of the institution's communication.
* DL 136/2003 art. 9-A: the 60-day period of n.º 6 is extended by the days suspended under n.º 5 and n.º 8 (see note).
  Working days for n.º 7 exclude Saturdays, Sundays and a holiday predicate supplied by the caller.
* DL 178/2004 art. 4 n.º 1 a): two readings of the 8000 m² qualifier (only conjuntos, or both kinds of surfaces).
* DL 96-A/2006: amounts in cents. Art. 10 periods in whole years from the suspension decision.

## Findings
None.

## Notes (not findings)
* DL 136/2003 art. 9-A n.º 8 suspends «o prazo previsto no número anterior» (n.º 7: the operator's 10 working days to
  communicate changes), while it plainly concerns the authority's 60-day period of n.º 6 (likely a renumbering slip
  when n.º 5/7 were inserted). A request for studies (art. 9-B) is also a request for documents under n.º 5, which
  already suspends the n.º 6 period, so the literal reading removes nothing. Modelled on the intended reading.
* DL 394-A/1984 art. 2 n.º 3 can give a later deadline than n.º 2 (`late_1984_obligation_moved`): intended relief.
* DL 361/1998 art. 5: a career of 59 months in each regime gives no unified pension even though the total exceeds 60
  months (`split_career_no_unified`); this is the stated per-regime condition.
* DL 96-A/2006 art. 7 doubles only the art. 3 frames; a legal person liable under art. 5 keeps the natural-person
  frame (`art7_does_not_reach_art5`). Every frame has max = 10 × min (`frames_ratio_ten`).
* DL 178/2004 art. 4 n.º 1 a): the readings differ for a stand-alone large surface under 8000 m²
  (`fund_fee_readings_differ`); a funding rule with no effect on third parties, so a note.
* DL 394-A/1984, DL 244/1992 art. 12 n.º 2, DL 361/1998 arts. 24/28 and DL 304/2001 arts. 7/13 are spent
  transitional rules; formalized as stated.

## Left out
DL 394-A/1984 art. 2 n.º 7 (receipt stamp); DL 361/1998 art. 6 n.º 6 (which law governs the CGA parcel: a date,
recorded as a parameter only) and art. 8 n.º 2 (conventional remunerations: other acts); DL 295/2001 art. 6 n.º 4, 7
(contents of the document, forecasts); DL 295/2001 art. 9 n.º 2 (revocations); DL 304/2001 art. 4 n.º 2-3 (where the
guide is available, sale of copies); DL 178/2004 art. 4 n.º 2 (preferential regional allocation: judgment).
-/

namespace Law.Acts.Varios.P1902

open Law

/-- Inclusive window of dates. -/
structure Window where
  first : Date
  last : Date
  deriving DecidableEq, Repr

def Window.contains (w : Window) (d : Date) : Bool := decide (w.first ≤ d) && decide (d ≤ w.last)

/-! ## DL 394-A/1984 -/

/-- Tax position of the person obliged to register (art. 2 n.º 1). -/
inductive TaxGroup | grupoC | impostoProfissional | grupoA | grupoB | naoTributadoCI
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 1 (vigor 1985-02-28). Registration window for persons not dispensed (art. 1 n.º 2-3) on 1984-09-01: a) group C and imposto profissional, 2-31 January 1985; b) groups A, B and bodies not taxed, 2 January-28 February 1985. -/
def initialWindow : TaxGroup → Window
  | .grupoC | .impostoProfissional => ⟨⟨1985, 1, 2⟩, ⟨1985, 1, 31⟩⟩
  | .grupoA | .grupoB | .naoTributadoCI => ⟨⟨1985, 1, 2⟩, ⟨1985, 2, 28⟩⟩

/-- Trigger for persons whose dispensa ceased between 1984-09-01 and the entry into force of the IVA Code (art. 2 n.º 2). -/
inductive DispensaCeased
  /-- a) annual declaration showing turnover above the art. 1 n.º 3 a) limits; deadline = its legal deadline. -/
  | annualDeclaration (legalDeadline : Date)
  /-- b) definitive fixing of taxable income based on turnover above the limits. -/
  | definitiveFixing (on : Date)
  /-- c) permanent CI exemption with 1984 turnover (escudos). -/
  | permanentExemption (turnover1984Escudos : Nat)
  /-- d) a circumstance of art. 1 n.º 2 or n.º 3 b), c) ceased. -/
  | circumstanceCeased (on : Date)
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 3 b) (vigor 1985-02-28). February 1985, the transferred window. -/
def february1985 : Window := ⟨⟨1985, 2, 1⟩, ⟨1985, 2, 28⟩⟩

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 2 c) (vigor 1985-02-28). Turnover threshold for permanently exempt persons: more than 800 000$00 in 1984. -/
def permanentExemptionThresholdEscudos : Nat := 800000

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 2, 3 a) (vigor 1985-02-28). Registration window after the dispensa ceased (`none`: no obligation under n.º 2). The 15-day deadlines of b) and d) move to February 1985 when the obligation arises in 1984 (n.º 3 a)); c) is March 1985. -/
def ceasedWindow : DispensaCeased → Option Window
  | .annualDeclaration dl => some ⟨⟨1984, 9, 1⟩, dl⟩
  | .definitiveFixing d =>
      if d.y = 1984 then some february1985 else some ⟨d, d.addDays 15⟩
  | .permanentExemption t =>
      if t > permanentExemptionThresholdEscudos then some ⟨⟨1985, 3, 1⟩, ⟨1985, 3, 31⟩⟩ else none
  | .circumstanceCeased d =>
      if d.y = 1984 then some february1985 else some ⟨d, d.addDays 15⟩

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 2 (vigor 1985-02-28). n.º 2 applies only when the dispensa ceased between 1984-09-01 and the entry into force of the IVA Code. -/
def ceasedInScope (ceasedOn ivaCodeEntry : Date) : Bool :=
  decide (⟨1984, 9, 1⟩ ≤ ceasedOn) && decide (ceasedOn < ivaCodeEntry)

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 3 b), n.º 5 (vigor 1985-02-28). Start of activity: between 1984-09-01 and 1984-12-31 without dispensa, register in February 1985; from 1985-01-01, the art. 30 IVA Code declaration before starting (`none` = "before the start date" rather than a window; dispensed persons in 1984 have no obligation here). -/
def startOfActivityWindow (start : Date) (dispensed : Bool) : Option Window :=
  if decide (⟨1985, 1, 1⟩ ≤ start) then none
  else if decide (⟨1984, 9, 1⟩ ≤ start) && !dispensed then some february1985
  else none

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 5 (vigor 1985-02-28). Activity started from 1985-01-01: compliant iff the art. 30 declaration is filed before the start date. -/
def newActivityCompliant (start filed : Date) : Bool :=
  decide (⟨1985, 1, 1⟩ ≤ start) && decide (filed < start)

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 4 (vigor 1985-02-28). Dispensed persons renouncing the IVA exemption file by 1985-05-31. -/
def renunciationDeadline : Date := ⟨1985, 5, 31⟩

/-- Source: DL 394-A/1984 [corpo] art. 2 n.º 6 (vigor 1985-02-28). Formal validity: triplicate, no emendas or rasuras, signed by the obliged person (or legal representative/mandatary) and by the accountant when there is one. -/
def declarationFormallyValid (copies : Nat) (hasAmendments signedByObliged hasAccountant signedByAccountant : Bool) : Bool :=
  copies == 3 && !hasAmendments && signedByObliged && (!hasAccountant || signedByAccountant)

/-- Example: an obligation arising on 1984-12-30 would end on 1985-01-14 under n.º 2 d); n.º 3 a) moves it to 28 February. -/
theorem late_1984_obligation_moved :
    (⟨1984, 12, 30⟩ : Date).addDays 15 = ⟨1985, 1, 14⟩ ∧
    ceasedWindow (.circumstanceCeased ⟨1984, 12, 30⟩) = some february1985 := by decide

/-- Source: DL 394-A/1984 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Turnover for arts. 40 n.º 2, 53 n.º 1 and 60 n.º 1 of the IVA Code: the higher of the 1983 and 1984 figures declared (or that should have been declared). -/
def ivaReferenceTurnover (t1983 t1984 : Cents) : Cents := max t1983 t1984

/-- Duty to file the art. 31 n.º 1 declaration after the definitive 1984 turnover. -/
inductive Art5Duty | none | mandatory | optional
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 5 n.º 2 (vigor 1900-01-01). If the definitive 1984 turnover changes the taxpayer's IVA position, the declaration is due within 15 days, optional when 1984 turnover is below 1983. -/
def art5Duty (changesPosition : Bool) (t1983 t1984Definitive : Cents) : Art5Duty :=
  if !changesPosition then .none
  else if t1984Definitive < t1983 then .optional else .mandatory

/-- Source: DL 394-A/1984 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Last day of the 15-day period from the definitive determination. -/
def art5Deadline (determinedOn : Date) : Date := determinedOn.addDays 15

/-- When the optional request takes effect (art. 5 n.º 3). -/
inductive OptionalEffect | asRequested | fromPeriodAfterNotification
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Optional filing: the taxpayer may act as requested; if the request is rejected, its effects run from the tax period after the notification. -/
def optionalEffect (rejected : Bool) : OptionalEffect :=
  if rejected then .fromPeriodAfterNotification else .asRequested

/-- Source: DL 394-A/1984 [corpo] art. 6 n.º 1-2 (vigor 1900-01-01). Changes (n.º 1), or cessation after a registration was filed (n.º 2), occurring before the IVA Code's entry into force: art. 31 n.º 1 declaration within 15 days (`none`: no duty under art. 6). -/
def art6Deadline (eventOn ivaCodeEntry : Date) (isCessation registrationFiled : Bool) : Option Date :=
  if decide (eventOn < ivaCodeEntry) && (!isCessation || registrationFiled) then some (eventOn.addDays 15) else none

/-! ## DL 244/1992 -/

/-- Source: DL 244/1992 [corpo] art. 12 n.º 1, 3 (vigor 1900-01-01). The name «Câmara de Comércio (e Indústria)» may be used only by recognised entities, or by bodies set up to foster bilateral trade with given countries or areas. -/
def mayUseChamberName (recognised bilateralTradeBody : Bool) : Bool := recognised || bilateralTradeBody

/-- Source: DL 244/1992 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Adaptation period: 180 days from entry into force. -/
def renameDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-- Source: DL 244/1992 [corpo] art. 12 n.º 1-3 (vigor 1900-01-01). An entity still using the name on `today` is in breach iff it is not entitled to it and either the adaptation period is over or (n.º 2 does not cover it) it adopted the name after entry into force. `recognisedOn`: date of recognition, if any. -/
def chamberNameBreach (entryIntoForce today : Date) (recognisedOn : Option Date) (bilateralTradeBody usedBeforeEntry : Bool) : Bool :=
  let recognised := match recognisedOn with
    | some r => decide (r ≤ today)
    | none => false
  !mayUseChamberName recognised bilateralTradeBody &&
    (!usedBeforeEntry || decide (renameDeadline entryIntoForce < today))

theorem bilateral_never_in_breach (e t : Date) (r : Option Date) (u : Bool) :
    chamberNameBreach e t r true u = false := by
  simp [chamberNameBreach, mayUseChamberName]

/-! ## DL 361/1998 -/

inductive Regime | rgss | cga
  deriving DecidableEq, Repr

/-- Per-regime facts: months with contributions actually paid, and whether the guarantee period and other conditions (with totalisation, art. 4 n.º 1) are met. -/
structure RegimeFacts where
  paidMonths : Nat
  conditionsMet : Bool
  deriving DecidableEq, Repr

/-- Source: DL 361/1998 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Minimum months with contributions in the awarding regime (old-age/invalidity unified pension). -/
def minMonthsUnified : Nat := 60

/-- Source: DL 361/1998 [corpo] art. 17 (vigor 1900-01-01). Minimum months with contributions in the awarding regime (survivors' unified pension). -/
def minMonthsSurvivors : Nat := 36

/-- Source: DL 361/1998 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A regime can award the pension iff it has the minimum months and its conditions are met. -/
def qualifies (minMonths : Nat) (f : RegimeFacts) : Bool := decide (minMonths ≤ f.paidMonths) && f.conditionsMet

/-- Source: DL 361/1998 [corpo] art. 5 n.º 1-3 (vigor 1900-01-01). Awarding regime: the only qualifying one; if both qualify, the one of the last payment (n.º 2), or, if the last month overlapped, the one of the last month without overlap (n.º 3). -/
def awardingRegimeWith (minMonths : Nat) (facts : Regime → RegimeFacts)
    (lastPaid : Regime) (lastMonthOverlap : Bool) (lastNonOverlap : Regime) : Option Regime :=
  match qualifies minMonths (facts .rgss), qualifies minMonths (facts .cga) with
  | true, true => some (if lastMonthOverlap then lastNonOverlap else lastPaid)
  | true, false => some .rgss
  | false, true => some .cga
  | false, false => none

/-- Source: DL 361/1998 [corpo] art. 5 (vigor 1900-01-01). Old-age/invalidity unified pension: awarding regime. -/
def awardingRegime := awardingRegimeWith minMonthsUnified

/-- Source: DL 361/1998 [corpo] art. 17 (vigor 1900-01-01). Survivors' unified pension: same rule with 36 months. -/
def awardingRegimeSurvivors := awardingRegimeWith minMonthsSurvivors

/-- The awarding regime always satisfies the n.º 1 condition itself. -/
theorem awarding_regime_qualifies (m : Nat) (facts : Regime → RegimeFacts) (lp : Regime) (o : Bool) (ln r : Regime)
    (h : awardingRegimeWith m facts lp o ln = some r) :
    qualifies m (facts .rgss) = true ∨ qualifies m (facts .cga) = true := by
  unfold awardingRegimeWith at h
  cases h1 : qualifies m (facts .rgss) <;> cases h2 : qualifies m (facts .cga) <;> simp_all

/-- 59 months in each regime: no unified pension, whatever the conditions. -/
theorem split_career_no_unified (c1 c2 : Bool) (lp ln : Regime) (o : Bool) :
    awardingRegime (fun r => match r with | .rgss => ⟨59, c1⟩ | .cga => ⟨59, c2⟩) lp o ln = none := by
  cases c1 <;> cases c2 <;> rfl

/-- 36 to 59 months: a survivors' pension can be awarded where an old-age one cannot. -/
theorem survivors_threshold_lower :
    awardingRegimeSurvivors (fun _ => ⟨40, true⟩) .cga false .cga = some .cga ∧
    awardingRegime (fun _ => ⟨40, true⟩) .cga false .cga = none := by decide

/-- The applicant's declaration on wanting the unified pension. -/
inductive Declaration
  | inApplication (wants : Bool)
  /-- Omitted; the institution communicated on `notifiedOn`; supplied on `suppliedOn` (if at all) with `wants`. -/
  | omitted (notifiedOn : Date) (supplied : Option (Date × Bool))
  deriving DecidableEq, Repr

/-- Source: DL 361/1998 [corpo] art. 6 n.º 2-4 (vigor 1900-01-01). The unified-pension regime applies to a person covered by both regimes only with an express declaration wanting it, made in the application or supplied within 30 days of the institution's communication. -/
def unifiedRegimeApplicable (coveredByBoth : Bool) : Declaration → Bool
  | .inApplication w => coveredByBoth && w
  | .omitted n (some (s, w)) => coveredByBoth && w && decide (s ≤ n.addDays 30)
  | .omitted _ none => false

/-- Source: DL 361/1998 [corpo] art. 6 n.º 5, 7 (vigor 1900-01-01). A unified pension awarded by the general regime to a person in functions with CGA enrolment ends those functions (on the CGA's communication to the service). -/
def cgaFunctionsCease (awardedBy : Regime) (inCgaFunctions : Bool) : Bool :=
  awardedBy == .rgss && inCgaFunctions

/-- Source: DL 361/1998 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Pre-1971 general-regime periods are presumed uninterrupted between first and last contribution unless some run without contributions exceeds 12 consecutive months. `gaps`: lengths (months) of the runs without contributions between the first and last contribution. -/
def presumedUninterrupted (endsBefore1971 : Bool) (gaps : List Nat) : Bool :=
  endsBefore1971 && gaps.all (· ≤ 12)

/-- Source: DL 361/1998 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Months counted for a period from `firstMonth` to `lastMonth` (month indices) with `paid` months actually paid. -/
def countedMonths (endsBefore1971 : Bool) (gaps : List Nat) (firstMonth lastMonth paid : Nat) : Nat :=
  if presumedUninterrupted endsBefore1971 gaps then lastMonth + 1 - firstMonth else paid

/-- A single gap of 13 months loses the whole presumption: a cliff. -/
theorem pre1971_cliff :
    countedMonths true [12] 0 119 108 = 120 ∧ countedMonths true [13] 0 119 107 = 107 := by decide

/-- Source: DL 361/1998 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Compulsory military service registered in both regimes counts in the last regime; otherwise in the one where it is registered. -/
def militaryServiceRegime (inRgss inCga : Bool) (lastRegime : Regime) : Option Regime :=
  match inRgss, inCga with
  | true, true => some lastRegime
  | true, false => some .rgss
  | false, true => some .cga
  | false, false => none

/-- Source: DL 361/1998 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Pensioners previously excluded for being covered by a foreign regime under an international instrument may request the unified pension within 180 days of entry into force. -/
def art24RequestInTime (entryIntoForce requestedOn : Date) (previouslyExcludedForIntlInstrument : Bool) : Bool :=
  previouslyExcludedForIntlInstrument && decide (entryIntoForce ≤ requestedOn) &&
    decide (requestedOn ≤ entryIntoForce.addDays 180)

/-- Source: DL 361/1998 [corpo] art. 28 (vigor 1900-01-01). The CNP-CGA administrative protocol is due within 90 days of entry into force. -/
def protocolDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-! ## DL 295/2001 -/

/-- Source: DL 295/2001 [corpo] art. 6 n.º 1 (vigor 2019-01-01). An insurer may benefit from the State guarantee iff authorised in Portugal in the 'Crédito' and 'Caução' branches and selected and contracted with the State. -/
def insurerEligible (authorisedInPortugal branchCredito branchCaucao selectedAndContracted : Bool) : Bool :=
  authorisedInPortugal && branchCredito && branchCaucao && selectedAndContracted

/-- Source: DL 295/2001 [corpo] art. 6 n.º 2-3, 6 (vigor 2019-01-01). A guarantee can be issued iff analysed by DGTF with the opinion of the Conselho de Garantias Financeiras, authorised by the Minister of Finance, and within the annual ceiling of the budget law (amounts in cents). -/
def guaranteeIssuable (cgfOpinion ministerAuthorised : Bool) (alreadyGranted amount annualCeiling : Cents) : Bool :=
  cgfOpinion && ministerAuthorised && decide (alreadyGranted + amount ≤ annualCeiling)

/-- Source: DL 295/2001 [corpo] art. 6 n.º 5 (vigor 2019-01-01). A guaranteed insurance promise may not be issued for more than one year (term in months). -/
def promiseTermValid (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: DL 295/2001 [corpo] art. 9 n.º 3 (vigor 2007-02-19). Entry into force 60 days after publication (2001-11-21). -/
def dl295EntryIntoForce : Date := (⟨2001, 11, 21⟩ : Date).addDays 60

example : dl295EntryIntoForce = ⟨2002, 1, 20⟩ := by decide

/-! ## DL 304/2001 -/

/-- Source: DL 304/2001 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The fuel economy guide for the cars marketed in year `y` is due by 31 December of `y - 1`. -/
def guideDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: DL 304/2001 [decreto] art. 13 (vigor 1900-01-01). The first guide is due by 2001-12-31. -/
def firstGuideDeadline : Date := ⟨2001, 12, 31⟩

/-- Art. 13 coincides with the art. 4 deadline for the 2002 guide. -/
theorem first_guide_is_2002_guide : firstGuideDeadline = guideDeadline 2002 := rfl

/-- Source: DL 304/2001 [decreto] art. 7 n.º 1 (vigor 1900-01-01). DGA's report to the Commission is due by 2003-12-31 and covers the system implemented by 2002-12-31. -/
def reportDeadline : Date := ⟨2003, 12, 31⟩

/-- Source: DL 304/2001 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Cut-off date of the information system the report assesses. -/
def reportCoverageCutoff : Date := ⟨2002, 12, 31⟩

/-- Source: DL 304/2001 [decreto] art. 7 n.º 1-2 (vigor 1900-01-01). Report on time, with manufacturers/importers bound to supply what DGA requests. -/
def reportCompliant (submittedOn : Date) : Bool := decide (submittedOn ≤ reportDeadline)

/-! ## DL 136/2003 -/

/-- Source: DL 136/2003 [decreto] art. 9-A n.º 5 (vigor 2015-06-20). Days the notifier has to supply requested documents or information. -/
def supplyDays : Nat := 15

/-- Source: DL 136/2003 [decreto] art. 9-A n.º 1, 4, 6 (vigor 2015-06-20). The notification must be electronic and accepted (complete per the procedure); the authority's 60-day period runs from receipt, extended by suspended days (n.º 5 requests, n.º 8 studies). Last day of the period. -/
def decisionDeadline (receipt : Date) (suspendedDays : Nat) : Date := receipt.addDays (60 + suspendedDays)

/-- Source: DL 136/2003 [decreto] art. 9-A n.º 5, 8 (vigor 2015-06-20). Suspended days: from each request (n.º 5) or study notice (n.º 8) to the receipt of the answer. -/
def suspendedDays (periods : List (Date × Date)) : Nat :=
  periods.foldl (fun acc p => acc + (p.2.toDays - p.1.toDays)) 0

/-- Source: DL 136/2003 [decreto] art. 9-A n.º 1, 4, 6 (vigor 2015-06-20). On `today`, the decision is presumed favourable iff the notification was electronic and accepted and no decision was communicated by the end of the (extended) 60-day period. -/
def presumedFavourable (electronic accepted : Bool) (receipt : Date) (suspended : Nat)
    (decisionOn : Option Date) (today : Date) : Bool :=
  let dl := decisionDeadline receipt suspended
  electronic && accepted && decide (dl < today) &&
    (match decisionOn with
     | none => true
     | some d => decide (dl < d))

/-- Working day: Monday-Friday and not a holiday. -/
def isWorkingDay (isHoliday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !isHoliday d

/-- Working days in (start, stop]. -/
def workingDaysAfter (isHoliday : Date → Bool) (start stop : Date) : Nat :=
  ((List.range (stop.toDays - start.toDays)).filter
    (fun i => isWorkingDay isHoliday (Date.ofDays (start.toDays + i + 1)))).length

/-- Source: DL 136/2003 [decreto] art. 9-A n.º 7 (vigor 2015-06-20). Changes to composition, manufacture, distribution, marketing or labelling must be communicated within 10 working days of their occurrence. -/
def changeCommunicatedInTime (isHoliday : Date → Bool) (changeOn communicatedOn : Date) : Bool :=
  decide (changeOn ≤ communicatedOn) && decide (workingDaysAfter isHoliday changeOn communicatedOn ≤ 10)

/-- Example: a change on Monday 2026-12-07, with no holidays, may be communicated up to Monday 2026-12-21. -/
example : changeCommunicatedInTime (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 21⟩ = true ∧
    changeCommunicatedInTime (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 22⟩ = false := by decide

/-- Accessory sanctions of art. 12 n.º 1. -/
inductive AccessorySanction
  | lossOfObjects | professionBan | subsidyLoss | fairsBan | tendersBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 136/2003 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Maximum duration (months, from the final conviction): two years for b) to g); a) (loss of objects) has none. -/
def maxDurationMonths : AccessorySanction → Option Nat
  | .lossOfObjects => none
  | _ => some 24

/-- Source: DL 136/2003 [decreto] art. 12 n.º 1-2 (vigor 1900-01-01). An accessory sanction may be imposed only with the coima, when the gravity and the agent's fault justify it, and within the 2-year cap. -/
def accessorySanctionValid (withCoima justifiedByGravityAndFault : Bool) (s : AccessorySanction) (months : Nat) : Bool :=
  withCoima && justifiedByGravityAndFault &&
    (match maxDurationMonths s with
     | none => true
     | some m => decide (months ≤ m))

/-- Source: DL 136/2003 [decreto] art. 16 (vigor 1900-01-01). Entry into force 30 days after publication (2003-06-28). -/
def dl136EntryIntoForce : Date := (⟨2003, 6, 28⟩ : Date).addDays 30

example : dl136EntryIntoForce = ⟨2003, 7, 28⟩ := by decide

/-! ## DL 178/2004 -/

/-- Type of the commercial project whose authorisation fee is considered. -/
inductive CommercialProject | standaloneLargeSurface | conjuntoComercial | other
  deriving DecidableEq, Repr

/-- Source: DL 178/2004 [corpo] art. 4 n.º 1 a) (vigor 2023-06-14). Gross leasable area threshold, m². -/
def ablThresholdM2 : Nat := 8000

/-- Source: DL 178/2004 [corpo] art. 4 n.º 1 a) (vigor 2023-06-14). The authorisation fee (installation or significant alteration) is Fund revenue. `qualifierOnBoth`: the 8000 m² qualifier applies to both kinds of project (otherwise only to conjuntos comerciais). -/
def feeIsFundRevenue (qualifierOnBoth : Bool) (p : CommercialProject) (ablM2 : Nat) : Bool :=
  match p with
  | .conjuntoComercial => decide (ablThresholdM2 ≤ ablM2)
  | .standaloneLargeSurface => !qualifierOnBoth || decide (ablThresholdM2 ≤ ablM2)
  | .other => false

theorem fund_fee_readings_differ :
    feeIsFundRevenue false .standaloneLargeSurface 5000 = true ∧
    feeIsFundRevenue true .standaloneLargeSurface 5000 = false := by decide

/-! ## DL 96-A/2006 -/

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 96-A/2006 [corpo] art. 3 n.º 1 (vigor 2018-12-02). Licence/concession holders of ZAB, acts a) to o): € 250 to € 2500. -/
def art3n1 : Frame := ⟨25000, 250000⟩

/-- Source: DL 96-A/2006 [corpo] art. 3 n.º 2 (vigor 2018-12-02). Licence/concession holders of ZAB, acts a) to i): € 350 to € 3500. -/
def art3n2 : Frame := ⟨35000, 350000⟩

/-- Source: DL 96-A/2006 [corpo] art. 4 (vigor 1900-01-01). Lifeguards, acts a) to e): € 100 to € 1000. -/
def art4Frame : Frame := ⟨10000, 100000⟩

/-- Source: DL 96-A/2006 [corpo] art. 5 (vigor 1900-01-01). Users of the ZAB, acts a), b): € 55 to € 550. -/
def art5Frame : Frame := ⟨5500, 55000⟩

/-- Offence categories of arts. 3-5. -/
inductive Offence | holderN1 | holderN2 | lifeguard | user
  deriving DecidableEq, Repr

/-- Source: DL 96-A/2006 [corpo] art. 7 (vigor 1900-01-01). Applicable frame; for legal persons the art. 3 minimum and maximum are doubled (arts. 4 and 5 are not). -/
def frame (o : Offence) (legalPerson : Bool) : Frame :=
  let base := match o with
    | .holderN1 => art3n1 | .holderN2 => art3n2 | .lifeguard => art4Frame | .user => art5Frame
  match o, legalPerson with
  | .holderN1, true | .holderN2, true => ⟨2 * base.min, 2 * base.max⟩
  | _, _ => base

theorem art7_does_not_reach_art5 : frame .user true = frame .user false := rfl

theorem frames_ratio_ten (o : Offence) (lp : Bool) : (frame o lp).max = 10 * (frame o lp).min := by
  cases o <;> cases lp <;> decide

/-- Highest frame: legal-person holder under art. 3 n.º 2, € 7000. -/
theorem highest_max (o : Offence) (lp : Bool) : (frame o lp).max ≤ 700000 := by
  cases o <;> cases lp <;> decide

/-- Source: DL 96-A/2006 [corpo] art. 10 n.º 1-2 (vigor 1900-01-01). Suspension of payment may be ordered for reduced gravity and fault, for 1 to 3 years. -/
def suspensionValid (reducedGravityAndFault : Bool) (years : Nat) : Bool :=
  reducedGravityAndFault && decide (1 ≤ years) && decide (years ≤ 3)

/-- Source: DL 96-A/2006 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The suspension is lifted (the coima becomes payable) iff, within the suspension period from `decidedOn`, the agent is convicted of a new offence under this decree-law. -/
def suspensionLifted (decidedOn : Date) (years : Nat) (newConvictionOn : Option Date) : Bool :=
  match newConvictionOn with
  | none => false
  | some c => decide (decidedOn ≤ c) && decide (c ≤ (⟨decidedOn.y + years, decidedOn.m, decidedOn.d⟩ : Date))

end Law.Acts.Varios.P1902
