import Law.Common
import Law.Eleicoes.Hondt

/-!
# DL 70/2008 (regime de organização e funcionamento da CCPJ / títulos de jornalista), arts. 6-34 (selection)

## Articles formalized
* 6 (título de estagiário): 30-day deadline from the start of the internship, the documents a)-f), the
  protocol-internship exemption and its credit capped at three months.
* 7 (carteira profissional): 30-day deadline from the delivery of the completion declaration, unless the delay is
  not imputable to the journalist; documents a)-c), with b) replaced for freelancers (n.º 3).
* 8 (renovação da carteira): two-year validity, request in the month before expiry, photo if the last one is more
  than five years old, the 10-consecutive / 15-interpolated-years dispensation, suspension of the deadline
  (illness, abroad, unemployment), unemployed renewal with suspended sending.
* 9 (cartão de equiparado): documents, two-year validity, same renewal window and photo rule.
* 14 (prazos de envio): 60 days to send, tacit refusal, except the unemployed renewal of 8 n.º 6.
* 15: provisional substitute document valid 60 days.
* 17: suspension of the right to the title, 10-day delivery notice, cassação, no renewal while incompatible.
* 18: coima 1 000-7 500 EUR, 60 % State / 40 % CCPJ; cassação only after hearing.
* 19: delivery within 5 days of the start of execution of a suspension/interdiction, else apprehension.
* 20, 21: composition of the CCPJ (4 + 4 journalists with 10 years and valid title, jurist president), cooptation by
  absolute majority of the 8 designated members, three-year term with prorogatio, substitutes.
* 22: election by Hondt, electoral roll, who may present lists (national associations or 100 journalists).
* 23: disciplinary penalties and the recidivism precondition for suspension (n.º 3).
* 25: disciplinary section of three journalist members, one-year term, suspensive appeal to the plenary.
* 31: revenue, the late-filing surcharge (50 % up to 30 days late, 100 % otherwise), hardship exemption.
* 34: list sent to the ERC within the first 60 days of each year.

## Modelling choices and readings
* Days are day numbers (`Nat`, e.g. `Date.toDays`), periods are counted in continuous days and end-day
  transfers are not modelled (the act says nothing about them).
* "dois anos" / "cinco anos" / "três anos" are computed by adding to the year of a `Date` (29 February maps to an
  invalid 29 February, a non-issue the statute does not address).
* 8 n.º 2 "no mês anterior ao termo de validade": the calendar month before the month of expiry; the last day of
  the window is `exp.toDays - exp.d`. A request inside the month of expiry is therefore late (31 n.º 3).
* 8 n.º 4: the suspension is modelled as a number of days added to the end of the window.
* 8 n.º 3: inputs are the longest uninterrupted run and the total of titled years in the qualifying regime.
* 22: the act only says "média mais alta de Hondt"; the shared `Law.Eleicoes.Hondt.hondt` also breaks equal
  quotients by fewer votes (rule d) of Lei 14/1979) and then by lowest index. Neither tie-break is stated here.
* 23 n.º 3: the reference date of "nos três anos precedentes" (date of the infraction or of the decision) is not
  stated; it is a parameter `ref`. Advertências never count.
* 31 n.º 3: the emolument is a parameter (fixed by despacho, n.º 2); amounts are exact (units of 10⁻⁵ cent).
* Judgment facts ("facto não imputável", "comprovada insuficiência económica", "devidamente atestada") are `Bool`s.

## Findings
* `timely_renewal_may_lapse` / `renewal_gap_example`: depends on the reading. Art. 8 n.º 2 has the
  renewal requested «no mês anterior ao termo de validade do título», and art. 14 n.º 1 gives the
  CCPJ 60 days to send it. By art. 5 n.º 2 the carteira is «condição indispensável ao exercício da
  profissão».
  - the title lapses on its date even if the request is pending: a journalist who files on time can
    be without a valid title for up to 59 days;
  - a request filed on time keeps the title until the decision: there is no gap and no defect. DL
    70/2008 does not say so. Lei 1/1999 (Estatuto do Jornalista) art. 4 n.º 2 points that way, but
    only for a company, which may keep at its service whoever «tiver requerido o título de
    habilitação e se encontrar a aguardar decisão».

## Notes
* 14 n.º 3 with 8 n.º 6: an unemployed journalist's renewal is never tacitly refused (`unemployed_never_tacit`).
* 21 n.º 4: one designating side alone (4 votes) cannot coopt the president (`one_side_cannot_coopt`).
* 23 n.º 3: on a clean record, or with only advertências, suspension is unavailable (`clean_record_no_suspension`).
* 31 n.º 3: the surcharge doubles between 30 and 31 days of delay (`surcharge_cliff`). Whether an early request
  (before the window of 8 n.º 2) is an "inobservância" is not said; it is not charged here.
* 34: day 60 is 29 February in leap years and 1 March otherwise (`erc_deadline_examples`).

## Left out
Organisational content: 6 n.º 5 and 6 n.º 1 (regime description, rights by remission to art. 5 and the Estatuto),
7 n.º 2 (ACT intervention), 8 n.º 5 (communication), 17 n.º 5 (extension to other titles), 18 n.º 3 (competence),
19 n.º 1 (courts' communication), 20 n.º 2, 21 n.º 5 (publication), 22 n.º 4, 25 n.º 1 competence, 31 n.º 1-2 list of
revenues and despacho. The impediment periods of art. 3 of the Estatuto are a parameter.
-/

namespace Law.Acts.DL_70_2008.P007

open Law

/-! ## Article 6 — título de estagiário -/

/-- Source: DL 70/2008 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Deadline (day number) to request the trainee title:
30 days from the start of the internship. -/
def traineeRequestDeadline (start : Nat) : Nat := start + 30

/-- Source: DL 70/2008 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The request is timely. -/
def traineeRequestTimely (start req : Nat) : Bool := start ≤ req && req ≤ traineeRequestDeadline start

/-- Documents of 6 n.º 4 a)-f). -/
structure TraineeDocs where
  civilId : Bool
  photo : Bool
  qualifications : Bool
  admissionDeclWithSupervisor : Bool
  exerciseProof : Bool
  noIncompatibilityDecl : Bool

/-- Proof of exercise (6 n.º 4 e)): employer document or, failing an employer, a sworn declaration by two
professional journalists. -/
structure ExerciseProof where
  employerDoc : Bool
  hasEmployer : Bool
  professionalWitnesses : Nat

/-- Source: DL 70/2008 [corpo] art. 6 n.º 4 e) (vigor 1900-01-01). Valid proof of exercise. -/
def exerciseProofOk (p : ExerciseProof) : Bool :=
  p.employerDoc || (!p.hasEmployer && 2 ≤ p.professionalWitnesses)

/-- Source: DL 70/2008 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The request is complete. -/
def traineeDocsComplete (d : TraineeDocs) : Bool :=
  d.civilId && d.photo && d.qualifications && d.admissionDeclWithSupervisor && d.exerciseProof &&
    d.noIncompatibilityDecl

/-- Source: DL 70/2008 [corpo] art. 6 n.º 1, 2, 6 (vigor 1900-01-01). Whether a trainee title is needed: an
internship under a protocol with a higher-education or accredited training entity needs none. -/
def traineeTitleRequired (protocolInternship : Bool) : Bool := !protocolInternship

/-- Source: DL 70/2008 [corpo] art. 6 n.º 6 (vigor 1900-01-01). Months of a protocol internship credited as
professional internship: at most three. -/
def protocolCreditMonths (months : Nat) : Nat := min months 3

theorem protocolCredit_le_three (m : Nat) : protocolCreditMonths m ≤ 3 := Nat.min_le_right _ _

/-! ## Article 7 — carteira profissional -/

/-- Source: DL 70/2008 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The carteira request is timely: within 30 days of
the delivery of the completion declaration, unless the delay is due to a fact not imputable to the journalist. -/
def cardRequestTimely (declDelivered req : Nat) (notImputable : Bool) : Bool :=
  notImputable || req ≤ declDelivered + 30

/-- Source: DL 70/2008 [corpo] art. 7 n.º 1 a)-c), n.º 3 (vigor 1900-01-01). Documents complete: completion
declaration, proof of principal/permanent/paid exercise (for freelancers, the declaration of start of activity),
sworn non-incompatibility declaration. -/
def cardDocsComplete (completionDecl employerProof startOfActivity noIncompat freelance : Bool) : Bool :=
  completionDecl && (if freelance then startOfActivity else employerProof) && noIncompat

/-! ## Article 8 — renewal of the carteira -/

/-- Years added to a date (anniversary). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 70/2008 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The carteira is valid for two years. -/
def cardExpiry (issued : Date) : Date := plusYears issued 2

/-- Source: DL 70/2008 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The equiparado card is valid for two years. -/
def equiparadoExpiry (issued : Date) : Date := plusYears issued 2

/-- Month (year, month) before the month of `t`. -/
def monthBefore (t : Date) : Nat × Nat := if t.m ≤ 1 then (t.y - 1, 12) else (t.y, t.m - 1)

/-- Source: DL 70/2008 [corpo] art. 8 n.º 2 (vigor 1900-01-01); also art. 9 n.º 3. The renewal request falls in the
month before the expiry. -/
def inRenewalWindow (exp req : Date) : Bool :=
  req.valid && (req.y, req.m) == monthBefore exp

/-- Source: DL 70/2008 [corpo] art. 8 n.º 2, n.º 4 (vigor 1900-01-01). Last day (day number) for a timely renewal
request: the last day of the month before expiry, extended by the days during which the deadline is suspended
(illness, work abroad, unemployment). -/
def renewalLastDay (exp : Date) (suspendedDays : Nat) : Nat := exp.toDays - exp.d + suspendedDays

/-- Source: DL 70/2008 [corpo] art. 8 n.º 2 a), art. 9 n.º 3 a) (vigor 1900-01-01). A new photo is required when the
previous one was delivered more than five years ago. -/
def photoRequired (photoDelivered today : Date) : Bool := decide (plusYears photoDelivered 5 < today)

/-- Source: DL 70/2008 [corpo] art. 8 n.º 3 (vigor 1900-01-01). 10 consecutive or 15 interpolated years of titled
exercise in principal/permanent/paid regime: right to renewal and dispensation from proof of exercise. -/
def seniorityDispensation (longestRunYears totalYears : Nat) : Bool :=
  10 ≤ longestRunYears || 15 ≤ totalYears

/-- Source: DL 70/2008 [corpo] art. 8 n.º 2 b), n.º 3 (vigor 1900-01-01); art. 17 n.º 1 b). Renewal granted:
proof of exercise (updated employer document, or for freelancers regular publication in the last two years) unless
dispensed by seniority; incompatibilities still apply. -/
def renewalGranted (exerciseProof dispensed photoOk incompatible : Bool) : Bool :=
  (exerciseProof || dispensed) && photoOk && !incompatible

theorem dispensation_does_not_cure_incompatibility (e p : Bool) :
    renewalGranted e true p true = false := by cases e <;> cases p <;> rfl

/-! ## Article 14 — sending, tacit refusal -/

/-- Source: DL 70/2008 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Deadline to send the title: 60 days. -/
def sendDeadline (req : Nat) : Nat := req + 60

/-- Source: DL 70/2008 [corpo] art. 14 n.º 1, 3 (vigor 1900-01-01); art. 8 n.º 6. Tacit refusal (for appeal) of an
issue or renewal request not sent within 60 days, except an unemployed journalist's renewal, whose sending is
suspended until the unemployment ends. `sent` is the sending day, if any; `today` the day of assessment. -/
def tacitRefusal (req today : Nat) (sent : Option Nat) (unemployedRenewal : Bool) : Bool :=
  !unemployedRenewal && sendDeadline req < today &&
    (match sent with
     | none => true
     | some s => sendDeadline req < s)

theorem unemployed_never_tacit (req today : Nat) (sent : Option Nat) :
    tacitRefusal req today sent true = false := rfl

/-- Finding that depends on the reading (8 n.º 2 and 14 n.º 1): if a pending request does not keep
the title, any request made in the 31 days before expiry, in particular on the last admissible day,
leaves the CCPJ a lawful sending deadline after the expiry. No defect if it keeps the title. -/
theorem timely_renewal_may_lapse (req exp : Nat) (h1 : req < exp) (h2 : exp ≤ req + 31) :
    exp < sendDeadline req ∧ sendDeadline req - exp ≤ 59 := by
  unfold sendDeadline; omega

/-- Expiry 1 March 2027, request 28 February 2027 (in the window, on time): the CCPJ may send on 29 April 2027,
59 days after expiry. -/
theorem renewal_gap_example :
    inRenewalWindow ⟨2027, 3, 1⟩ ⟨2027, 2, 28⟩ = true ∧
    (Date.toDays ⟨2027, 2, 28⟩ ≤ renewalLastDay ⟨2027, 3, 1⟩ 0) ∧
    sendDeadline (Date.toDays ⟨2027, 2, 28⟩) - Date.toDays ⟨2027, 3, 1⟩ = 59 := by decide

/-! ## Article 15 — provisional document -/

/-- Source: DL 70/2008 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The provisional substitute document (deterioration
or loss) is valid for 60 days from its issue. -/
def provisionalValid (issued day : Nat) : Bool := issued ≤ day && day ≤ issued + 60

/-! ## Article 17 — supervening incompatibility -/

/-- Source: DL 70/2008 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Deadline to deliver the title after notification. -/
def deliveryDeadline17 (notified : Nat) : Nat := notified + 10

/-- Source: DL 70/2008 [corpo] art. 17 n.º 3, 4 (vigor 1900-01-01). Cassação (and request for apprehension) when the
title is not delivered within 10 days of the notification. -/
def cassacao17 (notified today : Nat) (delivered : Option Nat) : Bool :=
  deliveryDeadline17 notified < today &&
    (match delivered with
     | none => true
     | some d => deliveryDeadline17 notified < d)

/-- Source: DL 70/2008 [corpo] art. 17 n.º 1 b), n.º 2 (vigor 1900-01-01). Renewal or return of the title is barred
while the incompatibility subsists or an impediment period (Estatuto art. 3, parameter) runs, and requires proof of
cessation. -/
def renewalAllowed17 (incompatible : Bool) (impedimentEnd today : Nat) (cessationProved : Bool) : Bool :=
  !incompatible && impedimentEnd ≤ today && cessationProved

/-! ## Article 18 — false declarations -/

/-- Source: DL 70/2008 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Coima bounds (cents): 1 000 to 7 500 EUR. -/
def coimaMin18 : Cents := 100000
/-- Source: DL 70/2008 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Upper bound of the coima (cents). -/
def coimaMax18 : Cents := 750000

/-- Source: DL 70/2008 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The offence requires false declarations on legal
requirements that resulted in the title being granted; the coima must be in the frame. -/
def coimaLawful18 (falseDecl resultedInGrant : Bool) (c : Cents) : Bool :=
  falseDecl && resultedInGrant && decide (coimaMin18 ≤ c) && decide (c ≤ coimaMax18)

/-- Source: DL 70/2008 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Cassação of a title obtained by false declarations,
only after the mandatory hearing. -/
def cassacao18 (falseDecl heard : Bool) : Bool := falseDecl && heard

/-- Source: DL 70/2008 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Share of the coima to the State (60 %), exact. -/
def stateShare (c : Cents) : Int := scaled c 60000
/-- Source: DL 70/2008 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Share of the coima to the CCPJ (40 %), exact. -/
def ccpjShare (c : Cents) : Int := scaled c 40000

theorem shares_sum (c : Cents) : stateShare c + ccpjShare c = scaled c 100000 := by
  unfold stateShare ccpjShare scaled; omega

/-! ## Article 19 — judicial suspension / interdiction -/

/-- Source: DL 70/2008 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The title must be delivered within the five days
following the start of execution of the sanction or coercive measure; otherwise apprehension is requested. -/
def apprehension19 (execStart today : Nat) (delivered : Option Nat) : Bool :=
  execStart + 5 < today &&
    (match delivered with
     | none => true
     | some d => execStart + 5 < d)

/-! ## Articles 20-21 — composition, designation, mandate -/

/-- A journalist member of the CCPJ. -/
structure JMember where
  yearsInProfession : Nat
  validTitle : Bool
  byJournalists : Bool

/-- Source: DL 70/2008 [corpo] art. 20 n.º 1 (vigor 1900-01-01); art. 21 n.º 1-2. Eight journalist members, each
with at least 10 years in the profession and a valid title, four designated by the journalists and four by the
operators, plus a coopted jurist who presides (9 members). -/
def compositionOk (ms : List JMember) (juristCoopted : Bool) : Bool :=
  ms.length == 8 && ms.all (fun m => 10 ≤ m.yearsInProfession && m.validTitle) &&
    (ms.filter (·.byJournalists)).length == 4 && juristCoopted

/-- Source: DL 70/2008 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Cooptation of the president by absolute majority of
the (eight) designated members. -/
def presidentCoopted (votesFor : Nat) : Bool := decide (2 * votesFor > 8)

theorem one_side_cannot_coopt : presidentCoopted 4 = false ∧ presidentCoopted 5 = true := by decide

/-- Source: DL 70/2008 [corpo] art. 21 n.º 6 (vigor 1900-01-01). End of the three-year mandate from the taking of
office. -/
def mandateEnd (posse : Date) : Date := plusYears posse 3

/-- Source: DL 70/2008 [corpo] art. 21 n.º 6-8 (vigor 1900-01-01). A member stays in office: before the mandate end;
after it until the successors take office, unless he renounced or has a prolonged involuntary impediment (then the
substitute takes over and completes the mandate). -/
def inOffice (posse today : Date) (successorsInOffice renounced prolongedImpediment : Bool) : Bool :=
  !renounced && !prolongedImpediment && (decide (today < mandateEnd posse) || !successorsInOffice)

/-! ## Article 22 — election by the journalists -/

/-- Source: DL 70/2008 [corpo] art. 22 n.º 1 (vigor 1900-01-01); art. 21 n.º 2. The four seats of the journalists
are allocated by Hondt (shared implementation; its tie-breaks are not in this act). -/
def journalistSeats (votes : List Nat) : List Nat := Law.Eleicoes.Hondt.seatsL votes 4

/-- Source: DL 70/2008 [corpo] art. 22 n.º 3 (vigor 1900-01-01). A list may be presented by a national journalists'
union or professional association, or by at least 100 journalists on the electoral roll. -/
def listAdmissible (nationalAssociation : Bool) (signatoriesOnRoll : Nat) : Bool :=
  nationalAssociation || 100 ≤ signatoriesOnRoll

/-- Source: DL 70/2008 [corpo] art. 22 n.º 2 (vigor 1900-01-01). On the electoral roll: holder of a title updated
(valid) at the date of the announcement of the elections. -/
def onRoll (titleValidUntil announcement : Nat) : Bool := announcement ≤ titleValidUntil

/-- With four seats an absolute majority of the votes may still yield only half of the seats. -/
theorem majority_list_may_split : journalistSeats [51, 49] = [2, 2] := by decide +kernel

/-! ## Article 23 — disciplinary penalties -/

inductive Penalty
  | advertencia
  | repreensao
  | suspensao (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 70/2008 [corpo] art. 23 n.º 1 c) (vigor 1900-01-01). Suspension up to 12 months. -/
def durationOk : Penalty → Bool
  | .suspensao k => 1 ≤ k && k ≤ 12
  | _ => true

/-- Prior sanction counts if imposed in the three years before `ref`. -/
def within3y (ref t : Date) : Bool := decide (plusYears t 3 ≥ ref) && decide (t < ref)

/-- Source: DL 70/2008 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Suspension available only if, in the three
preceding years, the agent had at least two repreensões escritas or one suspension. -/
def suspensionAvailable (ref : Date) (history : List (Date × Penalty)) : Bool :=
  let recent := history.filter (fun p => within3y ref p.1)
  2 ≤ (recent.filter (fun p => p.2 == .repreensao)).length ||
    recent.any (fun p => match p.2 with | .suspensao _ => true | _ => false)

/-- Source: DL 70/2008 [corpo] art. 23 n.º 1, 3 (vigor 1900-01-01). A penalty is lawful as to type and duration. -/
def penaltyLawful (ref : Date) (history : List (Date × Penalty)) (p : Penalty) : Bool :=
  durationOk p && (match p with
    | .suspensao _ => suspensionAvailable ref history
    | _ => true)

theorem clean_record_no_suspension (ref : Date) (k : Nat) :
    penaltyLawful ref [] (.suspensao k) = false := by
  simp [penaltyLawful, suspensionAvailable]

theorem warnings_never_enable_suspension (ref : Date) (ds : List Date) (k : Nat) :
    penaltyLawful ref (ds.map (fun d => (d, Penalty.advertencia))) (.suspensao k) = false := by
  have hne : (Penalty.advertencia == Penalty.repreensao) = false := by decide
  simp [penaltyLawful, suspensionAvailable, List.filter_map, Function.comp_def, hne]
  intro _
  induction ds with
  | nil => simp
  | cons _ _ ih => simpa [List.filter_cons] using ih

/-! ## Article 25 — disciplinary section -/

/-- Source: DL 70/2008 [corpo] art. 25 n.º 1-2 (vigor 1900-01-01). The section has three members, all journalist
members of the CCPJ (the jurist president is excluded), elected for one year. -/
def sectionOk (sectionSize journalistMembersElected : Nat) (termYears : Nat) : Bool :=
  sectionSize == 3 && journalistMembersElected == 3 && termYears == 1

/-- Source: DL 70/2008 [corpo] art. 25 n.º 3 (vigor 1900-01-01). The appeal to the plenary has suspensive effect:
the section's penalty is enforceable only if not appealed, or once the plenary has upheld it. -/
def penaltyEnforceable (appealed plenaryUpheld : Bool) : Bool := !appealed || plenaryUpheld

/-! ## Article 31 — late-filing surcharge -/

/-- Source: DL 70/2008 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Surcharge rate (milli-percent) for a late request:
50 % for a delay of up to 30 days past the deadline, 100 % otherwise; none if not late. -/
def surchargeRate (delayDays : Nat) : Rate :=
  if delayDays = 0 then 0 else if delayDays ≤ 30 then 50000 else 100000

/-- Source: DL 70/2008 [corpo] art. 31 n.º 3-4 (vigor 1900-01-01). Additional processing cost (exact, 10⁻⁵ cent);
the CCPJ may exempt on proven economic insufficiency (judgment input). -/
def surcharge (emolument : Cents) (delayDays : Nat) (exempted : Bool) : Int :=
  if exempted then 0 else scaled emolument (surchargeRate delayDays)

/-- Source: DL 70/2008 [corpo] art. 31 n.º 3 (vigor 1900-01-01); art. 8 n.º 2, 4. Delay of a renewal request past
the (suspension-extended) end of the window. -/
def renewalDelay (exp : Date) (suspendedDays req : Nat) : Nat := req - renewalLastDay exp suspendedDays

theorem surcharge_cliff (e : Cents) :
    surcharge e 31 false = 2 * surcharge e 30 false := by
  simp [surcharge, surchargeRate, scaled]; omega

theorem surcharge_mono (e : Cents) (he : 0 ≤ e) (a b : Nat) (h : a ≤ b) :
    surcharge e a false ≤ surcharge e b false := by
  unfold Cents at *
  simp only [surcharge, surchargeRate, scaled, Bool.false_eq_true, if_false]
  by_cases ha0 : a = 0 <;> by_cases hb0 : b = 0 <;> by_cases ha : a ≤ 30 <;> by_cases hb : b ≤ 30 <;>
    simp [ha0, hb0, ha, hb] <;> omega

/-! ## Article 34 — information to the ERC -/

/-- Source: DL 70/2008 [corpo] art. 34 (vigor 1900-01-01). The list of accredited holders is due to the ERC within
the first 60 days of each year: last day = 1 January + 59 days. -/
def ercDeadline (y : Nat) : Date := Date.addDays ⟨y, 1, 1⟩ 59

theorem erc_deadline_examples :
    ercDeadline 2028 = ⟨2028, 2, 29⟩ ∧ ercDeadline 2027 = ⟨2027, 3, 1⟩ := by decide

end Law.Acts.DL_70_2008.P007
