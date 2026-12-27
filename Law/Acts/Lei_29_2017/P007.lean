import Law.Common
import Law.Trabalho.Contraordenacoes
import Law.Civil.GeralObrigacoes
import Law.Prazos.Suspensos

/-!
# Lei n.º 29/2017 (posting of workers; cross-border enforcement) — batch 007

## Formalized
Articles formalized (`corpo`): 3 n.º 2 (ACT as requesting / requested authority), 3-C (long-term
posting: 12/18 months, exclusions, notice, replacement chains, outbound workers, contra-ordenação),
7 (deadlines for answering information requests), 9 (control measures: declaration, documents,
one-year presentation duty, offences), 14 n.ºs 1–4 (contents of collection / notification requests;
one-month deadline), 17 (grounds for refusal, 350 € floor), 19 n.ºs 2–3 (conversion into euros at the
rate of the imposition date), 22 (collection procedure: impossibility, court execution test, 10-day
re-sending).
Triaged: art. 5 (information duties), art. 6 (administrative cooperation) — organisational.

## Modelling choices and readings
* Months per CC art. 279 c) (`Law.Civil.GeralObrigacoes.addMonths`). Art. 3-C: "duração efetiva …
  superior a 12 meses" / "após 18 meses" — the posting's effective duration in days (accumulated per
  n.º 5) is laid from the start date; the n.º 1 conditions apply when the date so reached is strictly
  after start + 12 (or 18) months.
* Art. 3-C n.º 4 "com a antecedência mínima de 30 dias relativamente ao termo desse período":
  "desse período" read as the 12-month period of n.º 1 (calendar days). A late communication does
  not trigger the n.º 3 extension. For postings whose initial foreseeable duration is ≥ 12 months the
  text sets no deadline: the model accepts the communication whatever its date (literal reading).
* Art. 3-C n.º 6: outbound workers are entitled to the n.º 1 conditions with no duration condition
  (the text refers to "as condições de trabalho referidas no n.º 1", not to its 12-month trigger);
  "regime mais favorável" = maximum of the levels, on one numeric scale.
* Art. 7 "dias úteis": the working days of the Código do Procedimento Administrativo, art. 87
  (`Law.Prazos.cpaEnd`), counted from the day after receipt, without tolerância de ponto. Urgency
  requires both "devidamente fundamentados" and "requerem a consulta de registos".
* The month of art. 14 n.º 4 and the 10 days of art. 22 n.º 3 (calendar days: art. 7 says «dias
  úteis» when it means them, and art. 22 does not) are periods for an act: their last day passes
  from a Sunday or holiday to the next working day (Código Civil art. 279 e),
  `Law.Prazos.passaFim`). Other readings, not encoded: periods of the administrative or of the
  contra-ordenação procedure, where a Saturday also moves the end (CPA art. 87.º f); Lei 107/2009
  art. 6.º), and the 10 days count working days under the CPA. The advance of art. 3-C n.º 4, the
  thresholds of art. 3-C, the declaration "até ao início" of art. 9 n.º 1 a) and the year of art.
  9 n.º 1 c) do not pass. The calendar has the national holidays; the regional and municipal ones
  are not in it.
* Art. 9 n.º 1 c): presentation is due when the notification falls on or before cessation + 1 year,
  read as the limit of the duty. Read as the last day to present, it would pass as above.
  Each paragraph violated is a separate offence (n.º 6); n.º 5 extends the same duties to providers
  from non-member States, so the provider's origin is not an input.
* Art. 17 n.º 2 b) "inferior a (euro) 350 ou ao equivalente": the equivalent is computed with the
  art. 19 n.º 3 conversion (rate in force when the sanction was imposed) — a reading; art. 17 itself
  names no rate. Exchange rates are euro-cents per 10⁶ minor units (parameter), truncated.
* Art. 22 n.º 3 "no prazo de 10 dias": calendar days from the return of the file to the ACT.

## Theorems
* `extension_implies_base`: an 18-month threshold is never reached before the 12-month one.
* `timely_extension_example` / `late_communication_example`: a 400-day posting starting 2025-01-15 is
  outside the n.º 1 conditions with a timely communication, inside them with one sent 10 days before
  the 12-month mark.
* `long_foreseen_any_date`: for postings foreseen at ≥ 12 months any communication date — even one
  after month 12 — extends the threshold (see notes).
* `replacement_no_reset`: under n.º 5 replacing the worker never shortens the counted duration.
* `outbound_day_one`: an outbound worker has the n.º 1 conditions from day one, whereas an inbound
  posting of the same length (one day) does not — asymmetry chosen by the text.
* `excluded_never_covered`: the n.º 2 matters are never covered, whatever the duration.
* `respDays_le_25`, `urgent_unfounded_25`: answer periods never exceed 25 working days; an urgent
  request without due reasons falls back to 25.
* `late_notification_no_offence`: a notification more than a year after cessation cannot ground a
  9 n.º 1 c) offence.
* `floor_cliff`: 349,99 € can be refused on the 17 n.º 2 b) ground, 350,00 € cannot.
* `notification_no_floor`: a complete, matching notification request can never be refused, whatever
  the amount.
* `court_abstains_below_costs`: under 22 n.º 2 an amount below probable costs is never executed, even
  with sufficient assets.
* `art22_addressee_is_act`: see notes.

## Findings
None.

## Notes (not findings)
* Art. 22 n.º 3 tells the ACT to re-send the file "à autoridade competente requerente … para os efeitos
  previstos no artigo 16.º". In the situation of art. 16 n.º 1 (foreign provider posting into Portugal)
  the requesting authority is the ACT itself (art. 3 n.º 2 a), `art22_addressee_is_act`); the addressee
  meant is the authority of the State of establishment (art. 16 n.º 1). The purpose clause resolves
  it; only the label is wrong.
* Art. 3-C n.º 4 imposes 30 days' notice only on postings initially foreseen at < 12 months; postings
  foreseen at ≥ 12 months have no stated deadline (`long_foreseen_any_date`). Whether a communication
  after month 12 can defer rights already accrued is not answered by the text.
* Art. 9 n.º 4 ties the place of conservation to the posting period, while n.º 1 c) requires
  presentation up to one year after cessation; n.º 1 b) (conservation) itself has no end date, so
  there is no conflict.

## Left out
Art. 3 n.º 1 (definitions, used only as labels), art. 14 n.º 5 and art. 19 n.ºs 1 and 4 (reporting,
allocation of proceeds, waiver of costs: nothing to decide).
-/

namespace Law.Acts.Lei_29_2017.P007

open Law Law.Date
open Law.Trabalho.Contraordenacoes (Grav)
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Prazos (passaFim cpaEnd calendario)

/-! ## Art. 3 n.º 2 — role of the ACT -/

/-- Direction of a posting relative to Portugal. -/
inductive Direction
  /-- provider established in another Member State posts workers in Portugal -/
  | inbound
  /-- provider established in Portugal posts workers in another Member State -/
  | outbound
  deriving DecidableEq, Repr

inductive Role | requerente | requerida
  deriving DecidableEq, Repr

/-- Source: Lei 29/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The ACT acts as requesting authority
for postings into Portugal (a) and as requested authority for postings by Portuguese providers abroad (b). -/
def actRole : Direction → Role
  | .inbound => .requerente
  | .outbound => .requerida

/-! ## Art. 3-C — long-term posting -/

/-- Source: Lei 29/2017 [corpo] art. 3-C n.º 5 (vigor 2020-12-09). Effective duration of a chain of
replacing posted workers: periods add up when they perform the same task at the same place. -/
def chainDays (previous : List Nat) (current : Nat) (sameTaskPlace : Bool) : Nat :=
  if sameTaskPlace then previous.sum + current else current

structure LongPosting where
  start : Date
  /-- effective (accumulated, n.º 5) duration in days -/
  effDays : Nat
  /-- n.º 4: initial foreseeable duration below 12 months -/
  foreseenUnder12 : Bool
  /-- n.º 3: date of the reasoned communication to the ACT, if any -/
  commDate : Option Date

/-- Source: Lei 29/2017 [corpo] art. 3-C n.ºs 3–4 (vigor 2020-12-09). The reasoned communication
extends the threshold; if the posting was foreseen at < 12 months it must be made at least 30 days
before the end of the 12-month period. -/
def extended (p : LongPosting) : Bool :=
  match p.commDate with
  | none => false
  | some c => if p.foreseenUnder12 then decide (c.addDays 30 ≤ addMonths p.start 12) else true

/-- Source: Lei 29/2017 [corpo] art. 3-C n.ºs 1 and 3 (vigor 2020-12-09). Threshold date: 12 months,
or 18 months after an effective communication. -/
def threshold (p : LongPosting) : Date :=
  addMonths p.start (if extended p then 18 else 12)

/-- Source: Lei 29/2017 [corpo] art. 3-C n.º 1 (vigor 2020-12-09). "duração efetiva … superior a":
the n.º 1 conditions apply once the effective duration passes the threshold. -/
def fullConditions (p : LongPosting) : Bool :=
  decide (threshold p < p.start.addDays p.effDays)

/-- Matters for art. 3-C n.º 2. -/
inductive Matter
  | general
  | contractFormationOrTermination
  | nonCompete
  | supplementaryPension
  deriving DecidableEq, Repr

/-- Source: Lei 29/2017 [corpo] art. 3-C n.ºs 1–2 (vigor 2020-12-09). An inbound long-term posted
worker is covered on a matter iff the threshold is passed and the matter is not excluded by n.º 2. -/
def inboundCovered (p : LongPosting) (m : Matter) : Bool :=
  fullConditions p && m == .general

/-- Source: Lei 29/2017 [corpo] art. 3-C n.º 6 (vigor 2020-12-09). Worker of a Portuguese company
active in another State: entitled to the n.º 1 conditions (no duration condition), without prejudice to a
more favourable regime of the applicable law or contract. Returns the level actually due. -/
def outboundLevel (ptLevel applicableLaw contract : Int) : Int :=
  max ptLevel (max applicableLaw contract)

/-- Source: Lei 29/2017 [corpo] art. 3-C n.º 6 (vigor 2020-12-09). Entitlement of an outbound worker
(independent of duration and matter list of n.º 2, which only qualifies n.º 1's extension for inbound
postings). -/
def outboundEntitled (_effDays : Nat) : Bool := true

/-- Source: Lei 29/2017 [corpo] art. 3-C n.º 7 (vigor 2020-12-09). Violation of n.ºs 1 and 6 is grave. -/
def sev3C : Grav := .grave

theorem extension_implies_base (p : LongPosting) (h : fullConditions p = true) :
    decide (addMonths p.start 12 < p.start.addDays p.effDays) = true := by
  unfold fullConditions threshold at h
  cases he : extended p <;> simp only [he] at h
  · simpa using h
  · have h1 := Law.Civil.GeralObrigacoes.addMonths_strict p.start (show 12 < 18 by decide)
    simp only [decide_eq_true_eq] at h ⊢
    exact Nat.lt_trans h1 h

theorem timely_extension_example :
    fullConditions ⟨⟨2025, 1, 15⟩, 400, true, some ⟨2025, 12, 1⟩⟩ = false := by decide

theorem late_communication_example :
    fullConditions ⟨⟨2025, 1, 15⟩, 400, true, some ⟨2026, 1, 5⟩⟩ = true := by decide

theorem long_foreseen_any_date (s c : Date) (d : Nat) :
    extended ⟨s, d, false, some c⟩ = true := rfl

theorem replacement_no_reset (prev : List Nat) (cur : Nat) (b : Bool) :
    cur ≤ chainDays prev cur b := by
  unfold chainDays; cases b <;> simp

theorem outbound_day_one :
    outboundEntitled 1 = true ∧
    inboundCovered ⟨⟨2025, 1, 15⟩, 1, false, none⟩ .general = false := by decide

theorem excluded_never_covered (p : LongPosting) (m : Matter) (hm : m ≠ .general) :
    inboundCovered p m = false := by
  unfold inboundCovered; cases m <;> simp_all

/-! ## Art. 7 — answer periods -/

/-- Source: Lei 29/2017 [corpo] art. 7 n.º 1 (vigor 2020-12-09). Working days to answer: 2 for duly
reasoned urgent requests needing a register check (a); otherwise 25, unless a shorter period is mutually
agreed (b). -/
def respDays (urgent dulyReasoned needsRegisters : Bool) (agreed : Option Nat) : Nat :=
  if urgent && dulyReasoned && needsRegisters then 2
  else match agreed with
    | some k => min k 25
    | none => 25

/-- Source: Lei 29/2017 [corpo] art. 7 n.º 1 (vigor 2020-12-09). Last day to answer, counted from
receipt.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). The count of working days. -/
def respDeadline (receipt : Date) (urgent dulyReasoned needsRegisters : Bool)
    (agreed : Option Nat) : Date :=
  Date.ofDays (cpaEnd calendario false receipt.toDays
    (respDays urgent dulyReasoned needsRegisters agreed))

example : respDeadline ⟨2026, 12, 11⟩ true true true none = ⟨2026, 12, 15⟩ := by decide +kernel

/-- Two working days after Friday, 4 December 2026: Tuesday the 8th is a holiday. -/
example : respDeadline ⟨2026, 12, 4⟩ true true true none = ⟨2026, 12, 9⟩ := by decide +kernel

theorem respDays_le_25 (u r g : Bool) (a : Option Nat) : respDays u r g a ≤ 25 := by
  unfold respDays
  split
  · omega
  · cases a <;> simp; omega

theorem urgent_unfounded_25 (g : Bool) : respDays true false g none = 25 := by
  cases g <;> rfl

/-! ## Art. 9 — control measures -/

structure Art9Facts where
  serviceStart : Date
  declDate : Option Date
  /-- n.º 1 a) i)–vi) -/
  declContentsComplete : Bool
  /-- n.º 1 b) i)–iv) -/
  copiesKept : Bool
  /-- n.º 1 d) -/
  liaisonDesignated : Bool
  cessation : Date
  /-- notification by the ACT to present the documents -/
  notified : Option Date
  presented : Bool
  /-- n.º 2: official form, sent electronically -/
  formElectronic : Bool
  /-- n.º 3: in Portuguese or with certified translation (when requested) -/
  portugueseOrTranslated : Bool
  /-- n.º 4: kept for the whole posting in an accessible, identified place in Portugal -/
  keptInPortugal : Bool

/-- Source: Lei 29/2017 [corpo] art. 9 n.º 1 c) (vigor 2020-12-09). Presentation is due when notified
up to one year after cessation. -/
def presentationDue (f : Art9Facts) : Bool :=
  match f.notified with
  | none => false
  | some n => decide (n ≤ addYears f.cessation 1)

/-- Source: Lei 29/2017 [corpo] art. 9 n.º 1 (vigor 2020-12-09). Breach of n.º 1: declaration missing,
after the start of the service, or incomplete; copies not kept; due presentation not made; no liaison. -/
def breachN1 (f : Art9Facts) : Bool :=
  (match f.declDate with
   | none => true
   | some d => decide (f.serviceStart < d) || !f.declContentsComplete)
  || !f.copiesKept || (presentationDue f && !f.presented) || !f.liaisonDesignated

inductive Offence9 | n1 | n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: Lei 29/2017 [corpo] art. 9 n.ºs 2–6 (vigor 2020-12-09). Offences committed (each paragraph
separately); n.º 2 only when the declaration was communicated in breach of it. -/
def offences9 (f : Art9Facts) : List Offence9 :=
  (if breachN1 f then [.n1] else []) ++
  (if f.declDate.isSome && !f.formElectronic then [.n2] else []) ++
  (if !f.portugueseOrTranslated then [.n3] else []) ++
  (if !f.keptInPortugal then [.n4] else [])

/-- Source: Lei 29/2017 [corpo] art. 9 n.º 6 (vigor 2020-12-09). Breach of n.ºs 1, 3, 4 grave; of n.º 2 leve. -/
def sev9 : Offence9 → Grav
  | .n2 => .leve
  | _ => .grave

theorem late_notification_no_offence (f : Art9Facts) (n : Date)
    (hn : f.notified = some n) (hlate : addYears f.cessation 1 < n)
    (hdecl : ∃ d, f.declDate = some d ∧ d ≤ f.serviceStart)
    (hok : f.declContentsComplete = true ∧ f.copiesKept = true ∧ f.liaisonDesignated = true) :
    breachN1 f = false := by
  obtain ⟨d, hd, hle⟩ := hdecl
  have hp : presentationDue f = false := by
    unfold presentationDue; rw [hn]
    simp only [decide_eq_false_iff_not]
    intro h; exact absurd (Nat.lt_of_lt_of_le hlate h) (Nat.lt_irrefl _)
  have hnl : ¬ f.serviceStart < d := fun h => absurd (Nat.lt_of_lt_of_le h hle) (Nat.lt_irrefl _)
  unfold breachN1; rw [hd, hp]; simp [hnl, hok]

/-! ## Art. 14 — contents of the request; one-month period -/

structure Request14 where
  /-- n.º 1: uniform instrument used -/
  uniformInstrument : Bool
  /-- n.º 2 a)–e) -/
  commonItems : Bool
  /-- n.º 3 a) (notification) or b) i)–v) (collection), as applicable -/
  typeItems : Bool

/-- Source: Lei 29/2017 [corpo] art. 14 n.ºs 1–3 (vigor 1900-01-01). The request carries all the
information required. -/
def complete14 (r : Request14) : Bool := r.uniformInstrument && r.commonItems && r.typeItems

/-- Source: Lei 29/2017 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Last day for the requested
authority to notify (a) or send the collection request to the courts (b): one month from receipt. -/
def deadline14 (receipt : Date) : Date := passaFim (addMonths receipt 1)

/-- One month from 1 November 2026 ends on the holiday of 1 December. -/
example : deadline14 ⟨2026, 11, 1⟩ = ⟨2026, 12, 2⟩ := by decide +kernel

/-! ## Art. 19 n.ºs 2–3 — conversion into euros -/

/-- Source: Lei 29/2017 [corpo] art. 19 n.ºs 2–3 (vigor 1900-01-01). Amounts due in euros; foreign amounts
converted at the rate in force when the sanction was imposed (`rate` in euro-cents per 10⁶ minor units). -/
def toEuroCents (rate : Date → Int) (imposed : Date) (amountMinor : Int) (isEuro : Bool) : Cents :=
  if isEuro then amountMinor else amountMinor * rate imposed / 1000000

/-! ## Art. 17 — grounds for refusal -/

inductive ReqType | collection | notification
  deriving DecidableEq, Repr

structure Art17Input where
  type : ReqType
  req : Request14
  manifestMismatch : Bool
  /-- n.º 2 a), after inquiries -/
  disproportionateCost : Bool
  /-- total sanction in euro cents (art. 19 conversion) -/
  totalCents : Cents
  /-- n.º 2 c) -/
  defenceRightsBreached : Bool

/-- Source: Lei 29/2017 [corpo] art. 17 n.º 1 (vigor 2020-12-09). No duty to accept or act if the request
lacks the art. 14 n.ºs 1–3 information or manifestly does not match the decision. -/
def noDuty (i : Art17Input) : Bool := !complete14 i.req || i.manifestMismatch

/-- Source: Lei 29/2017 [corpo] art. 17 n.º 2 (vigor 2020-12-09). Collection (only) may be refused for
disproportionate cost, a total below 350 €, or breach of defence rights. -/
def mayRefuseCollection (i : Art17Input) : Bool :=
  i.type == .collection &&
    (i.disproportionateCost || decide (i.totalCents < 35000) || i.defenceRightsBreached)

/-- Source: Lei 29/2017 [corpo] art. 17 (vigor 2020-12-09). The ACT may decline the request. -/
def mayDecline (i : Art17Input) : Bool := noDuty i || mayRefuseCollection i

theorem floor_cliff (r : Request14) (hr : complete14 r = true) :
    mayDecline ⟨.collection, r, false, false, 34999, false⟩ = true ∧
    mayDecline ⟨.collection, r, false, false, 35000, false⟩ = false := by
  simp [mayDecline, noDuty, mayRefuseCollection, hr]

theorem notification_no_floor (i : Art17Input) (ht : i.type = .notification)
    (hc : complete14 i.req = true) (hm : i.manifestMismatch = false) : mayDecline i = false := by
  simp [mayDecline, noDuty, mayRefuseCollection, ht, hc, hm]

/-! ## Art. 22 — collection procedure -/

/-- Source: Lei 29/2017 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The ACT may declare collection impossible
(and use art. 16) when the coima is not paid voluntarily and the posting has ceased. -/
def actMayDeclareImpossible (paidVoluntarily postingCeased : Bool) : Bool :=
  !paidVoluntarily && postingCeased

/-- Source: Lei 29/2017 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The court executes only with known,
sufficient seizable assets, and abstains when the amount is below the probable costs. -/
def courtExecutes (assetsKnownSufficient : Bool) (amount probableCosts : Cents) : Bool :=
  assetsKnownSufficient && !decide (amount < probableCosts)

/-- Source: Lei 29/2017 [corpo] art. 22 n.º 3 (vigor 1900-01-01). If the court does not execute, the file
returns to the ACT, which must re-send it within 10 days (re-sending = declaration of impossibility). -/
def resendDeadline (assetsKnownSufficient : Bool) (amount probableCosts : Cents) (returned : Date) :
    Option Date :=
  if courtExecutes assetsKnownSufficient amount probableCosts then none
  else some (passaFim (returned.addDays 10))

theorem court_abstains_below_costs (a : Bool) (x c : Cents) (h : x < c) :
    courtExecutes a x c = false := by
  simp [courtExecutes, h]

/-- Art. 22 n.º 3 concerns a coima imposed in Portugal on a foreign provider (art. 16 n.º 1), where the
"autoridade requerente" is the ACT itself. -/
theorem art22_addressee_is_act : actRole .inbound = .requerente := rfl

end Law.Acts.Lei_29_2017.P007
