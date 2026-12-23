import Law.Common

/-!
# Miscellaneous acts, batch 1896

Articles from DL 169/1986 (livestock dealers' registration), DL 381/1989 (drivers of State bodies),
DL 333/1997 (cable retransmission of copyright works), DL 11/1998 (legal-medicine institutes and career),
DL 369/1999 (allocation of road-traffic coima proceeds), DL 325/2003 (transition to the new administrative and
tax courts), DL 102/2005 (genetically modified food and feed) and DL 252/2007 (additional health benefits for
recipients of the solidarity supplement for the elderly).

## Validity
Arts. 4 and 5 of DL 381/1989 are in force, but no longer for all the drivers that this module
covers. DL 11/2012 art. 22 (published 2012-01-20) revoked them «na parte aplicável aos gabinetes
dos membros do Governo», according to the notes of the DB, which has neither that act nor the date
of effect of the revocation. DL 288/2000 art. 25 n.º 2 revoked them, from 2015-01-01, for the
staff on the assignment list of its art. 13-A, in the Secretaria-Geral da Presidência da
República. For those drivers this module formalizes the text before the revocation.

## Articles formalized
* DL 169/1986 art. 10 (31 January list of the previous year's licensed / lapsed facilities), art. 13 (which
  regime governs which infraction; competence), art. 15 (180-day legalisation period with suspension).
* DL 381/1989 art. 4 (30 % risk supplement, eligible bodies, non-career drivers), art. 5 (overtime up to 80 %).
* DL 333/1997 art. 7 (mandatory collective management, 3-year claim period, arbitration), art. 9 (mediation;
  tacit acceptance of the mediator's proposal after three months without opposition).
* DL 11/1998 arts. 61 (30 % supplement; cross-hiring), 62 (20 % extra service time, non-cumulative),
  63 (overtime exempt from the general limits up to 100 %), 70 (consultor grade: 5 years as assistente),
  71 (recruitment conditions per category), 74 (urgent-expertise roster after two years of training).
* DL 369/1999 art. 1 (40 / 30 / 30 split of coima proceeds).
* DL 325/2003 art. 9 (lifetime of the 1.º Juízo: at most 2 + 1 years; no new cases), art. 14 (90-day option,
  one year of service), art. 17 (half of the posts during the first two years; effect of early appointments).
* DL 102/2005 art. 2 (where to file; 5-day inter-authority notice), art. 5 (accessory sanctions ≤ 2 years),
  art. 8 (coima proceeds of art. 4 offences in the autonomous regions).
* DL 252/2007 art. 2 (additional benefits: medicines, glasses, dental prostheses), art. 6 (payment chain),
  art. 6-A (quarterly report deadline), art. 9 (entry into force 30 days after publication).

## Modelling choices and readings
* Day counts are calendar days (`Date.addDays`); months and years are added on the calendar with the day clamped
  to the last day of the target month (`addMonths`, a modelling choice; CC art. 279 was not read here).
* Entry-into-force dates of DL 169/1986 and DL 325/2003 are not in the batch: they are parameters.
* DL 252/2007 art. 9: published in DR of 2007-07-05 (header of the DB text); "30 dias após" = publication + 30.
* Money in cents, percentages applied with floor division (no rounding rule in the texts).
* DL 252/2007 art. 2 n.º 1 c), d): "75 % da despesa ... até ao limite de 100 €" is read as capping the
  participation (`dl252_optical`); the other reading (cap on the eligible expense) gives less
  (`dl252_cap_readings_differ`). Per-period caps are cumulative within the 2- or 3-year period
  (`alreadyPaid`). Under n.º 2 the expense considered is the part not comparticipated / reimbursed.
* DL 11/1998 art. 62: "não podendo essa percentagem acrescer a outras de idêntica natureza" is read as: if
  another increase of the same kind exists, the higher one applies, not their sum (`dl11_retirementIncrease`).
* DL 11/1998 art. 63: the 100 % ceiling is read as 100 % of the base remuneration (the text gives no base).
* DL 381/1989 art. 5 speaks of "motoristas ao serviço das entidades" and of the tabela salarial base of the
  category; we apply it to the same population as art. 4 (career drivers and n.º 2 de facto drivers), with the
  category base as an input separate from the art. 4 base.
* DL 325/2003 art. 17 n.º 3: "metade dos lugares" is read as filled posts × 2 ≤ total posts.

## Notes (not findings)
* DL 369/1999 art. 1: shares sum to 100 % and the split exhausts the amount (`dl369_split_exhaustive`).
  N.º 2 names only alíneas b) to d) for court-collected coimas; alínea a) (State) gets the rest anyway.
* DL 325/2003 art. 9: the 1.º Juízo can last at most three years (`dl325_firstJuizo_le_3y`).
* DL 252/2007 art. 2 a): the additional benefit never exceeds the reference price nor the PVP and base plus
  additional never exceed the PVP (`dl252_generic_bounds`); for b) the patient pays nothing
  (`dl252_nonGrouped_zero_copay`).
* DL 252/2007 art. 6: if ACSS meets its 8th-day deadline, payment comes at most two months after the request
  month (`dl252_payment_within_two_months`).
* DL 11/1998 art. 71 c): the seniority route to assistente graduado (8 years) does not dispense with the
  consultor grade for chefe de serviço (`dl11_chefe_needs_consultor`).

## Findings
None.

## Left out
DL 169/1986 art. 13 n.º 4 and DL 333/1997 art. 9 n.os 5, 7 (references to the RJCE, the civil mediation regime
and CPC art. 249); DL 11/1998 art. 70 n.º 2, art. 74 n.os 1-3 (regulations by portaria); DL 325/2003 art. 9
n.os 2, 3, 6 and art. 17 n.º 1 (organisation); DL 252/2007 art. 6 n.º 2 (content of the order).
-/

namespace Law.Acts.Varios.P1896

open Law

/-- Calendar month addition, day clamped to the end of the target month (modelling helper). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, min t.d (Date.daysInMonth (i / 12) (i % 12 + 1))⟩

/-- `p` percent of `x` cents, floored. -/
def pct (x : Cents) (p : Nat) : Cents := x * p / 100

/-! ## DL 169/1986 arts. 10, 13, 15 -/

/-- Source: DL 169/1986 [decreto] art. 10 (vigor 1900-01-01). JNPP sends to the tax office, by 31 January of year `y`, the list of facilities licensed in `y-1` or whose licence lapsed in `y-1`. -/
def dl169_listDeadline (y : Nat) : Date := ⟨y, 1, 31⟩

/-- Source: DL 169/1986 [decreto] art. 10 (vigor 1900-01-01). A facility belongs on the list sent in year `y` iff licensed or lapsed in `y-1`. -/
def dl169_onList (y : Nat) (licensedYear lapsedYear : Option Nat) : Bool :=
  licensedYear == some (y - 1) || lapsedYear == some (y - 1)

/-- Source: DL 169/1986 [decreto] art. 10 (vigor 1900-01-01). List sent on `d` is on time. -/
def dl169_listTimely (y : Nat) (d : Date) : Bool := decide (d ≤ dl169_listDeadline y)

inductive Dl169Infraction
  | unregistered        -- activity without the art. 1 registration
  | registrationRevoked -- activity with a revoked registration
  | art7n1n2            -- breach of art. 7 n.os 1 and 2
  | other               -- any other breach of the decree
  deriving DecidableEq, Repr

inductive Dl169Regime
  | dl28_84_art66   -- DL 28/84 art. 66
  | rjceLeve        -- minor economic contraordenação under the RJCE
  deriving DecidableEq, Repr

/-- Source: DL 169/1986 [decreto] art. 13 n.os 1, 2 (vigor 2021-07-28). Which regime governs the infraction: n.º 2 cases go to DL 28/84 art. 66, everything else is a minor economic contraordenação (RJCE). -/
def dl169_regime : Dl169Infraction → Dl169Regime
  | .unregistered | .registrationRevoked | .art7n1n2 => .dl28_84_art66
  | .other => .rjceLeve

/-- Source: DL 169/1986 [decreto] art. 13 n.os 3, 4 (vigor 2021-07-28). Coimas and accessory sanctions are applied by the ASAE inspector-general; proceeds are split under the RJCE only for the n.º 1 offences. -/
def dl169_proceedsUnderRJCE (i : Dl169Infraction) : Bool := dl169_regime i == .rjceLeve

/-- Source: DL 169/1986 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Legalisation period for operators already active at entry into force: 180 days. -/
def dl169_graceDays : Nat := 180

/-- Source: DL 169/1986 [decreto] art. 15 n.os 1, 2 (vigor 1900-01-01). A pre-existing operator is still within the legalisation period on day `d`: before entry+180, or, if the art. 3 application was filed within the 180 days, the period is suspended until notification of the decision and only the remaining days run afterwards. -/
def dl169_withinGrace (entry d : Date) (filed notified : Option Date) : Bool :=
  match filed with
  | some f =>
    if f.toDays ≤ entry.toDays + dl169_graceDays then
      let remaining := entry.toDays + dl169_graceDays - f.toDays
      match notified with
      | none => decide (entry.toDays ≤ d.toDays)
      | some n => decide (entry.toDays ≤ d.toDays) && decide (d.toDays < n.toDays + remaining)
    else decide (entry.toDays ≤ d.toDays) && decide (d.toDays < entry.toDays + dl169_graceDays)
  | none => decide (entry.toDays ≤ d.toDays) && decide (d.toDays < entry.toDays + dl169_graceDays)

/-- Filing in time never shortens the period: the suspended period ends no earlier than the plain one. -/
theorem dl169_filing_never_shortens (entry d f n : Date)
    (hf : f.toDays ≤ entry.toDays + dl169_graceDays) (hn : f.toDays ≤ n.toDays)
    (h : dl169_withinGrace entry d none none = true) :
    dl169_withinGrace entry d (some f) (some n) = true := by
  simp [dl169_withinGrace, hf] at h ⊢
  unfold dl169_graceDays at *
  omega

/-! ## DL 381/1989 arts. 4, 5 -/

inductive Dl381Body
  | presidenciaRepublica | assembleiaRepublica | pcm | gabineteGoverno | ministroRepublica
  | presidenciaTribunalSuperior2aInstanciaCirculo | assembleiaRegional | gabineteGovernoRegional
  | provedorJustica | pgr | governadorCivil
  | other
  deriving DecidableEq, Repr

/-- Source: DL 381/1989 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Bodies whose drivers receive the risk supplement. -/
def dl381_eligibleBody : Dl381Body → Bool
  | .other => false
  | _ => true

/-- Source: DL 381/1989 [corpo] art. 4 n.os 1, 2 (vigor 1900-01-01). Monthly risk supplement: 30 % of the base remuneration, for career drivers or other staff who effectively drive, at an eligible body (subject to the DL 498/72 art. 47 n.º 1 b) deductions). -/
def dl381_riskSupplement (b : Dl381Body) (careerDriver effectivelyDrives : Bool) (base : Cents) : Cents :=
  if dl381_eligibleBody b && (careerDriver || effectivelyDrives) then pct base 30 else 0

/-- Source: DL 381/1989 [corpo] art. 5 (vigor 1900-01-01). Overtime pay of drivers at the art. 4 n.º 1 bodies may reach 80 % of the category's table base remuneration. -/
def dl381_overtimeCap (categoryBase : Cents) : Cents := pct categoryBase 80

/-- Source: DL 381/1989 [corpo] art. 5 (vigor 1900-01-01). Overtime payment `x` is within the special ceiling. -/
def dl381_overtimeAllowed (b : Dl381Body) (categoryBase x : Cents) : Bool :=
  dl381_eligibleBody b && decide (x ≤ dl381_overtimeCap categoryBase)

/-! ## DL 333/1997 arts. 7, 9 -/

/-- Source: DL 333/1997 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Who may authorise / prohibit cable retransmission: only a collective management entity, except broadcasters for their own emissions (art. 8). -/
def dl333_mayAuthorise (isCollectiveMgmt isBroadcasterOwnEmission : Bool) : Bool :=
  isCollectiveMgmt || isBroadcasterOwnEmission

/-- Source: DL 333/1997 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Non-member rightholders may claim their rights within three years of the cable retransmission of the programme. -/
def dl333_claimDeadline (retransmission : Date) : Date := addMonths retransmission 36

/-- Source: DL 333/1997 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Claim made on `d` is timely. -/
def dl333_claimTimely (retransmission d : Date) : Bool := decide (d ≤ dl333_claimDeadline retransmission)

inductive Dl333Forum | arbitration | mediationCentre | listedMediator
  deriving DecidableEq, Repr

/-- Source: DL 333/1997 [corpo] art. 7 n.º 3 (vigor 1900-01-01) and art. 9 n.os 3, 4 (vigor 2023-06-20). Fora available on lack of agreement: arbitration always; mediation at a specialised centre once it operates, a listed private mediator until then. -/
def dl333_forumAvailable (noAgreement centreOperating : Bool) : Dl333Forum → Bool
  | .arbitration => noAgreement
  | .mediationCentre => noAgreement && centreOperating
  | .listedMediator => noAgreement && !centreOperating

/-- Source: DL 333/1997 [corpo] art. 9 n.os 1, 2 (vigor 2023-06-20). Obstructing or delaying negotiations breaches the duty to negotiate unless there is a valid justification. -/
def dl333_negotiationBreach (obstructsOrDelays validJustification : Bool) : Bool :=
  obstructsOrDelays && !validJustification

/-- Source: DL 333/1997 [corpo] art. 9 n.º 6 (vigor 2023-06-20). The mediator's proposal is deemed accepted by all if no party opposes within three months of notification. -/
def dl333_proposalAccepted (notified : Date) (oppositions : List Date) : Bool :=
  oppositions.all (fun o => decide (addMonths notified 3 < o))

theorem dl333_one_timely_opposition_blocks (n o : Date) (os : List Date) (h : o ≤ addMonths n 3) :
    dl333_proposalAccepted n (o :: os) = false := by
  simp only [dl333_proposalAccepted, List.all_cons, Bool.and_eq_false_iff]
  left
  simp only [decide_eq_false_iff_not]
  intro h2
  exact absurd (Nat.lt_of_lt_of_le h2 h) (Nat.lt_irrefl _)

/-! ## DL 11/1998 arts. 61, 62, 63, 70, 71, 74 -/

/-- Source: DL 11/1998 [decreto] art. 61 n.os 1, 3 (vigor 1900-01-01). Cross-hiring between university legal-medicine teaching and the medical career is allowed, even under exclusive dedication, only within the service time owed at the home institution. -/
def dl11_crossHireAllowed (withinOwedServiceTime : Bool) : Bool := withinOwedServiceTime

/-- Source: DL 11/1998 [decreto] art. 61 n.º 2 (vigor 1900-01-01). Teacher hired as legal-medicine doctor: supplement of 30 % of the salary of the category hired for. -/
def dl11_teacherSupplement (categorySalary : Cents) : Cents := pct categorySalary 30

/-- Source: DL 11/1998 [decreto] art. 62 (vigor 1900-01-01). Retirement-time increase (percent) for technical staff: 20 %, not added to any existing increase of identical nature (the higher one applies). -/
def dl11_retirementIncrease (technical : Bool) (otherIdentical : Nat) : Nat :=
  if technical then max 20 otherIdentical else otherIdentical

/-- Source: DL 11/1998 [decreto] art. 62 (vigor 1900-01-01). Service time (days) counted for retirement. -/
def dl11_retirementDays (technical : Bool) (otherIdentical days : Nat) : Nat :=
  days * (100 + dl11_retirementIncrease technical otherIdentical) / 100

theorem dl11_increase_not_cumulative (o : Nat) :
    dl11_retirementIncrease true o < 20 + o ∨ o = 0 := by
  unfold dl11_retirementIncrease; simp; omega

/-- Source: DL 11/1998 [decreto] art. 63 (vigor 1900-01-01). Overtime pay of the institutes' staff: exempt from DL 187/88 art. 25 limits, up to 100 % (of base remuneration). -/
def dl11_overtimeAllowed (base x : Cents) : Bool := decide (x ≤ pct base 100)

/-- Source: DL 11/1998 [decreto] art. 70 n.º 1 (vigor 1900-01-01). May apply to the consultor qualification contest: assistente with at least five years in the functions. -/
def dl11_consultorEligible (isAssistente : Bool) (yearsAsAssistente : Nat) : Bool :=
  isAssistente && decide (5 ≤ yearsAsAssistente)

structure Dl11Candidate where
  specialist : Bool          -- grau de especialista de medicina legal
  consultor : Bool           -- grau de consultor
  assistenteYears : Nat      -- antiguidade na categoria de assistente
  graduadoYears : Nat        -- antiguidade na categoria de assistente graduado
  isAssistenteGraduado : Bool
  profAuxOrAssoc : Bool      -- professor auxiliar / associado de Medicina Legal, public university
  profCatOrAgreg : Bool      -- professor catedrático / com agregação de Medicina Legal
  favourableCurricular : Bool  -- favourable opinion of the curricular committee
  passedPublicContest : Bool   -- concurso de provas públicas
  deriving Repr

/-- Source: DL 11/1998 [decreto] art. 71 a) (vigor 1900-01-01). Assistente: doctor with the legal-medicine specialist grade. -/
def dl11_assistenteEligible (c : Dl11Candidate) : Bool := c.specialist

/-- Source: DL 11/1998 [decreto] art. 71 b) (vigor 1900-01-01). Assistente graduado: consultor grade, or assistente with 8 years, or professor auxiliar/associado with specialist grade; always with favourable curricular opinion. -/
def dl11_graduadoEligible (c : Dl11Candidate) : Bool :=
  (c.consultor || decide (8 ≤ c.assistenteYears) || (c.profAuxOrAssoc && c.specialist)) &&
  c.favourableCurricular

/-- Source: DL 11/1998 [decreto] art. 71 c) (vigor 1900-01-01). Chefe de serviço: assistente graduado with 3 years and consultor grade, or catedrático/agregação with specialist grade; always by public contest. -/
def dl11_chefeEligible (c : Dl11Candidate) : Bool :=
  ((c.isAssistenteGraduado && decide (3 ≤ c.graduadoYears) && c.consultor) ||
    (c.profCatOrAgreg && c.specialist)) && c.passedPublicContest

theorem dl11_chefe_needs_consultor (c : Dl11Candidate) (hNotProf : c.profCatOrAgreg = false)
    (h : dl11_chefeEligible c = true) : c.consultor = true := by
  simp [dl11_chefeEligible, hNotProf] at h
  exact h.1.2

/-- Source: DL 11/1998 [decreto] art. 74 n.º 4 (vigor 2006-02-01). Legal-medicine interns may join the urgent-expertise roster (with its supplement) after two years of training; training itself follows DL 203/2004 and a portaria (n.os 1-3). -/
def dl11_urgentRosterAllowed (trainingYears : Nat) : Bool := decide (2 ≤ trainingYears)

/-! ## DL 369/1999 art. 1 -/

/-- Source: DL 369/1999 [corpo] art. 1 n.º 1 a)-c) (vigor 2011-12-01). Shares (percent) of Highway Code coima proceeds: State 40, enforcing entity 30, ANSR 30. -/
def dl369_shares : Nat × Nat × Nat := (40, 30, 30)

/-- Source: DL 369/1999 [corpo] art. 1 n.os 1, 2 (vigor 2011-12-01). Split of an amount (also for coimas collected in court): enforcer and ANSR floored, State takes the rest. -/
def dl369_split (amount : Nat) : Nat × Nat × Nat :=
  let enf := amount * dl369_shares.2.1 / 100
  let ansr := amount * dl369_shares.2.2 / 100
  (amount - enf - ansr, enf, ansr)

theorem dl369_split_exhaustive (a : Nat) :
    (dl369_split a).1 + (dl369_split a).2.1 + (dl369_split a).2.2 = a ∧
    dl369_shares.1 + dl369_shares.2.1 + dl369_shares.2.2 = 100 := by
  simp only [dl369_split, dl369_shares]
  refine ⟨?_, trivial⟩
  have h1 : a * 30 / 100 + a * 30 / 100 ≤ a := by omega
  omega

/-! ## DL 325/2003 arts. 9, 14, 17 -/

/-- Source: DL 325/2003 [decreto] art. 9 n.os 4, 5 (vigor 1900-01-01). End of the 1.º Juízo: two years after installation, three if extended by portaria, or earlier if a portaria extinguishes it. -/
def dl325_firstJuizoEnd (install : Date) (extended : Bool) (extinction : Option Date) : Date :=
  let nominal := addMonths install (if extended then 36 else 24)
  match extinction with
  | some e => if e < nominal then e else nominal
  | none => nominal

theorem dl325_firstJuizo_le_3y (i : Date) (x : Bool) (e : Option Date) :
    dl325_firstJuizoEnd i x e ≤ addMonths i 36 := by
  have hk : ∀ t : Date, t ≤ t := fun t => Nat.le_refl t.key
  have h24 : addMonths i 24 ≤ addMonths i 36 := by
    show (addMonths i 24).key ≤ (addMonths i 36).key
    simp only [addMonths, Date.key]
    have : ∀ y m, Date.daysInMonth y m ≤ 31 := by
      intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
    have h1 := this ((i.y * 12 + (i.m - 1) + 24) / 12) ((i.y * 12 + (i.m - 1) + 24) % 12 + 1)
    omega
  unfold dl325_firstJuizoEnd
  cases e with
  | none => cases x <;> simp [hk, h24]
  | some e =>
    simp only
    cases x <;> simp only [Bool.false_eq_true, if_false, if_true] <;> split
    · exact Nat.le_trans (Nat.le_of_lt (by assumption)) h24
    · exact h24
    · exact Nat.le_of_lt (by assumption)
    · exact hk _

/-- Source: DL 325/2003 [decreto] art. 9 n.os 1, 5 c) (vigor 1900-01-01). New cases are distributed to the 1.º Juízo never; to its judges only after its extinction (no redistribution of their pending cases). -/
def dl325_receivesNewCases (firstJuizo : Bool) (afterExtinction : Bool) : Bool :=
  !firstJuizo || afterExtinction

/-- Source: DL 325/2003 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Option to transfer to the court-staff quadro: request within 90 days of entry into force, at least one year in a 1st-instance tax court. -/
def dl325_optionAdmissible (entry request : Date) (yearsInTaxCourt : Nat) : Bool :=
  decide (request.toDays ≤ entry.toDays + 90) && decide (1 ≤ yearsInTaxCourt)

/-- Source: DL 325/2003 [decreto] art. 14 n.º 2 (vigor 1900-01-01). DGCI staff of an abolished tax court who did not opt may be seconded to the new courts, keeping their rights. -/
def dl325_mayBeSeconded (dgciStaff inAbolishedCourt opted : Bool) : Bool :=
  dgciStaff && inAbolishedCourt && !opted

/-- Source: DL 325/2003 [decreto] art. 17 n.º 3 (vigor 1900-01-01). During the first two years of a new court only half of the registry posts are filled; the rest by secondment / requisition. -/
def dl325_fillingAllowed (start d : Date) (filled total : Nat) : Bool :=
  if d < addMonths start 24 then decide (2 * filled ≤ total) else decide (filled ≤ total)

/-- Source: DL 325/2003 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Appointments made before 2004-01-01 take effect only on the courts' installation date. -/
def dl325_appointmentEffect (appointment install : Date) : Date :=
  if appointment < ⟨2004, 1, 1⟩ then install else appointment

/-! ## DL 102/2005 arts. 2, 5, 8 -/

inductive Dl102Use | food | feed | both
  deriving DecidableEq, Repr

inductive Dl102Authority | dgfcqa | dgv
  deriving DecidableEq, Repr

/-- Source: DL 102/2005 [corpo] art. 2 n.os 1-4 (vigor 1900-01-01). Where an authorisation request may be filed: food (reg. art. 5) at DGFCQA, feed (reg. art. 17) at DGV, dual use as one request at either. -/
def dl102_canFileAt : Dl102Use → Dl102Authority → Bool
  | .food, a => a == .dgfcqa
  | .feed, a => a == .dgv
  | .both, _ => true

/-- Source: DL 102/2005 [corpo] art. 2 n.º 4 (vigor 1900-01-01). For a dual-use request, the receiving authority informs the other within five days. -/
def dl102_notifyDeadline (filed : Date) : Date := filed.addDays 5

inductive Dl102Accessory | lossOfObjects | professionBan | subsidyLoss | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 102/2005 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Maximum duration (months) of accessory sanctions b)-e): two years from the final decision; a) (loss of objects) has none. -/
def dl102_maxMonths : Dl102Accessory → Option Nat
  | .lossOfObjects => none
  | _ => some 24

/-- Source: DL 102/2005 [corpo] art. 5 n.os 1, 2 (vigor 1900-01-01). A sanction of `months` from the final decision respects the cap. -/
def dl102_durationLawful (s : Dl102Accessory) (months : Nat) : Bool :=
  match dl102_maxMonths s with
  | some m => decide (months ≤ m)
  | none => true

/-- Source: DL 102/2005 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Coimas for art. 4 offences are revenue of an autonomous region when applied in its territory. -/
def dl102_regionalRevenue (art4Offence appliedInRegion : Bool) : Bool :=
  art4Offence && appliedInRegion

/-! ## DL 252/2007 arts. 2, 6, 6-A, 9 -/

/-- Source: DL 252/2007 [corpo] art. 2 n.º 1 a), n.º 2 (vigor 2026-10-17). Medicine in a homogeneous group: additional benefit up to min(100 % of reference price, PVP), only on the part not already comparticipated. -/
def dl252_generic (refPrice pvp baseComp : Cents) : Cents :=
  max 0 (min (min refPrice pvp) (pvp - baseComp))

/-- Source: DL 252/2007 [corpo] art. 2 n.º 1 b), n.º 2 (vigor 2026-10-17). Medicine outside a homogeneous group (or prescribed under DL 176/2006 art. 120 n.º 3 a), b)): up to 100 % of PVP, on the non-comparticipated part. -/
def dl252_nonGrouped (pvp baseComp : Cents) : Cents :=
  max 0 (min pvp (pvp - baseComp))

/-- Source: DL 252/2007 [corpo] art. 2 n.º 1 c), n.º 2 (vigor 2026-10-17). Glasses and lenses: 75 % of the non-reimbursed expense, capped at 100 € per two-year period (`alreadyPaid` in the period). -/
def dl252_optical (expense alreadyPaid : Cents) : Cents :=
  max 0 (min (pct expense 75) (10000 - alreadyPaid))

/-- Source: DL 252/2007 [corpo] art. 2 n.º 1 d), n.º 2 (vigor 2026-10-17). Removable dental prostheses (purchase and repair): 75 % of the non-reimbursed expense, capped at 250 € per three-year period. -/
def dl252_dental (expense alreadyPaid : Cents) : Cents :=
  max 0 (min (pct expense 75) (25000 - alreadyPaid))

/-- Alternative reading of c): the 100 € limit caps the eligible expense, not the participation. -/
def dl252_opticalAlt (expense : Cents) : Cents := pct (min expense 10000) 75

theorem dl252_cap_readings_differ :
    dl252_optical 20000 0 = 10000 ∧ dl252_opticalAlt 20000 = 7500 := by decide

theorem dl252_generic_bounds (r p b : Cents) (hb : 0 ≤ b) (hp : 0 ≤ p) :
    dl252_generic r p b ≤ max 0 r ∧ dl252_generic r p b ≤ p ∧
    (b ≤ p → b + dl252_generic r p b ≤ p) := by
  unfold dl252_generic; simp only [Cents] at *
  refine ⟨?_, ?_, ?_⟩ <;> (try intro) <;> omega

theorem dl252_nonGrouped_zero_copay (p b : Cents) (hb : 0 ≤ b) (hbp : b ≤ p) :
    b + dl252_nonGrouped p b = p := by
  unfold dl252_nonGrouped; simp only [Cents] at *; omega

/-- Source: DL 252/2007 [corpo] art. 2 n.º 3 (vigor 2026-10-17). The State's share of the additional benefits is paid by reimbursement. -/
def dl252_byReimbursement : Bool := true

/-- Month index `y*12 + (m-1)`. -/
def monthIdx (y m : Nat) : Nat := y * 12 + (m - 1)

/-- Source: DL 252/2007 [corpo] art. 6 n.º 1 (vigor 1900-01-01). ACSS sends ISS the payment order by the 8th day of the month after the request month. -/
def dl252_orderDeadline (reqY reqM : Nat) : Date :=
  let i := monthIdx reqY reqM + 1
  ⟨i / 12, i % 12 + 1, 8⟩

/-- Source: DL 252/2007 [corpo] art. 6 n.º 3 (vigor 1900-01-01). ISS pays with the CSI in the month after receiving the order (returned as month index). -/
def dl252_paymentMonth (orderReceived : Date) : Nat := monthIdx orderReceived.y orderReceived.m + 1

theorem dl252_payment_within_two_months (y m : Nat) (r : Date) (hr : 1 ≤ r.m) (hr12 : r.m ≤ 12)
    (h : r ≤ dl252_orderDeadline y m) :
    dl252_paymentMonth r ≤ monthIdx y m + 2 := by
  simp only [dl252_orderDeadline, dl252_paymentMonth, monthIdx] at *
  have h' : r.key ≤ _ := h
  simp only [Date.key] at h'
  omega

/-- Source: DL 252/2007 [corpo] art. 6-A n.os 1, 2 (vigor 2024-06-01). INFARMED's quarterly report on the art. 2 n.º 1 a) measure is due by day 10 of the month after quarter `q` (1-4) of year `y`. -/
def dl252_reportDeadline (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 10⟩ else ⟨y, 3 * q + 1, 10⟩

/-- Source: DL 252/2007 [corpo] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 2007-07-05). -/
def dl252_entry : Date := (⟨2007, 7, 5⟩ : Date).addDays 30

theorem dl252_entry_date : dl252_entry = ⟨2007, 8, 4⟩ := by decide +kernel

end Law.Acts.Varios.P1896
