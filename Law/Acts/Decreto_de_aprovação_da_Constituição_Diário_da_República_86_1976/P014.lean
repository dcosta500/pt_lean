import Law.Common
import Law.CRP.Referendo

/-!
# Constituição da República Portuguesa (act `Decreto de aprovação da Constituição - Diário da República 86/1976`), batch 014

Text read from `data/dre.sqlite3`, ctx `corpo`; "CRP" below abbreviates the act.

## Articles formalized
* art. 256 (instituição em concreto das regiões administrativas: framework law, national and regional questions,
  no effect of the regional answers after a national "no", consultation under the art. 115 regime).
* art. 278 (fiscalização preventiva: who may ask about what, 8-day request windows, standstill on organic laws,
  25-day deadline of the Court, shortened only for the President's requests).
* art. 279 (efeitos da decisão: mandatory veto, expunge or confirm by the qualified majority, new review after
  reformulation, treaties).
* art. 281 (fiscalização abstracta: grounds a)-d), requesters a)-g), generalisation after three concrete cases).
* art. 285 (initiative of the Deputados; other projects within thirty days).
* art. 293 (framework law on reprivatisations: absolute majority in office, principles a)-e); SMEs n.º 2).

## Modelling choices and readings
* Days are natural numbers counted by the caller; "no prazo de N dias a contar de t" = an act on day `d` with
  `t ≤ d ≤ t + N`. Art. 278 n.º 7 "sem que decorram oito dias após a respectiva recepção" = promulgation only on
  a day strictly after `receipt + 8`.
* "maioria de dois terços dos Deputados presentes, desde que superior à maioria absoluta dos Deputados em
  efectividade de funções" = `3·yes ≥ 2·present ∧ 2·yes > inOffice`; "um quinto / um décimo" = at least that
  fraction; "maioria absoluta dos Deputados em efectividade de funções" = `2·yes > inOffice`.
* Art. 256 n.º 1 "maioria dos cidadãos eleitores que se tenham pronunciado" = more "sim" than "não" among the
  valid answers (`yes > no`). N.º 3 applies "com as devidas adaptações, o regime decorrente do artigo 115.º";
  the binding-turnout rule of art. 115 n.º 11 is reused from `Law.CRP.Referendo.binding`. Whether it is one of the
  "devidas adaptações" is not settled by the text, so both readings are given and compared
  (`turnout_reading_differs`).
* Facts left to judgment or to the law (the framework law of art. 255 exists, "motivo de urgência", "em regra e
  preferencialmente", the reformulation of a diploma) are `Bool` inputs.
* Art. 281 n.º 2 f) says "um décimo dos Deputados" without "em efectividade de funções" (art. 278 n.º 4 says it);
  the caller passes the relevant count.
* Art. 281 n.º 3 "em três casos concretos" = at least three.

## Notes (not findings)
* `standstill_covers_request_window`: if the AR President sends the organic-law decree no later than the President
  receives it, every timely request of n.º 6 falls inside the n.º 7 standstill, so n.ºs 4-7 fit together.
* `turnout_reading_differs`: under the literal n.º 1 a region can be instituted on a national consultation with
  very low turnout; applying art. 115 n.º 11 through n.º 3 blocks it. A reading question, not a defect.
* The overlap between the requesters of art. 278 n.º 4 and the President's general power of n.º 1 is intended
  ("além deste").

## Findings
None.

## Left out
Art. 256 n.º 3's organic law and the President's decision on the AR proposal (procedure); art. 278 n.º 5 (AR
President's notice) only as the start of the n.º 6 clock; art. 293 n.º 1 d) percentage (fixed by law).
-/

namespace Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P014

open Law

/-! ## Art. 256 -/

/-- Answers to one question of the consultation (only "sim"/"não" counts for the majority) plus blank/null ballots
and the registered electorate, as in `Law.CRP.Referendo.Result`. -/
abbrev Answers := Law.CRP.Referendo.Result

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256 n.º 1 (vigor 1997-10-05). Favourable vote: a majority of the electors who
pronounced themselves answered yes. -/
def favourable (a : Answers) : Prop := a.yes > a.no

instance (a : Answers) : Decidable (favourable a) := inferInstanceAs (Decidable (_ > _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256 n.ºs 1 e 2 (vigor 1997-10-05). Literal reading: a region is instituted in concreto
only if the framework law of the preceding article exists, the national question is favourable and that region's own question
is favourable; after a non-favourable national answer the regional answers have no effect (n.º 2). -/
def regionInstituted (frameworkLaw : Bool) (national regional : Answers) : Prop :=
  frameworkLaw = true ∧ favourable national ∧ favourable regional

instance (f : Bool) (n r : Answers) : Decidable (regionInstituted f n r) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256 n.º 2 (vigor 1997-10-05). The regional answers produce effects only if the
majority of participants pronounced favourably on the national question. -/
def regionalAnswersEffective (national : Answers) : Prop := favourable national

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256 n.º 3 (vigor 1997-10-05). Reading in which the referendum regime applied "com as
devidas adaptações" includes the national referendum's binding-turnout rule (`Law.CRP.Referendo.binding`: more
voters than half the registered electors) for each question. -/
def regionInstitutedWithTurnout (frameworkLaw : Bool) (national regional : Answers) : Prop :=
  regionInstituted frameworkLaw national regional ∧
  Law.CRP.Referendo.binding national ∧ Law.CRP.Referendo.binding regional

/-- A national "no" or a tie blocks every region, whatever its own result. -/
theorem national_no_blocks (f : Bool) (n r : Answers) (h : n.yes ≤ n.no) : ¬ regionInstituted f n r := by
  unfold regionInstituted favourable; omega

/-- Institution implies the regional answers were effective (n.ºs 1 and 2 agree). -/
theorem instituted_effective (f : Bool) (n r : Answers) (h : regionInstituted f n r) :
    regionalAnswersEffective n := h.2.1

/-- The two readings of n.º 3 differ: with 1 000 000 registered electors, one "sim" against none nationally and in
the region institutes the region literally, but not if art. 115 n.º 11 applies. -/
theorem turnout_reading_differs :
    regionInstituted true ⟨1000000, 1, 0, 0, 0⟩ ⟨100000, 1, 0, 0, 0⟩ ∧
    ¬ regionInstitutedWithTurnout true ⟨1000000, 1, 0, 0, 0⟩ ⟨100000, 1, 0, 0, 0⟩ := by
  refine ⟨by decide, ?_⟩
  intro h; have := h.2.1
  simp [Law.CRP.Referendo.binding, Law.CRP.Referendo.Result.voters] at this

/-! ## Art. 278 -/

/-- What was sent for promulgation, ratification or signature. -/
inductive Diploma
  | treaty
  | lawOrDecreeLaw
  | organicLaw
  | internationalAgreement
  | regionalLegislativeDecree
  deriving DecidableEq, Repr

/-- Who asks the Tribunal Constitucional for preventive review. -/
inductive Requester
  | president
  | representative
  | primeMinister
  /-- Deputados to the AR signing the request. -/
  | deputies (signatories : Nat)
  deriving Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278 n.ºs 1, 2 e 4 (vigor 2004-07-29). The President for treaties, decrees to be
promulgated as law (organic or not) or decree-law and international agreements; the Representantes da República for
regional legislative decrees; for organic laws also the Prime Minister or one fifth of the Deputados in office. -/
def mayRequest (who : Requester) (d : Diploma) (inOffice : Nat) : Prop :=
  match who, d with
  | .president, .regionalLegislativeDecree => False
  | .president, _ => True
  | .representative, .regionalLegislativeDecree => True
  | .primeMinister, .organicLaw => True
  | .deputies s, .organicLaw => 5 * s ≥ inOffice
  | _, _ => False

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278 n.ºs 3, 5 e 6 (vigor 2004-07-29). Last day of the request: receipt + 8 for the
President and the Representantes; for the Prime Minister and the Deputados, 8 days from the date on which the AR
President sent the decree (of which he informs them, n.º 5). -/
def requestDeadline (who : Requester) (receipt sent : Nat) : Nat :=
  match who with
  | .primeMinister | .deputies _ => sent + 8
  | _ => receipt + 8

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278 n.ºs 3 e 6 (vigor 2004-07-29). A request is timely between the start of the clock
and its last day. -/
def requestTimely (who : Requester) (receipt sent day : Nat) : Prop :=
  (match who with
   | .primeMinister | .deputies _ => sent
   | _ => receipt) ≤ day ∧ day ≤ requestDeadline who receipt sent

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278 n.º 7 (vigor 2004-07-29). An organic-law decree may be promulgated only after the
8 days following receipt have run and, if review was requested, after the Court has ruled. -/
def mayPromulgateOrganic (receipt day : Nat) (requested ruled : Bool) : Prop :=
  receipt + 8 < day ∧ (requested = true → ruled = true)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278 n.º 8 (vigor 2004-07-29). Days the Court has: 25; for requests under n.º 1 (the
President's) the President may shorten it for urgency (`urgent`, `shortened`). -/
def courtDays (who : Requester) (d : Diploma) (urgent : Bool) (shortened : Nat) : Nat :=
  match who, d with
  | .president, .regionalLegislativeDecree => 25
  | .president, _ => if urgent then min shortened 25 else 25
  | _, _ => 25

/-- The Court never has more than 25 days, and only a President's request can give it fewer. -/
theorem courtDays_bounds (who : Requester) (d : Diploma) (u : Bool) (k : Nat) :
    courtDays who d u k ≤ 25 ∧ (courtDays who d u k < 25 → who matches .president) := by
  cases who <;> cases d <;> cases u <;> simp [courtDays] <;> omega

/-- The n.º 7 standstill covers every timely n.º 6 request when the decree was sent no later than received. -/
theorem standstill_covers_request_window (who : Requester) (receipt sent req day : Nat) (hs : sent ≤ receipt)
    (ht : requestTimely who receipt sent req) (hp : mayPromulgateOrganic receipt day false true) : req < day := by
  unfold requestTimely requestDeadline at ht
  unfold mayPromulgateOrganic at hp
  cases who <;> simp at ht <;> omega

/-- One fifth of 230 Deputados in office is 46. -/
theorem fifth_230 (s : Nat) : mayRequest (.deputies s) .organicLaw 230 ↔ 46 ≤ s := by
  simp [mayRequest]; omega

/-! ## Art. 279 -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279 n.ºs 2 e 4 (vigor 2004-07-29). Two thirds of the Deputados present, provided it is
more than the absolute majority of the Deputados in office (members of the organ that approved the diploma). -/
def qualifiedMajority (inOffice present yes : Nat) : Prop := 3 * yes ≥ 2 * present ∧ 2 * yes > inOffice

instance (n p y : Nat) : Decidable (qualifiedMajority n p y) := inferInstanceAs (Decidable (_ ∧ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279 n.ºs 1 e 2 (vigor 2004-07-29). After the Court finds a norm of a decree or
agreement unconstitutional, it must be vetoed and returned; it can be promulgated or signed only if the approving
organ expunged the norm or confirmed it by the qualified majority. Without such a finding, art. 279 does not bar it. -/
def mayPromulgateAfterReview (foundUnconstitutional expunged : Bool) (inOffice present yes : Nat) : Prop :=
  foundUnconstitutional = false ∨ expunged = true ∨ qualifiedMajority inOffice present yes

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279 n.º 3 (vigor 2004-07-29). A reformulated diploma may again be sent for preventive
review of any of its norms by the President or the Representante. -/
def mayRequestAfterReformulation (reformulated : Bool) : Bool := reformulated

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279 n.º 4 (vigor 2004-07-29). A treaty with a norm found unconstitutional can be
ratified only if the Assembleia approves it by the qualified majority (no expunging route). -/
def treatyMayBeRatified (foundUnconstitutional : Bool) (inOffice present yes : Nat) : Prop :=
  foundUnconstitutional = false ∨ qualifiedMajority inOffice present yes

/-- Exact vote count: `max ⌈2·present/3⌉ (inOffice/2 + 1)`. -/
theorem qualified_iff_min (n p y : Nat) : qualifiedMajority n p y ↔ (2 * p + 2) / 3 ≤ y ∧ n / 2 + 1 ≤ y := by
  unfold qualifiedMajority; omega

/-- With 230 in office the absolute-majority proviso (116 votes) is strictly the harder constraint exactly when at
most 172 Deputados are present (from 173 present, two thirds of those present already needs at least 116). -/
theorem proviso_binds_230 (p : Nat) : (2 * p + 2) / 3 < 116 ↔ p ≤ 172 := by omega

/-- With 230 in office and all present, 154 confirm and 153 do not. -/
theorem confirm_230 : qualifiedMajority 230 230 154 ∧ ¬ qualifiedMajority 230 230 153 := by decide

/-- A treaty, unlike a decree, cannot be saved by expunging: without the majority it stays unratifiable. -/
theorem treaty_no_expunge (n p y : Nat) (h : ¬ qualifiedMajority n p y) :
    mayPromulgateAfterReview true true n p y ∧ ¬ treatyMayBeRatified true n p y := by
  simp [mayPromulgateAfterReview, treatyMayBeRatified, h]

/-! ## Art. 281 -/

/-- Grounds of art. 281 n.º 1. -/
inductive Ground
  /-- a) any norm. -/
  | unconstitutionality
  /-- b) norm of a legislative act violating a law with reinforced value. -/
  | reinforcedLaw
  /-- c) norm of a regional diploma violating the regional statute. -/
  | regionalStatute
  /-- d) norm of a diploma of the organs of sovereignty violating a region's statutory rights. -/
  | regionRights
  deriving DecidableEq, Repr

/-- Kind of diploma containing the norm: issuer (organs of sovereignty or regional organs) and whether it is a
legislative act. -/
inductive NormSource
  | sovereignLegislativeAct
  | sovereignRegulation
  | regionalLegislativeAct
  | regionalRegulation
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281 n.º 1 (vigor 2004-07-29). Which ground can be declared for which kind of norm:
a) any norm; b) norms of legislative acts; c) norms of regional diplomas; d) norms of diplomas of the organs of
sovereignty. -/
def groundApplies (g : Ground) (s : NormSource) : Bool :=
  match g, s with
  | .unconstitutionality, _ => true
  | .reinforcedLaw, .sovereignLegislativeAct | .reinforcedLaw, .regionalLegislativeAct => true
  | .regionalStatute, .regionalLegislativeAct | .regionalStatute, .regionalRegulation => true
  | .regionRights, .sovereignLegislativeAct | .regionRights, .sovereignRegulation => true
  | _, _ => false

/-- Only unconstitutionality reaches every norm; each illegality ground covers exactly two of the four kinds. -/
theorem ground_coverage :
    (∀ s, groundApplies .unconstitutionality s = true) ∧
    (∀ g, g ≠ .unconstitutionality →
      ([NormSource.sovereignLegislativeAct, .sovereignRegulation, .regionalLegislativeAct, .regionalRegulation].filter
        (groundApplies g ·)).length = 2) := by
  refine ⟨fun s => by cases s <;> rfl, fun g h => by cases g <;> simp_all [groundApplies]⟩

/-- Requesters of art. 281 n.º 2. -/
inductive AbstractRequester
  | president | arPresident | primeMinister | ombudsman | attorneyGeneral
  /-- f) Deputados to the AR: signatories and the count of Deputados. -/
  | deputies (s n : Nat)
  /-- g) Representante, regional assembly, its president, president of the regional Government. -/
  | regionalOrgan
  /-- g) one tenth of the deputies of the regional assembly: signatories and members. -/
  | regionalDeputies (s n : Nat)
  deriving Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281 n.º 2 (vigor 2004-07-29). a)-f) may ask on any ground; the regional requesters of
g) only for unconstitutionality founded on violation of the regions' rights or illegality founded on violation of
the statute (`regionalBasis`). -/
def mayRequestAbstract (who : AbstractRequester) (regionalBasis : Bool) : Prop :=
  match who with
  | .deputies s n => 10 * s ≥ n
  | .regionalOrgan => regionalBasis = true
  | .regionalDeputies s n => 10 * s ≥ n ∧ regionalBasis = true
  | _ => True

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281 n.º 3 (vigor 2004-07-29). The Court also declares with general binding force a norm
it has judged unconstitutional or illegal in (at least) three concrete cases. -/
def generalisable (concreteCases : Nat) : Prop := concreteCases ≥ 3

/-- Any group able to ask for preventive review of an organic law (one fifth) can ask for abstract review. -/
theorem fifth_implies_tenth (s n : Nat) (h : mayRequest (.deputies s) .organicLaw n) :
    mayRequestAbstract (.deputies s n) false := by
  simp [mayRequest] at h; simp [mayRequestAbstract]; omega

/-- Regional requesters cannot act on a general ground. -/
theorem regional_needs_basis : ¬ mayRequestAbstract .regionalOrgan false ∧
    ∀ s n, ¬ mayRequestAbstract (.regionalDeputies s n) false := by
  simp [mayRequestAbstract]

/-! ## Art. 285 -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 285 n.º 1 (vigor 1989-08-07). Only Deputados have the initiative of revision. -/
def mayInitiateRevision (isDeputy : Bool) : Bool := isDeputy

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 285 n.º 2 (vigor 1989-08-07). After a first revision project is presented on day
`first`, any other must be presented by day `first + 30`; the window is anchored on the first project. -/
def otherProjectTimely (first day : Nat) : Prop := first ≤ day ∧ day ≤ first + 30

/-- A project presented on the last day does not reopen the window: a later one is still late. -/
theorem window_not_extended (first : Nat) :
    otherProjectTimely first (first + 30) ∧ ¬ otherProjectTimely first (first + 31) := by
  unfold otherProjectTimely; omega

/-! ## Art. 293 -/

/-- Reprivatisation method (n.º 1 a)). -/
inductive Method | publicTender | stockExchange | publicSubscription | other
  deriving DecidableEq, Repr

/-- Use of the proceeds (n.º 1 b)). -/
inductive Use | publicDebt | stateSectorDebt | nationalisationDebtService | newProductiveCapital | other
  deriving DecidableEq, Repr

/-- One reprivatisation operation, as constrained by art. 293 n.º 1. -/
structure Operation where
  method : Method
  /-- "em regra e preferencialmente": an exception is justified (judgment). -/
  exceptionJustified : Bool
  uses : List Use
  workersKeepRights : Bool
  workersPreferentialSubscription : Bool
  independentValuers : Nat

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293 n.º 1 a)-e) (vigor 2004-07-29). Principles: a) tender, stock-exchange offer or public
subscription, as a rule; b) proceeds only for the four listed uses; c) workers keep their rights and duties;
d) workers' preferential subscription; e) prior valuation by more than one independent entity. -/
def operationOk (o : Operation) : Prop :=
  (o.method ≠ .other ∨ o.exceptionJustified = true) ∧ (∀ u ∈ o.uses, u ≠ .other) ∧
  o.workersKeepRights = true ∧ o.workersPreferentialSubscription = true ∧ o.independentValuers > 1

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293 n.º 1 (vigor 2004-07-29). The framework law needs an absolute majority of the
Deputados in office and must observe the principles. -/
def frameworkLawValid (inOffice yes : Nat) (ops : List Operation) : Prop :=
  2 * yes > inOffice ∧ ∀ o ∈ ops, operationOk o

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293 n.º 2 (vigor 2004-07-29). Indirectly nationalised SMEs outside the basic sectors may
be reprivatised under the law. -/
def smeMayBeReprivatised (sme indirectlyNationalised outsideBasicSectors : Bool) : Bool :=
  sme && indirectlyNationalised && outsideBasicSectors

/-- A single valuer always fails principle e). -/
theorem single_valuer_fails (o : Operation) (h : o.independentValuers ≤ 1) : ¬ operationOk o := by
  intro ⟨_, _, _, _, h5⟩; omega

/-- With 230 in office the framework law needs 116 votes. -/
theorem framework_230 (y : Nat) : frameworkLawValid 230 y [] ↔ 116 ≤ y := by
  simp [frameworkLawValid]; omega

end Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P014
