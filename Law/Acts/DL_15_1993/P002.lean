import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 15/1993 (drugs): search and expert examination, coercion, destruction, sanctions, deadlines

## Articles formalized
53 (search/expert examination: authorisation and refusal offence), 55 (treatment obligation as coercion measure, limit on
pre-trial detention), 62 n.º 4 (destruction deadlines), 67 (accessory sanctions in contra-ordenação proceedings),
70-A (annual report date), 71 n.º 2 (periodic update of the portaria), 76 (entry into force and regulation deadline).

## Modelling choices and readings
* Facts left to judgment (indícios, "se necessário", "necessidades cautelares de especial relevância", "sempre que possível",
  "revelem uma necessidade de intervenção") are Boolean inputs.
* Art. 53 n.º 3: «sem prejuízo do que se refere no n.º 1 do artigo anterior» leaves art. 52 n.º 1
  as it is. That number is only about the «perícia adequada à determinação do seu estado», of an
  arguido said to be drug-dependent, and it «é ordenada»: it does not dispense with the order, and
  says nothing of a search or of an examination for drugs in the body. So the exception is a kind of
  measure (`Diligencia.periciaToxicodependencia`), lawful when ordered.
* Art. 53 n.º 4: art. 48 sends to the Código Penal, which sets the minimum of the prison term (one
  month, art. 41 n.º 1) and of the fine (10 days, art. 47 n.º 1). Prison is in whole months.
* Art. 55 n.º 1: the maximum of the penalty is in months, so that three years and one month is more
  than three years.
* Art. 62 n.º 4: the DL has no counting rule, and art. 51 n.º 2 sends to the Código de Processo
  Penal, whose art. 104 n.º 1 counts by the civil procedure (CPC art. 138): continuous days,
  suspended in the judicial holidays unless the period runs in them (`urgente`: CPP art. 104 n.º 2,
  for example with an arguido in custody), and an end on a day the courts are closed passes to the
  next working day. The 30 days run from the order. The other reading takes the destruction as a
  material act, outside the procedure: consecutive days, with an end on a Sunday or holiday passed
  (`destructionExecutionDeadlineMaterial`).
* Art. 70-A n.º 1: 31 March is the end of a period for an act; on a Sunday or holiday it passes to
  the next working day (CC arts. 279 e) and 296).
* The calendar is `Law.Prazos.calendario`; regional and municipal holidays and tolerância de ponto
  are not in it.
* Art. 76 n.º 1: "30 dias após a sua publicação" is publication date + 30 calendar days (publication: 1993-01-22).
  The 60-day regulation period of n.º 2 is counted from the same date.
* Art. 71 n.º 2 is modelled only as a "due" predicate; "sempre que possível" is an input. «A cada
  seis meses» is a periodicity, so its date does not pass from a Sunday or holiday.

## Findings
None.

## Left out
Arts. 65 and 68 (triaged); art. 53 n.os 1–2 (open-textured operational duties, only reflected in
the inputs of n.os 3 and 4); art. 55 n.os 2, 3, 5 and 6 (communication to the establishment, proof
in the form and time the court sets, place of detention, and the remission to art. 44 n.º 5);
art. 62 n.os 1–3 and 5–8 (procedure and organisation); art. 71 n.º 1 (content of the portaria) and
n.º 3 (probative value, by remission to CPP art. 163).
-/

namespace Law.Acts.DL_15_1993.P002

open Law
open Law.Prazos (fimDoPrazo fimProcessual passaFim)

/-! ## Art. 53 -/

/-- The measures of arts. 52 n.º 1 and 53. -/
inductive Diligencia where
  | revista
  /-- the examination for drugs hidden or carried in the body (art. 53 n.º 1) -/
  | periciaNoCorpo
  /-- the examination of the state of a drug-dependent arguido (art. 52 n.º 1) -/
  | periciaToxicodependencia
  deriving DecidableEq

/-- Inputs for art. 53 n.os 3 and 4. -/
structure Search where
  diligencia : Diligencia
  /-- the person consents to the search or examination -/
  consent : Bool
  /-- the examination of art. 52 n.º 1 was ordered, during the inquérito or the instrução -/
  ordemArt52 : Bool
  /-- prior authorisation of the competent judicial authority (art. 53 n.º 3) -/
  judicialAuthorisation : Bool
  /-- the person was duly warned of the criminal consequences of the refusal -/
  warned : Bool
  refuses : Bool

/-- Without consent, a search or an examination for drugs in the body needs prior authorisation. The
examination of art. 52 n.º 1 needs its own order.
Source: DL 15/1993 [decreto] art. 53 n.º 3 (vigor 1900-01-01), with art. 52 n.º 1. -/
def Search.lawful (s : Search) : Bool :=
  match s.diligencia with
  | .periciaToxicodependencia => s.ordemArt52
  | _ => s.consent || s.judicialAuthorisation

/-- The refusal of a search or examination «autorizada nos termos do número anterior», after the
warning. The examination of art. 52 n.º 1 is not authorised under n.º 3.
Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01). -/
def Search.refusalOffence (s : Search) : Bool :=
  s.diligencia != .periciaToxicodependencia && s.warned && s.refuses && !s.consent &&
    s.judicialAuthorisation

/-- Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Penalty frame of the refusal: prison up to 2 years or fine up
to 240 days; `(maxPrisonYears, maxFineDays)`. -/
def refusalFrame : Nat × Nat := (2, 240)

/-- A sentence within the frame: either prison, in months, or a fine, in days, never both. The
minimums are those of the Código Penal, through art. 48.
Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01); DL 48/1995 [corpo] arts. 41 n.º 1 and
47 n.º 1 (vigor 2007-09-15). -/
def refusalSentenceOk (prisonMonths fineDays : Nat) : Bool :=
  (prisonMonths == 0 && decide (10 ≤ fineDays) && decide (fineDays ≤ refusalFrame.2)) ||
    (fineDays == 0 && decide (1 ≤ prisonMonths) && decide (prisonMonths ≤ 12 * refusalFrame.1))

example : [(0, 0), (0, 9), (0, 10), (0, 240), (0, 241), (1, 0), (24, 0), (25, 0), (1, 10)].map
    (fun p => refusalSentenceOk p.1 p.2) =
    [false, false, true, true, false, true, true, false, false] := by decide

/-- Without a warning or without authorisation, there is no refusal offence. -/
theorem no_offence_without_warning (s : Search) (h : s.warned = false) : s.refusalOffence = false := by
  simp [Search.refusalOffence, h]

theorem no_offence_without_authorisation (s : Search) (h : s.judicialAuthorisation = false) :
    s.refusalOffence = false := by
  simp [Search.refusalOffence, h]

/-- The offence presupposes a lawful search or examination. -/
theorem offence_implies_lawful (s : Search) (h : s.refusalOffence = true) : s.lawful = true := by
  obtain ⟨d, c, o, j, w, r⟩ := s
  cases d <;> simp_all [Search.refusalOffence, Search.lawful]

/-- Art. 52 n.º 1 does not make a search lawful: without consent it needs the authorisation. -/
theorem revista_exige_autorizacao (s : Search) (hd : s.diligencia = .revista)
    (hc : s.consent = false) : s.lawful = s.judicialAuthorisation := by
  simp [Search.lawful, hd, hc]

/-- Refusing the examination of art. 52 n.º 1 is not the offence of n.º 4, which needs an
authorisation «nos termos do número anterior». Other offences are not looked at here. -/
theorem art52_refusal_not_offence (s : Search)
    (h : s.diligencia = .periciaToxicodependencia) : s.refusalOffence = false := by
  simp [Search.refusalOffence, h]

/-! ## Art. 55 -/

/-- The judge may impose the treatment if the maximum prison term, in months, is above three years
and the defendant was found to be drug-dependent under art. 52.
Source: DL 15/1993 [decreto] art. 55 n.º 1 (vigor 1900-01-01). -/
def canImposeTreatment (maxPrisonMonths : Nat) (toxicodependent : Bool) : Bool :=
  decide (maxPrisonMonths > 36) && toxicodependent

/-- Source: DL 15/1993 [decreto] art. 55 n.º 4 (vigor 1900-01-01). Pre-trial detention is not imposed on a defendant with a
treatment programme under way, unless concrete precautionary needs of special relevance exist. -/
def pretrialDetentionAllowed (inTreatment : Bool) (specialPrecautionaryNeeds : Bool) : Bool :=
  !inTreatment || specialPrecautionaryNeeds

/-- Exactly three years maximum is not enough for n.º 1. -/
theorem treatment_threshold_strict :
    canImposeTreatment 36 true = false ∧ canImposeTreatment 37 true = true := by decide

/-- Without a treatment programme art. 55 n.º 4 does not restrict detention. -/
theorem detention_free_without_treatment (n : Bool) : pretrialDetentionAllowed false n = true := by simp [pretrialDetentionAllowed]

/-! ## Art. 62 n.º 4 -/

/-- Last day of the order to destroy the remaining drug, five days after the lab report is joined.
`urgente`: the period runs in the judicial holidays (CPP art. 104 n.º 2).
Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01), with art. 51 n.º 2; DL 78/1987
[corpo] art. 104 (vigor 2007-09-15). -/
def destructionOrderDeadline (urgente : Bool) (reportJoined : Date) : Date :=
  fimProcessual urgente reportJoined 5

/-- Last day to carry out the order, 30 days after it, counted as a period of the procedure.
Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01), with art. 51 n.º 2; DL 78/1987
[corpo] art. 104 (vigor 2007-09-15). -/
def destructionExecutionDeadline (urgente : Bool) (orderDate : Date) : Date :=
  fimProcessual urgente orderDate 30

/-- The other reading: the destruction is a material act, and its 30 days are consecutive.
Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] arts.
279 e) and 296 (vigor 1900-01-01). -/
def destructionExecutionDeadlineMaterial (orderDate : Date) : Date := fimDoPrazo orderDate 30

/-- The order comes after the report and the destruction after the order, each by its last day.
Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01). -/
def destructionOnTime (urgente : Bool) (reportJoined orderDate executedDate : Date) : Bool :=
  decide (reportJoined ≤ orderDate) &&
    decide (orderDate ≤ destructionOrderDeadline urgente reportJoined) &&
    decide (orderDate ≤ executedDate) &&
    decide (executedDate ≤ destructionExecutionDeadline urgente orderDate)

/-- Destroying the drug before the order is never in time. -/
theorem destruction_before_order (urgente : Bool) (reportJoined orderDate executedDate : Date)
    (h : ¬ orderDate ≤ executedDate) :
    destructionOnTime urgente reportJoined orderDate executedDate = false := by
  simp [destructionOnTime, h]

/-- Five days from Monday, 2 March 2026, end on a Saturday; from 14 July 2026, on a Sunday, or on
4 September if the period stops in the judicial holidays. -/
example : destructionOrderDeadline false ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    destructionOrderDeadline true ⟨2026, 7, 14⟩ = ⟨2026, 7, 20⟩ ∧
    destructionOrderDeadline false ⟨2026, 7, 14⟩ = ⟨2026, 9, 4⟩ := by decide +kernel

/-- Thirty days from 6 March 2026 end on Easter Sunday. The two readings part when the period stops
in the judicial holidays. -/
example : destructionExecutionDeadline true ⟨2026, 3, 6⟩ = ⟨2026, 4, 6⟩ ∧
    destructionExecutionDeadlineMaterial ⟨2026, 3, 6⟩ = ⟨2026, 4, 6⟩ ∧
    destructionExecutionDeadlineMaterial ⟨2026, 7, 10⟩ = ⟨2026, 8, 10⟩ ∧
    destructionExecutionDeadline false ⟨2026, 7, 10⟩ = ⟨2026, 9, 25⟩ := by decide +kernel

example : [(⟨2024, 1, 15⟩, ⟨2024, 2, 14⟩), (⟨2024, 1, 16⟩, ⟨2024, 2, 14⟩),
    (⟨2024, 1, 15⟩, ⟨2024, 1, 1⟩), (⟨2024, 1, 9⟩, ⟨2024, 2, 1⟩)].map
    (fun p : Date × Date => destructionOnTime false ⟨2024, 1, 10⟩ p.1 p.2) =
    [true, false, false, false] := by decide +kernel

/-! ## Art. 67 -/

/-- Accessory sanctions of art. 67 n.º 1. -/
structure AccessorySanctions where
  /-- apprehension of objects used in the offence (n.º 1 proper) -/
  seizure : Bool
  /-- revocation or suspension of the authorisation (a) -/
  authorisationRevoked : Bool
  /-- ban from profession or activity (b), in months, 0 = none -/
  banMonths : Nat

/-- Source: DL 15/1993 [decreto] art. 67 n.º 1 (vigor 1900-01-01). Admissible accessory sanctions: the ban is at most three years
(36 months); the sanctions presuppose a contra-ordenação proceeding. -/
def AccessorySanctions.admissible (a : AccessorySanctions) (inContraOrdenacaoProceeding : Bool) : Bool :=
  (!(a.seizure || a.authorisationRevoked || decide (a.banMonths > 0)) || inContraOrdenacaoProceeding) &&
    decide (a.banMonths ≤ 36)

/-- Source: DL 15/1993 [decreto] art. 67 n.º 2 (vigor 1900-01-01). If the same fact is also a crime, the agent is punished for
the crime, but the accessory sanctions of the contra-ordenação may still apply. Returns
`(punishedAsCrime, accessoryStillApplicable)`. -/
def concurrence (alsoCrime : Bool) : Bool × Bool := (alsoCrime, true)

theorem ban_limit_three_years (a : AccessorySanctions) (h : a.admissible true = true) : a.banMonths ≤ 36 := by
  simp [AccessorySanctions.admissible] at h
  exact h

theorem accessory_survives_crime : (concurrence true).2 = true := rfl

/-! ## Art. 70-A -/

/-- Last day of the Government's annual report to the Assembleia da República: 31 March, passed from
a Sunday or holiday to the next working day.
Source: DL 15/1993 [decreto] art. 70-A n.º 1 (vigor 1996-09-08); DL 47344/1966 [anexo] arts. 279 e)
and 296 (vigor 1900-01-01). -/
def annualReportDeadline (year : Nat) : Date := passaFim ⟨year, 3, 31⟩

/-- Source: DL 15/1993 [decreto] art. 70-A n.º 1 (vigor 1996-09-08). Report delivered on time. -/
def annualReportOnTime (year : Nat) (delivered : Date) : Bool := delivered ≤ annualReportDeadline year

/-- In 2024, 31 March was Easter Sunday. -/
example : annualReportDeadline 2024 = ⟨2024, 4, 1⟩ ∧ annualReportDeadline 2025 = ⟨2025, 3, 31⟩ := by
  decide +kernel

/-! ## Art. 71 -/

/-- Source: DL 15/1993 [decreto] art. 71 n.º 2 (vigor 2023-10-01). The portaria must be updated, where possible, every six
months, or as soon as scientific developments or consumption indicators show a need to intervene. -/
def portariaUpdateDue (monthsSinceLastUpdate : Nat) (possible needShown : Bool) : Bool :=
  needShown || (decide (monthsSinceLastUpdate ≥ 6) && possible)

theorem update_due_when_need (m : Nat) (p : Bool) : portariaUpdateDue m p true = true := by simp [portariaUpdateDue]

/-! ## Art. 76 -/

/-- Publication date of DL 15/93 (DR 18/1993, 1993-01-22). -/
def publication : Date := ⟨1993, 1, 22⟩

/-- Source: DL 15/1993 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 15/1993 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Regulation of arts. 2 n.os 4 and 5, 5 to 20 and 65 within 60
days after publication. -/
def regulationDeadline : Date := publication.addDays 60

theorem entry_date : entryIntoForce = ⟨1993, 2, 21⟩ := by decide +kernel

theorem regulation_date : regulationDeadline = ⟨1993, 3, 23⟩ := by decide +kernel

/-- The regulation deadline falls after entry into force: the regulated provisions are in force for 30 days
before the regulation is due. -/
theorem regulation_after_entry : entryIntoForce < regulationDeadline := by decide +kernel

end Law.Acts.DL_15_1993.P002
