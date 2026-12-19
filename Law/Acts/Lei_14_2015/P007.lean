import Law.Common

/-!
# Lei 14/2015 — electrical installations of private service: installers, technicians, inspection bodies
# (batch 007)

## Articles formalized ([corpo])
4 (who may execute: construction-licensed entities, or an individual technician for BT ≤ 41,4 kVA with
50 000 € insurance), 5 (qualifications of the execution technician; non-engineer limits: networks / PT /
production need a level ≥ 4 dual certification; inside an EI ≤ 30 kV and ≤ 250 kVA),
6 (EIIEL recognition: accreditation or provisional recognition ≤ 2 years; ≥ 1 technical director and
5 inspectors, director may accumulate one inspector's functions; service contracts count),
7 (director / inspectors: engineers, 5 / 2 years of experience), 8 (EIIEL insurance ≥ 200 000 €, annual CPI update,
substitution, exemption for free provision with home-state cover), 9 (incompatibilities, one-year cooling-off,
absolute bar on interested inspectors), 11 (provisional recognition, 2-year deadline, caducidade after hearing),
12 (30-day decision period), 15 (30-day notice of substitution of technicians, with documents),
20 (exploration technician: qualifications, non-engineer limits, 50 000 € insurance, may also execute),
22 (EF certification: 10-day communication, procedure starts after fee), 24 (EF duties: 10-day report,
5-year records), 27 (coima frames, negligence halves both limits), 28 n.º 3 (immediate notice to the
professional association), 29 (60 % State / 40 % DGEG), 34 (transitional regime, 5-year refresher training),
38 (entry into force 180 days after publication).

## Modelling choices and readings
* Money in cents (`Law.Cents`); power in tenths of kVA (41,4 kVA = 414); voltage in volts.
* "Engineer" means either title of art. 5 n.º 1 a)/b) (identical in art. 7 n.º 1 and art. 20 n.º 1 a)/b)).
* Art. 4 n.º 3: the individual route requires BT *and* power ≤ 41,4 kVA inclusive; insurance ≥ 50 000 € or an
  equivalent instrument under n.º 4 (a Bool input). Whether the construction-regime licence and the
  technicians of n.º 2 exist are Bool inputs.
* Art. 5 n.º 4 is applied only to non-engineers working inside an EI, as the text says ("O técnico referido no
  número anterior que exerça a sua atividade no âmbito de uma EI"). A non-engineer acting individually is bound by
  art. 4 n.º 3 (BT, ≤ 41,4 kVA) instead; `individual_tighter_than_ei` shows this is stricter.
* Art. 6 n.º 5–6: the minimum staff is checked as "a director, and at least five persons performing inspector
  functions, the director counting as one if he accumulates"; hence the minimum number of distinct persons is 5
  (`min_staff_five_persons`).
* Art. 8 n.º 3: the updated minimum is a parameter (CPI index outside the text); the base is 200 000 €.
* Art. 9 n.º 3: "no prazo de um ano" counted as a calendar anniversary of the day the activity ceased; the
  inspection is barred strictly before that anniversary.
* Art. 11 n.º 2 / art. 34 n.º 3: years as calendar anniversaries (`addYears`, no 29 February normalisation).
* Art. 12 / 15 / 22 / 24: the counting rule for "dias" is not stated in these articles; elapsed days are an
  input computed by the caller.
* Art. 27 n.º 3 (attempt "especialmente atenuada") and n.º 4 (accessory sanctions) defer to the RGCO and are not
  computed; the frame for an attempt is returned unchanged with a flag.
* Art. 29: shares computed with floor for the DGEG; the State gets the remainder, so nothing is lost
  (`split_sums`).
* Art. 38: 180 days added to 2015-02-16 with `Date.addDays`, giving 2015-08-15 (`entry_into_force_date`).

## Notes (not findings)
* Art. 6 n.º 7 says "o quadro de pessoal técnico referido no número anterior", but the staff table is in n.º 5
  (n.º 6 is the accumulation rule). Drafting slip; the meaning is clear.
* Art. 20 n.º 4 says insurance "no valor de (euro) 50 000" (no "mínimo"), unlike art. 4 n.º 3; read as a minimum.
* Art. 20 n.º 6 lets an exploration technician act as execution technician. Every art. 20 n.º 1 qualification
  implies one of art. 5 n.º 1 (`exploracao_implies_execucao`), so n.º 6 creates no route around art. 5; the
  limits of art. 5 n.º 3–4 still apply.
* The non-engineer voltage / power ceiling is the same (30 kV, 250 kVA) for execution inside an EI (art. 5 n.º 4)
  and for exploration (art. 20 n.º 2).
* Coima frames for natural and legal persons overlap on 2 500 €–3 740 € (`frames_overlap`); intended.

## Findings
None.

## Left out
Art. 4 n.º 5, art. 9 n.º 1 / 5, art. 22 n.º 1, 3, 4, 6, art. 24 b)–h), art. 28 n.º 1–2 (general duties and
competences without a decidable condition); content of arts. 2, 10, 18, 23, 26 and of DL 92/2010 / Lei 9/2009,
which these articles only cite.
-/

namespace Law.Acts.Lei_14_2015.P007

open Law

/-- Calendar-anniversary year addition (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Qualifications (arts. 5, 7, 20) -/

/-- Academic / professional qualifications of a technician (Bool facts). -/
structure Quals where
  engEletrotecnica : Bool          -- engenheiro, engenharia eletrotécnica
  engTecEnergia : Bool             -- engenheiro técnico, energia e sistemas de potência
  dualCert : Bool                  -- dupla certificação SNQ with UFCD in electrical installations, CNQ contents
  dualCertLevel : Nat              -- QNQ level of that dual certification
  ufcdCompleted : Bool             -- UFCD in electrical installations completed with success
  ano12 : Bool                     -- at least 12.º ano de escolaridade
  deriving Repr, DecidableEq

def Quals.engineer (q : Quals) : Bool := q.engEletrotecnica || q.engTecEnergia

/-- Source: Lei 14/2015 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Qualifications for the execution technician (any of a)–d)). -/
def execucaoQualified (q : Quals) : Bool :=
  q.engEletrotecnica || q.engTecEnergia || q.dualCert || q.ufcdCompleted

/-- Kinds of installation relevant to art. 5 n.º 3. -/
inductive Kind | redeDistribuicao | postoTransformacao | producao | outra
  deriving Repr, DecidableEq

/-- An installation of private service. -/
structure Installation where
  kind : Kind
  baixaTensao : Bool
  volts : Nat
  powerTenthsKVA : Nat          -- 41,4 kVA = 414
  deriving Repr

def Kind.restricted : Kind → Bool
  | .redeDistribuicao | .postoTransformacao | .producao => true
  | .outra => false

/-- Source: Lei 14/2015 [corpo] art. 5 n.º 1-4 (vigor 1900-01-01). Whether a technician may take responsibility for executing `i`: qualified (n.º 1); non-engineers need level ≥ 4 dual certification for networks, PT and production (n.º 3), and inside an EI are capped at 30 kV / 250 kVA (n.º 4). -/
def mayExecute (q : Quals) (insideEI : Bool) (i : Installation) : Bool :=
  execucaoQualified q &&
  (q.engineer ||
    ((!i.kind.restricted || (q.dualCert && decide (4 ≤ q.dualCertLevel))) &&
     (!insideEI || (decide (i.volts ≤ 30000) && decide (i.powerTenthsKVA ≤ 2500)))))

/-! ## Access to execution activity (art. 4) -/

/-- Source: Lei 14/2015 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Minimum insurance for the individual execution technician: 50 000 €. -/
def seguroTecnicoIndividualMin : Cents := 5000000

/-- Who takes responsibility for an execution. -/
inductive Executor
  | entity (constructionLicensed : Bool) (hasTechnicians : Bool)
  | individual (q : Quals) (insuredCents : Cents) (equivalentInstrument : Bool)

/-- Source: Lei 14/2015 [corpo] art. 4 n.º 1-4 (vigor 1900-01-01). An entity lawfully in the construction activity with the required technicians (n.º 1-2), or an individual technician for BT installations up to 41,4 kVA inclusive with ≥ 50 000 € insurance or an equivalent instrument (n.º 3-4). -/
def mayUndertake (e : Executor) (i : Installation) : Bool :=
  match e with
  | .entity lic tech => lic && tech
  | .individual q ins eq =>
      i.baixaTensao && decide (i.powerTenthsKVA ≤ 414) &&
      (decide (seguroTecnicoIndividualMin ≤ ins) || eq) &&
      mayExecute q false i

/-- Above 41,4 kVA no individual technician may take responsibility, whatever his qualifications. -/
theorem individual_power_cliff (q : Quals) (ins : Cents) (eq : Bool) (i : Installation)
    (h : 414 < i.powerTenthsKVA) : mayUndertake (.individual q ins eq) i = false := by
  have : decide (i.powerTenthsKVA ≤ 414) = false := by simp; omega
  simp [mayUndertake, this]

/-- A non-engineer acting individually is capped below the EI cap: anything he may undertake alone
(≤ 41,4 kVA, BT) is also within the 250 kVA EI limit of art. 5 n.º 4, but not conversely. -/
theorem individual_tighter_than_ei :
    ∃ (q : Quals) (i : Installation),
      mayExecute q true i = true ∧ mayUndertake (.individual q 5000000 false) i = false := by
  refine ⟨⟨false, false, false, 0, true, false⟩, ⟨.outra, true, 400, 2000⟩, ?_, ?_⟩ <;> decide

/-! ## EIIEL recognition and staff (arts. 6, 7) -/

/-- Source: Lei 14/2015 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Maximum duration of provisional recognition: 2 years. -/
def provisionalMaxYears : Nat := 2

/-- Source: Lei 14/2015 [corpo] art. 7 n.º 1-3 (vigor 1900-01-01). Director: engineer with ≥ 5 years of experience; inspector: engineer with ≥ 2 years. -/
def directorEligible (q : Quals) (yearsExp : Nat) : Bool := q.engineer && decide (5 ≤ yearsExp)
/-- Source: Lei 14/2015 [corpo] art. 7 n.º 1, 3 (vigor 1900-01-01). Inspector eligibility. -/
def inspectorEligible (q : Quals) (yearsExp : Nat) : Bool := q.engineer && decide (2 ≤ yearsExp)

/-- The director's requirements imply the inspector's, so accumulation (art. 6 n.º 6) is always possible. -/
theorem director_can_inspect (q : Quals) (y : Nat) (h : directorEligible q y = true) :
    inspectorEligible q y = true := by
  simp [directorEligible, inspectorEligible] at *; exact ⟨h.1, by omega⟩

/-- A member of staff, employed or under a supervised service contract (art. 6 n.º 7). -/
structure Staff where
  q : Quals
  yearsExp : Nat
  employed : Bool
  serviceContractSupervised : Bool

def Staff.bound (s : Staff) : Bool := s.employed || s.serviceContractSupervised

/-- Source: Lei 14/2015 [corpo] art. 6 n.º 4-7 (vigor 1900-01-01). Minimum technical staff: one director and five inspectors, the director may accumulate one inspector's functions; service contracts with effective supervision count. Eligibility per art. 7. -/
def staffOk (director : Staff) (directorAccumulates : Bool) (inspectors : List Staff) : Bool :=
  director.bound && directorEligible director.q director.yearsExp &&
  inspectors.all (fun s => s.bound && inspectorEligible s.q s.yearsExp) &&
  decide (5 ≤ inspectors.length + (if directorAccumulates then 1 else 0))

/-- At least five distinct persons are needed (director + 4 inspectors when he accumulates). -/
theorem min_staff_five_persons (d : Staff) (acc : Bool) (ins : List Staff)
    (h : staffOk d acc ins = true) : 5 ≤ 1 + ins.length := by
  simp [staffOk] at h
  cases acc <;> simp at h <;> omega

/-- Source: Lei 14/2015 [corpo] art. 6 n.º 1-3 (vigor 1900-01-01). Recognition requires suitability and means (judgment inputs) plus accreditation, or a provisional recognition still within 2 years. -/
def recognitionOk (idoneo meiosAdequados accredited : Bool) (provisionalValid : Bool) (staff : Bool) : Bool :=
  idoneo && meiosAdequados && staff && (accredited || provisionalValid)

/-! ## Insurance (arts. 8, 20) -/

/-- Source: Lei 14/2015 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Base minimum insurance for an EIIEL: 200 000 €. -/
def seguroEIIELBase : Cents := 20000000

/-- Source: Lei 14/2015 [corpo] art. 8 n.º 1-5 (vigor 1900-01-01). EIIEL insurance duty: insured ≥ current minimum (base updated yearly by CPI, parameter), or an equivalent instrument (n.º 4), or exempt as free provider covered under home-state law (n.º 5). -/
def eiielInsuranceOk (currentMin insured : Cents) (equivalent freeProvisionHomeCover : Bool) : Bool :=
  freeProvisionHomeCover || equivalent || decide (currentMin ≤ insured)

/-- Source: Lei 14/2015 [corpo] art. 20 n.º 4-5 (vigor 1900-01-01). Exploration technician insurance: 50 000 € or equivalent. -/
def seguroExploracaoMin : Cents := 5000000

/-- The EIIEL base minimum is four times the technicians' minimum. -/
theorem eiiel_four_times : seguroEIIELBase = 4 * seguroExploracaoMin ∧
    seguroExploracaoMin = seguroTecnicoIndividualMin := by decide

/-! ## Incompatibilities (art. 9) -/

/-- Facts for one inspection by one member of EIIEL staff. -/
structure InspectionCase where
  currentlyIncompatibleActivity : Bool   -- n.º 2: designer, maker, supplier, installer, responsible technician
  linkedToInstallation : Bool            -- installation designed / supplied / installed by him or a former employer/partner
  ceasedOn : Option Date                 -- when he stopped the incompatible activity (none = never exercised)
  interest : Bool                        -- n.º 4: any direct or indirect interest or connection
  isInspector : Bool

/-- Source: Lei 14/2015 [corpo] art. 9 n.º 2-4 (vigor 1900-01-01). May the staff member inspect on `day`? Not while exercising an incompatible activity; not within one year of ceasing it on installations linked to him; an interested inspector never. -/
def mayInspect (c : InspectionCase) (day : Date) : Bool :=
  !c.currentlyIncompatibleActivity &&
  !(c.isInspector && c.interest) &&
  (match c.ceasedOn with
   | none => true
   | some d => !c.linkedToInstallation || decide (addYears d 1 ≤ day))

/-! ## Provisional recognition and procedure deadlines (arts. 11, 12, 15) -/

/-- Source: Lei 14/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Admissibility of provisional recognition: documents of art. 10 except g), plus IPAC proof of readiness for full on-site assessment. -/
def provisionalAdmissible (docsExceptG ipacProof : Bool) : Bool := docsExceptG && ipacProof

/-- Status of a provisional recognition. -/
inductive ProvStatus | provisional | definitive | lapseDeclarable
  deriving Repr, DecidableEq

/-- Source: Lei 14/2015 [corpo] art. 11 n.º 2-3 (vigor 1900-01-01). Accreditation proof within 2 years of authorisation converts to definitive; after the deadline without proof, DGEG declares caducidade (after hearing the EIIEL). -/
def provStatus (authorised : Date) (proofOn : Option Date) (today : Date) : ProvStatus :=
  let deadline := addYears authorised 2
  match proofOn with
  | some p => if p ≤ deadline ∧ p ≤ today then .definitive
              else if deadline < today then .lapseDeclarable else .provisional
  | none => if deadline < today then .lapseDeclarable else .provisional

/-- Art. 11's deadline agrees with art. 6 n.º 2's maximum. -/
theorem prov_deadline_matches (a : Date) : addYears a provisionalMaxYears = addYears a 2 := rfl

/-- Source: Lei 14/2015 [corpo] art. 12 (vigor 1900-01-01). DGEG decides within 30 days of receiving the properly instructed request (no running period while the request is incomplete). -/
def decisionLate (regularlyInstructed : Bool) (daysSinceReceipt : Nat) : Bool :=
  regularlyInstructed && decide (30 < daysSinceReceipt)

/-- Source: Lei 14/2015 [corpo] art. 15 (vigor 1900-01-01). Substitution of director / inspectors is communicated within 30 days of taking effect, with CVs, qualifications, contracts and non-incompatibility declarations. -/
def substitutionNoticeOk (daysAfter : Nat) (cv quals contracts declarations : Bool) : Bool :=
  decide (daysAfter ≤ 30) && cv && quals && contracts && declarations

/-! ## Exploration technician (art. 20) -/

/-- Source: Lei 14/2015 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Qualifications for the exploration technician (a)–d)). -/
def exploracaoQualified (q : Quals) : Bool :=
  q.engEletrotecnica || q.engTecEnergia || (q.dualCert && decide (4 ≤ q.dualCertLevel)) ||
  (q.ano12 && q.ufcdCompleted)

/-- Source: Lei 14/2015 [corpo] art. 20 n.º 1-2, 4-5 (vigor 1900-01-01). May take responsibility for exploring `i`: qualified, non-engineers ≤ 30 kV and ≤ 250 kVA, insured ≥ 50 000 € or equivalent. -/
def mayExplore (q : Quals) (insured : Cents) (equivalent : Bool) (i : Installation) : Bool :=
  exploracaoQualified q &&
  (q.engineer || (decide (i.volts ≤ 30000) && decide (i.powerTenthsKVA ≤ 2500))) &&
  (decide (seguroExploracaoMin ≤ insured) || equivalent)

/-- Art. 20 n.º 6 (exploration technician may execute) opens no route around art. 5 n.º 1. -/
theorem exploracao_implies_execucao (q : Quals) (h : exploracaoQualified q = true) :
    execucaoQualified q = true := by
  cases q with
  | mk a b c l u t =>
    cases a <;> cases b <;> cases c <;> cases u <;> simp_all [exploracaoQualified, execucaoQualified]

/-- But not conversely: art. 5 d) (UFCD only) does not qualify for exploration without the 12.º ano. -/
theorem execucao_not_implies_exploracao :
    ∃ q, execucaoQualified q = true ∧ exploracaoQualified q = false :=
  ⟨⟨false, false, false, 0, true, false⟩, by decide, by decide⟩

/-! ## Training entities (arts. 22, 24) -/

/-- Source: Lei 14/2015 [corpo] art. 22 n.º 2, 5 (vigor 1900-01-01). The certification procedure starts only once the fee is paid; DGEG communicates the certification (express or tacit) within 10 days. -/
def certificationProcedureStarted (feePaid : Bool) : Bool := feePaid
/-- Source: Lei 14/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). 10-day communication of the certification. -/
def certificationCommunicationOnTime (daysAfterCertification : Nat) : Bool := decide (daysAfterCertification ≤ 10)

/-- Source: Lei 14/2015 [corpo] art. 24 a), d) (vigor 1900-01-01). EF duties: report successful trainees within 10 days of the end of each action; keep records for 5 years. -/
def efReportOnTime (daysAfterEnd : Nat) : Bool := decide (daysAfterEnd ≤ 10)
/-- Source: Lei 14/2015 [corpo] art. 24 d) (vigor 1900-01-01). Records may be discarded only after 5 years. -/
def efMayDiscardRecords (actionDate today : Date) : Bool := decide (addYears actionDate 5 ≤ today)

/-! ## Contraordenações (arts. 27, 28, 29) -/

inductive Person | singular | coletiva
  deriving Repr, DecidableEq

structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: Lei 14/2015 [corpo] art. 27 n.º 1-3 (vigor 1900-01-01). Coima frame: 250–3 740 € (natural person), 2 500–44 000 € (legal person); negligence halves both limits; attempt punished with the consummated frame, especially mitigated (flag returned, mitigation per RGCO). -/
def coimaFrame (p : Person) (negligent : Bool) : Frame :=
  let f : Frame := match p with
    | .singular => ⟨25000, 374000⟩
    | .coletiva => ⟨250000, 4400000⟩
  if negligent then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: Lei 14/2015 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Attempt: same frame, plus a flag that special mitigation applies. -/
def attemptFrame (p : Person) (negligent : Bool) : Frame × Bool := (coimaFrame p negligent, true)

/-- All frames are well formed and halving is exact (no cent rounding). -/
theorem frames_wellformed (p : Person) (n : Bool) :
    (coimaFrame p n).min ≤ (coimaFrame p n).max ∧
    2 * (coimaFrame p true).min = (coimaFrame p false).min ∧
    2 * (coimaFrame p true).max = (coimaFrame p false).max := by
  cases p <;> cases n <;> decide

/-- The natural- and legal-person frames overlap on 2 500 €–3 740 €. -/
theorem frames_overlap :
    (coimaFrame .coletiva false).min ≤ (coimaFrame .singular false).max := by decide

/-- Source: Lei 14/2015 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Proceedings against an engineer / technical-engineer technician are notified immediately to the professional association. -/
def notifyProfessionalAssociation (defendantIsTechnician : Bool) (q : Quals) : Bool :=
  defendantIsTechnician && q.engineer

/-- Source: Lei 14/2015 [corpo] art. 29 (vigor 1900-01-01). Proceeds: 60 % State, 40 % DGEG (DGEG share floored, State takes the rest). -/
def splitProceeds (total : Cents) : Cents × Cents :=
  let dgeg := total * 40 / 100
  (total - dgeg, dgeg)

theorem split_sums (t : Cents) : (splitProceeds t).1 + (splitProceeds t).2 = t := by
  simp [splitProceeds]

/-! ## Entry into force and transition (arts. 34, 38) -/

/-- Publication in DR n.º 32/2015, Série I. -/
def publication : Date := ⟨2015, 2, 16⟩

/-- Source: Lei 14/2015 [corpo] art. 38 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def entryIntoForce : Date := publication.addDays 180

theorem entry_into_force_date : entryIntoForce = ⟨2015, 8, 15⟩ := by decide +kernel

/-- A technician / inspector already active when the law entered into force. -/
structure Incumbent where
  q : Quals
  registeredOrLawfullyServing : Bool
  trainingDoneOn : Option Date

/-- Source: Lei 14/2015 [corpo] art. 34 n.º 1-3 (vigor 1900-01-01). Incumbents keep exercising without the new qualifications; non-engineers must complete refresher training within 5 years of entry into force. -/
def incumbentMayContinue (x : Incumbent) (today : Date) : Bool :=
  x.registeredOrLawfullyServing &&
  (x.q.engineer ||
    decide (today ≤ addYears entryIntoForce 5) ||
    (match x.trainingDoneOn with
     | some d => decide (d ≤ addYears entryIntoForce 5)
     | none => false))

theorem transition_deadline : addYears entryIntoForce 5 = ⟨2020, 8, 15⟩ := by decide +kernel

end Law.Acts.Lei_14_2015.P007
