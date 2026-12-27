import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 3/2004 — CIRVER (hazardous-waste recovery centres): manager's rights and duties, prices,
# prescription, reporting, cassação, coimas, fees (batch 014)

## Articles formalized ([corpo])
78 (extra licences: 15-day / 2-month / 2-month timeline), 79 (manager's obligations; e) budget by end of Q3),
81 (suspension of service after > 90 days' default; 10-day communication), 82 (price communication ≥ 30 days
ahead; optional maximum prices), 83 (2 years after invoicing or 3 years after the service), 86 (annual report
by end of Q1, certified accounts by end of 1st semester), 88 (grounds for cassação), 89 (three coima frames),
91 (10/30/60 split of the coima), 93 n.º 2 (copies to the Observatório by end of Q1), 95 (fees, payment order,
15-day payment period).

## Modelling choices and readings
* Money in cents (`Nat`, as in `Law.Coimas.Frames`). Dates are `Law.Date`.
* Periods: art. 22 n.º 1 says «Com excepção do disposto no número seguinte, os prazos estabelecidos
  no presente diploma contam-se nos termos do artigo 72.º do Código do Procedimento Administrativo».
  Under that article (CPA of 1991, DL 442/1991; now art. 87 of the CPA of 2015, with the same rules)
  the day of the event is not counted, the period «suspende-se nos sábados, domingos e feriados» and
  an end on a day when the service is closed passes to the next working day (`Law.Prazos.cpaEnd`).
  `C : Cal` is any calendar. The exception of n.º 2 is for presenting «candidaturas» and «projectos»
  and maintaining the latter in the tender; the expansion project of art. 78 n.º 4, presented by who
  already has a licence, is read as outside it.
* So counted: the 15 days of arts. 78 n.º 3 and 95 n.º 8 and the 10 days of art. 81 n.º 2.
* The transfer of the end is for every period to do an act before a service, whatever its unit
  (`fimTransferido`). It also applies to the two months of art. 78 n.ºs 4 and 5 and to the ends of
  a quarter or semester of arts. 79 e), 86 n.ºs 2 and 3 and 93 n.º 2: with 31 March 2024 on a
  Sunday, the report on 2023 can be sent on 1 April (`fim_transferido_exemplos`).
* The two months of art. 78 n.ºs 4 and 5 are not «mais de seis meses» (CPA art. 72 n.º 2), so the
  CPA would also suspend them on weekends and holidays, but it does not say how in a period of
  months; `addMonths` gives the earliest end, and the transfer is applied to it.
* Without the transfer, because no act is done before a service at the end of the period:
  - the 30 days of notice of art. 82 n.º 2, which are working days counted back from the day on
    which the prices are first applied: the day of the communication may be one of them, and the
    day of application is not (`priceNoticeOk`).
* The two and three years of art. 83 include weekends and holidays, and their end passes from a
  Sunday or holiday (Código Civil arts. 279 e) and 296, `passaFim`), because a credit is claimed
  by an act. The other reading: a prescription is a duration, and its end does not pass.
* The 90 days of default of art. 81 n.º 1 and the months of art. 88 are how long a situation lasts,
  not periods for an act: they stay in calendar time, without suspension or transfer.
* "N meses": `addMonths` gives the same day N months later, clamped to the month's last day (modelling
  choice). The "N anos" of art. 83 are `12 * N` months (`Law.Prazos.addMonths`).
* "Período superior a N meses" (art. 88): strictly after `addMonths start N`.
* Art. 78 n.º 4: the two-month period for the expansion project has no stated trigger; read as running from
  the licensee's manifestation of intent. n.º 5: from the presentation of the project.
* Art. 81 n.º 1 "mora … superior a 90 dias": more than 90 days late. n.º 2: 10 days from the refusal
  to receive the waste, the last one included.
* Art. 83 "dois anos sobre a respectiva facturação ou três anos sobre o serviço prestado": whichever comes
  first; if never invoiced only the 3-year leg runs. `presc_invoice_governs_nominal`: when the
  invoice is issued no more than one year after the service, the nominal end of the 2-year leg,
  before either end is passed, is no later than that of the 3-year leg.
* Art. 89: no distinction dolo/negligence, so RGCO art. 17 n.º 4 (imported `Law.Coimas.n4Allows`) halves the
  maximum for negligence. Art. 89 n.º 1 a), b), d), e) refer to arts. 4, 71, 74 (not in this batch) — the
  alínea is an input.
* Art. 91: the two named shares are taken with integer division of cents; the State receives the rest
  (`split_sums`, `state_ge_60pct`).
* Judgment matters (gravity, force majeure, reiterated breach, "adequado") are Bool inputs.

## Findings
* Art. 88 n.º 1 j), «A suspensão da actividade por um período superior a um mês»: depends on what
  «suspensão da actividade» means.
  - the same stoppage as the «interrupção da actividade» of f): j) has no exception, so it makes the
    «salvo por motivo de força maior» of f) useless (`j_overrides_force_majeure`);
  - the administrative suspension of the licence (art. 87): j) applies after one month, while b)
    asks for the grounds of the suspension to last «por um período superior a dois meses», so b)
    adds nothing (`j_preempts_b`). Against this reading, art. 73 n.º 3 counts on the period of b),
    and the act calls that measure «suspensão da licença»;
  - a stoppage decided by the manager (art. 80 n.º 3), while f) covers any stoppage in fact, or the
    «suspensão da laboração» of art. 94 n.º 1: j) is different from both b) and f). No defect.

## Notes (not findings)
* Art. 78 n.º 5 lets the coordinator opt for more licences when the expansion project is unacceptable, i.e. also
  when the licensees *did* intend to expand — an extension of n.º 2's condition, read as a specific rule
  (`mayIncreaseLicences`). The text says nothing when a licensee manifests intent but presents no project within
  two months; we treat it like no intent (modelling choice, flagged by `intentLapsed`).
* Art. 89 n.º 1 h) sanctions "violação do disposto no artigo 82.º", which includes n.º 3 (a power of the
  Government, not a duty of the manager) — harmless.
* Art. 89 frames sit below the RGCO art. 17 defaults (3 740,98 € / 44 891,81 €): `frames_within_rgco`.
  Art. 89 n.º 5 (revision when the general limits change) has no computable content.
* Art. 95 n.ºs 6–7 speak of liquidating "a taxa" per year of exploitation; none of the fees still listed in
  n.º 4 is annual (n.º 5 is revoked), so they have nothing to apply to — dead text, noted only.

## Left out
Art. 79 a)–d), f)–i) and art. 82 n.º 1 are qualitative duties (Bool inputs only); art. 88 n.ºs 2–8 (competence,
notification, expropriation, concession) and art. 93 n.ºs 1, 3–5 (Observatório's functions and funding) are
organisational; art. 95 n.ºs 9–10 (impugnation, third-party fees) carry nothing to compute.
-/

namespace Law.Acts.DL_3_2004.P014

open Law
open Law.Prazos (Cal cpaEnd addC roll passaFim)

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 3/2004 [corpo] art. 22 n.º 1 (vigor 1900-01-01). `b` is not later than the end of a
period of `k` days counted from `a` under the CPA. -/
def notAfterDays (C : Cal) (a b : Date) (k : Nat) : Bool :=
  decide (b.toDays ≤ cpaEnd C false a.toDays k)

/-- Source: DL 3/2004 [corpo] art. 22 n.º 1 (vigor 1900-01-01). `b` is within a period of `k` days
counted from `a` under the CPA, and not before `a`. -/
def withinDays (C : Cal) (a b : Date) (k : Nat) : Bool :=
  decide (a.toDays ≤ b.toDays) && notAfterDays C a b k

/-- Source: DL 3/2004 [corpo] art. 22 n.º 1 (vigor 1900-01-01), with DL 442/1991 [anexo] art. 72 n.º
1 c). Day number on which a period whose nominal end is `fim` ends: the next working day if the
service is closed on `fim`. -/
def fimTransferido (C : Cal) (fim : Date) : Nat := roll C.opn fim.toDays

/-- The transfer never makes a period shorter. -/
theorem fimTransferido_ge (C : Cal) (fim : Date) : fim.toDays ≤ fimTransferido C fim :=
  Law.Prazos.roll_ge C.opn fim.toDays

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem addMonths_key_lt (t : Date) {j k : Nat} (h : j < k) :
    (addMonths t j).key < (addMonths t k).key := by
  have h1 := daysInMonth_le (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)
  have h2 := daysInMonth_le (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)
  simp only [addMonths, Date.key]
  omega

/-! ## Art. 78 — additional licences -/

/-- Source: DL 3/2004 [corpo] art. 78 n.º 3, with art. 22 n.º 1 (vigor 1900-01-01). Licensees have
15 days from the notification to state their intention to adapt the licensed installations. -/
def intentTimely (C : Cal) (notified manifested : Date) : Bool :=
  withinDays C notified manifested 15

/-- Source: DL 3/2004 [corpo] art. 78 n.º 4, with art. 22 n.º 1 (vigor 1900-01-01). Having
manifested intent, the licensee has two months (read: from the manifestation) to present the
expansion project.

«dispõem de um prazo de dois meses para apresentarem o respectivo projecto»: the manifestation fixes
the end of the period. A project handed in before the manifestation has already been presented, and
is not late. -/
def projectTimely (C : Cal) (manifested presented : Date) : Bool :=
  decide (presented.toDays ≤ fimTransferido C (addMonths manifested 2))

/-- Source: DL 3/2004 [corpo] art. 78 n.º 5, with art. 22 n.º 1 (vigor 1900-01-01). The coordinating
entity has two months from the presentation to appraise the project and make its proposal to the
licensing entity. -/
def appraisalTimely (C : Cal) (presented proposed : Date) : Bool :=
  decide (presented.toDays ≤ proposed.toDays) &&
    decide (proposed.toDays ≤ fimTransferido C (addMonths presented 2))

/-- Inputs of the art. 78 n.ºs 2–5 procedure. -/
structure ExpansionCase where
  productionIncreased : Bool
  notified : Date
  manifested : Option Date      -- date of the manifestation of intent, if any
  presented : Option Date       -- date the expansion project was presented, if any
  projectUnacceptable : Bool    -- coordinator's judgment (n.º 5)

/-- Source: DL 3/2004 [corpo] art. 78 n.º 3, with art. 22 n.º 1 (vigor 1900-01-01). The licensee's
intent counts only if manifested within 15 days. -/
def ExpansionCase.intentValid (C : Cal) (c : ExpansionCase) : Bool :=
  match c.manifested with
  | some d => intentTimely C c.notified d
  | none => false

/-- Source: DL 3/2004 [corpo] art. 78 n.ºs 3 and 4, with art. 22 n.º 1 (vigor 1900-01-01). Intent
manifested but no project within two months (gap in the text; treated as no intent). -/
def ExpansionCase.intentLapsed (C : Cal) (c : ExpansionCase) : Bool :=
  c.intentValid C &&
    match c.manifested, c.presented with
    | some m, some p => !projectTimely C m p
    | _, _ => true

/-- Source: DL 3/2004 [corpo] art. 78 n.ºs 1 b), 2 and 5, with art. 22 n.º 1 (vigor 1900-01-01). The
number of licences fixed by the tender may be increased only if the production of hazardous waste
has risen and either the licensees do not (validly) want to expand (n.º 2) or their expansion
project is found unacceptable (n.º 5). -/
def mayIncreaseLicences (C : Cal) (c : ExpansionCase) : Bool :=
  c.productionIncreased &&
    (!c.intentValid C || c.intentLapsed C || c.projectUnacceptable)

/-- A licensee notified on 1 June 2026 hands in an acceptable project on 5 June and states the
intent on 10 June. The intent has not lapsed, and the number of licences cannot be increased. -/
theorem projeto_antes_da_intencao :
    let caso : ExpansionCase :=
      { productionIncreased := true, notified := ⟨2026, 6, 1⟩, manifested := some ⟨2026, 6, 10⟩,
        presented := some ⟨2026, 6, 5⟩, projectUnacceptable := false }
    caso.intentLapsed Law.Prazos.pt = false ∧
      mayIncreaseLicences Law.Prazos.pt caso = false := by
  decide +kernel

/-- Without a rise in hazardous-waste production the licence count is protected (n.º 1 b)). -/
theorem no_increase_without_production (C : Cal) (c : ExpansionCase)
    (h : c.productionIncreased = false) : mayIncreaseLicences C c = false := by
  simp [mayIncreaseLicences, h]

/-! ## Art. 79 — obligations of the manager -/

/-- Source: DL 3/2004 [corpo] art. 79 e), with art. 22 n.º 1 (vigor 1900-01-01). The budget for year
`y + 1` is due to the coordinating entity by the end of the 3rd quarter of year `y`. Day number. -/
def budgetDeadline (C : Cal) (forYear : Nat) : Nat := fimTransferido C ⟨forYear - 1, 9, 30⟩

/-- Compliance flags for art. 79 a)–i); e) is checked by date. -/
structure Art79 where
  respectsLicence : Bool      -- a)
  complianceLaw : Bool        -- b)
  technicalRules : Bool       -- c)
  approvedEquipment : Bool    -- d) ("quando for o caso")
  budgetSubmitted : Option Date  -- e) date of submission of next year's budget
  allowsInspection : Bool     -- f)
  providesInfo : Bool         -- g)
  corrections : Bool          -- h)
  equalAccess : Bool          -- i)

/-- Source: DL 3/2004 [corpo] art. 79, with art. 22 n.º 1 for e) (vigor 1900-01-01). The manager
complies with art. 79 for the budget of `forYear` iff every listed duty is met and the budget is
submitted by the end of the 3rd quarter of the preceding year. -/
def art79Complies (C : Cal) (o : Art79) (forYear : Nat) : Bool :=
  o.respectsLicence && o.complianceLaw && o.technicalRules && o.approvedEquipment &&
  o.allowsInspection && o.providesInfo && o.corrections && o.equalAccess &&
  match o.budgetSubmitted with
  | some d => decide (d.toDays ≤ budgetDeadline C forYear)
  | none => false

/-! ## Art. 81 — suspension of the individual service -/

/-- Source: DL 3/2004 [corpo] art. 81 n.º 1 (vigor 1900-01-01). The manager may suspend service to a user
whose payment default exceeds 90 days. -/
def maySuspendUser (daysInDefault : Nat) : Bool := decide (90 < daysInDefault)

/-- Source: DL 3/2004 [corpo] art. 81 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). The suspension
must be communicated to the coordinating entity within 10 days of the refusal to receive the waste
(registered letter or filing). -/
def suspensionCommunicated (C : Cal) (refused communicated : Date) : Bool :=
  withinDays C refused communicated 10

/-- Source: DL 3/2004 [corpo] art. 81, with art. 22 n.º 1 for the communication (vigor 1900-01-01).
A refusal of service to a user is lawful under art. 81 iff the default exceeded 90 days and the
communication was timely. -/
def suspensionLawful (C : Cal) (daysInDefault : Nat) (refused : Date)
    (communicated : Option Date) : Bool :=
  maySuspendUser daysInDefault &&
    match communicated with
    | some c => suspensionCommunicated C refused c
    | none => false

/-! ## Art. 82 — prices -/

/-- Source: DL 3/2004 [corpo] art. 82 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). Prices (and
changes) are communicated to the coordinating entity «até 30 dias antes da sua prática»: at least
30 working days from the communication, its day included, to the eve of the application. -/
def priceNoticeOk (C : Cal) (communicated applied : Date) : Bool :=
  decide (addC C.biz (communicated.toDays - 1) 30 < applied.toDays)

/-- A communication on Sunday, 1 March 2026, has 29 working days before Monday, 13 April, so the
prices can only be applied from the 14th on. One made on Monday, 2 March, gives the same day: the
Sunday does not count. -/
theorem priceNotice_exemplos :
    priceNoticeOk Law.Prazos.pt ⟨2026, 3, 1⟩ ⟨2026, 4, 13⟩ = false ∧
    priceNoticeOk Law.Prazos.pt ⟨2026, 3, 1⟩ ⟨2026, 4, 14⟩ = true ∧
    priceNoticeOk Law.Prazos.pt ⟨2026, 3, 2⟩ ⟨2026, 4, 13⟩ = false ∧
    priceNoticeOk Law.Prazos.pt ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = true := by
  decide +kernel

/-- Source: DL 3/2004 [corpo] art. 82 n.ºs 1 + 3 (vigor 1900-01-01). A price charged for a service type is
lawful if components were published and invoiced in detail (n.º 1, Bool input) and it does not exceed the
maximum fixed by portaria, when one exists (n.º 3, parameter). -/
def priceLawful (published detailedInvoice : Bool) (cap : Option Nat) (price : Nat) : Bool :=
  published && detailedInvoice &&
    match cap with
    | some m => decide (price ≤ m)
    | none => true

/-! ## Art. 83 — prescription -/

/-- Source: DL 3/2004 [corpo] art. 83 (vigor 1900-01-01). A CIRVER credit is prescribed at `now` once two years
have elapsed since its invoicing or three years since the service, whichever comes first (if never invoiced,
only the three-year leg runs).

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). The period lasts
until 24:00 of the corresponding day, passed from a Sunday or holiday. -/
def creditPrescribed (service : Date) (invoiced : Option Date) (now : Date) : Bool :=
  decide (passaFim (Law.Prazos.addMonths service 36) < now) ||
    match invoiced with
    | some i => decide (passaFim (Law.Prazos.addMonths i 24) < now)
    | none => false

/-- The two years from the invoice end on 10 March 2026, and the three from the service on 1
February 2027. -/
example :
    creditPrescribed ⟨2024, 2, 1⟩ (some ⟨2024, 3, 10⟩) ⟨2026, 3, 10⟩ = false ∧
    creditPrescribed ⟨2024, 2, 1⟩ (some ⟨2024, 3, 10⟩) ⟨2026, 3, 11⟩ = true ∧
    creditPrescribed ⟨2024, 2, 1⟩ none ⟨2027, 2, 1⟩ = false ∧
    creditPrescribed ⟨2024, 2, 1⟩ none ⟨2027, 2, 2⟩ = true := by
  decide +kernel

/-- The three years from 9 March 2022 end on Sunday, 9 March 2025, and so do the two from an
invoice of 9 March 2023. -/
example : [none, some ⟨2023, 3, 9⟩].map (fun i =>
      (creditPrescribed ⟨2022, 3, 9⟩ i ⟨2025, 3, 10⟩,
        creditPrescribed ⟨2022, 3, 9⟩ i ⟨2025, 3, 11⟩)) =
    [(false, true), (false, true)] := by
  decide +kernel

/-- When the invoice is issued at most one year after the service, the nominal last day of the
two-year leg, before it is passed from a Sunday or holiday, is no later than that of the
three-year leg. -/
theorem presc_invoice_governs_nominal (service inv : Date)
    (hs : 1 ≤ service.m ∧ service.m ≤ 12 ∧ service.d ≤ 31)
    (hi : 1 ≤ inv.m ∧ inv.m ≤ 12 ∧ inv.d ≤ 31) (h : inv.key ≤ service.key + 10000) :
    (Law.Prazos.addMonths inv 24).key ≤ (Law.Prazos.addMonths service 36).key := by
  have e1 : (inv.m - 1 + 24) / 12 = 2 ∧ (inv.m - 1 + 24) % 12 + 1 = inv.m := by omega
  have e2 : (service.m - 1 + 36) / 12 = 3 ∧ (service.m - 1 + 36) % 12 + 1 = service.m := by
    omega
  simp only [Date.key] at h
  simp only [Law.Prazos.addMonths, Date.key, e1.1, e1.2, e2.1, e2.2]
  have h1 := daysInMonth_le (inv.y + 2) inv.m
  by_cases hm : inv.y + 2 = service.y + 3 ∧ inv.m = service.m
  · rw [hm.1, hm.2]
    omega
  · omega

/-- A late invoice cannot extend the life of the credit beyond three years from the service, with
the end passed from a Sunday or holiday. -/
theorem presc_cap_three_years (service now : Date) (inv : Option Date)
    (h : passaFim (Law.Prazos.addMonths service 36) < now) :
    creditPrescribed service inv now = true := by
  simp [creditPrescribed, h]

/-! ## Art. 86 — annual report and accounts -/

/-- Source: DL 3/2004 [corpo] art. 86 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). The final report
on year `y` (contents a)–d)) is due by the end of the 1st quarter of `y + 1`. Day number. -/
def reportDeadline (C : Cal) (y : Nat) : Nat := fimTransferido C ⟨y + 1, 3, 31⟩

/-- Source: DL 3/2004 [corpo] art. 86 n.º 3, with art. 22 n.º 1 (vigor 1900-01-01). The
ROC-certified accounts of year `y` are due by the end of the 1st semester of `y + 1`. Day number. -/
def accountsDeadline (C : Cal) (y : Nat) : Nat := fimTransferido C ⟨y + 1, 6, 30⟩

/-- Source: DL 3/2004 [corpo] art. 86 n.ºs 2–3, with art. 22 n.º 1 (vigor 1900-01-01). Compliance
for year `y`: the report holds all four items a)–d) and is sent in time, and certified accounts are
sent in time. -/
def art86Complies (C : Cal) (y : Nat) (wastesIn wastesOut monitoring budget : Bool)
    (reportSent : Option Date) (accountsCertified : Bool) (accountsSent : Option Date) : Bool :=
  wastesIn && wastesOut && monitoring && budget && accountsCertified &&
  (match reportSent with | some d => decide (d.toDays ≤ reportDeadline C y) | none => false) &&
  (match accountsSent with | some d => decide (d.toDays ≤ accountsDeadline C y) | none => false)

/-- Two ends moved by a weekend, with the national holidays. The report on 2023 can be sent on
Monday, 1 April 2024 (31 March was a Sunday), and not on the 2nd. With the intent of art. 78 n.º 3
manifested on 1 June 2026, the project can be presented on Monday, 3 August (the 1st is a Saturday).
-/
theorem fim_transferido_exemplos :
    reportDeadline Law.Prazos.pt 2023 = Date.toDays ⟨2024, 4, 1⟩ ∧
    projectTimely Law.Prazos.pt ⟨2026, 6, 1⟩ ⟨2026, 8, 3⟩ = true ∧
    projectTimely Law.Prazos.pt ⟨2026, 6, 1⟩ ⟨2026, 8, 4⟩ = false := by
  decide +kernel

/-! ## Art. 88 — grounds for cassação -/

/-- Facts relevant to art. 88 n.º 1. Judgment matters are Bool inputs. -/
structure CassacaoFacts where
  seriousViolation : Bool                 -- a)
  suspendedSince : Option Date            -- b): licence suspended since, grounds persisting
  groundsPersist : Bool                   -- b)
  secondSuspensionGrounds : Bool          -- c)
  transferWithoutAuth : Bool              -- d)
  insolvencyProceedings : Bool            -- e)
  interruptedSince : Option Date          -- f)
  forceMajeure : Bool                     -- f)
  subjectiveChangeWithoutAuth : Bool      -- g)
  objectiveChangeObstructs : Bool         -- h)
  repeatedBreach : Bool                   -- i)
  activitySuspendedSince : Option Date    -- j)

/-- "por um período superior a `k` meses" since `s`, as of `now`. -/
def exceedsMonths (s : Option Date) (k : Nat) (now : Date) : Bool :=
  match s with
  | some d => decide (addMonths d k < now)
  | none => false

/-- Source: DL 3/2004 [corpo] art. 88 n.º 1 b) (vigor 1900-01-01). -/
def groundB (f : CassacaoFacts) (now : Date) : Bool := f.groundsPersist && exceedsMonths f.suspendedSince 2 now

/-- Source: DL 3/2004 [corpo] art. 88 n.º 1 f) (vigor 1900-01-01). Interruption > 1 month, save force majeure. -/
def groundF (f : CassacaoFacts) (now : Date) : Bool := !f.forceMajeure && exceedsMonths f.interruptedSince 1 now

/-- Source: DL 3/2004 [corpo] art. 88 n.º 1 j) (vigor 1900-01-01). Suspension of the activity > 1 month. -/
def groundJ (f : CassacaoFacts) (now : Date) : Bool := exceedsMonths f.activitySuspendedSince 1 now

/-- Source: DL 3/2004 [corpo] art. 88 n.º 1 (vigor 1900-01-01). Some ground for cassação of the alvará exists. -/
def cassacaoGround (f : CassacaoFacts) (now : Date) : Bool :=
  f.seriousViolation || groundB f now || f.secondSuspensionGrounds || f.transferWithoutAuth ||
  f.insolvencyProceedings || groundF f now || f.subjectiveChangeWithoutAuth ||
  f.objectiveChangeObstructs || f.repeatedBreach || groundJ f now

theorem exceedsMonths_mono {s : Option Date} {j k : Nat} {now : Date} (h : j < k)
    (hk : exceedsMonths s k now = true) : exceedsMonths s j now = true := by
  cases s with
  | none => simp [exceedsMonths] at hk
  | some d =>
    have := addMonths_key_lt d h
    simp only [exceedsMonths, decide_eq_true_eq] at hk ⊢
    show (addMonths d j).key < now.key
    exact Nat.lt_trans this hk

/-- Finding that depends on the reading: if j) and f) are about the same stoppage (`hM`), any f)
ground is a j) ground, and with force majeure j) still applies where f) does not. -/
theorem j_overrides_force_majeure (f : CassacaoFacts) (now : Date)
    (hM : f.activitySuspendedSince = f.interruptedSince) :
    (groundF f now = true → groundJ f now = true) ∧
    (f.forceMajeure = true → exceedsMonths f.interruptedSince 1 now = true →
      groundF f now = false ∧ groundJ f now = true) := by
  refine ⟨fun h => ?_, fun hfm he => ?_⟩
  · simp only [groundF, Bool.and_eq_true] at h
    simp [groundJ, hM, h.2]
  · simp [groundF, groundJ, hM, hfm, he]

/-- Finding that depends on the reading: if j) is the administrative suspension of art. 87, ongoing
while its grounds persist (`hA`), every b) ground is already a j) ground. Art. 73 n.º 3 speaks
against this reading. -/
theorem j_preempts_b (f : CassacaoFacts) (now : Date)
    (hA : f.activitySuspendedSince = f.suspendedSince) :
    groundB f now = true → groundJ f now = true := by
  intro h
  simp only [groundB, Bool.and_eq_true] at h
  simp only [groundJ, hA]
  exact exceedsMonths_mono (by decide : 1 < 2) h.2

/-- Witness facts for reading A: licence suspended on 2024-01-10, grounds persisting. -/
def witnessA : CassacaoFacts where
  seriousViolation := false
  suspendedSince := some (Date.mk 2024 1 10)
  groundsPersist := true
  secondSuspensionGrounds := false
  transferWithoutAuth := false
  insolvencyProceedings := false
  interruptedSince := none
  forceMajeure := false
  subjectiveChangeWithoutAuth := false
  objectiveChangeObstructs := false
  repeatedBreach := false
  activitySuspendedSince := some (Date.mk 2024 1 10)

/-- Concrete witness for reading A: at 2024-02-20 j) holds but b) does not. -/
theorem j_preempts_b_witness :
    groundJ witnessA (Date.mk 2024 2 20) = true ∧ groundB witnessA (Date.mk 2024 2 20) = false := by
  decide

/-! ## Art. 89 — coimas -/

/-- The alíneas of art. 89 n.º 1. -/
inductive Offence
  | a_art4 | b_worksWithoutLicence | c_exploitationNonconforming | d_art71 | e_art74
  | f_art79 | g_art81 | h_art82 | i_art86
  deriving DecidableEq, Repr

/-- A coima frame in cents: minimum, maximum for natural persons, maximum for legal persons. -/
structure Frame where
  min : Nat
  maxNat : Nat
  maxLeg : Nat
  deriving DecidableEq, Repr

/-- Source: DL 3/2004 [corpo] art. 89 n.ºs 2–4 (vigor 1900-01-01). n.º 2: a), b), d), e) → 500 € to 3 700 €
(natural) / 44 800 € (legal); n.º 3: c), f), h) → 250 € to 1 900 € / 25 000 €; n.º 4: g), i) → 125 € to
800 € / 12 500 €. -/
def frame : Offence → Frame
  | .a_art4 | .b_worksWithoutLicence | .d_art71 | .e_art74 => ⟨50000, 370000, 4480000⟩
  | .c_exploitationNonconforming | .f_art79 | .h_art82 => ⟨25000, 190000, 2500000⟩
  | .g_art81 | .i_art86 => ⟨12500, 80000, 1250000⟩

def allOffences : List Offence :=
  [.a_art4, .b_worksWithoutLicence, .c_exploitationNonconforming, .d_art71, .e_art74,
   .f_art79, .g_art81, .h_art82, .i_art86]

/-- Source: DL 3/2004 [corpo] art. 89 n.ºs 2–4 (vigor 1900-01-01), with DL 433/1982 art. 17 n.º 4 for negligence.
A coima `c` (cents) is admissible for offence `o`: at least the minimum, at most the person's maximum, halved
when the conduct is negligent. -/
def coimaAllowed (o : Offence) (legal negligent : Bool) (c : Nat) : Prop :=
  let fr := frame o
  let m := if legal then fr.maxLeg else fr.maxNat
  fr.min ≤ c ∧ (if negligent then Law.Coimas.n4Allows m c else c ≤ m)

/-- All frames stay below the RGCO art. 17 default maxima (3 740,98 € natural / 44 891,81 € legal). -/
theorem frames_within_rgco :
    allOffences.all (fun o => decide ((frame o).maxNat ≤ Law.Coimas.rgcoMaxNat ∧
      (frame o).maxLeg ≤ Law.Coimas.rgcoMaxLeg)) = true := by decide

/-- Even halved for negligence, every frame remains non-empty for both kinds of person. -/
theorem negligent_frames_nonempty :
    allOffences.all (fun o => decide (2 * (frame o).min ≤ (frame o).maxNat ∧
      2 * (frame o).min ≤ (frame o).maxLeg)) = true := by decide

/-! ## Art. 91 — allocation of the coima -/

/-- Source: DL 3/2004 [corpo] art. 91 (vigor 1900-01-01). Shares of a coima of `c` cents: 10 % to the entity that
drew up the auto, 30 % to the entity that applies the coima, the rest (60 %) to the State. -/
def coimaSplit (c : Nat) : Nat × Nat × Nat :=
  let a := c * 10 / 100
  let b := c * 30 / 100
  (a, b, c - a - b)

theorem split_sums (c : Nat) : (coimaSplit c).1 + (coimaSplit c).2.1 + (coimaSplit c).2.2 = c := by
  simp only [coimaSplit]; omega

/-- The State never gets less than 60 % (it absorbs the rounding). -/
theorem state_ge_60pct (c : Nat) : c * 60 ≤ (coimaSplit c).2.2 * 100 := by
  simp only [coimaSplit]; omega

/-! ## Art. 93 n.º 2 — Observatório -/

/-- Source: DL 3/2004 [corpo] art. 93 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). By the end of
the 1st quarter of each year the managers send the Observatório a copy of all documents sent to the
coordinating entity. Day number. -/
def observatoryDeadline (C : Cal) (y : Nat) : Nat := fimTransferido C ⟨y, 3, 31⟩

/-- The copy of the annual report on year `y` (art. 86 n.º 2) falls due the same day as the report itself. -/
theorem observatory_same_day_as_report (C : Cal) (y : Nat) :
    observatoryDeadline C (y + 1) = reportDeadline C y := rfl

/-! ## Art. 95 — fees -/

/-- The fees of art. 95 n.º 4. -/
inductive Fee | preQualification | projectSelection | installationAlvara | exploitationAlvara
  | provisionalAuth | inspection
  deriving DecidableEq, Repr

/-- Source: DL 3/2004 [corpo] art. 95 n.º 4 (vigor 2011-06-18). Fee amounts in cents. -/
def fee : Fee → Nat
  | .preQualification => 375000
  | .projectSelection => 500000
  | .installationAlvara => 500000
  | .exploitationAlvara => 500000
  | .provisionalAuth => 500000
  | .inspection => 250000

/-- Kind of alvará being issued. -/
inductive Alvara | installation | exploitation deriving DecidableEq, Repr

/-- Source: DL 3/2004 [corpo] art. 95 n.º 1 (vigor 2011-06-18). Fees that must be paid before an alvará is issued:
a), b) and c) or d), "consoante o caso". -/
def feesForAlvara : Alvara → List Fee
  | .installation => [.preQualification, .projectSelection, .installationAlvara]
  | .exploitation => [.preQualification, .projectSelection, .exploitationAlvara]

/-- Source: DL 3/2004 [corpo] art. 95 n.º 1 (vigor 2011-06-18). The alvará may be issued only if every required fee
has been paid. -/
def alvaraIssuable (k : Alvara) (paid : Fee → Bool) : Bool := (feesForAlvara k).all paid

/-- Total fees conditioning issuance of either alvará: 13 750 €. -/
theorem alvara_fee_total (k : Alvara) : ((feesForAlvara k).map fee).foldl (· + ·) 0 = 1375000 := by
  cases k <;> decide

/-- Source: DL 3/2004 [corpo] art. 95 n.º 3 (vigor 2011-06-18). The a)/b) fees are charged after the deadline for
candidacies/projects; non-payment excludes from the procedure. -/
def excludedFromProcedure (f : Fee) (paid : Bool) : Bool :=
  (f == .preQualification || f == .projectSelection) && !paid

/-- Source: DL 3/2004 [corpo] art. 95 n.º 2 (vigor 2011-06-18). The e)/f) fees must be paid before the act or
formality (provisional authorisation, inspection) is performed. -/
def actMayProceed (f : Fee) (paidOn : Option Date) (actOn : Date) : Bool :=
  if f == .provisionalAuth || f == .inspection then
    match paidOn with
    | some p => decide (p.toDays < actOn.toDays)
    | none => false
  else true

/-- Source: DL 3/2004 [corpo] art. 95 n.º 8 (vigor 2011-06-18), with art. 22 n.º 1. Fees are paid to
the coordinating entity within 15 days of the notification of their liquidation.

«contados a partir da notificação da respectiva liquidação»: the notification fixes the end of the
period, and whoever paid before it is not late. -/
def feePaidInTime (C : Cal) (notified paid : Date) : Bool := notAfterDays C notified paid 15

/-- The 15 days are never fewer than 19 calendar days, whatever the holidays. -/
theorem feePaidInTime_19_dias (C : Cal) (notified paid : Date)
    (h : paid.toDays ≤ notified.toDays + 19) : feePaidInTime C notified paid = true := by
  have := Law.Prazos.cpa_weekend_floor C notified.toDays 15 (by decide)
  simp only [feePaidInTime, notAfterDays, decide_eq_true_eq]
  omega

end Law.Acts.DL_3_2004.P014
