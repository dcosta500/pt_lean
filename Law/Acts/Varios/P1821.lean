import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1821 — DLR 15/93/M (regional roads), DLR 50/2006/A (BEP-Açores), DLR 16/2009/M,
# DL 446/85 (cláusulas contratuais gerais), DL 204/2005 (ro-ro stability), DL 88/2006 (CET),
# Lei 12/93 (organ donors), DL 125/97 (gas distribution networks)

## Articles formalized (text read from `data/dre.sqlite3`)
* DLR 15/1993/M art. 15 (decision deadline: DL 555/99 for urban operations, 20 days otherwise;
  revalidation on request), art. 19 (coima frame: 250 € up to the RGCO maxima, infractions of
  arts. 5–12 and 14 n.º 2), art. 21 (embargo notification, prior hearing of 8 days, coercive
  execution, imminent-danger exception, indemnity).
* DLR 50/2006/A art. 9 (mandatory registration and nullity, application periods counted from the day
  after the aviso, 90 consecutive days of availability for art. 5 n.º 1 c) information, earlier
  removal).
* DLR 16/2009/M art. 35-B (regional risk assessment updated every three years and on important
  changes).
* DL 446/1985 art. 21 (absolutely prohibited clauses, including i) font size and line spacing),
  art. 34 (30 days after res judicata to send decisions to the Comissão), art. 34-A (very serious
  contraordenação; 4 % / 2 000 000 € cap for widespread infringements), art. 34-F (scope, prior
  hearing before b) and d), 30 working days for opinions under d) and e)), art. 34-N (internal
  regulation: majority of members, 90 days).
* DL 204/2005 art. 2 (ro-ro passenger ship, existing/new ship, passenger), art. 4 (significant wave
  height: ≤ 10 % annual exceedance probability), art. 6 (stability requirements by new/existing and
  the 1350-person threshold; DGRM 2-month notification), art. 8 (notice periods for supplementary
  and seasonal services), art. 11 (60/15/15/10 split of coima proceeds), art. 12 (coima frames and
  infractions).
* DL 88/2006 art. 7 (CET recipients: ≥ 18 at start plus a), b) or d); exceptional under-18
  admission).
* Lei 12/1993 art. 9-A (living-donor absence counts as work; convergent regime full pay, general
  regime subsidy at 100 % of reference remuneration; no meal allowance).
* DL 125/1997 art. 8 (30-day notice of transfer by the transferee; 5-day notice of change of
  operator by the owner, with declaration), art. 11 (five-yearly inspections with tightness test;
  existing networks tested within 3 years).

Triaged: DLR 50/2006/A art. 16 (spent start-up deadline), DL 48316/1968 art. 4 (amends the extinct
Código da Contribuição Industrial), Lei 12/1993 art. 11 (spent 1993 deadline; organisational),
art. 12 (organisational).

## Modelling choices and readings
* Day counts: periods "de N dias" are counted from the day after the triggering event (CC art. 279
  b)); whether they are calendar or working days is not stated in DLR 15/93/M art. 15 and art. 21,
  so they are kept as counts of elapsed days supplied by the caller. Month periods use CC
  art. 279 c) (`addMonths`, defined locally).
* DLR 15/93/M art. 19: "entre 250 € e os limites máximos estabelecidos no regime geral" — the maxima
  of RGCO art. 17 n.ºs 1–3 (defined locally), negligence per n.º 2 → RGCO n.º 3.
* DLR 15/93/M art. 21 n.º 5: the hearing is closed when the interested party has replied or the 8
  days have fully elapsed (`8 < elapsed`). n.º 6 cites "o prazo referido no n.º 4", the time limit
  fixed in the order.
* DL 446/85 art. 21 i): "11" has no unit and is read as points (tenths of point as input); the
  letter-size condition "inferior a 11 ou a 2,5 milímetros" is a `Bool` computed by the caller under
  either reading (`smallLetterEither`, `smallLetterBoth`); line spacing in hundredths (1,15 = 115).
* DL 446/85 art. 34-A: the RJCE frame for "muito grave" (DL 9/2021 annex, not in the DB as article
  text) is a parameter; only the n.ºs 2–3 cap is computed, exactly (`fine * 100 ≤ 4 * turnover`).
* DL 204/2005 art. 2 b): masses in kilograms; "pelo menos 50 t ou 1 % … consoante o que for menor" =
  at least `min 50 000 kg (mass / 100)`. Ages of passengers in months (under 1 year = under 12
  months).
* DL 204/2005 art. 6: "existentes … que venham a operar em serviço regular … após 5 de dezembro de
  2024 e que não tenham sido certificados em conformidade" is an input flag; existing ships outside
  it get no option from art. 6.
* DL 204/2005 art. 12 + RGCO art. 17 n.º 4: art. 12 n.º 2 punishes negligence without a distinct
  maximum, so the negligent maximum is half of the doloso one.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Theorems
* `coima19_frame_nonempty`: the 250 € floor is below every RGCO maximum (also negligent
  individuals).
* `execucao_sem_audiencia_so_com_perigo`: without imminent danger, no coercive demolition without a
  closed hearing.
* `literal_i_font_loophole`, `literal_i_spacing_loophole`: see findings.
* `cap_unavailable_lower_for_large`: without turnover information the cap (2 M€) is lower than the
  4 % cap of any firm with turnover of at least 50 000 001 € (see notes).
* `equiv_stage_threshold_50t`: for ships of ≥ 5 000 t estimated structural mass, the equivalent
  stage is 50 t.
* `art6_cliff_1350`: a new ship certified for 1350 persons chooses annex I part I or II; at 1351
  only SOLAS 2020 B.
* `replacement_never_infraction_c`: the unforeseen-replacement case can never trigger art. 12 n.º 1
  c).
* `split_total`: the four shares of art. 11 n.º 3 add up to the whole proceeds.
* `art12_negligent_individual_frame_empty`: see findings.
* `cet_under18_needs_authorization`.

## Findings
1. DL 446/1985 art. 21 i): «tamanho de letra inferior a 11 ou a 2,5 milímetros, e com um espaçamento
   entre linhas inferior a 1,15» — read literally the two defects are cumulative, so a clause in
   tiny print with 1,15 spacing, or in normal print with single spacing, is not absolutely
   prohibited (`literal_i_font_loophole`, `literal_i_spacing_loophole`). Lei 32/2021 art. 1 (objeto)
   uses the same "e". Depends on reading "e" as cumulative.
2. DL 204/2005 art. 12 n.º 1 + n.º 2: individuals are fined 2 200 € to 3 700 € and negligence is
   punishable with no distinct maximum; by RGCO art. 17 n.º 4 the negligent maximum is 1 850 €,
   below the 2 200 € minimum: the frame for negligent individuals is empty
   (`art12_negligent_individual_frame_empty`). Depends on applying RGCO art. 17 n.º 4 (art. 12 n.º 3
   makes the RGCO the governing regime) and on the minimum not being halved too.

## Notes (not findings)
* DL 204/2005: art. 12 n.º 1 c) speaks of communication "ao IPTM" while art. 8 now requires it to
  the DGRM; art. 6 n.º 3 cites "o certificado referido no artigo 8.º" and art. 8 n.º 6 a
  "certificado de conformidade nos termos do disposto no n.º 1", but certificates are in art. 9 —
  stale references that change no rule.
* DL 204/2005 art. 12 n.º 1 c) covers "n.os 1 a 3 do artigo 8.º", but n.º 2 dispenses the
  communication.
* DL 446/85 art. 34-A n.º 3: the 2 000 000 € fallback cap is lower than the 4 % cap for firms with
  turnover above 50 M€, so such a firm gains when its turnover is unknown
  (`cap_unavailable_lower_for_large`). This is the fallback rule's design, not an inconsistency, so
  it is a note.
* DL 125/97 art. 11 n.º 2 (three years from publication, 1997-05-23) is long spent; it is encoded
  for completeness.

## Left out
Besides the triaged articles above:
* DLR 15/1993/M: art. 15 n.º 2, first part (authorisation given by notice, with its terms and
  conditions) and the procedure referred to in n.º 4; art. 19 n.º 1 (measures to restore the
  previous situation), n.º 2 (attempt), n.os 3 and 4 (competence, proceeds); art. 21 n.os 1 and 3
  (competence, content of the auto).
* DLR 50/2006/A: art. 9 n.os 5 a) and 7 (permanent display).
* DLR 16/2009/M: art. 35-B n.º 2 and the end of n.º 1 (who collaborates and who is informed).
* DL 446/1985: art. 34-A n.os 4 and 5 (negligence and distribution of the coimas, by reference to
  the RJCE) and n.º 6 (the specific regime of the sector, if any, still applies); art. 34-F n.º 3
  (optional hearings).
* DL 204/2005: art. 2 e) to o) (definitions); art. 4 n.º 1; art. 6 n.os 4 and 7; art. 8 n.os 4 to 6;
  art. 11 n.os 1 and 2 (competence); art. 12 n.º 2 (attempt) and n.º 3 (reference to the RGCO,
  used only for the maximum for negligence).
* DL 125/1997: art. 11 n.os 3 to 5 (copies of the reports, who carries out the inspections).
-/

namespace Law.Acts.Varios.P1821

open Law
open Law.Prazos (mesesAntes)

/-- Month addition.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). Month periods end on the corresponding
day, or the last day of the month when there is no corresponding day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-! ## DLR 15/1993/M (regional road protection) -/

/-- Kind of intervention for which an authorization or opinion is requested. -/
inductive Intervention
  | urbanMunicipalLicensing   -- operação urbanística sujeita a licenciamento municipal
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 15/1993/M [corpo] art. 15 n.ºs 3–4 (vigor 2026-11-20). Decision deadline in days:
urban operations follow DL 555/99 (`none`: external deadline), other interventions 20 days. -/
def decisionDeadline : Intervention → Option Nat
  | .urbanMunicipalLicensing => none
  | .other => some 20

/-- Source: DLR 15/1993/M [corpo] art. 15 n.º 4 (vigor 2026-11-20). An authorization or opinion on
another intervention is timely when issued within 20 days of the request. -/
def timely15 (i : Intervention) (elapsed : Nat) (deadline555 : Nat) : Bool :=
  match decisionDeadline i with
  | some k => decide (elapsed ≤ k)
  | none => decide (elapsed ≤ deadline555)

/-- Source: DLR 15/1993/M [corpo] art. 15 n.º 2 (vigor 2026-11-20). Revalidation: on request of the
interested party, when justified (judgment), against payment of a new fee when applicable. -/
def revalidable (requested justified feePaidIfApplicable : Bool) : Bool :=
  requested && justified && feePaidIfApplicable

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–3 (vigor 2002-01-01). RGCO default maxima in cents:
individuals 3740,98 €, legal persons 44891,81 €; negligence 1870,49 € / 22445,91 €. -/
def rgcoMax (legalPerson negligent : Bool) : Cents :=
  match legalPerson, negligent with
  | false, false => 374098
  | true, false => 4489181
  | false, true => 187049
  | true, true => 2244591

/-- Source: DLR 15/1993/M [corpo] art. 19 n.ºs 1–2 (vigor 2026-11-20). Infractions: violation of
arts. 5.º to 12.º or art. 14.º n.º 2 (`art14n2`). -/
def infraction19 (article : Nat) (art14n2 : Bool) : Bool :=
  decide (5 ≤ article ∧ article ≤ 12) || (article == 14 && art14n2)

/-- Source: DLR 15/1993/M [corpo] art. 19 n.ºs 1–2 (vigor 2026-11-20). Coima frame: from 250 € to
the RGCO maxima (negligence per the RGCO). -/
def coima19Valid (legalPerson negligent : Bool) (fine : Cents) : Bool :=
  decide (25000 ≤ fine ∧ fine ≤ rgcoMax legalPerson negligent)

theorem coima19_frame_nonempty (lp ng : Bool) : coima19Valid lp ng 25000 = true := by
  cases lp <;> cases ng <;> decide

/-- Source: DLR 15/1993/M [corpo] art. 21 n.º 2 (vigor 2026-11-20). The embargo binds the works to
stop once any one of the persons carrying out the works or the interested party is notified on
site. -/
def embargoBinding (workerNotified interestedNotified : Bool) : Bool :=
  workerNotified || interestedNotified

/-- Facts of a demolition / reposition order (art. 21 n.ºs 4–8). -/
structure Order where
  /-- imminent danger for road users (n.º 8) -/
  imminentDanger : Bool
  /-- the interested party was notified for prior hearing -/
  hearingNotified : Bool
  /-- days elapsed since that notification -/
  hearingElapsed : Nat
  /-- the interested party has already replied -/
  replied : Bool
  /-- time limit fixed in the order for demolition/reposition (n.º 4), days -/
  limit : Nat
  /-- days elapsed since notification of the order -/
  orderElapsed : Nat
  /-- the order was complied with -/
  complied : Bool
  deriving Repr

/-- Source: DLR 15/1993/M [corpo] art. 21 n.ºs 5 e 8 (vigor 2026-11-20). The demolition/reposition
order may be issued after a prior hearing of 8 days from notification, unless there is imminent
danger to road users. -/
def orderIssuable (o : Order) : Bool :=
  o.imminentDanger || (o.hearingNotified && (o.replied || decide (8 < o.hearingElapsed)))

/-- Source: DLR 15/1993/M [corpo] art. 21 n.ºs 6 e 8 (vigor 2026-11-20). Coercive
demolition/reposition at the infractor's cost: after the time limit lapses without compliance (on a
properly issued order), or immediately in imminent danger. -/
def coerciveExecution (o : Order) : Bool :=
  o.imminentDanger || (orderIssuable o && !o.complied && decide (o.limit < o.orderElapsed))

/-- Source: DLR 15/1993/M [corpo] art. 21 n.º 7 (vigor 2026-11-20). Indemnity to the Region when
reposition of the previous situation is impossible. -/
def indemnityDue (repositionPossible : Bool) : Bool := !repositionPossible

theorem execucao_sem_audiencia_so_com_perigo (o : Order) (h : o.imminentDanger = false)
    (hx : coerciveExecution o = true) :
    o.hearingNotified = true ∧ (o.replied = true ∨ 8 < o.hearingElapsed) := by
  unfold coerciveExecution orderIssuable at hx
  rw [h] at hx
  cases hn : o.hearingNotified <;> cases hr : o.replied <;> simp_all

/-! ## DLR 50/2006/A (BEP-Açores) -/

/-- Source: DLR 50/2006/A [corpo] art. 9 n.ºs 1–3 (vigor 2024-12-31). A procedure is null when the
mandatory registration in the BEP-Açores was omitted (exceptions of art. 3 n.ºs 2 e 4 as input). -/
def procedureNull (mustRegister registered exceptedArt3 : Bool) : Bool :=
  mustRegister && !exceptedArt3 && !registered

/-- Source: DLR 50/2006/A [corpo] art. 9 n.º 4 (vigor 2024-12-31). Application periods start on the
day after the publication of the aviso in the BEP-Açores. -/
def applicationStart (published : Date) : Date := Date.addDays published 1

/-- Source: DLR 50/2006/A [corpo] art. 9 n.º 4 (vigor 2024-12-31). Last day of an application period
of `k` days (k ≥ 1): the k-th day counted from the day after publication. -/
def applicationEnd (published : Date) (k : Nat) : Date := Date.addDays published k

/-- Source: DLR 50/2006/A [corpo] art. 9 n.ºs 5 b) e 6 (vigor 2024-12-31). Information of art. 5
n.º 1 c) is shown for 90 consecutive days (renewable on express instruction), unless removed earlier
(lost usefulness or the interested party's initiative). `day` is the 0-based day of display. -/
def displayed5c (day : Nat) (renewals : Nat) (removed : Bool) : Bool :=
  !removed && decide (day < 90 * (renewals + 1))

/-! ## DLR 16/2009/M art. 35-B -/

/-- Source: DLR 16/2009/M [corpo] art. 35-B n.º 1 (vigor 2023-08-04). The regional risk assessment
must be updated every three years and whenever there are important changes. -/
def riskUpdateDue (monthsSinceLast : Nat) (importantChange : Bool) : Bool :=
  importantChange || decide (36 ≤ monthsSinceLast)

/-! ## DL 446/1985 (cláusulas contratuais gerais) -/

/-- The features of a general contractual clause relevant to art. 21. -/
structure Clause where
  a_altersOwnObligations : Bool := false
  b_exclusiveQualityCheck : Bool := false
  c_mismatchWithSamples : Bool := false
  d_excludesDefectDuties : Bool := false
  e_attestsKnowledge : Bool := false
  f_altersRisk : Bool := false
  g_burdenOfProof : Bool := false
  h_limitsJudicialProtection : Bool := false
  /-- the letter is "inferior a 11 ou a 2,5 milímetros" (computed under the chosen reading) -/
  smallLetter : Bool := false
  /-- line spacing, hundredths (1,15 = 115) -/
  spacing100 : Nat := 115
  deriving Repr

/-- Letter size below 11 (tenths of point, read as points) or below 2,5 mm (hundredths of mm):
either reading. -/
def smallLetterEither (pt10 mm100 : Nat) : Bool := decide (pt10 < 110) || decide (mm100 < 250)
/-- Letter size below both expressions. -/
def smallLetterBoth (pt10 mm100 : Nat) : Bool := decide (pt10 < 110) && decide (mm100 < 250)

/-- Source: DL 446/1985 [corpo] art. 21 i) (vigor 2021-08-25). Literal reading: small letter "e"
spacing below 1,15, cumulatively. -/
def clauseI (c : Clause) : Bool := c.smallLetter && decide (c.spacing100 < 115)

/-- Alternative (disjunctive) reading of art. 21 i): either defect suffices. -/
def clauseIDisj (c : Clause) : Bool := c.smallLetter || decide (c.spacing100 < 115)

/-- Source: DL 446/1985 [corpo] art. 21 (vigor 2021-08-25). Absolutely prohibited general clauses
("designadamente": the list is not exhaustive; only listed grounds are decided here). -/
def absolutelyProhibited (c : Clause) : Bool :=
  c.a_altersOwnObligations || c.b_exclusiveQualityCheck || c.c_mismatchWithSamples ||
  c.d_excludesDefectDuties || c.e_attestsKnowledge || c.f_altersRisk || c.g_burdenOfProof ||
  c.h_limitsJudicialProtection || clauseI c

/-- Finding 1: 6-point print with 1,15 spacing is not caught by i) read literally. -/
theorem literal_i_font_loophole :
    let c : Clause := { smallLetter := smallLetterBoth 60 150, spacing100 := 115 }
    absolutelyProhibited c = false ∧ clauseIDisj c = true := by decide

/-- Finding 1: 12-point print with single spacing is not caught by i) read literally. -/
theorem literal_i_spacing_loophole :
    let c : Clause := { smallLetter := smallLetterEither 120 300, spacing100 := 100 }
    absolutelyProhibited c = false ∧ clauseIDisj c = true := by decide

/-- Source: DL 446/1985 [corpo] art. 34 (vigor 2023-12-27). Courts send the decisions to the
Comissão within 30 days after res judicata. -/
def sendDeadline34 (resJudicata : Date) : Date := Date.addDays resJudicata 30

/-- Source: DL 446/1985 [corpo] art. 34-A n.º 1 (vigor 2023-04-03). Using absolutely prohibited
clauses (arts. 18.º and 21.º) is a very serious economic contraordenação (RJCE). -/
def veryseriousCO (usesArt18Clause usesArt21Clause : Bool) : Bool :=
  usesArt18Clause || usesArt21Clause

/-- Source: DL 446/1985 [corpo] art. 34-A n.ºs 2–3 (vigor 2023-04-03). In coordinated actions on
widespread infringements the fine maximum is 4 % of annual turnover in the Member States concerned,
or 2 000 000 € when that information is not available. -/
def withinWidespreadCap (turnover : Option Cents) (fine : Cents) : Bool :=
  match turnover with
  | some t => decide (fine * 100 ≤ 4 * t)
  | none => decide (fine ≤ 200000000)

theorem cap_unavailable_lower_for_large (t : Cents) (ht : 5000000100 ≤ t) :
    withinWidespreadCap none 200000001 = false ∧ withinWidespreadCap (some t) 200000001 = true := by
  unfold withinWidespreadCap Cents at *
  constructor
  · decide
  · simp; omega

/-- Attributions of the Comissão (art. 34-F n.º 2 a)–f)). -/
inductive Attribution | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 446/1985 [corpo] art. 34-F n.º 1 (vigor 1900-01-01). The Comissão acts only on
contracts outside sectors subject to a sectoral regulator. -/
def inScope34F (regulatedSector : Bool) : Bool := !regulatedSector

/-- Source: DL 446/1985 [corpo] art. 34-F n.º 4 (vigor 1900-01-01). Prior hearing of the proponents
before recommendations (b)) and opinions (d)). -/
def priorHearing : Attribution → Bool
  | .b | .d => true
  | _ => false

/-- Source: DL 446/1985 [corpo] art. 34-F n.º 5 (vigor 1900-01-01). For d) and e) the opinion is
issued within 30 working days of receipt of the request. -/
def opinionDeadlineWD : Attribution → Option Nat
  | .d | .e => some 30
  | _ => none

/-- Source: DL 446/1985 [corpo] art. 34-N (vigor 2023-12-27). The internal regulation is approved by
a majority of the members (absolute majority of all members). -/
def regulationApproved (members votesFor : Nat) : Bool := decide (members < 2 * votesFor)

/-- Source: DL 446/1985 [corpo] art. 34-N (vigor 2023-12-27). Approval within 90 days after
constitution. -/
def regulationDeadline (constituted : Date) : Date := Date.addDays constituted 90

/-! ## DL 204/2005 (ro-ro passenger ships) -/

/-- Source: DL 204/2005 [decreto] art. 2 d) (vigor 2024-12-09). A passenger: not crew nor employed
on board, and not a child under 1 year (age in months). -/
def isPassenger (crewOrEmployed : Bool) (ageMonths : Nat) : Bool :=
  !crewOrEmployed && decide (12 ≤ ageMonths)

/-- Source: DL 204/2005 [decreto] art. 2 a) (vigor 2024-12-09). Ro-ro passenger ship: more than 12
passengers and ro-ro cargo or special-category spaces. -/
def roRoPassenger (passengers : Nat) (roRoSpaces : Bool) : Bool :=
  roRoSpaces && decide (12 < passengers)

/-- Source: DL 204/2005 [decreto] art. 2 b) ii) (vigor 2024-12-09). Assembly threshold: at least 50
t or 1 % of the estimated structural mass, whichever is less (kg). -/
def assemblyThreshold (massKg : Nat) : Nat := Nat.min 50000 (massKg / 100)

/-- Source: DL 204/2005 [decreto] art. 2 b) (vigor 2024-12-09). Equivalent construction stage:
identifiable construction begun and assembly of at least the threshold. -/
def equivalentStage (identifiable : Bool) (assembledKg massKg : Nat) : Bool :=
  identifiable && decide (assemblyThreshold massKg ≤ assembledKg)

/-- Source: DL 204/2005 [decreto] art. 2 b)–c) (vigor 2024-12-09). Existing ship: keel laid (or
equivalent stage) before 5 December 2024; otherwise new. -/
def existingShip (keelOrStage : Date) : Bool := decide (keelOrStage < ⟨2024, 12, 5⟩)

theorem equiv_stage_threshold_50t (m : Nat) (h : 5000000 ≤ m) : assemblyThreshold m = 50000 := by
  unfold assemblyThreshold
  have : 50000 ≤ m / 100 := by omega
  simp [Nat.min_def]; omega

/-- Source: DL 204/2005 [decreto] art. 4 n.º 2 (vigor 2024-12-09). A significant wave height value
qualifies when its probability of being exceeded within a year is at most 10 % (milli-percent). -/
def hsQualifies (exceedanceProb : Rate) : Bool := decide (exceedanceProb ≤ 10000)

/-- Stability regimes (art. 6). -/
inductive Regime
  | solas2020B            -- parte B do capítulo II-1 da SOLAS 2020
  | annexIPartI           -- parte I do anexo I
  | annexIPartII          -- parte II do anexo I
  | annexIPartIPlus2009B  -- parte I do anexo I + parte B do cap. II-1 da SOLAS 2009
  deriving DecidableEq, Repr

/-- Source: DL 204/2005 [decreto] art. 6 n.ºs 1, 2, 5, 6 (vigor 2024-12-09). Admissible stability
regimes, by new / existing ship and persons certified (> 1350 or up to 1350). `coveredExisting`:
existing ship operating regularly after 2024-12-05 and not yet certified under the decree. -/
def admissible (isNew : Bool) (persons : Nat) (coveredExisting : Bool) : List Regime :=
  if isNew then
    if 1350 < persons then [.solas2020B] else [.annexIPartI, .annexIPartII]
  else if coveredExisting then
    if 1350 < persons then [.solas2020B, .annexIPartIPlus2009B] else [.annexIPartI, .annexIPartII]
  else []

theorem art6_cliff_1350 :
    admissible true 1350 false = [.annexIPartI, .annexIPartII] ∧
    admissible true 1351 false = [.solas2020B] := by decide

/-- Source: DL 204/2005 [decreto] art. 6 n.º 3 (vigor 2024-12-09). DGRM notifies the Commission of
the company's option within two months of the certificate's issue. -/
def notificationDeadline6 (certificate : Date) : Date := addMonths certificate 2

/-- Situations of art. 8. -/
inductive Service
  | supplementary      -- n.º 1: year-round operator adding ships for a shorter period
  | unforeseenReplacement  -- n.º 2: replacement ship for continuity (DL 93/2020)
  | seasonal           -- n.º 3: seasonal service, at most six months per year
  deriving DecidableEq, Repr

/-- Source: DL 204/2005 [decreto] art. 8 n.ºs 1–3 (vigor 2024-12-09). Advance notice to DGRM and the
other port States, in months (none for unforeseen replacement). -/
def noticeMonths : Service → Option Nat
  | .supplementary => some 1
  | .unforeseenReplacement => none
  | .seasonal => some 3

/-- Source: DL 204/2005 [decreto] art. 8 n.º 3 (vigor 2024-12-09). Seasonal regime: a period not
exceeding six months per year. -/
def seasonalEligible (monthsPerYear : Nat) : Bool := decide (monthsPerYear ≤ 6)

/-- Source: DL 204/2005 [decreto] art. 8 n.ºs 1–3 (vigor 2024-12-09); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The communication is on time when made at least the required
months before the start of operation (`none`: no communication made). -/
def noticeOnTime (s : Service) (notice : Option Date) (start : Date) : Bool :=
  match noticeMonths s with
  | none => true
  | some k => match notice with
    | some n => decide (n ≤ mesesAntes start k)
    | none => false

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : noticeOnTime .seasonal (some ⟨2025, 11, 30⟩) ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 204/2005 [decreto] art. 12 n.º 1 a)–c) (vigor 1900-01-01). Infractions: sailing
without the art. 9 certificate, sailing in a zone without adequate certification, failing the art. 8
n.ºs 1–3 communication. -/
def infraction12 (hasCertificate zoneCertified : Bool) (s : Option Service) (notice : Option Date)
    (start : Date) : Bool :=
  !hasCertificate || !zoneCertified ||
    (match s with
     | some sv => !noticeOnTime sv notice start
     | none => false)

theorem replacement_never_infraction_c (n : Option Date) (st : Date) :
    infraction12 true true (some .unforeseenReplacement) n st = false := by
  simp [infraction12, noticeOnTime, noticeMonths]

/-- Source: DL 204/2005 [decreto] art. 11 n.º 3 (vigor 2024-12-09). Shares of the coima proceeds in
percent: 60 % State, 15 % DGRM, 15 % entity that drew up the auto and decided, 10 % Fundo Azul. -/
def proceedsShares : List Int := [60, 15, 15, 10]

/-- Exact amount (cents × percent) of each share. -/
def shareAmounts (total : Cents) : List Int := proceedsShares.map (fun p => total * p)

theorem split_total (total : Cents) : (shareAmounts total).foldl (· + ·) 0 = total * 100 := by
  simp [shareAmounts, proceedsShares]
  unfold Cents at *
  omega

/-- Source: DL 204/2005 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Coima frame in cents:
individuals 2 200 € – 3 700 €, legal persons 10 000 € – 44 000 €. -/
def frame12 (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (1000000, 4400000) else (220000, 370000)

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). When the law does not distinguish
the maximum for negligence, negligence is punished only up to half the maximum. -/
def negligentMax (max : Cents) : Cents := max / 2

/-- Source: DL 204/2005 [decreto] art. 12 n.ºs 1–2 (vigor 1900-01-01). A fine is within the frame
(negligence punishable; RGCO art. 17 n.º 4 halves the maximum). -/
def fine12Valid (legalPerson negligent : Bool) (fine : Cents) : Bool :=
  let (lo, hi) := frame12 legalPerson
  decide (lo ≤ fine ∧ fine ≤ (if negligent then negligentMax hi else hi))

/-- Finding 2: no fine is valid for a negligent individual (1 850 € maximum < 2 200 € minimum). -/
theorem art12_negligent_individual_frame_empty (fine : Cents) :
    fine12Valid false true fine = false := by
  simp [fine12Valid, frame12, negligentMax]
  unfold Cents at *
  omega

theorem art12_negligent_legal_person_ok : fine12Valid true true 2200000 = true := by decide

/-! ## DL 88/2006 art. 7 (CET recipients) -/

/-- A candidate for a CET course. -/
structure Candidate where
  /-- age in completed years at the start of training -/
  ageAtStart : Nat
  /-- a) secondary course or equivalent, seeking qualification/reconversion -/
  reqA : Bool
  /-- b) basic level completed and attending a secondary-level modality or RVCC -/
  reqB : Bool
  /-- d) level-5 QNQ diploma, DET or higher-education degree, seeking requalification -/
  reqD : Bool
  /-- covered by compulsory schooling (n.º 3) -/
  compulsorySchooling : Bool
  /-- exceptional authorization of the DGEstE (n.º 3) -/
  dgesteAuthorized : Bool
  deriving Repr

/-- Source: DL 88/2006 [decreto] art. 7 n.ºs 1 e 3 (vigor 2022-06-01). Recipients: aged 18 or more
at the start and meeting a), b) or d); exceptionally, under 18 within compulsory schooling with
DGEstE authorization and meeting a), b) or d) at that date. -/
def cetEligible (c : Candidate) : Bool :=
  (c.reqA || c.reqB || c.reqD) &&
    (decide (18 ≤ c.ageAtStart) || (c.compulsorySchooling && c.dgesteAuthorized))

theorem cet_under18_needs_authorization (c : Candidate) (h : c.ageAtStart < 18)
    (he : cetEligible c = true) : c.dgesteAuthorized = true ∧ c.compulsorySchooling = true := by
  unfold cetEligible at he
  cases hc : c.compulsorySchooling <;> cases hd : c.dgesteAuthorized <;> simp_all <;> omega

/-! ## Lei 12/1993 art. 9-A (living organ donors) -/

/-- Social-protection regime of the donor. -/
inductive SocialRegime | convergente | geral
  deriving DecidableEq, Repr

/-- Source: Lei 12/1993 [corpo] art. 9-A n.º 2 (vigor 2021-01-01). The absence is justified by a
declaration of a doctor of the collecting health unit specifying the period. -/
def absenceJustified (medicalDeclaration : Bool) : Bool := medicalDeclaration

/-- Source: Lei 12/1993 [corpo] art. 9-A n.ºs 1, 3, 4 (vigor 2021-01-01). Daily amount during the
justified absence: convergent regime keeps the full remuneration; general regime gets a subsidy
equal to 100 % of the reference remuneration; meal allowance is never paid (returned as second
component, always 0). -/
def donorPay (r : SocialRegime) (justified : Bool)
    (remuneration refRemuneration : Cents) : Cents × Cents :=
  if !justified then (0, 0)
  else match r with
    | .convergente => (remuneration, 0)
    | .geral => (refRemuneration, 0)

theorem donor_no_meal_allowance (r : SocialRegime) (j : Bool)
    (a b : Cents) : (donorPay r j a b).2 = 0 := by
  cases j <;> cases r <;> rfl

/-! ## DL 125/1997 (gas distribution networks) -/

/-- Source: DL 125/1997 [corpo] art. 8 n.ºs 1–2 (vigor 2008-01-14). The transferee must communicate
the transfer of ownership within 30 days of the transfer. -/
def transferNoticeOnTime (byTransferee : Bool) (daysAfter : Nat) : Bool :=
  byTransferee && decide (daysAfter ≤ 30)

/-- Source: DL 125/1997 [corpo] art. 8 n.ºs 3–4 (vigor 2008-01-14). The owner must communicate a
change of operator within five days, with the new operator's declaration assuming responsibility. -/
def operatorChangeNoticeOk (byOwner withDeclaration : Bool) (daysAfter : Nat) : Bool :=
  byOwner && withDeclaration && decide (daysAfter ≤ 5)

/-- Source: DL 125/1997 [corpo] art. 11 n.º 1 (vigor 2008-01-14). Five-yearly periodic inspection,
including a tightness test: compliant on `today` if the last inspection (with test) is at most five
years old. -/
def inspectionCompliant (last : Date) (withTightnessTest : Bool) (today : Date) : Bool :=
  withTightnessTest && decide (today ≤ addMonths last 60)

/-- Source: DL 125/1997 [corpo] art. 11 n.º 2 (vigor 2008-01-14). Networks existing at publication
(1997-05-23, DR header) had to be tested within three years. -/
def existingNetworkDeadline : Date := addMonths ⟨1997, 5, 23⟩ 36

theorem existingNetworkDeadline_value : existingNetworkDeadline = ⟨2000, 5, 23⟩ := by decide

end Law.Acts.Varios.P1821
