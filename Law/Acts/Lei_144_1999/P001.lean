import Law.Common

/-!
# Lei 144/1999 (corpo), batch 001: international judicial cooperation in criminal matters, extradition procedure

## Articles formalized
art. 6 (negative general requirements), 16 (specialty rule), 31 (purpose and thresholds of extradition), 34
(re-extradition), 38 (provisional detention), 48 (administrative phase), 50, 51, 52 (detention periods), 53, 55, 56, 57,
58, 59 (judicial phase), 60, 61 (delivery and removal), 62, 63, 64 (provisional detention procedure), 67 (re-delivery),
75 (consent), 78-C (dual criminality, vigor 2021-12-16), 80 (proceedings in Portugal for acts committed abroad).

## Modelling choices and readings
* Periods are naturals: days (`Nat`) counted from the stated trigger, hours for the 48-hour rules, months for the
  penalty thresholds. No calendar of closed days or suspensions is applied, except art. 53 n.º 6 ("primeiro dia útil"),
  where the set of working days is a parameter. A period "dentro de N dias" is met when the act is done at day <= N.
* Facts the text leaves to judgment ("fundadas razões", "razões atendíveis", "sérios indícios", "interesse da boa
  administração da justiça", "garantias suficientes") are `Bool` inputs. The unit of account (art. 80 n.º 1 d)) is a
  parameter in cents.
* Art. 6 n.º 2: the exceptions a), c) and d) lift both e) (death / irreversible harm) and f) (perpetual penalty); b)
  speaks only of penalties "com carácter perpétuo ou de duração indefinida" and only of extradition, so it lifts f)
  only (`art6n1eBlocks_ignores_guarantees`).
* Art. 31 n.º 3: "se algum ou alguns deles não preencherem a condição" is read as presupposing that at least one fact
  does meet n.º 2; extradition for sub-threshold facts alone is not admissible (`art31_subthreshold_facts_alone`).
  N.º 4 (four months left to serve) is read as an additional condition to n.º 2, not a substitute for it ("para
  qualquer desses efeitos" in n.º 2). N.º 6: a treaty can only lower the thresholds (`min`).
* Art. 38 n.º 5 / art. 64 n.º 3: "cessa se o pedido não for recebido no prazo de 18 dias" is read as: receipt at day 18
  is in time, the detention must cease after day 18. The 40-day limit is a maximum that applies only with "razões
  atendíveis". In art. 64 n.º 3 the 18-day release is read as not applying when the extradition request itself has
  already arrived (the information is then moot).
* Art. 52 n.º 2: "prorrogado até ao limite máximo de 25 dias" is read as an extension of up to 25 days on top of the 65
  days (total 90); the reading "25 days in total" would shorten, not extend, the period (`art52_extension_is_additional`).
  N.º 4: three months are added calendar-wise with the day clamped to the end of a shorter month.
* Art. 57 n.º 1: "dar vista a cada um dos dois juízes-adjuntos por 5 dias" can be successive (10 days) or simultaneous
  (5 days); art. 59 says "visto simultâneo" expressly, which suggests successive here. `relacaoPhaseDays` takes the
  reading as a parameter. Art. 58 n.º 3: the 10 days to answer are counted from the filing of the petition (the text
  gives no starting point).
* Art. 80: n.º 2 says "verificadas as condições do número anterior", so the grounds in n.º 2 add nothing to n.º 1 if
  n.º 1 alone suffices. Two readings are encoded (`art80AcceptReadingA`, `art80AcceptReadingB`) and
  `art80_readings_differ` gives a case where they differ; neither is picked as the model of the law.
* Art. 75 n.º 5: "este" is the consent; if it is given after the 10-day period of n.º 1, both periods run from it.

## Findings
None. (Checked: the periods of arts. 38, 48, 50, 51, 52, 55 to 59 and 63 are mutually coherent,
`provisional_path_fits_art63n3` and `relacao_phase_fits_art52`.)

## Left out
Competence and form without a decidable condition: art. 6 n.º 3 (factors to weigh), art. 16 n.º 7 (court for the auto),
art. 34 n.º 3 and 5, art. 38 n.os 2, 4, 6, art. 48 n.os 3 and 4, art. 50 n.º 1, art. 53 n.º 1, art. 59 n.º 2 (session),
art. 60 n.º 1 and 2 (first sentence), art. 61 n.º 5, art. 62 n.º 4, art. 63 n.os 2 and 5, art. 64 n.º 4,
art. 75 n.os 6 to 8.
-/

namespace Law.Acts.Lei_144_1999.P001

open Law

/-- A period of `limit` days has run out after `elapsed` days (act done on day `elapsed` is still in time at `limit`). -/
def lapsed (limit elapsed : Nat) : Bool := decide (limit < elapsed)

/-! ### Art. 6: negative requirements -/

/-- Facts relevant to art. 6; the letters follow the article. -/
structure Art6Facts where
  violatesEchr : Bool
  persecutionAim : Bool
  worsenedForSameReasons : Bool
  exceptionalCourt : Bool
  deathOrIrreversible : Bool
  perpetualOrIndefinite : Bool
  isExtradition : Bool
  commuted : Bool
  guaranteesSufficient : Bool
  conversionAccepted : Bool
  aid1fRelevance : Bool
  reciprocityGuaranteed : Bool
  art4n3Applies : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 6 n.º 1 e) and n.º 2 a), c), d) (vigor 1900-01-01). Death penalty or irreversible harm bars cooperation unless the requesting state commuted it, accepts conversion, or the request is the n.º 1 f) art. 1 aid. -/
def art6n1eBlocks (f : Art6Facts) : Bool :=
  f.deathOrIrreversible && !(f.commuted || f.conversionAccepted || f.aid1fRelevance)

/-- Source: Lei 144/1999 [corpo] art. 6 n.º 1 f) and n.º 2 a), b), c), d) and n.º 3 (vigor 1900-01-01). Perpetual or indefinite penalty bars cooperation unless commuted, converted, aid under art. 1 n.º 1 f), or (extradition only) sufficient guarantees are offered. -/
def art6n1fBlocks (f : Art6Facts) : Bool :=
  f.perpetualOrIndefinite &&
    !(f.commuted || (f.isExtradition && f.guaranteesSufficient) || f.conversionAccepted || f.aid1fRelevance)

/-- Source: Lei 144/1999 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Request is also refused when reciprocity is not guaranteed, save the case of art. 4 n.º 3. -/
def art6n4Blocks (f : Art6Facts) : Bool := !f.reciprocityGuaranteed && !f.art4n3Applies

/-- Source: Lei 144/1999 [corpo] art. 6 n.º 1 a) to f), n.º 2 and n.º 4 (vigor 1900-01-01). The request is refused when any ground of n.º 1 (after the n.º 2 exceptions) or n.º 4 holds. -/
def art6Refused (f : Art6Facts) : Bool :=
  f.violatesEchr || f.persecutionAim || f.worsenedForSameReasons || f.exceptionalCourt ||
    art6n1eBlocks f || art6n1fBlocks f || art6n4Blocks f

/-- Source: Lei 144/1999 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Extradition refused on a ground of n.º 1 d), e) or f) triggers the cooperation mechanism of art. 32 n.º 5. -/
def art6n5TriggersArt32n5 (f : Art6Facts) : Bool :=
  f.isExtradition && (f.exceptionalCourt || art6n1eBlocks f || art6n1fBlocks f)

/-- A guarantee by the requesting state never cures a death-penalty / irreversible-harm ground (n.º 2 b) covers only
perpetual or indefinite penalties). This depends on reading b) as limited to f). -/
theorem art6n1eBlocks_ignores_guarantees (f : Art6Facts) (b : Bool) :
    art6n1eBlocks { f with guaranteesSufficient := b } = art6n1eBlocks f := by
  simp [art6n1eBlocks]

/-- For a cooperation other than extradition, guarantees never cure a perpetual-penalty ground. -/
theorem art6n1fBlocks_guarantees_only_extradition (f : Art6Facts) (b : Bool) (h : f.isExtradition = false) :
    art6n1fBlocks { f with guaranteesSufficient := b } = art6n1fBlocks f := by
  simp [art6n1fBlocks, h]

/-- The art. 32 n.º 5 mechanism is only triggered by a refused request. -/
theorem art6n5_implies_refused (f : Art6Facts) (h : art6n5TriggersArt32n5 f = true) : art6Refused f = true := by
  cases f
  simp_all [art6n5TriggersArt32n5, art6Refused]
  grind

/-! ### Art. 16: specialty rule -/

/-- Source: Lei 144/1999 [corpo] art. 16 n.º 4 a) (vigor 1900-01-01). Immunity ends when the person, able to leave, does not do so within 45 days, or voluntarily returns. -/
def art16n4aCeases (couldLeave : Bool) (daysSincePossibility : Nat) (returnedVoluntarily : Bool) : Bool :=
  (couldLeave && lapsed 45 daysSincePossibility) || returnedVoluntarily

/-- Source: Lei 144/1999 [corpo] art. 16 n.º 4 b) (vigor 1900-01-01). Immunity ends when the authorising state, after hearing the person, consents to derogate. -/
def art16n4bCeases (stateConsents heardBefore : Bool) : Bool := stateConsents && heardBefore

/-- Source: Lei 144/1999 [corpo] art. 16 n.º 1, 2 and 4 (vigor 1900-01-01). The person may not be prosecuted or deprived of liberty for a fact other than the one in the request (anterior to presence or to departure), unless the immunity has ceased. -/
def art16Immune (otherFactPriorToPresence : Bool) (immunityCeased : Bool) : Bool :=
  otherFactPriorToPresence && !immunityCeased

/-- Source: Lei 144/1999 [corpo] art. 16 n.º 3 (vigor 1900-01-01). The transfer may be authorised only after the requesting state has given the guarantees of respect for the rule. -/
def art16n3TransferAuthorisable (guaranteesGiven : Bool) : Bool := guaranteesGiven

/-- Source: Lei 144/1999 [corpo] art. 16 n.º 5 and 6 (vigor 1900-01-01). Extension to other facts requires a new request, instructed as the act requires, with the auto of the person's declarations. -/
def art16n5ExtensionAdmissible (newRequestInstructed autoOfDeclarations : Bool) : Bool :=
  newRequestInstructed && autoOfDeclarations

/-- The 45-day cessation is monotone: once the immunity has ceased by staying, it stays ceased. -/
theorem art16n4a_monotone (c r : Bool) (d d' : Nat) (h : d ≤ d') (h' : art16n4aCeases c d r = true) :
    art16n4aCeases c d' r = true := by
  simp only [art16n4aCeases, lapsed, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  rcases h' with ⟨hc, hd⟩ | hr
  · exact Or.inl ⟨hc, by omega⟩
  · exact Or.inr hr

/-- Day 45 is still within the period; day 46 is not. -/
theorem art16n4a_cliff : art16n4aCeases true 45 false = false ∧ art16n4aCeases true 46 false = true := by
  decide

/-! ### Art. 31: extradition -/

/-- Purpose of the extradition (n.º 1). -/
inductive Purpose where
  | procedure
  | sentence
  deriving DecidableEq, Repr

/-- Effective threshold: the statutory value, lowered by a treaty if it sets a lower one (n.º 6). -/
def effectiveThreshold (statutory : Nat) (treaty : Option Nat) : Nat :=
  match treaty with
  | some t => min statutory t
  | none => statutory

/-- A fact: maximum deprivation of liberty (months) under the Portuguese law and under the requesting state's law; `none`
= not punishable with deprivation of liberty. -/
abbrev Art31Fact := Option Nat × Option Nat

/-- Source: Lei 144/1999 [corpo] art. 31 n.º 2 and n.º 6 (vigor 1900-01-01). A fact is extraditable by itself when punishable under both laws with deprivation of liberty of maximum not below one year (or the lower treaty threshold). -/
def art31n2Meets (thrMonths : Nat) (p : Art31Fact) : Bool :=
  match p.1, p.2 with
  | some a, some b => decide (thrMonths ≤ a) && decide (thrMonths ≤ b)
  | _, _ => false

/-- Source: Lei 144/1999 [corpo] art. 31 n.º 3 (vigor 1900-01-01). With several facts, those punishable under both laws with deprivation of liberty may also be included, provided some fact meets n.º 2. -/
def art31ExtraditableFacts (thrMonths : Nat) (facts : List Art31Fact) : List Art31Fact :=
  if facts.any (art31n2Meets thrMonths) then facts.filter (fun p => p.1.isSome && p.2.isSome) else []

/-- Source: Lei 144/1999 [corpo] art. 31 n.º 4 and n.º 6 (vigor 1900-01-01). For serving a sentence, at least four months (or the lower treaty threshold) must remain; for procedure nothing is required. -/
def art31n4Ok (purpose : Purpose) (remainingMonths : Nat) (treatyRemaining : Option Nat) : Bool :=
  match purpose with
  | .procedure => true
  | .sentence => decide (effectiveThreshold 4 treatyRemaining ≤ remainingMonths)

/-- Source: Lei 144/1999 [corpo] art. 31 n.º 1, 2, 4, 5 and 6 (vigor 1900-01-01). Extradition is admissible when the requesting state is competent, some fact meets the threshold and, for a sentence, enough time remains (also for surrender to the international bodies of art. 1 n.º 2, n.º 5). -/
def art31Admissible (requestingStateCompetent : Bool) (purpose : Purpose) (treatyMax : Option Nat)
    (facts : List Art31Fact) (remainingMonths : Nat) (treatyRemaining : Option Nat) : Bool :=
  requestingStateCompetent && facts.any (art31n2Meets (effectiveThreshold 12 treatyMax)) &&
    art31n4Ok purpose remainingMonths treatyRemaining

/-- Without the treaty, the threshold is exactly one year on both sides. -/
theorem art31n2_cliff (a b : Nat) :
    art31n2Meets 12 (some a, some b) = true ↔ 12 ≤ a ∧ 12 ≤ b := by
  simp [art31n2Meets]

/-- Facts below the threshold cannot be extradited alone: n.º 3 does not create an independent ground. -/
theorem art31_subthreshold_facts_alone (thr : Nat) (facts : List Art31Fact)
    (h : facts.any (art31n2Meets thr) = false) : art31ExtraditableFacts thr facts = [] := by
  simp [art31ExtraditableFacts, h]

/-- A treaty can only lower the thresholds. -/
theorem effectiveThreshold_le (s : Nat) (t : Option Nat) : effectiveThreshold s t ≤ s := by
  cases t <;> simp [effectiveThreshold]
  exact Nat.min_le_left _ _

/-! ### Art. 34: re-extradition -/

/-- Source: Lei 144/1999 [corpo] art. 34 n.º 1, 2 and 4 (vigor 1900-01-01). Re-extradition is forbidden unless authorised after hearing the person, or the person stayed more than 45 days able to leave or returned, or a treaty dispenses with consent. -/
def art34ReextraditionAllowed (authorisationGranted heardBefore : Bool) (couldLeave : Bool) (daysSincePossibility : Nat)
    (returnedVoluntarily treatyDispensesConsent : Bool) : Bool :=
  (authorisationGranted && heardBefore) || art16n4aCeases couldLeave daysSincePossibility returnedVoluntarily ||
    treatyDispensesConsent

/-- With no authorisation, no treaty and no stay, re-extradition is forbidden (n.º 1). -/
theorem art34_default_forbidden (d : Nat) (h : d ≤ 45) :
    art34ReextraditionAllowed false false true d false false = false := by
  simp [art34ReextraditionAllowed, art16n4aCeases, lapsed]
  omega

/-! ### Art. 38 and 62 to 64: provisional detention -/

/-- Content of a request for provisional detention (n.º 3). -/
structure ProvisionalRequest where
  warrantOrConviction : Bool
  summaryOfFacts : Bool
  timeAndPlace : Bool
  legalProvisions : Bool
  identityNationalityLocation : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 38 n.º 3 (vigor 1900-01-01). The request must indicate the warrant or conviction, summarise the facts with time and place, cite the legal provisions and give the available identity data. -/
def art38n3Complete (r : ProvisionalRequest) : Bool :=
  r.warrantOrConviction && r.summaryOfFacts && r.timeAndPlace && r.legalProvisions && r.identityNationalityLocation

/-- Source: Lei 144/1999 [corpo] art. 38 n.º 8 (vigor 1900-01-01). The request is granted only without doubt about the requesting authority's competence and with the n.º 3 elements. -/
def art38n8Admissible (doubtAboutCompetence : Bool) (r : ProvisionalRequest) : Bool :=
  !doubtAboutCompetence && art38n3Complete r

/-- Source: Lei 144/1999 [corpo] art. 38 n.º 5 (vigor 1900-01-01). Days within which the extradition request must arrive: 18, up to 40 if the requesting state invokes reasons that justify it. -/
def art38n5Limit (justified : Bool) : Nat := if justified then 40 else 18

/-- Source: Lei 144/1999 [corpo] art. 38 n.º 5 (vigor 1900-01-01). The detention must cease once the limit has passed without receipt of the extradition request (`receiptDay` counted from the detention). -/
def art38n5MustCease (justified : Bool) (receiptDay : Option Nat) (today : Nat) : Bool :=
  (match receiptDay with
    | some r => lapsed (art38n5Limit justified) r
    | none => true) && lapsed (art38n5Limit justified) today

/-- Source: Lei 144/1999 [corpo] art. 38 n.º 7 (vigor 1900-01-01). Cessation does not prevent a new detention and the extradition if the request is received later. -/
def art38n7NewDetentionAllowed (requestLaterReceived : Bool) : Bool := requestLaterReceived

/-- Source: Lei 144/1999 [corpo] art. 62 n.º 1, 2 and 3 (vigor 1900-01-01). The relator orders the provisional detention after certifying authenticity, regularity and admissibility; the detainee is presented to the MP within 48 hours; a release warrant issues when art. 38 n.º 5 requires cessation. -/
def art62n1Orderable (authentic regular admissible : Bool) : Bool := authentic && regular && admissible

/-- Source: Lei 144/1999 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Maximum hours between the detention and presentation to the MP at the Relação for hearing. -/
def art62n2Hours : Nat := 48

/-- Source: Lei 144/1999 [corpo] art. 62 n.º 3 (vigor 1900-01-01). A release warrant is issued when the detention must cease under art. 38 n.º 5. -/
def art62n3ReleaseWarrant (justified : Bool) (receiptDay : Option Nat) (today : Nat) : Bool :=
  art38n5MustCease justified receiptDay today

/-- Source: Lei 144/1999 [corpo] art. 64 n.º 3 (vigor 1900-01-01). Day (from the detention) on which the person must be released if nothing more arrives: day 18 without the foreign authority's positive information (or when it comes after day 18), day 40 with positive information but no request; `none` when the request arrived in time. -/
def art64n3ReleaseDay (infoDay requestDay : Option Nat) : Option Nat :=
  let inTime := fun (limit : Nat) => match requestDay with | some r => decide (r ≤ limit) | none => false
  if inTime 18 then none
  else
    match infoDay with
    | some i => if i ≤ 18 then (if inTime 40 then none else some 40) else some 18
    | none => some 18

/-- A justified extension only delays the cessation: whenever detention must cease with the 40-day limit, it must
cease with the 18-day limit. -/
theorem art38n5_justification_only_delays (r : Option Nat) (t : Nat)
    (h : art38n5MustCease true r t = true) : art38n5MustCease false r t = true := by
  cases r <;> simp [art38n5MustCease, art38n5Limit, lapsed] at * <;> omega

/-- A request received in time (day 18) never leads to cessation at day 19, even without justification. -/
theorem art38n5_receipt_on_day_18 : art38n5MustCease false (some 18) 19 = false := by decide

/-- If the request arrives on time, art. 64 n.º 3 never orders release. -/
theorem art64n3_request_in_time (i : Option Nat) (r : Nat) (h : r ≤ 18) :
    art64n3ReleaseDay i (some r) = none := by
  simp [art64n3ReleaseDay, h]

/-- Release day is always 18 or 40: the 40-day figure is the outer bound, as in art. 38 n.º 5. -/
theorem art64n3_release_bounded (i r : Option Nat) (d : Nat) (h : art64n3ReleaseDay i r = some d) :
    d = 18 ∨ d = 40 := by
  cases i <;> cases r <;> simp only [art64n3ReleaseDay] at h <;> repeat (first | (split at h) | simp_all)

/-! ### Art. 48, 50: administrative phase -/

/-- Source: Lei 144/1999 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Latest day for the PGR to submit its information to the Minister, counted from receipt of the (regular, well-instructed) request: 20 days. -/
def art48n1PgrDeadline (receivedDay : Nat) : Nat := receivedDay + 20

/-- Source: Lei 144/1999 [corpo] art. 48 n.º 2 (vigor 1900-01-01). Latest day for the Minister to decide: the 10 days after the submission. -/
def art48n2MinisterDeadline (submittedDay : Nat) : Nat := submittedDay + 10

/-- Source: Lei 144/1999 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Maximum days of the art. 48 process: 15 if the person is detained, otherwise 20 + 10. -/
def art48TotalLimit (detained : Bool) : Nat := if detained then 15 else 30

/-- Source: Lei 144/1999 [corpo] art. 50 n.º 2 (vigor 1900-01-01). The MP must promote the request within 48 hours of its receipt at the Relação. -/
def art50n2MpOnTime (hoursSinceReceipt : Nat) : Bool := decide (hoursSinceReceipt ≤ 48)

/-- Without detention the Minister decides by day 30 at the latest, if the PGR kept its deadline. -/
theorem art48_total (r s : Nat) (h : s ≤ art48n1PgrDeadline r) :
    art48n2MinisterDeadline s ≤ r + art48TotalLimit false := by
  simp [art48n2MinisterDeadline, art48n1PgrDeadline, art48TotalLimit] at *
  omega

/-- For a detained person the whole process lasts at most 15 days, less than the PGR's own 20-day period: n.º 1's 20 days
cannot be used in full (art. 63 n.º 1 prevails). -/
theorem art48_detained_cuts_pgr_period : art48TotalLimit true < 20 := by decide

/-! ### Art. 51, 63 n.º 4: preliminary order and detention -/

/-- Outcome of the preliminary order. -/
inductive Liminar where
  | archive
  | proceed
  deriving DecidableEq, Repr

/-- Measures against the extraditando. -/
inductive Measure where
  | none
  | surveillance
  | detentionWarrant
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 51 n.º 1 and art. 63 n.º 4 (vigor 1900-01-01). Days for the relator's preliminary order: 10, reduced to 3 for a person detained provisionally. -/
def art51n1Days (reducedByArt63n4 : Bool) : Nat := if reducedByArt63n4 then 3 else 10

/-- Source: Lei 144/1999 [corpo] art. 51 n.º 2 and art. 63 n.º 4 (vigor 1900-01-01). Days of visto for each adjunct judge when the relator proposes archiving: 5, reduced to 3. -/
def art51n2ViewDays (reducedByArt63n4 : Bool) : Nat := if reducedByArt63n4 then 3 else 5

/-- Source: Lei 144/1999 [corpo] art. 51 n.º 3 and 4 (vigor 1900-01-01). If the case proceeds, a detention warrant is delivered to the MP; if complementary information is needed, only surveillance is ordered, but detention is possible when necessary and there are serious indications that the request will succeed. -/
def art51Measure (d : Liminar) (needsComplementaryInfo detentionNecessary seriousIndications : Bool) : Measure :=
  match d with
  | .archive => .none
  | .proceed =>
    if !needsComplementaryInfo || (detentionNecessary && seriousIndications) then .detentionWarrant else .surveillance

/-- Detention while information is outstanding requires both necessity and serious indications. -/
theorem art51_detention_with_info_needs_both (n s : Bool)
    (h : art51Measure .proceed true n s = .detentionWarrant) : n = true ∧ s = true := by
  cases n <;> cases s <;> simp_all [art51Measure]

/-- An archived case never carries a detention measure. -/
theorem art51_archive_no_measure (a b c : Bool) : art51Measure .archive a b c = .none := rfl

/-! ### Art. 52: detention periods -/

/-- Source: Lei 144/1999 [corpo] art. 52 n.º 1 and n.º 2 (vigor 1900-01-01). Days within which the Relação must give its final decision: 65, plus up to 25 when no non-detentive measure is admissible. -/
def art52RelacaoLimit (noNonDetentiveMeasureAdmissible : Bool) : Nat :=
  65 + (if noNonDetentiveMeasureAdmissible then 25 else 0)

/-- Source: Lei 144/1999 [corpo] art. 52 n.º 1 and n.º 2 (vigor 1900-01-01). The detention must cease and be replaced by another measure when the Relação has not decided by the limit (`days` since the detention took effect). -/
def art52RelacaoMustReplace (noAlt decisionGiven : Bool) (days : Nat) : Bool :=
  !decisionGiven && lapsed (art52RelacaoLimit noAlt) days

/-- Source: Lei 144/1999 [corpo] art. 52 n.º 3 (vigor 1900-01-01). After an appeal from the Relação's decision granting extradition the detention subsists, but not beyond 80 days from the appeal without a decision. -/
def art52n3MustEnd (appealDecided : Bool) (daysSinceAppeal : Nat) : Bool :=
  !appealDecided && lapsed 80 daysSinceAppeal

/-- `n` months after `t`, with the day clamped to the length of the month reached. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 144/1999 [corpo] art. 52 n.º 4 (vigor 1900-01-01). With an appeal to the Constitutional Court, the detention cannot go beyond three months from its filing. -/
def art52n4Exceeded (filed today : Date) : Bool := decide (addMonths filed 3 < today)

/-- The extension of n.º 2 lengthens the period; read as a 25-day total it would be shorter than n.º 1's 65 days. -/
theorem art52_extension_is_additional (b : Bool) : 65 ≤ art52RelacaoLimit b ∧ art52RelacaoLimit true = 90 := by
  cases b <;> simp [art52RelacaoLimit]

/-- A decided case is never replaced. -/
theorem art52_decided_never_replaced (b : Bool) (d : Nat) : art52RelacaoMustReplace b true d = false := by
  simp [art52RelacaoMustReplace]

/-- Three months from the end of November: clamped to the end of February. -/
example : addMonths ⟨2025, 11, 30⟩ 3 = ⟨2026, 2, 28⟩ := by decide

/-! ### Art. 53 to 59: judicial phase -/

/-- Source: Lei 144/1999 [corpo] art. 53 n.º 2 (vigor 1900-01-01). Maximum hours between the detention and presentation to the MP for personal hearing. -/
def art53n2Hours : Nat := 48

/-- Source: Lei 144/1999 [corpo] art. 53 n.º 3 and 4 (vigor 1900-01-01). The judge appoints a defender if the extraditando has no lawyer; the notice for the hearing must be personal and warn of the right to lawyer and interpreter. -/
def art53HearingValid (hasLawyer defenderAppointed personalNotice warnedOfLawyerAndInterpreter : Bool) : Bool :=
  (hasLawyer || defenderAppointed) && personalNotice && warnedOfLawyerAndInterpreter

/-- Where the detainee is presented. -/
inductive Venue where
  | ministerioPublicoRelacao
  | ministerioPublicoFirstInstance
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 53 n.º 5 and 6 (vigor 1900-01-01). If the Relação cannot assess the detention, the detainee is presented to the MP at the first-instance court of the Relação's seat, which hears only to validate and maintain it. -/
def art53Venue (relacaoCanAssess : Bool) : Venue :=
  if relacaoCanAssess then .ministerioPublicoRelacao else .ministerioPublicoFirstInstance

/-- First working day strictly after `d` (searching up to `fuel` days), for the working-day calendar `isWd`. -/
def nextWorkingDay (isWd : Date → Bool) (d : Date) : Nat → Option Date
  | 0 => none
  | n + 1 => if isWd (d.addDays 1) then some (d.addDays 1) else nextWorkingDay isWd (d.addDays 1) n

/-- Source: Lei 144/1999 [corpo] art. 53 n.º 6 (vigor 1900-01-01). Day on which the MP must have the extraditando presented to the Relação: the first working day after the validation hearing. -/
def art53n6PresentationDay (isWd : Date → Bool) (hearing : Date) : Option Date := nextWorkingDay isWd hearing 400

/-- The oppositon ground admitted by art. 55 n.º 2. -/
inductive OppositionGround where
  | notTheRequestedPerson
  | prerequisitesNotMet
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 55 n.º 1 and 2 (vigor 1900-01-01). Opposition is in time within 8 days of the hearing, with at most 10 witnesses, and may rest only on wrong identity or lack of prerequisites. -/
def art55OppositionAdmissible (daysSinceHearing witnesses : Nat) (g : OppositionGround) : Bool :=
  decide (daysSinceHearing ≤ 8) && decide (witnesses ≤ 10) && (g != .other)

/-- Source: Lei 144/1999 [corpo] art. 55 n.º 3 (vigor 1900-01-01). The MP has 5 days of visto and the same limit of 10 witnesses. -/
def art55n3MpViewDays : Nat := 5

/-- Source: Lei 144/1999 [corpo] art. 55 n.º 3 (vigor 1900-01-01). Witness limit for the MP's requests. -/
def art55n3WitnessesOk (witnesses : Nat) : Bool := decide (witnesses ≤ 10)

/-- Source: Lei 144/1999 [corpo] art. 55 n.º 5 (vigor 1900-01-01). Evidence may be replaced until the day before it is produced, if that causes no adjournment. -/
def art55n5SubstitutionAllowed (daysBeforeProduction : Nat) (causesAdjournment : Bool) : Bool :=
  decide (1 ≤ daysBeforeProduction) && !causesAdjournment

/-- Source: Lei 144/1999 [corpo] art. 56 n.º 1 and 2 (vigor 1900-01-01). Evidence is taken within 15 days; then the MP and the defence successively have 5 days of visto each for allegations. -/
def art56Days (evidence : Nat) : Bool := decide (evidence ≤ 15)

/-- Source: Lei 144/1999 [corpo] art. 56 n.º 2 (vigor 1900-01-01). Total days of allegations (MP, then defence). -/
def art56AllegationDays : Nat := 5 + 5

/-- Source: Lei 144/1999 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Days of the relator's examination (10) plus the visto of the two adjunct judges, 5 days each, successively (10) or simultaneously (5). -/
def art57n1Days (successiveViews : Bool) : Nat := 10 + (if successiveViews then 5 + 5 else 5)

/-- Source: Lei 144/1999 [corpo] art. 58 n.º 1, 2 and 3 (vigor 1900-01-01). Appeal within 10 days; the petition must contain the allegations or the appeal is deserted; the other party answers within 10 days. -/
def art58AppealValid (daysSinceDecision : Nat) (petitionHasAllegations : Bool) : Bool :=
  decide (daysSinceDecision ≤ 10) && petitionHasAllegations

/-- Source: Lei 144/1999 [corpo] art. 58 n.º 4 (vigor 1900-01-01). Day the case goes to the STJ: when the last allegation is filed (the answer, if within 10 days of the petition) or when the 10 days end. -/
def art58ForwardDay (petitionDay : Nat) (answerDay : Option Nat) : Nat :=
  match answerDay with
  | some a => if a ≤ petitionDay + 10 then a else petitionDay + 10
  | none => petitionDay + 10

/-- Source: Lei 144/1999 [corpo] art. 59 n.º 1 (vigor 1900-01-01). Days at the STJ before judgment: the relator 10 days for the draft, then 8 days of simultaneous visto. -/
def art59n1Days : Nat := 10 + 8

/-- Source: Lei 144/1999 [corpo] art. 59 n.º 2 (vigor 1900-01-01). Latest day for the case to go back down: three days after it becomes final. -/
def art59n2BaixaDeadline (finalDay : Nat) : Nat := finalDay + 3

/-- Days of the Relação phase from the effective detention to the last visto, with all periods at their maximum:
hearing (48 h), opposition 8, MP 5, evidence 15, allegations 5 + 5, relator and vistos. -/
def relacaoPhaseDays (successiveViews : Bool) : Nat :=
  art53n2Hours / 24 + 8 + art55n3MpViewDays + 15 + art56AllegationDays + art57n1Days successiveViews

/-- The maximum Relação phase fits in the 65 days of art. 52 n.º 1 under either reading of art. 57 (60 or 55 days),
leaving the court at least 5 days for the session of art. 57 n.º 2. -/
theorem relacao_phase_fits_art52 (b : Bool) : relacaoPhaseDays b + 5 ≤ art52RelacaoLimit false := by
  cases b <;> decide

/-- The two readings of art. 57 n.º 1 differ by exactly five days. -/
theorem art57_readings_differ : art57n1Days true = art57n1Days false + 5 := by decide

/-- The appeal to the STJ, from the answer to the last visto (10 + 18 days), fits in the 80 days of art. 52 n.º 3. -/
theorem appeal_chain_fits_art52n3 : 10 + art59n1Days ≤ 80 := by decide

/-! ### Art. 60, 61: delivery and removal -/

/-- Source: Lei 144/1999 [corpo] art. 60 n.º 2 (vigor 1900-01-01). The date of delivery is set at most 20 days after the decision becomes final. -/
def art60n2DeliveryDateOk (daysAfterFinal : Nat) : Bool := decide (daysAfterFinal ≤ 20)

/-- Source: Lei 144/1999 [corpo] art. 60 n.º 1 (vigor 1900-01-01). A certificate of the final decision ordering extradition is necessary and sufficient title for the delivery. -/
def art60n1TitleValid (certificateOfFinalDecision : Bool) : Bool := certificateOfFinalDecision

/-- Source: Lei 144/1999 [corpo] art. 61 n.º 2 and 3 (vigor 1900-01-01). Day on which the extraditado is released if nobody appears: 20 days after the agreed date, extended by the time force majeure requires, at most 20 days. -/
def art61ReleaseDay (agreedDay needed : Nat) (forceMajeure : Bool) : Nat :=
  agreedDay + 20 + (if forceMajeure then min needed 20 else 0)

/-- Source: Lei 144/1999 [corpo] art. 61 n.º 4 (vigor 1900-01-01). A new request may be disregarded for a person who was not removed within the period of n.º 2 (or n.º 3). -/
def art61n4NewRequestMayBeDisregarded (agreedDay needed : Nat) (forceMajeure : Bool) (removalDay : Option Nat) : Bool :=
  match removalDay with
  | some r => decide (art61ReleaseDay agreedDay needed forceMajeure < r)
  | none => true

/-- From the decision becoming final, the person can be held at most 20 + 20 + 20 = 60 days before delivery. -/
theorem art61_max_detention_after_final (final delivery needed : Nat) (fm : Bool) (h : art60n2DeliveryDateOk (delivery - final) = true)
    (h0 : final ≤ delivery) : art61ReleaseDay delivery needed fm ≤ final + 60 := by
  simp [art60n2DeliveryDateOk, art61ReleaseDay] at *
  cases fm <;> simp <;> omega

/-! ### Art. 63: deadlines for the detained -/

/-- Source: Lei 144/1999 [corpo] art. 63 n.º 3 (vigor 1900-01-01). The detention must cease if the request has not been presented to the court within 60 days of the detention. -/
def art63n3MustReplace (requestPresented : Bool) (daysSinceDetention : Nat) : Bool :=
  !requestPresented && lapsed 60 daysSinceDetention

/-- Source: Lei 144/1999 [corpo] art. 63 n.º 4 (vigor 1900-01-01). The art. 52 n.º 1 period counts from the presentation of the request to the court, not from the detention. -/
def art63n4Art52Start (presentationDay : Nat) : Nat := presentationDay

/-- The deadlines of provisional detention are coherent: a request received at the latest on day 40 (art. 38 n.º 5), 15
days for the administrative phase (art. 63 n.º 1) and 48 hours for the MP (art. 50 n.º 2) fit in 60 days (art. 63 n.º 3). -/
theorem provisional_path_fits_art63n3 : art38n5Limit true + art48TotalLimit true + 48 / 24 ≤ 60 := by decide

/-- Along that path the person can be held at most 60 + 90 = 150 days before the Relação decides. -/
theorem provisional_path_max_before_appeal : 60 + art52RelacaoLimit true = 150 := by decide

/-! ### Art. 67: re-delivery -/

/-- Source: Lei 144/1999 [corpo] art. 67 n.º 1 (vigor 1900-01-01). The relator orders execution of the detention warrant after verifying its regularity and that it concerns a person already extradited. -/
def art67n1MayOrder (regular alreadyExtradited : Bool) : Bool := regular && alreadyExtradited

/-- Source: Lei 144/1999 [corpo] art. 67 n.º 2 (vigor 1900-01-01). Within 8 days of the detention the extradited person may oppose re-delivery on the ground that the requesting state broke the conditions of the extradition, with at most 5 witnesses. -/
def art67n2OppositionAdmissible (daysSinceDetention witnesses : Nat) (violatedConditions : Bool) : Bool :=
  decide (daysSinceDetention ≤ 8) && decide (witnesses ≤ 5) && violatedConditions

/-! ### Art. 75: consent -/

/-- Source: Lei 144/1999 [corpo] art. 75 n.º 1 and 5 (vigor 1900-01-01). Last day (from the detention) to communicate the consent: 10 days after the detention, or 10 days after the consent if it was given later. -/
def art75CommunicationDay (consentDay : Nat) : Nat := if consentDay ≤ 10 then 10 else consentDay + 10

/-- Source: Lei 144/1999 [corpo] art. 75 n.º 3 and 5 (vigor 1900-01-01). Last day for the judge's homologating decision and its communication: 20 days after the consent. -/
def art75HomologationDay (consentDay : Nat) : Nat := consentDay + 20

/-- Source: Lei 144/1999 [corpo] art. 75 n.º 2 and 4 (vigor 1900-01-01). The judge must inform the person of the waiver of specialty (where admissible) and the effects on re-extradition, with a record in the auto. -/
def art75ConsentValid (informedOfSpecialty informedOfReextradition recorded : Bool) : Bool :=
  informedOfSpecialty && informedOfReextradition && recorded

/-- The homologation deadline is never before the communication deadline. -/
theorem art75_homologation_after_communication (c : Nat) : art75CommunicationDay c ≤ art75HomologationDay c := by
  simp [art75CommunicationDay, art75HomologationDay]
  split <;> omega

/-- Late consent (after day 10) moves the communication deadline to ten days after the consent. -/
theorem art75_late_consent (c : Nat) (h : 10 < c) : art75CommunicationDay c = c + 10 := by
  simp [art75CommunicationDay]
  omega

/-! ### Art. 78-C: dual criminality -/

/-- Source: Lei 144/1999 [corpo] art. 78-C (vigor 2021-12-16). Dual criminality (EU-Iceland/Norway art. 3 n.º 2; EU-UK art. 599 n.º 2) is waived under reciprocity when the offence is on the agreement's list and punishable in the issuing state with deprivation of liberty of maximum not below three years (36 months). -/
def art78CDualCriminalityWaived (reciprocity listedOffence : Bool) (issuingMaxMonths : Nat) : Bool :=
  reciprocity && listedOffence && decide (36 ≤ issuingMaxMonths)

/-- The three-year cliff: 35 months do not waive, 36 do. -/
theorem art78C_cliff : art78CDualCriminalityWaived true true 35 = false ∧ art78CDualCriminalityWaived true true 36 = true := by
  decide

/-- Both conditions and reciprocity are necessary. -/
theorem art78C_needs_all (r l : Bool) (m : Nat) (h : art78CDualCriminalityWaived r l m = true) :
    r = true ∧ l = true ∧ 36 ≤ m := by
  simp [art78CDualCriminalityWaived] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-! ### Art. 80: proceedings in Portugal -/

/-- Maximum penalty for the fact. -/
inductive Penalty where
  | custodial (maxMonths : Nat)
  | fine (maxCents : Cents)
  deriving DecidableEq, Repr

/-- Facts of a request to take over proceedings. -/
structure Art80Facts where
  extraditionExcluded : Bool
  noDoubleProsecutionGuarantee : Bool
  crimeInBothLaws : Bool
  penalty : Penalty
  isPortuguese : Bool
  habitualResidenceInPortugal : Bool
  serveJusticeOrRehabilitation : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 80 n.º 1 d) (vigor 1900-01-01). Custodial maximum of at least one year, or fine maximum of at least 30 units of account (`uc` in cents). -/
def art80n1dOk (uc : Cents) : Penalty → Bool
  | .custodial m => decide (12 ≤ m)
  | .fine c => decide (30 * uc ≤ c)

/-- Source: Lei 144/1999 [corpo] art. 80 n.º 1 and n.º 4 (vigor 1900-01-01). All conditions a) to f) hold; e) (Portuguese, or foreign with habitual residence in Portugal) may be waived in the n.º 4 cases (art. 32 n.º 4) when the circumstances advise it. -/
def art80n1Ok (uc : Cents) (f : Art80Facts) (art32n4Case circumstancesAdvise : Bool) : Bool :=
  f.extraditionExcluded && f.noDoubleProsecutionGuarantee && f.crimeInBothLaws && art80n1dOk uc f.penalty &&
    (f.isPortuguese || f.habitualResidenceInPortugal || (art32n4Case && circumstancesAdvise)) &&
    f.serveJusticeOrRehabilitation

/-- Source: Lei 144/1999 [corpo] art. 80 n.º 2 a) to d) (vigor 1900-01-01). Grounds that allow acceptance: already prosecuted in Portugal for another fact of equal gravity with presence guaranteed; extradition denied to a resident foreigner; requesting state cannot ensure presence but Portugal can; requesting state cannot execute a sentence even by extradition but Portugal can. -/
def art80n2Ground (alreadyProsecutedSameGravityPresenceGuaranteed extraditionDeniedToResident presenceOnlyInPortugal executionOnlyInPortugal : Bool) : Bool :=
  alreadyProsecutedSameGravityPresenceGuaranteed || extraditionDeniedToResident || presenceOnlyInPortugal ||
    executionOnlyInPortugal

/-- Source: Lei 144/1999 [corpo] art. 80 n.º 1 and n.º 3 (vigor 1900-01-01). Reading A: the conditions of n.º 1 suffice, unless the matter is within Portuguese jurisdiction by another rule (n.º 3). -/
def art80AcceptReadingA (n1 competentByOtherRule : Bool) : Bool := n1 && !competentByOtherRule

/-- Source: Lei 144/1999 [corpo] art. 80 n.º 2 and n.º 3 (vigor 1900-01-01). Reading B: besides n.º 1, one of the grounds of n.º 2 is needed ("pode ainda aceitar-se"). -/
def art80AcceptReadingB (n1 n2 competentByOtherRule : Bool) : Bool := n1 && n2 && !competentByOtherRule

/-- The readings differ when n.º 1 holds and no n.º 2 ground exists. -/
theorem art80_readings_differ :
    ∃ n1 n2 c, art80AcceptReadingA n1 c ≠ art80AcceptReadingB n1 n2 c :=
  ⟨true, false, false, by decide⟩

/-- Reading B is never wider than reading A. -/
theorem art80_B_implies_A (n1 n2 c : Bool) (h : art80AcceptReadingB n1 n2 c = true) :
    art80AcceptReadingA n1 c = true := by
  cases n1 <;> cases n2 <;> cases c <;> simp_all [art80AcceptReadingA, art80AcceptReadingB]

/-- A fine is judged by 30 units of account exactly: one cent less is not enough. -/
theorem art80n1d_fine_cliff (uc : Cents) :
    art80n1dOk uc (.fine (30 * uc)) = true ∧ art80n1dOk uc (.fine (30 * uc - 1)) = false := by
  simp [art80n1dOk]
  omega

end Law.Acts.Lei_144_1999.P001
