import Law.Common

/-!
# DL 96/2017 (private-service electrical installations), batch 007

## Articles formalized
* art. 2 g): an installation is temporary only if it is meant to last the minimum necessary and at most 2 years.
* art. 4: which document allows connection to the RESP / entry into operation (DGEG certificate, conformity
  declaration or termo, EIIEL inspection declaration), by type (art. 3 A/B/C) and power.
* art. 5: when a project by a projetista is mandatory (n.º 1 a) to f)); the counted power of n.º 3 (no
  simultaneity factors, own-branch separated parts excluded).
* art. 10: deficiency classes G / NG-1 / NG-2, supply barred by G, 60-day repair for NG-1, DGEG list deadline.
* art. 11: inspection-declaration validity (60 days for NG-1) and the need for a new declaration (G or NG-1).
* art. 12: required documents (with access-code substitution), 3 / 5 / 10 working-day periods, liminar rejection,
  dispensation of the vistoria by an EIIEL declaration presented within the payment period.
* art. 13: decision deadline (5 days) and outcome (refusal, grant with 60-day caducity, grant).
* art. 14: eligibility for provisional operation and its expiry (certificate or 6 months, whichever first).
* art. 15: installations that need a técnico responsável pela exploração (TRE).
* art. 16: TRE inspections (at least two a year, one in summer and one in winter); accident report in 5 working days.
* art. 19: installations subject to 5-yearly periodic inspection (only those without a TRE).
* art. 25: coima frames, halved for negligence; attempt uses the consummated frame.
* art. 27: split of coima revenue 60 / 30 / 10 %.
* art. 29: platform operational within 12 months of publication (2017-08-10).

Triaged: none.

## Modelling choices and readings
* Power is in VA (`Nat`): 3,45 kVA = 3450, 6,90 kVA = 6900, 10,35 kVA = 10350, 41,4 kVA = 41400.
  "potência", "potência instalada" and "potência a alimentar pela rede" are the same input `powerVA`.
* Art. 4 n.º 1 b) ii): "neste caso" limits the 6,90 kVA cap to residential locations; a temporary type C
  installation enters with a self-declaration whatever its power (`art4_temporary_any_power`).
* Art. 15 n.º 1 h) "igual superior a 250 kVA" is read as "igual ou superior"; g) (industrial) says "superior". At
  exactly 250 kVA an agricultural type C installation needs a TRE and an industrial one gets periodic inspection
  instead (`art15_250kVA_boundary`). Not a gap: both are still covered (`art15_19_industrial_covered`).
* Art. 15 n.º 1 d) iii) "restantes estabelecimentos recebendo público" covers the ERP kinds other than hospitals and
  covered car parks.
* Art. 13 n.º 2 "reprovar a instalação nos termos do artigo 10.º" = a grave deficiency (art. 10 n.º 2).
* Month arithmetic (art. 2 g), 14 n.º 4, 19 n.º 2, 29) clamps to the last day of a shorter month; the text gives
  no rule. Working-day counts are inputs (holidays are outside the DB). Art. 13 n.º 1 "cinco dias" is not stated in
  working days and is modelled as calendar days.
* Judgment calls (founded request, summer/winter month, "devidamente fundamentado", DGEG's "pode") are Bool inputs.

## Notes (not findings)
* Every installation that needs a DGEG certificate (art. 4 n.º 1 a)) also needs a TRE (art. 15 n.º 1 a), b)), so
  the "se aplicável" in art. 12 n.º 1 d) is always satisfied (`art4_certificate_implies_tre`).
* Type B installations are never subject to periodic inspection under art. 19 (`art19_never_typeB`).
* A type C hospital of 5.ª categoria is under periodic inspection whatever its power (`art19_hospital5`).

## Findings
* `art13_declaration_path_gap`: depends on the reading. Art. 13 n.º 2 refuses the request «se o
  relatório da vistoria reprovar a instalação», and n.º 3 gives the 60-day term «Se o relatório da
  vistoria mencionar deficiências não graves do tipo NG-1». Neither speaks of the inspection
  declaration, which replaces the vistoria (art. 12 n.º 8) and on which n.º 1 also has the DGEG
  decide.
  - art. 13 n.os 2 and 3 are the only grounds: a declaration that reports a grave or NG-1 deficiency
    leads to a certificate with no condition;
  - art. 13 is read with art. 11: with an NG-1 deficiency the declaration's «validade é de apenas 60
    dias» (n.º 3), and grave and NG-1 deficiencies «implicam a emissão de nova declaração que não
    mencione tais deficiências» (n.º 5), so the first one does not support the certificate. No
    defect.

## Left out
Art. 2 definitions other than g) (no decidable content); art. 4 n.º 2 (operator check "devidamente fundamentado"
modelled only as a Bool precondition); art. 5 n.º 2; art. 12 n.os 6, 7; art. 13 n.os 4, 5; art. 15 n.os 2 to 4;
art. 16 n.º 1 a), c) to h), n.º 2 (duties without a quantity); art. 19 n.os 3, 5; art. 27 n.os 1, 2 (competence);
the "especial atenuação" of art. 25 n.º 3 (general regime, outside this act).
-/

namespace Law.Acts.DL_96_2017.P007

open Law

/-! ## Calendar helper -/

/-- Add `k` months, clamping the day to the length of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Publication date of DL 96/2017 (DR n.º 154/2017, Série I, 2017-08-10). -/
def publication : Date := ⟨2017, 8, 10⟩

/-! ## Art. 2 g) -/

/-- Source: DL 96/2017 [corpo] art. 2 g) (vigor 2018-08-26). Temporary installation: in service for the minimum
time needed (judgment input) and never beyond 2 years from entry into service. -/
def isTemporary (minimumNecessary : Bool) (start finish : Date) : Bool :=
  minimumNecessary && decide (finish.key ≤ (addMonths start 24).key)

/-! ## Art. 3 classification (input) and art. 4 -/

/-- Types of art. 3 (A: own production / temporary / itinerant / safety; B: MT/AT/MAT; C: BT). -/
inductive InstType | A | B | C
  deriving DecidableEq, Repr

/-- Use of the installation, as needed by arts. 5, 15 and 19 (`cat` = RTIEBT category). -/
inductive Use
  | hospital (cat : Nat)
  | coveredParking (areaM2 : Nat)
  | showVenue (cat : Nat)
  | education (cat : Nat)
  | commercial (cat : Nat)
  | otherErp (cat : Nat)
  | campsiteOrMarina
  | bath
  | publicPool
  | constructionSite
  | industrial
  | agricultural
  | other
  deriving DecidableEq, Repr

structure Inst where
  type : InstType
  powerVA : Nat
  /-- art. 4 n.º 1 b) i): high-sensitivity residual-current devices integrated in the generator sets. -/
  highSensRCD : Bool := false
  temporary : Bool := false
  residential : Bool := false
  explosionRisk : Bool := false
  use : Use := .other
  /-- art. 15 n.º 1 f): construction site fed by a type A installation. -/
  fedByTypeA : Bool := false
  deriving Repr

inductive EntryDoc | dgegCertificate | conformityOrTermo | inspectionDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 96/2017 [corpo] art. 4 n.º 1 (vigor 2018-08-26). Document needed before connection to the RESP or
entry into operation: a) DGEG certificate for type A > 100 kVA and type B; b) conformity declaration / termo for
type A ≤ 100 kVA with integrated high-sensitivity RCDs, type C temporary, type C residential ≤ 6,90 kVA;
c) EIIEL inspection declaration otherwise. -/
def entryDoc (i : Inst) : EntryDoc :=
  match i.type with
  | .B => .dgegCertificate
  | .A =>
    if i.powerVA > 100000 then .dgegCertificate
    else if i.highSensRCD then .conformityOrTermo else .inspectionDeclaration
  | .C =>
    if i.temporary || (i.residential && decide (i.powerVA ≤ 6900)) then .conformityOrTermo
    else .inspectionDeclaration

/-- Source: DL 96/2017 [corpo] art. 4 n.º 1 (vigor 2018-08-26). Connection / operation is allowed only once the
required document is held; n.º 2: the operator's verification, when founded, is a condition for supply. -/
def mayConnect (i : Inst) (held : EntryDoc → Bool) (operatorCheckDemanded operatorCheckPassed : Bool) : Bool :=
  held (entryDoc i) && (!operatorCheckDemanded || operatorCheckPassed)

/-- Reading of b) ii): no power cap for temporary type C installations. -/
theorem art4_temporary_any_power (p : Nat) :
    entryDoc { type := .C, powerVA := p, temporary := true } = .conformityOrTermo := by
  simp [entryDoc]

/-- Cliff: a residential type C installation passes from self-declaration to inspection above 6,90 kVA. -/
theorem art4_residential_cliff :
    entryDoc { type := .C, powerVA := 6900, residential := true } = .conformityOrTermo ∧
    entryDoc { type := .C, powerVA := 6901, residential := true } = .inspectionDeclaration := by
  decide

/-! ## Art. 5 -/

/-- A part of a building's installation, for art. 5 n.º 3. -/
structure Part where
  powerVA : Nat
  ownBranch : Bool
  /-- no physical communication with the rest of the building, or communication through fire doors -/
  separated : Bool

/-- Source: DL 96/2017 [corpo] art. 5 n.º 3 (vigor 2018-08-26). Power counted for n.º 1 f): plain sum (no RTIEBT
simultaneity factors), excluding parts on their own branch that are separated from the rest. -/
def countedPower : List Part → Nat
  | [] => 0
  | p :: ps => (if p.ownBranch && p.separated then 0 else p.powerVA) + countedPower ps

theorem countedPower_le_sum (ps : List Part) : countedPower ps ≤ (ps.map (·.powerVA)).foldr (· + ·) 0 := by
  induction ps with
  | nil => simp [countedPower]
  | cons p ps ih => simp only [countedPower, List.map, List.foldr]; split <;> omega

/-- Source: DL 96/2017 [corpo] art. 5 n.º 1 (vigor 2018-08-26). Mandatory project: a) type A > 3,45 kVA if safety
or rescue, or feeding temporary installations > 41,40 kVA; b) type B; c) type C in show venues; d) explosion risk;
e) campsites and marinas; f) type C in buildings whose counted power exceeds 10,35 kVA. -/
def projectRequired (i : Inst) (safetyOrRescue feedsTemporary inBuilding : Bool) (buildingParts : List Part) :
    Bool :=
  (i.type == .A && ((safetyOrRescue && decide (i.powerVA > 3450)) ||
                    (feedsTemporary && decide (i.powerVA > 41400)))) ||
  i.type == .B ||
  (i.type == .C && (match i.use with | .showVenue _ => true | _ => false)) ||
  i.explosionRisk ||
  i.use == .campsiteOrMarina ||
  (i.type == .C && inBuilding && decide (countedPower buildingParts > 10350))

/-! ## Arts. 10 and 11 -/

inductive Deficiency | G | NG1 | NG2
  deriving DecidableEq, Repr

/-- Source: DL 96/2017 [corpo] art. 10 n.º 2 (vigor 1900-01-01). A grave deficiency bars (or interrupts) supply. -/
def supplyAllowed (ds : List Deficiency) : Bool := !ds.contains .G

/-- Source: DL 96/2017 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Maximum repair period: 60 days for NG-1; NG-2 is
only advisable at the next intervention; G stops supply at once (no period). -/
def repairDays : Deficiency → Option Nat
  | .NG1 => some 60
  | _ => none

/-- Source: DL 96/2017 [corpo] art. 10 n.º 4 (vigor 1900-01-01). DGEG must publish the deficiency list within
60 days of publication. -/
def dgegListDeadline : Date := publication.addDays 60

/-- Source: DL 96/2017 [corpo] art. 11 n.º 3 (vigor 2018-01-01). A declaration mentioning an NG-1 deficiency is valid
only 60 days from its availability and lapses at the end. -/
def declarationValid (ds : List Deficiency) (madeAvailable today : Date) : Bool :=
  if ds.contains .NG1 then decide (today.toDays ≤ madeAvailable.toDays + 60) else true

/-- Source: DL 96/2017 [corpo] art. 11 n.º 5 (vigor 2018-01-01). G or NG-1 requires a new declaration free of them. -/
def needsNewDeclaration (ds : List Deficiency) : Bool := ds.contains .G || ds.contains .NG1

/-- NG-2 alone never forces a new declaration nor limits its validity. -/
theorem art11_ng2_only (n : Nat) (a t : Date) :
    needsNewDeclaration (List.replicate n .NG2) = false ∧ declarationValid (List.replicate n .NG2) a t = true := by
  have hG : (List.replicate n Deficiency.NG2).contains .G = false := by
    induction n with
    | zero => rfl
    | succ k ih => simp [List.replicate_succ]
  have hN : (List.replicate n Deficiency.NG2).contains .NG1 = false := by
    induction n with
    | zero => rfl
    | succ k ih => simp [List.replicate_succ]
  simp only [needsNewDeclaration, declarationValid, hG, hN]; simp

/-! ## Arts. 12 and 13 -/

/-- A document is present if submitted or already on the platform (access code, art. 12 n.º 2). -/
structure Doc where
  submitted : Bool := false
  onPlatform : Bool := false

def Doc.present (d : Doc) : Bool := d.submitted || d.onPlatform

/-- Source: DL 96/2017 [corpo] art. 12 n.º 1 (vigor 2018-08-26). Source: DL 96/2017 [corpo] art. 12 n.º 2
(vigor 2018-08-26). The certificate request is complete: ficha and project termo when a project was required (art. 5),
execution declaration / termo with ficha de execução, TRE termo and report when art. 15 applies. -/
def requestComplete (projectReq treReq : Bool) (ficha termoProjeto execucao termoExploracao : Doc) : Bool :=
  (!projectReq || (ficha.present && termoProjeto.present)) && execucao.present &&
  (!treReq || termoExploracao.present)

/-- Source: DL 96/2017 [corpo] art. 12 n.º 3 (vigor 2018-08-26). Liminar rejection: incomplete and the missing items
not supplied within 3 working days (`suppliedAfterWD = none` if never supplied). -/
def rejectedLiminarly (complete : Bool) (suppliedAfterWD : Option Nat) : Bool :=
  !complete && (match suppliedAfterWD with | none => true | some k => decide (k > 3))

/-- Source: DL 96/2017 [corpo] art. 12 n.º 4 (vigor 2018-08-26). Source: DL 96/2017 [corpo] art. 12 n.º 5
(vigor 2018-08-26). Fee paid within 5 working days; vistoria within 10 working days of payment. -/
def feePaidInTime (wd : Nat) : Bool := decide (wd ≤ 5)
def vistoriaInTime (wdAfterPayment : Nat) : Bool := decide (wdAfterPayment ≤ 10)

/-- Source: DL 96/2017 [corpo] art. 12 n.º 8 (vigor 2018-08-26). Vistoria dispensed if an EIIEL inspection
declaration is presented by the end of the fee-payment period (5 working days). -/
def vistoriaDispensed (declPresentedWD : Option Nat) : Bool :=
  match declPresentedWD with | none => false | some k => decide (k ≤ 5)

inductive Basis
  | vistoriaReport (ds : List Deficiency)
  | inspectionDeclaration (ds : List Deficiency)

inductive Decision
  | refused
  /-- `some 60`: lapses 60 days after notification unless the deficiencies are shown overcome. -/
  | granted (caducityDays : Option Nat)
  deriving DecidableEq, Repr

/-- Source: DL 96/2017 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Source: DL 96/2017 [corpo] art. 13 n.º 3
(vigor 1900-01-01). Literal reading: refusal when the vistoria report reproves (grave deficiency), grant with 60-day
caducity on NG-1 in the report; nothing is said for a decision based on an inspection declaration. -/
def decision : Basis → Decision
  | .vistoriaReport ds =>
    if ds.contains .G then .refused else if ds.contains .NG1 then .granted (some 60) else .granted none
  | .inspectionDeclaration _ => .granted none

/-- Source: DL 96/2017 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Decision within 5 days of the report or of the
inspection declaration. -/
def decisionInTime (basisDate decided : Date) : Bool := decide (decided.toDays ≤ basisDate.toDays + 5)

/-- Finding that depends on the reading: if art. 13 n.os 2 and 3 are the only grounds, the same
grave / NG-1 deficiency gives refusal / 60-day caducity after a vistoria, but an unconditional grant
on an inspection declaration. No defect if art. 11 n.os 3 and 5 (validity of 60 days, new
declaration) also bind that decision. -/
theorem art13_declaration_path_gap :
    decision (.vistoriaReport [.G]) = .refused ∧ decision (.inspectionDeclaration [.G]) = .granted none ∧
    decision (.vistoriaReport [.NG1]) = .granted (some 60) ∧
    decision (.inspectionDeclaration [.NG1]) = .granted none ∧
    vistoriaDispensed (some 5) = true := by
  decide

/-! ## Art. 14 -/

/-- Source: DL 96/2017 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Source: DL 96/2017 [corpo] art. 14 n.º 2
(vigor 1900-01-01). Source: DL 96/2017 [corpo] art. 14 n.º 3 (vigor 1900-01-01). DGEG may authorize provisional
operation on a founded request with the execution declaration / termo and ficha, for tests or urgency. -/
def provisionalEligible (founded hasExecDocs forTests urgency : Bool) : Bool :=
  founded && hasExecDocs && (forTests || urgency)

/-- Source: DL 96/2017 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Expiry: certificate attribution or 6 months after
the authorization, whichever comes first. -/
def provisionalExpiry (auth : Date) (certificate : Option Date) : Date :=
  let lim := addMonths auth 6
  match certificate with
  | none => lim
  | some c => if c.key < lim.key then c else lim

theorem art14_expiry_le_six_months (a : Date) (c : Option Date) :
    (provisionalExpiry a c).key ≤ (addMonths a 6).key := by
  unfold provisionalExpiry
  cases c with
  | none => simp
  | some c => simp only; split <;> omega

/-! ## Art. 15 -/

/-- Source: DL 96/2017 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Installations requiring a TRE. -/
def treRequired (i : Inst) : Bool :=
  let p := i.powerVA
  (i.type == .A && decide (p > 100000)) ||
  i.type == .B ||
  (i.type == .C && i.explosionRisk && decide (p > 41400)) ||
  (i.type == .C && decide (p > 100000) &&
    (match i.use with
     | .hospital c => decide (1 ≤ c ∧ c ≤ 4)
     | .coveredParking a => decide (a > 200)
     | .showVenue c | .education c | .commercial c | .otherErp c => decide (1 ≤ c ∧ c ≤ 3)
     | _ => false)) ||
  ((i.use == .campsiteOrMarina || i.use == .bath || i.use == .publicPool) && decide (p > 41400)) ||
  (i.use == .constructionSite && (i.type == .C || i.fedByTypeA) && decide (p > 41400)) ||
  (i.use == .industrial && i.type == .C && decide (p > 250000)) ||
  (i.use == .agricultural && i.type == .C && decide (p ≥ 250000))

theorem art4_certificate_implies_tre (i : Inst) (h : entryDoc i = .dgegCertificate) : treRequired i = true := by
  unfold entryDoc at h
  unfold treRequired
  cases ht : i.type <;> rw [ht] at h
  · by_cases hp : i.powerVA > 100000
    · simp [hp]
    · simp only [hp, if_false] at h; split at h <;> simp at h
  · simp
  · simp only at h; split at h <;> simp at h

/-! ## Art. 16 -/

structure TreInspection where
  summer : Bool
  winter : Bool

/-- Source: DL 96/2017 [corpo] art. 16 n.º 1 b) (vigor 1900-01-01). At least two inspections a year, one in the
summer months and one in the winter months. -/
def yearlyInspectionsOK (xs : List TreInspection) : Bool :=
  decide (xs.length ≥ 2) && xs.any (·.summer) && xs.any (·.winter)

/-- Source: DL 96/2017 [corpo] art. 16 n.º 1 i) (vigor 1900-01-01). Electrical accidents reported to DGEG within 5
working days of knowledge. -/
def accidentReportInTime (wdAfterKnowledge : Nat) : Bool := decide (wdAfterKnowledge ≤ 5)

/-! ## Art. 19 -/

/-- Source: DL 96/2017 [corpo] art. 19 n.º 1 (vigor 2018-08-26). Source: DL 96/2017 [corpo] art. 19 n.º 2
(vigor 2018-08-26). Periodic inspection only for installations without a TRE, in the listed cases. -/
def periodicInspection (i : Inst) : Bool :=
  let p := i.powerVA
  !treRequired i && (
    (i.type == .A && decide (p > 20000)) ||
    (i.explosionRisk && decide (p > 20000)) ||
    (match i.use with
     | .showVenue _ => i.type == .C && decide (p > 20000)
     | .hospital c => decide (1 ≤ c ∧ c ≤ 5)
     | .education c => decide (1 ≤ c ∧ c ≤ 5) && decide (p > 20000)
     | .commercial _ => decide (p > 41400)
     | .industrial | .agricultural => i.type == .C && decide (p > 41400)
     | .bath => i.type == .C && decide (p > 20000)
     | _ => false))

/-- Source: DL 96/2017 [corpo] art. 19 n.º 2 (vigor 2018-08-26). Next periodic inspection: every 5 years. -/
def nextPeriodicInspection (last : Date) : Date := addMonths last 60

theorem art19_never_typeB (i : Inst) (h : i.type = .B) : periodicInspection i = false := by
  simp [periodicInspection, treRequired, h]

theorem art19_hospital5 (p : Nat) :
    periodicInspection { type := .C, powerVA := p, use := .hospital 5 } = true := by
  simp [periodicInspection, treRequired]

/-- Industrial type C installations above 41,4 kVA are always covered by a TRE or by periodic inspection. -/
theorem art15_19_industrial_covered (p : Nat) (hp : p > 41400) :
    (treRequired { type := .C, powerVA := p, use := .industrial } ||
      periodicInspection { type := .C, powerVA := p, use := .industrial }) = true := by
  by_cases h : p > 250000 <;> simp [treRequired, periodicInspection, h] <;> omega

theorem art15_250kVA_boundary :
    treRequired { type := .C, powerVA := 250000, use := .agricultural } = true ∧
    treRequired { type := .C, powerVA := 250000, use := .industrial } = false ∧
    periodicInspection { type := .C, powerVA := 250000, use := .industrial } = true := by
  decide

/-! ## Art. 25 -/

inductive Offender | singular | collective
  deriving DecidableEq, Repr

/-- Source: DL 96/2017 [corpo] art. 25 n.º 1 (vigor 2018-01-01). Source: DL 96/2017 [corpo] art. 25 n.º 2
(vigor 2018-01-01). Source: DL 96/2017 [corpo] art. 25 n.º 3 (vigor 2018-01-01). Coima frame in cents:
250–1 250 € (singular), 1 000–5 000 € (collective); halved for negligence; attempt takes the consummated frame
(its special attenuation is outside this act). -/
def coimaFrame (o : Offender) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match o with
    | .singular => (25000, 125000)
    | .collective => (100000, 500000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

theorem art25_frames_proper (o : Offender) (n : Bool) : (coimaFrame o n).1 ≤ (coimaFrame o n).2 := by
  cases o <;> cases n <;> decide

/-- A negligent collective offender's frame overlaps the intentional singular frame (500–1 250 €). -/
theorem art25_overlap :
    coimaFrame .collective true = (50000, 250000) ∧ coimaFrame .singular false = (25000, 125000) := by decide

/-! ## Art. 27 -/

/-- Source: DL 96/2017 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Revenue shares (milli-percent): State 60 %,
instructing and sanctioning entity 30 %, entity that drew up the auto 10 %. -/
def shareState : Rate := 60000
def shareInstructor : Rate := 30000
def shareAuto : Rate := 10000

theorem art27_shares_total : shareState + shareInstructor + shareAuto = 100000 := by decide

/-- Source: DL 96/2017 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Exact split of a coima (units of 10⁻⁵ cent). -/
def split (coima : Cents) : Int × Int × Int :=
  (scaled coima shareState, scaled coima shareInstructor, scaled coima shareAuto)

theorem art27_split_exhaustive (c : Cents) : (split c).1 + (split c).2.1 + (split c).2.2 = c * 100000 := by
  simp only [split, scaled, shareState, shareInstructor, shareAuto]; omega

/-! ## Art. 29 -/

/-- Source: DL 96/2017 [corpo] art. 29 (vigor 1900-01-01). Platform operational within 12 months of publication. -/
def platformDeadline : Date := addMonths publication 12

def platformOnTime (operational : Date) : Bool := decide (operational.key ≤ platformDeadline.key)

example : platformDeadline = ⟨2018, 8, 10⟩ := by decide
example : dgegListDeadline = ⟨2017, 10, 9⟩ := by decide +kernel

end Law.Acts.DL_96_2017.P007
