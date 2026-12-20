import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 111-C/2017 (ATEX equipment): economic operators, notification, national safeguard, transition

## Articles formalized (text from `data/dre.sqlite3`)
* art. 7: manufacturer duties by product kind (component or not): d) EU declaration + CE only for
  non-components whose conformity was shown by the art. 14 procedure, e) written declaration for
  components, f) one copy per product except a bulk delivery to a single user, g) 10-year retention,
  k) explosion-protection marking except components.
* art. 8: validity of a written mandate (duties a) and b) of art. 7 not delegable; minimum content
  of n.º 3) and the mandatary's 10-year period.
* art. 9: when an importer may place a product on the market (n.º 1 and n.º 2 a)–e)); 10-year retention (m).
* art. 12: 10-year retention of supplier/customer identification from each trigger.
* art. 18: bodies may start only if no objection within the two weeks after notification (n.º 5);
  IPQ must restrict/suspend/withdraw on an IPAC report (n.º 6); reassignment of files (n.º 7).
* art. 23: channel for the application (n.ºs 1-2); IPQ asks IPAC within five days (n.º 3).
* art. 29: evaluation trigger (n.º 1), provisional measures on failure to correct in time (n.ºs 3, 8),
  EU communication when not limited to national territory (n.º 6), deemed justified after three months (n.º 12).
* art. 42: transitional making available / putting into service (placed by 2016-04-20) and validity of
  certificates (n.º 2).

## Modelling choices and readings
* Judgment facts ("motivos suficientes", "motivos para crer", "adequado", "grande quantidade",
  "se necessário", "sempre que considerado apropriado") are Bool inputs.
* Periods in years/months end per Código Civil art. 279.º c), reused from `Law.Civil.GeralObrigacoes`
  (`addYears`, `addMonths`). Art. 23's "cinco dias" and art. 18's "duas semanas" are counted as
  calendar days (the articles state no counting rule).
* Duties of art. 7 that apply to every product (a)-c), g)-j), l)-q)) are not enumerated one by one;
  `art7Applies` returns `true` for them.

## Findings
* `art42_1_literal_vacuous`, `art42_1_readings_differ`: depends on the reading. Art. 42 n.º 1 lets
  products covered by Directive 94/9/CE and placed by 2016-04-20 be made available if they are
  «conformes com o disposto no presente decreto-lei».
  - the conformity is with the new rules of this DL: the transitional rule grants nothing that a
    conforming product does not already have, and a product that conforms only to the old rules
    (DL 112/96, which art. 43 revokes «Sem prejuízo do disposto no artigo anterior») has no
    transitional cover;
  - the conformity can be the one that the old certificates show, since n.º 2 makes those issued
    under Directive 94/9/CE «válidos e eficazes para os efeitos do presente decreto-lei»: that
    product is covered (`art42_1_old`) and the rule has an effect. No defect.

## Notes (not findings)
* Art. 9 n.º 2 c) cites «artigos 16.º e 17.º» for the CE marking *and* the declaration; the declaration
  is regulated in art. 15 (art. 16 only refers to Reg. 765/2008 art. 30). Art. 7 d) cites arts. 15 and 16
  for marking, whose detailed rules are in art. 17. Neither slip changes a rule.
* Art. 8 n.º 3 a) counts the mandatary's 10 years from placing «no mercado nacional», art. 7 g) from
  placing «no mercado»; the dates coincide when the first placing is in Portugal.
* Art. 42 n.º 2 covers 2014/34/UE certificates issued «após a data referida» (2016-04-20); earlier ones
  under 2014/34/UE are not mentioned, but that directive's procedures applied only from that date.
* Products placed on the market between 2016-04-21 and the DL's entry into force under DL 112/96 are
  outside art. 42 n.º 1 under either reading (`art42_1_window_uncovered`); this follows the date chosen.
* Art. 17 n.º 5 a) is "ver documento original" in the DB; not needed here.

## Left out
The content of the duties themselves (annex II requirements, technical documentation of annexes III-IX),
the information lists of art. 29 n.ºs 10-11 (modelled only as the n.º 11 classification).
-/

namespace Law.Acts.DL_111_C_2017.P007
open Law

/-! ## Art. 7 — manufacturer duties -/

inductive MfrDuty
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q
  deriving DecidableEq, Repr

/-- Source: DL 111-C/2017 [decreto] art. 7 (vigor 1900-01-01). Which duties apply: d) and k) only to
non-components, e) only to components (d)/e) also need conformity shown by the art. 14 procedure);
the others to every product. -/
def art7Applies (isComponent conformityShownArt14 : Bool) : MfrDuty → Bool
  | .d => !isComponent && conformityShownArt14
  | .e => isComponent && conformityShownArt14
  | .k => !isComponent
  | _ => true

/-- Source: DL 111-C/2017 [decreto] art. 7 f) (vigor 1900-01-01). Copies of the declaration required for
a delivery of `n` products: one per product, or a single copy for a bulk delivery to one user. -/
def art7CopiesRequired (n : Nat) (bulkToSingleUser : Bool) : Nat :=
  if bulkToSingleUser && n > 0 then 1 else n

/-- Source: DL 111-C/2017 [decreto] art. 7 g) (vigor 1900-01-01). Documentation and declaration kept 10 years from placing on the market. -/
def art7RetentionEnd (placed : Date) : Date := Law.Civil.GeralObrigacoes.addYears placed 10

/-- Exactly one of the declarations d)/e) is due once conformity is shown; none otherwise (e.g. an
art. 14 n.º 6 authorisation without a procedure). Components never carry the k) marking. -/
theorem art7_one_declaration (comp : Bool) :
    (art7Applies comp true .d != art7Applies comp true .e) ∧
    (art7Applies comp false .d = false ∧ art7Applies comp false .e = false) ∧
    (art7Applies true true .k = false) := by
  cases comp <;> decide

/-- The bulk exception never requires more copies than products. -/
theorem art7_copies_le (n : Nat) (b : Bool) : art7CopiesRequired n b ≤ n := by
  unfold art7CopiesRequired; split <;> simp_all; omega

/-! ## Art. 8 — mandataries -/

structure Mandate where
  written : Bool
  delegated : List MfrDuty
  keepsDocs10y : Bool      -- n.º 3 a)
  providesInfo : Bool      -- n.º 3 b)
  cooperates : Bool        -- n.º 3 c)

/-- Source: DL 111-C/2017 [decreto] art. 8 (vigor 1900-01-01). Written (n.º 1); duties a) and b) of art. 7 not delegable (n.º 2); minimum content (n.º 3). -/
def art8Valid (m : Mandate) : Bool :=
  m.written && !(m.delegated.any (fun x => x == .a || x == .b)) &&
  m.keepsDocs10y && m.providesInfo && m.cooperates

/-- Source: DL 111-C/2017 [decreto] art. 8 n.º 3 a) (vigor 1900-01-01). Mandatary keeps documents 10 years from placing on the national market. -/
def art8RetentionEnd (placedNational : Date) : Date := Law.Civil.GeralObrigacoes.addYears placedNational 10

theorem art8_techdoc_not_delegable (m : Mandate) (h : MfrDuty.b ∈ m.delegated) : art8Valid m = false := by
  have : m.delegated.any (fun x => x == .a || x == .b) = true :=
    List.any_eq_true.mpr ⟨.b, h, by decide⟩
  simp [art8Valid, this]

/-! ## Art. 9 — importers -/

structure ImporterCheck where
  conforms : Bool                  -- n.º 1
  reasonToBelieveNonconform : Bool -- n.º 2 e)
  assessmentApplied : Bool         -- a)
  techDocDrawn : Bool              -- b)
  ceMarkAffixed : Bool             -- c), "sempre que aplicável"
  declarationAndDocs : Bool        -- c)
  mfrDutiesJtoL : Bool             -- d): art. 7 j)-l)

/-- Source: DL 111-C/2017 [decreto] art. 9 n.ºs 1 e 2 a)-e) (vigor 1900-01-01). May the importer place
the product on the market? CE marking is required only for non-components (art. 14 n.º 3). -/
def art9MayPlace (isComponent : Bool) (c : ImporterCheck) : Bool :=
  c.conforms && !c.reasonToBelieveNonconform && c.assessmentApplied && c.techDocDrawn &&
  (isComponent || c.ceMarkAffixed) && c.declarationAndDocs && c.mfrDutiesJtoL

/-- Source: DL 111-C/2017 [decreto] art. 9 n.º 2 m) (vigor 1900-01-01). Importer keeps the declaration 10 years from placing on the market. -/
def art9RetentionEnd (placed : Date) : Date := Law.Civil.GeralObrigacoes.addYears placed 10

/-- A component never fails for lack of CE marking; any other product does. -/
theorem art9_ce_only_noncomponents (c : ImporterCheck) :
    art9MayPlace true { c with ceMarkAffixed := false } = art9MayPlace true c ∧
    art9MayPlace false { c with ceMarkAffixed := false } = false := by
  cases c; simp [art9MayPlace]

/-! ## Art. 12 — identification of economic operators -/

/-- Source: DL 111-C/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Record kept 10 years from the date
the product was supplied to the operator (a)) or the date the operator supplied it (b)). -/
def art12RetentionEnd (triggerDate : Date) : Date := Law.Civil.GeralObrigacoes.addYears triggerDate 10

/-- Source: DL 111-C/2017 [decreto] art. 12 (vigor 1900-01-01). Must the record still be kept on `today`? -/
def art12MustKeep (triggerDate today : Date) : Bool := decide (today ≤ art12RetentionEnd triggerDate)

/-! ## Art. 18 — notifying authority -/

/-- Source: DL 111-C/2017 [decreto] art. 18 n.º 5 (vigor 1900-01-01). A body may start once the two weeks
following notification have run without objection from the Commission or the Member States. -/
def art18MayStart (notified today : Date) (objection : Option Date) : Bool :=
  let end_ := Date.addDays notified 14
  decide (end_ < today) &&
  match objection with
  | some o => !(decide (notified ≤ o) && decide (o ≤ end_))
  | none => true

/-- Source: DL 111-C/2017 [decreto] art. 18 n.º 6 (vigor 1900-01-01). IPQ must restrict, suspend or withdraw
the notification when IPAC reports that the body no longer meets art. 20 or fails its obligations. -/
def art18IPQMustAct (ipacReported failsArt20 failsObligations : Bool) : Bool :=
  ipacReported && (failsArt20 || failsObligations)

/-- Source: DL 111-C/2017 [decreto] art. 18 n.º 7 (vigor 1900-01-01). IPQ must have the body's files taken over
by another notified body after a restriction, suspension, withdrawal or cessation of activity. -/
def art18MustReassignFiles (restrictedSuspendedWithdrawn ceased : Bool) : Bool :=
  restrictedSuspendedWithdrawn || ceased

/-- No body may start within the two weeks, whatever happens with objections. -/
theorem art18_not_before_two_weeks (n t : Date) (o : Option Date) (h : t ≤ Date.addDays n 14) :
    art18MayStart n t o = false := by
  have : ¬ Date.addDays n 14 < t := fun h' => by
    have h1 : (Date.addDays n 14).key < t.key := h'
    have h2 : t.key ≤ (Date.addDays n 14).key := h
    omega
  simp [art18MayStart, this]

/-! ## Art. 23 — application for notification -/

/-- Source: DL 111-C/2017 [decreto] art. 23 n.ºs 1-2 (vigor 1900-01-01). Valid channel: Balcão do
Empreendedor, or any other legal means when the platforms are unavailable. -/
def art23ValidChannel (viaBalcao platformUnavailable otherLegalMeans : Bool) : Bool :=
  viaBalcao || (platformUnavailable && otherLegalMeans)

/-- Source: DL 111-C/2017 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Last day for IPQ to ask IPAC for the accreditation certificate (5 days after submission). -/
def art23IPQDeadline (submitted : Date) : Date := Date.addDays submitted 5

/-! ## Art. 29 — national safeguard procedure -/

/-- Source: DL 111-C/2017 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Evaluation is due when there are sufficient
reasons to consider a risk to health or safety of persons, domestic animals or property. -/
def art29EvaluationDue (riskPersons riskAnimals riskProperty sufficientReasons : Bool) : Bool :=
  sufficientReasons && (riskPersons || riskAnimals || riskProperty)

/-- Source: DL 111-C/2017 [decreto] art. 29 n.ºs 3 e 8 (vigor 1900-01-01). Provisional measures are due when the
evaluation found non-compliance and the operator did not take corrective measures by the deadline set. -/
def art29ProvisionalDue (evaluated nonCompliant : Bool) (deadline : Date) (corrected : Option Date)
    (today : Date) : Bool :=
  evaluated && nonCompliant && decide (deadline < today) &&
  match corrected with
  | some c => decide (deadline < c)
  | none => true

/-- Source: DL 111-C/2017 [decreto] art. 29 n.º 6 (vigor 1900-01-01). Communication to the Commission and Member
States is due when the non-compliance is not limited to national territory. -/
def art29MustInformEU (nonCompliant limitedToNational : Bool) : Bool := nonCompliant && !limitedToNational

/-- Source: DL 111-C/2017 [decreto] art. 29 n.º 11 (vigor 1900-01-01). Cause of the non-compliance to be indicated. -/
inductive NonComplianceCause
  | productRequirements      -- a)
  | harmonisedStandardDefect -- b)
  deriving DecidableEq, Repr

/-- Source: DL 111-C/2017 [decreto] art. 29 n.º 12 (vigor 1900-01-01). Deemed justified if no objection within three months of receipt. -/
def art29DeemedJustified (received : Date) (objection : Option Date) (today : Date) : Bool :=
  let end_ := Law.Civil.GeralObrigacoes.addMonths received 3
  decide (end_ < today) &&
  match objection with
  | some o => decide (end_ < o)
  | none => true

/-- A correction made by the deadline always prevents provisional measures. -/
theorem art29_timely_correction (e n : Bool) (dl c t : Date) (h : c ≤ dl) :
    art29ProvisionalDue e n dl (some c) t = false := by
  have : ¬ dl < c := fun h' => by
    have h1 : dl.key < c.key := h'
    have h2 : c.key ≤ dl.key := h
    omega
  simp [art29ProvisionalDue, this]

/-! ## Art. 42 — transitional rule -/

/-- Cut-off date of art. 42 n.º 1. -/
def art42Cutoff : Date := ⟨2016, 4, 20⟩

/-- Baseline: a product conforming to this DL may be made available (arts. 7 and 9 n.º 1). -/
def generalMayMakeAvailable (conformsDL : Bool) : Bool := conformsDL

/-- Source: DL 111-C/2017 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Literal reading: product covered by
94/9/CE, conforming «com o disposto no presente decreto-lei», placed by 2016-04-20. -/
def art42_1_literal (covered94_9 conformsDL : Bool) (placed : Date) : Bool :=
  covered94_9 && conformsDL && decide (placed ≤ art42Cutoff)

/-- Source: DL 111-C/2017 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Other reading, supported by
n.º 2: conforming with Directive 94/9/CE (the old regime), placed by 2016-04-20. -/
def art42_1_old (covered94_9 conforms94_9 : Bool) (placed : Date) : Bool :=
  covered94_9 && conforms94_9 && decide (placed ≤ art42Cutoff)

/-- Source: DL 111-C/2017 [decreto] art. 42 n.º 2 (vigor 1900-01-01). Certificates are valid if issued under
94/9/CE, or under 2014/34/UE after 2016-04-20. -/
def art42_2CertificateValid (under94_9 under2014_34 : Bool) (issued : Date) : Bool :=
  under94_9 || (under2014_34 && decide (art42Cutoff < issued))

/-- Finding that depends on the reading: if the conformity of n.º 1 is with the new rules of this
DL, n.º 1 permits nothing that the general rule does not already permit. No defect under
`art42_1_old`. -/
theorem art42_1_literal_vacuous (c k : Bool) (p : Date) :
    art42_1_literal c k p = true → generalMayMakeAvailable k = true := by
  cases c <;> cases k <;> simp [art42_1_literal, generalMayMakeAvailable]

/-- The two readings on one case: a product conforming only to 94/9/CE and placed in 2015 is covered
by `art42_1_old` and not by `art42_1_literal`. -/
theorem art42_1_readings_differ :
    art42_1_old true true ⟨2015, 6, 1⟩ = true ∧
    art42_1_literal true false ⟨2015, 6, 1⟩ = false ∧
    generalMayMakeAvailable false = false := by decide

/-- Products placed after the cut-off (e.g. under DL 112/96 before this DL entered into force) are outside
n.º 1 on both readings. -/
theorem art42_1_window_uncovered (c k : Bool) :
    art42_1_old c k ⟨2017, 1, 1⟩ = false ∧ art42_1_literal c k ⟨2017, 1, 1⟩ = false := by
  cases c <;> cases k <;> decide

end Law.Acts.DL_111_C_2017.P007
