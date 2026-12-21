import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 844/1984 (regulamento da classificação de serviço), batch 007

## Articles formalized
* 7 (comissão de avaliação para classificação): regular composition (hierarchical superiors, at least 3), the
  exceptional composition when that is impossible (despacho fundamentado; notadores of higher category with
  chefia/coordenação), 6 months of functional contact, designation by 20 December, the prior meeting
  ("sempre que possível", a judgment input).
* 10 (classificação ordinária): more than 6 months of effective service in contact with the notador in the
  previous civil year.
* 11 (classificação extraordinária): 6 months of contact completed by 30 June and no ordinary classification;
  written request during June.
* 12 (tempo de serviço classificado): the periods covered by each kind of classification.
* 20 (vogais of the comissão consultiva): 4 elected representatives (2 + 2), aviso in October, mesa size at most
  5, default designation of the mesa up to 48 hours before the vote, mandate 1 January to 31 December (prorrogável),
  no participation means no commission but the process goes on, election concluded in December.
* 23-24 (ordinary calendar): fichas sent by 10 January, notados fill in 1-15 January, collected by 31 January,
  distributed by 5 February, notadores fill in by 15 March, sent to personnel services by 31 March, homologated by
  10 May, notified by the end of May.
* 25 (extraordinary calendar): notados in the first 10 dias úteis of June, notadores by the end of June, later
  phases counted from 31 July.
* 26 (reclamação): 5 dias úteis from the knowledge of 23 n.º 6, opinion of notadores and comissão consultiva within
  10 days, reasoned decision (sustain or modify); recurso "nos termos gerais" is a remission only.

## Modelling choices and readings
* Durations of service/contact are `Dur` (whole months + extra days, normalised so that `days < 31`). Art. 10
  "mais de 6 meses" is strict (`> 6 months`); 7 n.º 6 "no mínimo, 6 meses" and 11 n.º 1 "perfaçam 6 meses" are
  `≥ 6 months`; in 11 the completion date is computed with CC month arithmetic (`Law.Prazos.addMonths`).
* Dias úteis are counted with `Law.Prazos.addC` over a calendar parameter `C : Law.Prazos.Cal`, start day excluded.
  The 10 days of 26 n.º 1 (opinion) do not say "úteis": read as continuous days (`Date.addDays`).
* 7 n.º 4 designation by 20 December of year `y` is read as designation for the process run in `y + 1` (the
  process starts in January, 23 n.º 2). Likewise the December election (20 n.º 5) gives the mandate of `y + 1`.
* 12 n.º 2 "todo o período decorrido até 30 de Junho" is read as from 1 January of the year of attribution, plus the
  previous civil year when it was not classified ordinarily.
* 25 n.º 2 "A partir de 31 de Julho contar-se-ão intervalos temporais entre cada uma das fases do processo" is read
  as: 31 July takes the place of the ordinary 31 March (sending to personnel services, 23 n.º 6), and the later
  phases keep the ordinary intervals (40 days to homologation, 21 more to notification). Under this reading the
  extraordinary process is homologated by 9 September and notified by 30 September (`extra_after_july_dates`).
* 20 n.º 2 a) "48 horas" is in hours (`mesaDesignationTimely`).

## Notes (not findings)
* 7 n.º 4 "Os notadores referidos no número anterior": n.º 3 names no notadores; the reference is read as n.º 2
  (and n.º 5). Drafting slip, no change of rule.
* 7 n.º 6 (≥ 6 months) and 10 ("mais de 6 meses") differ by one boundary: a worker with exactly 6 months of contact
  in the previous year has qualified notadores but no ordinary classification (`exactly_six_months_gap`); he is
  caught by 11 if the contact continues to 30 June (`exactly_six_then_extraordinary`).
* 10 covers "funcionários e agentes", 11 only "funcionários"; kept as written (`isFuncionario` input).
* 12 n.º 2's proviso "que não tenha sido objecto de classificação ordinária" is always satisfied for a worker covered
  by 11 n.º 1 (`extraordinary_includes_previous_year`).
* 23 n.º 1 vs n.º 2: fichas reach the dirigentes by 10 January, while notados fill them in 1-15 January; filling
  is still possible within the window. 26 n.º 1 points to the knowledge of 23 n.º 6 (before homologation); the
  reclamação cycle fits before the 10 May homologation (`reclamacao_fits_2026`).
* 20 n.º 4 resolves the absence of a comissão consultiva for 26 n.º 1 (`opinionRequired`).

## Findings
* 11 n.º 2 vs 25 n.º 1: depends on the reading. The extraordinary classification may be requested
  «no decurso do mês de Junho de cada ano», while the notados fill in their rubrics «nos primeiros
  10 dias úteis do mês de Junho».
  - If the request (11 n.º 2 «poderá ser solicitada») is what opens the process for the requester, a
    request made after the 10th dia útil is timely but the filling window is already closed
    (`late_june_request_after_filling_window`, for a request on 30 June, with the national calendar
    for 2026 and 1985).
  - If 25 n.º 1 only orders the work of the notados, without closing the process to a later request,
    the two periods belong to different acts and the defect disappears.
  No article says which, nor what happens to a request made after the window.

## Left out
Article 26 n.º 2 (recurso nos termos gerais: remission only); the contents of the October aviso beyond the
dated/numeric points (20 n.º 2 c)-f)); the meeting of 7 n.º 7 beyond its judgment flag.
-/

namespace Law.Acts.Portaria_844_1984.P007

open Law

/-! ## Durations -/

/-- A duration of service or contact: whole months plus remaining days (`days < 31`). -/
structure Dur where
  months : Nat
  days : Nat
  deriving DecidableEq, Repr

/-- Strictly more than `k` months. -/
def Dur.moreThan (d : Dur) (k : Nat) : Bool := k < d.months || (d.months == k && 0 < d.days)

/-- At least `k` months. -/
def Dur.atLeast (d : Dur) (k : Nat) : Bool := k ≤ d.months

/-! ## Art. 7 — comissão de avaliação -/

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Minimum number of members of the commission. -/
def minMembers : Nat := 3

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Minimum functional contact of a notador, in months. -/
def minContactMonths : Nat := 6

/-- A candidate notador. -/
structure Notador where
  /-- one of the superiors of 7 n.º 2 i)-iii) (chefe imediato, intermediate dirigente, director de serviços) -/
  hierarchicalSuperior : Bool
  /-- 7 n.º 5: "categoria superior aos notados" -/
  categoryAboveNotado : Bool
  /-- 7 n.º 5: "atribuições de chefia ou coordenação de trabalho" -/
  chefiaOuCoordenacao : Bool
  /-- functional contact with the notado -/
  contact : Dur
  deriving Repr

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 2, 5, 6 (vigor 1900-01-01). A notador qualifies: 6 months of
contact always; a hierarchical superior in the regular commission; otherwise (n.º 5) also another official of
higher category with chefia or coordenação. -/
def notadorQualifies (regular : Bool) (n : Notador) : Bool :=
  n.contact.atLeast minContactMonths &&
    (if regular then n.hierarchicalSuperior
     else n.hierarchicalSuperior || (n.categoryAboveNotado && n.chefiaOuCoordenacao))

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 1, 2, 3, 5 (vigor 1900-01-01). Validity of the commission:
the regular one (at least 3 hierarchical superiors) when it can be formed; otherwise a despacho fundamentado of the
dirigente competent to homologate, and notadores under n.º 5. -/
def commissionValid (members : List Notador) (regularPossible despachoFundamentado : Bool) : Bool :=
  if regularPossible then
    decide (minMembers ≤ members.length) && members.all (notadorQualifies true)
  else
    despachoFundamentado && !members.isEmpty && members.all (notadorQualifies false)

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Designation of the notadores by despacho
"até 20 de Dezembro de cada ano" (of year `y`, for the process of `y + 1`). -/
def designationTimely (y : Nat) (despacho : Date) : Bool := decide (despacho.y = y ∧ despacho ≤ ⟨y, 12, 20⟩)

/-- Source: Portaria 844/1984 [corpo] art. 7 n.º 7 (vigor 1900-01-01). Prior joint meeting of the notadores,
due "sempre que possível" (judgment input). -/
def priorMeetingDue (possible : Bool) : Bool := possible

/-- The exceptional route never accepts fewer qualifications than the regular one. -/
theorem regular_implies_exceptional (n : Notador) (h : notadorQualifies true n = true) :
    notadorQualifies false n = true := by
  simp [notadorQualifies] at *; exact ⟨h.1, Or.inl h.2⟩

/-- Without the despacho fundamentado no exceptional commission is valid. -/
theorem exceptional_needs_despacho (ms : List Notador) : commissionValid ms false false = false := by
  simp [commissionValid]

/-! ## Arts. 10-12 — scope and covered periods -/

/-- Source: Portaria 844/1984 [corpo] art. 10 (vigor 1900-01-01). Ordinary classification covers whoever has, in the
previous civil year, more than 6 months of effective service in contact with the notador(es). -/
def ordinaryCovered (serviceInContact : Dur) : Bool := serviceInContact.moreThan 6

/-- Source: Portaria 844/1984 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Extraordinary classification: a funcionário
who completes 6 months of contact by 30 June of year `y` and was not classified ordinarily. -/
def extraordinaryCovered (isFuncionario : Bool) (contactStart : Date) (y : Nat) (ordinarilyClassified : Bool) :
    Bool :=
  isFuncionario && !ordinarilyClassified && decide (Law.Prazos.addMonths contactStart 6 ≤ ⟨y, 6, 30⟩)

/-- Source: Portaria 844/1984 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Written request to the dirigente during June. -/
def extraRequestTimely (y : Nat) (inWriting : Bool) (request : Date) : Bool :=
  inWriting && decide (request.y = y ∧ request.m = 6)

/-- Source: Portaria 844/1984 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Ordinary classification of year `y` covers
the previous civil year. -/
def ordinaryPeriod (y : Nat) : Date × Date := (⟨y - 1, 1, 1⟩, ⟨y - 1, 12, 31⟩)

/-- Source: Portaria 844/1984 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Extraordinary classification covers up to
30 June of year `y`, including the previous civil year if it was not classified ordinarily. -/
def extraordinaryPeriod (y : Nat) (prevYearClassified : Bool) : Date × Date :=
  (if prevYearClassified then ⟨y, 1, 1⟩ else ⟨y - 1, 1, 1⟩, ⟨y, 6, 30⟩)

theorem exactly_six_months_gap :
    ordinaryCovered ⟨6, 0⟩ = false ∧
    notadorQualifies true ⟨true, false, false, ⟨6, 0⟩⟩ = true := by decide

/-- Contact from 1 July of the previous year (exactly 6 months in that year, no ordinary classification) that
continues: covered by the extraordinary classification of `y`. -/
theorem exactly_six_then_extraordinary (y : Nat) (hy : 1 ≤ y) :
    extraordinaryCovered true ⟨y - 1, 7, 1⟩ y false = true := by
  simp only [extraordinaryCovered, Bool.true_and, Bool.not_false, decide_eq_true_eq]
  show Date.key _ ≤ Date.key _
  simp only [Law.Prazos.addMonths, Date.key]
  omega

/-- 12 n.º 2's proviso is always met under 11 n.º 1: the period starts on 1 January of the previous year. -/
theorem extraordinary_includes_previous_year (f : Bool) (s : Date) (y : Nat) (oc : Bool)
    (h : extraordinaryCovered f s y oc = true) : (extraordinaryPeriod y oc).1 = ⟨y - 1, 1, 1⟩ := by
  cases oc <;> simp_all [extraordinaryCovered, extraordinaryPeriod]

/-! ## Art. 20 — comissão consultiva -/

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Representatives of the notados: 4 elected by
secret ballot, 2 effective and 2 substitutes. -/
def representatives : Nat × Nat := (2, 2)

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The election aviso is published in October. -/
def avisoTimely (y : Nat) (pub : Date) : Bool := decide (pub.y = y ∧ pub.m = 10)

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). At most 5 members per mesa, substitutes
included. -/
def mesaSizeOk (members : Nat) : Bool := decide (members ≤ 5)

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 2 a) (vigor 1900-01-01). Without indication by the notados, the
dirigente designates the mesa up to 48 hours before the vote (times in hours). -/
def mesaDesignationTimely (indicatedByNotados : Bool) (designationHour electionHour : Nat) : Bool :=
  indicatedByNotados || decide (designationHour + 48 ≤ electionHour)

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Mandate from 1 January to 31 December of the
same year, prorrogated if necessary until the next commission. -/
def mandateCovers (y : Nat) (prorrogated : Bool) (d : Date) : Bool :=
  decide (d.y = y) || (prorrogated && decide (y < d.y))

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 5 (vigor 1900-01-01). The election is concluded in December. -/
def electionTimely (y : Nat) (concluded : Date) : Bool := decide (concluded.y = y ∧ concluded.m = 12)

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 4 (vigor 1900-01-01). No participation: no comissão consultiva. -/
def commissionConstituted (workersParticipated : Bool) : Bool := workersParticipated

/-- Source: Portaria 844/1984 [corpo] art. 20 n.º 4 (vigor 1900-01-01) and art. 26 n.º 1 (vigor 1900-01-01). The
opinion of the comissão consultiva is due only if it was constituted; the classification goes on anyway. -/
def opinionRequired (workersParticipated : Bool) : Bool := commissionConstituted workersParticipated

/-- A December election always precedes the mandate it opens (1 January of the next year). -/
theorem election_before_mandate (y : Nat) (d : Date) (h : electionTimely y d = true) (hd : d.d ≤ 31) :
    d < (⟨y + 1, 1, 1⟩ : Date) := by
  simp [electionTimely] at h
  show d.key < _
  simp [Date.key]; omega

/-! ## Arts. 23-24 — calendar of the ordinary process (year `y`) -/

/-- Source: Portaria 844/1984 [corpo] art. 23 n.º 1-6 (vigor 1900-01-01) and art. 24 n.º 1-2 (vigor 1900-01-01).
Deadlines of the ordinary process, in order: fichas to dirigentes (10 Jan), notados' filling (15 Jan), collection
(31 Jan), distribution to notadores (5 Feb), notadores' filling (15 Mar), sending to personnel services (31 Mar),
homologation (10 May), notification (31 May). -/
def ordinaryCalendar (y : Nat) : List Date :=
  [⟨y, 1, 10⟩, ⟨y, 1, 15⟩, ⟨y, 1, 31⟩, ⟨y, 2, 5⟩, ⟨y, 3, 15⟩, ⟨y, 3, 31⟩, ⟨y, 5, 10⟩, ⟨y, 5, 31⟩]

/-- Source: Portaria 844/1984 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Notados fill in their rubrics in the first
15 days of January. -/
def notadoFillingTimely (y : Nat) (d : Date) : Bool := decide (d.y = y ∧ d.m = 1 ∧ 1 ≤ d.d ∧ d.d ≤ 15)

/-- The ordinary calendar is strictly chronological in every year. -/
theorem ordinary_calendar_chronological (y : Nat) :
    List.Pairwise (· < ·) (ordinaryCalendar y) := by
  simp only [ordinaryCalendar, List.pairwise_cons, List.mem_cons, List.mem_nil_iff, or_false,
    forall_eq_or_imp, forall_eq, List.Pairwise.nil, and_true]
  repeat' apply And.intro
  all_goals first
    | (intro _ h; exact h.elim)
    | (show Date.key _ < Date.key _; simp only [Date.key]; omega)

/-! ## Art. 25 — extraordinary process -/

/-- Source: Portaria 844/1984 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Notados fill in during the first 10 dias
úteis of June: the deadline is the 10th business day after 31 May (day numbers). -/
def extraNotadoDeadline (C : Law.Prazos.Cal) (y : Nat) : Nat :=
  Law.Prazos.addC C.biz (Date.toDays ⟨y, 5, 31⟩) 10

/-- Source: Portaria 844/1984 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Notadores fill in by the end of June. -/
def extraNotadorDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

/-- Source: Portaria 844/1984 [corpo] art. 25 n.º 2 (vigor 1900-01-01) with art. 24 n.º 1-2 (vigor 1900-01-01).
Reading: from 31 July the ordinary intervals apply (31 Mar → 10 May → 31 May): homologation and notification. -/
def extraHomologationDeadline (y : Nat) : Date :=
  Date.addDays ⟨y, 7, 31⟩ (Date.toDays ⟨y, 5, 10⟩ - Date.toDays ⟨y, 3, 31⟩)
def extraNotificationDeadline (y : Nat) : Date :=
  Date.addDays ⟨y, 7, 31⟩ (Date.toDays ⟨y, 5, 31⟩ - Date.toDays ⟨y, 3, 31⟩)

/-- The ordinary intervals do not depend on the year (both after February). -/
theorem ordinary_intervals (y : Nat) :
    Date.toDays ⟨y, 5, 10⟩ - Date.toDays ⟨y, 3, 31⟩ = 40 ∧
    Date.toDays ⟨y, 5, 31⟩ - Date.toDays ⟨y, 3, 31⟩ = 61 := by
  refine ⟨?_, ?_⟩ <;> simp [Date.toDays] <;> omega

theorem extra_after_july_dates :
    extraHomologationDeadline 2026 = ⟨2026, 9, 9⟩ ∧ extraNotificationDeadline 2026 = ⟨2026, 9, 30⟩ ∧
    extraHomologationDeadline 1985 = ⟨1985, 9, 9⟩ ∧ extraNotificationDeadline 1985 = ⟨1985, 9, 30⟩ := by
  decide +kernel

/-- Whatever the calendar, the notados' window ends no earlier than 10 June. -/
theorem extra_notado_deadline_ge (C : Law.Prazos.Cal) (y : Nat) :
    Date.toDays ⟨y, 5, 31⟩ + 10 ≤ extraNotadoDeadline C y :=
  Law.Prazos.addC_ge C.biz _ 10

/-- Finding that depends on the reading: a written request on 30 June is timely under 11 n.º 2, but
the notados' filling window of 25 n.º 1 has already closed (national calendar, 2026 and 1985). It is
a defect only if the request opens the process; not if 25 n.º 1 only orders the notados' work. -/
theorem late_june_request_after_filling_window :
    extraRequestTimely 2026 true ⟨2026, 6, 30⟩ = true ∧
    extraNotadoDeadline Law.Prazos.pt 2026 < Date.toDays ⟨2026, 6, 30⟩ ∧
    extraRequestTimely 1985 true ⟨1985, 6, 30⟩ = true ∧
    extraNotadoDeadline Law.Prazos.pt 1985 < Date.toDays ⟨1985, 6, 30⟩ := by
  decide +kernel

/-! ## Art. 26 — reclamação -/

/-- Source: Portaria 844/1984 [corpo] art. 26 n.º 1 (vigor 1900-01-01). 5 dias úteis from the knowledge of 23 n.º 6
to file the reclamação (day numbers). -/
def reclamacaoDeadline (C : Law.Prazos.Cal) (knowledgeDay : Nat) : Nat := Law.Prazos.addC C.biz knowledgeDay 5

/-- Source: Portaria 844/1984 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Notadores and (if constituted) the comissão
consultiva give their written opinion within 10 days of the order (continuous days). -/
def opinionDeadline (orderDay : Nat) : Nat := orderDay + 10

/-- Source: Portaria 844/1984 [corpo] art. 26 n.º 1 (vigor 1900-01-01). The decision sustains or modifies the
classification, always by despacho fundamentado; it is valid only if reasoned. -/
inductive Decision | sustain | modify
  deriving DecidableEq, Repr
def decisionValid (_d : Decision) (fundamentado : Bool) : Bool := fundamentado

/-- With knowledge on the last possible day (31 March), filing on the last day and an immediate order, the opinion
period still ends before the 10 May homologation deadline (2026, national calendar). -/
theorem reclamacao_fits_2026 :
    opinionDeadline (reclamacaoDeadline Law.Prazos.pt (Date.toDays ⟨2026, 3, 31⟩)) <
      Date.toDays ⟨2026, 5, 10⟩ := by
  decide +kernel

end Law.Acts.Portaria_844_1984.P007
